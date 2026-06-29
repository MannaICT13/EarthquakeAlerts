//
//  SettingsView.swift
//  EarthquakeAlerts
//
//  Preferences, attribution, disclaimer (see docs/BRD.md §6 Screen 11).
//  Phase 1: fully free, no ads, no purchases.
//

import SwiftUI

struct SettingsView: View {
    @Environment(LocationManager.self) private var location
    @Environment(NotificationManager.self) private var notifications
    @AppStorage("useMetric") private var useMetric = true
    @AppStorage("appearance") private var appearance = "system"

    var body: some View {
        NavigationStack {
            Form {
                Section("Notifications") {
                    HStack {
                        Label("Permission", systemImage: "bell")
                        Spacer()
                        Text(notificationStatusText)
                            .foregroundStyle(.secondary)
                    }
                    if notifications.authorizationStatus != .authorized {
                        Button("Request Notification Access") {
                            Task { await notifications.requestPermission() }
                        }
                    }
                }

                Section("Location") {
                    HStack {
                        Label("Permission", systemImage: "location")
                        Spacer()
                        Text(location.isAuthorized ? "Allowed" : "Not allowed")
                            .foregroundStyle(.secondary)
                    }
                    if !location.isAuthorized {
                        Button("Request Location Access") {
                            location.requestPermission()
                        }
                    }
                }

                Section("Units & Display") {
                    Toggle("Use Metric (km)", isOn: $useMetric)
                    Picker("Appearance", selection: $appearance) {
                        Text("System").tag("system")
                        Text("Light").tag("light")
                        Text("Dark").tag("dark")
                    }
                }

                Section("About") {
                    Link(destination: URL(string: "https://earthquake.usgs.gov")!) {
                        Label("Data Source: USGS", systemImage: "globe")
                    }
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(appVersion).foregroundStyle(.secondary)
                    }
                }

                Section {
                    Text("Data provided by the U.S. Geological Survey. This app is not an official warning system; do not rely on it as your sole source for emergency decisions.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
        }
    }

    private var notificationStatusText: String {
        switch notifications.authorizationStatus {
        case .authorized, .provisional, .ephemeral: return "Allowed"
        case .denied: return "Denied"
        default: return "Not set"
        }
    }

    private var appVersion: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(v) (\(b))"
    }
}
