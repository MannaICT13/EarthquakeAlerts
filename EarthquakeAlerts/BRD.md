# Business Requirements Document (BRD)
## Earthquake Alerts Feed — iOS App

| Field | Value |
|---|---|
| **Product Name** | Earthquake Alerts Feed (working title: *SeismoWatch* / *QuakeAlert*) |
| **Platform** | iOS (SwiftUI), iPhone first; iPad & Apple Watch as roadmap |
| **Data Source** | USGS Earthquake Hazards Program (GeoJSON Feeds + FDSN Event API) |
| **Document Version** | v1.0 |
| **Date** | 2026-06-29 |
| **Author** | Product / Engineering |
| **Monetization** | Phase 1: 100% Free (no ads). Phase 2: Ad-supported + one-time "Remove Ads" purchase |

---

## 1. Executive Summary

Earthquake Alerts Feed is a premium, design-forward iOS app that delivers real-time earthquake data from the USGS. It serves three core jobs:

1. **Awareness** — A live, beautifully presented feed of recent earthquakes worldwide.
2. **Safety** — Instant push alerts for quakes near the user (and saved locations) above a chosen magnitude.
3. **Insight** — Maps, detail analytics, and history that turn raw seismic data into something understandable.

**Monetization strategy (phased):**
- **Phase 1 (launch):** The app is **completely free** — every feature is available to every user, with **no ads**. Goal: maximize downloads, ratings, retention, and reviews; build the user base.
- **Phase 2 (later):** Introduce **unobtrusive ads** on the free experience, plus a single one-time **"Remove Ads"** in-app purchase (non-consumable) so loyal users can pay once for a clean, ad-free app. No feature is paywalled — the only paid benefit is ad removal.

---

## 2. Goals & Success Metrics

### Business Goals
- **Phase 1:** Launch a polished, App Store–featurable app that is **100% free with no ads** to maximize downloads, reviews, and retention.
- **Phase 2:** Introduce light ads + a one-time **Remove Ads** purchase to monetize the established user base without removing any features.
- Achieve high retention via reliable, timely notifications and a delightful feed.

### KPIs
| Metric | Target |
|---|---|
| D1 / D7 / D30 retention | 45% / 25% / 15% |
| Downloads (Phase 1 growth focus) | maximize — free, no ads |
| Push opt-in rate | > 60% |
| Crash-free sessions | > 99.5% |
| App Store rating | ≥ 4.6 |
| Remove-Ads conversion (Phase 2) | 2–4% of active users |

### Non-Goals (v1)
- User-generated reports ("Did you feel it?" submission). *(View-only in v1.)*
- Android / web. Tsunami modeling. Offline-first full dataset sync.

---

## 3. Target Users & Personas

1. **The Concerned Resident** — Lives in a seismically active area (California, Japan, Türkiye, Nepal). Wants instant local alerts and family-location monitoring.
2. **The Frequent Traveler** — Wants alerts for destinations and home simultaneously.
3. **The Enthusiast / Educator** — Loves data, maps, magnitude trends, and historical browsing.
4. **The News Watcher** — Wants the big global events fast, with shareable cards.

---

## 4. Data Source — USGS API

| Use | Endpoint |
|---|---|
| Feed (real-time, fast) | `https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/{feed}.geojson` (e.g. `all_hour`, `all_day`, `2.5_week`, `significant_month`) |
| Query / filters | `https://earthquake.usgs.gov/fdsnws/event/1/query?format=geojson&...` (params: `starttime`, `endtime`, `minmagnitude`, `latitude`/`longitude`/`maxradiuskm`, `orderby`) |
| Single event detail | `.../fdsnws/event/1/query?eventid={id}&format=geojson` |

**Key fields:** `mag`, `place`, `time`, `updated`, `tz`, `url`, `felt`, `cdi`, `mmi`, `alert` (PAGER green/yellow/orange/red), `tsunami`, `sig`, `type`, `coordinates [lon, lat, depth]`.

**Notes:** No API key required. Respect caching (data updates ~every minute). Attribution to USGS is required in-app.

---

## 5. Feature Scope & Monetization

**Important:** All product features below are **free for every user** in both phases. The *only* paid item (Phase 2) is **Remove Ads**. There is no feature paywall.

### 5.1 Feature availability

