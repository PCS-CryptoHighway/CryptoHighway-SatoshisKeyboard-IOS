//
//  SKKlavyeSanati.swift
//  CryptoHighway · Satoshi's Keyboard (M1-C3 · M2 I3-i)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Prototipin `KeyboardArt.tsx`inin Swift portu: tek silüet, kademeye göre
//  malzeme ve IŞIK. Yedi kademenin hepsi: Standard · Paragon · Ancient
//  (aşınma deseni) · Legendary ve Ancient Legendary (kasaya kazınmış genesis
//  bloğu) · Primal (kalp atışıyla nabız atan çatlaklar) · PAL (çatlak + her
//  dikişte köz). Uyanma dalgası · flaş · ısı · nabız. Efsane süpürmesi
//  (`legend`, tek Satoshi's Keyboard) M4'ün işi — burada YOK.
//  Renkler çekirdekte (`SKKlavyeMalzemesi` → `sk_cekirdek_guard`), renk dışı
//  doku sayıları `SKKlavyeDokusu`nda.
//
//  ═══ ÇİZİM — KATMANLAR (prototipin SVG sırası) ═══════════════════════════
//  viewBox 884 × 368 genişliğe ölçeklenir. Beş katman, alttan üste:
//    1. `SKKlavyeAltTuvali`  kasa (gradyan + kenar) · aşınma · parlama · köz
//    2. `SKKlavyeDikisKatmani` (PAL) — tuşların ALTINDA, arasından sızar
//    3. `SKKlavyeUstTuvali`  tuşlar (kapak · çanak · harf) · çene yazısı ya da kazıma
//    4. `SKKlavyeCatlakKatmani` (Primal · PAL) — tuşların ÜSTÜNDE
//    5. `SKKlavyeNabizKatmani` flaş katmanı (`pulse()`)
//  Her tuval `Equatable`dır ve yalnız ÇİZİLEN değerleri taşır (renk vektörü,
//  opaklık, çökme): girdi değişmedikçe Canvas yeniden çizilmez. Çatlak ve
//  dikiş katmanları TEK KEZ çizilir; nefes yalnız `.opacity` değiştirir
//  (bileşim, çizim değil) — M2 notu §6 "kare başına yeniden hesap yok".
//
//  ═══ NEFES (Primal · PAL) — SÜRÜCÜ BURADA DEĞİL ══════════════════════════
//  Kalp atışı (1,15 s) ve köz titremesi (1,6 s) `nefesAni`nden okunur. Saati
//  ekran başına TEK `AmbientBreath(screenKey:)` sürer (20 fps, EffectsSettings
//  · azaltılmış hareket · düşük güç · sahne kapılı), `SKKlavyeNefesSurucusu`
//  üzerinden: tek klavye için `SKKlavyeKademeGorunumu`, raf için rafın
//  kendisi. `nil` ⇒ eğrinin zaman ortalamasında durur (rastgele kareye
//  donmaz). Terminal klavye yuvası BİLEREK nefessizdir (nefes doktrini
//  26.22: terminalin canlılığı gerçek veriden — ısı katmanı).
//
//  ═══ UYANMA DALGASI (keyboard.css `.kb.awake`) ════════════════════════════
//  `.kb.awake:is(.tier-standard, .tier-paragon)` — dalga YALNIZ bu iki
//  kademeyi boyar; üst kademeler kendi malzemesinde kalır. Her tuşun kapak
//  kenarı, çanağı ve harfi 420 ms `ease` ile uyanık renge döner (KARAR h.54:
//  her temada Focus görünümü — `SKKlavyeMalzemesi.uyanikKarar`); gecikme
//  basılan tuştan uzaklık (55 ms/birim). Parlama 500 ms'de uyanık tabana;
//  Paragon'un kasa kenarı 600 ms'de `paragonKasaKenar`a. Uyanma anı yoksa
//  klavye doğrudan uyanık çizilir (prototipin `jumpToBeat`ı).
//
//  ═══ ZAMAN KAPISI (`surekli_kare_guard` S1) ═══════════════════════════════
//  Olay çizelgesi yalnız bir şey hareket ederken akar: dalga, flaş +
//  bırakış, ısı geçişi, nabız. Bitince `paused` — boşta kare çizilmez.
//
//  ═══ BIRAKIŞ (keyboard.css `.key` · `.keycap`, denetim D 2026-09-25) ═══════
//  Flaş sınıfı 110 ms sonra kalkınca tuş 3 px'ten `90ms ease-out` ile geri
//  kalkar; kapak/çanak/harf renkleri `420ms ease` ile, tuşun dalga
//  gecikmesi kadar bekleyip, dinlenme rengine söner (prototipte
//  `transition-delay: var(--d)` kalıcıdır — birebir port).
//

import SwiftUI

