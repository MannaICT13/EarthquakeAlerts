//
//  FavoritesStore.swift
//  EarthquakeAlerts
//
//  Bookmarked earthquakes (see docs/BRD.md §6 Screen 8). Stores full snapshots
//  so saved events remain viewable after they age out of the live feed.
//

import Foundation
import SwiftUI

@Observable
final class FavoritesStore {
    private(set) var saved: [Earthquake] = []

    private let key = "favorite_quakes_v1"

    /// Keep only the most recent bookmarks (newest first). Oldest are dropped.
    static let maxBookmarks = 100

    init() { load() }

    func isSaved(_ quake: Earthquake) -> Bool {
        saved.contains { $0.id == quake.id }
    }

    func toggle(_ quake: Earthquake) {
        if let idx = saved.firstIndex(where: { $0.id == quake.id }) {
            saved.remove(at: idx)
        } else {
            saved.insert(quake, at: 0)
            if saved.count > Self.maxBookmarks {
                saved = Array(saved.prefix(Self.maxBookmarks))
            }
        }
        save()
    }

    func remove(at offsets: IndexSet) {
        saved.remove(atOffsets: offsets)
        save()
    }

    // MARK: - Persistence

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([Earthquake].self, from: data) else { return }
        saved = Array(decoded.prefix(Self.maxBookmarks))
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(saved) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }
}
