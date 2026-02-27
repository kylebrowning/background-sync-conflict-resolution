import Fluent

struct AddTimestamps: AsyncMigration {
    func prepare(on database: Database) async throws {
        try await database.schema("landmarks")
            .field("created_at", .datetime)
            .field("updated_at", .datetime)
            .update()
    }

    func revert(on database: Database) async throws {
        try await database.schema("landmarks")
            .deleteField("created_at")
            .deleteField("updated_at")
            .update()
    }
}
