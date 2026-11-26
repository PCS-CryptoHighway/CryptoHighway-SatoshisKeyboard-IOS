//
//  SKTrainServisi.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · `/sk/train/*` köprüsü (TI-0)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Server `train.route.ts`in ON ucu — `/sk/train` dizesinin istemcideki TEK
//  evi (`sk_train_guard` T6: bu dosyanın dışında geçerse KIRMIZI). Kalıp
//  `SKM3Istemci` (Firebase bearer + `APIClient` + `Accept-Language`); fark:
//  cevaplar `{ data }` zarfında gelir ve tur açılışı `Idempotency-Key` taşır.
//
//  ═══ HATA (tek satır; hata ekranı yok — Server `TRAIN_HATA_HTTP`) ═════════
//  Bayrak kapalı → kodsuz 404 = `.modulKapali` (istemci "kapalı" okur).
//  Kodlu 404 (`LESSON_NOT_FOUND` · `CAMPAIGN_NOT_FOUND` · `ROUND_NOT_FOUND`)
//  modül kapısı DEĞİLDİR: kayıt yok demektir (`.bulunamadi`). Sunucunun
//  İngilizce `message`ı ekrana GİRMEZ (K-3): metin yalnız katalogdan.
//
//  ═══ OLMAYAN (bilerek) ════════════════════════════════════════════════════
//  Satın alma · kilit açtırma · ödül talep ucu yok (Server'da da yok); WS
//  olayı yok — istemci öne gelişte GET ile tazeler (plan §0).
//

import Combine
import FirebaseAuth
import Foundation
#if DEBUG
import OSLog
#endif

// MARK: - Hata

