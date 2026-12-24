//
//  AppRouter.swift
//  FARD
//

import Observation

/// Carries a request from a tapped notification to the screens.
/// Home reads it, opens the adhkar, and sets it back to nil.
@Observable
final class AppRouter {
    static let shared = AppRouter()

    var adhkarToOpen: AdhkarTime?
}
