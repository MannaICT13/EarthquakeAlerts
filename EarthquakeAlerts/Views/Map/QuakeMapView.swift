//
//  QuakeMapView.swift
//  EarthquakeAlerts
//
//  Spatial exploration of recent quakes (see docs/BRD.md §6 Screen 5).
//

import SwiftUI
import MapKit

struct QuakeMapView: View {
    @Environment(LocationManager.self) private var location

    @State private var model = FeedViewModel()
    @State private var camera: MapCameraPosition = .automatic
    @State private var minMagnitude: Double = 2.5
    @State private var selected: Earthquake?

    private var quakes: [Earthquake] {
        model.rawQuakes.filter { $0.magnitude >= minMagnitude }
    }

    var body: some View {
        NavigationStack {
            Map(position: $camera, selection: $selected) {
                UserAnnotation()
                ForEach(quakes) { quake in
                    Annotation(coordinate: quake.coordinate) {
                        QuakePin(quake: quake)
                    } label: {
                        Text("")
                    }
                    .tag(quake)
                }
            }
            .mapStyle(.standard(elevation: .flat))
            .mapControls {
                MapUserLocationButton()
                MapCompass()
            }
            .overlay(alignment: .top) { magnitudeControl }
            .overlay(alignment: .bottomLeading) { legend }
            .navigationTitle("Map")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $selected) { quake in
                NavigationStack {
                    EarthquakeDetailView(quake: quake)
                }
                .presentationDetents([.large])
            }
            .task {
                model.filter.range = .week
                await model.load()
            }
        }
    }

    private var magnitudeControl: some View {
        VStack(spacing: DS.Spacing.xs) {
            HStack {
                Text("Showing M\(Format.magnitude(minMagnitude))+")
                    .font(.caption.weight(.semibold))
                Spacer()
                Text("\(quakes.count) events")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Slider(value: $minMagnitude, in: 0...7, step: 0.5)
        }
        .padding(DS.Spacing.md)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous))
        .padding(DS.Spacing.md)
    }

    private var legend: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.xs) {
            ForEach([("7+", MagnitudeCategory.major), ("6+", .strong), ("4.5+", .moderate), ("2.5+", .light)], id: \.0) { item in
                HStack(spacing: DS.Spacing.sm) {
                    Circle().fill(item.1.color).frame(width: 10, height: 10)
                    Text(item.0).font(.caption2)
                }
            }
        }
        .padding(DS.Spacing.sm)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.sm, style: .continuous))
        .padding(DS.Spacing.md)
    }
}

private struct QuakePin: View {
    let quake: Earthquake

    /// Size scales with magnitude for quick visual scanning.
    private var size: CGFloat { max(12, min(40, CGFloat(quake.magnitude) * 5)) }

    var body: some View {
        Circle()
            .fill(quake.category.color.opacity(0.85))
            .frame(width: size, height: size)
            .overlay(Circle().strokeBorder(.white.opacity(0.9), lineWidth: 1.5))
            .shadow(radius: 2)
    }
}
