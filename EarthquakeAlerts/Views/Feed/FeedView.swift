//
//  FeedView.swift
//  EarthquakeAlerts
//
//  Primary tab: the live earthquake feed (see docs/BRD.md §6 Screen 2).
//

import SwiftUI

struct FeedView: View {
    @Environment(LocationManager.self) private var location
    @Environment(NotificationManager.self) private var notifications
    @Environment(AlertStore.self) private var alertStore
    @Environment(FavoritesStore.self) private var favorites
    @AppStorage("useMetric") private var useMetric = true

    @State private var model = FeedViewModel()
    @State private var showingFilters = false
    @State private var showingSearch = false

    private var displayed: [Earthquake] {
        model.displayedQuakes(userLocation: location.location)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: DS.Spacing.md) {
                    rangeChips

                    if let significant = model.significantQuake {
                        significantBanner(significant)
                    }

                    content
                }
                .padding(.horizontal, DS.Spacing.lg)
                .padding(.bottom, DS.Spacing.xl)
            }
            .background(backgroundGradient)
            .navigationTitle("Earthquakes")
            .toolbar { toolbarContent }
            .refreshable { await refresh() }
            .sheet(isPresented: $showingFilters) {
                FilterSheet(filter: $model.filter, locationAvailable: location.isAuthorized)
            }
            .sheet(isPresented: $showingSearch) {
                NavigationStack {
                    SearchView()
                        .navigationDestination(for: Earthquake.self) { quake in
                            EarthquakeDetailView(quake: quake)
                        }
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Done") { showingSearch = false }
                            }
                        }
                }
            }
            .navigationDestination(for: Earthquake.self) { quake in
                EarthquakeDetailView(quake: quake)
            }
            .task(id: model.filter.range) { await refresh() }
        }
    }

    // MARK: - Sections

    @ViewBuilder
    private var content: some View {
        switch model.state {
        case .loading where model.rawQuakes.isEmpty:
            ProgressView("Loading earthquakes…")
                .frame(maxWidth: .infinity, minHeight: 240)

        case .failed(let message) where model.rawQuakes.isEmpty:
            ContentUnavailableView {
                Label("Couldn't load data", systemImage: "wifi.slash")
            } description: {
                Text(message)
            } actions: {
                Button("Try Again") { Task { await refresh() } }
                    .buttonStyle(.borderedProminent)
            }
            .frame(minHeight: 240)

        default:
            if displayed.isEmpty {
                ContentUnavailableView(
                    "No earthquakes match",
                    systemImage: "magnifyingglass",
                    description: Text("Try lowering the minimum magnitude or widening the time range.")
                )
                .frame(minHeight: 240)
            } else {
                ForEach(displayed) { quake in
                    NavigationLink(value: quake) {
                        EarthquakeRow(quake: quake, userLocation: location.location, useMetric: useMetric)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button {
                            favorites.toggle(quake)
                        } label: {
                            Label(favorites.isSaved(quake) ? "Remove Bookmark" : "Save",
                                  systemImage: favorites.isSaved(quake) ? "bookmark.slash" : "bookmark")
                        }
                        if let urlString = quake.detailURL, let url = URL(string: urlString) {
                            ShareLink(item: url) {
                                Label("Share", systemImage: "square.and.arrow.up")
                            }
                        }
                    }
                }
                lastUpdatedFooter
            }
        }
    }

    private var rangeChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DS.Spacing.sm) {
                ForEach(FeedRange.allCases) { range in
                    let selected = model.filter.range == range
                    Button {
                        model.filter.range = range
                    } label: {
                        Label(range.rawValue, systemImage: range.systemImage)
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, DS.Spacing.md)
                            .padding(.vertical, DS.Spacing.sm)
                            .background(
                                Capsule().fill(selected ? AnyShapeStyle(Color.accentColor) : AnyShapeStyle(.ultraThinMaterial))
                            )
                            .foregroundStyle(selected ? .white : .primary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, DS.Spacing.xs)
        }
    }

    private func significantBanner(_ quake: Earthquake) -> some View {
        NavigationLink(value: quake) {
            HStack(spacing: DS.Spacing.md) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.title2)
                    .foregroundStyle(.white)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Significant Earthquake")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white.opacity(0.85))
                    Text("M\(Format.magnitude(quake.magnitude)) · \(quake.place)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                }
                Spacer(minLength: 0)
            }
            .padding(DS.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous)
                    .fill(quake.category.color.gradient)
            )
        }
        .buttonStyle(.plain)
    }

    private var lastUpdatedFooter: some View {
        Group {
            if case .loaded(let date) = model.state {
                Text("Updated \(Format.relativeTime(date)) · Data: USGS")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .frame(maxWidth: .infinity)
                    .padding(.top, DS.Spacing.sm)
            }
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button {
                showingSearch = true
            } label: {
                Image(systemName: "magnifyingglass")
            }
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                showingFilters = true
            } label: {
                Image(systemName: "line.3.horizontal.decrease.circle")
            }
        }
    }

    private var backgroundGradient: some View {
        LinearGradient(
            colors: [Color(.systemBackground), Color(.secondarySystemBackground)],
            startPoint: .top, endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    // MARK: - Actions

    private func refresh() async {
        await model.load()
        // Evaluate alert rules against the freshest data.
        notifications.evaluate(
            quakes: model.rawQuakes,
            rules: alertStore.rules,
            userLocation: location.location
        )
    }
}
