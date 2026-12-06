//
//  NumberInput.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI

struct NumberInput: View {
    var title: String
    var subtitle: String?
    @Binding var value: Int
    var step: Int = 10
    var minimum: Int?
    var maximum: Int?
    var pointValue: Int? = nil // For calculation display
    @Environment(\.theme) private var theme
    @Environment(\.currentGameIndex) private var currentGameIndex
    
    private var backgroundColor: Color {
        if let gameIndex = currentGameIndex {
            return Theme.gameColor(for: gameIndex)
        }
        return theme.cardBackgroundColor
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    formattedTitle(title)
                        .font(.headline)
                    if let subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                Text(displayText)
                    .font(.title3.weight(.semibold))
                    .multilineTextAlignment(.trailing)
            }
            HStack(spacing: 12) {
                Slider(
                    value: Binding(
                        get: { Double(clamped(value)) },
                        set: { newValue in
                            value = clamped(Int(newValue.rounded()))
                        }
                    ),
                    in: sliderRange,
                    step: sliderStep
                )
                HStack(spacing: 0) {
                    Button(action: decrement) {
                        Image(systemName: "minus")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.plain)
                    
                    Divider()
                        .frame(height: 20)
                    
                    Button(action: increment) {
                        Image(systemName: "plus")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.plain)
                }
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(theme.textFieldBackgroundColor)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(theme.textFieldBorderColor, lineWidth: 1)
                        )
                )
                .frame(width: 80)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(backgroundColor)
                .shadow(color: theme.shadowColor, radius: 4, x: 0, y: 2)
        )
    }

    private var sliderRange: ClosedRange<Double> {
        0.0...20.0
    }
    
    private var sliderStep: Double {
        1.0 // 20 stops means step of 1 (0, 1, 2, ..., 20)
    }

    private func increment() {
        let newValue = value + step
        value = clamped(newValue)
    }

    private func decrement() {
        let newValue = value - step
        value = clamped(newValue)
    }

    private func clamped(_ newValue: Int) -> Int {
        let minValue = minimum ?? 0
        let maxValue = maximum ?? 20
        return max(minValue, min(maxValue, newValue))
    }
    
    private var displayText: String {
        if let pointValue {
            let total = value * pointValue
            let absPointValue = abs(pointValue)
            return "\(value) × \(absPointValue) = \(total)"
        }
        return "\(value)"
    }
    
    @ViewBuilder
    private func formattedTitle(_ text: String) -> some View {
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

