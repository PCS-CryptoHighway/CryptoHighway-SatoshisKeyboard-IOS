//
//  SKP07Parcalari.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `likidite` (P07)
//
//  P07-PLAN §2 · §3 I-P07a (Dalga 1) · pilot `P07-A017-likidite.html` kare 2 (tanıma turu).
//    · `SKDefterMerdiveni` — mini merdiven: orta fiyatın altındaki alışlar, log-x. DERİNLİK çizimi, fiyat grafiği
//      değil: SwiftUI `Canvas`, LWC yok (§4 S2 · KARAR 142 yazılı istisnası «likidite merdiveni derinlik çizimi»).
//      Noktalar (x = orta fiyattan % mesafe, y = kümülatif alış VIRTUAL $) ve eksen SUNUCUNUN (S-P07 önizlemesi);
//      bileşen toplamaz, ölçek seçmez (T1) — yalnız sunucunun eksenine yerleştirir. Kesik çizgi = `TUTAR`.
//    · `SKTahminSutunu`   — bir parite sütunu (pilot `.kol`): ad · 24 saat hacmi · merdiven · ▲ TAHMİN ▼ · GERÇEK.
//      Tahmin YALNIZ `MERDIVEN` basamaklarından (▲▼ ya da grafiğe dokunuş en yakın basamağa).
//    · `SKP07SayacOrtusu` — kilitten sonra «SELLING INTO THE BOOK IN 3 → 0», 0'da ve sonuç gelmeden «READING THE
//      BOOK…» (§4 S5).
//

import SwiftUI

// MARK: - Saf çekirdek (yalnız Foundation; nöbet swiftc ile tek başına keser)

// P07-SAF:BAS
enum SKP07Saf {
    /// Kilit düğmesinin neden beklediği. Sıra pilotla aynı: OFFLINE (KARAR 97) önce, eksik tahmin sonra.
    enum Bekleme: Equatable {
        case cevrimdisi
        /// X302: tur açıldı, önizlemenin İLK cevabı henüz gelmedi (bağlanma süresi içinde) — defter «yok» değil.
        case baglaniyor
        case eksikTahmin
    }

    /// Sayaç evresi: kilitten `dolumEnErkenMs`'e saniye sayar; 0'a varınca sonuç gelene dek «okunuyor» (P06 D1 dersi).
    enum SayacEvresi: Equatable {
        case sayiyor(Int)
        case okunuyor
    }

    /// Kilitten sonra `GET /sefer` yoklaması: 1 sn aralık, en çok bu kadar (dolum ≈ 3–5 sn); sonra oynatıcının ritmi.
    static let dolumYoklamaSiniri = 15

    /// Sunucunun [0, 1]'e yerleştirdiği nokta → çizim alanı (sol alt köken, üstte 4 pt pay — pilot `h − v/YMAX·(h−4)`).
    /// Aralık dışı değer kenara yapışır (bozuk veri çizimi taşırmaz). Ölçek sunucunun; burada yalnız yerleştirme.
    static func yer(x: Double, y: Double, genislik w: Double, yukseklik h: Double) -> (x: Double, y: Double) {
        func k(_ v: Double) -> Double { v.isFinite ? min(1, max(0, v)) : 0 }
        return (k(x) * w, h - k(y) * max(0, h - 4))
    }

    /// Dokunuşun 0…1 konumu → x'i en yakın basamak (`olcek.basamaklar`, sunucu yerleştirdi: doğrusal fark = log fark).
    /// Eşitlikte ilk basamak kalır (pilot). Dönen değer basamağın `yuzde`si.
    static func enYakinBasamak(oran: Double, _ basamaklar: [(yuzde: Double, x: Double)]) -> Double? {
        guard oran.isFinite, var enIyi = basamaklar.first else { return nil }
        for b in basamaklar where abs(b.x - oran) < abs(enIyi.x - oran) { enIyi = b }
        return enIyi.yuzde
    }

