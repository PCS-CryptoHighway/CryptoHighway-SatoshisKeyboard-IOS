//
//  SKP05Parcalari.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P05 görsel çekirdeği (R3 I4 · Brif 546)
//
//  ═══ NE (R3-PLAN §1 5.1–5.4 · 5.6 · 5.7 · 5.9 · kararlar (d), (g) = KARAR 146) ═══
//  `SKKalipTpSlTur` P05 kipinin parçaları; P01 kipi bu dosyayı çağırmaz (547).
//   · Ölçerler (5.1, pilot P05-T030:16-23 · :548-552): üç sembol, `SKOlcekCubugu`.
//     Oran SUNUCUNUN (`SeferDto.p05Olcer.oran` = hareketAtr ÷ TH); çubuk pilotun
//     ölçeğinde (oran ÷ 1,5; eşik işareti %66,7), eşikte amber. Değer son KAPANMIŞ
//     15m mumun (Server 542 K2) → «LAST CLOSE» etiketi, canlı animasyon yok.
//     `p05Olcer` null = OFFLINE (bir sembolün tiki bayatsa hepsi null).
//   · Hareket izi (5.4, :27-37 · :516-527): START amber · FLAG soluk · NOW veri
//     3 pt · dolgu veri %45. Noktalar sunucunun fiyatları (`gorunurDurum.iz` +
//     `canli.fiyat`); yatay konum o fiyatların başlangıca uzaklığının DOĞRUSAL
//     yerleşimidir (pilotun ölçeği, ×1,12 pay) — ekrana sayı olarak çıkmaz.
//     Etiketteki ATR katları yalnız sunucunun sayısı (`simdiGirersen.stopIsaretteAtr`
//     · `stopATR`); yoksa etiket sayısız.
//   · K4 statik iz (5.9, :637-644): kapanan turun `sonuc.pct` / `flagPct`
//     (sunucunun yüzdesi) → START · FLAG · YOU n% · PEAK.
//   · Tur tekrarı (5.7, :500-510 · :636 · :656): 140 pt, `GET /market/klines
//     ?interval=IV&startTime=<originT mumu − 4 mum>` → çıkışa kadar mum + START /
//     IN / TP / PASS çizgileri + işaret ve karar dikeyleri + çıkış noktası
//     (veri / zarar). Yığında tek WKWebView (M3-MIMARI §6) → native `Canvas`
//     (`SKMumGrafigi` emsali). 503 KLINES_OFFLINE / boş dizi = «henüz mum yok»
//     (Server 541 K5: startTime son mumun ötesindeyse Binance `[]`), OFFLINE değil.
//   · Rozet (5.2, :535-541) ve kilitli tuş metinleri (5.6, :558-573) saf tabloda.
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · KARAR 146) ═══════════════════════════════
//  Fiyat, ATR katı, yüzde, oran — hepsi sunucunun. Burada yalnız ÖLÇEK (sunucu
//  oranını çubuğa, fiyatı yatay konuma yerleştirmek) ve zaman çevirisi var.
//
//  ═══ SES ══════════════════════════════════════════════════════════════════
//  Bu parçalar ses çalmaz: tur sesleri oynatıcının geçiş sesidir (`SKDersOynatici`
//  · plan §3.3). Ölçer/iz değişimi ses değildir (pilotta yok).
//

import SwiftUI

// MARK: - Saf sunum (swiftc fikstürü: `sk_p05_sunum_546_guard`)

// P05-SAF:BAS
// ⚠ Bu blok (BAS…SON) YALNIZ Foundation kullanır: nöbet onu kesip `swiftc` ile
// derler ve davranışı fikstüre karşı koşar. SwiftUI türü girmez.
enum SKP05Sunum {
    /// Renk rolü (görünüm `Color`a çevirir).
    enum Rol: String, Equatable { case veri, amber, soluk, zarar, metin }

    /// Sunucunun tur fazı (`TpSlGorunurDurum.faz`); `nil` = süren tur yok (bekleme).
    enum Faz: String, Equatable { case isaret, pozisyon, birak }

    static func faz(_ ham: String?) -> Faz? { ham.flatMap(Faz.init(rawValue:)) }

    // MARK: Ölçer (5.1)

    /// Pilot `w = r / (TH × 1,5)`: sunucunun `oran`ı (= hareketAtr ÷ TH) çubuğun 1,5 katlık ölçeğine.
    static let olcerTavani = 1.5

    /// Eşik işareti: oran 1 (= TH) → %66,7 (pilot `tm = 100 / 1,5`).
    static var esikIsareti: Double { 1 / olcerTavani }

    struct Olcer: Equatable {
        let sembol: String
        /// 0…1 çubuk dolgusu; `nil` = OFFLINE (boş çubuk, «—»).
        let dolgu: Double?
        let rol: Rol
        /// Değer yazısı: sunucunun `hareketAtr`ı (pilot `f1(r)`); `nil` = «—».
        let hareketAtr: Double?
        /// İşaretin seçeceği sembol: satır metin renginde (pilot `.olcer.ust`).
        let ust: Bool
    }

    /// Ölçer satırları: dersin `SYMS` sırasıyla; `satirlar` null (OFFLINE) ya da sembol yoksa boş satır.
    static func olcerler(semboller: [String], satirlar: [(sembol: String, hareketAtr: Double, oran: Double, esikteMi: Bool, ust: Bool)]?) -> [Olcer] {
        semboller.map { s in
            guard let r = satirlar?.first(where: { $0.sembol == s }), r.oran.isFinite, r.hareketAtr.isFinite else {
                return Olcer(sembol: s, dolgu: nil, rol: .veri, hareketAtr: nil, ust: false)
            }
            return Olcer(sembol: s, dolgu: min(1, max(0, r.oran / olcerTavani)),
                         rol: r.esikteMi ? .amber : .veri, hareketAtr: r.hareketAtr, ust: r.ust)
        }
    }

