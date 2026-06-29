//
//  AlertStore.swift
//  EarthquakeAlerts
//
//  Persists user alert rules to UserDefaults (JSON). Unlimited regions — free.
//

import Foundation
import SwiftUI

@Observable
final class AlertStore {
    private(set) var rules: [AlertRule] = []

    /// Shared storage key so background tasks can read rules without the (MainActor) store.
    static let storageKey = "alert_rules_v1"
    private var key: String { Self.storageKey }

    init() {
        load()
        seedDefaultIfNeeded()
    }

    func add(_ rule: AlertRule) {
        rules.append(rule)
        save()
    }

    func update(_ rule: AlertRule) {
        guard let idx = rules.firstIndex(where: { $0.id == rule.id }) else { return }
        rules[idx] = rule
        save()
    }

    func delete(at offsets: IndexSet) {
        rules.remove(atOffsets: offsets)
        save()
    }

    func toggle(_ rule: AlertRule) {
        guard let idx = rules.firstIndex(where: { $0.id == rule.id }) else { return }
        rules[idx].isEnabled.toggle()
        save()
    }

    // MARK: - Persistence

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([AlertRule].self, from: data) else { return }
        rules = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(rules) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    /// On first launch, create a default "Near Me" rule that follows the user.
    private func seedDefaultIfNeeded() {
        guard rules.isEmpty else { return }
        let nearMe = AlertRule(
            name: "Near Me",
            latitude: 0,
            longitude: 0,
            radiusKm: 300,
            minMagnitude: 4.5,
            followsUserLocation: true
        )
        rules = [nearMe]
        save()
    }
}