enum SKTrainHatasi: Error, Equatable {
    /// 409 `MARKET_OFFLINE` — canlı fiyat bayat; yeni tur açılmaz.
    case fiyatYok
    /// 409 `MARKET_OFFLINE` `details.neden` GOSTERGE_YOK (P14): canlı fiyat var, günlük kapanışlar göstergeye yetmedi.
    case gostergeYok
    /// I-P08a (§3 ders 4): saat başının ilk saniyelerinde biten saat henüz kapanmış okunmaz → OPEN birkaç saniye
    /// bekler (409 MARKET_OFFLINE, `details.neden` SAAT_OTURUYOR). OFFLINE DEĞİL: fiyat var, mum oturuyor.
    case saatOturuyor
    /// I-P08a (§3 ders 4): funding anı geçti, kayıt henüz gelmedi (409 MARKET_OFFLINE, `details.neden`
    /// FUNDING_BEKLIYOR) — kapanış/kaldıraç kısa süre sonra yeniden denenir.
    case fundingBekliyor
    /// 409 `LESSON_LOCKED` — `details.kosul` tek satır (KARAR 61 "Not yet:").
    case kilitli(kosul: String?)
    /// 409 `LESSON_LOCKED` + `details.neden = 'ERTESI_GUN'` (Blok 533 · KARAR 139): biten seferin
    /// ertesi UTC günü gelmeden yeni sefer açılmaz; `acilis` = sunucunun yazdığı açılış anı (ISO).
    /// Koşul cümlesi DEĞİL (`kosul: null`) — satır bu saati yazar; saat yoksa genel kilit satırı.
    case ertesiGun(acilis: String?)
    /// 409 `WINDOW_CLOSED`.
    case pencereKapali
    /// 409 `ROUND_CLOSED`.
    case turKapali
    /// 409 `CAMPAIGN_CLOSED`.
    case seferKapali
    /// 400 `INVALID_DECISION` — ayrıntı (`details`) gösterilmez (K-3).
    case gecersizKarar
    /// 400 `INVALID_DECISION` + `details.neden = 'ESZAMANLI'` (Server X57 anlık kapısı, `tur.service.ts` `turAc`): sefer karar
    /// anında başka bir istekle değişti, deneme tavanında yazım YOK. Seçim geçersiz DEĞİL → `gecersizKarar` satırı yalan olurdu
    /// (X58 N2). Anlık imzası taşıyan her kalıptan gelir: P04 `bolge` · P17 `kabul-ret` · P18 `akis`. Karar reddi değil: soluk, sessiz.
    case eszamanli
    /// 400 `INVALID_DECISION` + `details.neden` ∈ Server `BOLGE_RET_NEDENLERI` (P04 çizim reddi,
    /// Blok 532). Yalnız makinece okunan kod; `esik` = ders sabiti `MINGAP` (sunucunun sayısı,
    /// oynatıcı `dersle` ile koyar) — yalnız FIYATA_YAKIN cümlesinin yeri.
    case bolgeReddi(neden: SKTrainBolgeReddi, esik: Double?)
    /// 400 `INVALID_DECISION` + `details.neden` ∈ Server `KABUL_RET_RET_NEDENLERI` (P17 kilit reddi, S-P17-2 · I-P17a): P04'ün
    /// dördü `dersle` ile `bolgeReddi`den buraya çevrilir (kalıbı ders bilir, kod değil); beşincisi `ZIYARET_YOK` yalnız P17'nin
    /// (yeni ham değer `sinifla`da doğrudan). `esik` = ders sabiti `MINGAP` (yalnız FIYATA_YAKIN cümlesi). Söz `p17.ret.*`.
    case kabulRetReddi(neden: SKTrainKabulRetReddi, esik: Double?)
    /// 400 `INVALID_DECISION` + `details.neden` ∈ Server P09 kilit nedenleri (MAXO · SPACE · HAZIR_DEGIL; P04
    /// `bolgeReddi` emsali). `kalanMum` = SPACE için sunucunun kalan kapanmış mumu (`details.kalanMum`; yoksa `nil`).
    case rejimReddi(neden: SKTrainRejimReddi, kalanMum: Int?)
    /// 409 `BOX_CHANGED` (S-P09 · O2): görülen kutu ≠ kilitlenecek kutu; kilit kabul edilmedi, önizleme tazelenir.
    /// `neden` KAPANIS (yeni kapanış kutuyu değiştirdi) · OTURUYOR (15m kapanışı yayımlanmadı); bilinmeyen neden `nil`
    /// → genel `hata.BOX_CHANGED` satırı. Ağ hatası DEĞİL (bilinmeyen 409 `.ulasilamadi` dalına düşmez).
    case kutuDegisti(neden: SKTrainKutuDegistiNedeni?)
    /// 400 `INVALID_DECISION` + `details.neden` ∈ Server P10 kilit reddi (`IKILI_RED_NEDENLERI`, S-P10-1; P09 emsali).
    case ikiliReddi(neden: SKTrainIkiliReddi)
    /// 409 `PENCERE_ESKI` (S-P10-1): kilit gövdesinin `pencereMs`i bugünün penceresi değil (gün döndü ya da ömrü geçti);
    /// kilit kabul edilmedi, önizleme tazelenir (ara hâl 6). Ağ hatası DEĞİL.
    case pencereEski
    /// 409 `PENCERE_KULLANILDI` (S-P18-2): bu seferde W'nin kartı zaten var (VOID / SEÇİLMEDİ biten de). Ağ hatası DEĞİL.
    case pencereKullanildi
    /// 409 `KART_ACIK` (S-P18-2, pilot `busy`): aynı anda tek etkin kart (PENCERE · KAYIT · CAGRI). Ağ hatası DEĞİL.
    case kartAcik
    /// 409 `LESSON_NOT_READY` — ders yayında ama oynanamaz.
    case hazirDegil
    /// Kodlu 404 — ders · sefer · tur yok (başkasının seferi de); `PREVIEW_NOT_FOUND` (ders önizleme vermiyor).
    case bulunamadi
    /// Kodsuz 404 — `SK_TRAIN_ENABLED` kapalı.
    case modulKapali
    /// 401 · 409 `ACCOUNT_REQUIRED` · 403 `ACCOUNT_LINK_REQUIRED` — hesap bağla.
    case hesapGerekli
    /// 429 (`RATE_LIMITED_USER` — P01 önizlemesi oyuncu başına 20/dk, Server 528-d1).
    /// Tek dürüst satır; çağıran ardışık istek atmaz, sıradaki tikte yeniden sorar.
    case sinirli
    /// 4xx ve kodu yukarıda tanınmayan her cevap (400 bilinmeyen kod · 403 bilinmeyen kod · 405–428 · 431–499): sunucuya
    /// ULAŞILDI, isteği kabul etmedi — «OFFLINE» demek yalan olur (KARAR 97). Satır katalogdaki `errors.http.badRequest`.
    case istekReddi
    /// 566: istek bu cihazda durduruldu — görevi iptal edildi (`SKTrainIstem.cikmadi`; `istek` kapısı çevirir, `sinifla`
    /// olduğu gibi geçirir), cevap yok. Ağ ölçülmedi: «OFFLINE»
    /// demek yalan olur (564 canlı ölçüm: P18 açılışında token beklerken iptal edilen kart isteği ağa hiç çıkmadan 15 dk
    /// OFFLINE yazıyordu). Programlama hatası (çözülemeyen cevap, değersiz yayıncı) bu sınıfa DÜŞMEZ.
    case istemde
    /// Ağ · adres yok · 5xx · çözülemeyen cevap.
    case ulasilamadi

