//
//  ContentView.swift
//  Landmarks
//

import SwiftUI

struct ContentView: View {
    @Environment(AuthStore.self) private var authStore
    @Environment(\.notificationService) private var notificationService
    @Environment(Navigator.self) private var navigator

    var body: some View {
        if authStore.isAuthenticated {
            tabs
        } else {
            LoginView()
        }
    }

    private var tabs: some View {
        @Bindable var navigator = navigator

        return TabView(selection: $navigator.selectedTab) {
            NavigationStack(path: $navigator.landmarksPath) {
                LandmarkListView()
                    .screenDestination(path: $navigator.landmarksPath)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button("Sign Out") { authStore.logout() }
                        }
                    }
            }
            .tabItem { Label("Landmarks", systemImage: "map") }
            .tag(Navigator.Tab.landmarks)

            NavigationStack(path: $navigator.favoritesPath) {
                FavoritesView()
                    .screenDestination(path: $navigator.favoritesPath)
            }
            .tabItem { Label("Favorites", systemImage: "heart") }
            .tag(Navigator.Tab.favorites)

            NavigationStack(path: $navigator.deepLinksPath) {
                DeepLinksView()
                    .screenDestination(path: $navigator.deepLinksPath)
            }
            .tabItem { Label("Deep Links", systemImage: "link") }
            .tag(Navigator.Tab.deepLinks)
        }
        .task {
            // The user is signed in when this view appears.
            _ = try? await notificationService.requestPermission()
        }
        .onOpenURL { url in
            navigator.handleDeepLink(url)
        }
        .onAppear {
            navigator.loadState()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            navigator.saveState()
        }
    }
}

#Preview {
    ContentView()
        .services(.preview)
        .environment(AuthStore(authService: .preview))
        .environment(Navigator())
}
