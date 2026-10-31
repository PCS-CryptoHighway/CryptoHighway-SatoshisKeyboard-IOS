//
//  SKP02Parcalari.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P02 parçaları (R3 I6 · Brif 548)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  P02 «Riskini seç, 30 işleme dayan» dersinin üç görsel parçası (pilot
//  `P02-T022` :460-494 `curve` · :626-632 `fillMini` · :650/:668 `k3seq`):
//   · BAKİYE EĞRİSİ — karnede k4 96 pt (sefer sürerken) · k5 140 pt (biten
//     sefer): gün ayraçları (soluk kesik), START çizgisi (soluk kesik), düşüş
//     alanı (zarar .12), eğri (bakiye ≥ başlangıç veri, altı zarar; 2 pt),
//     noktalar (metin), EN DERİN DİP amber nokta + «+n% ↑» (n = sunucunun
//     `geriCikisYuzde`si; yoksa etiket yok). Mini kipte (40 pt) yalnız eğri.
//   · MİNİ SEFER KARTI — bakiye · `degisimYuzde` · 40 pt eğri.
//   · SON 5 SONUÇ DİZİSİ — defterin son 5 kapanan P02 işleminin `netP1x`
//     işareti: ✓ veri (> 0) / ✕ zarar (pilot `x.pnl>0?'W':'L'`).
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · KARAR 146 «R3-PLAN (g)») ═════════════════
//  Her sayı sunucunun karnesinden (Server `sinyal-seferi.ts` `p02Karnesi`: `egri[]`,
//  `degisimYuzde`, `tepeIslem`/`dususIslem`/`dususTepeP1x`/`dususDipP1x`,
//  `enDerinDususYuzde`, `geriCikisYuzde`). İstemci yalnız konum çizer (ölçek =
//  çizim geometrisi) ve işareti okur. KARAR 39: başlangıç 0 → bakiye ve yüzde
//  YOK (sunucu da `degisimYuzde` null verir). «½ END» çizgisi sunucunun
//  `iflasEsigiP1x`i (Server 542-b); gelmezse çizilmez (başlangıç × BUST
//  istemcide çarpılmaz). «Day done n/5» sunucunun açık karnedeki `bugun
//  {girilen, sinir}`inden; gelmezse rozet yok.
//  Kural saf katmanda (`SKP02Sunum`, Foundation; `P02-SAF:BAS…SON` arası):
//  nöbet `sk_p02_parcalari_548_guard` bu bloğu kesip swiftc'de fikstürle sınar.
//
//  ═══ SES ══════════════════════════════════════════════════════════════════
//  Yok (pilotta yok; plan §3.3 kataloğu). Eğri statik çizimdir — animasyon yok.
//

import SwiftUI

// P02-SAF:BAS

enum SKP02Sunum {
    /// Eğrinin bir noktası (Server `egri[]`: `islem` 0 = başlangıç).
    struct Nokta: Equatable {
        let islem: Int
        let bakiyeP1x: Int
        let zamanMs: Double?
    }

    /// En derin düşüşün tepe → dip penceresi (sunucunun indeksleri ve bakiyeleri).
    struct Dusus: Equatable {
        let tepeIslem: Int
        let dipIslem: Int
        let tepeP1x: Int
        let dipP1x: Int
    }

    struct Egri: Equatable {
        let noktalar: [Nokta]
        let baslangicP1x: Int
        /// «½ END» çizgisi: sunucunun `iflasEsigiP1x`i; yoksa çizilmez.
        let esikP1x: Int?
        /// Yatay eksenin uzunluğu: max(ders `TOTAL`i, nokta sayısı − 1) (pilot `span`).
        let uzunluk: Int
        /// `nil` → düşüş yok (pilot `s.maxDD>0` koşulu sunucunun `enDerinDususYuzde`sinden).
        let dusus: Dusus?
        /// Dip etiketi «+n% ↑»; sunucu `geriCikisYuzde` vermediyse `nil`.
        let dipEtiketi: String?
        /// Gün ayracı: `i` ile `i+1`. işlem arasında UTC günü değişti (çizim `i + 0.5`).
        let gunAyraclari: [Int]
        /// Son bakiye ≥ başlangıç → veri, altı → zarar (pilot `s.bal>=start`).
        let rol: SKDefterRol
        /// Dikey ölçek (P1X). Pilot `lo0/hi0` — çizim geometrisi, oyun sayısı değil.
        let alt: Double
        let ust: Double
        /// Alt köşe yazısı «n / TOTAL».
        let sayac: String

