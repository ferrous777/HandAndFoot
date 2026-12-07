//
//  PlayerScoreCarouselView.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI

struct PlayerScoreCarouselView: View {
    @Bindable var gameState: GameState
    var settingsStore: GameSettingsStore
    @State private var keypadManager = KeypadManager()
    
    @State private var currentPageIndex: Int? = 0
    
    private var players: [Player] {
        gameState.players
    }
    
    private var totalPages: Int {
        gameState.maxRounds * players.count
    }
    
    // Calculate page index from (game, player) combination
    private func pageIndex(game: Int, playerIndex: Int) -> Int {
        game * players.count + playerIndex
    }
    
    // Get game and player index from page index
    private func gameAndPlayer(from pageIndex: Int) -> (game: Int, playerIndex: Int) {
        let game = pageIndex / players.count
        let playerIndex = pageIndex % players.count
        return (game, playerIndex)
    }
    
    private var currentPageIndexForSelection: Int {
        let playerIndex = players.firstIndex(where: { $0.id == gameState.selectedPlayerID }) ?? 0
        return pageIndex(game: gameState.currentRound, playerIndex: playerIndex)
    }
    
    var body: some View {
        VStack(spacing: 24) {
            RoundSelector(
                rounds: Array(1...gameState.maxRounds),
                selection: $gameState.currentRound,
                meldRequirements: settingsStore.settings.initialMeldRequirements
            )
            
            PlayerSelector(
                players: players,
                selectedID: $gameState.selectedPlayerID,
                currentGameIndex: gameState.currentRound
            )
            
            GeometryReader { geometry in
                ScrollViewReader { proxy in
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 0) {
                            ForEach(0..<totalPages, id: \.self) { pageIndex in
                                let (gameIndex, playerIndex) = gameAndPlayer(from: pageIndex)
                                if playerIndex < players.count {
                                    PlayerScoreEntryView(
                                        player: players[playerIndex],
                                        gameRound: gameIndex,
                                        gameState: gameState,
                                        settingsStore: settingsStore
                                    )
                                    .environment(\.currentGameIndex, gameIndex)
                                    .frame(width: geometry.size.width)
                                    .id(pageIndex)
                                }
                            }
                        }
                        .scrollTargetLayout()
                    }
                    .scrollTargetBehavior(.paging)
                    .scrollPosition(id: $currentPageIndex)
                    .onChange(of: currentPageIndex) { oldValue, newValue in
                        if let newValue {
                            let (game, playerIndex) = gameAndPlayer(from: newValue)
                            if playerIndex < players.count {
                                gameState.currentRound = game
                                gameState.selectedPlayerID = players[playerIndex].id
                            }
                        }
                    }
                    .onChange(of: gameState.currentRound) { _, _ in
                        let targetPage = currentPageIndexForSelection
                        if targetPage != (currentPageIndex ?? 0) {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                currentPageIndex = targetPage
                                proxy.scrollTo(targetPage, anchor: .leading)
                            }
                        }
                    }
                    .onChange(of: gameState.selectedPlayerID) { _, _ in
                        let targetPage = currentPageIndexForSelection
                        if targetPage != (currentPageIndex ?? 0) {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                currentPageIndex = targetPage
                                proxy.scrollTo(targetPage, anchor: .leading)
                            }
                        }
                    }
                }
            }
        }
        .onAppear {
            currentPageIndex = currentPageIndexForSelection
        }
        .onChange(of: gameState.resetRevision) { _, _ in
            // The game was cleared: end any keypad entry still in progress
            // (resigning the field hides the keypad and releases it).
            if keypadManager.isVisible {
                keypadManager.onDismiss?()
            }
        }
        .environment(keypadManager)
        .overlay(alignment: .bottomLeading) {
            if keypadManager.isVisible {
                VStack {
                    Spacer()
                    HStack {
                        NumberKeypad(value: Binding(
                            get: { keypadManager.textValue },
                            set: { newValue in
                                keypadManager.textValue = newValue
                                keypadManager.onTextChange?(newValue)
                            }
                        )) {
                            keypadManager.onDismiss?()
                        }
                        .frame(width: UIScreen.main.bounds.width / 2)
                        Spacer()
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 50)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                .allowsHitTesting(true)
            }
        }
    }
    
}

