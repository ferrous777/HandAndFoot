//
//  ScoreEntryView.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI

struct ScoreEntryView: View {
    @ObservedObject var gameState: GameState
    @ObservedObject var settingsStore: GameSettingsStore
    @State private var workingScore: RoundScore
    @State private var showErrors: Bool = false
    @State private var isLoadingScore = false

    init(gameState: GameState, settingsStore: GameSettingsStore) {
        self.gameState = gameState
        self.settingsStore = settingsStore
        _workingScore = State(initialValue: .empty(roundIndex: 0))
    }

    var body: some View {
        VStack(spacing: 24) {
            RoundSelector(
                rounds: Array(1...gameState.maxRounds),
                selection: $gameState.currentRound,
                meldRequirements: settingsStore.settings.initialMeldRequirements
            )

            PlayerSelector(
                players: gameState.players,
                selectedID: $gameState.selectedPlayerID,
                currentGameIndex: gameState.currentRound
            )

            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        Color.clear
                            .frame(height: 0)
                            .id("top")
                        
                        Card {
                            canastaSection
                        }
                        
                        Card {
                            modifiersSection
                        }
                        
                        Card {
                            pointsSection
                        }
                        
                        Card {
                            GoOutToggle(isOn: $workingScore.wentOut)
                        }
                        
                        ScoreSummaryCard(score: workingScore, settings: settingsStore.settings)
                        
                        Card {
                            ActionButton(title: "Save Round", action: persistScore, style: .primary)
                        }
                        
                        if !gameState.validationMessages.isEmpty {
                            InlineErrorBadge(message: gameState.validationMessages.map(\.message).joined(separator: "\n"))
                        }
                    }
                    .padding(.horizontal)
                }
                .onChange(of: gameState.currentRound) { _, _ in
                    loadScore()
                    withAnimation {
                        proxy.scrollTo("top", anchor: .top)
                    }
                }
                .onChange(of: gameState.selectedPlayerID) { _, _ in
                    loadScore()
                    withAnimation {
                        proxy.scrollTo("top", anchor: .top)
                    }
                }
            }
        }
        .onAppear(perform: loadScore)
        .onChange(of: workingScore) { _, _ in
            persistScore()
        }
        .sheet(isPresented: $showErrors) {
            ErrorModal(messages: gameState.validationMessages) {
                showErrors = false
            }
        }
    }

    private var canastaSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Canastas")
                .font(.title3.weight(.semibold))
            NumberInput(
                title: "Red Canastas",
                subtitle: "Clean canastas without wilds",
                value: Binding(
                    get: { workingScore.redCanastas },
                    set: { newValue in
                        workingScore.redCanastas = max(0, newValue)
                        workingScore.redCanastasWithRedThrees = min(workingScore.redCanastasWithRedThrees, workingScore.redCanastas)
                    }
                ),
                step: 1,
                minimum: 0
            )
            NumberInput(
                title: "Black Canastas",
                subtitle: "Mixed canastas with wilds",
                value: $workingScore.blackCanastas,
                step: 1,
                minimum: 0
            )
        }
    }

    private var modifiersSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Modifiers")
                .font(.title3.weight(.semibold))
            NumberInput(
                title: "Red 3 Bonuses",
                subtitle: "Must be ≤ red canastas",
                value: Binding(
                    get: { workingScore.redCanastasWithRedThrees },
                    set: { newValue in
                        let clamped = min(max(0, newValue), workingScore.redCanastas)
                        workingScore.redCanastasWithRedThrees = clamped
                    }
                ),
                step: 1,
                minimum: 0,
                maximum: workingScore.redCanastas
            )
            NumberInput(
                title: "Stuck Red 3s",
                subtitle: "Negative penalty",
                value: $workingScore.stuckRedThrees,
                step: 1,
                minimum: 0
            )
            NumberInput(
                title: "Stuck Black 3s",
                subtitle: "Negative penalty",
                value: $workingScore.stuckBlackThrees,
                step: 1,
                minimum: 0
            )
        }
    }

    private var pointsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Points")
                .font(.title3.weight(.semibold))
            NumberInput(
                title: "Card Points",
                subtitle: "Counted meld points",
                value: $workingScore.cardPoints,
                step: 50,
                minimum: 0
            )
            NumberInput(
                title: "Manual Adjustment",
                subtitle: "Use for unusual penalties or bonuses",
                value: $workingScore.manualAdjustment,
                step: settingsStore.settings.manualAdjustmentStep
            )
        }
    }

    private func loadScore() {
        guard let player = selectedPlayer else { return }
        isLoadingScore = true
        var score = gameState.score(for: player, round: gameState.currentRound)
        score.roundIndex = gameState.currentRound
        workingScore = score
        DispatchQueue.main.async {
            isLoadingScore = false
        }
    }

    private func persistScore() {
        guard !isLoadingScore else { return }
        guard let player = selectedPlayer else { return }
        workingScore.roundIndex = gameState.currentRound
        gameState.update(score: workingScore, for: player)
        if gameState.validationMessages.isEmpty == false {
            showErrors = true
        }
    }

    private var selectedPlayer: Player? {
        if let id = gameState.selectedPlayerID {
            return gameState.players.first(where: { $0.id == id })
        }
        return gameState.players.first
    }
}

