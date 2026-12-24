//
//  NotificationDelegate.swift
//  FARD
//

import UIKit
import UserNotifications

/// By default iOS hides a notification when its app is open.
/// This small delegate asks iOS to show the reminder banner anyway,
/// and opens the adhkar when their reminder is tapped.
final class NotificationDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }

    /// iOS calls this on the main thread, so it is safe to use the router.
    /// (The `async` version of this method can finish off the main thread and crash.)
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let identifier = response.notification.request.identifier
        MainActor.assumeIsolated {
            if let time = AdhkarReminderService.time(fromNotification: identifier) {
                AppRouter.shared.adhkarToOpen = time
            }
        }
        completionHandler()
    }
}
