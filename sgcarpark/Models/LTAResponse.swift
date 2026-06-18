import Foundation

struct LTAResponse: Decodable {
    let value: [LTACarparkDTO]
}

struct LTACarparkDTO: Decodable {
    let carParkID: String
    let area: String
    let development: String
    let location: String
    let availableLots: Int
    let lotType: String
    let agency: String

    enum CodingKeys: String, CodingKey {
        case carParkID = "CarParkID"
        case area = "Area"
        case development = "Development"
        case location = "Location"
        case availableLots = "AvailableLots"
        case lotType = "LotType"
        case agency = "Agency"
    }

    var carpark: Carpark? {
        let parts = location
            .split(separator: " ")
            .compactMap { Double($0) }

        guard parts.count == 2 else { return nil }

        return Carpark(
            carParkID: carParkID,
            area: area,
            development: development,
            latitude: parts[0],
            longitude: parts[1],
            availableLots: availableLots,
            lotType: LotType(code: lotType),
            agency: agency
        )
    }
}
