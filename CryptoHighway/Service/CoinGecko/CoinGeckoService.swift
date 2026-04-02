import Foundation

struct CoinGeckoService {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    // Binance sembolü (ör. "BTC") → CoinGecko coin id (ör. "bitcoin")
    func fetchCoinId(symbol: String, completion: @escaping (String?) -> Void) {
        let lower = symbol.lowercased()
        guard let url = URL(string: "https://api.coingecko.com/api/v3/search?query=\(lower)") else {
            completion(nil); return
        }
        session.dataTask(with: url) { data, _, _ in
            guard let data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let coins = json["coins"] as? [[String: Any]] else {
                completion(nil); return
            }
            // Sembolü tam eşleşen ilk sonucu al
            let match = coins.first {
                ($0["symbol"] as? String)?.lowercased() == lower
            }
            completion(match?["id"] as? String)
        }.resume()
    }

    func fetchDescription(coinId: String, completion: @escaping (String?) -> Void) {
        guard let url = URL(string: "https://api.coingecko.com/api/v3/coins/\(coinId)?localization=false&tickers=false&market_data=false&community_data=false&developer_data=false") else {
            completion(nil); return
        }
        session.dataTask(with: url) { data, _, _ in
            guard let data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let desc = json["description"] as? [String: Any],
                  let en = desc["en"] as? String, !en.isEmpty else {
                completion(nil); return
            }
            // HTML tag'lerini temizle
            let cleaned = en
                .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            completion(cleaned)
        }.resume()
    }
}
