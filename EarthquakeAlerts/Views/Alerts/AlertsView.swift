//
//  AlertsView.swift
//  EarthquakeAlerts
//
//  Manage alert rules + notification permission (see docs/BRD.md §6 Screen 6).
//

import SwiftUI

struct AlertsView: View {
    @Environment(AlertStore.self) private var alertStore
    @Environment(NotificationManager.self) private var notifications

    @State private var editing: AlertRule?
    @State private var showingNew = false

    var body: some View {
        NavigationStack {
            List {
                if notifications.authorizationStatus != .authorized {
                    Section { permissionRow }
                }

                Section {
                    ForEach(alertStore.rules) { rule in
                        Button {
                            if !rule.followsUserLocation { editing = rule }
                        } label: {
                            ruleRow(rule)
                        }
                        .buttonStyle(.plain)
                    }
                    .onDelete { alertStore.delete(at: $0) }
                } header: {
                    Text("Your Alert Regions")
                } footer: {
                    Text("Unlimited regions — free. You'll be notified when a qualifying earthquake occurs in any enabled region.")
                }
            }
            .navigationTitle("Alerts")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingNew = true } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingNew) {
                AlertRuleEditor(existing: nil) { alertStore.add($0) }
            }
            .sheet(item: $editing) { rule in
                AlertRuleEditor(existing: rule) { alertStore.update($0) }
            }
            .task { await notifications.refreshStatus() }
        }
    }

    private var permissionRow: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            Label("Enable Notifications", systemImage: "bell.badge")
                .font(.headline)
            Text("Allow notifications so we can alert you the moment a qualifying earthquake strikes.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Button("Enable Notifications") {
                Task { await notifications.requestPermission() }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(.vertical, DS.Spacing.xs)
    }

    private func ruleRow(_ rule: AlertRule) -> some View {
        HStack(spacing: DS.Spacing.md) {
            Image(systemName: rule.followsUserLocation ? "location.circle.fill" : "mappin.circle.fill")
                .font(.title2)
                .foregroundStyle(rule.isEnabled ? Color.accentColor : .secondary)

            VStack(alignment: .leading, spacing: 2) {
                Text(rule.name).font(.body.weight(.semibold))
                Text("M\(Format.magnitude(rule.minMagnitude))+ · within \(Int(rule.radiusKm)) km\(rule.tsunamiOnly ? " · tsunami" : "")")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Toggle("", isOn: Binding(
                get: { rule.isEnabled },
                set: { _ in alertStore.toggle(rule) }
            ))
            .labelsHidden()
        }
    }
}
