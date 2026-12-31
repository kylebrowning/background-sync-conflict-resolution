import Fluent
import LandmarksShared
import Vapor

extension ReservationSyncPayload: @retroactive Content {}

struct ReservationController: RouteCollection {
    func boot(routes: RoutesBuilder) throws {
        let reservations = routes.grouped("reservations").grouped(JWTAuthMiddleware())
        reservations.get(use: index)
        reservations.put("sync", ":id", use: sync)
    }

    @Sendable
    func index(req: Request) async throws -> [ReservationSyncPayload] {
        let user = try req.auth.require(AuthenticatedUser.self)
        return try await Reservation.query(on: req.db)
            .filter(\.$user.$id == user.id)
            .all()
            .map { $0.toPayload() }
    }

    /// Creates or updates a reservation.
    /// Returns 409 if the server has a change that the device did not see.
    @Sendable
    func sync(req: Request) async throws -> ReservationSyncPayload {
        let user = try req.auth.require(AuthenticatedUser.self)
        let input = try req.content.decode(ReservationSyncPayload.self)
        guard req.parameters.get("id") == input.id else {
            throw Abort(.badRequest, reason: "The ID in the path and the ID in the body are different")
        }

        let existing = try await Reservation.find(input.id, on: req.db)
        if let existing, existing.$user.id != user.id {
            throw Abort(.notFound)
        }
        if let existing, existing.updatedAt > (input.updatedAt ?? .distantPast) {
            throw Abort(.conflict, reason: "The reservation changed on the server")
        }

        let reservation = existing ?? Reservation(userID: user.id)
        reservation.apply(input)
        try await reservation.save(on: req.db)
        return reservation.toPayload()
    }
}
