//
//  Environment+Services.swift
//  Landmarks
//
//  SwiftUI environment integration for services.
//  Inject services at the app level, access them anywhere.
//

import SwiftUI

extension EnvironmentValues {
    @Entry var landmarkService: LandmarkService = .unimplemented
    @Entry var analyticsService: AnalyticsService = .unimplemented
    @Entry var authService: AuthService = .unimplemented
    @Entry var notificationService: NotificationService = .unimplemented
    @Entry var favoritesService: FavoritesService = .unimplemented
    @Entry var reservationService: ReservationService = .unimplemented
}

// MARK: - View Extension for Convenience

extension View {
    func landmarkService(_ service: LandmarkService) -> some View {
        environment(\.landmarkService, service)
    }

    func analyticsService(_ service: AnalyticsService) -> some View {
        environment(\.analyticsService, service)
    }

    func authService(_ service: AuthService) -> some View {
        environment(\.authService, service)
    }

    func notificationService(_ service: NotificationService) -> some View {
        environment(\.notificationService, service)
    }

    func favoritesService(_ service: FavoritesService) -> some View {
        environment(\.favoritesService, service)
    }

    func reservationService(_ service: ReservationService) -> some View {
        environment(\.reservationService, service)
    }
}