    static func sinifla(_ e: Error) -> SKTrainHatasi {
        if let h = e as? SKTrainHatasi { return h }
        guard let api = e as? APIError, case .server(let status, let mesaj) = api else { return .ulasilamadi }
        switch (status, api.backendCode) {
        case (409, "MARKET_OFFLINE") where ayrinti(mesaj, "neden") == "SAAT_OTURUYOR": return .saatOturuyor
        case (409, "MARKET_OFFLINE") where ayrinti(mesaj, "neden") == "FUNDING_BEKLIYOR": return .fundingBekliyor
        // P14 (S-P14-2a): START anında günlük kapanışlar yetmedi — canlı fiyat VAR, gösterge yok (pilot :560).
        case (409, "MARKET_OFFLINE") where ayrinti(mesaj, "neden") == "GOSTERGE_YOK": return .gostergeYok
        case (409, "MARKET_OFFLINE"): return .fiyatYok
        case (409, "LESSON_LOCKED") where ayrinti(mesaj, "neden") == "ERTESI_GUN":
            return .ertesiGun(acilis: ayrinti(mesaj, "acilis"))
        case (409, "LESSON_LOCKED"): return .kilitli(kosul: ayrinti(mesaj, "kosul"))
        case (409, "WINDOW_CLOSED"): return .pencereKapali
        case (409, "ROUND_CLOSED"): return .turKapali
        case (409, "CAMPAIGN_CLOSED"): return .seferKapali
        // X58 N2: eşzamanlı istek ÖTEKİ çözümlerden önce (adı hiçbir kalıbın ret listesinde yok; genel 400'e düşmesin).
        case (400, "INVALID_DECISION") where ayrinti(mesaj, "neden") == "ESZAMANLI": return .eszamanli
        case (400, "INVALID_DECISION"):
            // P04 adları önce (TUR_DOLU iki kalıpta ortak: P09 anlamına `dersle` çevirir — kalıbı ders bilir, kod değil).
            if let b = ayrinti(mesaj, "neden").flatMap(SKTrainBolgeReddi.init(rawValue:)).map({ SKTrainHatasi.bolgeReddi(neden: $0, esik: nil) }) {
                return b
            }
            if let r = ayrinti(mesaj, "neden").flatMap(SKTrainRejimReddi.init(rawValue:)) {
                return .rejimReddi(neden: r, kalanMum: sayiAyrinti(mesaj, "kalanMum"))
            }
            // P17 (S-P17-2): yalnız P17'de doğan ret adı `ZIYARET_YOK` (P04 dördü yukarıda `bolgeReddi`, `dersle` P17'ye çevirir).
            if ayrinti(mesaj, "neden") == SKTrainKabulRetReddi.ZIYARET_YOK.rawValue {
                return .kabulRetReddi(neden: .ZIYARET_YOK, esik: nil)
            }
            // P10 adları (AYNI_COIN · BEKLEYEN_VAR · LISTE_DISI · ADIM; TUR_DOLU yukarıda P04'e düşer, `dersle` çevirir).
            return ayrinti(mesaj, "neden").flatMap(SKTrainIkiliReddi.init(rawValue:)).map { .ikiliReddi(neden: $0) } ?? .gecersizKarar
        case (409, "BOX_CHANGED"): return .kutuDegisti(neden: ayrinti(mesaj, "neden").flatMap(SKTrainKutuDegistiNedeni.init(rawValue:)))
        case (409, "PENCERE_ESKI"): return .pencereEski
        case (409, "PENCERE_KULLANILDI"): return .pencereKullanildi
        case (409, "KART_ACIK"): return .kartAcik
        case (409, "LESSON_NOT_READY"): return .hazirDegil
        case (404, "LESSON_NOT_FOUND"), (404, "CAMPAIGN_NOT_FOUND"), (404, "ROUND_NOT_FOUND"),
             (404, "PREVIEW_NOT_FOUND"): return .bulunamadi
        case (404, nil): return .modulKapali
        case (401, _), (409, "ACCOUNT_REQUIRED"), (403, "ACCOUNT_LINK_REQUIRED"): return .hesapGerekli
        case (429, _): return .sinirli
        case (400...499, _): return .istekReddi
        default: return .ulasilamadi
        }
    }

