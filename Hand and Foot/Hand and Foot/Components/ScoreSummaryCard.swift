//
//  ScoreSummaryCard.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI

struct ScoreSummaryCard: View {
    var score: RoundScore
    var settings: GameSettings
    @Environment(\.theme) private var theme
    @Environment(\.currentGameIndex) private var currentGameIndex
    
    private var backgroundColor: Color {
        if let gameIndex = currentGameIndex {
            return Theme.gameColor(for: gameIndex)
        }
        return theme.cardBackgroundColor
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if score.wentOut {
                Label("Went Out", systemImage: "flag.checkered")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.green)
            }
            VStack(alignment: .leading, spacing: 8) {
                summaryRow(label: "Red Canastas", value: score.redCanastas, points: score.redCanastas * settings.redCanastaPoints)
                summaryRow(label: "Red 3 bonuses", value: score.sanitizedRedThreeCount, points: score.sanitizedRedThreeCount * settings.redThreeCanastaBonus)
                summaryRow(label: "Black Canastas", value: score.blackCanastas, points: score.blackCanastas * settings.blackCanastaPoints)
                summaryRow(label: "Card Points", value: nil, points: score.cardPoints)
                if score.manualAdjustment != 0 {
                    summaryRow(label: "Manual Adj.", value: nil, points: score.manualAdjustment)
                }
                if score.stuckRedThrees > 0 {
                    summaryRow(label: "Stuck Red 3s", value: score.stuckRedThrees, points: score.stuckRedThrees * settings.redThreePenalty)
                }
                if score.stuckBlackThrees > 0 {
                    summaryRow(label: "Stuck Black 3s", value: score.stuckBlackThrees, points: score.stuckBlackThrees * settings.blackThreePenalty)
                }
                if score.wentOut {
                    summaryRow(label: "Go Out Bonus", value: nil, points: settings.goOutBonus)
                }
            }
            Divider()
            HStack {
                Text("Total")
                    .font(.headline)
                Spacer()
                Text("\(score.total(using: settings))")
                    .font(.title2.weight(.semibold))
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(backgroundColor)
                .shadow(color: theme.shadowColor, radius: 4, x: 0, y: 2)
        )
    }

    private func summaryRow(label: String, value: Int?, points: Int) -> some View {
        HStack {
            formattedLabel(label)
                .font(.subheadline)
            Spacer()
            if let value {
                Text("× \(value)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Text(points.formatted())
                .font(.body.weight(.semibold))
        }
    }
    
    @ViewBuilder
    private func formattedLabel(_ text: String) -> some View {
        if text.contains("Red") {
            let redRange = text.range(of: "Red")!
            let before = String(text[..<redRange.lowerBound])
            let after = String(text[redRange.upperBound...])
            Text(before) +
            Text("♥️♦️ Red").foregroundColor(.red) +
            Text(after)
        } else if text.contains("Black") {
            let blackRange = text.range(of: "Black")!
            let before = String(text[..<blackRange.lowerBound])
            let after = String(text[blackRange.upperBound...])
            Text(before) +
            Text("♣️♠️ Black") +
            Text(after)
        } else {
            Text(text)
        }
    }
}



