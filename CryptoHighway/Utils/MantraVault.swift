//
//  MantraVault.swift
//  CryptoHighway
//
//  B4 — Mantra milestone sistemi (Ryu Etkisi / The Reader Doktrini).
//
//  KURAL (pack guardrail'i): mantralar ASLA satılmaz — yalnız deterministik
//  milestone'larla KAZANILIR ("kazanılan ve satın alınan aynı dili
//  paylaşmaz"). Kazanılan mantralar Omegatsu result rotasyonuna ve dojo
//  session ritüeline katılır.
//
//  Milestone'lar (tamamı mevcut oyun sinyallerinden, deterministik):
//   - Omegatsu tamamlama sayacı (yerel, WS result geldiğinde artar)
//   - Daily Return longest streak (server-authoritative değer)
//   - İlk kârlı pozisyon kapanışı
//
//  Depolama UserDefaults; observation yok (imperatif okuma — LFA
//  tap-frequency invariant'ına sıfır temas).
//

import Foundation

@MainActor
enum MantraVault {
    struct EarnableMantra {
        let id: String
        let text: String
        /// Kilit açılınca toast'ta gösterilen kazanım tarifi.
        let earnedBy: String
    }

    /// Kanon taban — her zaman havuzda (Omegatsu mantrası ile aynı damar).
    ///
    /// K2 (2026-08-05) — dōjō ritüelinin kapısı kimlik hattı olmayan oyuncuya da
    /// açıldı; bu satır artık YENİ oyuncunun gördüğü ilk mantra. Bu yüzden
    /// EN+TR lock-step (Localizable.strings). KAZANILMIŞ mantralar (`earnable`)
    /// bilerek çevrilmedi: onlar yeni oyuncuya görünmez, ustanın sesinde kalır.
    static var baseMantra: String {
        AppLocale.t("lfa.mantra.base")
    }

    /// GÖRSEL TUR 3 KARARI (2026-08-10) — denetim, aynı LFA ekranında TR taban
    /// mantra ("Saymayı bırak...") ile EN kazanılmış mantranın ("Track the
    /// pain...") eşzamanlı görünmesini LOW dil-karışımı bulgusu olarak raporladı.
    /// BY-DESIGN ONAYLANDI, değişiklik yapılmadı: taban mantra EN+TR lock-step
    /// (yeni oyuncunun ilk teması — yukarıdaki K2 notu), kazanılmış mantralar
    /// BİLEREK çevrilmez — ustanın sesi tek dilde konuşur; kazanılan ve verilen
    /// aynı dili paylaşmaz. Denetim korunanlar listesine eklenmeli.
    // DİL [K] · i18n:[K-BLOK] — BİLEREK ÇEVRİLMEZ. Bu satırların HEPSİ
    // "— The Reader" imzalıdır: kazanılmış mantra, betimleyici chrome değil.
    // F3.1 `MantraVault.earnable`ı adıyla [K] listesine koyar. Denetim
    // "çevrilmemiş" derse REDDEDİLİR.
    //
    // ⚠ MÜHÜR NEDEN `[K]` DEĞİL `[K-BLOK]` (2026-08-16): `[K]` yalnız 8 satır
    // aşağıyı korur; dizinin İLK kalemi muaf sayılıyor, sonraki ÜÇÜ borç
    // sayılıyordu. Yani muafiyet mesafeye göre veriliyordu, karara göre değil.
    // `[K-BLOK]` mühürden sonraki bildirimin TAMAMINI kapsar.
    static let earnable: [EarnableMantra] = [
        EarnableMantra(
            id: "zanshin",
            text: "The still hand strikes first. — The Reader",
            earnedBy: "10 Omegatsu chains"
        ),
        EarnableMantra(
            id: "enso",
            text: "Middle of the cycle. Stay. — The Reader",
            earnedBy: "25 Omegatsu chains"
        ),
        EarnableMantra(
            id: "ember",
            text: "Track the pain. Ask again: HOW? — The Reader",
            earnedBy: "a 7-day return streak"
        ),
        EarnableMantra(
            id: "mushin",
            text: "Stillness is speed. — The Reader",
            earnedBy: "your first winning trade"
        ),
        // 🔴 READER'IN KENDİ SÖZÜ (2026-08-24, sınav sorusuna verdiği cevap):
        // *"Adanmış kalmak için, hareket şüphesizliği doğurur; şüphem yok
        // adandığıma, ilahi amaçlara ve günlük disipline dayandım."*
        //
        // Doktrin kaydı (`user_sinav_cekme_doktrini`) bugüne dek yalnız
        // "zorunluluk → hareket" halkasını taşıyordu. Bu cümle döngüyü
        // KAPATIYOR: hareket → şüphesizlik → adanmışlık → zorunluluk.
        // En uzun kazanım şartına bağlandı (30 gün): şüphesizlik bir andan
        // değil, SÜREKLİLİKTEN doğar — mantranın kendisi bunu söylüyor.
        EarnableMantra(
            id: "certainty",
            text: "Movement breeds certainty. — The Reader",
            earnedBy: "a 30-day return streak"
        ),
    ]

