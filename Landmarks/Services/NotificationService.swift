//
//  NotificationService.swift
//  Landmarks
//
//  Closure-based notification service.
//  Handles device token registration and push permission requests.
//

import Foundation
import UIKit
import UserNotifications
import LandmarksShared

// MARK: - Notification Service

struct NotificationService: Sendable {
    /// Register the device token with the server.
    var registerToken: @Sendable (String) async throws -> Void

    /// Unregister the device token from the server.
    var unregisterToken: @Sendable (String) async throws -> Void

    /// Request push notification permissions from the user.
    var requestPermission: @Sendable () async throws -> Bool
}

// MARK: - Live Implementation

extension NotificationService {
    static func live(client: NetworkClient, baseURL: URL) -> NotificationService {
        NotificationService(
            registerToken: { token in
                let input = DeviceRegistrationInput(token: token)
                _ = try await client.post(
                    baseURL.appendingPathComponent("notifications/register"),
                    try JSONEncoder().encode(input)
                )
            },
            unregisterToken: { token in
                _ = try await client.delete(
                    baseURL.appendingPathComponent("notifications/unregister/\(token)")
                )
            },
            requestPermission: {
                let center = UNUserNotificationCenter.current()
                let granted = try await center.requestAuthorization(options: [.alert, .badge, .sound])
                if granted {
                    // iOS gives the token to the app delegate
                    await UIApplication.shared.registerForRemoteNotifications()
                }
                return granted
            }
        )
    }
}

// MARK: - Mock

extension NotificationService {
    static var mock: NotificationService {
        NotificationService(
            registerToken: { token in
                try await Task.sleep(for: .milliseconds(300))
                print("Mock: registered token \(token.prefix(8))...")
            },
            unregisterToken: { _ in
                try await Task.sleep(for: .milliseconds(200))
            },
            requestPermission: {
                try await Task.sleep(for: .milliseconds(200))
                return true
            }
        )
    }
}

// MARK: - Preview

extension NotificationService {
    static var preview: NotificationService {
        NotificationService(
            registerToken: { _ in },
            unregisterToken: { _ in },
            requestPermission: { true }
        )
    }
}

// MARK: - Unimplemented

extension NotificationService {
    static var unimplemented: NotificationService {
        NotificationService(
            registerToken: { _ in fatalError("registerToken not implemented") },
            unregisterToken: { _ in fatalError("unregisterToken not implemented") },
            requestPermission: { fatalError("requestPermission not implemented") }
        )
    }
}
