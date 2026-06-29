//
//  NotificationManager.swift
//  EarthquakeAlerts
//
//  Local notifications for v1.0 (see docs/BRD.md §8). When new qualifying
//  events appear while the app refreshes, fire a local notification.
//  Server-assisted APNs push is planned for v1.1.
//

import Foundation
import UserNotifications
import CoreLocation

@Observable
final class NotificationManager {
    var authorizationStatus: UNAuthorizationStatus = .notDetermined

    func refreshStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        authorizationStatus = settings.authorizationStatus
    }

    @discardableResult
    func requestPermission() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            await refreshStatus()
            return granted
        } catch {
            return false
        }
    }

    /// Evaluates new earthquakes against the rules and schedules notifications for matches.
    func evaluate(quakes: [Earthquake], rules: [AlertRule], userLocation: CLLocation?) {
        guard authorizationStatus == .authorized else { return }
        AlertEvaluator.process(quakes: quakes, rules: rules, userLocation: userLocation)
    }
}
