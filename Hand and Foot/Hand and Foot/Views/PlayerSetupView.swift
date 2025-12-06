//
//  PlayerSetupView.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI

struct PlayerSetupView: View {
    @ObservedObject var gameState: GameState
    @State private var forms: [PlayerForm]
    @State private var playerCount: Int
    @State private var errorMessage: String?
    @Environment(\.theme) private var theme

    init(gameState: GameState) {
        self.gameState = gameState
        let initialForms = PlayerSetupView.prepareForms(from: gameState.players)
        _forms = State(initialValue: initialForms)
        _playerCount = State(initialValue: initialForms.count)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Player Setup")
                    .font(.largeTitle.weight(.bold))

                Picker("Mode", selection: $gameState.gameMode) {
                    ForEach(GameState.GameMode.allCases, id: \.self) { mode in
                        Text(mode == .individual ? "Individuals" : "Teams")
                            .tag(mode)
                    }
                }
                .pickerStyle(.segmented)

                Stepper(value: $playerCount, in: 2...8, step: 1) {
                    Text("Players: \(playerCount)")
                        .font(.title3.weight(.semibold))
                }
                .onChange(of: playerCount) { _, newValue in
                    adjustForms(to: newValue)
                }

                VStack(alignment: .leading, spacing: 16) {
                    ForEach(forms.indices, id: \.self) { index in
                        VStack(alignment: .leading, spacing: 12) {
                            TextInput(
                                title: "Name",
                                placeholder: "Player name",
                                text: Binding(
                                    get: { forms[index].name },
                                    set: { newValue in
                                        forms[index].name = newValue
                                    }
                                ),
                                errorMessage: nil
                            )
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(theme.cardBackgroundColor)
                                .shadow(color: theme.shadowColor, radius: 4, x: 0, y: 2)
                        )
                    }
                }

                if let errorMessage {
                    InlineErrorBadge(message: errorMessage)
                }

                ActionButton(title: "Save Players", action: savePlayers, style: .primary)
            }
            .padding()
        }
    }

    private func adjustForms(to count: Int) {
        if count > forms.count {
            let difference = count - forms.count
            let startIndex = forms.count
            let newForms = (0..<difference).map { offset -> PlayerForm in
                let index = startIndex + offset
                let name = "Player \(index + 1)"
                return PlayerForm(name: name, initials: name.generateInitials)
            }
            forms.append(contentsOf: newForms)
        } else if count < forms.count {
            forms = Array(forms.prefix(count))
        }
    }

    private func savePlayers() {
        let trimmed = forms.map { $0.trimmed() }
        guard trimmed.allSatisfy({ !$0.name.isEmpty }) else {
            errorMessage = "All players need a name."
            return
        }
        errorMessage = nil
        let players = trimmed.map { $0.convertToPlayer() }
        gameState.update(players: players)
    }
    
    private static func prepareForms(from players: [Player]) -> [PlayerForm] {
        if players.isEmpty {
            return (0..<4).map { index in
                let name = "Player \(index + 1)"
                return PlayerForm(name: name, initials: generateInitials(from: name))
            }
        } else {
            return players.map { player in
                PlayerForm(id: player.id, name: player.name, initials: generateInitials(from: player.name))
            }
        }
    }
    
    private static func generateInitials(from name: String) -> String {
        let words = name.split(separator: " ").map { String($0) }
        guard !words.isEmpty else { return "" }
        
        let maxWords = min(words.count, 3)
        let initials = words.prefix(maxWords).compactMap { word -> String? in
            guard let firstChar = word.first else { return nil }
            return String(firstChar).uppercased()
        }
        
        return initials.joined()
    }
}

private struct PlayerForm: Identifiable {
    let id: UUID
    var name: String
    var initials: String

    init(id: UUID = UUID(), name: String, initials: String) {
        self.id = id
        self.name = name
        self.initials = initials
    }

    func trimmed() -> PlayerForm {
        PlayerForm(id: id, name: name.trimmingCharacters(in: .whitespacesAndNewlines), initials: initials.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    func convertToPlayer() -> Player {
        Player(id: id, name: name, initials: initials)
    }
}

extension String {
    var generateInitials: String {
        let words = self.split(separator: " ").map { String($0) }
        guard !words.isEmpty else { return "" }

        let maxWords = min(words.count, 3)
        let initials = words.prefix(maxWords).compactMap { word -> String? in
            guard let firstChar = word.first else { return nil }
            return String(firstChar).uppercased()
        }

        return initials.joined()
    }
}
