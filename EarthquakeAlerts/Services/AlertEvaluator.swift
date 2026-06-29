//
//  AlertEvaluator.swift
//  EarthquakeAlerts
//
//  Shared, background-safe logic for matching earthquakes against alert rules
//  and scheduling local notifications. Used by both the foreground refresh and
//  the BGTaskScheduler background refresh (see docs/BRD.md §8).
//
//  Marked `nonisolated` so it can run off the main actor inside a background task.
//

import Foundation
import UserNotifications
import CoreLocation

enum AlertEvaluator {
    private static let notifiedKey = "notified_quake_ids_v1"
    private static let maxRemembered = 800

    /// Evaluates quakes against rules and fires a notification for each new match.
    /// Deduplicated across launches via UserDefaults.
    nonisolated static func process(quakes: [Earthquake], rules: [AlertRule], userLocation: CLLocation?) {
        guard !rules.isEmpty else { return }

        var notified = loadNotified()
        var didChange = false

        for quake in quakes where !notified.contains(quake.id) {
            guard rules.contains(where: { $0.matches(quake, userLocation: userLocation) }) else { continue }
            schedule(for: quake)
            notified.insert(quake.id)
            didChange = true
        }

        if didChange { saveNotified(notified) }
    }

    // MARK: - Notification content

    nonisolated private static func schedule(for quake: Earthquake) {
        let content = UNMutableNotificationContent()
        content.title = String(format: "M%.1f — %@", quake.magnitude, quake.category.rawValue)
        content.body = quake.place + (quake.tsunami ? " · 🌊 Tsunami possible" : "")
        content.sound = .default
        content.userInfo = ["quakeID": quake.id]
        content.interruptionLevel = quake.isSignificant ? .timeSensitive : .active

        let request = UNNotificationRequest(identifier: quake.id, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }

    // MARK: - Dedup persistence

    nonisolated private static func loadNotified() -> Set<String> {
        Set(UserDefaults.standard.stringArray(forKey: notifiedKey) ?? [])
    }

    nonisolated private static func saveNotified(_ set: Set<String>) {
        // Keep the list bounded so it doesn't grow without limit.
        let bounded = Array(set.prefix(maxRemembered))
        UserDefaults.standard.set(bounded, forKey: notifiedKey)
    }
}