    // MARK: Rozet (5.2)

    enum Rozet: Equatable {
        case yok
        case cevrimdisi
        case sakin
        case hareket(long: Bool, sembol: String)
        case islemde
        case birakildi

        var rol: Rol {
            switch self {
            case .cevrimdisi, .hareket: return .amber
            case .islemde: return .veri
            case .yok, .sakin, .birakildi: return .soluk
            }
        }
    }

    /// OFFLINE: beklemede sunucunun ölçeri null · süren turda turun canlı hâli null (taze fiyat yok).
    static func cevrimdisi(faz: Faz?, olcerVar: Bool, canliVar: Bool) -> Bool {
        faz == nil ? !olcerVar : !canliVar
    }

    /// Pilot `renderF2` rozeti: OFFLINE önce; tur yok → CALM; işaret → MOVE ▲ SEMBOL; pozisyon → IN TRADE; bırakış → LET GO.
    static func rozet(seferAcik: Bool, faz: Faz?, cevrimdisi: Bool, long: Bool, sembol: String) -> Rozet {
        guard seferAcik else { return .yok }
        if cevrimdisi { return .cevrimdisi }
        switch faz {
        case nil: return .sakin
        case .isaret?: return .hareket(long: long, sembol: sembol)
        case .pozisyon?: return .islemde
        case .birak?: return .birakildi
        }
    }

    // MARK: Kilitli tuş (5.6)

    enum Tus: Equatable {
        /// İşaret penceresi: GİR / BIRAK tuşları (kilit yok).
        case karar
        case cevrimdisi
        case hareketBekleniyor
        /// Pozisyon: «ENDS IN h:mm:ss» (sunucunun `bitisMs`i).
        case bitis(Double?)
        /// Bırakış: «REPLAY IN h:mm:ss» (aynı `bitisMs`; tekrar tur bitince).
        case geriGosterim(Double?)
    }

    /// Pilot `kilitHTML` + `renderF2` tuşu: OFFLINE her fazda kilit (pilot «OFFLINE · PAUSED»).
    static func tus(seferAcik: Bool, faz: Faz?, cevrimdisi: Bool, bitisMs: Double?) -> Tus? {
        guard seferAcik else { return nil }
        if cevrimdisi { return .cevrimdisi }
        switch faz {
        case nil: return .hareketBekleniyor
        case .isaret?: return .karar
        case .pozisyon?: return .bitis(bitisMs)
        case .birak?: return .geriGosterim(bitisMs)
        }
    }

    // MARK: Hareket izi (5.4 · 5.9)

    enum IzTuru: String, Equatable { case bas, isaret, simdi, sen, zirve }

    enum IzEtiketi: Equatable {
        case yok
        /// Sunucunun ATR katı.
        case atr(Double)
        /// Sunucunun yüzdesi (K4 «YOU 45%»).
        case yuzde(Double)
    }

    struct IzIsareti: Equatable {
        let tur: IzTuru
        /// 0…1 yatay konum.
        let konum: Double
        let etiket: IzEtiketi

        var rol: Rol {
            switch tur {
            case .bas: return .amber
            case .isaret: return .soluk
            case .simdi, .sen: return .veri
            case .zirve: return .veri
            }
        }
    }

    struct Iz: Equatable {
        /// Dolgu (veri %45) genişliği 0…1; `nil` = fiyat yok (OFFLINE), dolgu çizilmez.
        let dolgu: Double?
        let isaretler: [IzIsareti]
    }

    /// Pilot `izHTML` sağ payı (`top × 1,12`).
    static let izPayi = 1.12

    /// Canlı iz: START (0) · FLAG · karar varsa YOU, yoksa NOW. Konum = başlangıca uzaklık ÷ en uzak × 1,12.
    /// Ölçek hareketin TEPESİNE çivili (pilot `bestSoFar`; denetim 546 D1): sunucunun `enIyiP`si varsa o, yoksa
    /// şimdiki fiyat (eski sunucu). Böylece fiyat geri çekilince NOW sola kayar, FLAG yerinde kalır.
    static func canliIz(long: Bool, origin: Double, flagP: Double, simdi: Double?, decP: Double?, enIyiP: Double? = nil,
                        isaretteAtr: Double?, simdiAtr: Double?) -> Iz? {
        let y: Double = long ? 1 : -1
        let fl = y * (flagP - origin)
        let now = simdi.map { y * ($0 - origin) }
        let dec = decP.map { y * ($0 - origin) }
        let tepe = enIyiP.map { y * ($0 - origin) }
        let ust = max(fl, tepe ?? now ?? 0, now ?? 0, dec ?? 0) * izPayi
        guard ust.isFinite, ust > 0 else { return nil }
        func x(_ v: Double) -> Double { min(1, max(0, v / ust)) }
        var i = [IzIsareti(tur: .bas, konum: 0, etiket: .yok),
                 IzIsareti(tur: .isaret, konum: x(fl), etiket: isaretteAtr.map(IzEtiketi.atr) ?? .yok)]
        if let dec {
            i.append(IzIsareti(tur: .sen, konum: x(dec), etiket: .yok))
        } else if let now {
            i.append(IzIsareti(tur: .simdi, konum: x(now), etiket: simdiAtr.map(IzEtiketi.atr) ?? .yok))
        }
        return Iz(dolgu: now.map(x), isaretler: i)
    }

