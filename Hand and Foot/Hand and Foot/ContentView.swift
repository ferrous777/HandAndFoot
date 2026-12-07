//
//  ContentView.swift
//  Hand and Foot
//
//  Created by Zachary Heusinkveld on 12/1/25.
//

import SwiftUI

struct ContentView: View {
    @State private var settingsStore: GameSettingsStore
    @State private var gameState: GameState
    @State private var selection: Destination? = .score
    @State private var showClearGameConfirmation = false
    @Environment(\.theme) private var theme
    @Binding var colorSchemePreference: String

    init(colorSchemePreference: Binding<String>) {
        self._colorSchemePreference = colorSchemePreference
        let store = GameSettingsStore()
        _settingsStore = State(initialValue: store)
        _gameState = State(initialValue: GameState(settings: store.settings))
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
                                setClearGameConfirmation(true)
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
        .onChange(of: settingsStore.settings, initial: true) { _, newSettings in
            gameState.set(settings: newSettings)
        }
        // A real modal presentation (not an overlay) so that VoiceOver and
        // other assistive technologies cannot reach the content behind it.
        .fullScreenCover(isPresented: $showClearGameConfirmation) {
            ClearGameConfirmation(
                confirmAction: { gameState.resetGame() },
                dismiss: { setClearGameConfirmation(false) }
            )
        }
    }

    /// Shows or hides the confirmation without the cover's slide transition;
    /// the confirmation fades itself in and out instead.
    private func setClearGameConfirmation(_ isPresented: Bool) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            showClearGameConfirmation = isPresented
        }
    }

    private enum Destination: Hashable {
        case score
        case setup
        case settings
    }
}

/// The dimmed "Clear Game" confirmation, shown inside a transparent full-screen cover.
private struct ClearGameConfirmation: View {
    var confirmAction: () -> Void
    var dismiss: () -> Void
    @State private var isVisible = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture(perform: close)
                .accessibilityHidden(true)

            ConfirmationModal(
                title: "Are you sure you want to clear the current game?",
                message: "This will delete all scores and reset the game to round 1. This action cannot be undone.",
                confirmTitle: "Clear Game",
                cancelTitle: "Cancel",
                confirmAction: {
                    confirmAction()
                    close()
                },
                cancelAction: close
            )
            .accessibilityAddTraits(.isModal)
            .accessibilityAction(.escape, close)
        }
        .opacity(isVisible ? 1 : 0)
        .presentationBackground(.clear)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.2)) {
                isVisible = true
            }
        }
    }

    private func close() {
        withAnimation(.easeInOut(duration: 0.2)) {
            isVisible = false
        } completion: {
            dismiss()
        }
    }
}

#Preview {
    ContentView(colorSchemePreference: .constant("system"))
}
