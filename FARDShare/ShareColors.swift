//
//  ShareColors.swift
//  FARDShare
//

import SwiftUI

/// The app's colors and dua font, written out here because the extension
/// cannot read the app's asset catalog. Same values as the design tokens.
enum ShareColors {
    static let background = Color(red: 0x07 / 255, green: 0x0B / 255, blue: 0x14 / 255)  // #070B14
    static let card = Color(red: 0x0F / 255, green: 0x16 / 255, blue: 0x26 / 255)        // #0F1626
    static let border = Color(red: 0x1B / 255, green: 0x24 / 255, blue: 0x38 / 255)      // #1B2438
    static let primaryText = Color(red: 0xE9 / 255, green: 0xEE / 255, blue: 0xF5 / 255) // #E9EEF5
    static let muted = Color(red: 0x8C / 255, green: 0x98 / 255, blue: 0xAD / 255)       // #8C98AD
    static let accent = Color(red: 0xA8 / 255, green: 0xD8 / 255, blue: 0xF0 / 255)      // #A8D8F0

    /// Amiri, growing with the user's text size. Listed in Info.plist (UIAppFonts).
    static func dua(size: CGFloat) -> Font {
        .custom("Amiri-Regular", size: size, relativeTo: .title)
    }
}
