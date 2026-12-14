//
//  AppLocale.swift
//  FARD
//

import Foundation

/// The one language setting of the app: Arabic with Arabic-Indic digits
/// (٣:٠٠ instead of 3:00), as in the design.
enum AppLocale {
    /// "@numbers=arab" asks for Arabic-Indic digits. Plain "ar" may use 0-9.
    static let arabic = Locale(identifier: "ar@numbers=arab")
}
