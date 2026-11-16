//
//  TimeWindowLabel.swift
//  CryptoHighway
//
//  Kanonik "kalan süre" dili — DÜRÜST chase-window (uydurma sayaç YOK).
//  Kaynak: oyunun GERÇEK sınırlı pencereleri (Daily reset, Convergence haftası,
//  sezon kapanışı, live event, server-yazımlı offer endsAt). Kurallar:
//   • Süre yalnız server verisinden türer (ISO endsAt / serverOffset closure).
//   • Kalıcı içeriğe sayaç KONMAZ; ≤48h canlı tik, uzak pencere statik metin.
//   • TimelineView LEAF — yalnız bu satır tiklar (FounderCountdownLabel
//     P7 dersi: kart gövdeleri statik). repeatForever YOK.
//   • Tik KADANSI kalan süreden türer (CountdownCadence, PK-teknik-21):
//     >1sa dakikalık · 5dk–1sa 10sn · son 5dk saniyelik. Sabit 1Hz değil.
//   • METİN kadansın çözünürlüğünü basar (X341, `TimeWindow.sayac`): saniye
//     hanesi yalnız son 5 dakikada; öncesinde `TimeWindow.uzak` (dakika
//     çözünürlüğü; biçimin tek yeri, X347).
//   • VoiceOver görünen kısaltmayı değil `TimeWindow.sesli`yi okur (X347).
//   • Süre dolunca onExpire BİR KEZ; expiredText yoksa görünmez olur.
//  Görsel imza (RDL): hourglass + monospaced-black + tracking + accent
//  (varsayılan brandAmber; brandGold DEĞİL — altın yalnız kazanılana).
//

import SwiftUI

enum TimeWindow {
    /// Metin formatları — mevcut yüzeylerin birebir çıktıları.
    enum Format {
        case ledger   // "2d 6h" / "2h 11m"   (takvim/başlık — dakika çözünürlüğü)
        case hms      // "4m 59s" / "59s"     (kapanış penceresi; sıfır öncü birim basılmaz)
        case clock    // "71:59:59"           (pill'ler; saat 24'ü aşabilir)
    }

    /// Canlı-tik eşiği: yalnız GERÇEKTEN yaklaşan pencere saniyelik tiklar
    /// (RailOfferCountdownLabel.visibleWindow + isFinalWindow + convergence
    /// closing-window'un ortak 48h disiplini — tek kaynak).
    static let liveThreshold = 48 * 3600

    /// Paylaşılan ISO-8601 parser'lar — 6 yerel kopyanın tek hali. Formatter
    /// thread-safe; eski kopyalar her çağrıda (bazıları her SANİYE) 2 adet
    /// ISO8601DateFormatter alloc ediyordu, o da biter.
    static let isoFractional: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()
    static let isoPlain = ISO8601DateFormatter()

    static func parse(_ iso: String) -> Date? {
        isoFractional.date(from: iso) ?? isoPlain.date(from: iso)
    }

    /// Server tarihinden kalan saniye. `offset` = serverNow − deviceNow
    /// (VM'lerdeki serverOffset deseni); verilmezse cihaz saati (mevcut
    /// statik metinlerle birebir aynı davranış — sıfır regresyon).
    static func secondsRemaining(iso: String, now: Date = Date(), offset: TimeInterval = 0) -> Int? {
        guard let end = parse(iso) else { return nil }
        return Int(end.timeIntervalSince(now.addingTimeInterval(offset)))
    }

    static func text(_ secs: Int, format: Format) -> String {
        switch format {
        case .ledger: return ledger(secs)
        case .hms:    return hms(secs)
        case .clock:  return clock(secs)
        }
    }

    static func ledger(_ secs: Int) -> String {
        let s = max(0, secs)
        let days = s / 86400
        let hours = (s % 86400) / 3600
        // KARAR 58 (d): EN `2d 4h` · TR `2 gün 4 sa`
        if days > 0 { return SureBirimi.gun(days) + " " + SureBirimi.saat(hours) }
        let mins = (s % 3600) / 60
        return SureBirimi.saat(hours) + " " + SureBirimi.dakika(mins)
    }

