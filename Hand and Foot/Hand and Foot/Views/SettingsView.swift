//
//  SettingsView.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var store: GameSettingsStore
    @State private var draft: GameSettings
    @StateObject private var keypadManager = KeypadManager()
    
    init(store: GameSettingsStore) {
        self.store = store
        _draft = State(initialValue: store.settings)
    }
    
    var body: some View {
        VStack(spacing: 24) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Scoring Settings")
                        .font(.largeTitle.weight(.bold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    canastaSection
                    redThreeSection
                    penaltiesSection
                    generalSection
                }
                .padding()
            }
            
            HStack(spacing: 12) {
                ActionButton(title: "Cancel", action: {
                    draft = store.settings
                }, style: .secondary)
                ActionButton(title: "Save", action: {
                    store.settings = draft
                }, style: .primary, isDisabled: draft == store.settings)
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
        .environmentObject(keypadManager)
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
    
    private var canastaSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Canasta Bonuses")
                .font(.title3.weight(.semibold))
            NumberTextField(
                title: "Red Canasta",
                subtitle: "Bonus per clean canasta",
                value: $draft.redCanastaPoints
            )
            NumberTextField(
                title: "Black Canasta",
                subtitle: "Bonus per mixed canasta",
                value: $draft.blackCanastaPoints
            )
            NumberTextField(
                title: "Red 3 Bonus",
                subtitle: "Each red 3 merged into canasta",
                value: $draft.redThreeCanastaBonus
            )
        }
    }
    
    private var redThreeSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            (Text("♥️♦️ ") + Text("Red").foregroundColor(.red) + Text(" Threes"))
                .font(.title3.weight(.semibold))
            NumberTextField(
                title: "Penalty when stuck",
                subtitle: "Negative value applied per card",
                value: $draft.redThreePenalty
            )
        }
    }
    
    private var penaltiesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Other Penalties")
                .font(.title3.weight(.semibold))
            NumberTextField(
                title: "Black 3 Penalty",
                subtitle: "Negative value per black 3 left in hand",
                value: $draft.blackThreePenalty
            )
            NumberTextField(
                title: "Manual Adjustment Step",
                subtitle: "Granularity for on-the-fly adjustments",
                value: $draft.manualAdjustmentStep
            )
        }
    }
    
    private var generalSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("General")
                .font(.title3.weight(.semibold))
            NumberTextField(
                title: "Go Out Bonus",
                subtitle: "Awarded when a player goes out",
                value: $draft.goOutBonus
            )
            VStack(alignment: .leading, spacing: 8) {
                Text("Meld Requirements")
                    .font(.headline)
                ForEach(draft.initialMeldRequirements.indices, id: \.self) { index in
                    NumberTextField(
                        title: "Game \(index + 1)",
                        subtitle: "Minimum meld to start",
                        value: Binding(
                            get: { draft.initialMeldRequirements[index] },
                            set: { draft.initialMeldRequirements[index] = $0 }
                        )
                    )
                }
            }
            Button("Reset to Defaults", action: {
                draft = .default
            })
            .buttonStyle(.borderedProminent)
        }
        .onReceive(store.$settings) { newValue in
            draft = newValue
        }
    }
}
