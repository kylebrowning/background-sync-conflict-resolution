@testable import App
import LandmarksShared
import JWT
import XCTVapor

final class ReservationSyncTests: XCTestCase {
    /// The server must reject a push from a device that did not see the last change.
    func testStalePushReturnsConflict() async throws {
        let app = try await Application.make(.testing)
        try await configure(app)

        let user = User(email: "\(UUID())@example.com", passwordHash: "")
        try await user.save(on: app.db)
        let token = try await app.jwt.keys.sign(UserPayload(
            subject: .init(value: user.requireID().uuidString),
            expiration: .init(value: Date().addingTimeInterval(60))
        ))
        let headers: HTTPHeaders = ["Authorization": "Bearer \(token)"]

        try await app.test(.GET, "reservations") { res async in
            XCTAssertEqual(res.status, .unauthorized)
        }

        let id = UUID()
        func payload(_ notes: String, updatedAt: Date?) -> ReservationSyncPayload {
            ReservationSyncPayload(
                id: id, landmarkID: UUID(), date: Date(), partySize: 2, notes: notes, updatedAt: updatedAt
            )
        }

        var saved: ReservationSyncPayload?
        try await app.test(.PUT, "reservations/sync/\(id)", headers: headers, beforeRequest: { req in
            try req.content.encode(payload("first", updatedAt: nil))
        }) { res async throws in
            XCTAssertEqual(res.status, .ok)
            saved = try res.content.decode(ReservationSyncPayload.self)
        }

        try await app.test(.PUT, "reservations/sync/\(id)", headers: headers, beforeRequest: { req in
            try req.content.encode(payload("stale", updatedAt: nil))
        }) { res async in
            XCTAssertEqual(res.status, .conflict)
        }

        try await app.test(.PUT, "reservations/sync/\(id)", headers: headers, beforeRequest: { req in
            try req.content.encode(payload("current", updatedAt: saved?.updatedAt))
        }) { res async in
            XCTAssertEqual(res.status, .ok)
        }

        try await user.delete(on: app.db)
        try await Reservation.find(id, on: app.db)?.delete(on: app.db)
        try await app.asyncShutdown()
    }
}
