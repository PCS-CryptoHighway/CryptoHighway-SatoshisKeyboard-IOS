//
//  SKUyanisHesapKaydi.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (M1-C · h.52)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Hesabın sunucudaki uyanış kaydı (`SkOnboarding`, Server `/sk/onboarding`)
//  ile istemci arasındaki TEK köprü: okuma (önbellek) ve yazma (vuruş,
//  tamamla). Karar burada VERİLMEZ — `SKUyanisKapiKurali` verir,
//  `SKUyanisKapisi.acik` sorar. Tasarım: DURUM.md › "h.52 · KAPI ↔ SUNUCU".
//
//  ═══ ÖNBELLEK BELLEKTE, UID'YE BAĞLI ══════════════════════════════════════
//  `UserDefaults`a yazılmaz: sunucu cevabı bir sonraki açılışta yeniden
//  sorulur, çevrimdışında cihaz işareti (`sk_uyanis`) zaten yedek. Önbellek
//  kimin için doldurulduğunu taşır; hesap değişince eski cevap okunmaz
//  (`durum` → bilinmiyor).
//
//  ═══ TAVAN 2 SN ═══════════════════════════════════════════════════════════
//  Sorgu `startPrefetchingData`ın görev grubunda koşar; grup bitmeden oyun
//  açılmaz. Sunucu yavaşsa açılış en çok 2 sn uzar, sonra karar cihaz
//  yedeğine düşer.
//
//  ═══ YAZMA YALNIZ SUNUCU CEVAP VERDİYSE ═══════════════════════════════════
//  Önbellek `bilinmiyor` iken yazılmaz: bayrak kapalıyken 404 üretilmez,
//  probe (`-skBeat`: oturumsuz, prefetch'siz) sunucuya atlanmış vuruş yazmaz.
//

import Combine
import FirebaseAuth
import Foundation

/// `GET /sk/onboarding` cevabından kapının okuduğu iki alan
/// (`Server/src/features/sk-onboarding/onboarding.service.ts` `OnboardingDurumu`).
struct SKOnboardingDurumuDTO: Decodable {
    let lastBeat: String?
    let completed: Bool
}

private struct SKOnboardingVurusGovdesi: Encodable {
    let beat: String
}

@MainActor
enum SKUyanisHesapKaydi {

    static let tavanMs = 2_000

    private static let client = APIClient()
    private static var onbellek: (uid: String, durum: SKUyanisHesapDurumu)?

    /// Şu anki hesabın kaydı. Önbellek yoksa ya da başka hesaba aitse
    /// `bilinmiyor` — kapı cihaz yedeğine düşer.
    static var durum: SKUyanisHesapDurumu {
        guard let o = onbellek, o.uid == Auth.auth().currentUser?.uid else { return .bilinmiyor }
        return o.durum
    }

    // MARK: - Okuma (prefetch)

    /// `startPrefetchingData`tan. Cevap kapıyı değiştiremiyorsa ağa çıkmaz.
    static func yukle(sorguGerekli: Bool) async {
        guard sorguGerekli, let uid = Auth.auth().currentUser?.uid else {
            onbellek = nil
            return
        }
        let d = await tavanliGetir()
        onbellek = (uid, d)
        #if DEBUG
        print("[skUyanis] hesap kaydı=\(d)")
        #endif
    }

    private static func tavanliGetir() async -> SKUyanisHesapDurumu {
        await withTaskGroup(of: SKUyanisHesapDurumu?.self) { g in
            g.addTask { await getir() }
            g.addTask {
                try? await Task.sleep(for: .milliseconds(tavanMs))
                return nil
            }
            let ilk = await g.next() ?? nil
            g.cancelAll()
            return ilk ?? .bilinmiyor
        }
    }

    /// 404 (bayrak) · 401 · 409 ACCOUNT_REQUIRED · ağ · çözümleme → `nil`
    /// → bilinmiyor → kapı cihaz yedeğine düşer. Oyuncu bir eylem
    /// beklemiyor: düşüşün sonucu yedek kuraldır, söylenecek bir şey yok
    /// (`yutan_dusus_guard` `try?` biçimini saymaz — bu dal BİLEREK sessiz,
    /// DURUM.md › h.52'de yazılı).
    private static func getir() async -> SKUyanisHesapDurumu {
        let cevap: SKOnboardingDurumuDTO? = try? await istek(
            Endpoint(path: "/sk/onboarding", method: .GET), govde: Optional<EmptyRequestBody>.none)
        return SKUyanisKapiKurali.durum(tamamlandi: cevap?.completed,
                                        sonVurusVar: cevap.map { $0.lastBeat != nil })
    }

    // MARK: - Yazma (ateşle-unut)

    /// Akış her vuruşa girişte. Sunucu monotondur: geri vuruş düşürmez.
    static func vurusYaz(_ v: SKVurus) {
        guard durum != .bilinmiyor else { return }
        if durum == .yok, let uid = onbellek?.uid { onbellek = (uid, .basladi) }
        gonder(Endpoint(path: "/sk/onboarding/beat", method: .POST), govde: SKOnboardingVurusGovdesi(beat: v.rawValue))
    }

    /// "Open the terminal".
    static func tamamlaYaz() {
        guard durum != .bilinmiyor, let uid = onbellek?.uid else { return }
        onbellek = (uid, .bitti)
        gonder(Endpoint(path: "/sk/onboarding/complete", method: .POST), govde: EmptyRequestBody())
    }

    /// En iyi çaba, BİLEREK sessiz (DURUM.md › h.52): oyuncu bir eylem
    /// beklemiyor. ⚠ AÇIK (`yayinda=true`dan önce kapanır): `complete`
    /// kaybolursa sunucu "başladı" der ve aynı hesap uyanışı bir kez daha
    /// görür — bekleyen bitiş yeniden gönderilmeli.
    private static func gonder<B: Encodable>(_ e: Endpoint, govde: B) {
        Task {
            let cevap: SKOnboardingDurumuDTO? = try? await istek(e, govde: govde)
            #if DEBUG
            if cevap == nil { print("[skUyanis] kayıt yazılamadı \(e.path)") }
            #endif
        }
    }

    // MARK: - HTTP

    private static func istek<B: Encodable, C: Decodable>(_ e: Endpoint, govde: B?) async throws -> C {
        let token = try await ilkDeger(FirebaseAuthService.shared.getTokenAsync())
        return try await ilkDeger(client.send(e, body: govde,
                                              additionalHeaders: ["Authorization": "Bearer \(token)"]))
    }

    /// Publisher'ın İLK değeri (`IdentityClaimService.firstValue` deseni).
    nonisolated private static func ilkDeger<P: Publisher>(_ p: P) async throws -> P.Output {
        for try await v in p.values { return v }
        throw URLError(.cannotParseResponse)
    }
}
