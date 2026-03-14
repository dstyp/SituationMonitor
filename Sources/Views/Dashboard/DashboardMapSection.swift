// DashboardMapSection.swift
// SituationMonitor — dark satellite world map with hotspot + earthquake pins
//
// Uses MapKit's SwiftUI Map API (tvOS 17+) with .imagery style for the
// dark satellite look. Two annotation layers:
//
//   1. Geopolitical hotspots — permanently plotted from MapHotspots config
//   2. Earthquake events    — live USGS data, filtered by the time selector
//
// Tapping an annotation shows a compact overlay banner at the bottom of
// the map with the event name and description.

import SwiftUI
import MapKit

struct DashboardMapFocusTarget: Equatable {
    let id: String
    let latitude: CLLocationDegrees
    let longitude: CLLocationDegrees

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

struct DashboardMapSection: View {

    let earthquakes: [EarthquakeEvent]
    let situationEvents: [SituationEvent]
    let hotspots: [MapHotspot]
    let vehicleOverlays: [MilitaryOverlay]
    let mapViewMode: DashboardViewModel.MapViewMode
    let mapRegion: DashboardViewModel.MapRegion
    let focusTarget: DashboardMapFocusTarget?

    @State private var cameraPosition = DashboardMapSection.cameraPosition(
        for: .globe,
        region: .global
    )

    private static let globeDistance: CLLocationDistance = 55_000_000
    private static let drawnDistance: CLLocationDistance = 24_000_000
    private static let cameraBounds = MapCameraBounds(
        minimumDistance: drawnDistance,
        maximumDistance: globeDistance
    )

    var body: some View {
        ZStack {
            mapView
        }
        .clipped()
        .task {
            updateCamera()
        }
        .onChange(of: mapViewMode) { _, _ in
            updateCamera()
        }
        .onChange(of: mapRegion) { _, _ in
            updateCamera()
        }
        .onChange(of: focusTarget?.id) { _, _ in
            guard let focusTarget else { return }
            focus(on: focusTarget)
        }
    }

    private func updateCamera() {
        cameraPosition = Self.cameraPosition(for: mapViewMode, region: mapRegion)
    }

    private func focus(on target: DashboardMapFocusTarget) {
        withAnimation(.easeInOut(duration: 0.8)) {
            cameraPosition = .camera(
                MapCamera(
                    centerCoordinate: target.coordinate,
                    distance: 3_200_000
                )
            )
        }
    }

    private static func cameraPosition(
        for mapViewMode: DashboardViewModel.MapViewMode,
        region: DashboardViewModel.MapRegion
    ) -> MapCameraPosition {
        let center = adjustedCenter(for: region, in: mapViewMode)
        let distance = mapViewMode == .globe ? globeDistance : drawnDistance

        return .camera(
            MapCamera(
                centerCoordinate: center,
                distance: distance
            )
        )
    }

    private static func adjustedCenter(
        for region: DashboardViewModel.MapRegion,
        in mapViewMode: DashboardViewModel.MapViewMode
    ) -> CLLocationCoordinate2D {
        let coordinate = region.centerCoordinate
        let verticalOffset: CLLocationDegrees = mapViewMode == .globe ? -12 : -18

        return CLLocationCoordinate2D(
            latitude: min(80, max(-80, coordinate.latitude + verticalOffset)),
            longitude: coordinate.longitude
        )
    }