    /// Tek satır — (anahtar, EN varsayılanı). `sk.train.hata.*` Server i18n aynası.
    var metinAnahtari: (String, String) {
        switch self {
        case .fiyatYok:      return ("sk.train.hata.MARKET_OFFLINE", "OFFLINE · no live price, no round opens.")
        case .gostergeYok:   return ("sk.train.p14.kur.alimYokGosterge", "No gauge: daily closes missing. Nothing was bought.")
        case .saatOturuyor:  return ("sk.train.tasfiye.saatOturuyor", "The hourly candle is settling. Opening in a few seconds.")
        case .fundingBekliyor: return ("sk.train.tasfiye.fundingBekliyor", "Funding record is pending.")
        case .kilitli, .ertesiGun: return ("sk.train.hata.LESSON_LOCKED", "Not yet: the condition is written above.")
        case .pencereKapali: return ("sk.train.hata.WINDOW_CLOSED", "The decision window has closed.")
        case .turKapali:     return ("sk.train.hata.ROUND_CLOSED", "This round is already closed.")
        case .seferKapali:   return ("sk.train.hata.CAMPAIGN_CLOSED", "This campaign has already ended.")
        case .gecersizKarar: return ("sk.train.hata.INVALID_DECISION", "That choice is not valid for this round.")
        case .eszamanli:     return ("sk.train.hata.ESZAMANLI", "The campaign changed in the meantime. Nothing was saved. Try again.")
        case .bolgeReddi(.MAXZ, _): return ("sk.train.p04.ret.MAXZ", "The open-zone limit is reached. One must be scored first.")
        case .bolgeReddi(.FIYATI_KAPSIYOR, _): return ("sk.train.p04.ret.FIYATI_KAPSIYOR", "The zone covers the live price. Draw it above or below.")
        case .bolgeReddi(.FIYATA_YAKIN, _): return ("sk.train.p04.ret.FIYATA_YAKIN", "Too close to the live price. Leave at least %@ ATR.")
        case .bolgeReddi(.TUR_DOLU, _): return ("sk.train.p04.ret.TUR_DOLU", "This round is already full. Draw again.")
        case .kabulRetReddi(.MAXZ, _): return ("sk.train.p17.ret.MAXZ", "The open-zone limit is reached. One must be scored first.")
        case .kabulRetReddi(.FIYATI_KAPSIYOR, _): return ("sk.train.p17.ret.FIYATI_KAPSIYOR", "The zone covers the live price. Mark it above or below.")
        case .kabulRetReddi(.FIYATA_YAKIN, _): return ("sk.train.p17.ret.FIYATA_YAKIN", "Too close to the live price. Leave at least %@ ATR.")
        case .kabulRetReddi(.TUR_DOLU, _): return ("sk.train.p17.ret.TUR_DOLU", "This round is already full. Mark again.")
        case .kabulRetReddi(.ZIYARET_YOK, _): return ("sk.train.p17.ret.ZIYARET_YOK", "Price has not been here in 5 days. Mark a level it visited.")
        // KARAR 149: bu build'in tanımadığı P17 ret adı → genel 400 satırı (uydurma söz yok).
        case .kabulRetReddi(.bilinmeyen, _): return SKTrainHatasi.gecersizKarar.metinAnahtari
        case .rejimReddi(.MAXO, _): return ("sk.train.p09.kilit.MAXO", "3 reads are open. A slot frees when one is scored.")
        // SPACE çoğul: cümle `metin`de `AppLocale.plural` ile (sunucunun kalan mumu); sayı yoksa genel 400 satırı.
        case .rejimReddi(.SPACE, _): return SKTrainHatasi.gecersizKarar.metinAnahtari
        case .rejimReddi(.HAZIR_DEGIL, _): return ("sk.train.p09.kilit.HAZIR_DEGIL", "Waiting for 16 closed candles and ATR.")
        case .rejimReddi(.TUR_DOLU, _): return ("sk.train.p09.kilit.TUR_DOLU", "All 3 reads of this round are locked. Results come as each window closes.")
        case .kutuDegisti(.KAPANIS?): return ("sk.train.p09.kutuDegisti.KAPANIS", "A new candle closed and the box moved. Check it and lock again.")
        case .kutuDegisti(.OTURUYOR?): return ("sk.train.p09.kutuDegisti.OTURUYOR", "The 15M candle is settling. Lock again in a few seconds.")
        case .kutuDegisti(nil): return ("sk.train.hata.BOX_CHANGED", "The box changed. Check it and lock again.")
        case .ikiliReddi(.AYNI_COIN): return ("sk.train.p10.kilit.AYNI_COIN", "Pick two different coins.")
        case .ikiliReddi(.BEKLEYEN_VAR): return ("sk.train.p10.kilit.BEKLEYEN_VAR", "Waiting for the previous guess's record.")
        case .ikiliReddi(.TUR_DOLU): return ("sk.train.p10.kilit.TUR_DOLU", "This round is complete: all its guesses are measured.")
        // LISTE_DISI · ADIM: istemcinin kurduğu gövdede doğmaz (sözleşme probu) → genel 400 satırı.
        case .ikiliReddi(.LISTE_DISI), .ikiliReddi(.ADIM): return SKTrainHatasi.gecersizKarar.metinAnahtari
        case .pencereEski: return ("sk.train.hata.PENCERE_ESKI", "A new day's window is ready. Check the chart and lock again.")
        case .pencereKullanildi: return ("sk.train.hata.PENCERE_KULLANILDI", "This window already has a card.")
        case .kartAcik: return ("sk.train.hata.KART_ACIK", "A card is already open.")
        case .hazirDegil, .bulunamadi: return ("sk.train.kok.kapali", "No lesson is open to play.")
        case .modulKapali:   return ("sk.m3.durum.kapali", "CLOSED RIGHT NOW")
        // Blok 210: hesap isteyen cevap OFFLINE değil — sunucu cevap verdi.
        case .hesapGerekli:  return ("sk.paket.hata.hesap", "Connect your account with Apple or Google first.")
        case .sinirli:       return ("errors.backend.rateLimited", "Too many attempts. Give it a minute and try again.")
        case .istekReddi:    return ("errors.http.badRequest", "Invalid request")
        case .istemde:       return ("errors.api.requestStopped", "The request was stopped on this device.")
        case .ulasilamadi:   return ("sk.m3.durum.offline", "OFFLINE · NOT CONNECTED")
        }
    }

    @MainActor var metin: String {   // #434/#500: yeniSeferSatiri Train duvar saatini okur (MainActor)
        // FIYATA_YAKIN cümlesinin `%@`i sunucunun eşiği; eşik yoksa genel 400 satırı (boş yer yok).
        if case .bolgeReddi(.FIYATA_YAKIN, let esik) = self {
            guard let esik else { return SKTrainHatasi.gecersizKarar.metin }
            return AppLocale.t(metinAnahtari.0, SKSayi.sayi(esik, hane: 0...2, dil: AppLocale.paraDili))
        }
        // P17 aynı kural: FIYATA_YAKIN tutucusu `MINGAP`; eşik yoksa genel 400 satırı.
        if case .kabulRetReddi(.FIYATA_YAKIN, let esik) = self {
            guard let esik else { return SKTrainHatasi.gecersizKarar.metin }
            return AppLocale.t(metinAnahtari.0, SKSayi.sayi(esik, hane: 0...2, dil: AppLocale.paraDili))
        }
        // SPACE cümlesi çoğul (`p1` = sunucunun kalan mumu); sayı yoksa genel 400 satırı (boş yer yok).
        if case .rejimReddi(.SPACE, let kalan) = self {
            guard let kalan else { return SKTrainHatasi.gecersizKarar.metin }
            return AppLocale.plural("sk.train.p09.kilit.SPACE", SKSayi.sayi(Double(kalan), hane: 0, dil: AppLocale.paraDili), kalan)
        }
        if case .ertesiGun(let acilis) = self, let satir = SKTrainZaman.yeniSeferSatiri(acilis) {
            return satir
        }
        let (anahtar, varsayilan) = metinAnahtari
        return AppLocale.t(anahtar, value: varsayilan)
    }

