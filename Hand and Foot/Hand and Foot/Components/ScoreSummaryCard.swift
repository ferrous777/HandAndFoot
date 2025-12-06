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
                .fill(theme.cardBackgroundColor)
                .shadow(color: theme.shadowColor, radius: 4, x: 0, y: 2)
        )
    }

    private func summaryRow(label: String, value: Int?, points: Int) -> some View {
        HStack {
            Text(label)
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
}



