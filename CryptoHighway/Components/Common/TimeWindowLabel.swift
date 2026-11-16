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
//     hanesi yalnız son 5 dakikada; öncesinde `.ledger` (dakika çözünürlüğü).
//   • Süre dolunca onExpire BİR KEZ; expiredText yoksa görünmez olur.
//  Görsel imza (RDL): hourglass + monospaced-black + tracking + accent
//  (varsayılan brandAmber; brandGold DEĞİL — altın yalnız kazanılana).
//

import SwiftUI

enum TimeWindow {
    /// Metin formatları — mevcut yüzeylerin birebir çıktıları.
    enum Format {
        case ledger   // "2d 6h" / "2h 11m"   (takvim/başlık — dakika çözünürlüğü)
        case hms      // "47h 59m 59s"        (kapanış penceresi)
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
        // KARAR 58 (d): EN `1h 05m 09s` · TR `1 sa 05 dk 09 sn`
        return SureBirimi.saat(s / 3600) + " " + SureBirimi.dakika(String(format: "%02d", (s % 3600) / 60))
            + " " + SureBirimi.saniye(String(format: "%02d", s % 60))
    }

    static func clock(_ secs: Int) -> String {
        let s = max(0, secs)
        return String(format: "%02d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60)
    }
}

/// Gövdenin dışında: `enum TimeWindow` nöbet sınavlarına tek başına kesilir
/// (Foundation); bu işlev kadans takvimini (`CountdownCadence`) okur.
extension TimeWindow {
    /// CANLI geri sayım metni — kadansın çözünürlüğünde (X341). Takvim
    /// saniyelikken (`CountdownCadence.saniyeBasilir`, kalan ≤ 5 dk) yüzeyin kendi
    /// saniyeli biçimi (`yakin`); öncesinde dakika çözünürlüklü `.ledger` — uzak
    /// pencerenin uygulamadaki var olan biçimi (HighwayPass «SEASON ENDS IN»,
    /// LiveEvent «Ends in», OrderHub «CLOSES IN»). 10 ya da 60 sn'de bir tazelenen
    /// ekranda saniye hanesi basılmaz; basılan her hane canlıdır.
    static func sayac(_ secs: Int, yakin: Format = .clock) -> String {
        CountdownCadence.saniyeBasilir(kalan: TimeInterval(max(0, secs))) ? text(secs, format: yakin) : ledger(secs)
    }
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
        TimelineView(.countdown(secondsLeft: remaining(Date()).map { TimeInterval($0) })) { ctx in
            if let secs = remaining(ctx.date) {
                if secs > 0 {
                    row(text: composed(TimeWindow.sayac(secs, yakin: format)))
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
                .tracking(fontSize <= 9 ? 0.5 : 1)
        }
        .foregroundStyle(accent)
    }
}

