//
//  FeedQuery.swift
//  EarthquakeAlerts
//
//  Filter / time-range definitions used by the Feed and Map.
//

import Foundation

/// Time window for the feed. Maps to USGS summary feed file names.
enum FeedRange: String, CaseIterable, Identifiable {
    case hour  = "Hour"
    case day   = "Day"
    case week  = "Week"
    case month = "Month"

    var id: String { rawValue }

    /// USGS feed suffix for the "all magnitudes" summary feeds.
    var feedSuffix: String {
        switch self {
        case .hour:  return "all_hour"
        case .day:   return "all_day"
        case .week:  return "all_week"
        case .month: return "all_month"
        }
    }

    var systemImage: String {
        switch self {
        case .hour:  return "clock"
        case .day:   return "sun.max"
        case .week:  return "calendar"
        case .month: return "calendar.badge.clock"
        }
    }
}

/// How the feed list is ordered.
enum FeedSort: String, CaseIterable, Identifiable {
    case timeDescending      = "Most Recent"
    case magnitudeDescending = "Strongest"
    case distanceAscending   = "Nearest"

    var id: String { rawValue }
    var systemImage: String {
        switch self {
        case .timeDescending:      return "clock.arrow.circlepath"
        case .magnitudeDescending: return "waveform.path.ecg"
        case .distanceAscending:   return "location"
        }
    }
}

/// User-tunable filter state for the feed.
struct FeedFilter: Equatable {
    var range: FeedRange = .day
    var minMagnitude: Double = 2.5
    var sort: FeedSort = .timeDescending
    var nearMeOnly: Bool = false
    var tsunamiOnly: Bool = false
}
