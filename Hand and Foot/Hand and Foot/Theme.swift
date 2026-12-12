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
    
    // Game colors - pastel colors for each game (0-3 index)
    // Colors are defined in Assets.xcassets with light/dark mode variants
    static func gameColor(for index: Int) -> Color {
        let safeIndex = max(0, min(index, 3))
        
        switch safeIndex {
        case 0:
            return Color("GameColor1")
        case 1:
            return Color("GameColor2")
        case 2:
            return Color("GameColor3")
        case 3:
            return Color("GameColor4")
        default:
            return Color(uiColor: .secondarySystemBackground)
        }
    }
    
    // Default theme with dark mode support
    static let `default` = Theme(
        accentColor: Color("AccentColor"), // Card-back indigo; a lighter indigo in dark mode (see brand/BRAND.md)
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
    
    var currentGameIndex: Int? {
        get { self[CurrentGameIndexKey.self] }
        set { self[CurrentGameIndexKey.self] = newValue }
    }
}

// Environment key for current game index
private struct CurrentGameIndexKey: EnvironmentKey {
    static let defaultValue: Int? = nil
}

