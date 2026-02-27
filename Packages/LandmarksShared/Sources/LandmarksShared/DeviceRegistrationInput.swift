import Foundation

/// Shared payload for registering a device token with the server.
public struct DeviceRegistrationInput: Codable, Hashable, Sendable {
    public let token: String
    public let platform: String

    public init(token: String, platform: String = "ios") {
        self.token = token
        self.platform = platform
    }
}

/// Payload the server sends as a push notification.
public struct PushNotificationPayload: Codable, Hashable, Sendable {
    public let title: String
    public let body: String
    public let landmarkId: String?

    public init(title: String, body: String, landmarkId: String? = nil) {
        self.title = title
        self.body = body
        self.landmarkId = landmarkId
    }
}
