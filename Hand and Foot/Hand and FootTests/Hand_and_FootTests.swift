//
//  Hand_and_FootTests.swift
//  Hand and FootTests
//
//  Created by Zachary Heusinkveld on 12/1/25.
//

import Foundation
import Testing
@testable import Hand_and_Foot

@MainActor
struct ScoringTests {

    @Test func roundTotalUsesDefaultSettings() {
        let score = RoundScore(
            roundIndex: 0,
            redCanastas: 2,
            redCanastasWithRedThrees: 1,
            blackCanastas: 1,
            cardPoints: 250,
            manualAdjustment: -100,
            wentOut: true,
            stuckRedThrees: 1,
            stuckBlackThrees: 1
        )
        // 2×500 + 1×300 + 1×300 + 250 − 100 + 500 − 500 − 300
        #expect(score.total(using: .default) == 1450)
    }

    @Test func redThreeBonusIsCappedAtRedCanastas() {
        let score = RoundScore(roundIndex: 0, redCanastas: 1, redCanastasWithRedThrees: 3)
        #expect(score.sanitizedRedThreeCount == 1)
        #expect(score.total(using: .default) == 800)
        #expect(score.validationErrors().map(\.message) == ["Red 3 modifiers cannot exceed red canastas."])
    }

    @Test func gameStateTotalsAndLeaderboard() {
        let alice = Player(name: "Alice", initials: "A")
        let bob = Player(name: "Bob", initials: "B")
        let game = GameState(players: [alice, bob])

        game.update(score: RoundScore(roundIndex: 0, cardPoints: 100), for: alice)
        game.update(score: RoundScore(roundIndex: 1, cardPoints: 50), for: alice)
        game.update(score: RoundScore(roundIndex: 0, blackCanastas: 1), for: bob)

        #expect(game.total(for: alice) == 150)
        #expect(game.total(for: bob) == 300)
        #expect(game.leaderboard().map(\.player) == [bob, alice])
    }

    @Test func changingSettingsRecalculatesTotals() {
        let alice = Player(name: "Alice", initials: "A")
        let game = GameState(players: [alice])
        game.update(score: RoundScore(roundIndex: 0, redCanastas: 1), for: alice)

        var settings = GameSettings.default
        settings.redCanastaPoints = 700
        game.set(settings: settings)

        #expect(game.total(for: alice) == 700)
    }

    @Test func resetGameClearsScoresAndReturnsToFirstRound() {
        let alice = Player(name: "Alice", initials: "A")
        let game = GameState(players: [alice])
        game.update(score: RoundScore(roundIndex: 2, cardPoints: 400), for: alice)
        game.currentRound = 2

        game.resetGame()

        #expect(game.total(for: alice) == 0)
        #expect(game.currentRound == 0)
        #expect(game.selectedPlayerID == alice.id)
    }

    @Test func settingsStorePersistsAndResets() throws {
        let suiteName = "HandAndFootTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = GameSettingsStore(defaults: defaults)
        store.settings.goOutBonus = 750
        #expect(GameSettingsStore(defaults: defaults).settings.goOutBonus == 750)

        store.reset()
        #expect(GameSettingsStore(defaults: defaults).settings == .default)
    }
}