struct SKKlavyeSanati: View {
    let kademe: SKKlavyeKademesi
    /// Prototipin `awake`i (vuruş ≥ waking).
    let uyanik: Bool
    /// Dalganın başladığı an; `nil` + `uyanik` ⇒ doğrudan uyanık.
    let uyanmaAni: Date?
    /// Dalganın kaynağı (prototipin `origin`i).
    let koken: String?
    /// Basılan tuşun kodu + merkezinin KÜRESEL noktası (parçacıkların doğduğu
    /// yer — prototipin `keyElement(code).getBoundingClientRect()` merkezi).
    let basildi: (String, CGPoint?) -> Void
    /// Prototipin `setHeat(h)`ı (−1…1): kârda parlama artar ve köz belirir,
    /// zararda parlama söner. Geçiş `parlamaGecisMs` (`.glowlayer` 500 ms).
    var isi: Double = 0
    /// Prototipin `pulse()`u: bütün klavyeyi kaplayan flaş katmanı
    /// (`kb-flash` 0,9 → 0, 900 ms). Her yeni an yeni nabız.
    var nabizAni: Date? = nil
    /// Dış tuş flaşı (prototip `flash(code)` — arcade ↑/↓ tuşları): dokunuş
    /// olmadan tuş yanar, olay ÇAĞRILMAZ.
    var disFlas: SKKlavyeDisFlas? = nil
    /// Nefes saati (Primal · PAL). Sürücü çağıranda — bkz. başlık "NEFES".
    var nefesAni: Date? = nil

    @State private var flaslar: [String: Date] = [:]
    /// Isı geçişi: `eski → yeni`, `an`dan itibaren `parlamaGecisMs` sürer.
    @State private var isiGecis: (eski: Double, yeni: Double, an: Date) = (0, 0, .distantPast)
    @State private var canliBitis: Date = .distantPast
    @State private var yenile = 0
    /// Klavyenin KÜRESEL sol üst köşesi — basış ANINDA okunur. ⚠ Ölçüldü
    /// (M1-C4): kapanışa ilk yerleşimde yakalanan konum y=163 pt idi, klavye
    /// sonra ~66 pt aşağı kaydı ve patlama tuşun üstünde doğdu. Konum bu
    /// yüzden kapanışta değil, geometri değiştikçe güncellenen durumda.
    @State private var kuresel: CGPoint = .zero

    /// Kapak harfleri (prototipte CSS `text-transform: uppercase`).
    /// ⚠ `yazi_rolu_guard` R5'in kaygısı YEREL: `uppercased()` Türkçede
    ///   `i → I` yapar. Buradaki dizeler oyuncuya okunan METİN değil, ASCII
    ///   tuş glifleridir (`esc`, `shift`…) ve dönüşüm yerele SABİTLENMİŞTİR
    ///   (`en_US_POSIX`). Canvas `Text`i `.textCase` almadığı için tablo
    ///   bir kez kurulur. R5'in `Text(x.uppercased())` sayacı bu satırı
    ///   GÖRMEZ — bu bilerek ve yazılı.
    static let kapakYazisi: [String: String] = Dictionary(uniqueKeysWithValues:
        SKKlavyeDuzeni.tuslar.map { ($0.kod, $0.etiket.uppercased(with: Locale(identifier: "en_US_POSIX"))) })

    static let g = SKKlavyeDuzeni.genislik
    static let y = SKKlavyeDuzeni.yukseklik

    /// Çizilen kademe. DEBUG'da `-skKlavyeKademe <kademe>` karne kancası
    /// (aşağıda) onu ezer; Release'te yalnız `kademe`.
    private var cizilen: SKKlavyeKademesi {
        #if DEBUG
        if let k = Self.karneKademesi { return k }
        #endif
        return kademe
    }

    var body: some View {
        #if DEBUG
        if Self.karneKademesi != nil, nefesAni == nil, SKKlavyeDokusu.canli(cizilen) {
            // Karne: tek klavyelik ekranda nefesin gerçek sürücüsü (tek).
            SKKlavyeNefesSurucusu(yuzey: .karne) { icerik(nefes: $0) }
        } else {
            icerik(nefes: nefesAni)
        }
        #else
        icerik(nefes: nefesAni)
        #endif
    }

