//
//  DarkModeToggle.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI

struct DarkModeToggle: View {
    @Binding var colorSchemePreference: String
    
    var body: some View {
        Button(action: toggleColorScheme) {
            Image(systemName: iconName)
                .font(.system(size: 18))
                .foregroundColor(.primary)
        }
        .buttonStyle(.plain)
    }
    
    private var iconName: String {
        colorSchemePreference == "light" ? "sun.max.fill" : "moon.fill"
    }
    
    private func toggleColorScheme() {
        if colorSchemePreference == "light" {
            colorSchemePreference = "dark"
        } else {
            colorSchemePreference = "light"
        }
    }
}

#Preview {
    DarkModeToggle(colorSchemePreference: .constant("system"))
        .padding()
}