    /// K4 statik iz: sunucunun `pct` (hareketteki yer) · `flagPct`; zirve %100. `pct` yoksa iz yok.
    static func statikIz(pct: Double?, flagPct: Double?) -> Iz? {
        guard let pct, pct.isFinite else { return nil }
        let p = min(100, max(0, pct))
        var i = [IzIsareti(tur: .bas, konum: 0, etiket: .yok)]
        if let f = flagPct, f.isFinite { i.append(IzIsareti(tur: .isaret, konum: min(1, max(0, f / 100)), etiket: .yok)) }
        i.append(IzIsareti(tur: .sen, konum: p / 100, etiket: .yuzde(p)))
        i.append(IzIsareti(tur: .zirve, konum: 1, etiket: .yok))
        return Iz(dolgu: p / 100, isaretler: i)
    }

    // MARK: Tur tekrarı (5.7)

    /// Pilot: hareketin başından 4 mum önce.
    static let replayOnMum = 4.0
    /// Server `/market/klines` limit tavanı (`KLINE_LIMIT_UST`).
    static let klineTavani = 1000

    struct ReplayIstegi: Equatable {
        let baslangicMs: Int
        let limit: Int
    }

    /// startTime = başlangıç mumunun açılışı − 4 mum; son KAPANMIŞ mumun açılışıyla sınırlı (Server 541 K5:
    /// ötesi Binance `[]` → 503). limit = başlangıçtan çıkışı içeren muma kadar.
    static func replayIstegi(originT: Double, exitT: Double, aralikMs: Double, simdiMs: Double) -> ReplayIstegi? {
        guard aralikMs > 0, originT.isFinite, exitT.isFinite, simdiMs.isFinite, exitT >= originT else { return nil }
        let bas = (originT / aralikMs).rounded(.down) * aralikMs - replayOnMum * aralikMs
        let sonKapanmis = (simdiMs / aralikMs).rounded(.down) * aralikMs - aralikMs
        let s = max(0, min(bas, sonKapanmis))
        let n = Int(((exitT - s) / aralikMs).rounded(.down)) + 1
        return ReplayIstegi(baslangicMs: Int(s), limit: min(klineTavani, max(1, n)))
    }

    /// Çıkıştan sonra açılan mum tekrarda yok (pilot «kapanışa kadar»).
    static func replayMumu(acilisMs: Double, exitT: Double) -> Bool { acilisMs <= exitT }

    enum ReplayNotu: Equatable { case mumYok, sinirli, istekReddi, ulasilamadi }

    /// 503 (KLINES_OFFLINE) ya da boş dizi: «henüz mum yok». 429: çok istek (`sinirli`). Öteki 4xx: sunucu isteği kabul etmedi
    /// (`istekReddi`, dürüst satır — `SKTerminalHatasi` ile aynı sınıflar). 5xx · ağ: ulaşılamadı.
    static func replayNotu(bos: Bool, durum: Int?) -> ReplayNotu? {
        if let durum {
            if durum == 503 { return .mumYok }
            if durum == 429 { return .sinirli }
            return (400...499).contains(durum) ? .istekReddi : .ulasilamadi
        }
        return bos ? .mumYok : nil
    }


    enum ReplayBasligi: String, Equatable { case bas, giris, tp, birak }

    struct ReplayCizgisi: Equatable {
        let baslik: ReplayBasligi
        let fiyat: Double
        let rol: Rol
        /// 0 düz · 1 kesik · 2 noktalı (Train rol tablosu: ENTRY düz veri · TP kesik amber · BIRAK noktalı soluk).
        let stil: Int
    }

    /// START her modda (soluk kesik: amber kesik TP'nin rolü) · enter → IN + TP · pass → PASS.
    static func replayCizgileri(mode: String, origin: Double, decP: Double?, tp: Double?) -> [ReplayCizgisi] {
        var c = [ReplayCizgisi(baslik: .bas, fiyat: origin, rol: .soluk, stil: 1)]
        if mode == "enter" {
            if let decP { c.append(ReplayCizgisi(baslik: .giris, fiyat: decP, rol: .veri, stil: 0)) }
            if let tp { c.append(ReplayCizgisi(baslik: .tp, fiyat: tp, rol: .amber, stil: 1)) }
        } else if mode == "pass", let decP {
            c.append(ReplayCizgisi(baslik: .birak, fiyat: decP, rol: .soluk, stil: 2))
        }
        return c
    }

    /// Çıkış noktası (X198 rol kuralı: renk BASILAN net'ten): `netYon` = defterin bastığı net'in yönü
    /// (`SKSanalDolar.yon`, sente yuvarlanmış; çağıran verir — saf blok Foundation dışı biçimleyici taşımaz).
    /// Girildi: yön −1 → zarar · 0 («$0.00») → soluk · +1 → veri (SK'de kâr cyan). Bırakıldı/kaçtı ya da net yok → veri.
    static func cikisRolu(mode: String, netYon: Int?) -> Rol {
        guard mode == "enter", let netYon else { return .veri }
        return netYon < 0 ? .zarar : (netYon == 0 ? .soluk : .veri)
    }

