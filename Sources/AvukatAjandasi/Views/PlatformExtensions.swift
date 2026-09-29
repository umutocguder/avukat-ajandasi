/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import SwiftUI

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

public extension Color {
    /// Cross-platform dynamic Light / Dark mode resolver
    private static func dynamicColor(light: Color, dark: Color) -> Color {
        #if canImport(UIKit)
        return Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(dark)
                : UIColor(light)
        })
        #elseif canImport(AppKit)
        return Color(nsColor: NSColor(name: nil, dynamicProvider: { appearance in
            appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                ? NSColor(dark)
                : NSColor(light)
        }))
        #else
        return light
        #endif
    }

    /// High-contrast brand pink (Deep Rose in Light, Luminous Rose in Dark)
    static let pinkPrimary = dynamicColor(
        light: Color(red: 0.82, green: 0.08, blue: 0.34), // #D11457 (High contrast against white)
        dark: Color(red: 1.00, green: 0.35, blue: 0.58)   // Radiant rose in dark mode
    )

    /// High-contrast secondary pink (Raspberry in Light, Petal Rose in Dark)
    static let pinkSecondary = dynamicColor(
        light: Color(red: 0.65, green: 0.10, blue: 0.30),
        dark: Color(red: 0.98, green: 0.58, blue: 0.74)
    )

    /// Adaptive page background (Soft blush in Light, Obsidian plum in Dark)
    static let appBackground = dynamicColor(
        light: Color(red: 0.98, green: 0.93, blue: 0.95), // Clean soft blush
        dark: Color(red: 0.09, green: 0.04, blue: 0.07)   // Deep obsidian rose
    )

    /// Adaptive card surface (Pure white in Light, Elevated dark berry in Dark)
    static let cardBackground = dynamicColor(
        light: Color(red: 1.00, green: 1.00, blue: 1.00), // Pure crisp white
        dark: Color(red: 0.16, green: 0.07, blue: 0.12)   // Elevated dark plum
    )

    /// Card border for crisp visual separation
    static let cardBorder = dynamicColor(
        light: Color(red: 0.91, green: 0.78, blue: 0.84),
        dark: Color(red: 0.34, green: 0.14, blue: 0.25)
    )

    /// Primary text color with guaranteed maximum contrast
    static let textPrimary = dynamicColor(
        light: Color(red: 0.10, green: 0.08, blue: 0.12), // Deep charcoal-black (#1A141E)
        dark: Color(red: 1.00, green: 1.00, blue: 1.00)   // Pure white
    )

    /// Secondary text color (Subtitles, captions) with verified WCAG AAA readability
    static let textSecondary = dynamicColor(
        light: Color(red: 0.34, green: 0.30, blue: 0.36), // Deep readable charcoal-slate
        dark: Color(red: 0.86, green: 0.76, blue: 0.82)   // Clear light rose-gray
    )

    /// Background for chips, unselected pills, and quote blocks
    static let chipBackground = dynamicColor(
        light: Color(red: 0.95, green: 0.89, blue: 0.92),
        dark: Color(red: 0.24, green: 0.10, blue: 0.18)
    )

    // Backwards compatibility aliases
    static var pinkBackground: Color { appBackground }
    static var pinkCard: Color { cardBackground }
    static var pinkBorder: Color { cardBorder }
}

public extension LinearGradient {
    /// High-contrast button gradient
    static var pinkButtonGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.88, green: 0.12, blue: 0.40),
                Color(red: 0.75, green: 0.06, blue: 0.32)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    /// Deep ruby-rose cover gradient with high contrast for white text
    static var pinkCoverGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.75, green: 0.08, blue: 0.34), // Deep rich ruby rose
                Color(red: 0.58, green: 0.05, blue: 0.26),
                Color(red: 0.40, green: 0.03, blue: 0.18)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

public extension View {
    func inlineTitleMode() -> some View {
        #if os(iOS)
        return self.navigationBarTitleDisplayMode(.inline)
        #else
        return self
        #endif
    }

    @ViewBuilder
    func adaptiveListStyle() -> some View {
        #if os(iOS)
        self.listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color.appBackground)
        #else
        self.listStyle(.inset)
        #endif
    }

    /// Premium card styling with sharp contrast and elegant depth
    func pinkCardStyle() -> some View {
        self
            .padding(14)
            .background(Color.cardBackground)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.cardBorder, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
    }
}

public extension ToolbarItemPlacement {
    static var adaptiveTrailing: ToolbarItemPlacement {
        #if os(iOS)
        return .topBarTrailing
        #else
        return .primaryAction
        #endif
    }
}
