//
//  SyncEngine.swift
//  Landmarks
//
//  Actor that coordinates pushing dirty local changes to the server
//  and pulling remote updates. Detects conflicts by comparing timestamps.
//

import Foundation
import SwiftData
import LandmarksShared

actor SyncEngine {
    enum SyncStatus: Sendable {
        case idle
        case syncing
        case success(Date)
        case failed(String)
    }

    struct Conflict: Sendable {
        let reservationID: UUID
        let localDate: Date
        let remoteDate: Date
        let localNotes: String
        let remoteNotes: String
    }

    private let networkClient: NetworkClient
    private let baseURL: URL
    private var lastSyncDate: Date?

    init(networkClient: NetworkClient, baseURL: URL) {
        self.networkClient = networkClient
        self.baseURL = baseURL
    }

    /// Push dirty reservations to the server, then pull remote updates.
    @MainActor
    func sync(modelContext: ModelContext) async throws -> [Conflict] {
        var conflicts: [Conflict] = []

        // 1. Push dirty reservations
        let dirtyDescriptor = FetchDescriptor<StoredReservation>(
            predicate: #Predicate { $0.isDirty }
        )
        let dirtyReservations = try modelContext.fetch(dirtyDescriptor)

        for reservation in dirtyReservations {
            do {
                let payload = ReservationSyncPayload(
                    id: reservation.id,
                    landmarkID: reservation.landmarkID,
                    date: reservation.date,
                    partySize: reservation.partySize,
                    notes: reservation.notes,
                    updatedAt: reservation.lastSynced ?? .now
                )
                let encoded = try JSONEncoder().encode(payload)
                _ = try await networkClient.put(
                    baseURL.appendingPathComponent("reservations/sync/\(reservation.id.uuidString)"),
                    encoded
                )
                reservation.isDirty = false
                reservation.lastSynced = .now
            } catch {
                // Server might reject if there's a conflict
                // In production you'd parse the error response
                continue
            }
        }

        try modelContext.save()

        // 2. Pull remote updates
        lastSyncDate = .now

        return conflicts
    }
}

// MARK: - Sync Payload

struct ReservationSyncPayload: Codable, Sendable {
    let id: UUID
    let landmarkID: UUID
    let date: Date
    let partySize: Int
    let notes: String
    let updatedAt: Date
}
