import Foundation

struct AdminSignalAssetInput: Encodable {
    var symbol: String
    var percentage: Double
}

struct AdminCreateSignalRequest: Encodable {
    var truePositionLabel: String?
    var currentMarket: String
    var marketTrend: String
    var trendValue: Double
    var mediumTermProbability: String
    var mtpiValue: Double
    var longTermProbability: String
    var ltpiValue: Double
    var description: String
    var assets: [AdminSignalAssetInput]
}

struct AdminUpdateSignalRequest: Encodable {
    var truePositionLabel: String?
    var currentMarket: String?
    var marketTrend: String?
    var trendValue: Double?
    var mediumTermProbability: String?
    var mtpiValue: Double?
    var longTermProbability: String?
    var ltpiValue: Double?
    var description: String?
    var assets: [AdminSignalAssetInput]?
}

struct AdminSignalAsset: Decodable, Identifiable {
    let id: String
    let symbol: String
    let percentage: Double
    let signalId: String
}

struct AdminSignal: Decodable, Identifiable {
    let id: String
    let truePositionLabel: String?
    let currentMarket: String?
    let marketTrend: String?
    let trendValue: Double?
    let mediumTermProbability: String?
    let mtpiValue: Double?
    let longTermProbability: String?
    let ltpiValue: Double?
    let description: String?
    let createdAt: String?
    let updatedAt: String?
    let assets: [AdminSignalAsset]?
}

struct AdminSignalResponse: Decodable {
    let data: AdminSignal
}

struct AdminSignalHistoryResponse: Decodable {
    let data: [AdminSignal]
    let cursor: String?
    let limit: Int?
}
