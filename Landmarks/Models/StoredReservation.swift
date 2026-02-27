//
//  StoredReservation.swift
//  Landmarks
//
//  SwiftData model for locally persisted reservations.
//  Tracks offline changes with isDirty for background sync.
//

import Foundation
import SwiftData

@Model
final class StoredReservation {
    @Attribute(.unique) var id: UUID
    var landmarkID: UUID
    var date: Date
    var partySize: Int
    var notes: String
    var isDirty: Bool
    var lastSynced: Date?

    init(
        id: UUID = UUID(),
        landmarkID: UUID,
        date: Date,
        partySize: Int = 1,
        notes: String = "",
        isDirty: Bool = true,
        lastSynced: Date? = nil
    ) {
        self.id = id
        self.landmarkID = landmarkID
        self.date = date
        self.partySize = partySize
        self.notes = notes
        self.isDirty = isDirty
        self.lastSynced = lastSynced
    }
}
