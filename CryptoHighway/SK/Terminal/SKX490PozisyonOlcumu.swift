//
//  SKX490PozisyonOlcumu.swift
//  CryptoHighway · Satoshi's Keyboard · #490 açık pozisyon kartı alt satırları sığma ölçümü (YALNIZ DEBUG)
//
//  ═══ NE · NİYE ═════════════════════════════════════════════════════════════
//  #490 (TF 2017 son tarama 14, 4c6582cf AX1 402 pt): açık pozisyon kartının yan yana satırlarında «Likida… ⓘ»,
//  «Ödenen… ⓘ», «Borçla… ⓘ» (EN «Liquid…», «Costs…», «Borrow…») kesik, «Giriş $61.648,21» küçük punto. Canlı yolda kart
//  yalnız açık pozisyonu olan hesapta görünür; bu kök `-sk_x490_pozisyon_olcum` ile oturumsuz açılır ve GERÇEK
//  bileşenleri (`SKKotasyonCiftleri` + `SKPozisyonKarti.dlSiralari` · `SKClassicPozisyonSatiri`) Terminal'in yatay payı
//  (16 pt) + panel ve kart iç payıyla çizer. Sayılar kanıt karesinin sayıları (giriş $61.648,21 · mark $61.657,12 ·
//  büyüklük $10 · likidasyon $185,15; işaret `SKPerpsKotasyon.isaretle`); ikinci kart aynı pozisyonun trailing hâli.
//  Sonuç erişilebilirlik etiketi `x490.sonuc` «x490|<dil>|<boy>|kesik=n|olcekli=m|tasan=k» (`SKTekSatirOlcumu`, #469
//  yöntemi) + `SK_KARE_DIZIN`e PNG/txt. Kare `simctl io screenshot`, yazı boyu simin `content_size`ı, dil
//  `-app_language`. Ağ yok, yazım yok, hesap yok. Release'te derlenmez.
//

#if DEBUG
import SwiftUI

struct SKX490PozisyonOlcumu: View {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_x490_pozisyon_olcum") }

    static let giris = 61_648.21
    static let mark = 61_657.12

    @State private var sonuc = "x490|olculuyor"

    static func pozisyon(trail: Double?, kural: String = "SK_1") -> SKPozisyonDTO {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let ucretler = SKUcretAnlikDTO(openFeeBps: 10, closeFeeBps: 10, borrowPctPerHour: 0.0012, slippageBps: 1, impactUsdPerBps: 2_500_000)
        return SKPozisyonDTO(id: "x490-" + kural + (trail == nil ? "" : "-trail"), marketId: "BTC", side: "long", mode: "fun",
                             rulesVersion: kural, leverage: 1, marginUsd: 10, collateralUsd: 9.99, sizeUsd: 10, qty: 10 / giris,
                             entryPrice: giris, markAtOpen: giris, openedAt: f.string(from: Date().addingTimeInterval(-60)),
                             tp: nil, sl: nil, trailPct: trail, trailAnchor: trail == nil ? nil : giris,
                             feeSnapshot: ucretler, costsSoFar: SKAcilisMaliyetiDTO(open: 0.01, impact: 0, slipEntry: 0),
                             liqPrice: 185.15, status: "OPEN")
    }

    static func dl(_ p: SKPozisyonDTO) -> some View {
        let c = SKPozisyonKarti.cekirdek(p, capa: nil)
        let m = SKPerpsKotasyon.isaretle(c, fiyat: mark, simdiMs: Date().timeIntervalSince1970 * 1000)
        return SKKotasyonCiftleri(siralar: SKPozisyonKarti.dlSiralari(p, isaret: m, trailFiyati: SKPerpsKotasyon.trailDurusFiyati(c)))
            .padding(RDLOlcu.yogunKartIcBosluk)
            .background(Color.rdlGirdi, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
            .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
    }

    /// Terminal'in pozisyon paneli kabı (`SKPozisyonPaneli`): başlık + kartlar, panel iç payı.
    static var panel: some View {
        VStack(alignment: .leading, spacing: normalize(8)) {
            SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.poz.baslik", value: "OPEN POSITIONS"))
            dl(pozisyon(trail: nil))
            dl(pozisyon(trail: 1))
            SKClassicPozisyonSatiri(pozisyon: pozisyon(trail: nil, kural: "CH_13"))
        }
        .padding(RDLOlcu.yogunKartIcBosluk)
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
        .environment(\.skDurumSarar, true)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                Self.panel
                Text(verbatim: sonuc)
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skSatirSarar()
                    .accessibilityIdentifier("x490.sonuc")
            }
            .padding(.horizontal, normalize(16))
            .padding(.vertical, normalize(16))
        }
        .background(Color.rdlZemin)
        .preferredColorScheme(.dark)
        .task { sonuc = Self.olc() }
    }

    static func olc() -> String {
        let dil = AppLocale.paraDili == .tr ? "tr" : "en"
        let gw: CGFloat = 402 - 2 * normalize(16)
        Normalize.olcumBoyutu = CGSize(width: 402, height: 778)
        defer { Normalize.olcumBoyutu = nil }
        let k = UIApplication.shared.preferredContentSizeCategory
        let boyAd = k == .large ? "L" : k == .accessibilityMedium ? "AX1" : k.rawValue
        SKTekSatirOlcumu.basla()
        let r = ImageRenderer(content: panel
            .fixedSize(horizontal: false, vertical: true)
            .background(Color.rdlZemin)
            .environment(\.colorScheme, .dark))
        r.proposedSize = ProposedViewSize(width: gw, height: nil)
        r.scale = 3
        let resim = r.uiImage
        let kayitlar = SKTekSatirOlcumu.bitir()
        let kesik = kayitlar.filter { $0.olcek < Double(SKMetinSozlesmesi.asgariOlcek) }.count + (resim == nil ? 1 : 0)
        let olcekli = kayitlar.filter { $0.olcek < 1 && $0.olcek >= Double(SKMetinSozlesmesi.asgariOlcek) }.count
        let en = resim?.size.width ?? 0
        let tasan = en > gw + 0.5 ? 1 : 0
        let ayrinti = kayitlar.filter { $0.olcek < 1 }.map(\.ayrinti).sorted().joined(separator: ",")
        let s = ["x490", dil, boyAd, "kesik=\(kesik)", "olcekli=\(olcekli)", "tasan=\(tasan)", "yazi=\(kayitlar.count)",
                 "yuva=\(Int(gw.rounded()))", "en=\(Int(en.rounded()))", "olcekliler=" + ayrinti].joined(separator: "|")
        if let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] {
            if let png = resim?.pngData() {
                try? png.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil)-\(boyAd)-x490-ref402.png"))
            }
            try? s.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil)-\(boyAd)-x490-sonuc.txt"),
                         atomically: true, encoding: .utf8)
        }
        return s
    }
}
#endif
