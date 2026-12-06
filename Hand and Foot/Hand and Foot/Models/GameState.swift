//
//  GameState.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import Foundation
import Combine

@MainActor
final class GameState: ObservableObject {
    enum GameMode: String, CaseIterable, Codable {
        case individual
        case team
    }

    struct LeaderboardEntry: Identifiable, Hashable {
        let id: UUID
        let player: Player
        let totalScore: Int
    }

    @Published var players: [Player]
    @Published var gameMode: GameMode
    @Published private var roundScores: [UUID: [RoundScore]]
    @Published var currentRound: Int
    @Published var selectedPlayerID: UUID?
    @Published var validationMessages: [ValidationMessage]
    let maxRounds: Int

    private(set) var settings: GameSettings {
        didSet {
            recalculateTotals()
        }
    }

    private var playerTotals: [UUID: Int]

    init(
        players initialPlayers: [Player] = [],
        gameMode: GameMode = .individual,
        settings: GameSettings? = nil,
        maxRounds: Int = 4
    ) {
        self.players = initialPlayers
        self.gameMode = gameMode
        self.settings = settings ?? GameSettings.default
        self.maxRounds = maxRounds
        self.roundScores = [:]
        self.currentRound = 0
        self.validationMessages = []
        self.playerTotals = [:]
        self.selectedPlayerID = initialPlayers.first?.id

        if initialPlayers.isEmpty {
            let placeholders = (0..<4).map { Player.placeholder(index: $0) }
            update(players: placeholders)
        }
    }

    func set(settings newSettings: GameSettings) {
        settings = newSettings
    }

    func score(for player: Player, round: Int) -> RoundScore {
        guard round < maxRounds else { return RoundScore.empty(roundIndex: round) }
        var playerArray = roundScores[player.id] ?? []
        ensureRoundsExist(for: player.id, atLeast: round + 1)
        playerArray = roundScores[player.id] ?? []
        return playerArray[safe: round] ?? RoundScore.empty(roundIndex: round)
    }

    func update(score: RoundScore, for player: Player) {
        ensureRoundsExist(for: player.id, atLeast: score.roundIndex + 1)
        roundScores[player.id]?[score.roundIndex] = score
        processValidation(for: score)
        recalculateTotals()
    }

    func update(players newPlayers: [Player]) {
        players = newPlayers
        selectedPlayerID = newPlayers.first?.id
        recalculateTotals()
    }

    func total(for player: Player) -> Int {
        playerTotals[player.id] ?? 0
    }

    func leaderboard() -> [LeaderboardEntry] {
        players.map { player in
            LeaderboardEntry(id: player.id, player: player, totalScore: total(for: player))
        }
        .sorted { $0.totalScore > $1.totalScore }
    }

    func clearScores() {
        roundScores = [:]
        validationMessages = []
        playerTotals = [:]
    }
    
    func resetGame() {
        roundScores = [:]
        validationMessages = []
        playerTotals = [:]
        currentRound = 0
        selectedPlayerID = players.first?.id
    }

    private func ensureRoundsExist(for playerID: UUID, atLeast count: Int) {
        var playerArray = roundScores[playerID] ?? []
        if playerArray.count < count {
            for index in playerArray.count..<count {
                playerArray.append(.empty(roundIndex: index))
            }
            roundScores[playerID] = playerArray
        }
    }

    private func processValidation(for score: RoundScore) {
        validationMessages = score.validationErrors()
    }

    private func recalculateTotals() {
        var totals: [UUID: Int] = [:]
        for player in players {
            let sum = (roundScores[player.id] ?? [])
                .map { $0.total(using: settings) }
                .reduce(0, +)
            totals[player.id] = sum
        }
        playerTotals = totals
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        guard indices.contains(index) else { return nil }
        return self[index]
    }
}



