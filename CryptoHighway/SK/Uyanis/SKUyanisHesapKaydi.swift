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
//  ═══ YAZMA KAPIDAN AYRI (Blok 245 · `IOS-RN-TRIAL-MIMARI-NOTU.md` §5) ═══
//  Oturum (uid) varsa `beat` ve `complete` sunucuya YAZILIR — `yayinda`dan
//  ve önbellekten bağımsız (kural: `SKUyanisKayitKurali`). Server deneme
//  saatini (`trialBaslat`) `completedAt`ten başlatır; yazılmayan kayıt
//  mobilde denemeyi hiç başlatmıyordu. Beat monoton, complete idempotent.
//  Önbellek `bilinmiyor` iken yazma önbelleği DEĞİŞTİRMEZ (kapı kararı aynı);
//  bayrak kapalıyken (404) istek sessizce düşer. Probe (`-skBeat`) yalıtımdır:
//  oturum kalmış olsa da sunucuya atlanmış vuruş yazmaz.
//  (Blok 245'ten önce: önbellek `bilinmiyor` iken hiç yazılmıyordu ve
//  `yayinda=false` önbelleği hiç doldurmadığı için sunucuya hiçbir şey
//  gitmiyordu.)
//
//  ═══ BİTİŞ GARANTİSİ (h.52 açık maddesi kapandı) ══════════════════════════
//  `bitisiGarantile()` açılışta (`startPrefetchingData`): oturum var, bu
//  cihazda uyanış bitmiş (`sk_uyanis`) VE bitiren hesap bu oturumsa
//  (`sk_uyanis_uid`; ikinci hesap ya da eski kurulum → koşmaz) `GET /sk/onboarding`; sunucu
//  `completed:false` derse önce son vuruş (`arcade-result`) BEKLENEREK, sonra
//  `complete` BİR KEZ yeniden gönderilir (T1b: 245'ten önce bitmiş hesabın
//  beat satırı yok → aksi hâlde 409). Kapıyı etkilemez, `yayinda`dan bağımsız.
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

    /// Oturumun uid'si (yoksa nil) — `SKUyanisKaydi.tamamla` bitiren hesabı buradan yazar.
    static var oturumUid: String? { Auth.auth().currentUser?.uid }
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

    // MARK: - Yazma (ateşle-unut) — kapıdan AYRI (Blok 245)

    /// Akış her vuruşa girişte. Oturum varsa yazılır (`yayinda`dan bağımsız);
    /// sunucu monotondur: geri vuruş düşürmez. Önbellek yalnız sunucu cevap
    /// vermişse ilerler (kapı kararı aynı kalır).
    static func vurusYaz(_ v: SKVurus) {
        let istekler = SKUyanisKayitKurali.vurusIstekleri(v.rawValue, uid: Auth.auth().currentUser?.uid,
                                                          probe: SKUyanisProbu.baslangic != nil)
        if durum != .bilinmiyor, let o = onbellek { onbellek = (o.uid, SKUyanisKayitKurali.vurusSonrasi(o.durum)) }
        istekler.forEach(yolla)
    }

    /// "Open the terminal". Oturum varsa yazılır; Server denemeyi buradan başlatır.
    static func tamamlaYaz() {
        let istekler = SKUyanisKayitKurali.tamamlaIstekleri(uid: Auth.auth().currentUser?.uid,
                                                            probe: SKUyanisProbu.baslangic != nil)
        if durum != .bilinmiyor, let o = onbellek { onbellek = (o.uid, SKUyanisKayitKurali.tamamlaSonrasi(o.durum)) }
        istekler.forEach(yolla)
    }

    private static var garantiKostu = false

    /// Açılışta (`startPrefetchingData`), süreç başına bir kez. Bu cihazda
    /// uyanış bittiyse ve oturum varsa sunucuya sorar; `completed:false` →
    /// `complete` BİR KEZ yeniden (kaybolan bitiş). Kapıyı ve önbelleği
    /// etkilemez, `yayinda`dan bağımsız. Prefetch grubunu BEKLETMEZ.
    static func bitisiGarantile() {
        guard !garantiKostu else { return }
        guard SKUyanisKayitKurali.garantiOkunur(uid: Auth.auth().currentUser?.uid,
                                                probe: SKUyanisProbu.baslangic != nil,
                                                cihazBitti: SKUyanisKapisi.bitti,
                                                bitirenUid: SKUyanisKapisi.bitirenUid) else { return }
        garantiKostu = true
        let uid = Auth.auth().currentUser?.uid
        Task {
            let cevap: SKOnboardingDurumuDTO? = try? await istek(
                Endpoint(path: "/sk/onboarding", method: .GET), govde: Optional<EmptyRequestBody>.none)
            let istekler = SKUyanisKayitKurali.garantiIstekleri(uid: uid, probe: SKUyanisProbu.baslangic != nil,
                                                                cihazBitti: SKUyanisKapisi.bitti,
                                                                bitirenUid: SKUyanisKapisi.bitirenUid,
                                                                sunucuTamamlandi: cevap?.completed)
            #if DEBUG
            print("[skUyanis] bitiş garantisi completed=\(cevap.map { "\($0.completed)" } ?? "—") → \(istekler.count) istek")
            #endif
            for i in istekler { await yazBekle(i) }
        }
    }

    private static func yolla(_ i: SKUyanisKayitIstegi) {
        switch i {
        case .vurus(let b):
            gonder(Endpoint(path: "/sk/onboarding/beat", method: .POST), govde: SKOnboardingVurusGovdesi(beat: b))
        case .tamamla:
            gonder(Endpoint(path: "/sk/onboarding/complete", method: .POST), govde: EmptyRequestBody())
        }
    }

    /// Sıra gereken yer (garanti) için: isteği gönderir ve cevabı BEKLER.
    /// Aynı sessiz düşüş (h.52).
    private static func yazBekle(_ i: SKUyanisKayitIstegi) async {
        let cevap: SKOnboardingDurumuDTO?
        switch i {
        case .vurus(let b):
            cevap = try? await istek(Endpoint(path: "/sk/onboarding/beat", method: .POST),
                                     govde: SKOnboardingVurusGovdesi(beat: b))
        case .tamamla:
            cevap = try? await istek(Endpoint(path: "/sk/onboarding/complete", method: .POST),
                                     govde: EmptyRequestBody())
        }
        #if DEBUG
        print(cevap == nil ? "[skUyanis] garanti yazılamadı \(i)" : "[skUyanis] garanti yazıldı \(i)")
        #endif
    }

    /// En iyi çaba, BİLEREK sessiz (DURUM.md › h.52): oyuncu bir eylem
    /// beklemiyor. Kaybolan `complete` açılışta `bitisiGarantile` ile
    /// yeniden gönderilir (Blok 245; h.52 açık maddesi kapandı).
    private static func gonder<B: Encodable>(_ e: Endpoint, govde: B) {
        Task {
            let cevap: SKOnboardingDurumuDTO? = try? await istek(e, govde: govde)
            #if DEBUG
            print(cevap == nil ? "[skUyanis] kayıt yazılamadı \(e.path)" : "[skUyanis] kayıt yazıldı \(e.path)")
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
        // 571 (566 kökü): görev iptal edilince `values` değersiz biter — bu bir cevap değil; iptal olarak yükselir
        // (-1017 «çözülemeyen cevap» OFFLINE'a düşerdi).
        try Task.checkCancellation()
        throw URLError(.cannotParseResponse)
    }
}
