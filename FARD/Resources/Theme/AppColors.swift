//
//  AppColors.swift
//  FARD
//

import SwiftUI

/// All the colors of the app in one place.
///
/// The real color values live in `Assets.xcassets` (one color set per token).
/// Xcode reads that catalog and generates a `ColorResource` for each color set,
/// so `Color(.card)` is checked by the compiler: a typo will not build.
/// To change the look of the app, change the color set, not this file.
enum AppColors {
    /// Screen background. Figma: #070B14
    static let background = Color(.background)

    /// Card background. Figma: #0F1626
    static let card = Color(.card)

    /// Thin border around cards and buttons. Figma: #1B2438
    static let border = Color(.border)

    /// Main text color. Figma: #E9EEF5
    static let primaryText = Color(.primaryText)

    /// Secondary, quieter text. Figma: #8C98AD
    static let mutedText = Color(.muted)

    /// Light blue used for actions and the selected tab. Figma: #A8D8F0
    /// It is the app-wide accent color, so SwiftUI also uses it as the tint.
    static let accent = Color.accentColor

    /// Border of highlighted cards, e.g. the daily dua card. Figma: #2A4A5E
    static let accentBorder = Color(.accentBorder)

    /// Background of the bottom tab bar. Figma: #0A101D
    static let tabBar = Color(.tabBar)
}
