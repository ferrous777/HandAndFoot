//
//  RoundSelector.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI

struct RoundSelector: View {
    var rounds: [Int]
    @Binding var selection: Int
    var meldRequirements: [Int]
    
    var body: some View {
        HStack(spacing: 12) {
            ForEach(Array(rounds.indices), id: \.self) { index in
                let round = rounds[safe: index] ?? 0
                let meld = meldRequirements[safe: index] ?? 0
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        selection = index
                    }
                } label: {
                    RoundCard(
                        round: round,
                        meld: meld,
                        isSelected: selection == index,
                        gameIndex: index
                    )
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal)
    }
}

private struct RoundCard: View {
    var round: Int
    var meld: Int
    var isSelected: Bool
    var gameIndex: Int
    @Environment(\.theme) private var theme
    
    private var gameColor: Color {
        Theme.gameColor(for: gameIndex)
    }
    
    var body: some View {
        VStack(spacing: 4) {
            Text("Game \(round)")
                .font(.headline)
            Text("Meld \(meld)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(gameColor)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
        )
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        guard indices.contains(index) else { return nil }
        return self[index]
    }
}

