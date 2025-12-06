//
//  Card.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI

struct Card<Content: View>: View {
    var content: Content
    @Environment(\.theme) private var theme
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(theme.cardBackgroundColor)
                    .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
            )
    }
}


