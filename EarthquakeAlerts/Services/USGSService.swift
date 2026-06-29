//
//  USGSService.swift
//  EarthquakeAlerts
//
//  Fetches earthquakes from the USGS Earthquake Hazards Program.
//  No API key required. Data ~updates every minute.
//

import Foundation
import CoreLocation

enum USGSError: LocalizedError {
    case badURL
    case badResponse(Int)
    case decoding(Error)

    var errorDescription: String? {
        switch self {
        case .badURL:               return "Couldn't build the request."
        case .badResponse(let code): return "Server returned an error (\(code))."
        case .decoding:             return "Couldn't read the earthquake data."
        }
    }
}

nonisolated struct USGSService {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    private static let feedBase = "https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/"
    private static let queryBase = "https://earthquake.usgs.gov/fdsnws/event/1/query"

    /// Fetches the summary feed for a time range (fast, CDN-cached).
    func fetchFeed(range: FeedRange) async throws -> [Earthquake] {
        guard let url = URL(string: Self.feedBase + range.feedSuffix + ".geojson") else {
            throw USGSError.badURL
        }
        return try await fetch(url: url)
    }

    /// Searches the full USGS archive via the FDSN event query API.
    /// Optionally constrained to a circle around `center`.
    func search(start: Date,
                end: Date,
                minMagnitude: Double,
                center: CLLocationCoordinate2D? = nil,
                radiusKm: Double? = nil,
                limit: Int = 200) async throws -> [Earthquake] {
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.dateFormat = "yyyy-MM-dd"

        var components = URLComponents(string: Self.queryBase)
        var items: [URLQueryItem] = [
            .init(name: "format", value: "geojson"),
            .init(name: "starttime", value: dateFormatter.string(from: start)),
            .init(name: "endtime", value: dateFormatter.string(from: end)),
            .init(name: "minmagnitude", value: String(minMagnitude)),
            .init(name: "orderby", value: "time"),
            .init(name: "limit", value: String(limit))
        ]
        if let center, let radiusKm {
            items.append(.init(name: "latitude", value: String(center.latitude)))
            items.append(.init(name: "longitude", value: String(center.longitude)))
            items.append(.init(name: "maxradiuskm", value: String(radiusKm)))
        }
        components?.queryItems = items

        guard let url = components?.url else { throw USGSError.badURL }
        return try await fetch(url: url)
    }

    private func fetch(url: URL) async throws -> [Earthquake] {
        var request = URLRequest(url: url)
        request.timeoutInterval = 20
        request.cachePolicy = .reloadRevalidatingCacheData

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw error
        }

        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw USGSError.badResponse(http.statusCode)
        }

        do {
            let collection = try JSONDecoder().decode(USGSFeatureCollection.self, from: data)
            return collection.features.compactMap { $0.toEarthquake() }
        } catch {
            throw USGSError.decoding(error)
        }
    }
}
