//
//  AlertRule.swift
//  EarthquakeAlerts
//
//  A user-defined notification rule for a geographic region.
//  All alert features are free (see docs/BRD.md §5).
//

import Foundation
import CoreLocation

struct AlertRule: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var latitude: Double
    var longitude: Double
    var radiusKm: Double          // alert if quake within this radius
    var minMagnitude: Double
    var tsunamiOnly: Bool = false
    var isEnabled: Bool = true
    /// True for the special "current location" rule that tracks the user.
    var followsUserLocation: Bool = false

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    /// Does the given earthquake satisfy this rule?
    func matches(_ quake: Earthquake, userLocation: CLLocation?) -> Bool {
        guard isEnabled else { return false }
        guard quake.magnitude >= minMagnitude else { return false }
        if tsunamiOnly && !quake.tsunami { return false }

        let center: CLLocation
        if followsUserLocation {
            guard let userLocation else { return false }
            center = userLocation
        } else {
            center = CLLocation(latitude: latitude, longitude: longitude)
        }
        let quakeLoc = CLLocation(latitude: quake.latitude, longitude: quake.longitude)
        return center.distance(from: quakeLoc) <= radiusKm * 1000
    }
}
