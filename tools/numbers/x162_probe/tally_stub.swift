// X162 iniş 2 · Tally probe — gerçek `TallyViewModel.swift`in istediği servis/model (sahte ağdan).
import Combine
import Foundation

extension Notification.Name { static let achievementUnlocked = Notification.Name("x162.achievementUnlocked") }

struct TallyDefteri { let surum: String }
struct TallyYaniti { let data: TallyDefteri }
struct TallyCekimi { let sigilId: String; let drawn: Bool; let knot: Int }
struct TallyCekimYaniti { let data: TallyCekimi }
struct TallyDugumu { let sira: Int }
enum TallyHatti { static let dugumler: [TallyDugumu] = [] }
enum TallyKutlama { static func kart(_ d: TallyDugumu) -> Int { d.sira } }
enum TallySeridi { static func kutlamaYuku(_ k: Int) -> Int { k } }

final class TallyService {
    static let shared = TallyService()
    func getTally(bearerToken: String) -> AnyPublisher<TallyYaniti, APIError> { SahteAg.o.iste("oku") }
    func drawSigil(knot: Int, bearerToken: String) -> AnyPublisher<TallyCekimYaniti, APIError> { SahteAg.o.iste("cek") }
}
