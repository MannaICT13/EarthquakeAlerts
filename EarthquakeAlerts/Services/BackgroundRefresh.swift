//
//  BackgroundRefresh.swift
//  EarthquakeAlerts
//
//  Schedules and performs background feed refreshes so alerts fire even when
//  the app is closed (see docs/BRD.md §8). Registration is handled by the
//  SwiftUI `.backgroundTask(.appRefresh:)` modifier in the app entry.
//

import Foundation
import BackgroundTasks

enum BackgroundRefresh {
    /// Must match the identifier in Info.plist `BGTaskSchedulerPermittedIdentifiers`
    /// and the `.backgroundTask(.appRefresh(...))` modifier.
    static let taskID = "com.khaled.EarthquakeAlerts.refresh"

    /// Minimum spacing between background runs (the system decides the actual time).
    private static let interval: TimeInterval = 15 * 60

    /// Ask the system to schedule the next background refresh.
    nonisolated static func schedule() {
        let request = BGAppRefreshTaskRequest(identifier: taskID)
        request.earliestBeginDate = Date(timeIntervalSinceNow: interval)
        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            // Submission can fail in the simulator or when disabled in Settings; non-fatal.
        }
    }

    /// Fetch the latest feed and fire notifications for any new qualifying quakes.
    nonisolated static func performRefresh() async {
        guard let quakes = try? await USGSService().fetchFeed(range: .day) else { return }
        let rules = loadRules()
        AlertEvaluator.process(
            quakes: quakes,
            rules: rules,
            userLocation: LocationManager.lastKnownLocation
        )
    }

    /// Reads alert rules straight from storage (the MainActor store isn't available here).
    nonisolated private static func loadRules() -> [AlertRule] {
        guard let data = UserDefaults.standard.data(forKey: AlertStore.storageKey),
              let decoded = try? JSONDecoder().decode([AlertRule].self, from: data) else { return [] }
        return decoded
    }
}