    /// Pilot `xAt`: zamanın mum birimindeki yeri (0…n). Mum yoksa `nil`; ilk mumdan önce 0, sondan sonra n.
    static func mumKonumu(_ t: Double, acilislarMs: [Double], aralikMs: Double) -> Double? {
        guard !acilislarMs.isEmpty, aralikMs > 0 else { return nil }
        if let i = acilislarMs.firstIndex(where: { t >= $0 && t < $0 + aralikMs }) {
            return Double(i) + (t - acilislarMs[i]) / aralikMs
        }
        return t < acilislarMs[0] ? 0 : Double(acilislarMs.count)
    }
}
// P05-SAF:SON

extension SKP05Sunum.ReplayNotu {
    /// Tekrar notunun satırı: terminal hata sınıfının anahtarı (tek kaynak; 4xx dilimi `sk_4xx_satiri`). Saf blok dışında
    /// (`SKTerminalHatasi` SwiftUI katmanının).
    var metinAnahtari: String {
        switch self {
        case .mumYok: return "sk.m3.piyasa.grafik.bos"
        case .sinirli: return SKTerminalHatasi.sinirli.metinAnahtari
        case .istekReddi: return SKTerminalHatasi.istekReddi.metinAnahtari
        case .ulasilamadi: return SKTerminalHatasi.ulasilamadi.metinAnahtari
        }
    }
}

// MARK: - Renk

extension SKP05Sunum.Rol {
    var renk: Color {
        switch self {
        case .veri: return .rdlVeri
        case .amber: return .rdlAmber
        case .soluk: return .rdlSoluk
        case .zarar: return .rdlZarar
        case .metin: return .rdlMetin
        }
    }
}

// MARK: - Dikey zaman çizgileri (5.3)

extension SKTrainDikeyi {
    /// Sunucunun `iz`inden: işaret anı amber · karar anı veri + karar fiyatı noktası (pilot P05-T030:493-494).
    static func p05(_ iz: SKTrainTpSlGorunurDurumu.Iz?, aralikSn: Double?) -> [SKTrainDikeyi] {
        guard let iz, let sn = aralikSn else { return [] }
        var d = [SKTrainDikeyi(id: "p05.isaret", zamanSn: iz.flagT / 1000, aralikSn: sn, rol: .amber)]
        if let decT = iz.decT {
            d.append(SKTrainDikeyi(id: "p05.karar", zamanSn: decT / 1000, aralikSn: sn, rol: .veri, noktaFiyati: iz.decP))
        }
        return d
    }
}

// MARK: - Rozet · tuş metni

extension SKP05Sunum.Rozet {
    var gorunum: SKRozet? {
        let m: String
        switch self {
        case .yok: return nil
        case .cevrimdisi: m = AppLocale.t("sk.rozet.cevrimdisi", value: "OFFLINE")
        case .sakin: m = AppLocale.t("sk.train.p05.rozet.sakin", value: "CALM")
        case .hareket(let long, let s):
            m = AppLocale.t("sk.train.p05.rozet.hareket", value: "MOVE") + " " + (long ? "▲" : "▼") + " "
                + SKTerminalBeslemeSaati.temizle(s)
        case .islemde: m = AppLocale.t("sk.train.p05.rozet.islemde", value: "IN TRADE")
        case .birakildi: m = AppLocale.t("sk.train.p05.rozet.birakildi", value: "LET GO")
        }
        return SKRozet(metin: m, renk: rol.renk, nokta: self == .cevrimdisi || { if case .hareket = self { return true }; return false }())
    }
}

/// Pilot `<button class="tus" disabled>`: kilitli tuş, metin hâli (5.6). Geri sayım sunucunun anından.
struct SKP05KilitliTus: View {
    let tus: SKP05Sunum.Tus

    var body: some View {
        switch tus {
        case .karar:
            EmptyView()
        case .cevrimdisi:
            kilit(AppLocale.t("sk.train.p05.tus.offline", value: "OFFLINE · PAUSED"))
        case .hareketBekleniyor:
            kilit(AppLocale.t("sk.train.p05.tus.bekleniyor", value: "WAITING FOR A MOVE"))
        case .bitis(let ms):
            sayacli(ms, anahtar: "sk.train.p05.tus.bitis")
        case .geriGosterim(let ms):
            sayacli(ms, anahtar: "sk.train.p05.tus.geriGosterim")
        }
    }

    @ViewBuilder
    private func sayacli(_ ms: Double?, anahtar: String) -> some View {
        if let ms {
            let bitis = Date(timeIntervalSince1970: ms / 1000)
            SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in
                let renk = SKTrainRolSunum.geriSayimRengi(kalan: bitis.timeIntervalSince(an.date))
                kilit(AppLocale.t(anahtar, SKM3Bicim.kalan(bitis, simdi: an.date)), renk: renk)
                    .monospacedDigit()   // X347b: tuş etiketindeki sayaç rakamı sabit genişlik
                    .foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: bitis.timeIntervalSince(an.date)))
                    .accessibilityLabel(AppLocale.t(anahtar, SKM3Bicim.kalanSesli(bitis, simdi: an.date)))   // X347: VoiceOver kısaltmasız süre
            }
        } else {
            kilit(AppLocale.t(anahtar, "—"))
        }
    }

    private func kilit(_ metin: String, renk: Color = .rdlSoluk) -> some View {
        SKAksiyonTusu(etiket: metin, renk: renk, bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44),
                      acik: false, basisHaptigi: false) {}
    }
}

// MARK: - Ölçerler (5.1)

