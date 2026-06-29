//
//  SearchView.swift
//  EarthquakeAlerts
//
//  Query the full USGS archive (see docs/BRD.md §6 Screen 9).
//  Free: full archive for everyone.
//

import SwiftUI
import CoreLocation

@MainActor
@Observable
final class SearchViewModel {
    enum State: Equatable {
        case idle
        case searching
        case results([Earthquake])
        case failed(String)
    }

    var place: String = ""
    var minMagnitude: Double = 4.0
    var radiusKm: Double = 500
    var startDate: Date = Calendar.current.date(byAdding: .month, value: -1, to: .now) ?? .now
    var endDate: Date = .now
    var state: State = .idle

    private let service = USGSService()
    private let geocoder = CLGeocoder()

    func run() async {
        state = .searching
        do {
            var center: CLLocationCoordinate2D?
            let trimmed = place.trimmingCharacters(in: .whitespaces)
            if !trimmed.isEmpty {
                let placemarks = try? await geocoder.geocodeAddressString(trimmed)
                guard let coord = placemarks?.first?.location?.coordinate else {
                    state = .failed("Couldn't find “\(trimmed)”. Try a different place.")
                    return
                }
                center = coord
            }

            let results = try await service.search(
                start: startDate,
                end: endDate,
                minMagnitude: minMagnitude,
                center: center,
                radiusKm: center != nil ? radiusKm : nil
            )
            state = .results(results)
        } catch {
            let message = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            state = .failed(message)
        }
    }
}

struct SearchView: View {
    @Environment(LocationManager.self) private var location
    @AppStorage("useMetric") private var useMetric = true
    @State private var model = SearchViewModel()

    var body: some View {
        Form {
            Section("Place (optional)") {
                TextField("City, region, or country", text: $model.place)
                    .textInputAutocapitalization(.words)
                if !model.place.isEmpty {
                    VStack(alignment: .leading) {
                        Text("Within \(Int(model.radiusKm)) km")
                            .font(.caption).foregroundStyle(.secondary)
                        Slider(value: $model.radiusKm, in: 100...2000, step: 100)
                    }
                }
            }

            Section("Date Range") {
                DatePicker("From", selection: $model.startDate, in: ...model.endDate, displayedComponents: .date)
                DatePicker("To", selection: $model.endDate, in: model.startDate...Date(), displayedComponents: .date)
            }

            Section("Minimum Magnitude") {
                VStack(alignment: .leading) {
                    Text("M \(Format.magnitude(model.minMagnitude))+")
                        .font(.headline)
                        .foregroundStyle(MagnitudeCategory(magnitude: model.minMagnitude).color)
                    Slider(value: $model.minMagnitude, in: 0...8, step: 0.5)
                }
            }

            Section {
                Button {
                    Task { await model.run() }
                } label: {
                    HStack {
                        Spacer()
                        if case .searching = model.state {
                            ProgressView()
                        } else {
                            Label("Search", systemImage: "magnifyingglass")
                        }
                        Spacer()
                    }
                }
                .disabled(isSearching)
            }

            resultsSection
        }
        .navigationTitle("Search")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var isSearching: Bool {
        if case .searching = model.state { return true }
        return false
    }

    @ViewBuilder
    private var resultsSection: some View {
        switch model.state {
        case .results(let quakes) where quakes.isEmpty:
            Section {
                ContentUnavailableView("No matches", systemImage: "magnifyingglass",
                                       description: Text("Try a wider date range or lower magnitude."))
            }
        case .results(let quakes):
            Section("\(quakes.count) Results") {
                ForEach(quakes) { quake in
                    NavigationLink(value: quake) {
                        EarthquakeRow(quake: quake, userLocation: location.location, useMetric: useMetric)
                            .padding(.vertical, DS.Spacing.xs)
                    }
                    .listRowInsets(EdgeInsets(top: 4, leading: 8, bottom: 4, trailing: 8))
                }
            }
        case .failed(let message):
            Section {
                Label(message, systemImage: "exclamationmark.triangle")
                    .foregroundStyle(.secondary)
            }
        default:
            EmptyView()
        }
    }
}
