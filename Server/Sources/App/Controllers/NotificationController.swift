import Fluent
import LandmarksShared
import Vapor

struct NotificationController: RouteCollection {
    func boot(routes: RoutesBuilder) throws {
        let notifications = routes.grouped("notifications")
        let protected = notifications.grouped(JWTAuthMiddleware())

        protected.post("register", use: registerDevice)
        protected.delete("unregister", ":token", use: unregisterDevice)
        protected.post("send", use: sendNotification)
    }

    @Sendable
    func registerDevice(req: Request) async throws -> HTTPStatus {
        let user = try req.auth.require(AuthenticatedUser.self)
        let input = try req.content.decode(DeviceRegistrationInput.self)

        // Upsert: update if token exists, create if not
        if let existing = try await DeviceToken.query(on: req.db)
            .filter(\.$token == input.token)
            .first() {
            existing.$user.id = user.id
            existing.platform = input.platform
            try await existing.save(on: req.db)
        } else {
            let deviceToken = DeviceToken(
                token: input.token,
                platform: input.platform,
                userID: user.id
            )
            try await deviceToken.save(on: req.db)
        }

        return .ok
    }

    @Sendable
    func unregisterDevice(req: Request) async throws -> HTTPStatus {
        let user = try req.auth.require(AuthenticatedUser.self)
        let token = try req.parameters.require("token")

        try await DeviceToken.query(on: req.db)
            .filter(\.$token == token)
            .filter(\.$user.$id == user.id)
            .delete()

        return .noContent
    }

    @Sendable
    func sendNotification(req: Request) async throws -> HTTPStatus {
        let payload = try req.content.decode(PushNotificationPayload.self)

        // In production, you'd use APNSwift here to send to Apple's push servers.
        // For this example, we log the notification and return success.
        req.logger.info("Would send push: \(payload.title) - \(payload.body)")

        let tokens = try await DeviceToken.query(on: req.db).all()
        req.logger.info("Would notify \(tokens.count) devices")

        return .ok
    }
}
