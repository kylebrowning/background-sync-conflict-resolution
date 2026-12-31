import Fluent

struct CreateReservation: AsyncMigration {
    func prepare(on database: Database) async throws {
        try await database.schema("reservations")
            .id()
            .field("user_id", .uuid, .required, .references("users", "id", onDelete: .cascade))
            .field("landmark_id", .uuid, .required)
            .field("date", .datetime, .required)
            .field("party_size", .int, .required)
            .field("notes", .string, .required)
            .field("updated_at", .datetime, .required)
            .create()
    }

    func revert(on database: Database) async throws {
        try await database.schema("reservations").delete()
    }
}
