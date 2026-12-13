//
//  AppFonts.swift
//  FARD
//

import SwiftUI
import CoreText

/// All the fonts of the app in one place.
///
/// - The UI uses the system font, so Dynamic Type works out of the box.
/// - Dua text uses Amiri, a classic Arabic font with an open license.
enum AppFonts {
    /// File names of the bundled Amiri fonts (inside Resources/Fonts).
    private static let amiriFiles = ["Amiri-Regular", "Amiri-Bold"]

    /// The names iOS uses to find each font after it is registered.
    private static let amiriRegularName = "Amiri-Regular"
    private static let amiriBoldName = "Amiri-Bold"

    /// Font for dua text.
    /// `relativeTo` makes the size grow and shrink with the user's Dynamic Type setting.
    static func dua(size: CGFloat = 26, bold: Bool = false) -> Font {
        let name = bold ? amiriBoldName : amiriRegularName
        return .custom(name, size: size, relativeTo: .title)
    }

    /// Tells iOS about the bundled Amiri font files.
    ///
    /// We register the fonts in code instead of listing them in Info.plist,
    /// because this project lets Xcode generate Info.plist for us.
    /// Call this once, when the app starts.
    static func registerBundledFonts() {
        for fileName in amiriFiles {
            guard let url = Bundle.main.url(forResource: fileName, withExtension: "ttf") else {
                // The file is missing from the app bundle. The app still works,
                // dua text just falls back to the system font.
                print("Font file not found: \(fileName).ttf")
                continue
            }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}
