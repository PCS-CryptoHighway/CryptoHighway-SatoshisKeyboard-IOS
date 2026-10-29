//
//  SKTurDurumu.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · oynatıcının durum şeridi (TI-2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Oynatıcının (`SKDersOynatici`) en üst şeridi: tur sayacı · turun durumu ·
//  sıradaki tura geri sayım · TEK satır sebep (OFFLINE · VOID · 409 ailesi).
//  Hata ekranı yok (Server `TRAIN_HATA_HTTP`): her düşüş bu şeritte bir satır.
//
//  ═══ KURALLAR ═════════════════════════════════════════════════════════════
//  · Durum sözleri `sk.train.durum.*` (ayna; elle yazılmaz). KAPANDI'nın
//    sözü BİTTİ/DONE'dur (katalogda ayrı "closed" yok — aynı rolde ikinci söz
//    doğmaz).
//  · Geri sayım `TimelineView(.countdown)` (`CountdownCadence`: sona
//    yaklaştıkça saniyelik) YALNIZ bu satırda; şerit
//    görünmüyorsa saat de yok (120 Hz bütçesi, plan §3.3).
//  · Saat `SKSaat` (duvar saati): uygulamada `GET /sk/time` hizalaması bugün
//    hiçbir yerde bağlı değil (ölçüldü: `hizala(` çağıranı 0) → fark `nil`,
//    cihaz saati okunur. Geri sayım yalnız GÖSTERİMDİR: sıfıra varınca
//    oynatıcı sunucuya yeniden sorar, turu açan/kapatan sunucudur (KARAR 5).
//  · Mum aralığı etiketi KARAR 58 (d): TR `15DK · 1SA · 1GÜN`, EN `15M · 1H ·
//    1D` (Server `KLINE_ARALIK_MS`: s · m · h · d; çip emsali `sk.m3.piyasa.grafik.5dk` "5M"/"5DK"); tek harf "s" yok.
//

import SwiftUI

// MARK: - Sözlük (durum · aralık · saat)

extension SKTrainTurDurumu {
    /// Turun tek sözü — (anahtar, EN varsayılanı).
    var metinAnahtari: (String, String) {
        switch self {
        case .bekliyor:         return ("sk.train.durum.bekliyor", "WAITING")
        case .acik:             return ("sk.train.durum.acik", "OPEN")
        case .kapandi:          return ("sk.train.durum.bitti", "DONE")
        case .kacirildiGecerli: return ("sk.train.durum.kacirildiGecerli", "MISSED · AWAY")
        case .kacirildiHata:    return ("sk.train.durum.kacirildiHata", "MISSED · ONLINE")
        case .void:             return ("sk.train.durum.void", "VOID · NO DATA")
        }
    }

    var metin: String { AppLocale.t(metinAnahtari.0, value: metinAnahtari.1) }

    /// Rozet rengi: açık tur vurgu, bekleyen amber; biten soluk. Kaçırma ve
    /// VOID oyuncu hatası DEĞİLDİR (KARAR 9b) → kırmızı değil, soluk.
    var renk: Color {
        switch self {
        case .acik: return .rdlVurgu
        case .bekliyor: return .rdlAmber
        case .kapandi, .kacirildiGecerli, .kacirildiHata, .void: return .rdlSoluk
        }
    }

    /// Tur bitti mi (buradan çıkış yok — Server `TERMINAL_TUR_DURUMLARI`).
    var bittiMi: Bool { self != .acik && self != .bekliyor }
}

extension SKTrainSeferDurumu {
    var metin: String {
        switch self {
        case .acik:  return AppLocale.t("sk.train.durum.acik", value: "OPEN")
        case .bitti: return AppLocale.t("sk.train.durum.bitti", value: "DONE")
        case .iflas: return AppLocale.t("sk.train.durum.iflas", value: "BUST")
        case .void:  return AppLocale.t("sk.train.durum.void", value: "VOID · NO DATA")
        }
    }

