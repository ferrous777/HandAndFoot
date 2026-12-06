//
//  GoOutToggle.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI

struct GoOutToggle: View {
    @Binding var isOn: Bool
    var label: String = "Went Out"
    @Environment(\.theme) private var theme
    @Environment(\.currentGameIndex) private var currentGameIndex
    
    private var backgroundColor: Color {
        if let gameIndex = currentGameIndex {
            return Theme.gameColor(for: gameIndex)
        }
        return theme.cardBackgroundColor
    }

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                isOn.toggle()
            }
        } label: {
            HStack {
                VStack(alignment: .leading) {
                    Text(label)
                        .font(.headline)
                    Text(isOn ? "Bonus applied" : "Tap if player went out")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Capsule()
                    .fill(isOn ? Color.green : Color.secondary.opacity(0.3))
                    .frame(width: 60, height: 32)
                    .overlay(
                        Circle()
                            .fill(Color(uiColor: .systemBackground))
                            .shadow(radius: 2)
                            .padding(4)
                            .offset(x: isOn ? 12 : -12)
                    )
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(backgroundColor)
                    .shadow(color: theme.shadowColor, radius: 4, x: 0, y: 2)
            )
        }
        .buttonStyle(.plain)
    }
}



