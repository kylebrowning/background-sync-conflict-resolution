//
//  StoredFavorite.swift
//  Landmarks
//
//  SwiftData model for locally persisted favorites.
//  The tiered cache handles read-only server data (landmarks).
//  SwiftData handles mutable user state (favorites, reservations).
//

import Foundation
import SwiftData

@Model
final class StoredFavorite {
    @Attribute(.unique) var landmarkID: UUID
    var favoritedAt: Date

    init(landmarkID: UUID, favoritedAt: Date = .now) {
        self.landmarkID = landmarkID
        self.favoritedAt = favoritedAt
    }
}