        /// 0…1 yatay konum.
        func x(_ i: Double) -> Double { uzunluk > 0 ? i / Double(uzunluk) : 0 }
        /// 0…1 dikey konum (0 üst).
        func y(_ p1x: Int) -> Double { ust > alt ? (ust - Double(p1x)) / (ust - alt) : 0.5 }
    }

    /// Karnenin (`karne ?? araKarne`) `egri[]`'sinden eğri; dizi yoksa ya da şekli tutmazsa `nil`.
    static func egri(_ k: [String: SKHamJSON], toplam: Int?, dil: SKParaDili) -> Egri? {
        guard case .dizi(let ham) = k["egri"] ?? .yok, !ham.isEmpty else { return nil }
        var noktalar: [Nokta] = []
        for h in ham {
            guard let i = tam(h["islem"].sayi), let b = tam(h["bakiyeP1x"].sayi) else { return nil }
            noktalar.append(Nokta(islem: i, bakiyeP1x: b, zamanMs: h["zamanMs"].sayi))
        }
        guard noktalar.enumerated().allSatisfy({ $0.offset == $0.element.islem }) else { return nil }
        let baslangic = noktalar[0].bakiyeP1x
        let n = noktalar.count - 1
        let uzunluk = max(toplam ?? n, n)
        var dusus: Dusus?
        if let d = k["enDerinDususYuzde"]?.sayi, d > 0,
           let ti = tam(k["tepeIslem"]?.sayi), let di = tam(k["dususIslem"]?.sayi),
           let tp = tam(k["dususTepeP1x"]?.sayi), let dp = tam(k["dususDipP1x"]?.sayi),
           ti >= 0, di <= n, ti <= di {
            dusus = Dusus(tepeIslem: ti, dipIslem: di, tepeP1x: tp, dipP1x: dp)
        }
        let etiket: String? = dusus == nil ? nil
            : k["geriCikisYuzde"]?.sayi.flatMap { $0.isFinite ? SKSayi.yuzde($0, dil: dil, hane: 1) + " ↑" : nil }
        let esik = tam(k["iflasEsigiP1x"]?.sayi)
        let degerler = noktalar.map { Double($0.bakiyeP1x) }
        // Pilot `lo0 = min(start*BUST*.9, …bals)`: eşik ölçeğe .9 payla girer (çizim geometrisi; eşiğin kendisi sunucunun).
        let alt = min(esik.map { Double($0) * 0.9 } ?? .infinity, degerler.min()!)
        let ust = max(Double(baslangic) * 1.05, degerler.max()!)
        let son = noktalar[n].bakiyeP1x
        return Egri(noktalar: noktalar, baslangicP1x: baslangic, esikP1x: esik, uzunluk: uzunluk, dusus: dusus, dipEtiketi: etiket,
                    gunAyraclari: gunAyraclari(noktalar), rol: son >= baslangic ? .veri : .zarar,
                    alt: alt == ust ? alt - 1 : alt, ust: ust,
                    sayac: SKSayi.sayi(Double(n), hane: 0, dil: dil) + " / " + SKSayi.sayi(Double(uzunluk), hane: 0, dil: dil))
    }

    /// Pilot: `i && tr.day !== trades[i-1].day` → `x(i+.5)`. Gün = kapanış anının UTC günü; anı olmayan işlem ayraç kurmaz.
    static func gunAyraclari(_ n: [Nokta]) -> [Int] {
        guard n.count > 2 else { return [] }
        var sonuc: [Int] = []
        for i in 2..<n.count {
            guard let a = n[i - 1].zamanMs, let b = n[i].zamanMs else { continue }
            if (a / 86_400_000).rounded(.down) != (b / 86_400_000).rounded(.down) { sonuc.append(i - 1) }
        }
        return sonuc
    }

