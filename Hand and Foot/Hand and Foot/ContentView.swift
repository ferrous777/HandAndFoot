//
//  ContentView.swift
//  Hand and Foot
//
//  Created by Zachary Heusinkveld on 12/1/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var settingsStore: GameSettingsStore
    @StateObject private var gameState: GameState
    @State private var selection: Destination? = .score
    @State private var showClearGameConfirmation = false
    @Environment(\.theme) private var theme
    @Binding var colorSchemePreference: String

    init(colorSchemePreference: Binding<String>) {
        self._colorSchemePreference = colorSchemePreference
        let store = GameSettingsStore()
        _settingsStore = StateObject(wrappedValue: store)
        _gameState = StateObject(wrappedValue: GameState(settings: store.settings))
    }

    var body: some View {
        NavigationSplitView {
            VStack(spacing: 0) {
                List(selection: $selection) {
                    Label("Score Entry", systemImage: "pencil.and.list.clipboard")
                        .tag(Destination.score)
                    Label("Player Setup", systemImage: "person.fill")
                        .tag(Destination.setup)
                    Label("Settings", systemImage: "gearshape")
                        .tag(Destination.settings)
                }
                .listStyle(.sidebar)
                
                Divider()
                
                LeaderboardView(entries: gameState.leaderboard())
                    .padding()
                    .frame(maxHeight: .infinity)
            }
            .navigationTitle("Hand & Foot")
        } detail: {
            NavigationStack {
                Group {
                    switch selection ?? .score {
                    case .score:
                        PlayerScoreCarouselView(gameState: gameState, settingsStore: settingsStore)
                    case .setup:
                        PlayerSetupView(gameState: gameState)
                    case .settings:
                        SettingsView(store: settingsStore)
                    }
                }
                .padding(.vertical)
                .background(theme.backgroundColor.ignoresSafeArea())
                .animation(.easeInOut(duration: 0.2), value: selection)
                .toolbar {
                    ToolbarItem {
                        HStack(spacing: 16) {
                            Button(action: {
                                showClearGameConfirmation = true
                            }) {
                                HStack(spacing: 4) {
                                    Image(systemName: "trash")
                                        .font(.system(size: 16))
                                    Text("Clear Game")
                                        .font(.subheadline)
                                }
                                .foregroundColor(.red)
                            }
                            .buttonStyle(.borderless)
                            Button(action: {
                                if colorSchemePreference == "light" {
                                    colorSchemePreference = "dark"
                                } else {
                                    colorSchemePreference = "light"
                                }
                            }) {
                                Image(systemName: colorSchemePreference == "light" ? "sun.max.fill" : "moon.fill")
                                    .font(.system(size: 18))
                                    .foregroundColor(.primary)
                            }
                            .buttonStyle(.borderless)
                        }
                    }
                }
            }
        }
        .onReceive(settingsStore.$settings) { newSettings in
            gameState.set(settings: newSettings)
        }
        .overlay {
            if showClearGameConfirmation {
                ZStack {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                        .onTapGesture {
                            showClearGameConfirmation = false
                        }
                    
                    ConfirmationModal(
                        title: "Are you sure you want to clear the current game?",
                        message: "This will delete all scores and reset the game to round 1. This action cannot be undone.",
                        confirmTitle: "Clear Game",
                        cancelTitle: "Cancel",
                        confirmAction: {
                            gameState.resetGame()
                            showClearGameConfirmation = false
                        },
                        cancelAction: {
                            showClearGameConfirmation = false
                        }
                    )
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: showClearGameConfirmation)
    }

    private enum Destination: Hashable {
        case score
        case setup
        case settings
    }
}

#Preview {
    ContentView(colorSchemePreference: .constant("system"))
}