    /// Tahmin basamağının sunucu x'i (tahmin çizgisi); basamak listede yoksa `nil` (çizgi uydurulmaz).
    static func basamakX(_ yuzde: Double, _ basamaklar: [(yuzde: Double, x: Double)]) -> Double? {
        basamaklar.first { $0.yuzde == yuzde }?.x
    }

    /// ▲ (`yon` +1) / ▼ (−1): basamaklar arasında bir adım, uçlarda durur. Tahmin yokken ilk basma ORTA basamağa
    /// iner (pilot: `MERDIVEN.indexOf(0.1)`; 13 basamakta orta = 0,1 — değer gömülmez, sunucunun dizisinin ortası).
    static func adim(_ tahmin: Double?, yon: Int, _ merdiven: [Double]) -> Double? {
        guard !merdiven.isEmpty, yon == 1 || yon == -1 else { return nil }
        let orta = merdiven.count / 2
        let i: Int
        if let t = tahmin {
            guard let j = merdiven.firstIndex(of: t) else { return merdiven[orta] }
            i = j + yon
        } else {
            i = orta
        }
        return merdiven[min(merdiven.count - 1, max(0, i))]
    }

    /// Tahmin metninin hanesi (pilot `gstr`): <0,01 → 3 · <0,1 → 2 · <1 → 1 · gerisi 0.
    static func tahminHanesi(_ g: Double) -> Int {
        g < 0.01 ? 3 : g < 0.1 ? 2 : g < 1 ? 1 : 0
    }

    /// LOCK açık mı; değilse neden. Sütunlar `sira`dan; bir paritenin defteri yoksa OFFLINE (KARAR 97).
    /// X302 (TF 2017 `tr/69` k-05/k-06): `baglaniyor` = ilk önizleme cevabından önce, bağlanma süresi içinde → eksik
    /// defter BAĞLANIYOR (PİYASALAR rozetinin kuralı); cevap defter vermezse ya da süre dolarsa OFFLINE.
    static func bekleme(sira: [String], tahminler: [String: Double], defterVar: Set<String>,
                        merdiven: [Double], baglaniyor: Bool = false) -> Bekleme? {
        if baglaniyor && !sira.isEmpty && sira.contains(where: { !defterVar.contains($0) }) { return .baglaniyor }
        if sira.isEmpty || sira.contains(where: { !defterVar.contains($0) }) { return .cevrimdisi }
        if sira.contains(where: { s in tahminler[s].map { !merdiven.contains($0) } ?? true }) { return .eksikTahmin }
        return nil
    }

    /// Kilit gövdesi `{tahminler: {SEMBOL: basamak}}` (Server `OyuncuKilitGovdesiSemasi`): yalnız `sira`daki
    /// pariteler, yalnız basamak değerleri; biri eksikse `nil` (gövde eksik gitmez).
    static func kilitGovdesi(sira: [String], tahminler: [String: Double], merdiven: [Double]) -> [String: Double]? {
        var g: [String: Double] = [:]
        for s in sira {
            guard let t = tahminler[s], merdiven.contains(t) else { return nil }
            g[s] = t
        }
        return g.isEmpty ? nil : g
    }

    /// d2 B1: kilit isteği sürerken (sunucu kilidi + `KILIT_SN` + dolumu TEK istekte yapar, cevap KAPANDI gelir)
    /// sayacın hedefi = kilit dokunuşunun anı (sunucu saati) + ders sabiti `KILIT_SN`. Gösterim; dolumu sunucu bekler.
    static func yerelHedefMs(kilitAniMs: Double, kilitSn: Double) -> Double {
        kilitAniMs + kilitSn * 1_000
    }

