//
//  FilterSheet.swift
//  EarthquakeAlerts
//
//  Refine the feed (see docs/BRD.md §6 Screen 3). All controls free.
//

import SwiftUI

struct FilterSheet: View {
    @Binding var filter: FeedFilter
    var locationAvailable: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Time Range") {
                    Picker("Range", selection: $filter.range) {
                        ForEach(FeedRange.allCases) { range in
                            Label(range.rawValue, systemImage: range.systemImage).tag(range)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Minimum Magnitude") {
                    VStack(alignment: .leading) {
                        HStack {
                            Text("M \(Format.magnitude(filter.minMagnitude))+")
                                .font(.headline.monospacedDigit())
                                .foregroundStyle(MagnitudeCategory(magnitude: filter.minMagnitude).color)
                            Spacer()
                            Text(MagnitudeCategory(magnitude: filter.minMagnitude).rawValue)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Slider(value: $filter.minMagnitude, in: 0...8, step: 0.5)
                    }
                }

                Section("Sort By") {
                    Picker("Sort", selection: $filter.sort) {
                        ForEach(FeedSort.allCases) { sort in
                            Label(sort.rawValue, systemImage: sort.systemImage).tag(sort)
                        }
                    }
                    .pickerStyle(.inline)
                    .disabled(false)
                }

                Section {
                    Toggle(isOn: $filter.nearMeOnly) {
                        Label("Near Me only", systemImage: "location.circle")
                    }
                    .disabled(!locationAvailable)

                    Toggle(isOn: $filter.tsunamiOnly) {
                        Label("Tsunami events only", systemImage: "water.waves")
                    }
                } footer: {
                    if !locationAvailable {
                        Text("Enable location access to filter and sort by distance.")
                    }
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