struct SKP05Olcerleri: View {
    let olcerler: [SKP05Sunum.Olcer]
    /// Dersin `IV`'si (başlık «MOST MOVING · 15m»).
    let aralik: String?

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(AppLocale.t("sk.train.p05.enHareketli", aralik.map(SKTrainZaman.aralik) ?? "—"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                Spacer(minLength: 0)
                // Server 542 K2: son KAPANMIŞ mum (sunucunun işaretiyle birebir) — canlıymış gibi değil.
                Text(AppLocale.t("sk.train.p05.sonKapanis", value: "LAST CLOSE"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
            ForEach(olcerler, id: \.sembol) { o in
                HStack(spacing: normalizeWidth(8)) {
                    Text(verbatim: SKTerminalBeslemeSaati.temizle(o.sembol))
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(o.ust ? Color.rdlMetin : Color.rdlSoluk)
                        .frame(width: normalizeWidth(34), alignment: .leading)
                        .skTekSatir()
                    // Denetim 546 K2 · Server 542 K2: değer son KAPANMIŞ mumun; canlıymış gibi geçiş yok.
                    SKOlcekCubugu(oran: o.dolgu, rol: o.rol == .amber ? .amber : .veri, boyut: .orta,
                                  esik: SKP05Sunum.esikIsareti, gecis: nil)
                    Text(verbatim: o.hareketAtr.map { SKSayi.carpan($0, dil: AppLocale.paraDili, hane: 1...1) } ?? "—")
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .foregroundStyle(o.ust ? Color.rdlMetin : Color.rdlSoluk)
                        .frame(width: normalizeWidth(48), alignment: .trailing)
                        .skTekSatir()
                }
            }
        }
    }
}

// MARK: - Hareket izi (5.4 · 5.9)

struct SKP05Izi: View {
    let iz: SKP05Sunum.Iz

    /// Pilot `.iz` 46 px · hat 18 px'te 4 px · işaret 12 px'te 16 px.
    private static let yukseklik: CGFloat = 46

    var body: some View {
        GeometryReader { g in
            let w = g.size.width
            ZStack(alignment: .topLeading) {
                Capsule()
                    .fill(Color.rdlCizgi.opacity(0.4))
                    .overlay(Capsule().stroke(Color.rdlCizgi, lineWidth: 1))
                    .frame(width: w, height: 4)
                    .offset(y: 18)
                if let d = iz.dolgu {
                    Capsule()
                        .fill(Color.rdlVeri.opacity(0.45))
                        .frame(width: w * d, height: 4)
                        .offset(y: 18)
                }
                ForEach(Array(iz.isaretler.enumerated()), id: \.offset) { _, i in
                    let kalin: CGFloat = i.tur == .simdi || i.tur == .sen ? 3 : 2
                    Rectangle()
                        .fill(i.rol.renk)
                        .frame(width: kalin, height: 16)
                        .offset(x: min(max(0, w * i.konum - kalin / 2), w - kalin), y: 12)
                    etiket(i)
                        .fixedSize()
                        .alignmentGuide(.leading) { b in
                            // Pilot: START sola, son işaret (NOW / PEAK) sağa, ötekiler ortalı.
                            let x = w * i.konum
                            switch i.tur {
                            case .bas: return 0
                            case .zirve: return b.width - x
                            case .simdi where i.konum > 0.8: return b.width - x
                            default: return b.width / 2 - x
                            }
                        }
                        .offset(y: i.tur == .isaret ? -2 : 30)
                }
            }
        }
        .frame(height: normalizeHeight(Self.yukseklik))
        .padding(.horizontal, normalizeWidth(4))
        .accessibilityElement(children: .combine)
    }

    /// Etiket rolü soluk (aynı rol aynı görünüm, `sk_etiket_rengi`); izin rengi işaret çizgisinde. ATR katı
    /// büyük harfli rolde `RDLCarpanliMetin` (KARAR 62 b, «1.5x»); yüzde işaretsiz (pilot «YOU 62%»).
    private func etiket(_ i: SKP05Sunum.IzIsareti) -> some View {
        let ad: String
        switch i.tur {
        case .bas: ad = AppLocale.t("sk.train.p05.iz.bas", value: "START")
        case .isaret: ad = AppLocale.t("sk.train.p05.iz.isaret", value: "FLAG")
        case .simdi: ad = AppLocale.t("sk.train.p05.iz.simdi", value: "NOW")
        case .sen: ad = AppLocale.t("sk.m3.piyasa.sen", value: "YOU")
        case .zirve: ad = AppLocale.t("sk.train.p05.iz.zirve", value: "PEAK")
        }
        let dil = AppLocale.paraDili
        return HStack(spacing: normalizeWidth(4)) {
            Text(verbatim: ad)
            switch i.etiket {
            case .yok: EmptyView()
            case .atr(let a): RDLCarpanliMetin(SKSayi.carpan(a, dil: dil, hane: 1...1))
            case .yuzde(let p):
                Text(verbatim: SKSayi.yuzdeIsaretsiz(p, dil: dil, hane: 0))
            }
        }
        .rdlYazi(.etiket)
        .monospacedDigit()
        .foregroundStyle(Color.rdlSoluk)
        .skTekSatir()
    }
}

// MARK: - Tur tekrarı (5.7 · 5.9)

/// K4: son kapanan P05 turunun tekrarı (140 pt native mum) + «nereden girdin» izi.
struct SKP05Tekrar: View {
    let tur: SKTrainTurDTO
    /// Dersin `IV`'si («15m»).
    let aralik: String?

    @State private var mumlar: [SKP05TekrarMumu] = []
    @State private var tekrarNotu: SKP05Sunum.ReplayNotu?
    @State private var yuklendi = false

    private var sonuc: [String: SKHamJSON] { tur.sonuc ?? [:] }
    private var mode: String { sonuc["mode"]?.metinDegeri ?? "" }

    var body: some View {
        let yukari = (sonuc["dir"]?.sayi ?? 1) > 0
        return SKYuzeyKarti(baslik: "ROUND REPLAY", dilAnahtari: "sk.train.p05.tekrar", yogun: true) {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                Text(verbatim: SKTerminalBeslemeSaati.temizle(tur.sembol) + " " + (yukari ? "▲" : "▼"))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                grafik
                    .frame(height: normalizeHeight(140))
                if let iz = SKP05Sunum.statikIz(pct: sonuc["pct"]?.sayi, flagPct: sonuc["flagPct"]?.sayi),
                   mode == "enter" || mode == "pass" {
                    Text(mode == "enter" ? AppLocale.t("sk.train.p05.nereden", value: "WHERE YOU GOT IN")
                                         : AppLocale.t("sk.train.p05.nerede", value: "WHERE YOU LET GO"))
                        .rdlYazi(.etiket)
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                    SKP05Izi(iz: iz)
                }
            }
        }
        .task(id: tur.id) { await yukle() }
    }

    @ViewBuilder private var grafik: some View {
        if !mumlar.isEmpty {
            SKP05TekrarGrafigi(mumlar: mumlar, aralikMs: aralikMs ?? 1,
                               cizgiler: SKP05Sunum.replayCizgileri(mode: mode, origin: sonuc["origin"]?.sayi ?? 0,
                                                                    decP: sonuc["decP"]?.sayi, tp: sonuc["tp"]?.sayi),
                               flagT: sonuc["flagT"]?.sayi, decT: sonuc["decT"]?.sayi, decP: sonuc["decP"]?.sayi,
                               exitT: sonuc["exitT"]?.sayi, exitP: sonuc["exitP"]?.sayi,
                               cikisRolu: SKP05Sunum.cikisRolu(mode: mode, netYon: tur.netP1x.map { SKSanalDolar.yon(SKTrainPara.dolar($0)) }))
        } else if let tekrarNotu {
            SKYuzeyDurumu(metin: tekrarNotu == .mumYok ? AppLocale.t("sk.m3.piyasa.grafik.bos", value: "NO CANDLES YET")
                                                : AppLocale.t(tekrarNotu.metinAnahtari), renk: .rdlSoluk)
        } else {
            Color.clear
        }
    }

    private var aralikMs: Double? { aralik.flatMap(SKTrainGrafikSunum.aralikSaniye).map { $0 * 1000 } }

    private func yukle() async {
        guard let aralik, let ms = aralikMs, let originT = sonuc["originT"]?.sayi, let exitT = sonuc["exitT"]?.sayi,
              let istek = SKP05Sunum.replayIstegi(originT: originT, exitT: exitT, aralikMs: ms,
                                                  simdiMs: Date().timeIntervalSince1970 * 1000) else {
            // Denetim 546 K4: kayıt tekrarı kuramıyorsa sebep «henüz mum yok» DEĞİL — not yok, grafik boş kalır
            // (kart zaten yalnız originT + exitT taşıyan turda açılır: `SKKalipTpSlTur.sonKapananP05`).
            tekrarNotu = nil
            return
        }
        do {
            let ham = try await SKPiyasaServisi.ortak.klines(sembol: SKTerminalBeslemeSaati.temizle(tur.sembol), aralik: aralik,
                                                             limit: istek.limit, baslangicMs: istek.baslangicMs)
            let m = ham.filter { SKP05Sunum.replayMumu(acilisMs: $0.openTime, exitT: exitT) }
                .map { SKP05TekrarMumu(acilisMs: $0.openTime, open: $0.open, high: $0.high, low: $0.low, close: $0.close) }
            mumlar = m
            tekrarNotu = SKP05Sunum.replayNotu(bos: m.isEmpty, durum: nil)
        } catch {
            if let api = error as? APIError, case .server(let durum, _) = api {
                tekrarNotu = SKP05Sunum.replayNotu(bos: true, durum: durum)
            } else {
                tekrarNotu = .ulasilamadi
            }
        }
    }
}

/// K4 boş hâli (pilot P05-T030:630 «No closed round yet»): kapanmış tur yokken kart yine yerinde, defterin boş
/// hâliyle aynı rol ve aynı katalog satırı (`SKM3KokDurumu.bos`) — yeni bayt yok.
struct SKP05TekrarBos: View {
    var body: some View {
        SKYuzeyKarti(baslik: "ROUND REPLAY", dilAnahtari: "sk.train.p05.tekrar", yogun: true) {
            SKYuzeyDurumu(metin: SKM3KokDurumu.bos.metin)
        }
    }
}

struct SKP05TekrarMumu: Equatable {
    let acilisMs: Double
    let open: Double
    let high: Double
    let low: Double
    let close: Double
}

/// Native mum çizimi (tek WKWebView kuralı): yükselen veri · düşen zarar (KARAR 142 renkleri), yatay çizgiler
/// (rol tablosu), işaret dikeyi amber kesik · karar dikeyi veri kesik + nokta, çıkış noktası. Kare saati yok.
struct SKP05TekrarGrafigi: View {
    let mumlar: [SKP05TekrarMumu]
    let aralikMs: Double
    let cizgiler: [SKP05Sunum.ReplayCizgisi]
    let flagT: Double?
    let decT: Double?
    let decP: Double?
    let exitT: Double?
    let exitP: Double?
    let cikisRolu: SKP05Sunum.Rol

