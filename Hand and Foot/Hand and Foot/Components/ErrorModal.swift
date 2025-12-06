//
//  ErrorModal.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI

struct ErrorModal: View {
    var title: String = "Something went wrong"
    var messages: [ValidationMessage]
    var dismissAction: () -> Void
    @Environment(\.theme) private var theme

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.largeTitle)
                .foregroundStyle(.orange)
            Text(title)
                .font(.title3.weight(.semibold))
            VStack(alignment: .leading, spacing: 8) {
                ForEach(messages) { message in
                    Text("• \(message.message)")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            ActionButton(title: "OK", action: dismissAction, style: .primary)
        }
        .padding()
        .frame(maxWidth: 360)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(theme.cardBackgroundColor)
                .shadow(color: theme.shadowColor, radius: 20)
        )
        .padding()
    }
}


