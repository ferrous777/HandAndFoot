//
//  LeaderboardView.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI

struct LeaderboardView: View {
    var entries: [GameState.LeaderboardEntry]
    @Environment(\.theme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Leaderboard")
                .font(.title2.weight(.semibold))
            ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                HStack {
                    Text("#\(index + 1)")
                        .font(.subheadline)
                        .frame(width: 32)
                    Text(entry.player.name)
                        .font(.headline)
                    Spacer()
                    Text("\(entry.totalScore)")
                        .font(.title3.weight(.semibold))
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(theme.cardBackgroundColor)
                        .shadow(color: theme.shadowColor, radius: 4, x: 0, y: 2)
                )
            }
        }
    }
}