    var body: some View {
        Canvas { ctx, boyut in
            guard boyut.width > 8, boyut.height > 8 else { return }
            let fiyatlar = mumlar.flatMap { [$0.high, $0.low] } + cizgiler.map(\.fiyat) + [exitP].compactMap { $0 }
            guard var en = fiyatlar.min(), var ust = fiyatlar.max() else { return }
            if ust - en < max(abs(ust), 1e-9) * 1e-6 { ust += 1; en -= 1 }
            let pay: CGFloat = 6
            let h = boyut.height - pay * 2
            let w = boyut.width
            let adim = w / CGFloat(max(mumlar.count, 1))
            func y(_ f: Double) -> CGFloat { pay + h * CGFloat((ust - f) / (ust - en)) }
            let acilislar = mumlar.map(\.acilisMs)
            func x(_ t: Double?) -> CGFloat? {
                t.flatMap { SKP05Sunum.mumKonumu($0, acilislarMs: acilislar, aralikMs: aralikMs) }.map { CGFloat($0) * adim }
            }
            for (i, m) in mumlar.enumerated() {
                let cx = adim * (CGFloat(i) + 0.5)
                let renk: Color = m.close >= m.open ? .rdlVeri : .rdlZarar
                var fitil = Path()
                fitil.move(to: CGPoint(x: cx, y: y(m.high)))
                fitil.addLine(to: CGPoint(x: cx, y: y(m.low)))
                ctx.stroke(fitil, with: .color(renk), lineWidth: 1)
                let ustY = y(max(m.open, m.close))
                let govde = CGRect(x: cx - max(1.5, adim * 0.62) / 2, y: ustY,
                                   width: max(1.5, adim * 0.62), height: max(1, y(min(m.open, m.close)) - ustY))
                ctx.fill(Path(govde), with: .color(renk))
            }
            for c in cizgiler {
                var p = Path()
                p.move(to: CGPoint(x: 0, y: y(c.fiyat)))
                p.addLine(to: CGPoint(x: w, y: y(c.fiyat)))
                let kesik: [CGFloat] = c.stil == 1 ? [4, 3] : (c.stil == 2 ? [2, 3] : [])
                ctx.stroke(p, with: .color(c.rol.renk), style: StrokeStyle(lineWidth: 1, dash: kesik))
                let baslik = ctx.resolve(Text(verbatim: Self.baslik(c.baslik)).font(.caption2.weight(.bold))
                    .foregroundColor(c.rol.renk))
                // Üst kenara yakın çizginin başlığı çizginin altına (kırpılmaz). START/ENTRY solda, TP/PASS sağda:
                // birbirine yakın iki çizginin başlığı üst üste binmez (denetim 546 K3).
                let yc = y(c.fiyat)
                let sag = c.baslik == .tp || c.baslik == .birak
                let ust = yc < 16
                ctx.draw(baslik, at: CGPoint(x: sag ? w - 4 : 4, y: ust ? yc + 2 : yc - 2),
                         anchor: ust ? (sag ? .topTrailing : .topLeading) : (sag ? .bottomTrailing : .bottomLeading))
            }
            func dikey(_ px: CGFloat, _ renk: Color) {
                var p = Path()
                p.move(to: CGPoint(x: px, y: 0))
                p.addLine(to: CGPoint(x: px, y: boyut.height))
                ctx.stroke(p, with: .color(renk), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
            }
            func nokta(_ px: CGFloat, _ py: CGFloat, _ renk: Color) {
                ctx.fill(Path(ellipseIn: CGRect(x: px - 3.5, y: py - 3.5, width: 7, height: 7)), with: .color(renk))
            }
            if let xf = x(flagT) { dikey(xf, .rdlAmber) }
            if let xd = x(decT) {
                dikey(xd, .rdlVeri)
                if let decP { nokta(xd, y(decP), .rdlVeri) }
            }
            if let xe = x(exitT), let exitP { nokta(min(xe, w - 2), y(exitP), cikisRolu.renk) }
        }
        .accessibilityHidden(true)
    }

    private static func baslik(_ b: SKP05Sunum.ReplayBasligi) -> String {
        switch b {
        case .bas: return AppLocale.t("sk.train.p05.iz.bas", value: "START")
        case .giris: return AppLocale.t("sk.m3.piyasa.grafik.giris", value: "ENTRY")
        case .tp: return AppLocale.t("sk.terminal.tp", value: "TAKE-PROFIT")
        case .birak: return AppLocale.t("sk.train.p05.birak", value: "PASS")
        }
    }
}

#if DEBUG
// MARK: - Fikstür önizlemesi (yalnız DEBUG · `-sk_546_p05_onizleme`)

/// Brif 546 «veri yoksa fikstür önizlemesi»: canlı 2,5 ATR işareti pencerede gelmezse işaret / pozisyon / bırakış /
/// K4 hâllerinin karesi buradan alınır. Ölçer satırları Server 542'nin canlı örneğinden (`sk_543_t9_sefer_fikstur.json`,
/// 2026-10-31T11:41:36Z); tekrar mumları GERÇEK `GET /market/klines?startTime=` isteğinden (son 16 kapanmış 15m mum),
/// tur noktaları o mumlardan seçilir. Başlıklar teknik (oyuncu metni değil, Release'te yok).
struct SKP05Onizleme: View {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_546_p05_onizleme") }