| Feature | Phase 1 (Free, no ads) | Phase 2 (Free + ads) | Remove Ads purchase |
|---|---|---|---|
| Live global feed | ✅ | ✅ | ✅ |
| Earthquake detail screen | ✅ | ✅ | ✅ |
| Maps + advanced layers (heatmap, fault lines, plates, clustering) | ✅ | ✅ | ✅ |
| Unlimited saved locations / regions | ✅ | ✅ | ✅ |
| Custom alert rules (magnitude, radius, depth, quiet hours) | ✅ | ✅ | ✅ |
| Full history & search | ✅ | ✅ | ✅ |
| Home Screen & Lock Screen widgets | ✅ | ✅ | ✅ |
| Statistics & trends | ✅ | ✅ | ✅ |
| Intensity (MMI/CDI), felt reports view | ✅ | ✅ | ✅ |
| Themes / alternate app icons | ✅ | ✅ | ✅ |
| **Ads shown** | None | Yes (unobtrusive) | **None** |

### 5.2 Remove Ads (Phase 2)
- **Type:** One-time non-consumable in-app purchase (StoreKit 2). Restorable across devices.
- **Effect:** Permanently removes all ads. Nothing else changes.
- **Placement:** Settings → "Remove Ads", plus a small contextual prompt near ad slots ("Tap to remove ads").

### 5.3 Roadmap items (free when shipped)
- Apple Watch app, Live Activities, Critical Alerts — delivered in later versions, all free.

---

## 6. Screen-by-Screen Specification

> Design language: **Pro, modern, "premium dark-first"** — large rounded cards, magnitude color system, SF Pro typography, MapKit, Swift Charts, haptics, smooth spring animations, glassmorphism accents. Light & dark mode both first-class.
>
> **Note:** All features are free. Where Phase 2 ads apply, ad slots are noted per screen. No feature is locked behind a purchase.

### Magnitude Color System (global token)
| Magnitude | Label | Color |
|---|---|---|
| < 2.5 | Minor | Gray/Green |
| 2.5–4.4 | Light | Yellow |
| 4.5–5.9 | Moderate | Orange |
| 6.0–6.9 | Strong | Deep Orange |
| 7.0+ | Major | Red |
| PAGER red / tsunami | Critical | Pulsing Red + badge |

---

### Screen 0 — Splash / Launch
- **Purpose:** Brand moment + silent data prefetch.
- **Elements:** Animated logo (subtle seismograph line pulse), app name, gradient background.
- **Behavior:** Prefetch `all_hour` feed; request location permission warm-up state; route to Onboarding (first launch) or Feed.
- **States:** Cold start, no-network (skip to cached feed with banner).

---

### Screen 1 — Onboarding (first launch only)
- **Purpose:** Sell value, get permissions, set first alert.
- **Pages (paged carousel, 3–4 cards):**
  1. *"Real-time earthquakes, beautifully."* — feed preview.
  2. *"Get alerted before the news."* — **Notification permission request** (primed with explanation first, then system prompt).
  3. *"Alerts where it matters."* — **Location permission** (When-In-Use); set first magnitude threshold via slider.
  4. *"You're all set — it's free."* — confirmation card, enter the app. (No paywall.)
- **CTAs:** `Continue`, `Enable Notifications`, `Allow Location`, `Skip`.
- **Rules:** Never block app entry on permission denial; degrade gracefully.

---

### Screen 2 — Home / Live Feed (primary tab)
- **Purpose:** The heartbeat of the app — scrollable list of recent quakes.
- **Top bar:** Title "Earthquakes", filter chip row (Time: Hour/Day/Week/Month • Min Mag • Near Me/Global), search icon, profile/settings icon.
- **Feed card (each row):**
  - Magnitude badge (color-coded, prominent, e.g. `5.2`).
  - Place string ("12 km NE of Ridgecrest, CA").
  - Relative time ("8 min ago") + local time of event.
  - Depth + distance from user (if location granted).
  - Badges: 🌊 Tsunami, PAGER alert dot, "Felt" count.
- **Interactions:** Pull-to-refresh, infinite scroll/pagination, tap → Detail, swipe → save/share, haptic on refresh.
- **Smart sections:** "Significant" pinned banner at top if a major quake occurred recently.
- **Empty/Error states:** No quakes match filter; offline (show cached + timestamp).
- **Ads (Phase 2 only):** Optional native ad row inserted every N cards (e.g. every 8), clearly labeled; hidden after Remove Ads.

---

### Screen 3 — Filters / Sort Sheet
- **Purpose:** Refine the feed.
- **Controls:** Min magnitude slider (0–9), time range, distance/radius (Near Me), depth range, sort by (time/magnitude/distance), tsunami-only toggle, alert-level filter (PAGER). All controls available to everyone.

