//
//  EarthquakeAlertsApp.swift
//  EarthquakeAlerts
//
//  Created by Md Khaled Hasan on 29/6/26.
//

import SwiftUI
import CoreLocation

@main
struct EarthquakeAlertsApp: App {
    @State private var location = LocationManager()
    @State private var notifications = NotificationManager()
    @State private var alertStore = AlertStore()
    @State private var favorites = FavoritesStore()

    @AppStorage("appearance") private var appearance = "system"
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(location)
                .environment(notifications)
                .environment(alertStore)
                .environment(favorites)
                .preferredColorScheme(colorScheme)
                .task {
                    // Onboarding requests location/notification permissions at the
                    // appropriate moment; here we just sync current status.
                    await notifications.refreshStatus()
                }
        }
        .onChange(of: scenePhase) { _, phase in
            // When the app is backgrounded, queue the next background refresh.
            if phase == .background {
                BackgroundRefresh.schedule()
            }
        }
        .backgroundTask(.appRefresh(BackgroundRefresh.taskID)) {
            await BackgroundRefresh.performRefresh()
            BackgroundRefresh.schedule()
        }
    }

    private var colorScheme: ColorScheme? {
        switch appearance {
        case "light": return .light
        case "dark":  return .dark
        default:       return nil
        }
    }
}
