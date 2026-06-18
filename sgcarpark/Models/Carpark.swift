import CoreLocation
import Foundation

struct Carpark: Identifiable, Hashable, Codable {
    let carParkID: String
    let area: String
    let development: String
    let latitude: Double
    let longitude: Double
    let availableLots: Int
    let lotType: LotType
    let agency: String

    var id: String { "\(agency)-\(carParkID)-\(lotType.rawValue)" }
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var location: CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }

    var title: String {
        development.isEmpty ? "Carpark \(carParkID)" : development
    }

    var subtitle: String {
        let trimmedArea = area.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmedArea.isEmpty ? agency : "\(trimmedArea) • \(agency)"
    }

    var availabilityLevel: AvailabilityLevel {
        switch availableLots {
        case 100...:
            .high
        case 20..<100:
            .medium
        case 1..<20:
            .low
        default:
            .full
        }
    }

    func distance(from location: CLLocation?) -> CLLocationDistance? {
        guard let location else { return nil }
        return self.location.distance(from: location)
    }
}

enum LotType: String, Hashable, Codable {
    case car = "C"
    case motorcycle = "M"
    case heavyVehicle = "H"
    case unknown

    var label: String {
        switch self {
        case .car: "Cars"
        case .motorcycle: "Motorcycles"
        case .heavyVehicle: "Heavy vehicles"
        case .unknown: "Lots"
        }
    }

    init(code: String) {
        switch code.uppercased() {
        case "C": self = .car
        case "M", "Y": self = .motorcycle
        case "H": self = .heavyVehicle
        default: self = .unknown
        }
    }
}

enum AvailabilityLevel: String {
    case high
    case medium
    case low
    case full

    var label: String {
        switch self {
        case .high: "Plenty"
        case .medium: "Available"
        case .low: "Limited"
        case .full: "Full"
        }
    }
}
