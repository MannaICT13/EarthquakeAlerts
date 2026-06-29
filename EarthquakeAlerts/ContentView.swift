//
//  ContentView.swift
//  EarthquakeAlerts
//
//  Root tab navigation (see docs/BRD.md §9).
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            FeedView()
                .tabItem { Label("Feed", systemImage: "list.bullet.rectangle") }
            QuakeMapView()
                .tabItem { Label("Map", systemImage: "map") }
            AlertsView()
                .tabItem { Label("Alerts", systemImage: "bell") }
            SavedView()
                .tabItem { Label("Saved", systemImage: "bookmark") }
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
        .tint(.brandRed)
    }
}

#Preview {
    ContentView()
        .environment(LocationManager())
        .environment(NotificationManager())
        .environment(AlertStore())
        .environment(FavoritesStore())
}
