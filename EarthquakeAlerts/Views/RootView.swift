//
//  RootView.swift
//  EarthquakeAlerts
//
//  Orchestrates the launch flow: Splash → Onboarding (first run) → main app.
//

import SwiftUI

struct RootView: View {
    @AppStorage("hasOnboarded") private var hasOnboarded = false
    @State private var showingSplash = true

    var body: some View {
        ZStack {
            if showingSplash {
                SplashView()
                    .transition(.opacity)
            } else if !hasOnboarded {
                OnboardingView {
                    withAnimation { hasOnboarded = true }
                }
                .transition(.opacity)
            } else {
                ContentView()
                    .transition(.opacity)
            }
        }
        .task {
            // Brief brand moment while the first feed prefetches.
            try? await Task.sleep(for: .seconds(1.4))
            withAnimation { showingSplash = false }
        }
    }
}
