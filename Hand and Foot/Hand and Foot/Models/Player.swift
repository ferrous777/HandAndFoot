//
//  Player.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import Foundation

struct Player: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    var name: String
    var initials: String

    init(id: UUID = UUID(), name: String, initials: String) {
        self.id = id
        self.name = name
        self.initials = initials
    }

    static func placeholder(index: Int) -> Player {
        let letter = Character(UnicodeScalar(65 + (index % 26)) ?? "X")
        return Player(name: "Player \(index + 1)", initials: String(letter))
    }
}






