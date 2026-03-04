// IntelMapView.swift
// Situation Monitor — live operations map
//
// Combines the existing USGS earthquake layer with the structured event
// feed and seeded aircraft/ship/ground overlays so the map is no longer
// seismic-only.

import SwiftUI
import MapKit
import Observation

struct IntelMapView: View {

    @State private var vm = MapViewModel()
    @Environment(AppState.self) private var appState
    @State private var selectedEvent: EarthquakeEvent?

    var body: some View {
        ZStack {
            Map(position: mapPositionBinding) {
                earthquakeAnnotations
                situationEventAnnotations
                vehicleAnnotations
            }
            .mapStyle(.imagery(elevation: .flat))
            .ignoresSafeArea()

            VStack {
                HStack(alignment: .top) {
                    titleCard

                    Spacer()

                    legend
                }
                .padding(32)

                Spacer()

                if let event = selectedEvent {
                    EventDetailBanner(event: event) {
                        withAnimation { selectedEvent = nil }
                    }
                    .padding(.horizontal, 60)
                    .padding(.bottom, 40)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }

            if vm.isLoading && vm.earthquakes.isEmpty && vm.situationEvents.isEmpty {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
                    .overlay(
                        VStack(spacing: 16) {
                            ProgressView().scaleEffect(2).tint(.MTSAccent)
                            Text("Loading map layers…")
                                .foregroundColor(.MTSPrimary)
                        }
                    )
            }
        }
        .task(id: appState.refreshSequence) {
            await vm.load()
        }
    }

    private var mapPositionBinding: Binding<MapCameraPosition> {
        Binding(
            get: { vm.position },
            set: { vm.position = $0 }
        )
    }

    @MapContentBuilder
    private var earthquakeAnnotations: some MapContent {
        ForEach(vm.earthquakes) { quake in
            Annotation("", coordinate: quake.coordinate) {
                EarthquakePin(event: quake, isSelected: selectedEvent?.id == quake.id)
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedEvent = selectedEvent?.id == quake.id ? nil : quake
                        }
                    }
            }
            .annotationTitles(.hidden)
        }
    }

    @MapContentBuilder
    private var situationEventAnnotations: some MapContent {
        ForEach(vm.situationEvents) { event in
            if let coordinate = event.coordinate {
                Annotation("", coordinate: coordinate) {
                    SituationMapPin(event: event)
                }
                .annotationTitles(.hidden)
            }
        }
    }

    @MapContentBuilder
    private var vehicleAnnotations: some MapContent {
        ForEach(vm.vehicleOverlays) { overlay in
            Annotation("", coordinate: overlay.coordinate) {
                VehicleMapPin(overlay: overlay)
            }
            .annotationTitles(.hidden)
        }
    }

    private var titleCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label("Operations Map", systemImage: "globe.europe.africa.fill")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.MTSPrimary)
            Text("\(vm.situationEvents.count) live alerts  ·  \(vm.vehicleOverlays.count) tactical overlays")
                .font(.caption)
                .foregroundColor(.MTSSecondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.black.opacity(0.72))
        .cornerRadius(12)
    }

    private var legend: some View {
        VStack(alignment: .trailing, spacing: 8) {
            Text("LAYERS")
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundColor(.MTSSecondary)

            legendRow("Earthquakes", .MTSSeverityStrong)
            legendRow("Situation Alerts", .MTSConflict)
            legendRow("Aircraft", .MTSAccent)
            legendRow("Ships", .MTSAid)
            legendRow("Ground", .MTSMilitary)
        }
        .padding(14)
        .background(Color.black.opacity(0.72))
        .cornerRadius(12)
    }

    private func legendRow(_ label: String, _ color: Color) -> some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.caption)
                .foregroundColor(.MTSPrimary)
            Circle()
                .fill(color)
                .frame(width: 10, height: 10)
        }
    }
}

private struct EarthquakePin: View {

    let event: EarthquakeEvent
    let isSelected: Bool

    var body: some View {
        ZStack {
            Circle()
                .fill(event.severity.color.opacity(0.25))
                .frame(width: event.pinSize * 1.8, height: event.pinSize * 1.8)

            Circle()
                .fill(event.severity.color)
                .frame(width: event.pinSize, height: event.pinSize)
                .overlay(
                    Circle().stroke(Color.white.opacity(0.6), lineWidth: isSelected ? 2 : 0)
                )
        }
        .scaleEffect(isSelected ? 1.3 : 1.0)
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }
}

private struct SituationMapPin: View {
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
                    Circle().stroke(event.severity.color, lineWidth: 2)
                )
        }
    }
}

private struct VehicleMapPin: View {
    let overlay: MilitaryOverlay

    var body: some View {
        Image(systemName: overlay.type.systemImage)
            .font(.system(size: 11, weight: .bold))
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

private struct EventDetailBanner: View {

    let event: EarthquakeEvent
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 24) {
            VStack(spacing: 2) {
                Text(String(format: "M %.1f", event.magnitude))
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(event.severity.color)
                Text(event.severity.rawValue)
                    .font(.caption)
                    .foregroundColor(.MTSSecondary)
            }

            Divider().background(Color.MTSBorder).frame(height: 48)

            VStack(alignment: .leading, spacing: 4) {
                Text(event.place)
                    .font(.callout)
                    .fontWeight(.semibold)
                    .foregroundColor(.MTSPrimary)
                HStack(spacing: 12) {
                    Text("Depth: \(String(format: "%.0f", event.depth)) km")
                    Text("·")
                    Text(event.time.relativeString)
                }
                .font(.caption)
                .foregroundColor(.MTSSecondary)
            }

            Spacer()

            Button(action: onDismiss) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(.MTSSecondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 20)
        .background(Color.MTSSurface.opacity(0.95))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(event.severity.color.opacity(0.4), lineWidth: 1)
        )
    }
}

@MainActor
@Observable
final class MapViewModel {

    var earthquakes: [EarthquakeEvent] = []
    var situationEvents: [SituationEvent] = []
    var isLoading = false
    var position = MapCameraPosition.region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 18, longitude: 12),
            span: MKCoordinateSpan(latitudeDelta: 130, longitudeDelta: 160)
        )
    )

    let vehicleOverlays = MilitaryOverlays.all

    @ObservationIgnored private let earthquakeService = EarthquakeService.shared
    @ObservationIgnored private let eventService = SituationEventService.shared

    func load() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        async let quakes = earthquakeService.fetch()
        async let events = eventService.fetchEvents()

        earthquakes = await quakes
        situationEvents = await events
    }
}