    /// 566: aynı istek kısa süre sonra yeniden denenebilir — sunucuya ulaşmadı (ağ · istemde) ya da sunucu «şimdi değil» dedi
    /// (429 · eşzamanlı). 409 ret ailesi, karar reddi ve sefer kapalı yinelenmez (sel yok).
    var yinelenir: Bool { self == .ulasilamadi || self == .istemde || self == .sinirli || self == .eszamanli }

    /// Oyuncunun kararı reddedildi (400) — kırmızı satır + hata sesi; 409 ailesi soluk ve sessiz.
    var kararReddi: Bool {
        switch self {
        case .gecersizKarar, .bolgeReddi, .kabulRetReddi, .rejimReddi, .ikiliReddi: return true
        default: return false
        }
    }

    /// P04 FIYATA_YAKIN eşiği ders sabitinden (`MINGAP`, sunucunun sayısı; istemci hesaplamaz). P09 (`rejim`): iki
    /// kalıbın ortak ret adı TUR_DOLU P09'un satırına çevrilir (S-P09-1 d1; sayı hesabı yok, yalnız adın evi). P10
    /// (`ikili`) aynı adı kendi satırına çevirir (S-P10-1).
    func dersle(_ ders: SKTrainDersDetayDTO) -> SKTrainHatasi {
        // P17 (`kabul-ret`, S-P17-2): P04 adlı dört ret P17'nin satırına (`p17.ret.*`), FIYATA_YAKIN eşiği `MINGAP`.
        if ders.kart.kalip == .kabulRet, case .bolgeReddi(let n, _) = self, let k = SKTrainKabulRetReddi(rawValue: n.rawValue) {
            return .kabulRetReddi(neden: k, esik: k == .FIYATA_YAKIN ? ders.sabitler["MINGAP"]?.deger.sayi : nil)
        }
        if ders.kart.kalip == .rejim, case .bolgeReddi(.TUR_DOLU, _) = self { return .rejimReddi(neden: .TUR_DOLU, kalanMum: nil) }
        if ders.kart.kalip == .ikili, case .bolgeReddi(.TUR_DOLU, _) = self { return .ikiliReddi(neden: .TUR_DOLU) }
        guard case .bolgeReddi(.FIYATA_YAKIN, nil) = self else { return self }
        return .bolgeReddi(neden: .FIYATA_YAKIN, esik: ders.sabitler["MINGAP"]?.deger.sayi)
    }

    /// Hata gövdesinin `details.<alan>` dizesi (yoksa `nil`).
    private static func ayrinti(_ govde: String?, _ alan: String) -> String? {
        guard let govde, let data = govde.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let details = json["details"] as? [String: Any]
        else { return nil }
        return details[alan] as? String
    }

    /// Hata gövdesinin `details.<alan>` tamsayısı (yoksa ya da tam değilse `nil`).
    private static func sayiAyrinti(_ govde: String?, _ alan: String) -> Int? {
        guard let govde, let data = govde.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let details = json["details"] as? [String: Any], let n = details[alan] as? NSNumber
        else { return nil }
        return Int(exactly: n.doubleValue)
    }
}

// MARK: - Servis

final class SKTrainServisi {
    static let ortak = SKTrainServisi()

    private static let kok = "/sk/train"
    private let client = APIClient()

    private init() {}

    /// İstek atılabilir mi (adres + oturum) — değilse ekran OFFLINE yazar, istek atılmaz.
    static var istenebilir: Bool { SKM3Istemci.istenebilir }

    /// Tur açılışının tekrar anahtarı (`^[A-Za-z0-9_-]{8,64}$`). Aynı deneme
    /// yeniden gönderilirse AYNI anahtar kullanılır — sunucu aynı turu 200 döner.
    static func yeniAnahtar() -> String { UUID().uuidString }

    // ── Okuma ─────────────────────────────────────────────────────────────

    /// `GET /home` — bugünün dersi · yollar · sayaçlar · ustalık · nabız.
    func home() async throws -> SKTrainHomeDTO {
        try await al("/home")
    }

    /// `GET /dersler?yol=` — yalnız yayındaki ve oynanabilir dersler.
    func dersler(yol: String? = nil) async throws -> [SKTrainDersKartiDTO] {
        try await al("/dersler", sorgu: yol.map { [URLQueryItem(name: "yol", value: $0)] } ?? [])
    }

    /// `GET /dersler/:id` — kart + nasıl çalışır + kaynak izli sabitler.
    func ders(_ id: String) async throws -> SKTrainDersDetayDTO {
        try await al("/dersler/\(id)")
    }

