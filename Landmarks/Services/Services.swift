//
//  Services.swift
//  Landmarks
//
//  A centralized container for all app services.
//  Inject once at the app level, access individual services as needed.
//

import SwiftData
import SwiftUI

// MARK: - Services Container

/// Container that holds all services the app needs.
/// Create once at app startup, inject via environment.
struct Services: Sendable {
    let landmarks: LandmarkService
    let analytics: AnalyticsService
    let auth: AuthService
    let notifications: NotificationService
    let favorites: FavoritesService
    let reservations: ReservationService
}

// MARK: - Convenience Factories

extension Services {
    /// Live services connecting to real backend.
    @MainActor
    static func live(baseURL: URL, modelContext: ModelContext) -> Services {
        let auth = AuthService.live(client: .live(), baseURL: baseURL)
        let networkClient = NetworkClient.live(loadToken: auth.loadToken)
        let cache = TieredCache(
            memory: MemoryCache(maxItemsPerType: 100),
            disk: DiskCache()
        )

        return Services(
            landmarks: .live(
                client: networkClient,
                baseURL: baseURL,
                cache: cache
            ),
            analytics: .live,
            auth: auth,
            notifications: .live(client: networkClient, baseURL: baseURL),
            favorites: .live(modelContext: modelContext),
            reservations: .live(modelContext: modelContext)
        )
    }

    /// Mock services with simulated network delays and caching.
    static var mock: Services {
        let cache = TieredCache.default
        return Services(
            landmarks: .mock(cache: cache),
            analytics: .live,  // Still print to console for demo
            auth: .mock,
            notifications: .mock,
            favorites: .mock,
            reservations: .mock
        )
    }

    /// Preview services with instant data - perfect for SwiftUI previews.
    static var preview: Services {
        Services(
            landmarks: .preview,
            analytics: .preview,
            auth: .preview,
            notifications: .preview,
            favorites: .preview,
            reservations: .preview
        )
    }

    /// Unimplemented services - crashes if called.
    /// Use in tests to catch unexpected service calls.
    static var unimplemented: Services {
        Services(
            landmarks: .unimplemented,
            analytics: .unimplemented,
            auth: .unimplemented,
            notifications: .unimplemented,
            favorites: .unimplemented,
            reservations: .unimplemented
        )
    }
}

// MARK: - Environment Integration

extension EnvironmentValues {
    @Entry var services: Services = .unimplemented
}

extension View {
    /// Inject services container into the environment.
    func services(_ services: Services) -> some View {
        environment(\.services, services)
            // Also inject individual services for direct access
            .environment(\.landmarkService, services.landmarks)
            .environment(\.analyticsService, services.analytics)
            .environment(\.authService, services.auth)
            .environment(\.notificationService, services.notifications)
            .environment(\.favoritesService, services.favorites)
            .environment(\.reservationService, services.reservations)
    }
}
