import Dependencies
import DependenciesMacros
import SpritzAndBlitzDTOs
import Foundation

nonisolated extension DependencyValues {
    @DependencyEntry(liveValue: { (authedClient: AuthedClient) in
        do {
            _ = try await authedClient
                .authedGet(API.url("validate_token"))
            return true
        } catch {
            return false
        }
    })
    var getTokenIsValidClient: @Sendable (AuthedClient) async throws -> Bool = unimplemented()
}


