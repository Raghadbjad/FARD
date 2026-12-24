//
//  AdhkarTime.swift
//  FARD
//

import SwiftUI

/// The two sets of adhkar. The raw value is also the key in `adhkar.json`
/// and in the saved progress, so do not rename the cases.
enum AdhkarTime: String, CaseIterable, Identifiable {
    case morning
    case evening

    // Identifiable lets us open a full screen for the chosen set.
    var id: Self { self }

    var title: LocalizedStringKey {
        switch self {
        case .morning: "adhkar.morning"
        case .evening: "adhkar.evening"
        }
    }

    var icon: String {
        switch self {
        case .morning: "sun.horizon"
        case .evening: "moon"
        }
    }
}
