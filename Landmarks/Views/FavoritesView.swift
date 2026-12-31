//
//  FavoritesView.swift
//  Landmarks
//

import SwiftData
import SwiftUI

struct FavoritesView: View {
    @Environment(\.landmarkService) private var landmarkService
    @Environment(\.favoritesService) private var favoritesService
    @Query(sort: \StoredFavorite.favoritedAt, order: .reverse) private var favorites: [StoredFavorite]

    /// SwiftData has the IDs of the favorites. The store has the landmarks.
    private var landmarks: [Landmark] {
        favorites.compactMap { favorite in
            landmarkService.store.landmarks.first { $0.id == favorite.landmarkID }
        }
    }

    var body: some View {
        List(landmarks) { landmark in
            NavigationLink(screen: .favorites(.detail(landmark))) {
                LandmarkRow(landmark: landmark)
            }
            .swipeActions(edge: .trailing) {
                Button(role: .destructive) {
                    try? favoritesService.toggle(landmark.id)
                } label: {
                    Label("Remove", systemImage: "heart.slash")
                }
            }
        }
        .overlay {
            if landmarks.isEmpty {
                ContentUnavailableView(
                    "No Favorites",
                    systemImage: "heart.slash",
                    description: Text("Landmarks you favorite will appear here.")
                )
            }
        }
        .navigationTitle("Favorites")
    }
}

#Preview {
    NavigationStack {
        FavoritesView()
    }
    .services(.preview)
    .modelContainer(for: StoredFavorite.self, inMemory: true)
}