    struct MiniKart: Equatable {
        /// KARAR 39: başlangıç 0 → `nil` (bakiye satırı yok).
        let bakiye: String?
        /// Sunucunun `degisimYuzde`si; null / başlangıç 0 / işlem yok → «—».
        let degisim: String
        /// Değişimin yönü: işaret okunur (renk çağıranda `skParaYonRengi`).
        let degisimDegeri: Double?
    }

    /// Pilot `fillMini`: büyük bakiye + `pct(s.chg)` (işlem yoksa «—»).
    static func miniKart(karne k: [String: SKHamJSON]?, baslangicP1x: Int, bakiyeP1x: Int, dil: SKParaDili) -> MiniKart {
        guard baslangicP1x != 0 else { return MiniKart(bakiye: nil, degisim: "—", degisimDegeri: nil) }
        let n = k?["n"]?.sayi ?? 0
        let d = n > 0 ? k?["degisimYuzde"]?.sayi.flatMap { $0.isFinite ? $0 : nil } : nil
        return MiniKart(bakiye: SKSanalDolar.metin(SKTrainPara.dolar(bakiyeP1x), dil: dil),
                        degisim: d.map { SKSayi.yuzde($0, dil: dil, hane: 2) } ?? "—", degisimDegeri: d)
    }

    /// Gün doldu: sunucunun açık karnedeki `bugun`i `girilen ≥ sinir` ise rozet metni «n/n» (pilot `today>=PER_DAY`).
    static func gunDoldu(_ k: [String: SKHamJSON]?, dil: SKParaDili) -> String? {
        guard let b = k?["bugun"], let g = tam(b["girilen"].sayi), let s = tam(b["sinir"].sayi), s > 0, g >= s else { return nil }
        return SKSayi.sayi(Double(g), hane: 0, dil: dil) + "/" + SKSayi.sayi(Double(s), hane: 0, dil: dil)
    }

    /// Dizi uzunluğu tavanı (pilot `slice(-5)`).
    static let diziUzunlugu = 5

    /// Kapanan bir P02 işlemi (sıra + sunucunun net'i).
    struct Kapanan: Equatable {
        let sira: Int
        let netP1x: Int
    }

    /// Son 5 kapanan işlem, eskiden yeniye: `true` ✓ (net > 0) · `false` ✕ (pilot: 0 da ✕).
    static func sonucDizisi(_ k: [Kapanan]) -> [Bool] {
        k.sorted { $0.sira < $1.sira }.suffix(diziUzunlugu).map { $0.netP1x > 0 }
    }

    /// Dizi boşken değer yerinin metni (pilot `seq.length ? … : '—'`); doluysa `nil`.
    static func diziYokMetni(_ s: [Bool]) -> String? { s.isEmpty ? "—" : nil }

    enum SonSinyal: Equatable { case gecerli, hata }

    /// Pilot `lastEvent()` + `lm.miss`: son P02 olayı kaçırmaysa türü; değilse `nil`.
    static func sonSinyal(_ turlar: [(sira: Int, durum: SKTrainTurDurumu)]) -> SonSinyal? {
        switch turlar.max(by: { $0.sira < $1.sira })?.durum {
        case .kacirildiGecerli?: return .gecerli
        case .kacirildiHata?: return .hata
        default: return nil
        }
    }

    /// P1X sözleşmesi tamsayı cent (Server `dolardanP1x` + DB `Int`): kesirli değer sözleşme dışıdır; yuvarlayıp
    /// çizmek uydurma konum olur → çizilmez (denetim 548 K4, bilinçli; fikstür `kesirli-*` + mutasyon M29).
    private static func tam(_ d: Double?) -> Int? {
        guard let d, d.isFinite, d == d.rounded() else { return nil }
        return Int(exactly: d)
    }
}

// P02-SAF:SON

// MARK: - Uygulama girdileri

extension SKP02Sunum {
    /// Dersin `TOTAL` sabiti (Server ders detayı); yoksa `nil` (eksen nokta sayısıyla).
    static func toplam(_ sabitler: [String: SKTrainDersSabitiDTO]) -> Int? {
        sabitler["TOTAL"]?.deger.sayi.flatMap { Int(exactly: $0) }
    }

    static func kapananlar(_ turlar: [SKTrainTurDTO]) -> [Kapanan] {
        turlar.compactMap { t in
            guard t.kalip == .sinyalSeferi, t.durum == .kapandi, let n = t.netP1x else { return nil }
            return Kapanan(sira: t.sira, netP1x: n)
        }
    }