    /// `GET /sefer/:id` — defter · bakiye · karne · sıradaki tur.
    func sefer(_ id: String) async throws -> SKTrainSeferDTO {
        try await al("/sefer/\(id)")
    }

    /// `GET /sefer/:id/onizleme?tpAtr=&slAtr=` (Blok 528 · P01) — tur açılmadan
    /// TP/SL fiyatı · ATR · plan, canlı veriden. Her istek Server'da Binance'ten
    /// mum çeker → çağıran yalnız görünür + öndeyken, seyrek sorar; −/+ basışı sormaz.
    func onizleme(seferId: String, tpAtr: Double, slAtr: Double) async throws -> SKTrainP01OnizlemeDTO {
        try await al("/sefer/\(seferId)/onizleme", sorgu: [URLQueryItem(name: "tpAtr", value: String(tpAtr)),
                                                           URLQueryItem(name: "slAtr", value: String(slAtr))])
    }

    /// `GET /sefer/:id/onizleme?iv=&slAtr=` (S-P11-1 · P11) — seçili mum ve stop için ATR · plan · ÜCRET ÷ R · eşik ·
    /// «aynı ücret» satırları, canlı veriden. Sorgu TEK kurucudan (`SKTrainP11Istek`, sözleşme probu). Çağıran P01 ritmi:
    /// görünür + öndeyken seyrek; mum ya da stop değişince bir kez.
    func p11Onizleme(seferId: String, iv: String, slAtr: Double) async throws -> SKTrainP11OnizlemeDTO {
        try await al("/sefer/\(seferId)/onizleme", sorgu: SKTrainP11Istek.onizlemeSorgusu(iv: iv, slAtr: slAtr).map { URLQueryItem(name: $0.ad, value: $0.deger) })
    }

    /// `GET /sefer/:id/onizleme` (S-P12-2 · P12, boş sorgu) — canlı fiyat · `IV` ATR'si · plan (stop 1 ATR, TP 2R). Sorgu TEK
    /// kurucudan (`SKTrainP12Istek`, sözleşme probu). Çağıran P01 ritmi: tur yokken, görünür + öndeyken 5 sn'de bir.
    func p12Onizleme(seferId: String) async throws -> SKTrainP12OnizlemeDTO {
        try await al("/sefer/\(seferId)/onizleme", sorgu: SKTrainP12Istek.onizlemeSorgusu.map { URLQueryItem(name: $0.ad, value: $0.deger) })
    }

    /// `GET /sefer/:id/onizleme?sembol=&tutar=&parca=&aralik=` (S-P06 · zamana-yayma kurulum özeti) — tur açılmadan
    /// iki planın tutarı · ücreti · bitiş anı ve ders sembollerinin canlı fiyatı; istemci hesaplamaz (KARAR 61).
    func zamanaYaymaOnizleme(seferId: String, sembol: String, tutar: Int, parca: Int, aralik: String) async throws -> SKTrainZamanaYaymaOnizlemeDTO {
        try await al("/sefer/\(seferId)/onizleme", sorgu: [URLQueryItem(name: "sembol", value: sembol),
                                                           URLQueryItem(name: "tutar", value: String(tutar)),
                                                           URLQueryItem(name: "parca", value: String(parca)),
                                                           URLQueryItem(name: "aralik", value: aralik)])
    }

    /// `GET /sefer/:id/onizleme` (S-P14-2a · zamana-yayma P14 kipi) — gösterge (`null` = ara hâl 2) + düz adım tutarı +
    /// canlı fiyat. Sorgu TEK kurucudan (`SKTrainP14Istek`, sözleşme probu). Çağıran P06 ritmi: seçim değişince + 15 sn'de bir.
    func p14Onizleme(seferId: String, plan: SKTrainP14OnizlemeDTO.Plan) async throws -> SKTrainP14OnizlemeDTO {
        try await al("/sefer/\(seferId)/onizleme", sorgu: SKTrainP14Istek.onizlemeSorgusu(plan).map { URLQueryItem(name: $0.ad, value: $0.deger) })
    }

    /// `GET /sefer/:id/onizleme` (S-P16-2 · itki, sorgusuz) — son itki · oluşan mumun ölçüsü · piyasanın yolları (son
    /// `PIYASA_PENCERESI` mum; okunamazsa `piyasaYollari` null). Yalnız açık seferde (Server CAMPAIGN_CLOSED). I-P16b karnesi.
    func itkiOnizleme(seferId: String) async throws -> SKTrainItkiOnizlemeDTO {
        try await al("/sefer/\(seferId)/onizleme")
    }

    /// `GET /sefer/:id/onizleme[?a=&b=&dokunus=]` (S-P17-2 · kabul-ret, orkestra Q1) — kilitten ÖNCE taslak kartı: kıstırılmış
    /// aralık · taraf · boy/uzaklık (ATR) · ret nedeni + kilit kapısı · canlı ATR · boş yuva. Sorgu TEK kurucudan
    /// (`SKTrainKabulRetIstek.onizlemeSorgusu` · `taslaksizSorgu`; sözleşme probu T10). Çağıran P09 ritmi: açılışta, 15 sn'de
    /// bir, taslak bırakılınca ve kilitten sonra; yalnız sefer açık + görünür + öndeyken.
    func kabulRetOnizleme(seferId: String, sorgu: [(ad: String, deger: String)]) async throws -> SKTrainKabulRetOnizlemeDTO {
        try await al("/sefer/\(seferId)/onizleme", sorgu: sorgu.map { URLQueryItem(name: $0.ad, value: $0.deger) })
    }