---

### Screen 4 — Earthquake Detail
- **Purpose:** Everything about one event.
- **Hero:** Mini map centered on epicenter with colored magnitude pin + radius ring; magnitude big number + label.
- **Sections:**
  - **Key stats grid:** Magnitude, Depth, Time (local + your time), Coordinates.
  - **Intensity:** PAGER alert level, MMI/CDI, "Felt by N people".
  - **Tsunami status** banner (if applicable).
  - **Distance from you** + saved locations.
  - **Significance & type** (earthquake, quarry blast, etc.).
  - **History near here** — recent quakes within radius.
- **Actions:** Share (generates branded card image), Open in USGS (web), Add region around this point to alerts, Open in Maps.
- **Design:** Scroll-collapsing map header, Swift Charts for nearby seismic activity.

---

### Screen 5 — Map (tab)
- **Purpose:** Spatial exploration.
- **Base:** MapKit, dark style default. Quakes as clustered color/size-scaled pins.
- **Controls:** Time range selector, magnitude filter, "recenter to me", legend.
- **Advanced layers (free):** Heatmap, tectonic plate boundaries, fault lines, depth-gradient coloring, animated playback over time (scrubber).
- **Interactions:** Tap cluster → expand; tap pin → mini detail card → full detail; pinch/zoom drives query bounding box.
- **Performance:** Debounced region-based fetching, annotation reuse, clustering.

---

### Screen 6 — Alerts / Notifications Center (tab)
- **Purpose:** Manage what triggers a push + review past alerts.
- **Two segments:** **Rules** and **History**.
- **Rules list:**
  - Current Location rule.
  - Saved regions (unlimited) each with: name, radius, min magnitude, depth filter, quiet hours, critical-alert toggle.
  - `+ Add Region` → map picker.
- **History:** Past notifications delivered, tap → detail.
- **Per-rule editor (sheet):** Region name, location (map pin + radius slider), magnitude threshold, advanced (depth, tsunami-only, quiet hours, sound/critical).

---

### Screen 7 — Statistics / Insights
- **Purpose:** Turn data into understanding.
- **Content:** Magnitude distribution chart, quakes-per-day trend, biggest event this week/month, regional frequency, depth scatter. Swift Charts. Fully available to all users.
- **Ads (Phase 2):** Optional single native ad card at the bottom; hidden after Remove Ads.

---

### Screen 8 — Saved / Favorites
- **Purpose:** Bookmarked events & saved regions in one place.
- **Tabs:** Saved Events, My Regions.
- **Actions:** Swipe to remove, tap to detail, reorder regions.

---

### Screen 9 — Search
- **Purpose:** Find events by place, magnitude, date range.
- **Inputs:** Free-text place, date pickers, magnitude range.
- **Range:** Full archive (years) for everyone, backed by FDSN query API.

---

### Screen 10 — Remove Ads (Phase 2 only)
- **Purpose:** Let users pay once to remove ads. **Not present in Phase 1.** No features are sold here.
- **Layout:** Friendly headline ("Enjoy an ad-free experience"), short benefit line ("Support the app, remove all ads — one time, forever"), single price button (one-time purchase), `Restore Purchase`, terms/privacy links.
- **Tech:** StoreKit 2, single **non-consumable** product. Restorable.
- **Entry points:** Settings → Remove Ads; small "Remove ads" affordance next to ad slots.
- **Compliance:** Clear price, restore option, terms — App Store guideline 3.1.

---

### Screen 11 — Settings
- **Sections:**
  - **Remove Ads (Phase 2):** purchase status, buy, restore purchase. *(Hidden in Phase 1.)*
  - **Notifications:** master toggle, sound, critical alerts, quiet hours.
  - **Units & Display:** km/mi, 12/24h, magnitude/depth units.
  - **Appearance:** theme (system/light/dark), accent, **alternate app icons** (free).
  - **Data:** default feed/time range, distance unit, refresh interval.
  - **Widgets:** quick guide.
  - **About:** USGS attribution, data disclaimer, privacy policy, terms, contact/support, rate app, version.
- **Disclaimer (required):** "Data provided by USGS. This app is not an official warning system; do not rely on it as your sole source for emergency decisions."

---

### Screen 12 — Widgets & Live Activities (free)
- **Widgets:** Small (latest significant quake), Medium (mini feed list), Lock Screen (count near you / latest mag).
- **Live Activity / Dynamic Island:** During a developing significant nearby event (optional, roadmap).