    static func sonSinyal(_ turlar: [SKTrainTurDTO]) -> SonSinyal? {
        sonSinyal(turlar.filter { $0.kalip == .sinyalSeferi }.map { (sira: $0.sira, durum: $0.durum) })
    }
}

// MARK: - Bakiye eğrisi

struct SKP02BakiyeEgrisi: View {
    let egri: SKP02Sunum.Egri
    /// Pilot k4 96 · k5 140 · mini 40.
    let yukseklik: CGFloat
    var mini = false

    /// Pilot `pad` (mini 4 · tam 14) ve sağ etiket sütunu `rw` (tam 40).
    private var dikeyPay: CGFloat { mini ? 4 : 14 }
    private var sagSutun: CGFloat { mini ? 0 : 40 }

    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            let x = { (i: Double) in 6 + CGFloat(egri.x(i)) * (w - sagSutun - 12) }
            let y = { (p: Int) in dikeyPay + CGFloat(egri.y(p)) * (h - 2 * dikeyPay) }
            ZStack(alignment: .topLeading) {
                Canvas { ctx, _ in
                    if !mini {
                        for i in egri.gunAyraclari {
                            var p = Path()
                            p.move(to: CGPoint(x: x(Double(i) + 0.5), y: dikeyPay))
                            p.addLine(to: CGPoint(x: x(Double(i) + 0.5), y: h - dikeyPay))
                            ctx.stroke(p, with: .color(Color.rdlSoluk.opacity(0.25)), style: StrokeStyle(lineWidth: 1, dash: [2, 3]))
                        }
                    }
                    var bas = Path()
                    bas.move(to: CGPoint(x: x(0), y: y(egri.baslangicP1x)))
                    bas.addLine(to: CGPoint(x: x(Double(egri.uzunluk)), y: y(egri.baslangicP1x)))
                    ctx.stroke(bas, with: .color(Color.rdlSoluk.opacity(0.7)), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                    if let e = egri.esikP1x {
                        var yari = Path()
                        yari.move(to: CGPoint(x: x(0), y: y(e)))
                        yari.addLine(to: CGPoint(x: x(Double(egri.uzunluk)), y: y(e)))
                        ctx.stroke(yari, with: .color(Color.rdlZarar.opacity(0.7)), style: StrokeStyle(lineWidth: 1, dash: [2, 4]))
                    }
                    guard egri.noktalar.count >= 2 else { return }
                    if !mini, let d = egri.dusus {
                        let r = CGRect(x: x(Double(d.tepeIslem)), y: y(d.tepeP1x),
                                       width: x(Double(d.dipIslem)) - x(Double(d.tepeIslem)), height: y(d.dipP1x) - y(d.tepeP1x))
                        ctx.fill(Path(r), with: .color(Color.rdlZarar.opacity(0.12)))
                    }
                    var cizgi = Path()
                    for (i, n) in egri.noktalar.enumerated() {
                        let p = CGPoint(x: x(Double(n.islem)), y: y(n.bakiyeP1x))
                        i == 0 ? cizgi.move(to: p) : cizgi.addLine(to: p)
                    }
                    ctx.stroke(cizgi, with: .color(egri.rol == .veri ? Color.rdlVeri : Color.rdlZarar), lineWidth: mini ? 1.5 : 2)
                    guard !mini else { return }
                    for n in egri.noktalar {
                        let c = CGPoint(x: x(Double(n.islem)), y: y(n.bakiyeP1x))
                        ctx.fill(Path(ellipseIn: CGRect(x: c.x - 1.6, y: c.y - 1.6, width: 3.2, height: 3.2)), with: .color(Color.rdlMetin))
                    }
                    if let d = egri.dusus {
                        let c = CGPoint(x: x(Double(d.dipIslem)), y: y(d.dipP1x))
                        ctx.fill(Path(ellipseIn: CGRect(x: c.x - 3.5, y: c.y - 3.5, width: 7, height: 7)), with: .color(Color.rdlAmber))
                    }
                }
                if !mini {
                    etiket(AppLocale.t("sk.train.p02.egri.baslangic", value: "START"), renk: .rdlSoluk)
                        .position(x: w - sagSutun / 2, y: y(egri.baslangicP1x))
                    if let e = egri.esikP1x {
                        etiket(AppLocale.t("sk.train.p02.egri.yariSon", value: "½ END"), renk: .rdlZarar)
                            .position(x: w - sagSutun / 2, y: y(e))
                    }
                    if let d = egri.dusus, let e = egri.dipEtiketi {
                        etiket(e, renk: .rdlAmber)
                            .fixedSize()
                            .position(x: min(x(Double(d.dipIslem)) + 30, w - sagSutun - 26), y: min(h - 6, y(d.dipP1x) + 12))
                    }
                    etiket(egri.sayac, renk: .rdlSoluk)
                        .fixedSize()
                        .position(x: x(Double(egri.uzunluk)) - 14, y: h - 5)
                }
            }
        }
        .frame(height: normalizeHeight(yukseklik))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: egri.sayac + (egri.dipEtiketi.map { " · " + $0 } ?? "")))
    }

    private func etiket(_ m: String, renk: Color) -> some View {
        Text(verbatim: m)
            .rdlYazi(.bilgi)
            .monospacedDigit()
            .foregroundStyle(renk)
            .skTekSatir()
    }
}

