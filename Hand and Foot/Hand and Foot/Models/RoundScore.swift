//
//  RoundScore.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import Foundation

struct RoundScore: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var roundIndex: Int
    var redCanastas: Int
    var redCanastasWithRedThrees: Int
    var blackCanastas: Int
    var cardPoints: Int
    var manualAdjustment: Int
    var wentOut: Bool
    var stuckRedThrees: Int
    var stuckBlackThrees: Int

    init(
        id: UUID = UUID(),
        roundIndex: Int,
        redCanastas: Int = 0,
        redCanastasWithRedThrees: Int = 0,
        blackCanastas: Int = 0,
        cardPoints: Int = 0,
        manualAdjustment: Int = 0,
        wentOut: Bool = false,
        stuckRedThrees: Int = 0,
        stuckBlackThrees: Int = 0
    ) {
        self.id = id
        self.roundIndex = roundIndex
        self.redCanastas = redCanastas
        self.redCanastasWithRedThrees = redCanastasWithRedThrees
        self.blackCanastas = blackCanastas
        self.cardPoints = cardPoints
        self.manualAdjustment = manualAdjustment
        self.wentOut = wentOut
        self.stuckRedThrees = stuckRedThrees
        self.stuckBlackThrees = stuckBlackThrees
    }

    static func empty(roundIndex: Int) -> RoundScore {
        RoundScore(roundIndex: roundIndex)
    }

    var sanitizedRedThreeCount: Int {
        max(0, min(redCanastasWithRedThrees, redCanastas))
    }

    func total(using settings: GameSettings) -> Int {
        let redPoints = redCanastas * settings.redCanastaPoints
        let blackPoints = blackCanastas * settings.blackCanastaPoints
        let redThreeBonus = sanitizedRedThreeCount * settings.redThreeCanastaBonus
        let redThreePenaltyTotal = stuckRedThrees * settings.redThreePenalty
        let blackThreePenaltyTotal = stuckBlackThrees * settings.blackThreePenalty
        let goOutPoints = wentOut ? settings.goOutBonus : 0

        return redPoints
        + blackPoints
        + redThreeBonus
        + cardPoints
        + manualAdjustment
        + goOutPoints
        + redThreePenaltyTotal
        + blackThreePenaltyTotal
    }

    func validationErrors() -> [ValidationMessage] {
        var messages: [ValidationMessage] = []
        if redCanastas < 0 || blackCanastas < 0 {
            messages.append(.init(message: "Canasta counts cannot be negative."))
        }
        if redCanastasWithRedThrees < 0 {
            messages.append(.init(message: "Red 3 modifier cannot be negative."))
        }
        if redCanastasWithRedThrees > redCanastas {
            messages.append(.init(message: "Red 3 modifiers cannot exceed red canastas."))
        }
        return messages
    }
}

struct ValidationMessage: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var message: String

    init(id: UUID = UUID(), message: String) {
        self.id = id
        self.message = message
    }

    static func == (lhs: ValidationMessage, rhs: ValidationMessage) -> Bool {
        lhs.message == rhs.message
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(message)
    }
}

