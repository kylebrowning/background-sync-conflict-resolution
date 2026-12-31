//
//  ReservationSyncPayload.swift
//  LandmarksShared
//
//  A reservation as it goes between the app and the server.
//

import Foundation

public struct ReservationSyncPayload: Codable, Hashable, Sendable {
    public let id: UUID
    public let landmarkID: UUID
    public let date: Date
    public let partySize: Int
    public let notes: String

    /// In a request: the server version that the device last saw, or nil for a new reservation.
    /// In a response: the time of the last change on the server.
    public let updatedAt: Date?

    public init(id: UUID, landmarkID: UUID, date: Date, partySize: Int, notes: String, updatedAt: Date?) {
        self.id = id
        self.landmarkID = landmarkID
        self.date = date
        self.partySize = partySize
        self.notes = notes
        self.updatedAt = updatedAt
    }
}
