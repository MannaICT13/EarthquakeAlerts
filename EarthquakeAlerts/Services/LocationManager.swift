//
//  LocationManager.swift
//  EarthquakeAlerts
//
//  Thin CoreLocation wrapper. Used for "Near Me" sorting, distance display,
//  and the current-location alert rule. When-In-Use authorization.
//

import Foundation
import CoreLocation

@Observable
final class LocationManager: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()

    var location: CLLocation?
    var authorizationStatus: CLAuthorizationStatus

    override init() {
        authorizationStatus = manager.authorizationStatus
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    var isAuthorized: Bool {
        authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways
    }

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    func requestLocation() {
        guard isAuthorized else { return }
        manager.requestLocation()
    }

    // MARK: - CLLocationManagerDelegate

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        if isAuthorized {
            manager.requestLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let latest = locations.last {
            location = latest
            // Cache for the background refresh task, which can't query CoreLocation directly.
            UserDefaults.standard.set([latest.coordinate.latitude, latest.coordinate.longitude],
                                      forKey: Self.lastLocationKey)
        }
    }

    // MARK: - Background access

    static let lastLocationKey = "last_known_location_v1"

    /// The last location we cached, readable from a background task (nonisolated).
    nonisolated static var lastKnownLocation: CLLocation? {
        guard let arr = UserDefaults.standard.array(forKey: lastLocationKey) as? [Double],
              arr.count == 2 else { return nil }
        return CLLocation(latitude: arr[0], longitude: arr[1])
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Non-fatal: distance features simply stay unavailable.
    }
}
