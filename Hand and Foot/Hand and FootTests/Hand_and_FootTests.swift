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

    /// Score-entry views keep a local draft of the score on screen and reload
    /// it when `resetRevision` changes. Without that signal, clearing the game
    /// while a player's entry is displayed leaves the old draft visible and the
    /// next edit saves it back.
    @Test func resetGameSignalsScoreDraftsToReload() {
        let alice = Player(name: "Alice", initials: "A")
        let game = GameState(players: [alice])
        game.update(score: RoundScore(roundIndex: 0, redCanastas: 2, cardPoints: 400), for: alice)
        let revisionBeforeReset = game.resetRevision

        // Round 0 / first player is already selected, so nothing else changes.
        game.resetGame()

        #expect(game.resetRevision != revisionBeforeReset)
        let reloaded = game.score(for: alice, round: 0)
        #expect(reloaded.redCanastas == 0)
        #expect(reloaded.cardPoints == 0)
        #expect(reloaded.total(using: .default) == 0)
        #expect(game.validationMessages.isEmpty)
    }

    @Test func clearScoresSignalsScoreDraftsToReload() {
        let alice = Player(name: "Alice", initials: "A")
        let game = GameState(players: [alice])
        game.update(score: RoundScore(roundIndex: 1, cardPoints: 250), for: alice)
        let revisionBeforeClear = game.resetRevision

        game.clearScores()

        #expect(game.resetRevision != revisionBeforeClear)
        #expect(game.score(for: alice, round: 1).cardPoints == 0)
        #expect(game.total(for: alice) == 0)
    }

    @Test func ordinaryScoreUpdatesDoNotSignalAReset() {
        let alice = Player(name: "Alice", initials: "A")
        let game = GameState(players: [alice])
        let revision = game.resetRevision

        game.update(score: RoundScore(roundIndex: 0, cardPoints: 100), for: alice)
        _ = game.score(for: alice, round: 3)

        #expect(game.resetRevision == revision)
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

/// The privacy manifest ships in the app and declares what the App Store needs.
struct PrivacyManifestTests {
    @Test func theAppCarriesItsPrivacyManifest() throws {
        let bundle = Bundle(for: GameSettingsStore.self)
        let url = try #require(bundle.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"), "PrivacyInfo.xcprivacy is in the app")
        let manifest = try #require(
            try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        #expect(manifest["NSPrivacyTracking"] as? Bool == false)
        #expect(manifest["NSPrivacyTrackingDomains"] == nil, "an empty list can be rejected (ITMS-91064)")
        #expect((manifest["NSPrivacyCollectedDataTypes"] as? [Any])?.isEmpty == true)
        let apis = try #require(manifest["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let defaults = try #require(apis.first { $0["NSPrivacyAccessedAPIType"] as? String == "NSPrivacyAccessedAPICategoryUserDefaults" },
                                    "UserDefaults holds the settings, so its reason is declared")
        #expect(defaults["NSPrivacyAccessedAPITypeReasons"] as? [String] == ["CA92.1"])
    }
}
