//
//  FeedViewModel.swift
//  EarthquakeAlerts
//
//  Loads, filters, sorts, and caches the earthquake feed.
//

import Foundation
import CoreLocation

@Observable
final class FeedViewModel {
    enum LoadState: Equatable {
        case idle
        case loading
        case loaded(Date)        // last refresh time
        case failed(String)
    }

    var filter = FeedFilter()
    var state: LoadState = .idle

    /// All quakes fetched for the current range (unfiltered).
    private var allQuakes: [Earthquake] = []

    private let service: USGSService

    init(service: USGSService = USGSService()) {
        self.service = service
    }

    /// The feed after applying magnitude/tsunami/near-me filters and sorting.
    func displayedQuakes(userLocation: CLLocation?) -> [Earthquake] {
        var result = allQuakes.filter { $0.magnitude >= filter.minMagnitude }

        if filter.tsunamiOnly {
            result = result.filter(\.tsunami)
        }

        if filter.nearMeOnly, let user = userLocation {
            result = result.filter { quake in
                let loc = CLLocation(latitude: quake.latitude, longitude: quake.longitude)
                return user.distance(from: loc) <= 500_000   // within 500 km
            }
        }

        switch filter.sort {
        case .timeDescending:
            result.sort { $0.time > $1.time }
        case .magnitudeDescending:
            result.sort { $0.magnitude > $1.magnitude }
        case .distanceAscending:
            if let user = userLocation {
                result.sort {
                    let a = CLLocation(latitude: $0.latitude, longitude: $0.longitude)
                    let b = CLLocation(latitude: $1.latitude, longitude: $1.longitude)
                    return user.distance(from: a) < user.distance(from: b)
                }
            }
        }
        return result
    }

    /// The most significant recent quake, for the pinned banner.
    var significantQuake: Earthquake? {
        allQuakes.filter(\.isSignificant).max { $0.time < $1.time }
    }

    var rawQuakes: [Earthquake] { allQuakes }

    @MainActor
    func load() async {
        if case .loading = state { return }
        state = .loading
        do {
            let quakes = try await service.fetchFeed(range: filter.range)
            allQuakes = quakes
            state = .loaded(.now)
        } catch {
            // Keep any previously loaded data visible on failure.
            let message = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            state = .failed(message)
        }
    }
}