    /// d3 W1: gösterilecek eksen etiketlerinin sırası — `genislik < esik` (dar) → yalnız ilk ve son; değilse hepsi.
    static func eksenEtiketSecimi(adet: Int, genislik: Double, esik: Double) -> [Int] {
        guard adet > 0 else { return [] }
        guard genislik < esik, adet > 2 else { return Array(0..<adet) }
        return [0, adet - 1]
    }

    /// d2 B4: önizlemenin defter durumu → üst canlı rozeti (KARAR 97). Hepsi canlı → `canli`; biri yok → `cevrimdisi`.
    static func defterCanli(defterVar: Set<String>, sira: [String]) -> Bool {
        !sira.isEmpty && sira.allSatisfy { defterVar.contains($0) }
    }

    /// Kalan ms (SUNUCU saatiyle) → sayaç evresi. Kalan > 0 → yukarı yuvarlanmış saniye (3 · 2 · 1); ≤ 0 → okunuyor.
    static func sayacEvresi(kalanMs: Double) -> SayacEvresi {
        guard kalanMs.isFinite, kalanMs > 0 else { return .okunuyor }
        return .sayiyor(Int((kalanMs / 1_000).rounded(.up)))
    }
}
// P07-SAF:SON

// MARK: - Sunum (biçim; hesap yok)

enum SKP07Sunum {
    /// d2 B2 · pilot `mini()` ekseni (P07-A017 :333): EN `.01 · .1 · 1%` (baştaki 0 düşer, `%` yalnız sonda) ·
    /// TR `%0,01 · %0,1 · %1` (KARAR 52 i). İşaret yok; dar sütunda üst üste binmez.
    /// Tek yüzde biçimleyicisi `SKSayi.bps` (işaretsiz, dil alır; K6 Y3: `%` elle eklenmez): EN `0.01%` → `.01`.
    static func eksenEtiketi(_ yuzde: Double, son: Bool, dil: SKParaDili) -> String {
        let tam = SKSayi.bps(yuzde * 100, dil: dil)
        guard dil == .en else { return tam }
        let kisa = tam.hasPrefix("0.") ? String(tam.dropFirst()) : tam
        return son ? kisa : String(kisa.dropLast())
    }
}

// MARK: - Mini merdiven

/// Pilot `mini(cv, sym)`: log-x, kümülatif alış merdiveni (`rdlVeri`), kesik `TUTAR` çizgisi ve tahmin çizgisi
/// (`rdlAmber`). Her konum SUNUCUNUN (`olcek` + `cizgi`, [0, 1]); bileşen yalnız çizim alanına yerleştirir (D2 · T1).
/// `noktalar == nil` → sunucu defter vermedi: «OFFLINE» (eski defter çizilmez). Dokunuş → en yakın basamağın yüzdesi.
struct SKDefterMerdiveni: View {
    let noktalar: [SKTrainLikiditeOnizlemeDTO.Nokta]?
    let olcek: SKTrainLikiditeOnizlemeDTO.Olcek?
    var tahmin: Double? = nil
    var dokun: ((Double) -> Void)? = nil
    /// X302: ilk önizleme cevabı bekleniyor → «BAĞLANIYOR» (soluk, `SKCanliRozeti.baglaniyor` dili); OFFLINE değil.
    var baglaniyor = false

    static var yukseklik: CGFloat { normalizeHeight(86) }
    /// Alt pay: ızgara etiketleri bu şeritte (pilot `pad = 12`).
    static var altPay: CGFloat { normalizeHeight(12) }
    /// d3 W1: bu genişliğin altında yalnız uç etiketler (TR «%0,01 · %0,1 · %1» 110 pt sütunda üst üste biniyordu).
    static var uclarEsigi: CGFloat { normalizeWidth(160) }

    private var basamaklar: [(yuzde: Double, x: Double)] { (olcek?.basamaklar ?? []).map { ($0.yuzde, $0.x) } }