    private func icerik(nefes: Date?) -> some View {
        let k = cizilen
        let gecikmeler = SKKlavyeDuzeni.dalgaGecikmeleriMs(kaynak: koken ?? "Space")
        // `yenile` OKUNUR: `.task` onu artırınca gövde yeniden değerlendirilir ve
        // `paused` o anki saate göre kapanır (okunmayan durum yenilemez).
        let simdi = yenile >= 0 ? Date() : .distantPast
        let t = nefes?.timeIntervalSinceReferenceDate
        return GeometryReader { geo in
            let olcek = geo.size.width / Self.g
            TimelineView(.animation(paused: simdi >= canliBitis)) { baglam in
                let an = baglam.date
                ZStack {
                    SKKlavyeAltTuvali(kademe: k, kasaKenar: kasaKenar(k, an: an),
                                      parlama: parlama(k, an: an), koz: koz(an: an))
                        .equatable()
                    if SKKlavyeDokusu.dikisli(k) {
                        SKKlavyeDikisKatmani()
                            .equatable()
                            .opacity(t.map { SKKlavyeDokusu.kareDegeri(SKKlavyeDokusu.korTitremesi,
                                                                       periyotMs: SKKlavyeDokusu.korTitremesiMs, t: $0) }
                                     ?? SKKlavyeDokusu.korTitremesiDinlenme)
                    }
                    SKKlavyeUstTuvali(kademe: k, tuslar: tuslar(k, an: an, gecikmeler: gecikmeler))
                        .equatable()
                    if SKKlavyeDokusu.catlakli(k) {
                        SKKlavyeCatlakKatmani(parilti: SKKlavyeRenk.rgb(SKKlavyeMalzemesi.gorunum(k).parlama))
                            .equatable()
                            .opacity(t.map { SKKlavyeDokusu.kareDegeri(SKKlavyeDokusu.kalpAtisi,
                                                                       periyotMs: SKKlavyeDokusu.kalpAtisiMs, t: $0) }
                                     ?? SKKlavyeDokusu.kalpAtisiDinlenme)
                    }
                    let n = nabiz(an: an)
                    if n > 0.001 {
                        SKKlavyeNabizKatmani(opaklik: n).equatable()
                    }
                }
            }
            .contentShape(Rectangle())
            .gesture(
                SpatialTapGesture().onEnded { d in bas(d.location, olcek: olcek) }
            )
            .task { await Self.tusProbu { bas(CGPoint(x: $0.x * olcek, y: $0.y * olcek), olcek: olcek) } }
        }
        .aspectRatio(Self.g / Self.y, contentMode: .fit)
        .onGeometryChange(for: CGPoint.self) { $0.frame(in: .global).origin } action: { kuresel = $0 }
        .onAppear { dalgayiKur(gecikmeler, kademe: k) }
        .onChange(of: uyanmaAni) { _, _ in dalgayiKur(gecikmeler, kademe: k) }
        .onChange(of: isi) { _, yeni in
            let an = Date()
            isiGecis = (isiSimdi(an), max(-1, min(1, yeni)), an)
            uzat(an.addingTimeInterval(Double(SKKlavyeMalzemesi.parlamaGecisMs) / 1000))
        }
        .onChange(of: nabizAni) { _, an in
            guard let an else { return }
            uzat(an.addingTimeInterval(Double(SKKlavyeMalzemesi.flasKatmaniMs) / 1000))
        }
        .onChange(of: disFlas) { _, f in
            guard let f, SKKlavyeDuzeni.tusIndeksi[f.kod] != nil else { return }
            flaslar[f.kod] = f.an
            let gecikme = gecikmeler[f.kod] ?? 0
            let bitisMs = SKKlavyeDuzeni.parlamaSuresiMs
                + max(SKKlavyeMalzemesi.tusKalkisMs, gecikme + SKKlavyeMalzemesi.kapakGecisMs)
            uzat(f.an.addingTimeInterval(Double(bitisMs) / 1000))
        }
        .task(id: canliBitis) {
            let kalan = canliBitis.timeIntervalSinceNow
            if kalan > 0 { try? await Task.sleep(for: .seconds(kalan + 0.02)) }
            yenile &+= 1   // gövde yeniden değerlendirilsin → `paused`
        }
        .accessibilityElement()
        .accessibilityLabel(Text(verbatim: "Satoshi's Keyboard"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { basildi("Space", nil) }   // VoiceOver: konum yok, parçacık yok
    }

    // MARK: - Etkileşim

    /// Aynı kare: önce tuş yanar, sonra olay (prototipin `wake`i).
    private func bas(_ nokta: CGPoint, olcek: CGFloat) {
        let kod = olcek > 0 ? Self.tus(nokta: CGPoint(x: nokta.x / olcek, y: nokta.y / olcek)) : "Space"
        let an = Date()
        flaslar[kod] = an
        let gecikme = SKKlavyeDuzeni.dalgaGecikmeleriMs(kaynak: koken ?? "Space")[kod] ?? 0
        let bitisMs = SKKlavyeDuzeni.parlamaSuresiMs
            + max(SKKlavyeMalzemesi.tusKalkisMs, gecikme + SKKlavyeMalzemesi.kapakGecisMs)
        uzat(an.addingTimeInterval(Double(bitisMs) / 1000))
        let merkez = SKKlavyeDuzeni.tusIndeksi[kod].map {
            CGPoint(x: kuresel.x + CGFloat($0.merkezX) * olcek, y: kuresel.y + CGFloat($0.merkezY) * olcek)
        } ?? CGPoint(x: kuresel.x + nokta.x, y: kuresel.y + nokta.y)
        basildi(kod, merkez)
    }

    /// 🔴 `-skTus <kod>` — YALNIZ DEBUG karne kancası. Simülatöre dokunuş
    /// verilemeyen oturumlarda (erişim izni yok) uyanışın TEK oyuncu anını
    /// kareye almanın yolu. Hareketi (`SpatialTapGesture`) atlar, ama
    /// dokunuşun çağırdığı KODUN KENDİSİNİ çağırır: tuşun merkezi → `bas` →
    /// isabet testi → flaş → `basildi`. Sahte veri yok. Release'te derlenmez.
    static func tusProbu(_ bas: (CGPoint) -> Void) async {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        guard let ix = a.firstIndex(of: "-skTus"), ix + 1 < a.count,
              let t = SKKlavyeDuzeni.tusIndeksi[a[ix + 1]] else { return }
        // `-skTusGecikme <ms>`: basış anı (vars. 1200) — klavye görünür olduktan
        // sonra basıp bırakışı kareye almak için (denetim D).
        let g = a.firstIndex(of: "-skTusGecikme").flatMap { $0 + 1 < a.count ? Int(a[$0 + 1]) : nil } ?? 1_200
        try? await Task.sleep(for: .milliseconds(g))
        guard !Task.isCancelled else { return }
        bas(CGPoint(x: t.merkezX, y: t.merkezY))
        #endif
    }

    #if DEBUG
    /// 🔴 `-skKlavyeKademe <kademe>` — YALNIZ DEBUG karne kancası (I3-i).
    /// Yedi kademenin karesi, kademeyi gerçekten taşıyan ekranlar (Inventory,
    /// Quantum Reforge, terminal yuvası) M2'nin öteki dilimlerinde doğarken
    /// ALINABİLSİN diye: uyanışın klavyesi bu kademeyle çizilir. Veri
    /// değişmez (oyuncuya klavye verilmez), yalnız malzeme. Release'te yok.
    static let karneKademesi: SKKlavyeKademesi? = {
        let a = ProcessInfo.processInfo.arguments
        guard let ix = a.firstIndex(of: "-skKlavyeKademe"), ix + 1 < a.count else { return nil }
        return SKKlavyeKademesi(rawValue: a[ix + 1])
    }()
    #endif

    /// Dokunulan noktadaki tuş (viewBox koordinatı); boşluğa düşerse `Space`.
    static func tus(nokta: CGPoint) -> String {
        for t in SKKlavyeDuzeni.tuslar
        where nokta.x >= t.x && nokta.x <= t.x + t.genislik && nokta.y >= t.y && nokta.y <= t.y + t.yukseklik {
            return t.kod
        }
        return "Space"
    }

    private func dalgayiKur(_ gecikmeler: [String: Int], kademe k: SKKlavyeKademesi) {
        guard let bas = uyanmaAni, SKKlavyeDokusu.uyanir(k) else { return }
        let enGec = gecikmeler.values.max() ?? 0
        let sure = Double(max(enGec + SKKlavyeMalzemesi.kapakGecisMs, SKKlavyeMalzemesi.kasaGecisMs)) / 1000
        uzat(bas.addingTimeInterval(max(sure, Double(SKKlavyeMalzemesi.parlamaGecisMs) / 1000)))
    }

    private func uzat(_ bitis: Date) {
        if bitis > canliBitis { canliBitis = bitis }
    }

    // MARK: - Durum → çizilen değerler (çizim yok; her tuval yalnız bunları alır)

    /// Uyanma ilerlemesi (0…1, `ease`): `nil` uyanma anı ⇒ anında.
    private func ilerleme(_ an: Date, gecikmeMs: Int, sureMs: Int) -> Double {
        guard uyanik else { return 0 }
        guard let bas = uyanmaAni else { return 1 }
        let t = (an.timeIntervalSince(bas) * 1000 - Double(gecikmeMs)) / Double(sureMs)
        return SKKlavyeRenk.ease(min(1, max(0, t)))
    }

    /// O anki ısı: geçiş eğrisi CSS `ease` (`.glowlayer` transition).
    private func isiSimdi(_ an: Date) -> Double {
        let t = an.timeIntervalSince(isiGecis.an) * 1000 / Double(SKKlavyeMalzemesi.parlamaGecisMs)
        let p = SKKlavyeRenk.ease(min(1, max(0, t)))
        return isiGecis.eski + (isiGecis.yeni - isiGecis.eski) * p
    }

    /// `.case` stroke: yalnız uyanık Paragon değişir (`.kb.awake.tier-paragon .case`, 600 ms).
    private func kasaKenar(_ k: SKKlavyeKademesi, an: Date) -> SIMD3<Double> {
        let bak = SKKlavyeMalzemesi.gorunum(k)
        guard k == .paragon else { return SKKlavyeRenk.rgb(bak.kasaKenar) }
        let p = ilerleme(an, gecikmeMs: 0, sureMs: SKKlavyeMalzemesi.kasaGecisMs)
        return SKKlavyeRenk.ara(bak.kasaKenar, SKKlavyeMalzemesi.uyanikKarar.paragonKasaKenar, p)
    }

    /// `.glowlayer` opaklığı: `glow-base + heat-pos·0,45 − heat-neg·0,25`;
    /// `glow-base` yalnız uyanan kademede uyanık tabana geçer.
    private func parlama(_ k: SKKlavyeKademesi, an: Date) -> Double {
        let bak = SKKlavyeMalzemesi.gorunum(k)
        let uy = SKKlavyeMalzemesi.uyanikKarar
        var taban = bak.parlamaTabani
        if SKKlavyeDokusu.uyanir(k) {
            let hedef = k == .paragon ? uy.paragonParlama : uy.standardParlama
            taban += (hedef - taban) * ilerleme(an, gecikmeMs: 0, sureMs: SKKlavyeMalzemesi.parlamaGecisMs)
        }
        let h = isiSimdi(an)
        return min(1, max(0, taban + max(0, h) * SKKlavyeMalzemesi.isiParlamaArtisi
                               - max(0, -h) * SKKlavyeMalzemesi.isiParlamaAzalisi))
    }

    /// `.emberlayer`: `max(0, heat-pos − 0,5) · 1,3`.
    private func koz(an: Date) -> Double {
        min(1, max(0, isiSimdi(an) - SKKlavyeMalzemesi.kozEsigi) * SKKlavyeMalzemesi.kozCarpani)
    }

    /// `kb-flash` 0,9 → 0 (`ease-out`).
    private func nabiz(an: Date) -> Double {
        guard let n = nabizAni else { return 0 }
        let e = an.timeIntervalSince(n) * 1000 / Double(SKKlavyeMalzemesi.flasKatmaniMs)
        guard e >= 0, e < 1 else { return 0 }
        return SKKlavyeMalzemesi.flas.katmanOpaklik * (1 - SKKlavyeRenk.easeOut(e))
    }

    private func tuslar(_ k: SKKlavyeKademesi, an: Date, gecikmeler: [String: Int]) -> [SKTusCizimi] {
        let bak = SKKlavyeMalzemesi.gorunum(k)
        let uy = SKKlavyeMalzemesi.uyanikKarar   // KARAR h.54: her temada Focus görünümü
        let fl = SKKlavyeMalzemesi.flas
        let uyanir = SKKlavyeDokusu.uyanir(k)
        return SKKlavyeDuzeni.tuslar.map { t in
            let d = gecikmeler[t.kod] ?? 0
            let p = uyanir ? ilerleme(an, gecikmeMs: d, sureMs: SKKlavyeMalzemesi.kapakGecisMs) : 0
            // Flaş payı: 1 = tam flaş, 0 = dinlenme. `dy` kalkışla, renk sönüşle.
            var dy = 0.0, renkPayi = 0.0
            if let f = flaslar[t.kod] {
                let e = an.timeIntervalSince(f) * 1000 - Double(SKKlavyeDuzeni.parlamaSuresiMs)
                let kalkis = SKKlavyeRenk.easeOut(e / Double(SKKlavyeMalzemesi.tusKalkisMs))
                dy = SKKlavyeMalzemesi.basisCokmesi * (e < 0 ? 1 : 1 - kalkis)
                renkPayi = e < 0 ? 1 : 1 - SKKlavyeRenk.ease((e - Double(d)) / Double(SKKlavyeMalzemesi.kapakGecisMs))
            }
            return SKTusCizimi(
                dy: dy,
                kapak: SKKlavyeRenk.sonum(fl.kapak, SKKlavyeRenk.rgb(bak.kapak), renkPayi),
                kenar: SKKlavyeRenk.sonum(fl.kapakKenar, SKKlavyeRenk.ara(bak.kapakKenar, uy.kapakKenar, p), renkPayi),
                canak: SKKlavyeRenk.sonum(fl.canak, SKKlavyeRenk.ara(bak.canak, uy.canak, p), renkPayi),
                harf: SKKlavyeRenk.sonum(fl.harf, SKKlavyeRenk.ara(bak.harf, uy.harf, p), renkPayi))
        }
    }
}

/// Dış tuş flaşı isteği (arcade ↑/↓): kod + an; aynı an tekrar yakmaz.
struct SKKlavyeDisFlas: Equatable {
    let kod: String
    let an: Date
}

/// Bir tuşun o anki çizim değerleri (sıra `SKKlavyeDuzeni.tuslar`).
struct SKTusCizimi: Equatable {
    let dy: Double
    let kapak: SIMD3<Double>
    let kenar: SIMD3<Double>
    let canak: SIMD3<Double>
    let harf: SIMD3<Double>
}

/// `AmbientBreath` değerinden nefes anı. Sürücünün SÖZLEŞMESİ: kapılar
/// kapalıyken içerik tam `0.5` ile bir kez çağrılır ve yeniden çizilmez
/// (`AmbientBreath.swift` başlığı). Canlı kadansta `(sin + 1)/2` kayan
/// noktada tam 0,5'e düşmez; düşse bile tek karede dinlenme değeri çizilir.
enum SKKlavyeNefes {
    static func an(_ nefes: Double) -> Date? { nefes == 0.5 ? nil : Date() }
}

// MARK: - Tuvaller (Equatable: girdi aynıysa Canvas yeniden çizilmez)

/// 1 · Kasa (dikey gradyan + kenar) · Ancient aşınması · parlama · köz.
struct SKKlavyeAltTuvali: View, Equatable {
    let kademe: SKKlavyeKademesi
    let kasaKenar: SIMD3<Double>
    let parlama: Double
    let koz: Double

    var body: some View {
        Canvas { ctx, boyut in
            let s = boyut.width / SKKlavyeSanati.g
            let bak = SKKlavyeMalzemesi.gorunum(kademe)
            let pad = SKKlavyeDuzeni.kenar
            let u = SKKlavyeDuzeni.birim
            let sutun = Double(SKKlavyeDuzeni.sutun), satir = Double(SKKlavyeDuzeni.satirlar.count)
            let kasa = SKKlavyeCizim.kasa(s)
            ctx.fill(kasa, with: .linearGradient(
                Gradient(colors: [SKKlavyeRenk.renk(bak.kasaUst), SKKlavyeRenk.renk(bak.kasaAlt)]),
                startPoint: CGPoint(x: 0, y: 2 * s), endPoint: CGPoint(x: 0, y: (SKKlavyeSanati.y - 2) * s)))

            // Ancient: `<pattern id="wear">` 18 × 18, `rotate(28)`, x=0'da dikey
            // çizgi (beyaz · 0,6 · %5). Desen `userSpaceOnUse`: dönüş orijinden.
            if SKKlavyeDokusu.asinmali(kademe) {
                ctx.drawLayer { k in
                    k.clip(to: kasa)
                    k.scaleBy(x: s, y: s)
                    k.rotate(by: .degrees(SKKlavyeDokusu.asinmaAcisi))
                    let a = SKKlavyeDokusu.asinmaAdimi
                    var yol = Path()
                    // Dönmüş koordinatta viewBox'ı örten aralık (köşeler ±1000 içinde).
                    for i in Int(-600 / a)...Int(1_000 / a) {
                        yol.move(to: CGPoint(x: Double(i) * a, y: -1_000))
                        yol.addLine(to: CGPoint(x: Double(i) * a, y: 1_000))
                    }
                    k.stroke(yol, with: .color(SKKlavyeRenk.renk(SKKlavyeDokusu.asinma)
                                .opacity(SKKlavyeDokusu.asinmaOpaklik)),
                             lineWidth: SKKlavyeDokusu.asinmaKalinlik)
                }
            }
            ctx.stroke(kasa, with: .color(SKKlavyeRenk.renk(kasaKenar)), lineWidth: 2 * s)

            // Parlama katmanı (tuşların arasından sızan ışık).
            if parlama > 0.001 {
                ctx.drawLayer { k in
                    k.opacity = parlama
                    k.addFilter(.blur(radius: SKKlavyeDokusu.parlamaBulanik * s))
                    k.fill(Path(roundedRect: CGRect(x: pad * s, y: pad * s, width: sutun * u * s, height: satir * u * s),
                                cornerRadius: 12 * s),
                           with: .color(SKKlavyeRenk.renk(bak.parlama)))
                }
            }
            // Köz katmanı (`.emberlayer`): yalnız sıcak kârda, iç dikdörtgen.
            if koz > 0.001 {
                ctx.drawLayer { k in
                    k.opacity = koz
                    k.addFilter(.blur(radius: SKKlavyeDokusu.parlamaBulanik * s))
                    k.fill(Path(roundedRect: CGRect(x: (pad + 40) * s, y: (pad + 30) * s,
                                                    width: (sutun * u - 80) * s, height: (satir * u - 60) * s),
                                cornerRadius: 12 * s),
                           with: .color(SKKlavyeRenk.renk(SKKlavyeMalzemesi.koz)))
                }
            }
        }
    }
}

/// 2 · PAL: her dikişte köz (`.seams`, tuşların altında). Tek çizim;
/// titreme çağıranın `.opacity`si.
struct SKKlavyeDikisKatmani: View, Equatable {
    var body: some View {
        Canvas { ctx, boyut in
            let s = boyut.width / SKKlavyeSanati.g
            let pad = SKKlavyeDuzeni.kenar, u = SKKlavyeDuzeni.birim, e = SKKlavyeDokusu.dikisTasma
            let r = CGRect(x: (pad - e) * s, y: (pad - e) * s,
                           width: (Double(SKKlavyeDuzeni.sutun) * u + 2 * e) * s,
                           height: (Double(SKKlavyeDuzeni.satirlar.count) * u + 2 * e) * s)
            ctx.fill(Path(roundedRect: r, cornerRadius: SKKlavyeDokusu.dikisKose * s),
                     with: .color(SKKlavyeRenk.renk(SKKlavyeDokusu.dikis)))
        }
        .allowsHitTesting(false)
    }
}

/// 3 · Tuşlar + çene: Legendary/Ancient Legendary'de çene yazısının yerine
/// kasaya kazınmış genesis bloğu (parıltı kopyası `soft` bulanık altında).
struct SKKlavyeUstTuvali: View, Equatable {
    let kademe: SKKlavyeKademesi
    let tuslar: [SKTusCizimi]

    var body: some View {
        Canvas { ctx, boyut in
            let s = boyut.width / SKKlavyeSanati.g
            let bak = SKKlavyeMalzemesi.gorunum(kademe)
            for (t, c) in zip(SKKlavyeDuzeni.tuslar, tuslar) {
                let kapak = Path(roundedRect: CGRect(x: t.x * s, y: (t.y + c.dy) * s,
                                                     width: t.genislik * s, height: t.yukseklik * s),
                                 cornerRadius: 7 * s)
                ctx.fill(kapak, with: .color(SKKlavyeRenk.renk(c.kapak)))
                ctx.stroke(kapak, with: .color(SKKlavyeRenk.renk(c.kenar)), lineWidth: 1.5 * s)
                let canak = Path(roundedRect: CGRect(x: (t.x + 6) * s, y: (t.y + 5 + c.dy) * s,
                                                     width: (t.genislik - 12) * s, height: (t.yukseklik - 14) * s),
                                 cornerRadius: 5 * s)
                ctx.fill(canak, with: .color(SKKlavyeRenk.renk(c.canak)))
                if !t.etiket.isEmpty {
                    let metin = ctx.resolve(Text(verbatim: SKKlavyeSanati.kapakYazisi[t.kod] ?? t.etiket)
                        .font(SKKlavyeRenk.harfYazisi(15 * s))
                        .tracking(0.02 * 15 * s)
                        .foregroundStyle(SKKlavyeRenk.renk(c.harf)))
                    ctx.draw(metin, at: CGPoint(x: (t.x + t.genislik / 2) * s, y: (t.y + t.yukseklik / 2 + 1 + c.dy) * s))
                }
            }

            let orta = SKKlavyeSanati.g / 2 * s
            let taban = SKKlavyeDuzeni.tuslarAlt + SKKlavyeDuzeni.kenar
            if SKKlavyeDokusu.kazimali(kademe) {
                // `.engrave`: kademe parlama rengi, mono 11 · 0,06 em; önce parıltı
                // kopyası (`soft`, 0,7 — Ancient Legendary 1), üstünde keskin satır.
                let punto = SKKlavyeDokusu.kazimaPunto * s
                let satirlar = SKKlavyeDokusu.kazima.enumerated().map { i, satir in
                    (ctx.resolve(Text(verbatim: satir)
                        .font(SKKlavyeRenk.harfYazisi(punto, kalin: false))
                        .tracking(SKKlavyeDokusu.kazimaAralikEm * punto)
                        .foregroundStyle(SKKlavyeRenk.renk(bak.parlama))),
                     (taban + SKKlavyeDokusu.kazimaIlkSatir + Double(i) * SKKlavyeDokusu.kazimaSatirAraligi) * s)
                }
                ctx.drawLayer { k in
                    k.opacity = kademe == .ancientLegendary ? SKKlavyeDokusu.kazimaPariltiAL : SKKlavyeDokusu.kazimaParilti
                    k.addFilter(.blur(radius: SKKlavyeDokusu.yumusakBulanik * s))
                    for (m, y) in satirlar { SKKlavyeCizim.tabanda(&k, m, x: orta, taban: y) }
                }
                for (m, y) in satirlar { SKKlavyeCizim.tabanda(&ctx, m, x: orta, taban: y) }
            } else {
                // `.chin-text`: kademe harf rengi %35, mono 12 · 0,35 em.
                let cene = ctx.resolve(Text(verbatim: "SATOSHI'S KEYBOARD")
                    .font(SKKlavyeRenk.harfYazisi(12 * s, kalin: false))
                    .tracking(0.35 * 12 * s)
                    .foregroundStyle(SKKlavyeRenk.renk(bak.harf).opacity(0.35)))
                ctx.draw(cene, at: CGPoint(x: orta, y: (taban + 22) * s), anchor: .bottom)
            }
        }
    }
}

/// 4 · Primal · PAL çatlakları: kademe parlama renginde 7 birimlik bulanık
/// parıltı + 2 birimlik `#ffd27a` çekirdek, yuvarlak uç/eklem. Tek çizim;
/// kalp atışı çağıranın `.opacity`si.
struct SKKlavyeCatlakKatmani: View, Equatable {
    let parilti: SIMD3<Double>

    private static let yollar = SKKlavyeDokusu.catlaklar.map(SKKlavyeDokusu.noktalar)

    var body: some View {
        Canvas { ctx, boyut in
            let s = boyut.width / SKKlavyeSanati.g
            var yol = Path()
            for noktalar in Self.yollar {
                yol.addLines(noktalar.map { CGPoint(x: $0.x * s, y: $0.y * s) })
            }
            ctx.drawLayer { k in
                k.addFilter(.blur(radius: SKKlavyeDokusu.yumusakBulanik * s))
                k.stroke(yol, with: .color(SKKlavyeRenk.renk(parilti)),
                         style: StrokeStyle(lineWidth: SKKlavyeDokusu.catlakPariltiKalinlik * s, lineCap: .round, lineJoin: .round))
            }
            ctx.stroke(yol, with: .color(SKKlavyeRenk.renk(SKKlavyeDokusu.catlakCekirdek)),
                       style: StrokeStyle(lineWidth: SKKlavyeDokusu.catlakCekirdekKalinlik * s, lineCap: .round, lineJoin: .round))
        }
        .allowsHitTesting(false)
    }
}

/// 5 · Nabız (`pulse` → `.flashlayer`): bütün kasayı kaplayan flaş.
struct SKKlavyeNabizKatmani: View, Equatable {
    let opaklik: Double

    var body: some View {
        Canvas { ctx, boyut in
            let s = boyut.width / SKKlavyeSanati.g
            ctx.fill(SKKlavyeCizim.kasa(s), with: .color(SKKlavyeRenk.renk(SKKlavyeMalzemesi.flas.katman).opacity(opaklik)))
        }
        .allowsHitTesting(false)
    }
}

enum SKKlavyeCizim {
    /// Kasa: `x=2 y=2 w=W−4 h=H−4 rx=22`.
    static func kasa(_ s: Double) -> Path {
        Path(roundedRect: CGRect(x: 2 * s, y: 2 * s, width: (SKKlavyeSanati.g - 4) * s, height: (SKKlavyeSanati.y - 4) * s),
             cornerRadius: 22 * s)
    }

    /// SVG `<text text-anchor="middle" y=…>`: `y` TABAN ÇİZGİSİDİR.
    static func tabanda(_ ctx: inout GraphicsContext, _ m: GraphicsContext.ResolvedText, x: Double, taban: Double) {
        let boy = m.measure(in: CGSize(width: CGFloat.greatestFiniteMagnitude, height: .greatestFiniteMagnitude))
        let b = m.firstBaseline(in: boy)
        ctx.draw(m, in: CGRect(x: x - boy.width / 2, y: taban - b, width: boy.width, height: boy.height))
    }
}

// MARK: - Renk yardımcıları

/// Malzeme tablosunun dizelerini renge çevirir ve iki renk arasında geçer.
/// Hex'ler KANON tablodan gelir (`SKKlavyeMalzemesi`, `SKKlavyeDokusu`); burada literal yok.
enum SKKlavyeRenk {
    static func rgb(_ hex: String) -> SIMD3<Double> {
        let n = UInt32(hex, radix: 16) ?? 0
        return SIMD3(Double((n >> 16) & 0xFF), Double((n >> 8) & 0xFF), Double(n & 0xFF)) / 255
    }

    static func renk(_ hex: String) -> Color { renk(rgb(hex)) }

    static func renk(_ v: SIMD3<Double>) -> Color { Color(.sRGB, red: v.x, green: v.y, blue: v.z) }

    /// CSS `transition … ease` renk geçişi (sRGB doğrusal karışım).
    static func karistir(_ a: String, _ b: String, _ t: Double) -> Color { renk(ara(a, b, t)) }

    /// İki hex arasındaki ara renk (vektör) — `karistir`in rengi çizilmemiş hâli.
    static func ara(_ a: String, _ b: String, _ t: Double) -> SIMD3<Double> {
        if t <= 0 { return rgb(a) }
        if t >= 1 { return rgb(b) }
        return rgb(a) + (rgb(b) - rgb(a)) * t
    }

    /// Bırakış: flaş rengi (`pay` = 1) → dinlenme rengi (`pay` = 0).
    static func sonum(_ flas: String, _ dinlenme: SIMD3<Double>, _ pay: Double) -> SIMD3<Double> {
        pay <= 0 ? dinlenme : pay >= 1 ? rgb(flas) : dinlenme + (rgb(flas) - dinlenme) * pay
    }

    /// CSS `ease` = cubic-bezier(0.25, 0.1, 0.25, 1).
    static func ease(_ x: Double) -> Double { bezier(x, 0.25, 0.1, 0.25, 1) }

    /// CSS `ease-out` = cubic-bezier(0, 0, 0.58, 1) — tuşun geri kalkışı.
    static func easeOut(_ x: Double) -> Double { bezier(x, 0, 0, 0.58, 1) }

    /// CSS `cubic-bezier(x1, y1, x2, y2)`: x(t) = 3(1-t)²t·x1 + 3(1-t)t²·x2 + t³
    /// → t'yi Newton ile bul, y(t)'yi döndür.
    static func bezier(_ x: Double, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double) -> Double {
        if x <= 0 { return 0 }
        if x >= 1 { return 1 }
        var t = x
        for _ in 0..<8 {
            let mt = 1 - t
            let xt = 3 * mt * mt * t * x1 + 3 * mt * t * t * x2 + t * t * t
            let dx = 3 * mt * mt * x1 + 6 * mt * t * (x2 - x1) + 3 * t * t * (1 - x2)
            if abs(dx) < 1e-6 { break }
            t -= (xt - x) / dx
            t = min(1, max(0, t))
        }
        let mt = 1 - t
        return 3 * mt * mt * t * y1 + 3 * mt * t * t * y2 + t * t * t
    }

    /// Klavye harfi: mono, klavyeyle birlikte ölçeklenir (Dynamic Type ile
    /// DEĞİL — harf kapağın içine sığmak zorunda; kapak çizimin parçası).
    static func harfYazisi(_ punto: CGFloat, kalin: Bool = true) -> Font {
        .system(size: punto, weight: kalin ? .bold : .regular, design: .monospaced)
    }
}
