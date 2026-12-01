import Dependencies
import DependenciesMacros
import SpritzAndBlitzDTOs
import Foundation

nonisolated extension DependencyValues {
    @DependencyEntry(liveValue: { (authedClient: AuthedClient, matchId: UUID, roundScoreDto: RoundScoreDTO) in
        let url = API.url("match/\(matchId.uuidString)/score")
        let data = try await authedClient.authedPost(url, content: roundScoreDto)
        return try JSONDecoder().decode(MatchDTO.self, from: data)
    })
    var postScoreClient: @Sendable (AuthedClient, UUID, RoundScoreDTO) async throws -> MatchDTO = unimplemented()
}

