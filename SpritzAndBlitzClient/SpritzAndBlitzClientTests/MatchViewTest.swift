@testable import SpritzAndBlitzClient
import SpritzAndBlitzDTOs
import Testing
import ViewInspector
import SwiftUI
import Dependencies

@MainActor
@Suite
struct MatchViewTest {
    @Test
    func `submit score`() async throws {
        let navPath = Binding(wrappedValue: NavigationPath())
        let matchId = UUID()
        let authedClient = AuthedClient(sessionToken: "foo", playerName: "bar")
        let testClock = TestClock()

        let sut = withDependencies { dependencies in
            dependencies.continuousClock = testClock
        } operation: {
            MatchView(authedClient: authedClient, matchId: matchId, navPath: navPath)
        }

        // @State is only live while the view is hosted; inspect it from inside.
        try await ViewHosting.host(sut) {
            try await sut.inspection.inspect { view in
                _ = try view.find(text: "Round 1")
                #expect(try view.actualView().state.didBlitz == false)
                #expect(try view.actualView().state.score == 0)

                try view.find(ViewType.TextField.self).setInput("15")
                try view.find(ViewType.Toggle.self).tap()
                #expect(try view.actualView().state.didBlitz == true)
                #expect(try view.actualView().state.score == 15)
            }
        }
    }
    
    /*
     Steps for bug
     - Foo and Bar are in a match together
     - Foo submits score
     - Bar submits score
     - Bar is immediately taken to the next score submission screen
     - Foo remains in the waiting screen
     
     The bug here was:
     - We had one task set up
     - We cancelled the polling task on score submission
     - We now have two differen tasks for submission and polling
     */
    
    @Test
    func `two players submit score both move to next submission screen`() async throws {
        let navPath = Binding(wrappedValue: NavigationPath())
        let matchId = UUID()
        let foo = Player(authedClient: AuthedClient(sessionToken: "foo", playerName: "foo"))
        let testClock = TestClock()
        let mockMatchStatus = MatchDTO(
            id: UUID(),
            roundNumber: 1,
            currentRound: [],
            totals: [
                .init(name: "foo", score: 0),
                .init(name: "bar", score: 0),
            ],
            lastRound: nil,
            winner: nil
        )
        let status = SyncBox(mockMatchStatus)
        
        let sut = withDependencies { dependencies in
            dependencies.continuousClock = testClock
            dependencies.postScoreClient = { _, _, _ in status.value }
            dependencies.getMatchStatusClient = { _, _ in
                status.value
            }
        } operation: {
            MatchView(authedClient: foo.authedClient, matchId: matchId, navPath: navPath)
        }
        
        // @State is only live while the view is hosted; inspect it from inside.
        try await ViewHosting.host(sut) {
            try await sut.inspection.inspect { view in
                _ = try view.find(text: "Round 1")
                #expect(try view.actualView().state.didBlitz == false)
                #expect(try view.actualView().state.score == 0)
                
                // Set initial status
                await testClock.advance(by: .milliseconds(200))
                
                try view.find(ViewType.TextField.self).setInput("15")
                try view.find(ViewType.Toggle.self).tap()
                #expect(try view.actualView().state.didBlitz == true)
                #expect(try view.actualView().state.score == 15)
                
                try view.find(button: "Submit").tap()
                _ = try await view.actualView().submitTask?.value
                let newState = try view.actualView().state
                #expect(newState == .waiting)
                var matchStatus = mockMatchStatus
                matchStatus.currentRound = [
                    .init(name: "foo", score: 15)
                ]
                
                status.value = matchStatus
                await testClock.advance(by: .milliseconds(200))
                #expect(try view.actualView().state == .waiting)
                
                // Other player submits score
                // If all players submit scores, we expect the backend
                // to return an empty current round and a new round number
                matchStatus.currentRound = []
                matchStatus.roundNumber = 2
                status.value = matchStatus
                await testClock.advance(by: .milliseconds(200))
                // Should reset to next scoring view
                let state1 = try view.actualView().state
                #expect(state1 == .scoring(score: 0, didBlitz: false))
            }
        }
    }
    
    struct Player {
        let authedClient: AuthedClient
    }
}

import Foundation

/// A lock-based wrapper for synchronous thread-safe access to values.
///
/// Use this when you need synchronous access to a value across threads,
/// such as in callbacks or closures that must be Sendable.
///
/// Example:
/// ```swift
/// let flag = SyncBox(false)
/// flag.value = true  // Thread-safe write
/// let current = flag.value  // Thread-safe read
/// ```
public final class SyncBox<T>: @unchecked Sendable {
    private var storage: T
    private let lock = NSLock()
    
    /// Read or write the wrapped value in a thread-safe manner.
    public var value: T {
        get {
            lock.lock()
            defer { lock.unlock() }
            return storage
        }
        set {
            lock.lock()
            defer { lock.unlock() }
            storage = newValue
        }
    }
    
    public init(_ value: T) {
        self.storage = value
    }
    
    /// Atomically update the value with a transform closure.
    @discardableResult
    public func update<Result>(_ transform: (inout T) throws -> Result) rethrows -> Result {
        lock.lock()
        defer { lock.unlock() }
        return try transform(&storage)
    }
}
