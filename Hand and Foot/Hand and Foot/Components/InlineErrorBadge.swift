//
//  InlineErrorBadge.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI

struct InlineErrorBadge: View {
    var message: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundStyle(.orange)
            Text(message)
                .font(.caption)
                .foregroundStyle(.orange)
        }
        .padding(8)
        .background(
            Capsule()
                .fill(.orange.opacity(0.1))
        )
    }
}






