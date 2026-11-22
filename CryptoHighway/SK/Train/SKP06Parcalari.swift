//
//  SKP06Parcalari.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `zamana-yayma` (P06 · P14 ortak payı)
//
//  P06-PLAN §2 · §3 I-P06a. Bileşen adları P06'ya gömülmez (§3 «P14 ortak kalıp payı»): plan adları
//  sunucunun anahtarıdır (`now` · `spread`).
//    · `SKSegmentSecici`  — kurulumun segment grupları (pilot `.seg`); değerler sunucu sabitinden.
//    · `SKIkiPlanTablosu` — iki planın yan yana tablosu (pilot `.kg`); kare 3 canlı, kare 4 karne satırları.
//      Hücreler ÇAĞIRANIN biçimlediği dizelerdir; bileşen hesap yapmaz (KARAR 61).
//    · `SKIkiPlanKosuGrafigi` — koşu grafiği: fiyat yolu çizgi (`SKTrainGrafigi.seri = .cizgi`, KARAR 142
//      yazılı istisnası) + iki ortalama çizgisi + parça noktaları. Aralık ve başlangıç sunucudan (S1).
//  Renk rolü (P06-PLAN §4 S3): karşılaştırma planı «HEPSİ ŞİMDİ» `rdlMenekse`, parçalı `rdlVeri`.
//

import SwiftUI

// MARK: - Plan rolü

/// Sunucunun plan anahtarı → ad ve rol rengi. Başka yerde kullanılmaz (yalnız iki planlı dersler).
enum SKIkiPlan: String, CaseIterable, Identifiable {
    case now
    case spread

    var id: String { rawValue }

    var ad: String {
        switch self {
        case .now: return AppLocale.t("sk.train.ikiplan.simdi", value: "ALL NOW")
        case .spread: return AppLocale.t("sk.train.ikiplan.parcali", value: "SPREAD")
        }
    }

    /// «Karşılaştırma planı» rolü (§4 S3): tema jetonu `rdlMenekse` (= brandPurple, Keyboard kimliğiyle ortak);
    /// rol defteri temiz kalsın diye adlandırılmış takma ad — tema değişmez.
    static var karsilastirmaRengi: Color { .rdlMenekse }

    var renk: Color {
        switch self {
        case .now: return Self.karsilastirmaRengi
        case .spread: return .rdlVeri
        }
    }
}

// MARK: - Segment seçici

/// Pilot `.seg`: eşit genişlikte seçim çipleri; seçili = vurgu kenarı. `alt` = küçük ikinci satır (canlı fiyat).
struct SKSegmentSecici<Deger: Hashable>: View {
    /// Pilot `.seg button:disabled{opacity:.55}` (P06-Y012:17): kilitli grup görünür biçimde kilitli.
    static var kilitliOpaklik: Double { 0.55 }

    struct Oge: Identifiable {
        let deger: Deger
        let ad: String
        var alt: String? = nil
        var id: Deger { deger }
    }

    let ogeler: [Oge]
    let secili: Deger?
    var acik: Bool = true
    /// P10 kare 2: tek tek kapalı öğeler (ikinci coin birinciyle aynı olamaz); varsayılan boş = bugünkü birebir.
    var kapali: Set<Deger> = []
    let sec: (Deger) -> Void

