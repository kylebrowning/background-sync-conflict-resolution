//
//  FavoritesService.swift
//  Landmarks
//
//  Closure-based favorites service backed by SwiftData.
//  Manages local favorites state independently from the server cache.
//

import Foundation
import SwiftData

// MARK: - Favorites Service

struct FavoritesService: Sendable {
    /// Check if a landmark is favorited.
    var isFavorite: @Sendable (UUID) -> Bool

    /// Toggle favorite status for a landmark.
    var toggle: @Sendable (UUID) throws -> Void

    /// Get all favorited landmark IDs.
    var allFavoriteIDs: @Sendable () -> Set<UUID>
}

// MARK: - Live Implementation

extension FavoritesService {
    @MainActor
    static func live(modelContext: ModelContext) -> FavoritesService {
        FavoritesService(
            isFavorite: { landmarkID in
                let descriptor = FetchDescriptor<StoredFavorite>(
                    predicate: #Predicate { $0.landmarkID == landmarkID }
                )
                return (try? modelContext.fetchCount(descriptor)) ?? 0 > 0
            },
            toggle: { landmarkID in
                let descriptor = FetchDescriptor<StoredFavorite>(
                    predicate: #Predicate { $0.landmarkID == landmarkID }
                )
                if let existing = try modelContext.fetch(descriptor).first {
                    modelContext.delete(existing)
                } else {
                    modelContext.insert(StoredFavorite(landmarkID: landmarkID))
                }
                try modelContext.save()
            },
            allFavoriteIDs: {
                let descriptor = FetchDescriptor<StoredFavorite>()
                let favorites = (try? modelContext.fetch(descriptor)) ?? []
                return Set(favorites.map(\.landmarkID))
            }
        )
    }
}

// MARK: - Mock

extension FavoritesService {
    static var mock: FavoritesService {
        var favorites: Set<UUID> = []
        return FavoritesService(
            isFavorite: { favorites.contains($0) },
            toggle: { id in
                if favorites.contains(id) {
                    favorites.remove(id)
                } else {
                    favorites.insert(id)
                }
            },
            allFavoriteIDs: { favorites }
        )
    }
}

// MARK: - Preview

extension FavoritesService {
    static var preview: FavoritesService {
        FavoritesService(
            isFavorite: { _ in false },
            toggle: { _ in },
            allFavoriteIDs: { [] }
        )
    }
}

// MARK: - Unimplemented

extension FavoritesService {
    static var unimplemented: FavoritesService {
        FavoritesService(
            isFavorite: { _ in fatalError("isFavorite not implemented") },
            toggle: { _ in fatalError("toggle not implemented") },
            allFavoriteIDs: { fatalError("allFavoriteIDs not implemented") }
        )
    }
}
