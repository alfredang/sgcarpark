import MapKit

struct SearchService {
    func coordinate(for query: String) async throws -> CLLocationCoordinate2D? {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = normalizedQuery(trimmed)
        request.region = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 1.3521, longitude: 103.8198),
            span: MKCoordinateSpan(latitudeDelta: 0.7, longitudeDelta: 0.7)
        )
        request.resultTypes = [.address, .pointOfInterest]

        let response = try await MKLocalSearch(request: request).start()
        return response.mapItems.first?.placemark.coordinate
    }

    private func normalizedQuery(_ query: String) -> String {
        let digits = query.filter(\.isNumber)
        if digits.count == 6, digits.count == query.count {
            return "\(query), Singapore"
        }
        return query.localizedCaseInsensitiveContains("singapore") ? query : "\(query), Singapore"
    }
}
