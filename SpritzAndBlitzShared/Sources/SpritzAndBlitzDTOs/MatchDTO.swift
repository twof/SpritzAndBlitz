#if canImport(FoundationEssentials)
public import FoundationEssentials
#else
public import Foundation
#endif

public struct MatchDTO: Codable, Sendable, Equatable, Hashable {
    public let id: UUID
    public var roundNumber: Int
    public var currentRound: [UserMatchStatus]
    public var totals: [UserMatchStatus]
    public var lastRound: [UserMatchStatus]?
    public var winner: UserMatchStatus?

    public init(
        id: UUID,
        roundNumber: Int,
        currentRound: [UserMatchStatus],
        totals: [UserMatchStatus],
        lastRound: [UserMatchStatus]?,
        winner: UserMatchStatus?
    ) {
        self.id = id
        self.roundNumber = roundNumber
        self.currentRound = currentRound
        self.totals = totals
        self.lastRound = lastRound
        self.winner = winner
    }
}

extension MatchDTO {
    public struct UserMatchStatus: Codable, Sendable, Equatable, Hashable {
        public let name: String
        public let score: Int

        public init(name: String, score: Int) {
            self.name = name
            self.score = score
        }
    }
}