// MARK: - Mini sefer kartı

/// Pilot `fillMini` (:626-632): CAMPAIGN · büyük bakiye + değişim % · 40 pt eğri.
struct SKP02MiniSeferKarti: View {
    let sefer: SKTrainSeferDTO
    let toplam: Int?

    var body: some View {
        let dil = AppLocale.paraDili
        let k = sefer.karne ?? sefer.araKarne
        let m = SKP02Sunum.miniKart(karne: k, baslangicP1x: sefer.baslangicP1x, bakiyeP1x: sefer.bakiyeP1x, dil: dil)
        SKYuzeyKarti {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                SKYuzeyEtiketi(metin: "CAMPAIGN", dilAnahtari: "sk.train.etiket.sefer", bilgi: "train.ders.p02")
                if let b = m.bakiye {
                    HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                        Text(verbatim: b)
                            .rdlYazi(.buyukDeger)
                            .monospacedDigit()
                            .foregroundStyle(Color.rdlMetin)
                            .skTekSatir()
                        Spacer(minLength: 0)
                        Text(verbatim: m.degisim)
                            .rdlYazi(.satirMetni)
                            .monospacedDigit()
                            .foregroundStyle(m.degisimDegeri.map(skParaYonRengi) ?? Color.rdlSoluk)
                            .skTekSatir()
                    }
                }
                if let k, let e = SKP02Sunum.egri(k, toplam: toplam, dil: dil) {
                    SKP02BakiyeEgrisi(egri: e, yukseklik: 40, mini: true)
                }
            }
        }
    }
}

// MARK: - Son sonuçlar

/// Pilot k3 (:650/:668): «Last results» + son 5 kapanan işlemin ✓ / ✕ rozetleri; işlem yoksa «—».
struct SKP02SonucDizisi: View {
    let sonuclar: [Bool]

    var body: some View {
        HStack(spacing: normalizeWidth(6)) {
            SKYuzeyEtiketi(metin: "LAST RESULTS", dilAnahtari: "sk.train.p02.sonSonuclar", bilgi: "train.ders.p02")
            Spacer(minLength: 0)
            // Pilot `'—'`: kapanan işlem yokken değer yeri (boş liste ekranı değil; metni saf katman seçer).
            if let yok = SKP02Sunum.diziYokMetni(sonuclar) {
                Text(verbatim: yok)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSoluk)
            }
            HStack(spacing: normalizeWidth(4)) {
                ForEach(Array(sonuclar.enumerated()), id: \.offset) { _, kazanc in
                    // Pilot onay / çarpı glifi → SF Symbol (RDL: ham piktograf yok).
                    SKRozet(metin: "", renk: kazanc ? .rdlVeri : .rdlZarar, sembol: kazanc ? "checkmark" : "xmark")
                        // Denetim 548 K5: sembol gizli, metin boş → VoiceOver sessizdi; rozet kendi işaretini okur.
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(Text(kazanc ? AppLocale.t("sk.train.p02.sonuc.kazanc", value: "Won")
                                                        : AppLocale.t("sk.train.p02.sonuc.kayip", value: "Lost")))
                }
            }
        }
    }
}

