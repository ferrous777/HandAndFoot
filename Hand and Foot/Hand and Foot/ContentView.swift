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
    @Environment(\.theme) private var theme

    init() {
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
        }
        .onReceive(settingsStore.$settings) { newSettings in
            gameState.set(settings: newSettings)
        }
    }

    private enum Destination: Hashable {
        case score
        case setup
        case settings
    }
}

#Preview {
    ContentView()
}
