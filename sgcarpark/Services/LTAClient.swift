import Foundation

protocol CarparkFetching {
    func fetchCarparks() async throws -> [Carpark]
}

struct LTAClient: CarparkFetching {
    enum LTAError: LocalizedError {
        case missingAccountKey
        case invalidResponse(Int)

        var errorDescription: String? {
            switch self {
            case .missingAccountKey:
                "Missing LTA Account Key."
            case .invalidResponse(let statusCode):
                "LTA DataMall returned HTTP \(statusCode)."
            }
        }
    }

    private let session: URLSession
    private let accountKey: String
    private let endpoint = URL(string: "https://datamall2.mytransport.sg/ltaodataservice/CarParkAvailabilityv2")!

    init(session: URLSession = .shared, accountKey: String? = Bundle.main.ltaAccountKey) {
        self.session = session
        self.accountKey = accountKey ?? ""
    }

    func fetchCarparks() async throws -> [Carpark] {
        guard !accountKey.isEmpty else { throw LTAError.missingAccountKey }

        var request = URLRequest(url: endpoint)
        request.setValue(accountKey, forHTTPHeaderField: "AccountKey")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 15

        let (data, response) = try await session.data(for: request)
        if let httpResponse = response as? HTTPURLResponse,
           !(200..<300).contains(httpResponse.statusCode) {
            throw LTAError.invalidResponse(httpResponse.statusCode)
        }

        let decoded = try JSONDecoder().decode(LTAResponse.self, from: data)
        return decoded.value.compactMap(\.carpark)
    }
}

private extension Bundle {
    var ltaAccountKey: String? {
        object(forInfoDictionaryKey: "LTAAccountKey") as? String
    }
}