#if DEBUG
// MARK: - Fikstür önizlemesi (yalnız DEBUG · `-sk_548_p02_onizleme <kanal|islem|gun|bitti|iflas>`)

/// Brif 548 kabulü «bekleyen sinyal · açık işlem · gün doldu · sefer sonu eğri + dip · iflas» karelerini canlı veri
/// gelmeden de alabilmek için (543 `-sk_543_olcek_onizleme` emsali). Karneler nöbet fikstürünün Server `p02Karnesi`
/// çıktısıdır (`sk_p02_parcalari_548_fikstur.json`); grafik çizgileri grafiğin kendi son GERÇEK fiyatına göre konur
/// (yalnız kare için; Release'te yok, oyuncu görmez).
enum SKP02Onizleme {
    static var secim: String? {
        let a = ProcessInfo.processInfo.arguments
        guard let i = a.firstIndex(of: "-sk_548_p02_onizleme"), i + 1 < a.count else { return nil }
        return a[i + 1]
    }

    static func karne(_ ad: String) -> [String: SKHamJSON]? {
        guard let d = try? JSONDecoder().decode([String: [String: SKHamJSON]].self, from: Data(fikstur.utf8)) else { return nil }
        return d[ad]
    }

    /// `kanal` → kanal tepe/dip (son fiyat ± %0,4) · `islem` → giriş · TP (+%0,6) · SL (−%0,4). Rol tablosu uygulamanınki.
    @MainActor static func cizgiler(_ sembol: String) -> [SKFiyatCizgisi]? {
        guard let s = secim, s == "kanal" || s == "islem",
              let f = SKGrafikSonNokta.ortak.oku(SKTerminalBeslemeSaati.temizle(sembol))?.fiyat else { return nil }
        typealias R = SKTrainRolSunum
        if s == "kanal" {
            return [("kanalTepe", f * 1.004, "sk.train.p02.kural.kanalTepe"), ("kanalDip", f * 0.996, "sk.train.p02.kural.kanalDip")].map {
                SKFiyatCizgisi(id: "train.p02.\($0.0)", fiyat: $0.1, renkHex: SKTemaHex.veri, stil: .kesik, baslik: AppLocale.t($0.2))
            }
        }
        return [R.seviyeCizgisi(.giris, f), R.seviyeCizgisi(.tp, f * 1.006), R.seviyeCizgisi(.sl, f * 0.996)].map(R.fiyatCizgisi)
    }

