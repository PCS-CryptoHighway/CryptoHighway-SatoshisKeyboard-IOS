import Foundation

struct LeaderBoardQueryBuilder {
    static func buildQueries(
        sourceIsCrypto: Bool,
        period: LBPeriod,
        module: LBModule
    ) -> [String] {
        var qs: [String] = [period.query]
        if sourceIsCrypto {
            if module == .cryptoMarket {
                qs.append("config.name==\(module.slug)")
            }
        } else {
            // gaming/silkroad akışı
            qs.append("config.name==\(module.slug)")
        }
        return qs
    }
}