    var renk: Color {
        switch self {
        case .acik: return .rdlVurgu
        case .iflas: return .rdlZarar
        case .bitti, .void: return .rdlSoluk
        }
    }
}

/// Train'in zaman sözlüğü — tek yer.
enum SKTrainZaman {
    /// Uygulamanın saati (bkz. dosya başı: hizalama bağlı değil → cihaz saati).
    static let saat = SKSaat()

    /// Şu an — `SKSaat` üzerinden (kaynak dışarıdan; saf çekirdek kuralı).
    static func simdi(_ cihaz: Date) -> Date {
        let ms = saat.simdiEpochMs(cihazEpochMs: Int64(cihaz.timeIntervalSince1970 * 1000))
        return Date(timeIntervalSince1970: TimeInterval(ms) / 1000)
    }

    /// Sunucunun ISO anı → UTC gün + saat (`30 Oct, 00:00` · TR `30 Eki 00:00`); yalnız gösterim.
    /// Çözülemezse `nil` (uydurma saat yok).
    static func utcAn(_ iso: String?, dil: SKParaDili = AppLocale.paraDili) -> String? {
        guard let an = SKM3Istemci.an(iso) else { return nil }
        let f = DateFormatter()
        f.locale = Locale(identifier: dil == .tr ? "tr_TR" : "en_US")
        f.timeZone = TimeZone(identifier: "UTC")
        f.setLocalizedDateFormatFromTemplate("dMMMHHmm")
        return f.string(from: an)
    }

    /// KARAR 139 · «Yeni sefer … UTC'de açılır.» — saat sunucunun (`yeniSeferAcilis` / 409 `acilis`).
    /// Açılış anı GEÇTİYSE `nil` (denetim notu 1: gece yarısından sonra START kapalı kalmaz; sunucu
    /// hâlâ kapalı derse 409 `.ertesiGun` dersi yeniden okutur — `SKDersOynaticiDurumu.seferiGetir`).
    static func yeniSeferSatiri(_ iso: String?, simdi: Date = SKTrainZaman.simdi(Date())) -> String? {
        guard let t = SKM3Istemci.an(iso), t > simdi, let an = utcAn(iso) else { return nil }
        return String(format: AppLocale.t("sk.train.durum.yeniSeferAcilis", value: "A new campaign opens %@ UTC."), an)
    }

    /// Mum aralığı etiketi (KARAR 58 d): "15m" → EN `15M` · TR `15DK`.
    /// Tanınmayan biçim olduğu gibi kalır (uydurma çeviri yok).
    static func aralik(_ a: String, dil: SKParaDili = AppLocale.paraDili) -> String {
        guard let birim = a.last, let sayi = Int(a.dropLast()) else { return a }
        let tr = dil == .tr
        switch birim {
        case "s": return "\(sayi)" + (tr ? "SN" : "S")
        case "m": return "\(sayi)" + (tr ? "DK" : "M")
        case "h": return "\(sayi)" + (tr ? "SA" : "H")
        case "d": return "\(sayi)" + (tr ? "GÜN" : "D")
        default: return a
        }
    }
}

// MARK: - Şerit