    private var mapView: some View {
        Map(
            position: $cameraPosition,
            bounds: Self.cameraBounds,
            interactionModes: []
        ) {
            hotspotAnnotations
            situationEventAnnotations
            vehicleAnnotations
            earthquakeAnnotations
        }
        .mapStyle(mapStyle)
        .focusable(false)
        .focusEffectDisabled()
        .mapControls { }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay {
            LinearGradient(
                colors: [
                    Color.black.opacity(0.14),
                    Color.clear,
                    Color.black.opacity(0.24)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)
        }
    }

    private var mapStyle: MapStyle {
        switch mapViewMode {
        case .globe:
            return .imagery(elevation: .realistic)
        case .drawn:
            return .standard(
                elevation: .realistic,
                emphasis: .muted,
                pointsOfInterest: .excludingAll,
                showsTraffic: false
            )
        }
    }

    @MapContentBuilder
    private var hotspotAnnotations: some MapContent {
        ForEach(hotspots) { hotspot in
            Annotation(hotspot.name, coordinate: hotspot.coordinate) {
                HotspotPin(hotspot: hotspot)
            }
            .annotationTitles(.hidden)
        }
    }

    @MapContentBuilder
    private var earthquakeAnnotations: some MapContent {
        ForEach(earthquakes) { quake in
            Annotation(quake.place, coordinate: quake.coordinate) {
                QuakePin(event: quake)
            }
            .annotationTitles(.hidden)
        }
    }

    @MapContentBuilder
    private var situationEventAnnotations: some MapContent {
        ForEach(situationEvents) { event in
            if let coordinate = event.coordinate {
                Annotation(event.title, coordinate: coordinate) {
                    SituationEventPin(event: event)
                }
                .annotationTitles(.hidden)
            }
        }
    }

    @MapContentBuilder
    private var vehicleAnnotations: some MapContent {
        ForEach(vehicleOverlays) { overlay in
            Annotation(overlay.name, coordinate: overlay.coordinate) {
                VehiclePin(overlay: overlay)
            }
            .annotationTitles(.hidden)
        }
    }
}

private extension DashboardViewModel.MapRegion {
    var centerCoordinate: CLLocationCoordinate2D {
        switch self {
        case .global:
            return CLLocationCoordinate2D(latitude: 18, longitude: 10)
        case .europe:
            return CLLocationCoordinate2D(latitude: 54, longitude: 15)
        case .americas:
            return CLLocationCoordinate2D(latitude: 18, longitude: -88)
        case .africa:
            return CLLocationCoordinate2D(latitude: 7, longitude: 21)
        case .middleEast:
            return CLLocationCoordinate2D(latitude: 29, longitude: 43)
        case .asia:
            return CLLocationCoordinate2D(latitude: 30, longitude: 95)
        }
    }
}

// MARK: - Hotspot Pin

private struct HotspotPin: View {

    let hotspot: MapHotspot

    var body: some View {
        ZStack {
            Circle()
                .fill(hotspot.type.color.opacity(0.18))
                .frame(width: 28, height: 28)

            Circle()
                .fill(hotspot.type.color)
                .frame(width: 13, height: 13)
                .overlay(
                    Circle()
                        .stroke(Color.black.opacity(0.6), lineWidth: 1)
                )
        }
    }
}

// MARK: - Earthquake Pin

private struct QuakePin: View {

    let event: EarthquakeEvent

    private var size: CGFloat { CGFloat(max(8, event.magnitude * 6)) }

    var body: some View {
        ZStack {
            Circle()
                .fill(event.severity.color.opacity(0.25))
                .frame(width: size * 1.8, height: size * 1.8)

            Circle()
                .fill(event.severity.color)
                .frame(width: size, height: size)
                .overlay(
                    Circle().stroke(Color.black.opacity(0.5), lineWidth: 0.5)
                )
        }
    }
}

private struct SituationEventPin: View {
    let event: SituationEvent

    var body: some View {
        ZStack {
            Circle()
                .fill(event.severity.color.opacity(0.18))
                .frame(width: 24, height: 24)

            Circle()
                .fill(event.category.color)
                .frame(width: 10, height: 10)
                .overlay(
                    Circle()
                        .stroke(event.severity.color, lineWidth: 2)
                )
        }
    }
}

private struct VehiclePin: View {
    let overlay: MilitaryOverlay

    var body: some View {
        Image(systemName: overlay.type.systemImage)
            .font(.system(size: 10, weight: .bold))
            .foregroundColor(.white)
            .padding(7)
            .background(overlay.type.color)
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
            )
    }
}

// MARK: - Hotspot Detail Banner

private struct HotspotDetailBanner: View {