    static func hms(_ secs: Int) -> String {
        let s = max(0, secs)
        // KARAR 58 (d): EN `1h 05m 09s` · TR `1 sa 05 dk 09 sn`. Onay 291: sıfır öncü birim düşer; öncü birim
        // dolgusuz, ardındakiler iki haneli — «4 dk 59 sn» · «4m 59s», 1 dakikanın altında «59 sn» · «59s».
        if s < 60 { return SureBirimi.saniye(s) }
        let sn = SureBirimi.saniye(String(format: "%02d", s % 60))
        if s < 3600 { return SureBirimi.dakika(s / 60) + " " + sn }
        return SureBirimi.saat(s / 3600) + " " + SureBirimi.dakika(String(format: "%02d", (s % 3600) / 60)) + " " + sn
    }

    static func clock(_ secs: Int) -> String {
        let s = max(0, secs)
        return String(format: "%02d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60)
    }
}

/// Gövdenin dışında: `enum TimeWindow` nöbet sınavlarına tek başına kesilir
/// (Foundation); bu işlevler kadans takvimini (`CountdownCadence`) okur.
extension TimeWindow {
    /// UZAK geri sayım biçimi — TEK YER (X347). Takvim saniyelik DEĞİLKEN (kalan
    /// > 5 dk) her canlı geri sayım bunu basar: uygulamanın var olan uzak pencere
    /// kalıbı `.ledger` («7 sa 3 dk» · «7h 3m»); 1 saatin altında yalnız dakika («14 dk» · «14m», `SureBirimi.dakika`;
    /// Onay 291 B — «0 sa» öneki basılmaz, aşağı kırpar: durağan satırın son 59 saniyesi «0 dk»).
    /// Biçim kararı değişirse YALNIZ bu satır değişir; yüzeyler dokunulmaz. Durağan (takvimsiz) uzak pencere
    /// satırları da (sezon / etkinlik / haftalık kapanış) bunu okur: canlı sayaçla aynı rol, aynı biçim.
    static func uzak(_ secs: Int) -> String { secs < 3_600 ? SureBirimi.dakika(max(0, secs) / 60) : ledger(secs) }

    /// TEK KAPI (X341 · X347) — canlı geri sayım metni kadansın çözünürlüğünde.
    /// Takvim saniyelikken (`CountdownCadence.saniyeBasilir`, kalan ≤ 5 dk)
    /// yüzeyin kendi saniyeli metni (`yakin`); öncesinde `uzak`. 10 ya da 60 sn'de
    /// bir tazelenen ekranda saniye hanesi basılmaz; basılan her hane canlıdır.
    static func sayac(_ secs: Int, yakin: (Int) -> String) -> String {
        CountdownCadence.saniyeBasilir(kalan: TimeInterval(max(0, secs))) ? yakin(secs) : uzak(secs)
    }

    /// Aynı kapı, yakın biçim `TimeWindow.Format`tan (SS:DD:SS · «sa dk sn»).
    static func sayac(_ secs: Int, yakin: Format = .clock) -> String {
        sayac(secs) { text($0, format: yakin) }
    }

    /// VOICEOVER metni (X347) — görünen sayaçla AYNI çözünürlükte, kısaltmasız:
    /// «7 sa 3 dk» → «7 saat 3 dakika» · «7h 3m» → «7 hours, 3 minutes»; son 5
    /// dakikada dakika + saniye. Söz tablosuna anahtar eklenmez: birim adlarını
    /// sistem biçimleyicisi (`DateComponentsFormatter`, uygulama dilinde) verir.
    /// `duragan`: takvimsiz, yalnız `.ledger` basan uzak pencere satırları (sezon / etkinlik
    /// / haftalık kapanış) — görünen metin son 5 dakikada da dakika çözünürlüklüdür.
    static func sesli(_ secs: Int, duragan: Bool = false) -> String {
        let s = max(0, secs)
        let dil = AppLocale.paraDili == .tr ? "tr" : "en"
        if !duragan, CountdownCadence.saniyeBasilir(kalan: TimeInterval(s)) {
            return sesliBicim[dil + "-yakin"]?.string(from: TimeInterval(s)) ?? uzak(s)
        }
        // Görünen metin aşağı kırpar (dakika / saat); söylenen de aynı sayıyı söyler.
        let gun = s >= 86_400
        let birim = gun ? 3_600 : 60
        return sesliBicim[dil + (gun ? "-gun" : "-saat")]?.string(from: TimeInterval(s / birim * birim)) ?? uzak(s)
    }

