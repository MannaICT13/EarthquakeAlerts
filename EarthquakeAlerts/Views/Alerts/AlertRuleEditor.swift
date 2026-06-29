//
//  AlertRuleEditor.swift
//  EarthquakeAlerts
//
//  Create / edit an alert region (see docs/BRD.md §6 Screen 6).
//

import SwiftUI
import MapKit

struct AlertRuleEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(LocationManager.self) private var location

    /// nil = creating a new rule.
    let existing: AlertRule?
    let onSave: (AlertRule) -> Void

    @State private var name: String
    @State private var minMagnitude: Double
    @State private var radiusKm: Double
    @State private var tsunamiOnly: Bool
    @State private var camera: MapCameraPosition
    @State private var center: CLLocationCoordinate2D

    init(existing: AlertRule?, onSave: @escaping (AlertRule) -> Void) {
        self.existing = existing
        self.onSave = onSave
        let start = existing?.coordinate
            ?? CLLocationCoordinate2D(latitude: 37.77, longitude: -122.42)
        _name = State(initialValue: existing?.name ?? "New Region")
        _minMagnitude = State(initialValue: existing?.minMagnitude ?? 4.5)
        _radiusKm = State(initialValue: existing?.radiusKm ?? 250)
        _tsunamiOnly = State(initialValue: existing?.tsunamiOnly ?? false)
        _center = State(initialValue: start)
        _camera = State(initialValue: .region(MKCoordinateRegion(
            center: start,
            span: MKCoordinateSpan(latitudeDelta: 8, longitudeDelta: 8)
        )))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Region Name") {
                    TextField("e.g. Home, Tokyo, Parents", text: $name)
                }

                Section("Location") {
                    ZStack {
                        Map(position: $camera)
                            .frame(height: 200)
                            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.sm, style: .continuous))
                            .onMapCameraChange { context in
                                center = context.region.center
                            }
                        Image(systemName: "mappin.circle.fill")
                            .font(.title)
                            .foregroundStyle(.red)
                            .shadow(radius: 2)
                            .allowsHitTesting(false)
                    }
                    if location.isAuthorized {
                        Button {
                            if let loc = location.location {
                                center = loc.coordinate
                                camera = .region(MKCoordinateRegion(
                                    center: loc.coordinate,
                                    span: MKCoordinateSpan(latitudeDelta: 8, longitudeDelta: 8)))
                            }
                        } label: {
                            Label("Center on my location", systemImage: "location.fill")
                        }
                    }
                    Text(String(format: "Center: %.2f, %.2f", center.latitude, center.longitude))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Radius") {
                    VStack(alignment: .leading) {
                        Text("\(Int(radiusKm)) km")
                            .font(.headline)
                        Slider(value: $radiusKm, in: 50...2000, step: 50)
                    }
                }

                Section("Trigger When") {
                    VStack(alignment: .leading) {
                        Text("Magnitude ≥ \(Format.magnitude(minMagnitude))")
                            .font(.headline)
                            .foregroundStyle(MagnitudeCategory(magnitude: minMagnitude).color)
                        Slider(value: $minMagnitude, in: 1...8, step: 0.5)
                    }
                    Toggle("Tsunami events only", isOn: $tsunamiOnly)
                }
            }
            .navigationTitle(existing == nil ? "New Alert" : "Edit Alert")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private func save() {
        var rule = existing ?? AlertRule(
            name: name, latitude: center.latitude, longitude: center.longitude,
            radiusKm: radiusKm, minMagnitude: minMagnitude
        )
        rule.name = name
        rule.latitude = center.latitude
        rule.longitude = center.longitude
        rule.radiusKm = radiusKm
        rule.minMagnitude = minMagnitude
        rule.tsunamiOnly = tsunamiOnly
        onSave(rule)
        dismiss()
    }
}
