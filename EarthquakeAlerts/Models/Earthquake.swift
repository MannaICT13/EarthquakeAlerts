//
//  Earthquake.swift
//  EarthquakeAlerts
//
//  Domain model + USGS GeoJSON decoding.
//  Feed format: https://earthquake.usgs.gov/earthquakes/feed/v1.0/geojson.php
//

import Foundation
import CoreLocation

/// A single seismic event, normalized from a USGS GeoJSON `feature`.
struct Earthquake: Identifiable, Hashable, Codable {
    let id: String
    let magnitude: Double
    let place: String
    let time: Date
    let updated: Date?
    let depth: Double          // kilometers
    let latitude: Double
    let longitude: Double
    let tsunami: Bool
    let felt: Int?             // number of "Did You Feel It?" reports
    let cdi: Double?           // community intensity
    let mmi: Double?           // instrumental intensity
    let alertLevel: String?    // PAGER: green / yellow / orange / red
    let significance: Int?
    let detailURL: String?     // USGS web page

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var category: MagnitudeCategory { MagnitudeCategory(magnitude: magnitude) }

    var isSignificant: Bool { (significance ?? 0) >= 600 || magnitude >= 6.0 }
}

// MARK: - GeoJSON wire format

/// Top-level FeatureCollection returned by USGS feed & query endpoints.
struct USGSFeatureCollection: Decodable {
    let features: [USGSFeature]
}

struct USGSFeature: Decodable {
    let id: String
    let properties: Properties
    let geometry: Geometry?

    struct Properties: Decodable {
        let mag: Double?
        let place: String?
        let time: Double?      // epoch milliseconds
        let updated: Double?
        let tsunami: Int?
        let felt: Int?
        let cdi: Double?
        let mmi: Double?
        let alert: String?
        let sig: Int?
        let url: String?
    }

    struct Geometry: Decodable {
        let coordinates: [Double]   // [longitude, latitude, depth]
    }

    /// Maps the raw feature into the domain model, or nil if essential data is missing.
    func toEarthquake() -> Earthquake? {
        guard let coords = geometry?.coordinates, coords.count >= 2 else { return nil }
        let mag = properties.mag ?? 0
        let timeMs = properties.time ?? 0

        return Earthquake(
            id: id,
            magnitude: mag,
            place: properties.place ?? "Unknown location",
            time: Date(timeIntervalSince1970: timeMs / 1000),
            updated: properties.updated.map { Date(timeIntervalSince1970: $0 / 1000) },
            depth: coords.count >= 3 ? coords[2] : 0,
            latitude: coords[1],
            longitude: coords[0],
            tsunami: (properties.tsunami ?? 0) == 1,
            felt: properties.felt,
            cdi: properties.cdi,
            mmi: properties.mmi,
            alertLevel: properties.alert,
            significance: properties.sig,
            detailURL: properties.url
        )
    }
}