    var body: some View {
        HStack(spacing: normalizeWidth(6)) {
            ForEach(ogeler) { o in
                let s = o.deger == secili
                let kose = RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
                Button {
                    SFXManager.shared.haptic(.light)
                    sec(o.deger)
                } label: {
                    VStack(spacing: normalizeHeight(4)) {
                        Text(verbatim: o.ad)
                            .rdlYazi(.dugme)
                            .monospacedDigit()
                            .skTekSatir()
                            .foregroundStyle(s ? Color.rdlVurgu : Color.rdlMetin)
                        if let alt = o.alt {
                            Text(verbatim: alt)
                                .rdlYazi(.etiket)
                                .monospacedDigit()
                                .skTekSatir()
                                .foregroundStyle(Color.rdlSoluk)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(s ? Color.rdlVurgu.opacity(0.15) : Color.rdlGirdi, in: kose)
                    .overlay(kose.stroke(s ? Color.rdlVurgu : Color.rdlCizgi, lineWidth: s ? 2 : 1))
                    .contentShape(kose)
                }
                .buttonStyle(.plain)
                .allowsHitTesting(acik)
                .opacity(acik ? 1 : Self.kilitliOpaklik)
                .allowsHitTesting(!kapali.contains(o.deger))
                .opacity(acik && kapali.contains(o.deger) ? Self.kilitliOpaklik : 1)
                .accessibilityAddTraits(s ? .isSelected : [])
                // d2 bulgu 5: çip etiketi yalnız ad (BTC), canlı fiyat ayrı değer — fiyat etikete karışmaz.
                .accessibilityLabel(Text(verbatim: o.ad))
                .accessibilityValue(Text(verbatim: o.alt ?? ""))
            }
        }
    }
}

// MARK: - İki plan tablosu

/// Pilot `.kg` ızgarası: etiket | HEPSİ ŞİMDİ | PARÇALI. Hücreler hazır dizedir (DTO'dan biçimlenmiş);
/// boş değer «—». `secim` = oyuncunun işaretlediği plan (PICK rozeti o sütunda).
struct SKIkiPlanTablosu: View {
    struct Satir: Identifiable, Equatable {
        let etiket: String
        let simdi: String
        let parcali: String
        var simdiRengi: Color = .rdlMetin
        var parcaliRengi: Color = .rdlMetin
        var id: String { etiket }
    }

    let satirlar: [Satir]
    var secim: SKIkiPlan? = nil
    /// I-P06b d3 (pilot kare 4 `.kg` tek ızgara): bölüm çizgisinden SONRAKİ satırlar — aynı ızgarada, sütunlar hizalı.
    /// Boşsa çizgi de yok (kare 3 birebir).
    var ek: [Satir] = []
    /// I-P06b d3 (pilot :594 `grid-column:2/-1`): son satır — etiket soluk `.etiket`, değer iki sütunu kaplar.
    var tamSatir: TamSatir? = nil
    /// I-P14b (pilot P14 kare 4 CHEAP STEPS · VOID STEPS): `tamSatir`ın ardından aynı biçimde ek tam satırlar. P06 geçirmez.
    var ekTamSatirlar: [TamSatir] = []
    /// I-P14b (pilot P14 kare 3 `planTablo` PICK rozeti): seçili sütunun sırası (0 = ilk plan) + rozet sözü çağırandan.
    /// P06 `secim` kullanır ve bunu geçirmez — çizimi aynen kalır.
    var secimSutunu: Int? = nil
    var secimRozeti: String? = nil
    /// I-P14b (pilot P14 kare 3 `planTablo` `<span class="cizgi">`): başlık (ve PICK) satırının altında çizgi. P06 geçirmez.
    var basliktanSonraCizgi = false
    /// P14 (orkestra KARAR, I-P14 ayna): sütun başlıkları çağırandan. Varsayılan P06'nın iki planı (ALL NOW · SPREAD,
    /// `SKIkiPlan.ad` + `.renk`) — P06 çağrıları geçirmez, çizimi aynen kalır.
    var basliklar: [Baslik] = SKIkiPlan.allCases.map { Baslik(ad: $0.ad, renk: $0.renk) }

    struct Baslik: Equatable {
        let ad: String
        let renk: Color
    }

    struct TamSatir: Equatable {
        let etiket: String
        let deger: String
        var renk: Color = .rdlVeri
    }

    var body: some View {
        Grid(alignment: .trailing, horizontalSpacing: normalizeWidth(10), verticalSpacing: normalizeHeight(6)) {
            GridRow {
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                ForEach(Array(basliklar.enumerated()), id: \.offset) { _, b in
                    Text(verbatim: b.ad).rdlYazi(.rozet).foregroundStyle(b.renk).multilineTextAlignment(.trailing).skSatirSarar()
                }
            }
            if let secim {
                GridRow {
                    Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                    ForEach(SKIkiPlan.allCases) { p in
                        if p == secim {
                            SKRozet(metin: AppLocale.t("sk.train.ikiplan.secimin", value: "YOUR PICK"), renk: .rdlAmber)
                        } else {
                            Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                        }
                    }
                }
            }
            if secim == nil, let i = secimSutunu, let rozet = secimRozeti {
                GridRow {
                    Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                    ForEach(basliklar.indices, id: \.self) { j in
                        if j == i {
                            SKRozet(metin: rozet, renk: .rdlAmber)
                        } else {
                            Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                        }
                    }
                }
            }
            if basliktanSonraCizgi {
                Rectangle().fill(Color.rdlCizgi).frame(height: 1)
            }
            ForEach(satirlar) { s in satir(s) }
            if !ek.isEmpty {
                Rectangle().fill(Color.rdlCizgi).frame(height: 1)
                ForEach(ek) { s in satir(s) }
            }
            if let t = tamSatir {
                GridRow {
                    Text(verbatim: t.etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk)
                        .gridColumnAlignment(.leading).skSatirSarar()
                    Text(verbatim: t.deger).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(t.renk).skSatirSarar(dogalEn: true)
                        .gridCellColumns(2)
                }
            }
            ForEach(Array(ekTamSatirlar.enumerated()), id: \.offset) { _, t in
                GridRow {
                    Text(verbatim: t.etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk)
                        .gridColumnAlignment(.leading).skSatirSarar()
                    Text(verbatim: t.deger).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(t.renk).skSatirSarar(dogalEn: true)
                        .gridCellColumns(2)
                }
            }
        }
    }

    private func satir(_ s: Satir) -> some View {
        GridRow {
            Text(verbatim: s.etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk)
                .gridColumnAlignment(.leading).skSatirSarar()
            Text(verbatim: s.simdi).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(s.simdiRengi).skSatirSarar(dogalEn: true)
            Text(verbatim: s.parcali).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(s.parcaliRengi).skSatirSarar(dogalEn: true)
        }
    }
}

// MARK: - Saf çekirdek (yalnız Foundation; nöbetler swiftc ile tek başına keser)

// IKIPLAN-SAF:BAS
enum SKIkiPlanSaf {
    /// Pilot `SYMS.q` (P06-Y012:327): adet hanesi — sunucuda alanı yok, biçim kuralı (kare 3 tablosu + I-P06b karnesi
    /// tek kaynak). Tabloda olmayan sembol 6.
    static func adetHanesi(_ sembol: String) -> Int {
        switch tabanSembol(sembol) {
        case "BTC": return 6
        case "ETH": return 5
        case "SOL": return 3
        default: return 6
        }
    }

    /// `BTCUSDT` → `BTC` (pilot `SYMS.k`); USDT eki yoksa olduğu gibi.
    static func tabanSembol(_ s: String) -> String {
        s.hasSuffix("USDT") ? String(s.dropLast(4)) : s
    }
}
// IKIPLAN-SAF:SON

// MARK: - Saf sunum (biçim; hesap yok)

enum SKIkiPlanSunum {
    /// Pilot `sure(ms)` (`6d 23:59:59` · TR `6g 23:59:59`), saniye ritmiyle uyumlu (d1 D1): `CountdownSchedule` 1 sa
    /// üstünde dakikada bir tik verir → saniye basılmaz (`6d 23:59` · `23:59`); 1 sa altında `59:59`. Negatif 0.
    /// Kalan ms sunucunun anından SUNUCU saatine (`SKTrainZaman.simdi`; gösterim, para değil).
    static func sure(_ ms: Double) -> String {
        let s = ms.isFinite ? max(0, Int((ms / 1_000).rounded(.down))) : 0
        let g = s / 86_400, sa = s % 86_400 / 3_600, dk = s % 3_600 / 60, sn = s % 60
        guard s >= 3_600 else { return String(format: "%02d:%02d", dk, sn) }
        let saat = String(format: "%02d:%02d", sa, dk)
        return g > 0 ? String(format: AppLocale.t("sk.train.ikiplan.gun", value: "%1$@d %2$@"), "\(g)", saat) : saat
    }


    /// Sayaç etiketi + bitiş/sıradaki an: parça kaldıysa SIRADAKİ PARÇA (`siradakiParcaMs`), yoksa SEFER BİTİŞİ.
    static func sayac(_ g: SKTrainZamanaYaymaGorunurDurumu) -> (etiket: String, hedefMs: Double) {
        if let s = g.siradakiParcaMs {
            return (AppLocale.t("sk.train.ikiplan.siradaki", value: "NEXT SLICE IN"), s)
        }
        return (AppLocale.t("sk.train.ikiplan.bitiseKalan", value: "CAMPAIGN ENDS IN"), g.planBitisMs)
    }

    /// Kare 3 tablo satırları — her hücre sunucunun değeri, biçim burada; değer yoksa «—». `canliVar == false`
    /// (sunucu canlı fiyat vermedi ya da istemci okuyamıyor, KARAR 97) → DEĞER ve NET «—» soluk; dolumlardan gelen
    /// ort · adet · nakit · ücret · en kötü kalır. `ucretEtiketi` = `sk.train.etiket.ucret` + FEE oranı (tek etiket).
    static func satirlar(_ g: SKTrainZamanaYaymaGorunurDurumu, canliVar: Bool, ucretEtiketi: String,
                         dil: SKParaDili) -> [SKIkiPlanTablosu.Satir] {
        guard let a = g.planlar["now"], let b = g.planlar["spread"] else { return [] }
        let sembol = SKTerminalBeslemeSaati.temizle(g.plan.sembol)
        let q = SKIkiPlanSaf.adetHanesi(g.plan.sembol)
        func usd(_ x: Double?) -> String { x.map { SKSanalDolar.metin($0, dil: dil) } ?? "—" }
        func pnl(_ x: Double?) -> String { x.map { SKSanalDolar.pnl($0, dil: dil) } ?? "—" }
        func canli(_ x: Double?) -> Double? { canliVar ? x : nil }
        func renk(_ x: Double?) -> Color { x.map { skParaYonRengi($0) } ?? .rdlSoluk }
        return [
            .init(etiket: AppLocale.t("sk.train.ikiplan.ortUcret", value: "AVG + FEE"),
                  simdi: SKSanalDolar.fiyat(a.ort, dil: dil), parcali: SKSanalDolar.fiyat(b.ort, dil: dil)),
            .init(etiket: sembol, simdi: SKSayi.sayi(a.adet, hane: q, dil: dil), parcali: SKSayi.sayi(b.adet, hane: q, dil: dil)),
            .init(etiket: AppLocale.t("sk.train.ikiplan.nakit", value: "CASH"), simdi: usd(a.nakit), parcali: usd(b.nakit)),
            .init(etiket: AppLocale.t("sk.train.ikiplan.deger", value: "VALUE"), simdi: usd(canli(a.deger)), parcali: usd(canli(b.deger)),
                  simdiRengi: canliVar ? .rdlMetin : .rdlSoluk, parcaliRengi: canliVar ? .rdlMetin : .rdlSoluk),
            .init(etiket: ucretEtiketi, simdi: usd(a.ucret), parcali: usd(b.ucret)),
            .init(etiket: AppLocale.t("sk.train.ikiplan.net", value: "NET P/L"), simdi: pnl(canli(a.net)), parcali: pnl(canli(b.net)),
                  simdiRengi: renk(canli(a.net)), parcaliRengi: renk(canli(b.net))),
            .init(etiket: AppLocale.t("sk.train.ikiplan.enKotuKisa", value: "WORST"), simdi: pnl(a.enKotu), parcali: pnl(b.enKotu),
                  simdiRengi: renk(a.enKotu), parcaliRengi: renk(b.enKotu)),
        ]
    }
}

// MARK: - Koşu grafiği

/// Pilot «BAŞTAN BERİ»: fiyat yolu (çizgi) + iki planın ortalama çizgisi + parça noktaları. Ortalamalar ve
/// noktalar sunucunun görünür durumundan (S-P06); aralık sunucunun seçtiği yol aralığı (S1) — istemci seçmez.
struct SKIkiPlanKosuGrafigi: View {
    let sembol: String
    /// Sunucunun yol aralığı (`1m` · `5m` · `15m` · `1h`); `nil` = kaynak yok, grafik çizilmez.
    let aralik: String?
    var simdiOrtalama: Double? = nil
    var parcaliOrtalama: Double? = nil
    var parcalar: [SKTrainNoktasi] = []
    /// Sunucunun yol başlangıcı (S1 `grafik.baslangicMs`); `nil` = son mumlar.
    var baslangicMs: Int? = nil
    /// I-P14b: ortalama çizgilerinin başlıkları çağırandan (P14 FLAT · PACED); `nil` = P06 sözleri (ALL NOW · SPREAD AVG).
    var simdiBaslik: String? = nil
    var parcaliBaslik: String? = nil

    /// Yol penceresi: başlangıçtan en çok bu kadar mum (sunucu aralığı planın süresine göre seçer, S1).
    static let yolMumSayisi = 500

    var body: some View {
        SKTrainGrafigi(sembol: sembol, aralik: aralik, cizgiler: cizgiler, noktalar: parcalar, seri: .cizgi,
                       mumSayisi: Self.yolMumSayisi, baslangicMs: baslangicMs)
    }

    private var cizgiler: [SKFiyatCizgisi] {
        var c: [SKFiyatCizgisi] = []
        if let f = simdiOrtalama {
            c.append(SKFiyatCizgisi(id: "ikiplan.simdi", fiyat: f, renkHex: Self.menekseHex, stil: .duz, baslik: simdiBaslik ?? SKIkiPlan.now.ad))
        }
        if let f = parcaliOrtalama {
            c.append(SKFiyatCizgisi(id: "ikiplan.parcali", fiyat: f, renkHex: SKTemaHex.veri, stil: .kesik,
                                    baslik: parcaliBaslik ?? AppLocale.t("sk.train.ikiplan.parcaliOrt", value: "SPREAD AVG")))
        }
        return c
    }

    /// `rdlMenekse`nin hex'i (fiyat çizgisi köprüsü hex ister; `SKTemaHex` biçimiyle `#` önekli).
    @MainActor private static var menekseHex: String {
        let h = TemaYonetici.palet.menekse
        return h.hasPrefix("#") ? h : "#" + h
    }
}

#if DEBUG
// MÜHÜR 2026-11-01 — `SKIkiPlanTablosu` ve `SKIkiPlanKosuGrafigi` P06-PLAN Dalga 1 iskeletidir: kare 3 (canlı sefer)
// ve kare 4 (karne) Dalga 2'de sunucunun `gorunurDurum`u (S-P06) inince bağlanır; o güne dek yalnız bu önizlemeden doğar.
/// Önizleme verisi (yalnız Xcode önizlemesi; ürün yolu çizmez). Dalga 2'de satırlar `gorunurDurum`dan.
#Preview("İki plan tablosu") {
    let dil = AppLocale.paraDili
    SKIkiPlanTablosu(satirlar: [
        .init(etiket: "AVG + FEE", simdi: SKSanalDolar.metin(64_264.20, dil: dil), parcali: SKSanalDolar.metin(62_903.77, dil: dil)),
        .init(etiket: "BTC", simdi: "0.077803", parcali: "0.079489"),
        .init(etiket: "NET P/L", simdi: SKSanalDolar.pnl(-163.95, dil: dil), parcali: SKSanalDolar.pnl(-54.92, dil: dil),
              simdiRengi: .rdlZarar, parcaliRengi: .rdlZarar),
    ], secim: .spread)
    .padding()
    .background(Color.rdlZemin)
}

#Preview("Koşu grafiği") {
    SKIkiPlanKosuGrafigi(sembol: "BTC", aralik: nil)
}
#endif
