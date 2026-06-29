//
//  EarthquakeRow.swift
//  EarthquakeAlerts
//
//  A single feed card (see docs/BRD.md §6 Screen 2).
//

import SwiftUI
import CoreLocation

struct EarthquakeRow: View {
    let quake: Earthquake
    let userLocation: CLLocation?
    var useMetric: Bool = true

    var body: some View {
        HStack(spacing: DS.Spacing.md) {
            MagnitudeBadge(magnitude: quake.magnitude)

            VStack(alignment: .leading, spacing: DS.Spacing.xs) {
                Text(quake.place)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)
                    .foregroundStyle(.primary)

                HStack(spacing: DS.Spacing.sm) {
                    Label(Format.relativeTime(quake.time), systemImage: "clock")
                    Text("·")
                    Text(Format.depth(quake.depth))
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)

                HStack(spacing: DS.Spacing.sm) {
                    if let distance = Format.distance(from: userLocation, to: quake.coordinate, useMetric: useMetric) {
                        Label(distance, systemImage: "location.fill")
                            .foregroundStyle(.secondary)
                    }
                    if quake.tsunami {
                        Label("Tsunami", systemImage: "water.waves")
                            .foregroundStyle(.cyan)
                    }
                    if let felt = quake.felt, felt > 0 {
                        Label("\(felt) felt", systemImage: "dot.radiowaves.left.and.right")
                            .foregroundStyle(.secondary)
                    }
                }
                .font(.caption2.weight(.medium))
                .lineLimit(1)
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(.tertiary)
        }
        .padding(DS.Spacing.md)
        .card()
    }
}
