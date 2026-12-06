//
//  PlayerSelector.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI

struct PlayerSelector: View {
    var players: [Player]
    @Binding var selectedID: UUID?
    var currentGameIndex: Int?
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(players) { player in
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            selectedID = player.id
                        }
                    } label: {
                        PlayerCard(
                            player: player,
                            isSelected: selectedID == player.id,
                            currentGameIndex: currentGameIndex
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
            .frame(maxWidth: .infinity)
        }
    }
}

private struct PlayerCard: View {
    var player: Player
    var isSelected: Bool
    var currentGameIndex: Int?
    @Environment(\.theme) private var theme
    
    private var selectionColor: Color {
        if let gameIndex = currentGameIndex {
            return Theme.gameColor(for: gameIndex)
        }
        return Color.accentColor
    }
    
    private var circleBackgroundColor: Color {
        isSelected ? selectionColor : theme.cardBackgroundColor
    }
    
    private var circleOverlayColor: Color {
        isSelected ? Color.clear : Color(uiColor: .systemGray5).opacity(0.3)
    }
    
    private var displayInitials: String {
        generateInitials(from: player.name)
    }
    
    private func generateInitials(from name: String) -> String {
        let words = name.split(separator: " ").map { String($0) }
        guard !words.isEmpty else { return "" }
        
        let maxWords = min(words.count, 3)
        let initials = words.prefix(maxWords).compactMap { word -> String? in
            guard let firstChar = word.first else { return nil }
            return String(firstChar).uppercased()
        }
        
        return initials.joined()
    }
    
    var body: some View {
        VStack(spacing: 6) {
            Text(displayInitials)
                .font(.headline)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(width: 64, height: 64)
                .background(
                    Circle()
                        .fill(circleBackgroundColor)
                        .overlay(
                            Circle()
                                .fill(circleOverlayColor)
                        )
                )
                .overlay(
                    Circle()
                        .stroke(isSelected ? selectionColor.opacity(0.6) : Color.clear, lineWidth: 3)
                )
            Text(player.name)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }
}


