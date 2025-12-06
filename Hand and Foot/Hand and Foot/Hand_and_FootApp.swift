//
//  Hand_and_FootApp.swift
//  Hand and Foot
//
//  Created by Zachary Heusinkveld on 12/1/25.
//

import SwiftUI
import UIKit

@main
struct Hand_and_FootApp: App {
    init() {
        // Configure segmented control appearance for better contrast
        let lightBackground = UIColor.white
        let darkBackground = UIColor(white: 0.25, alpha: 1.0)
        
        UISegmentedControl.appearance().backgroundColor = UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark ? darkBackground : lightBackground
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.theme, .default)
                .tint(Theme.default.accentColor)
        }
        .windowResizability(.contentSize)
    }
}