    private static let omegatsuCountKey = "mantraOmegatsuCount"
    private static func unlockKey(_ id: String) -> String { "mantraUnlocked.\(id)" }

    static func isUnlocked(_ id: String) -> Bool {
        UserDefaults.standard.bool(forKey: unlockKey(id))
    }

    /// Kazanılmış mantra metinleri (taban hariç).
    static func earnedTexts() -> [String] {
        earnable.filter { isUnlocked($0.id) }.map { $0.text }
    }

    /// Taban + kazanılanlar — rotasyon/ritüel havuzu.
    static func pool() -> [String] {
        [baseMantra] + earnedTexts()
    }

    // MARK: - Milestone kayıtları (yeni açılan mantrayı döner)

    @discardableResult
    static func registerOmegatsuCompletion() -> EarnableMantra? {
        let count = UserDefaults.standard.integer(forKey: omegatsuCountKey) + 1
        UserDefaults.standard.set(count, forKey: omegatsuCountKey)
        if count >= 25 { return unlock("enso") ?? (count >= 10 ? unlock("zanshin") : nil) }
        if count >= 10 { return unlock("zanshin") }
        return nil
    }

    @discardableResult
    static func registerFirstWin() -> EarnableMantra? {
        unlock("mushin")
    }

    @discardableResult
    static func refreshStreakUnlock(longest: Int) -> EarnableMantra? {
        // ⚠ SIRA ÖNEMLİ: yüksek eşik ÖNCE denetlenir. Ters sırada 30 günlük
        // bir oyuncu yalnız "ember"ı açar ve `unlock` YENİ açılışta dönüş
        // verdiği için "certainty" sessizce kaçardı — kazanılmış ama hiç
        // kutlanmamış bir mantra, kazanılmamış gibidir.
        if longest >= 30, let m = unlock("certainty") { return m }
        guard longest >= 7 else { return nil }
        return unlock("ember")
    }

    /// Kilidi açar; YENİ açıldıysa mantra döner (toast/kutlama için),
    /// zaten açıksa nil.
    private static func unlock(_ id: String) -> EarnableMantra? {
        guard !isUnlocked(id), let mantra = earnable.first(where: { $0.id == id }) else {
            return nil
        }
        UserDefaults.standard.set(true, forKey: unlockKey(id))
        AnalyticsManager.shared.track("mantra_unlocked", props: ["mantra": id])
        NotificationCenter.default.post(
            name: .showInAppToast,
            object: nil,
            userInfo: [
                "title": "Mantra earned",
                "message": "\(mantra.text) — earned by \(mantra.earnedBy).",
                "icon": "text.quote",
                // 🔴 HAM HEX KOPYASI SÖKÜLDÜ (2026-09-13, G-serisi).
                // Kimlik doktrini renkleri (BUSHIDO/TEMPEST/TETSU) depoda SEKİZ dosyada
                // elle kopyalanmıştı. `kanon_hex_guard` bunları göremiyordu ÇÜNKÜ kanonda
                // yoktu: kopya tespiti kanona bağlı ve kanon eksikti. Üçü `Color.swift`e
                // alınınca nöbet AYNI GÜN 15 kopya saydı.
                // Renkler DEĞİŞMEDİ; yalnız kaynak tekilleşti.
                "color": KimlikRenkleri.bushido,
            ]
        )
        SFXManager.shared.playEnhanced(ActionSound.mantra, haptic: .successPop)
        return mantra
    }
}