    var body: some View {
        // #469 (ref402 AX1: «BAĞLANIYO…» / «ÇEVRİMDIŞ…» 119 pt sütunda kesik): durum sözü küçülmez, kesilmez. Gizli YUVA
        // iki sözün doğal enini çizimin ideal enine katar — sütunlar sözü sığdıramıyorsa `SKTahminSutunlari` onları
        // alt alta dizer (hangi hâlde olursa olsun aynı karar: canlıya dönünce yerleşim zıplamaz).
        ZStack(alignment: .topLeading) {
            ZStack {
                Text(verbatim: AppLocale.t("sk.rozet.baglaniyor", value: "CONNECTING"))
                    .rdlYazi(.rozet).skSatirSarar(dogalEn: true)
                Text(verbatim: AppLocale.t("sk.train.p07.cevrimdisiKisa", value: "OFFLINE"))
                    .rdlYazi(.rozet).skSatirSarar(dogalEn: true)
            }
            .padding(normalize(4))
            .hidden()
            .accessibilityHidden(true)
            cizim
        }
        .frame(height: Self.yukseklik)
        .accessibilityHidden(true)
    }

    private var cizim: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = max(0, geo.size.height - Self.altPay)
            ZStack(alignment: .topLeading) {
                Canvas { ctx, _ in
                    guard let o = olcek else { return }
                    for e in o.etiketler {
                        let x = SKP07Saf.yer(x: e.x, y: 0, genislik: w, yukseklik: h).x
                        ctx.stroke(Path { $0.move(to: CGPoint(x: x, y: 0)); $0.addLine(to: CGPoint(x: x, y: h)) },
                                   with: .color(.rdlCizgi), lineWidth: 1)
                    }
                    let yT = SKP07Saf.yer(x: 0, y: o.tutarY, genislik: w, yukseklik: h).y
                    ctx.stroke(Path { $0.move(to: CGPoint(x: 0, y: yT)); $0.addLine(to: CGPoint(x: w, y: yT)) },
                               with: .color(.rdlAmber), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                    if let noktalar, let ilk = noktalar.first {
                        var p = Path()
                        let a = SKP07Saf.yer(x: ilk.x, y: ilk.y, genislik: w, yukseklik: h)
                        p.move(to: CGPoint(x: a.x, y: a.y))
                        for n in noktalar.dropFirst() {
                            let b = SKP07Saf.yer(x: n.x, y: n.y, genislik: w, yukseklik: h)
                            p.addLine(to: CGPoint(x: b.x, y: b.y))
                        }
                        ctx.stroke(p, with: .color(.rdlVeri), lineWidth: 1.5)
                    }
                    if let t = tahmin, let tx = SKP07Saf.basamakX(t, basamaklar) {
                        let x = SKP07Saf.yer(x: tx, y: 0, genislik: w, yukseklik: h).x
                        ctx.stroke(Path { $0.move(to: CGPoint(x: x, y: 0)); $0.addLine(to: CGPoint(x: x, y: h)) },
                                   with: .color(.rdlAmber), lineWidth: 2)
                    }
                }
                if noktalar == nil && baglaniyor {
                    Text(verbatim: AppLocale.t("sk.rozet.baglaniyor", value: "CONNECTING"))
                        .rdlYazi(.rozet).foregroundStyle(Color.rdlSoluk).skSatirSarar(dogalEn: true)
                        .padding(normalize(4))
                } else if noktalar == nil {
                    Text(verbatim: AppLocale.t("sk.train.p07.cevrimdisiKisa", value: "OFFLINE"))
                        .rdlYazi(.rozet).foregroundStyle(Color.rdlAmber).skSatirSarar(dogalEn: true)
                        .padding(normalize(4))
                }
                if let o = olcek {
                    // d3 W1: dar sütunda (üç parite yan yana) yalnız iki uç etiket — iki dilde aynı kural; geniş alanda hepsi.
                    let secili = SKP07Saf.eksenEtiketSecimi(adet: o.etiketler.count, genislik: w, esik: Self.uclarEsigi)
                    ForEach(secili.map { o.etiketler[$0] }, id: \.yuzde) { e in
                        Text(verbatim: SKP07Sunum.eksenEtiketi(e.yuzde, son: e.yuzde == o.etiketler.last?.yuzde, dil: AppLocale.paraDili))
                            .rdlYazi(.satir).foregroundStyle(Color.rdlSoluk).skTekSatir()
                            .fixedSize()
                            .position(x: SKP07Saf.yer(x: e.x, y: 0, genislik: w, yukseklik: h).x, y: h + Self.altPay / 2)
                    }
                }
            }
            .contentShape(Rectangle())
            // Konum dokunuşu (düğme değil): x → sunucunun basamak x'lerinden en yakını. VoiceOver yolu sütunun ▲▼
            // düğmeleri; çizim gizli.
            .gesture(SpatialTapGesture(coordinateSpace: .local).onEnded { v in
                guard let dokun, noktalar != nil, w > 0,
                      let b = SKP07Saf.enYakinBasamak(oran: v.location.x / w, basamaklar) else { return }
                SFXManager.shared.haptic(.light)
                dokun(b)
            })
        }
    }
}

