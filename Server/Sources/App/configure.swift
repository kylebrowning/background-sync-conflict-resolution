import Fluent
import FluentSQLiteDriver
import JWT
import Vapor

public func configure(_ app: Application) async throws {
    app.databases.use(.sqlite(.file("db.sqlite")), as: .sqlite)

    // Clear default error middleware and use our custom one
    app.middleware = .init()
    app.middleware.use(CustomErrorMiddleware())

    // Configure JWT signing key
    let signingKey = Environment.get("JWT_SECRET") ?? "dev-only-secret-at-least-32-bytes-long"
    await app.jwt.keys.add(hmac: HMACKey(from: signingKey), digestAlgorithm: .sha256)

    // Register migrations
    app.migrations.add(CreateLandmark())
    app.migrations.add(SeedLandmarks())
    app.migrations.add(CreateUser())
    app.migrations.add(CreateDeviceToken())
    app.migrations.add(CreateReservation())
    app.migrations.add(AddTimestamps())

    try await app.autoMigrate()

    try routes(app)
}
