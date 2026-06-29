//
//  EarthquakeDetailView.swift
//  EarthquakeAlerts
//
//  Full detail for a single event (see docs/BRD.md §6 Screen 4).
//

import SwiftUI
import MapKit

struct EarthquakeDetailView: View {
    let quake: Earthquake

    @Environment(LocationManager.self) private var location
    @Environment(FavoritesStore.self) private var favorites
    @AppStorage("useMetric") private var useMetric = true
    @State private var camera: MapCameraPosition

    init(quake: Earthquake) {
        self.quake = quake
        _camera = State(initialValue: .region(MKCoordinateRegion(
            center: quake.coordinate,
            span: MKCoordinateSpan(latitudeDelta: 4, longitudeDelta: 4)
        )))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: DS.Spacing.lg) {
                header
                mapHeader
                statsGrid
                if quake.tsunami { tsunamiBanner }
                intensitySection
                actions
                attribution
            }
            .padding(DS.Spacing.lg)
        }
        .background(Color(.secondarySystemBackground).ignoresSafeArea())
        .navigationTitle("M\(Format.magnitude(quake.magnitude))")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    favorites.toggle(quake)
                } label: {
                    Image(systemName: favorites.isSaved(quake) ? "bookmark.fill" : "bookmark")
                }
                .accessibilityLabel(favorites.isSaved(quake) ? "Remove bookmark" : "Save earthquake")
            }
        }
    }

    // MARK: - Sections

    private var header: some View {
        HStack(spacing: DS.Spacing.lg) {
            MagnitudeBadge(magnitude: quake.magnitude, size: 84)
            VStack(alignment: .leading, spacing: DS.Spacing.xs) {
                Text(quake.category.rawValue)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(quake.category.color)
                Text(quake.place)
                    .font(.headline)
                    .lineLimit(3)
                Text(Format.relativeTime(quake.time))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DS.Spacing.lg)
        .card()
    }

    private var mapHeader: some View {
        Map(position: $camera, interactionModes: [.pan, .zoom]) {
            Annotation(quake.place, coordinate: quake.coordinate) {
                ZStack {
                    Circle()
                        .fill(quake.category.color.opacity(0.25))
                        .frame(width: 60, height: 60)
                    Circle()
                        .fill(quake.category.color)
                        .frame(width: 18, height: 18)
                        .overlay(Circle().strokeBorder(.white, lineWidth: 2))
                }
            }
        }
        .frame(height: 240)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous))
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: DS.Spacing.md) {
            StatTile(title: "Magnitude", value: Format.magnitude(quake.magnitude), system: "waveform.path.ecg")
            StatTile(title: "Depth", value: String(format: "%.1f km", quake.depth), system: "arrow.down.to.line")
            StatTile(title: "Local Time", value: Format.absoluteTime(quake.time), system: "clock")
            if let distance = Format.distance(from: location.location, to: quake.coordinate, useMetric: useMetric) {
                StatTile(title: "Distance", value: distance, system: "location.fill")
            }
            StatTile(title: "Coordinates",
                     value: String(format: "%.2f, %.2f", quake.latitude, quake.longitude),
                     system: "globe")
            if let sig = quake.significance {
                StatTile(title: "Significance", value: "\(sig)", system: "star.fill")
            }
        }
    }

    private var tsunamiBanner: some View {
        Label("Tsunami may have been generated. Check official warnings.", systemImage: "water.waves")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(DS.Spacing.md)
            .background(RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous).fill(Color.cyan.gradient))
    }

    @ViewBuilder
    private var intensitySection: some View {
        if quake.alertLevel != nil || quake.mmi != nil || quake.cdi != nil || (quake.felt ?? 0) > 0 {
            VStack(alignment: .leading, spacing: DS.Spacing.md) {
                Text("Intensity & Impact")
                    .font(.headline)
                HStack(spacing: DS.Spacing.md) {
                    if let alert = quake.alertLevel {
                        PagerChip(level: alert)
                    }
                    if let mmi = quake.mmi {
                        StatTile(title: "MMI", value: String(format: "%.1f", mmi), system: "gauge.with.dots.needle.50percent")
                    }
                    if let felt = quake.felt, felt > 0 {
                        StatTile(title: "Felt Reports", value: "\(felt)", system: "person.3.fill")
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(DS.Spacing.lg)
            .card()
        }
    }

    @ViewBuilder
    private var actions: some View {
        VStack(spacing: DS.Spacing.sm) {
            if let urlString = quake.detailURL, let url = URL(string: urlString) {
                Link(destination: url) {
                    Label("View on USGS", systemImage: "safari")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
            Button {
                openInMaps()
            } label: {
                Label("Open in Maps", systemImage: "map")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
    }

    private var attribution: some View {
        Text("Data provided by the U.S. Geological Survey. Not an official warning system.")
            .font(.caption2)
            .foregroundStyle(.tertiary)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
    }

    private func openInMaps() {
        let item: MKMapItem
        if #available(iOS 26.0, *) {
            item = MKMapItem(location: CLLocation(latitude: quake.latitude, longitude: quake.longitude),
                             address: nil)
        } else {
            item = MKMapItem(placemark: MKPlacemark(coordinate: quake.coordinate))
        }
        item.name = quake.place
        item.openInMaps()
    }
}

// MARK: - Small components

private struct StatTile: View {
    let title: String
    let value: String
    let system: String

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.xs) {
            Label(title, systemImage: system)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.callout.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DS.Spacing.md)
        .card()
    }
}

private struct PagerChip: View {
    let level: String

    private var color: Color {
        switch level.lowercased() {
        case "green":  return .green
        case "yellow": return .yellow
        case "orange": return .orange
        case "red":    return .red
        default:        return .gray
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.xs) {
            Label("PAGER", systemImage: "exclamationmark.shield.fill")
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
            Text(level.capitalized)
                .font(.callout.weight(.bold))
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DS.Spacing.md)
        .card()
    }
}
