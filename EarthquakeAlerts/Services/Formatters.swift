//
//  Formatters.swift
//  EarthquakeAlerts
//
//  Shared display helpers for time, distance, depth, magnitude.
//

import Foundation
import CoreLocation

enum Format {
    private static let relative: RelativeDateTimeFormatter = {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .abbreviated
        return f
    }()

    static func relativeTime(_ date: Date) -> String {
        relative.localizedString(for: date, relativeTo: .now)
    }

    static func absoluteTime(_ date: Date) -> String {
        date.formatted(date: .abbreviated, time: .shortened)
    }

    static func magnitude(_ value: Double) -> String {
        String(format: "%.1f", value)
    }

    static func depth(_ km: Double) -> String {
        String(format: "%.0f km deep", km)
    }

    /// Distance from a user location to a coordinate, respecting the metric preference.
    static func distance(from user: CLLocation?, to coordinate: CLLocationCoordinate2D, useMetric: Bool) -> String? {
        guard let user else { return nil }
        let target = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        let meters = user.distance(from: target)
        if useMetric {
            return String(format: "%.0f km away", meters / 1000)
        } else {
            return String(format: "%.0f mi away", meters / 1609.34)
        }
    }
}
