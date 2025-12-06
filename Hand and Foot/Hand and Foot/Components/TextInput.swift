//
//  TextInput.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI

struct TextInput: View {
    var title: String
    var placeholder: String
    @Binding var text: String
    var errorMessage: String?
    @Environment(\.theme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline)
            TextField(placeholder, text: $text)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled(true)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(theme.textFieldBackgroundColor)
                        .strokeBorder(borderColor, lineWidth: 1)
                )
            if let errorMessage {
                Text(errorMessage)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }

    private var borderColor: Color {
        if let errorMessage, !errorMessage.isEmpty {
            return theme.textFieldErrorBorderColor
        }
        return theme.textFieldBorderColor
    }
}



