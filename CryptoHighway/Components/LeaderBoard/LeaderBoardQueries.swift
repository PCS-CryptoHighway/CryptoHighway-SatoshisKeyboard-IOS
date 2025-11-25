import Foundation

struct LeaderBoardQueryBuilder {
    static func buildQueries(
        sourceIsCrypto: Bool,
        period: LBPeriod,
        module: LBModule
    ) -> (title: String, queries: [String]) {
        // Title artık path parameter olarak kullanılıyor
        let title = module.slug
        
        // Query sadece period içeriyor
        let queries: [String] = [period.query]
        
        return (title: title, queries: queries)
    }
}