    /// `GET /sefer/:id/onizleme` (S-P07 · likidite, sorgusuz) — tahmin bekleyen açık turda üç parite defteri gösterim
    /// sırasıyla + ölçek + 24 saat özeti; tahmin aşaması değilse 409 WINDOW_CLOSED. Çağıran `YENILEME_TUR_MS`'de bir.
    func likiditeOnizleme(seferId: String) async throws -> SKTrainLikiditeOnizlemeDTO {
        try await al("/sefer/\(seferId)/onizleme")
    }

    /// `GET /sefer/:id/onizleme` (S-P09 · rejim, sorgusuz) — kilitten önceki kutu (kenarlar · ATR · bar zamanları) +
    /// kilit kapısı + sıradaki 15m kapanışı. Yükseklik/yön payı/sahte kırılım bu cevapta yok (§4 S9). Çağıran açılışta
    /// ve her `sonrakiKapanisMs`'de bir kez, yalnız görünür + öndeyken sorar.
    func rejimOnizleme(seferId: String) async throws -> SKTrainRejimOnizlemeDTO {
        try await al("/sefer/\(seferId)/onizleme")
    }

    /// `GET /sefer/:id/onizleme?a=&b=` (S-P10 · ikili) — iki serinin normalleştirilmiş çizgisi (ilk = 100) + pencere +
    /// çiftin canlı fiyatı; kilitten önce ölçü yok (§4 S8). Sorgu TEK kurucudan (`SKTrainIkiliIstek`: coin kodu, `USDT`
    /// eki yok — sözleşme probu `sk_train_guard` T10). Çağıran çift değişince, kilitten sonra ve gün sınırında sorar.
    func ikiliOnizleme(seferId: String, a: String, b: String) async throws -> SKTrainIkiliOnizlemeDTO {
        try await al("/sefer/\(seferId)/onizleme", sorgu: SKTrainIkiliIstek.onizlemeSorgusu(a: a, b: b).map { URLQueryItem(name: $0.ad, value: $0.deger) })
    }

    /// `GET /sefer/:id/onizleme?yon=&kaldirac=&teminat=` (S-P08 (b) açılış dalı · tasfiye) — pozisyon yokken LIQ
    /// önizleme satırı: tasfiye fiyatı · büyüklük · açılış ücreti · mesafe · bakiye yeter mi. I-P08a fikstür aşaması:
    /// ham JSON, S-P08 inince `SKTrainTasfiyeOnizlemesi` alanları Zod ile birebir (T9).
    func tasfiyeAcilisOnizleme(seferId: String, yon: SKTrainTasfiyeYonu, kaldirac: Int, teminat: Int) async throws -> SKTrainTasfiyeOnizlemesi? {
        let h: SKHamJSON = try await al("/sefer/\(seferId)/onizleme", sorgu: [URLQueryItem(name: "yon", value: yon.rawValue),
                                                                            URLQueryItem(name: "kaldirac", value: String(kaldirac)),
                                                                            URLQueryItem(name: "teminat", value: String(teminat))])
        return SKTrainTasfiyeOnizlemesi(h)
    }

    /// `GET /sefer/:id/onizleme?kaldirac=` (S-P08 (b) kaldıraç dalı) — açık pozisyonda kaydırıcı: yeni çizgi · teminat ·
    /// bakiyeden çekilen/dönen · kısıldı (gerçek L') · RED. Çağıran sürüklerken en çok 4/sn sorar (§4 S4).
    func tasfiyeKaldiracOnizleme(seferId: String, kaldirac: Int) async throws -> SKTrainTasfiyeOnizlemesi? {
        let h: SKHamJSON = try await al("/sefer/\(seferId)/onizleme", sorgu: [URLQueryItem(name: "kaldirac", value: String(kaldirac))])
        return SKTrainTasfiyeOnizlemesi(h)
    }

    /// `GET /sefer/:id/onizleme` (S-P18-2 · P18 kare 4, sorgusuz) — piyasanın okumaları: son 7 gün × 3 sembol, her tam pencere
    /// hüküm ya da KESİK; açılabilir W ve etkin kartın W'si sunucuda gizli (S9). Okunamazsa `piyasa` `nil`.
    func akisOnizleme(seferId: String) async throws -> SKTrainAkisOnizlemeDTO {
        try await al("/sefer/\(seferId)/onizleme")
    }

    /// `GET /sinyaller` — oyuncunun açık P02 pencereleri.
    func sinyaller() async throws -> [SKTrainAcikSinyalDTO] {
        try await al("/sinyaller")
    }

    /// `GET /yollar` — yollar + ustalık.
    func yollar() async throws -> SKTrainYollarDTO {
        try await al("/yollar")
    }

    /// `GET /ilerleme` — sefer geçmişi · ders başına en iyi karne · kişisel süre.
    func ilerleme() async throws -> SKTrainIlerlemeDTO {
        try await al("/ilerleme")
    }

