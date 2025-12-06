//
//  CanastaButton.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI

struct CanastaButton: View {
    @Environment(\.theme) private var theme
    
    enum Style {
        case red
        case black
        case modifier

        var tint: Color {
            switch self {
            case .red:
                return .red
            case .black:
                return .gray
            case .modifier:
                return .orange
            }
        }

        var symbol: String {
            switch self {
            case .red:
                return "circle.fill"
            case .black:
                return "hexagon.fill"
            case .modifier:
                return "triangle.fill"
            }
        }
    }

    var style: Style
    var title: String
    var count: Int
    var subtitle: String?
    var action: () -> Void

    init(
        style: Style,
        title: String,
        count: Int,
        subtitle: String? = nil,
        action: @escaping () -> Void
    ) {
        self.style = style
        self.title = title
        self.count = count
        self.subtitle = subtitle
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                symbolView
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                    if let subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                Text("\(count)")
                    .font(.title3.weight(.semibold))
                    .frame(minWidth: 44)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(style.tint.opacity(0.12))
                    )
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(theme.cardBackgroundColor)
                    .shadow(color: theme.shadowColor, radius: 4, x: 0, y: 2)
            )
        }
        .buttonStyle(.plain)
        .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .animation(.easeInOut(duration: 0.2), value: count)
    }

    private var symbolView: some View {
        Image(systemName: style.symbol)
            .font(.title2.weight(.semibold))
            .foregroundStyle(style.tint)
            .frame(width: 32, height: 32)
            .background(
                Circle()
                    .fill(style.tint.opacity(0.1))
            )
    }
}



