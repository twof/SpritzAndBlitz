@testable import SpritzAndBlitzServer

import FluentKit
import Testing
import Vapor

@Suite("Migration Tests", .withApp())
struct MigrationTests {
    struct FailingMigration: AsyncMigration {
        struct Boom: Error {}
        func prepare(on database: any Database) async throws { throw Boom() }
        func revert(on database: any Database) async throws {}
    }

    @Test func `failed migration aborts boot`() async throws {
        let handler = try MigrateLifecycleHandler(databases: databases, migrations: FailingMigration())
        await #expect(throws: (any Error).self) {
            try await handler.willBoot(app)
        }
    }
}