    private static let fikstur = #"{"gun":{"durum":"ACIK","n":5,"bakiyeP1x":1005000,"degisimYuzde":0.49999999999998934,"tepeP1x":1020000,"iflasEsigiP1x":500000,"bugun":{"girilen":5,"sinir":5},"kazanc":3,"kayip":2,"enDerinDususYuzde":2.941176470588235,"dususTepeP1x":1020000,"dususDipP1x":990000,"dususIslem":4,"tepeIslem":2,"geriCikisYuzde":3.0303030303030276,"simdiGeriCikisYuzde":1.4925373134328401,"riskMin":2,"riskMax":2,"riskOrt":2,"riskSd":0,"ikiKayipSonrasiRisk":2,"digerRisk":2,"ikiKayipSonrasiN":1,"kayipSerisi":2,"kayipSerisiBaslangicP1x":1020000,"sabitRisk":true,"ucretP1x":500,"brutP1x":5500,"hedefSayisi":3,"dusukDusus":false,"kacirma":{"gecerli":0,"hata":0},"gecikme":null,"egri":[{"islem":0,"bakiyeP1x":1000000,"zamanMs":null},{"islem":1,"bakiyeP1x":1010000,"zamanMs":1793264400000},{"islem":2,"bakiyeP1x":1020000,"zamanMs":1793265000000},{"islem":3,"bakiyeP1x":1000000,"zamanMs":1793265600000},{"islem":4,"bakiyeP1x":990000,"zamanMs":1793266200000},{"islem":5,"bakiyeP1x":1005000,"zamanMs":1793266800000}]},"bitti":{"durum":"BITTI","n":3,"bakiyeP1x":980000,"degisimYuzde":-2.0000000000000018,"tepeP1x":1030000,"iflasEsigiP1x":500000,"bugun":null,"kazanc":1,"kayip":2,"enDerinDususYuzde":4.854368932038835,"dususTepeP1x":1030000,"dususDipP1x":980000,"dususIslem":3,"tepeIslem":1,"geriCikisYuzde":5.102040816326525,"simdiGeriCikisYuzde":5.102040816326525,"riskMin":2,"riskMax":2,"riskOrt":2,"riskSd":0,"ikiKayipSonrasiRisk":null,"digerRisk":2,"ikiKayipSonrasiN":0,"kayipSerisi":2,"kayipSerisiBaslangicP1x":1030000,"sabitRisk":true,"ucretP1x":300,"brutP1x":-19700,"hedefSayisi":1,"dusukDusus":false,"kacirma":{"gecerli":0,"hata":0},"gecikme":null,"egri":[{"islem":0,"bakiyeP1x":1000000,"zamanMs":null},{"islem":1,"bakiyeP1x":1030000,"zamanMs":1793264400000},{"islem":2,"bakiyeP1x":1010000,"zamanMs":1793268000000},{"islem":3,"bakiyeP1x":980000,"zamanMs":1793271600000}]},"iflas":{"durum":"IFLAS","n":7,"bakiyeP1x":490000,"degisimYuzde":-51,"tepeP1x":1020000,"iflasEsigiP1x":500000,"bugun":null,"kazanc":2,"kayip":5,"enDerinDususYuzde":51.9607843137255,"dususTepeP1x":1020000,"dususDipP1x":490000,"dususIslem":7,"tepeIslem":1,"geriCikisYuzde":108.16326530612245,"simdiGeriCikisYuzde":108.16326530612245,"riskMin":2,"riskMax":2,"riskOrt":2,"riskSd":0,"ikiKayipSonrasiRisk":2,"digerRisk":2,"ikiKayipSonrasiN":2,"kayipSerisi":2,"kayipSerisiBaslangicP1x":760000,"sabitRisk":true,"ucretP1x":700,"brutP1x":-509300,"hedefSayisi":2,"dusukDusus":false,"kacirma":{"gecerli":0,"hata":0},"gecikme":null,"egri":[{"islem":0,"bakiyeP1x":1000000,"zamanMs":null},{"islem":1,"bakiyeP1x":1020000,"zamanMs":1793264400000},{"islem":2,"bakiyeP1x":900000,"zamanMs":1793268000000},{"islem":3,"bakiyeP1x":800000,"zamanMs":1793350800000},{"islem":4,"bakiyeP1x":700000,"zamanMs":1793351400000},{"islem":5,"bakiyeP1x":760000,"zamanMs":1793437200000},{"islem":6,"bakiyeP1x":600000,"zamanMs":1793437260000},{"islem":7,"bakiyeP1x":490000,"zamanMs":1793523600000}]},"acik":{"durum":"ACIK","n":3,"bakiyeP1x":980000,"degisimYuzde":-2.0000000000000018,"tepeP1x":1030000,"iflasEsigiP1x":500000,"bugun":{"girilen":3,"sinir":5},"kazanc":1,"kayip":2,"enDerinDususYuzde":4.854368932038835,"dususTepeP1x":1030000,"dususDipP1x":980000,"dususIslem":3,"tepeIslem":1,"geriCikisYuzde":5.102040816326525,"simdiGeriCikisYuzde":5.102040816326525,"riskMin":2,"riskMax":2,"riskOrt":2,"riskSd":0,"ikiKayipSonrasiRisk":null,"digerRisk":2,"ikiKayipSonrasiN":0,"kayipSerisi":2,"kayipSerisiBaslangicP1x":1030000,"sabitRisk":true,"ucretP1x":300,"brutP1x":-19700,"hedefSayisi":1,"dusukDusus":false,"kacirma":{"gecerli":0,"hata":0},"gecikme":null,"egri":[{"islem":0,"bakiyeP1x":1000000,"zamanMs":null},{"islem":1,"bakiyeP1x":1030000,"zamanMs":1793264400000},{"islem":2,"bakiyeP1x":1010000,"zamanMs":1793268000000},{"islem":3,"bakiyeP1x":980000,"zamanMs":1793271600000}]}}"#
}
#endif
