//
//  Theme.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI

struct Theme {
    // Colors
    let accentColor: Color
    let backgroundColor: Color
    let cardBackgroundColor: Color
    let textFieldBackgroundColor: Color
    let textFieldBorderColor: Color
    let textFieldFocusedBorderColor: Color
    let textFieldErrorBorderColor: Color
    let overlayGrayColor: Color
    let shadowColor: Color
    
    // Default theme with dark mode support
    static let `default` = Theme(
        accentColor: Color(red: 0.0, green: 0.6, blue: 0.9), // Darker, more saturated cyan for better contrast
        backgroundColor: Color(uiColor: .systemBackground), // Adapts to light/dark mode
        cardBackgroundColor: Color(uiColor: .secondarySystemBackground), // Adapts to light/dark mode
        textFieldBackgroundColor: Color(uiColor: UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark 
                ? UIColor(white: 0.25, alpha: 1.0) 
                : UIColor.white
        }), // White in light mode, dark gray in dark mode
        textFieldBorderColor: Color.primary.opacity(0.3), // Adapts to light/dark mode
        textFieldFocusedBorderColor: Color.primary.opacity(0.6), // Adapts to light/dark mode
        textFieldErrorBorderColor: .red,
        overlayGrayColor: Color(uiColor: .systemGray5).opacity(0.3),
        shadowColor: Color.primary.opacity(0.1) // Adapts to light/dark mode
    )
}

// Environment key for Theme
private struct ThemeKey: EnvironmentKey {
    static let defaultValue: Theme = .default
}

extension EnvironmentValues {
    var theme: Theme {
        get { self[ThemeKey.self] }
        set { self[ThemeKey.self] = newValue }
    }
}

