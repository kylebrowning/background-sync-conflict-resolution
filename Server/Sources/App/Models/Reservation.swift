import Fluent
import LandmarksShared
import Vapor

final class Reservation: Model, @unchecked Sendable {
    static let schema = "reservations"

    @ID(custom: .id, generatedBy: .user)
    var id: UUID?

    @Parent(key: "user_id")
    var user: User

    @Field(key: "landmark_id")
    var landmarkID: UUID

    @Field(key: "date")
    var date: Date

    @Field(key: "party_size")
    var partySize: Int

    @Field(key: "notes")
    var notes: String

    @Field(key: "updated_at")
    var updatedAt: Date

    init() { }

    init(userID: UUID) {
        $user.id = userID
    }

    /// Copies the values from the app and sets a new change time.
    func apply(_ payload: ReservationSyncPayload) {
        id = payload.id
        landmarkID = payload.landmarkID
        date = payload.date
        partySize = payload.partySize
        notes = payload.notes

        // ISO 8601 dates in the JSON have no fractions of a second.
        // Store whole seconds, so that the value is equal after a round trip.
        updatedAt = Date(timeIntervalSince1970: Date().timeIntervalSince1970.rounded(.down))
    }

    func toPayload() -> ReservationSyncPayload {
        ReservationSyncPayload(
            id: id!,
            landmarkID: landmarkID,
            date: date,
            partySize: partySize,
            notes: notes,
            updatedAt: updatedAt
        )
    }
}