/// #469: P07 tahmin sütunları — sığarsa yan yana (pilot `.kol` üçlüsü, L'de bugünkü görünüm), sütunun doğal eni (durum
/// sözü yuvası dahil) sığmazsa alt alta. Küçültme / kesme yok.
struct SKTahminSutunlari<Sutun: View>: View {
    let semboller: [String]
    @ViewBuilder let sutun: (String) -> Sutun

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: normalizeWidth(6)) {
                ForEach(semboller, id: \.self) { s in sutun(s).frame(maxWidth: .infinity) }
            }
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                ForEach(semboller, id: \.self) { s in sutun(s).frame(maxWidth: .infinity) }
            }
        }
    }
}

// MARK: - Tahmin sütunu

/// Pilot `.kol`: bir parite. `parite == nil` ya da defteri yok → merdiven OFFLINE, ▲▼ ve dokunuş kapalı.
/// `acik == false` (kilit sonrası) → tahmin görünür kalır, değişmez.
struct SKTahminSutunu: View {
    let sembol: String
    let parite: SKTrainLikiditeOnizlemeDTO.Parite?
    let olcek: SKTrainLikiditeOnizlemeDTO.Olcek?
    let merdiven: [Double]
    let tahmin: Double?
    let acik: Bool
    /// X302: ilk önizleme cevabı bekleniyor (merdiven BAĞLANIYOR der).
    var baglaniyor = false
    let sec: (Double) -> Void

    private var defterVar: Bool { parite?.defter != nil }
    private var degisebilir: Bool { acik && defterVar }

