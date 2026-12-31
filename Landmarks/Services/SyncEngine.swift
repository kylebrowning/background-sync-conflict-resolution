//
//  SyncEngine.swift
//  Landmarks
//
//  Pushes local changes to the server, and then pulls the server's changes.
//  Reports a conflict when the device and the server changed the same reservation.
//

import Foundation
import LandmarksShared
import SwiftData

@MainActor
final class SyncEngine {
    struct Conflict: Identifiable, Sendable {
        let reservationID: UUID
        let localDate: Date
        let localNotes: String
        let remote: ReservationSyncPayload

        var id: UUID { reservationID }
        var remoteDate: Date { remote.date }
        var remoteNotes: String { remote.notes }
    }

    private let networkClient: NetworkClient
    private let baseURL: URL
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(networkClient: NetworkClient, baseURL: URL) {
        self.networkClient = networkClient
        self.baseURL = baseURL

        // Vapor uses ISO 8601 dates by default.
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
    }

    /// Pushes first, so that a pull cannot replace a change that the server does not have.
    func sync(modelContext: ModelContext) async throws -> [Conflict] {
        let rejected = try await pushReservations(modelContext: modelContext)
        let conflicts = try await pullReservations(rejected: rejected, modelContext: modelContext)
        try modelContext.save()
        return conflicts
    }

    func resolve(_ conflict: Conflict, keepLocal: Bool, modelContext: ModelContext) throws {
        let id = conflict.reservationID
        let descriptor = FetchDescriptor<StoredReservation>(predicate: #Predicate { $0.id == id })
        guard let reservation = try modelContext.fetch(descriptor).first else { return }

        if keepLocal {
            // The user saw the server version, so the next push can replace it.
            reservation.isDirty = true
            reservation.lastSynced = conflict.remote.updatedAt
        } else {
            apply(conflict.remote, to: reservation)
        }
        try modelContext.save()
    }

    // MARK: - Push

    /// Returns the IDs of the reservations that the server rejected with a 409.
    private func pushReservations(modelContext: ModelContext) async throws -> Set<UUID> {
        let descriptor = FetchDescriptor<StoredReservation>(predicate: #Predicate { $0.isDirty })
        var rejected: Set<UUID> = []

        for reservation in try modelContext.fetch(descriptor) {
            let payload = ReservationSyncPayload(
                id: reservation.id,
                landmarkID: reservation.landmarkID,
                date: reservation.date,
                partySize: reservation.partySize,
                notes: reservation.notes,
                updatedAt: reservation.lastSynced
            )

            do {
                let data = try await networkClient.put(
                    baseURL.appendingPathComponent("reservations/sync/\(reservation.id.uuidString)"),
                    try encoder.encode(payload)
                )
                let saved = try decoder.decode(ReservationSyncPayload.self, from: data)
                reservation.lastSynced = saved.updatedAt

                // The user can edit the reservation during the request. Then it stays dirty.
                if reservation.date == payload.date,
                   reservation.partySize == payload.partySize,
                   reservation.notes == payload.notes {
                    reservation.isDirty = false
                }
            } catch NetworkError.clientError(409) {
                rejected.insert(reservation.id)
            } catch {
                // The reservation stays dirty, so the next sync tries again.
                continue
            }
        }
        return rejected
    }

    // MARK: - Pull

    private func pullReservations(
        rejected: Set<UUID>,
        modelContext: ModelContext
    ) async throws -> [Conflict] {
        let data = try await networkClient.get(baseURL.appendingPathComponent("reservations"))
        let remote = try decoder.decode([ReservationSyncPayload].self, from: data)
        let local = try modelContext.fetch(FetchDescriptor<StoredReservation>())
        let localByID = Dictionary(uniqueKeysWithValues: local.map { ($0.id, $0) })
        var conflicts: [Conflict] = []

        for payload in remote {
            guard let existing = localByID[payload.id] else {
                let reservation = StoredReservation(id: payload.id, landmarkID: payload.landmarkID, date: payload.date)
                apply(payload, to: reservation)
                modelContext.insert(reservation)
                continue
            }

            if !existing.isDirty {
                apply(payload, to: existing)
            } else if rejected.contains(payload.id) {
                conflicts.append(Conflict(
                    reservationID: payload.id,
                    localDate: existing.date,
                    localNotes: existing.notes,
                    remote: payload
                ))
            }
        }
        return conflicts
    }

    private func apply(_ payload: ReservationSyncPayload, to reservation: StoredReservation) {
        reservation.landmarkID = payload.landmarkID
        reservation.date = payload.date
        reservation.partySize = payload.partySize
        reservation.notes = payload.notes
        reservation.isDirty = false
        reservation.lastSynced = payload.updatedAt
    }
}
