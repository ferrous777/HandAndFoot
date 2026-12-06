//
//  NumberKeypad.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI

struct NumberKeypad: View {
    @Binding var value: String
    var onDismiss: () -> Void
    @Environment(\.theme) private var theme
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Spacer()
                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close keypad")
            }
            
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    KeypadButton(number: "1", action: { appendDigit("1") })
                    KeypadButton(number: "2", action: { appendDigit("2") })
                    KeypadButton(number: "3", action: { appendDigit("3") })
                }
                HStack(spacing: 12) {
                    KeypadButton(number: "4", action: { appendDigit("4") })
                    KeypadButton(number: "5", action: { appendDigit("5") })
                    KeypadButton(number: "6", action: { appendDigit("6") })
                }
                HStack(spacing: 12) {
                    KeypadButton(number: "7", action: { appendDigit("7") })
                    KeypadButton(number: "8", action: { appendDigit("8") })
                    KeypadButton(number: "9", action: { appendDigit("9") })
                }
                HStack(spacing: 12) {
                    KeypadButton(number: "-", action: { toggleNegative() })
                    KeypadButton(number: "0", action: { appendDigit("0") })
                    KeypadButton(number: "⌫", action: { deleteLast() })
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(theme.cardBackgroundColor)
                .shadow(color: theme.shadowColor, radius: 10, x: 0, y: -5)
        )
    }
    
    private func appendDigit(_ digit: String) {
        if value == "0" {
            value = digit
        } else {
            value += digit
        }
    }
    
    private func toggleNegative() {
        if value.hasPrefix("-") {
            value = String(value.dropFirst())
        } else if !value.isEmpty && value != "0" {
            value = "-" + value
        }
    }
    
    private func deleteLast() {
        if value.count > 1 {
            value = String(value.dropLast())
        } else {
            value = "0"
        }
    }
}

private struct KeypadButton: View {
    var number: String
    var action: () -> Void
    @Environment(\.theme) private var theme
    
    var body: some View {
        Button(action: action) {
            Text(number)
                .font(.title2.weight(.medium))
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color(uiColor: .tertiarySystemBackground))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(Color(uiColor: .systemGray5).opacity(0.3))
                        )
                )
        }
        .buttonStyle(.plain)
    }
}

