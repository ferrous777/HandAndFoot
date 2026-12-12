//
//  ActionButton.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI

struct ActionButton: View {
    enum Style {
        case primary
        case secondary
    }
    
    var title: String
    var action: () -> Void
    var style: Style = .primary
    var isDisabled: Bool = false

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundStyle(foregroundColor)
                .frame(maxWidth: .infinity)
                .padding()
                .background(background)
        }
        .disabled(isDisabled)
        .buttonStyle(.plain)
    }
    
    private var foregroundColor: Color {
        switch style {
        case .primary:
            return .white
        case .secondary:
            // Lighter than the fill in dark mode, so the label reads on dark cards.
            return Color("AccentText")
        }
    }
    
    @ViewBuilder
    private var background: some View {
        switch style {
        case .primary:
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.accentColor)
        case .secondary:
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.accentColor.opacity(0.4), lineWidth: 1)
        }
    }
}





