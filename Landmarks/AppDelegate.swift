//
//  AppDelegate.swift
//  Landmarks
//
//  Handles push notification registration and incoming notifications.
//  Uses the Navigator for deep linking from notification taps.
//

import UIKit
import UserNotifications
import LandmarksShared

class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    var navigator: Navigator?
    var notificationService: NotificationService?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    // MARK: - Token Registration

    func application(
        _ application: UIApplication,
        didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        let token = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
        Task {
            try? await notificationService?.registerToken(token)
        }
    }

    func application(
        _ application: UIApplication,
        didFailToRegisterForRemoteNotificationsWithError error: Error
    ) {
        print("Push registration failed: \(error.localizedDescription)")
    }

    // MARK: - Foreground Notification

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .badge, .sound]
    }

    // MARK: - Notification Tap

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let userInfo = response.notification.request.content.userInfo

        guard let landmarkId = userInfo["landmarkId"] as? String,
              let id = UUID(uuidString: landmarkId) else {
            return
        }

        // Use the navigator to deep link to the landmark
        await MainActor.run {
            if let landmark = Landmark.sampleData.first(where: { $0.id == id }) {
                navigator?.navigate(to: .landmarks(.detail(landmark)))
            }
        }
    }
}
