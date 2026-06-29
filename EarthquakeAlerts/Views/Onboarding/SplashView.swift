//
//  SplashView.swift
//  EarthquakeAlerts
//
//  Brand launch moment (see docs/BRD.md §6 Screen 0).
//

import SwiftUI

struct SplashView: View {
    @State private var pulse = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.07, green: 0.09, blue: 0.16),
                         Color(red: 0.12, green: 0.14, blue: 0.24)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: DS.Spacing.lg) {
                ZStack {
                    ForEach(0..<3) { i in
                        Circle()
                            .stroke(Color.orange.opacity(0.4), lineWidth: 2)
                            .frame(width: pulse ? CGFloat(80 + i * 50) : 60,
                                   height: pulse ? CGFloat(80 + i * 50) : 60)
                            .opacity(pulse ? 0 : 0.8)
                            .animation(
                                .easeOut(duration: 1.6).repeatForever(autoreverses: false)
                                    .delay(Double(i) * 0.4),
                                value: pulse
                            )
                    }
                    Image(systemName: "waveform.path.ecg")
                        .font(.system(size: 44, weight: .bold))
                        .foregroundStyle(.orange)
                }

                Text("Earthquake Alerts")
                    .font(.title.weight(.bold))
                    .foregroundStyle(.white)
                Text("Real-time. Worldwide.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .onAppear { pulse = true }
    }
}

#Preview { SplashView() }
