//
//  GameSettings.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import Foundation
import Observation

/// Encapsulates all configurable scoring values for the game.
struct GameSettings: Codable, Equatable, Sendable {
    var redCanastaPoints: Int
    var blackCanastaPoints: Int
    var redThreeCanastaBonus: Int
    var redThreePenalty: Int
    var blackThreePenalty: Int
    var goOutBonus: Int
    var manualAdjustmentStep: Int
    var initialMeldRequirements: [Int]

    static let `default` = GameSettings(
        redCanastaPoints: 500,
        blackCanastaPoints: 300,
        redThreeCanastaBonus: 300,
        redThreePenalty: -500,
        blackThreePenalty: -300,
        goOutBonus: 500,
        manualAdjustmentStep: 100,
        initialMeldRequirements: [60, 90, 120, 150]
    )
}

/// Handles persistence of `GameSettings` using `UserDefaults`.
@MainActor
@Observable
final class GameSettingsStore {
    var settings: GameSettings {
        didSet { persist() }
    }

    private let defaults: UserDefaults
    private let storageKey = "game.settings.v1"
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: storageKey),
           let decoded = try? decoder.decode(GameSettings.self, from: data) {
            settings = decoded
        } else {
            settings = .default
        }
    }

    private func persist() {
        guard let data = try? encoder.encode(settings) else { return }
        defaults.set(data, forKey: storageKey)
    }

    func reset() {
        settings = .default
    }
}