    // ── Yazma ─────────────────────────────────────────────────────────────

    /// `POST /dersler/:id/sefer` — idempotent: açık sefer varsa o döner (200), yoksa yeni (201).
    func seferAc(dersId: String) async throws -> SKTrainSeferDTO {
        try await gonder("/dersler/\(dersId)/sefer", govde: EmptyRequestBody())
    }

    /// `POST /sefer/:id/tur` — gövde `{ kalip, karar }`; `anahtar` = `Idempotency-Key`.
    func turAc(seferId: String, kalip: SKTrainKalip, karar: [String: SKHamJSON], anahtar: String) async throws -> SKTrainTurDTO {
        try await gonder("/sefer/\(seferId)/tur", govde: SKTrainTurAcGovdesi(kalip: kalip, karar: karar),
                         basliklar: ["Idempotency-Key": anahtar])
    }

    /// `POST /tur/:id/karar` — açık tur içindeki karar (P02 giriş · P03 çağrı · P06 durdurma …).
    func karar(turId: String, karar: [String: SKHamJSON]) async throws -> SKTrainTurDTO {
        try await gonder("/tur/\(turId)/karar", govde: SKTrainKararGovdesi(karar: karar))
    }

    // ── Köprü ─────────────────────────────────────────────────────────────

    private func al<C: Decodable>(_ yol: String, sorgu: [URLQueryItem] = []) async throws -> C {
        var e = Endpoint(path: Self.kok + yol, method: .GET)
        e.queryItems = sorgu
        let z: SKTrainZarf<C> = try await istek(e, govde: Optional<EmptyRequestBody>.none)
        return z.data
    }

    private func gonder<B: Encodable, C: Decodable>(_ yol: String, govde: B, basliklar: [String: String] = [:]) async throws -> C {
        let z: SKTrainZarf<C> = try await istek(Endpoint(path: Self.kok + yol, method: .POST), govde: govde, basliklar: basliklar)
        return z.data
    }

    /// `SKM3Istemci.istek` birebir + ek başlık (Idempotency-Key).
    private func istek<B: Encodable, C: Decodable>(_ e: Endpoint, govde: B?, basliklar: [String: String] = [:]) async throws -> C {
        do {
            return try await istekGovdesi(e, govde: govde, basliklar: basliklar)
        } catch {
            #if DEBUG
            // 566 teşhis (yalnız Debug): yazma isteğinin ham hatası — `log stream --predicate 'subsystem == "ch.train"'`.
            if e.method == .POST {
                Self.gunluk.debug("POST \(e.path, privacy: .public) hata=\(String(reflecting: type(of: error)), privacy: .public) \(String(describing: error), privacy: .public) iptal=\(Task.isCancelled, privacy: .public)")
            }
            #endif
            // 566: iptal edilen istek ağ hatası değil — `istemde` (OFFLINE değil); `sinifla` onu olduğu gibi geçirir.
            if SKTrainIstem.cikmadi(error) { throw SKTrainHatasi.istemde }
            if case .network(let u)? = error as? APIError, SKTrainIstem.cikmadi(u) { throw SKTrainHatasi.istemde }
            // 566 (564 ipucu, RN X113b emsali): oturum yokken jeton alınamaz — istek ağa çıkmadı; OFFLINE değil, hesap.
            if SKTrainIstem.oturumYok(error) { throw SKTrainHatasi.hesapGerekli }
            throw error
        }
    }

    #if DEBUG
    private static let gunluk = Logger(subsystem: "ch.train", category: "istek")
    #endif

    private func istekGovdesi<B: Encodable, C: Decodable>(_ e: Endpoint, govde: B?, basliklar: [String: String]) async throws -> C {
        let token = try await Self.ilkDeger(FirebaseAuthService.shared.getTokenAsync())
        var tum = basliklar
        tum["Authorization"] = "Bearer \(token)"
        return try await Self.ilkDeger(client.send(e, body: govde, additionalHeaders: tum))
    }

    private static func ilkDeger<P: Publisher>(_ p: P) async throws -> P.Output {
        for try await v in p.values { return v }
        // 566: görev iptal edilince `values` değersiz biter — bu bir cevap DEĞİL; iptal olarak yükselir (`.istemde`).
        try Task.checkCancellation()
        throw URLError(.cannotParseResponse)
    }
}

// TRAIN-ISTEM-SAF:BAS — saf (yalnız Foundation; `sk_p18_akis_guard` D bunu swiftc'de derleyip sınar)
enum SKTrainIstem {
    /// İstek bu cihazda mı durduruldu: görevin iptali (`CancellationError` · `URLError.cancelled`). Ağ hatası değil.
    static func cikmadi(_ e: Error) -> Bool {
        e is CancellationError || (e as? URLError)?.code == .cancelled
    }

    /// Jeton istemde alınamadı çünkü oturum yok (`FirebaseAuthService.fetchIDToken`: `currentUser` nil → alan
    /// `FirebaseAuthService`, kod 401). Firebase'in ağda jeton yenileyememesi bu DEĞİL (gerçek ağ hatası).
    static func oturumYok(_ e: Error) -> Bool {
        let n = e as NSError
        return n.domain == "FirebaseAuthService" && n.code == 401
    }
}
// TRAIN-ISTEM-SAF:SON
