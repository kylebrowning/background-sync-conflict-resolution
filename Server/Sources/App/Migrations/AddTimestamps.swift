import Fluent

struct AddTimestamps: AsyncMigration {
    func prepare(on database: Database) async throws {
        // SQLite can add only one column in each statement.
        try await database.schema("landmarks").field("created_at", .datetime).update()
        try await database.schema("landmarks").field("updated_at", .datetime).update()
    }

    func revert(on database: Database) async throws {
        try await database.schema("landmarks").deleteField("created_at").update()
        try await database.schema("landmarks").deleteField("updated_at").update()
    }
}
