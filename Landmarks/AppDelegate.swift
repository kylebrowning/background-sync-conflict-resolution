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
    var landmarkService: LandmarkService?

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
        // Do not show a banner for the landmark that is on the screen
        if let id = landmarkID(from: notification), navigator?.isViewingLandmark(id: id) == true {
            return [.sound]
        }
        return [.banner, .badge, .sound]
    }

    // MARK: - Notification Tap

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        guard let id = landmarkID(from: response.notification),
              let landmark = try? await landmarkService?.fetchLandmark(id) else {
            return
        }
        navigator?.navigate(to: .landmarks(.detail(landmark)))
    }

    /// The server puts the deep link next to `aps` in the payload.
    private func landmarkID(from notification: UNNotification) -> String? {
        let userInfo = notification.request.content.userInfo
        guard userInfo["deep_link_type"] as? String == "landmark" else { return nil }
        return userInfo["deep_link_id"] as? String
    }
}