    let hotspot: MapHotspot
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: hotspot.type.systemImage)
                .font(.system(size: 20))
                .foregroundColor(hotspot.type.color)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 10) {
                    Text(hotspot.name)
                        .font(.headline)
                        .foregroundColor(.MTSPrimary)
                    Text(hotspot.type.rawValue.uppercased())
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(hotspot.type.color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(hotspot.type.color.opacity(0.15))
                        .cornerRadius(4)
                }
                Text(hotspot.description)
                    .font(.callout)
                    .foregroundColor(.MTSSecondary)
                    .lineLimit(1)
            }

            Spacer()

            Button(action: onDismiss) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title3)
                    .foregroundColor(.MTSSecondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 14)
        .background(.ultraThinMaterial)
        .background(Color.MTSBackground.opacity(0.85))
        .overlay(alignment: .top) {
            Rectangle()
                .fill(hotspot.type.color)
                .frame(height: 2)
        }
    }
}

// MARK: - Earthquake Detail Banner

private struct QuakeDetailBanner: View {

    let event: EarthquakeEvent
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            // Magnitude badge
            VStack(spacing: 1) {
                Text("M")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(event.severity.color)
                Text(String(format: "%.1f", event.magnitude))
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .foregroundColor(event.severity.color)
            }
            .frame(width: 48)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 10) {
                    Text(event.severity.rawValue.uppercased())
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(event.severity.color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(event.severity.color.opacity(0.15))
                        .cornerRadius(4)
                    Text(event.time.relativeString)
                        .font(.caption)
                        .foregroundColor(.MTSSecondary)
                }
                Text(event.place)
                    .font(.callout)
                    .foregroundColor(.MTSPrimary)
                    .lineLimit(1)
                Text(String(format: "Depth: %.0f km", event.depth))
                    .font(.caption)
                    .foregroundColor(.MTSSecondary)
            }

            Spacer()

            Button(action: onDismiss) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title3)
                    .foregroundColor(.MTSSecondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 14)
        .background(.ultraThinMaterial)
        .background(Color.MTSBackground.opacity(0.85))
        .overlay(alignment: .top) {
            Rectangle()
                .fill(event.severity.color)
                .frame(height: 2)
        }
    }
}

// MARK: - Legend

private struct MapLegend: View {

    var body: some View {
        VStack(alignment: .trailing, spacing: 6) {
            // Hotspot types (exclude newsEvent — shown in map body label)
            ForEach(MapHotspot.HotspotType.allCases.filter(\.showInLegend), id: \.rawValue) { type in
                legendRow(color: type.color, label: type.rawValue, icon: type.systemImage)
            }

            // Dynamic news pins
            legendRow(color: Color(hex: "#f59e0b"), label: "In the News", icon: "doc.text.fill")

            Divider()
                .background(Color.MTSBorder)
                .frame(width: 120)
                .padding(.vertical, 2)

            // Earthquake severity
            legendRow(color: .MTSSeverityMajor,    label: "Major (M7+)", dot: true)
            legendRow(color: .MTSSeverityStrong,   label: "Strong (M6-7)", dot: true)
            legendRow(color: .MTSSeverityModerate, label: "Moderate (M4-6)", dot: true)
            legendRow(color: .MTSSeverityMinor,    label: "Minor (<M4)", dot: true)
        }
        .padding(12)
        .background(Color.MTSBackground.opacity(0.80))
        .cornerRadius(10)
    }

    private func legendRow(color: Color, label: String, icon: String? = nil, dot: Bool = false) -> some View {
        HStack(spacing: 6) {
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.MTSSecondary)
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 9))
                    .foregroundColor(color)
                    .frame(width: 12)
            } else if dot {
                Circle()
                    .fill(color)
                    .frame(width: 8, height: 8)
            }
        }
    }
}
