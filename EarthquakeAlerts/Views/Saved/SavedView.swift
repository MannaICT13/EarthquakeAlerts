//
//  SavedView.swift
//  EarthquakeAlerts
//
//  Bookmarked earthquakes (see docs/BRD.md §6 Screen 8).
//

import SwiftUI

struct SavedView: View {
    @Environment(FavoritesStore.self) private var favorites
    @Environment(LocationManager.self) private var location
    @AppStorage("useMetric") private var useMetric = true

    var body: some View {
        NavigationStack {
            Group {
                if favorites.saved.isEmpty {
                    ContentUnavailableView {
                        Label("No Saved Earthquakes", systemImage: "bookmark")
                    } description: {
                        Text("Tap the bookmark on any earthquake to save it here for quick access.")
                    }
                } else {
                    List {
                        ForEach(favorites.saved) { quake in
                            NavigationLink(value: quake) {
                                EarthquakeRow(quake: quake, userLocation: location.location, useMetric: useMetric)
                            }
                            .listRowInsets(EdgeInsets(top: 4, leading: 12, bottom: 4, trailing: 12))
                            .listRowSeparator(.hidden)
                        }
                        .onDelete { favorites.remove(at: $0) }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Saved")
            .navigationDestination(for: Earthquake.self) { quake in
                EarthquakeDetailView(quake: quake)
            }
        }
    }
}
