//
//  ReservationService.swift
//  Landmarks
//
//  Closure-based reservation service backed by SwiftData.
//  Reservations are created locally and synced to the server later.
//

import Foundation
import SwiftData

// MARK: - Reservation Service

struct ReservationService: Sendable {
    /// Create a reservation locally.
    var create: @Sendable (UUID, Date, Int, String) throws -> StoredReservation

    /// Fetch all reservations.
    var fetchAll: @Sendable () throws -> [StoredReservation]

    /// Fetch reservations for a specific landmark.
    var fetchForLandmark: @Sendable (UUID) throws -> [StoredReservation]

    /// Delete a reservation.
    var delete: @Sendable (UUID) throws -> Void

    /// Get all dirty (unsynced) reservations.
    var fetchDirty: @Sendable () throws -> [StoredReservation]

    /// Mark a reservation as synced.
    var markSynced: @Sendable (UUID) throws -> Void
}

// MARK: - Live Implementation

extension ReservationService {
    @MainActor
    static func live(modelContext: ModelContext) -> ReservationService {
        ReservationService(
            create: { landmarkID, date, partySize, notes in
                let reservation = StoredReservation(
                    landmarkID: landmarkID,
                    date: date,
                    partySize: partySize,
                    notes: notes
                )
                modelContext.insert(reservation)
                try modelContext.save()
                return reservation
            },
            fetchAll: {
                let descriptor = FetchDescriptor<StoredReservation>(
                    sortBy: [SortDescriptor(\.date)]
                )
                return try modelContext.fetch(descriptor)
            },
            fetchForLandmark: { landmarkID in
                let descriptor = FetchDescriptor<StoredReservation>(
                    predicate: #Predicate { $0.landmarkID == landmarkID },
                    sortBy: [SortDescriptor(\.date)]
                )
                return try modelContext.fetch(descriptor)
            },
            delete: { id in
                let descriptor = FetchDescriptor<StoredReservation>(
                    predicate: #Predicate { $0.id == id }
                )
                if let reservation = try modelContext.fetch(descriptor).first {
                    modelContext.delete(reservation)
                    try modelContext.save()
                }
            },
            fetchDirty: {
                let descriptor = FetchDescriptor<StoredReservation>(
                    predicate: #Predicate { $0.isDirty }
                )
                return try modelContext.fetch(descriptor)
            },
            markSynced: { id in
                let descriptor = FetchDescriptor<StoredReservation>(
                    predicate: #Predicate { $0.id == id }
                )
                if let reservation = try modelContext.fetch(descriptor).first {
                    reservation.isDirty = false
                    reservation.lastSynced = .now
                    try modelContext.save()
                }
            }
        )
    }
}

// MARK: - Mock

extension ReservationService {
    static var mock: ReservationService {
        ReservationService(
            create: { landmarkID, date, partySize, notes in
                StoredReservation(
                    landmarkID: landmarkID,
                    date: date,
                    partySize: partySize,
                    notes: notes
                )
            },
            fetchAll: { [] },
            fetchForLandmark: { _ in [] },
            delete: { _ in },
            fetchDirty: { [] },
            markSynced: { _ in }
        )
    }
}

// MARK: - Preview

extension ReservationService {
    static var preview: ReservationService {
        .mock
    }
}

// MARK: - Unimplemented

extension ReservationService {
    static var unimplemented: ReservationService {
        ReservationService(
            create: { _, _, _, _ in fatalError("create not implemented") },
            fetchAll: { fatalError("fetchAll not implemented") },
            fetchForLandmark: { _ in fatalError("fetchForLandmark not implemented") },
            delete: { _ in fatalError("delete not implemented") },
            fetchDirty: { fatalError("fetchDirty not implemented") },
            markSynced: { _ in fatalError("markSynced not implemented") }
        )
    }
}
