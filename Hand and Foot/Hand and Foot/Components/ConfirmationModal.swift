//
//  ConfirmationModal.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI

struct ConfirmationModal: View {
    var title: String
    var message: String
    var confirmTitle: String = "Confirm"
    var cancelTitle: String = "Cancel"
    var confirmAction: () -> Void
    var cancelAction: () -> Void
    @Environment(\.theme) private var theme

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundStyle(.orange)
            
            Text(title)
                .font(.title2.weight(.bold))
                .multilineTextAlignment(.center)
            
            Text(message)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            
            HStack(spacing: 12) {
                ActionButton(title: cancelTitle, action: cancelAction, style: .secondary)
                ActionButton(title: confirmTitle, action: confirmAction, style: .primary)
            }
        }
        .padding(32)
        .frame(maxWidth: 400)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(theme.cardBackgroundColor)
                .shadow(color: theme.shadowColor, radius: 20, x: 0, y: 10)
        )
        .padding()
    }
}

#Preview {
    ZStack {
        Color.gray.opacity(0.3)
            .ignoresSafeArea()
        
        ConfirmationModal(
            title: "Are you sure you want to clear the current game?",
            message: "This will delete all scores and reset the game to round 1. This action cannot be undone.",
            confirmAction: {},
            cancelAction: {}
        )
    }
}