    /// Altı biçimleyici (dil × yakın / saat / gün) BİR KEZ kurulur: `sesli` her
    /// tikte gövdeden çağrılır, tik başına biçimleyici kurulmaz.
    private static let sesliBicim: [String: DateComponentsFormatter] = {
        var tablo: [String: DateComponentsFormatter] = [:]
        for dil in ["tr", "en"] {
            let kipler: [(String, NSCalendar.Unit)] = [("-yakin", [.minute, .second]), ("-saat", [.hour, .minute]), ("-gun", [.day, .hour])]
            for (kip, birimler) in kipler {
                let f = DateComponentsFormatter()
                var takvim = Calendar(identifier: .gregorian)
                takvim.locale = Locale(identifier: dil)
                f.calendar = takvim
                f.unitsStyle = .full
                f.zeroFormattingBehavior = .dropAll
                f.allowedUnits = birimler
                tablo[dil + kip] = f
            }
        }
        return tablo
    }()
}

/// Kanonik canlı kalan-süre satırı (1Hz leaf). Parent yalnız GERÇEK pencere
/// varken mount eder (isFinalWindow / endsAt≠nil disiplini) — bu view sahte
/// aciliyet üretemez çünkü kendi verisi yoktur; `remaining` closure'ı her
/// tikte server-türevi saniyeyi döner (serverOffset çağıranda yaşar).
struct TimeWindowLabel: View {
    let remaining: (Date) -> Int?
    var format: TimeWindow.Format = .hms
    var prefix: String? = nil          // "SEASON CLOSING ·" / "ENDS IN"
    var suffix: String? = nil          // "LEFT"
    var expiredText: String? = nil     // nil → dolunca görünmez (parent gizler)
    var accent: Color = .brandAmber
    var fontSize: CGFloat = 10
    var showGlyph: Bool = true
    var onExpire: (() -> Void)? = nil

    @State private var fired = false

    var body: some View {
        // KADANS (PK-teknik-21) — PAYLAŞILAN bileşen, o yüzden kural burada
        // en dikkatli: gösterilen metin HÂLÂ her tikte `remaining(ctx.date)`
        // ile taze türetilir; değişen yalnız TİKİN NE ZAMAN geldiğidir.
        // Kadans için kalan süre gövde değerlendirmesinde BİR KEZ okunur
        // (`remaining` closure'ı çağıranın state'ini kapatır → state değişince
        // gövde zaten yeniden koşar, takvim de tazelenir). Alt eşik korunur:
        // son 5 dakikada saniyelik, yani son saniyeler ATLAMAZ ve `onExpire`
        // en fazla 1 sn'de ateşlenir.
        SKSayacTakvimi(.countdown(secondsLeft: remaining(Date()).map { TimeInterval($0) })) { ctx in
            if let secs = remaining(ctx.date) {
                if secs > 0 {
                    row(text: composed(TimeWindow.sayac(secs, yakin: format)))
                        // X347: VoiceOver kısaltmayı («2 sa 11 dk») değil süreyi okur; kum saati süs.
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(composed(TimeWindow.sesli(secs)))
                } else {
                    Group {
                        if let expiredText {
                            row(text: expiredText)
                        } else {
                            Color.clear.frame(width: 0, height: 0)
                        }
                    }
                    .onAppear {
                        guard !fired else { return }
                        fired = true
                        onExpire?()
                    }
                }
            }
        }
    }

    private func composed(_ core: String) -> String {
        [prefix, core, suffix].compactMap { $0 }.joined(separator: " ")
    }

    private func row(text: String) -> some View {
        HStack(spacing: normalizeWidth(4)) {
            if showGlyph {
                Image(systemName: "hourglass")
                    .font(.system(size: normalize(max(8, fontSize - 1)), weight: .bold))
            }
            Text(text)
                .font(.system(size: normalize(fontSize), weight: .black, design: .monospaced))
                .skHarfAraligi(fontSize <= 9 ? 0.5 : 1)   // `.tracking` ile aynı çizim; tek satır ölçeri görür (X25)
                .skTekSatir()   // X347: sayaç satırı kırılmaz (tek satır sözleşmesi)
        }
        .foregroundStyle(accent)
    }
}