private struct PlayerScoreEntryView: View {
    let player: Player
    let gameRound: Int
    @Bindable var gameState: GameState
    var settingsStore: GameSettingsStore
    @State private var workingScore: RoundScore
    @State private var showErrors: Bool = false
    @State private var isLoadingScore = false
    
    init(player: Player, gameRound: Int, gameState: GameState, settingsStore: GameSettingsStore) {
        self.player = player
        self.gameRound = gameRound
        self.gameState = gameState
        self.settingsStore = settingsStore
        _workingScore = State(initialValue: .empty(roundIndex: gameRound))
    }
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Color.clear
                        .frame(height: 0)
                        .id("top")

                    ScoreSummaryCard(score: workingScore, settings: settingsStore.settings)

                    GoOutToggle(isOn: $workingScore.wentOut)
                    canastaSection
                    NumberTextField(
                        title: "Card Points",
                        subtitle: "Counted meld points",
                        value: $workingScore.cardPoints
                    )
                    modifiersSection

                    if !gameState.validationMessages.isEmpty {
                        InlineErrorBadge(message: gameState.validationMessages.map(\.message).joined(separator: "\n"))
                    }
                    
                    // Add some bottom padding for the last card
                    Color.clear.frame(height: 60)
                }
                .padding(.horizontal)
            }
            .onChange(of: gameRound) { _, _ in
                loadScore()
                withAnimation {
                    proxy.scrollTo("top", anchor: .top)
                }
            }
        }
        .onAppear(perform: loadScore)
        .onChange(of: gameRound) { _, _ in
            loadScore()
        }
        .onChange(of: gameState.resetRevision) { _, _ in
            // The game was cleared: replace the local draft with the stored
            // (now empty) score instead of showing and re-saving the old one.
            loadScore()
        }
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
        VStack(alignment: .leading, spacing: 8) {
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
                minimum: 0,
                pointValue: settingsStore.settings.redCanastaPoints
            )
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
                maximum: workingScore.redCanastas,
                pointValue: settingsStore.settings.redThreeCanastaBonus
            )
            NumberInput(
                title: "Black Canastas",
                subtitle: "Mixed canastas with wilds",
                value: $workingScore.blackCanastas,
                step: 1,
                minimum: 0,
                pointValue: settingsStore.settings.blackCanastaPoints
            )
        }
    }
    
    private var modifiersSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            NumberInput(
                title: "Stuck Red 3s",
                subtitle: "Negative penalty",
                value: $workingScore.stuckRedThrees,
                step: 1,
                minimum: 0,
                pointValue: settingsStore.settings.redThreePenalty
            )
            NumberInput(
                title: "Stuck Black 3s",
                subtitle: "Negative penalty",
                value: $workingScore.stuckBlackThrees,
                step: 1,
                minimum: 0,
                pointValue: settingsStore.settings.blackThreePenalty
            )
            NumberTextField(
                title: "Manual Adjustment",
                subtitle: "Use for unusual penalties or bonuses",
                value: $workingScore.manualAdjustment
            )
        }
    }
    
    private func loadScore() {
        isLoadingScore = true
        var score = gameState.score(for: player, round: gameRound)
        score.roundIndex = gameRound
        workingScore = score
        Task { @MainActor in
            isLoadingScore = false
        }
    }
    
    private func persistScore() {
        guard !isLoadingScore else { return }
        workingScore.roundIndex = gameRound
        gameState.update(score: workingScore, for: player)
        if gameState.validationMessages.isEmpty == false {
            showErrors = true
        }
    }
}

