import CoreLocation
import MapKit
import SwiftUI

@MainActor
final class CarparkMapViewModel: ObservableObject {
    @Published private(set) var allCarparks: [Carpark] = []
    @Published var selectedCarpark: Carpark?
    @Published var searchText = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var cameraPosition: MapCameraPosition = .region(.singapore)

    private let client: CarparkFetching
    private let searchService: SearchService

    init(client: CarparkFetching = LTAClient(), searchService: SearchService = SearchService()) {
        self.client = client
        self.searchService = searchService
    }

    var visibleCarparks: [Carpark] {
        allCarparks
            .filter { $0.lotType == .car || $0.lotType == .unknown }
            .sorted { $0.availableLots > $1.availableLots }
    }

    var totalAvailableLots: Int {
        visibleCarparks.reduce(0) { $0 + $1.availableLots }
    }

    var lastUpdatedText: String {
        Date.now.formatted(date: .omitted, time: .shortened)
    }

    func load() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            allCarparks = try await client.fetchCarparks()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func nearestCarpark(to location: CLLocation?) -> Carpark? {
        guard let location else { return nil }
        return visibleCarparks.min {
            ($0.distance(from: location) ?? .greatestFiniteMagnitude) <
            ($1.distance(from: location) ?? .greatestFiniteMagnitude)
        }
    }

    func selectNearest(to location: CLLocation?) {
        guard let nearest = nearestCarpark(to: location) else { return }
        selectedCarpark = nearest
        focus(on: nearest.coordinate, span: 0.018)
    }

    func search() async {
        do {
            guard let coordinate = try await searchService.coordinate(for: searchText) else { return }
            focus(on: coordinate, span: 0.035)
            selectedCarpark = nearestCarpark(to: CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude))
        } catch {
            errorMessage = "Could not find that place. Try a postal code, mall, or street name."
        }
    }

    func focus(on coordinate: CLLocationCoordinate2D, span: CLLocationDegrees = 0.025) {
        withAnimation(.snappy) {
            cameraPosition = .region(
                MKCoordinateRegion(
                    center: coordinate,
                    span: MKCoordinateSpan(latitudeDelta: span, longitudeDelta: span)
                )
            )
        }
    }
}

private extension MKCoordinateRegion {
    static let singapore = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 1.3521, longitude: 103.8198),
        span: MKCoordinateSpan(latitudeDelta: 0.48, longitudeDelta: 0.48)
    )
}
