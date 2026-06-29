//
//  OnboardingView.swift
//  EarthquakeAlerts
//
//  First-launch carousel with permission priming (see docs/BRD.md §6 Screen 1).
//  Never blocks app entry on permission denial.
//

import SwiftUI

struct OnboardingView: View {
    @Environment(LocationManager.self) private var location
    @Environment(NotificationManager.self) private var notifications
    @Environment(AlertStore.self) private var alertStore

    /// Called when the user finishes (or skips to the end of) onboarding.
    let onFinish: () -> Void

    @State private var page = 0
    @State private var alertThreshold: Double = 4.5

    private let lastPage = 3

    var body: some View {
        ZStack(alignment: .bottom) {
            backgroundGradient

            TabView(selection: $page) {
                welcomePage.tag(0)
                notificationsPage.tag(1)
                locationPage.tag(2)
                readyPage.tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: page)

            controls
        }
    }

    // MARK: - Pages

    private var welcomePage: some View {
        OnboardingPage(
            icon: "list.bullet.rectangle.portrait",
            accent: .orange,
            title: "Earthquakes, beautifully.",
            subtitle: "A live, color-coded feed of seismic activity worldwide — powered by the USGS."
        )
    }

    private var notificationsPage: some View {
        OnboardingPage(
            icon: "bell.badge.fill",
            accent: .red,
            title: "Get alerted first.",
            subtitle: "We'll notify you the moment a qualifying earthquake strikes near you."
        ) {
            Button {
                Task {
                    await notifications.requestPermission()
                    advance()
                }
            } label: {
                Label(notificationsButtonTitle, systemImage: "bell.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)
            .disabled(notifications.authorizationStatus == .authorized)
        }
    }

    private var locationPage: some View {
        OnboardingPage(
            icon: "location.fill",
            accent: .blue,
            title: "Alerts where it matters.",
            subtitle: "Use your location to show nearby quakes and alert you about events close to home."
        ) {
            VStack(spacing: DS.Spacing.lg) {
                VStack(spacing: DS.Spacing.sm) {
                    Text("Alert me for quakes stronger than")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.7))
                    Text("M \(Format.magnitude(alertThreshold))")
                        .font(.title2.weight(.bold).monospacedDigit())
                        .foregroundStyle(MagnitudeCategory(magnitude: alertThreshold).color)
                    Slider(value: $alertThreshold, in: 2...7, step: 0.5)
                        .tint(MagnitudeCategory(magnitude: alertThreshold).color)
                }
                .padding(DS.Spacing.lg)
                .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous))

                Button {
                    location.requestPermission()
                    advance()
                } label: {
                    Label(location.isAuthorized ? "Location Enabled" : "Allow Location", systemImage: "location.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.blue)
                .disabled(location.isAuthorized)
            }
        }
    }

    private var readyPage: some View {
        OnboardingPage(
            icon: "checkmark.seal.fill",
            accent: .green,
            title: "You're all set.",
            subtitle: "Everything is free — no ads, no paywalls. Stay safe out there."
        ) {
            Button {
                finish()
            } label: {
                Text("Start Exploring")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)
        }
    }

    // MARK: - Controls

    private var controls: some View {
        VStack(spacing: DS.Spacing.lg) {
            PageDots(count: lastPage + 1, current: page)

            HStack {
                if page < lastPage {
                    Button("Skip") { finish() }
                        .foregroundStyle(.white.opacity(0.6))
                    Spacer()
                    Button {
                        advance()
                    } label: {
                        Label("Next", systemImage: "arrow.right")
                            .labelStyle(.titleAndIcon)
                            .foregroundStyle(.white)
                    }
                }
            }
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, DS.Spacing.xl)
        }
        .padding(.bottom, DS.Spacing.xl)
    }

    private var notificationsButtonTitle: String {
        notifications.authorizationStatus == .authorized ? "Notifications Enabled" : "Enable Notifications"
    }

    // MARK: - Actions

    private func advance() {
        if page < lastPage {
            withAnimation { page += 1 }
        } else {
            finish()
        }
    }

    private func finish() {
        applyThreshold()
        onFinish()
    }

    /// Apply the chosen threshold to the seeded "Near Me" rule.
    private func applyThreshold() {
        if var rule = alertStore.rules.first(where: { $0.followsUserLocation }) {
            rule.minMagnitude = alertThreshold
            alertStore.update(rule)
        }
    }

    private var backgroundGradient: some View {
        LinearGradient(
            colors: [Color(red: 0.07, green: 0.09, blue: 0.16),
                     Color(red: 0.12, green: 0.14, blue: 0.24)],
            startPoint: .top, endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

// MARK: - Reusable page scaffold

private struct OnboardingPage<Content: View>: View {
    let icon: String
    let accent: Color
    let title: String
    let subtitle: String
    @ViewBuilder var content: Content

    init(icon: String, accent: Color, title: String, subtitle: String,
         @ViewBuilder content: () -> Content = { EmptyView() }) {
        self.icon = icon
        self.accent = accent
        self.title = title
        self.subtitle = subtitle
        self.content = content()
    }

    var body: some View {
        VStack(spacing: DS.Spacing.xl) {
            Spacer()
            Image(systemName: icon)
                .font(.system(size: 76, weight: .semibold))
                .foregroundStyle(accent.gradient)
                .shadow(color: accent.opacity(0.5), radius: 20)

            VStack(spacing: DS.Spacing.md) {
                Text(title)
                    .font(.largeTitle.weight(.bold))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.7))
                    .padding(.horizontal, DS.Spacing.md)
            }

            content
                .padding(.top, DS.Spacing.sm)

            Spacer()
            Spacer()
        }
        .padding(.horizontal, DS.Spacing.xl)
    }
}

private struct PageDots: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: DS.Spacing.sm) {
            ForEach(0..<count, id: \.self) { i in
                Capsule()
                    .fill(i == current ? Color.white : Color.white.opacity(0.3))
                    .frame(width: i == current ? 22 : 8, height: 8)
                    .animation(.spring(duration: 0.3), value: current)
            }
        }
    }
}