struct SKTurDurumu: View {
    let sefer: SKTrainSeferDTO
    /// Dersin kalıbı (ders kartından) — P03 sayacı sunucunun yerinden okunur.
    let kalip: SKTrainKalip
    /// Açık ya da son tur; sefer başında `nil`.
    let tur: SKTrainTurDTO?
    /// Son eylemin tek satırı (409 ailesi · OFFLINE); `nil` = sebep yok.
    let hata: SKTrainHatasi?
    /// Geri sayım sıfıra vardı → oynatıcı sunucuya yeniden sorar.
    var sureDoldu: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(verbatim: sayac)
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                if let tur {
                    Text(verbatim: tur.sembol + " · " + SKTrainZaman.aralik(tur.aralik))
                        .rdlYazi(.etiket)
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                }
                Spacer(minLength: 0)
                if sefer.durum == .acik, let bitis = SKM3Istemci.an(sefer.siradakiTur) {
                    SKTurGeriSayimi(bitis: bitis, doldu: sureDoldu)
                }
                SKRozet(metin: rozetMetni, renk: rozetRengi, bicim: .cerceve)
            }
            if let satir = sebepSatiri {
                SKYuzeyDurumu(metin: satir, renk: sebepRengi)
            }
        }
    }

    /// `TUR n / hedef` — hedef yoksa (sefer kalıpla biter, KARAR 39) `TUR n`.
    /// P03 (`cagri`) sayacı `tur.sira`dan DEĞİL, sunucunun yerinden (`cagriYeri`).
    private var sayac: String {
        let n: String
        if let cagri = cagriYeri {
            n = cagri.map { "\($0.yer)" } ?? "—"
        } else {
            n = "\(tur?.sira ?? sefer.bitenTur)"
        }
        if let hedef = sefer.hedefTur {
            return String(format: AppLocale.t("sk.train.durum.turSayaci", value: "ROUND %1$@ / %2$@"), n, "\(hedef)")
        }
        return AppLocale.t("sk.train.etiket.tur", value: "ROUND") + " " + n
    }

    /// Blok 532 · P03: seferin çağrı kaydı varsa sayaç sunucunun yazdığı yerden
    /// (`gorunurDurum.turYeri.yer`; P03 seferi tek tur = `hedefTur` yer). Seçimsiz
    /// (YOK) ve karar bekleyen çağrı yer almaz (null) → seferde sunucunun yazdığı en
    /// son yer; hiç yoksa «—» (istemci saymaz). Ders `cagri` değilse dış `nil`.
    private var cagriYeri: SKTrainTurYeri?? {
        guard kalip == .cagri else { return nil }
        let yer = sefer.turlar.filter { $0.kalip == .cagri }.sorted { $0.sira > $1.sira }
            .lazy.compactMap { SKTrainTurYeri($0.gorunurDurum?["turYeri"]) }.first
        return .some(yer)
    }

    /// Sefer bittiyse seferin sözü; sürüyorsa turun.
    private var rozetMetni: String {
        if sefer.durum != .acik { return sefer.durum.metin }
        return tur?.durum.metin ?? sefer.durum.metin
    }

    private var rozetRengi: Color {
        if sefer.durum != .acik { return sefer.durum.renk }
        return tur?.durum.renk ?? sefer.durum.renk
    }

    /// Tek satır: eylem hatası önce (oyuncunun son dokunuşunun cevabı);
    /// yoksa VOID turun dürüst sebebi. OFFLINE açık turu durdurmaz — tur
    /// sunucuda sürer, yalnız yeni tur açılmaz (plan §3.3 oynanış).
    private var sebepSatiri: String? {
        if let hata { return hata.metin }
        if tur?.durum == .void || sefer.durum == .void {
            return AppLocale.t("sk.train.durum.void", value: "VOID · NO DATA")
        }
        return nil
    }

    private var sebepRengi: Color {
        hata?.kararReddi == true ? .rdlZarar : .rdlSoluk
    }
}

/// Sıradaki tura geri sayım — saat yalnız bu satırda tıkar.
private struct SKTurGeriSayimi: View {
    let bitis: Date
    let doldu: () -> Void
    @State private var bildirildi = false

    var body: some View {
        // Kadans kalan süreden (`CountdownCadence`): uzakken seyrek, sonda saniyelik.
        TimelineView(.countdown(deadline: bitis)) { ctx in
            let kalan = bitis.timeIntervalSince(SKTrainZaman.simdi(ctx.date))
            Text(verbatim: SKM3Bicim.sure(kalan))
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(kalan > 0 ? Color.rdlAmber : Color.rdlSoluk)
                .skTekSatir()
                .onChange(of: kalan <= 0) { _, sifir in
                    guard sifir, !bildirildi else { return }
                    bildirildi = true
                    doldu()
                }
        }
    }
}