---

### Screen 13 — Push Notification (system surface)
- **Content:** "M5.4 — 30 km from San Francisco", body with depth/time, tsunami flag.
- **Behavior:** Tap → Detail screen (deep link). Critical alerts bypass silent *(free; requires Apple entitlement approval)*.

---

## 7. Non-Functional Requirements

| Area | Requirement |
|---|---|
| **Performance** | Feed first paint < 1.5s on warm cache; smooth 60fps scrolling; map clustering for 10k+ points. |
| **Reliability** | Graceful offline with cached data + timestamp; retry/backoff on network errors. |
| **Refresh** | Foreground polling (configurable 1–5 min); background refresh + silent push pipeline for alerts. |
| **Accessibility** | Dynamic Type, VoiceOver labels (esp. magnitude colors get text equivalents), sufficient contrast, reduce-motion support. |
| **Localization** | Strings externalized; v1 English, structure ready for more. |
| **Privacy** | Location used on-device for distance/alerts; minimal PII; privacy manifest; ATT only if ads/analytics SDKs used. |
| **Security** | HTTPS only (USGS), no secrets in client, App Transport Security on. |
| **Battery** | Efficient background scheduling; avoid aggressive polling. |

---

## 8. Notification / Alert Architecture (high level)

USGS does not push to devices directly. Options:
1. **v1 (simplest):** App background refresh + local notifications when new qualifying events appear. *Limited reliability when app not running.*
2. **v1.5 (recommended for "premium"):** Lightweight backend/cron polls USGS, matches user rules, sends APNs pushes (incl. critical alerts). Requires server + device-token registration.

> BRD assumes a **server-assisted push** for true premium reliability; v1 MVP can ship with local notifications and upgrade.

---

## 9. Information Architecture / Navigation

Tab bar: **Feed** · **Map** · **Alerts** · **Saved** · **Settings**
(Statistics accessible from Feed/Settings; Search from Feed top bar; Paywall modal contextual.)

---

## 10. Tech Stack (proposed)

- **UI:** SwiftUI, MapKit, Swift Charts, WidgetKit, App Intents.
- **Networking:** `URLSession` + async/await, Codable models, caching layer.
- **Persistence:** SwiftData / Core Data for saved events, regions, cache.
- **Notifications:** UserNotifications, APNs (+ optional backend), Critical Alert entitlement.
- **Monetization:** StoreKit 2.
- **Location:** CoreLocation (When-In-Use).
- **Architecture:** MVVM, repository pattern for USGS data.

---

## 11. Phased Roadmap

| Phase | Scope |
|---|---|
| **MVP (v1.0) — Free, no ads** | Feed, Detail, basic Map, filters, current-location **local notifications**, saved regions, settings, USGS attribution. No ads, no purchases. |
| **v1.1 — Free, no ads** | Server push, advanced alert rules, widgets, more map layers. |
| **v1.2 — Free, no ads** | Statistics/insights, full history search, app icons/themes, Live Activities. |
| **v2.0 — Introduce monetization** | Add unobtrusive ads + one-time **Remove Ads** IAP (StoreKit 2). No feature removed or gated. |
| **v2.1+** | Apple Watch app, "Did you feel it?" reporting, iPad. |

---

## 12. Open Questions / Decisions Needed

1. ✅ **Resolved:** v1 uses **local notifications**; server-assisted push planned for v1.1.
2. ✅ **Resolved:** Phase 1 is **free with no ads**; Phase 2 adds ads + a one-time **Remove Ads** purchase.
3. Remove Ads price point (e.g. $2.99 / $3.99 one-time)? — decide before Phase 2.
4. Which ad network for Phase 2 (Google AdMob, Apple Search-only, etc.)?
5. App name & branding direction.
6. Critical Alerts entitlement — pursue Apple approval (requires justification)?

---

## 13. Legal / Compliance Checklist
- [ ] USGS attribution visible (Settings + Detail web link).
- [ ] "Not an official warning system" disclaimer.
- [ ] Privacy policy + terms URLs.
- [ ] App Privacy nutrition labels + privacy manifest.
- [ ] StoreKit compliance for Remove Ads (restore, pricing clarity) — Phase 2.
- [ ] Ad SDK privacy disclosures + ATT prompt (if required) — Phase 2.
- [ ] Location usage strings in Info.plist with clear justification.

---

*End of BRD v1.0*