    var body: some View {
        let dil = AppLocale.paraDili
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: 0) {
                Text(verbatim: SKIkiPlanSaf.tabanSembol(sembol)).rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin)
                Text(verbatim: "/USDT").rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
            }
            .skTekSatir()
            Text(verbatim: AppLocale.t("sk.train.p07.hacim", value: "24H VOL"))
                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Text(verbatim: parite?.hacim.map { SKSanalDolar.kisa($0.hacimUsd, dil: dil) } ?? "—")
                .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
            SKDefterMerdiveni(noktalar: parite?.defter?.cizgi, olcek: olcek, tahmin: tahmin,
                              dokun: degisebilir ? { b in
                                  if merdiven.contains(b) { sec(b) }
                              } : nil, baglaniyor: baglaniyor)
            Text(verbatim: AppLocale.t("sk.train.p07.tahmin", value: "GUESS"))
                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            adimTusu("▲", yon: 1)
            Text(verbatim: tahmin.map { SKSayi.yuzde(-$0, dil: dil, hane: SKP07Saf.tahminHanesi($0)) } ?? "?")
                .rdlYazi(.buyukDeger).monospacedDigit()
                .foregroundStyle(tahmin == nil ? Color.rdlSoluk : Color.rdlAmber)
                .frame(maxWidth: .infinity).skTekSatir()
            adimTusu("▼", yon: -1)
            Text(verbatim: AppLocale.t("sk.train.p07.gercek", value: "FILL"))
                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Text(verbatim: "—").rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
                .frame(maxWidth: .infinity).skTekSatir()
        }
        .padding(normalize(6))
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
        .accessibilityElement(children: .contain)
    }

    private func adimTusu(_ isaret: String, yon: Int) -> some View {
        let kose = RoundedRectangle(cornerRadius: normalize(4))
        return Button {
            SFXManager.shared.haptic(.light)
            if let b = SKP07Saf.adim(tahmin, yon: yon, merdiven) { sec(b) }
        } label: {
            Text(verbatim: isaret).rdlYazi(.rozet).foregroundStyle(Color.rdlVeri).skSatirSarar(dogalEn: true)
                .rdlTusIcBoslugu(.rozet, 6)
                .frame(maxWidth: .infinity, minHeight: 32)
                .overlay(kose.stroke(Color.rdlCizgi, lineWidth: 1))
                .contentShape(kose)
        }
        .buttonStyle(.plain)
        .allowsHitTesting(degisebilir)
        .opacity(degisebilir ? 1 : SKSegmentSecici<Int>.kilitliOpaklik)
        .accessibilityLabel(Text(verbatim: yon > 0 ? AppLocale.t("sk.train.p07.daha", value: "more")
                                                   : AppLocale.t("sk.train.p07.dahaAz", value: "less")))
    }
}

// MARK: - Sayaç örtüsü

/// Pilot `#t-sayac`: kilitten sonra satış sayacı. Hedef an sunucunun (`dolumEnErkenMs`), «şimdi» SUNUCU saati
/// (`SKTrainZaman.simdi`). 0'da sonuç gelmediyse «READING THE BOOK…» (§4 S5); sayaç 0'da donmaz.
struct SKP07SayacOrtusu: View {
    let hedefMs: Double

    var body: some View {
        // d1 D1 (P06 D1 dersi): `CountdownSchedule` bitişi CİHAZ saatinde ister, `hedefMs` sunucu anı → bitiş verilmez,
        // saniyelik kadans (P01 emsali; örtü birkaç sn yaşar). Gösterilen değer sunucu saatiyle.
        SKSayacTakvimi(CountdownSchedule(deadline: nil, saniyelik: true)) { an in
            let evre = SKP07Saf.sayacEvresi(kalanMs: hedefMs - SKTrainZaman.simdi(an.date).timeIntervalSince1970 * 1_000)
            VStack(spacing: normalizeHeight(6)) {
                switch evre {
                case .sayiyor(let n):
                    // d3 N1: «… IN» başlığı yalnız sayarken; ara hâlde «READING THE BOOK…» tek başına (asılı başlık yok).
                    Text(verbatim: AppLocale.t("sk.train.p07.sayac", value: "SELLING INTO THE BOOK IN"))
                        .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    Text(verbatim: String(n)).rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
                case .okunuyor:
                    Text(verbatim: AppLocale.t("sk.train.p07.okunuyor", value: "READING THE BOOK…"))
                        .rdlYazi(.buyukDeger).foregroundStyle(Color.rdlMetin).skTekSatir()
                }
                Text(verbatim: AppLocale.t("sk.train.p07.sayacNotu", value: "The fill uses the book after your lock."))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).multilineTextAlignment(.center)
            }
            .padding(normalize(12))
            .frame(maxWidth: normalizeWidth(300))
            .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
            // d3 W2: kart opak — arkadaki sütun yazıları (TAHMİN) sayaç satırına karışmasın (pilot `.sayac .kart`).
            .background(Color.rdlZemin, in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.rdlZemin.opacity(0.85))
    }
}