    @State private var mumlar: [SKP05TekrarMumu] = []
    @State private var onizlemeNotu: String?

    private static let olcer542: [(sembol: String, hareketAtr: Double, oran: Double, esikteMi: Bool, ust: Bool)] = [
        ("BTC", 0.4997600605882441, 0.19990402423529766, false, false),
        ("ETH", 0.49204516148745764, 0.19681806459498305, false, false),
        ("SOL", 0.7168655958263263, 0.2867462383305305, false, true),
    ]
    private static let esikte: [(sembol: String, hareketAtr: Double, oran: Double, esikteMi: Bool, ust: Bool)] = [
        ("BTC", 2.71, 1.084, true, true), ("ETH", 1.2, 0.48, false, false), ("SOL", 0.9, 0.36, false, false),
    ]
    private static let semboller = ["BTC", "ETH", "SOL"]

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            kart("CALM · 542 sample", .sakin) {
                SKP05Olcerleri(olcerler: SKP05Sunum.olcerler(semboller: Self.semboller, satirlar: Self.olcer542), aralik: "15m")
                SKP05KilitliTus(tus: .hareketBekleniyor)
            }
            kart("OFFLINE · p05Olcer null", .cevrimdisi) {
                SKP05Olcerleri(olcerler: SKP05Sunum.olcerler(semboller: Self.semboller, satirlar: nil), aralik: "15m")
                SKP05KilitliTus(tus: .cevrimdisi)
            }
            kart("MOVE · flag", .hareket(long: true, sembol: "BTCUSDT")) {
                SKP05Olcerleri(olcerler: SKP05Sunum.olcerler(semboller: Self.semboller, satirlar: Self.esikte), aralik: "15m")
                iz(SKP05Sunum.canliIz(long: true, origin: 108_000, flagP: 108_900, simdi: 109_150, decP: nil,
                                      isaretteAtr: 2.6, simdiAtr: 3.3))
            }
            kart("IN TRADE · position", .islemde) {
                iz(SKP05Sunum.canliIz(long: true, origin: 108_000, flagP: 108_900, simdi: 109_420, decP: 109_150,
                                      isaretteAtr: nil, simdiAtr: nil))
                SKP05KilitliTus(tus: .bitis(Date().addingTimeInterval(5_400).timeIntervalSince1970 * 1000))
            }
            kart("LET GO · pass", .birakildi) {
                iz(SKP05Sunum.canliIz(long: true, origin: 108_000, flagP: 108_900, simdi: 109_600, decP: 109_150,
                                      isaretteAtr: nil, simdiAtr: nil))
                SKP05KilitliTus(tus: .geriGosterim(Date().addingTimeInterval(4_200).timeIntervalSince1970 * 1000))
            }
            SKP05TekrarBos()
            SKYuzeyKarti(baslik: "546 · FIXTURE · K4 replay (real klines)", vurgu: .rdlAmber) {
                VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    if mumlar.count >= 12 {
                        let o = mumlar[4], f = mumlar[7], d = mumlar[9], e = mumlar[mumlar.count - 1]
                        let long = f.close >= o.low
                        let origin = long ? o.low : o.high
                        SKP05TekrarGrafigi(mumlar: mumlar, aralikMs: 900_000,
                                           cizgiler: SKP05Sunum.replayCizgileri(mode: "enter", origin: origin, decP: d.close,
                                                                                tp: d.close + (d.close - origin)),
                                           flagT: f.acilisMs + 899_000, decT: d.acilisMs + 300_000, decP: d.close,
                                           exitT: e.acilisMs + 600_000, exitP: e.close,
                                           cikisRolu: SKP05Sunum.cikisRolu(mode: "enter", netYon: e.close >= d.close ? 1 : -1))
                            .frame(height: normalizeHeight(140))
                    } else {
                        SKYuzeyDurumu(metin: onizlemeNotu ?? "loading", renk: .rdlSoluk)
                    }
                    Text(AppLocale.t("sk.train.p05.nereden", value: "WHERE YOU GOT IN"))
                        .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    if let s = SKP05Sunum.statikIz(pct: 62, flagPct: 41) { SKP05Izi(iz: s) }
                    Text(AppLocale.t("sk.train.p05.nerede", value: "WHERE YOU LET GO"))
                        .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    if let s = SKP05Sunum.statikIz(pct: 48, flagPct: 41) { SKP05Izi(iz: s) }
                }
            }
        }
        .task { await yukle() }
    }

    private func kart<G: View>(_ ad: String, _ r: SKP05Sunum.Rozet, @ViewBuilder _ g: () -> G) -> some View {
        let govde = g()
        return SKYuzeyKarti(baslik: "546 · FIXTURE · " + ad, rozet: r.gorunum, vurgu: .rdlAmber) {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) { govde }
        }
    }

    @ViewBuilder private func iz(_ i: SKP05Sunum.Iz?) -> some View {
        if let i { SKP05Izi(iz: i) }
    }

    private func yukle() async {
        let simdi = Date().timeIntervalSince1970 * 1000
        let bas = (simdi / 900_000).rounded(.down) * 900_000 - 16 * 900_000
        do {
            let ham = try await SKPiyasaServisi.ortak.klines(sembol: "BTC", aralik: "15m", limit: 16, baslangicMs: Int(bas))
            mumlar = ham.map { SKP05TekrarMumu(acilisMs: $0.openTime, open: $0.open, high: $0.high, low: $0.low, close: $0.close) }
            if mumlar.isEmpty { onizlemeNotu = AppLocale.t("sk.m3.piyasa.grafik.bos") }
        } catch {
            onizlemeNotu = "klines: \(error)"
        }
    }
}
#endif
