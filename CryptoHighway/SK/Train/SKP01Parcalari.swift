//
//  SKP01Parcalari.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P01 görsel çekirdeği (R3 I5 · Brif 547)
//
//  ═══ NE (R3-PLAN §1 1.1 · 1.4 · 1.5 · 1.6) ══════════════════════════════════
//  `SKKalipTpSlTur` P01 kipinin parçaları; P05 kipi bu dosyayı çağırmaz.
//   · 10 tur izi (1.1, pilot P01-T024:23-27 · :612-615): 14 pt daireler, sefer
//     uzunluğu sunucunun `hedefTur`u. Kazanç (net > 0) veri dolu · kayıp (net ≤ 0,
//     pilot `r.pnl>0?'w':'l'`) zarar dolu · açık tur veri çerçeve + %30 dolgu
//     + nabız (HAREKET) · boş çizgi çerçeve. Yalnız KAPANDI turlar iz doldurur (Server
//     `bitenTur` yalnız KAPANDI'yı sayar; VOID tur izde yer almaz — pilot aynı).
//   · Bilet çubuğu (1.6, :28-34 · :675-681): SL─giriş─TP, sol pay zarar %35, sağ
//     pay amber %35, giriş işareti veri 2 pt, canlı fiyat işareti metin 3 pt,
//     altında SL · ENTRY · TP. Fiyatlar sunucunun (açık tur `gorunurDurum`, tur
//     öncesi önizlemenin `secenekler`i, kapanan tur `sonuc`); konum yerleşimdir.
//   · Tuş metin hâlleri (1.5, :643-648): START ROUND n · ROUND n OPEN · m:ss ·
//     CAMPAIGN DONE · OFFLINE / CONNECTING. n sunucunun `bitenTur + 1`i; geçen
//     süre sunucunun `girisMs`inden, aşağı yuvarlanır (pilot `mmss` `Math.floor`;
//     biçim defter SÜRE sütunuyla tek: `SKM3Bicim.gecen`).
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · KARAR 146) ═══════════════════════════════
//  Fiyat, net, tur sayısı — sunucunun. Burada yalnız ÖLÇEK (fiyatı çubukta yatay
//  konuma yerleştirmek) ve zaman farkı (saat birimi; para değil) var.
//
//  ═══ HAREKET ══════════════════════════════════════════════════════════════
//  Pilot açık daireyi `@keyframes nabiz 1.4s{50%{opacity:.25}}` ile nabızlatır.
//  Train ekranının tek nabız SÜRÜCÜSÜ oynatıcı başlığındaki LIVE rozetidir
//  (`SKDersOynatici` › `train.oynatici.nabiz`, `AmbientGate` kaydı). Açık daire
//  onun EŞİDİR (`AmbientNabizEsi`, 547-b): aynı periyot (`SKCanliRozeti
//  .trainNabizPeriyodu` 1,4 s), aynı duvar saati fazı (`AmbientNabizGorunumu
//  .nabizAnimasyonu`), Core Animation katmanı — kare başına SwiftUI işi yok, ikinci
//  sürücü/kayıt yok. Kapılar sürücünün beşlisi + rozet atıyor (OFFLINE/CONNECTING'de
//  rozet nabzı yok → daire de statik, 547-b d1); kapalıyken daire tam opak.
//
//  ═══ SES ══════════════════════════════════════════════════════════════════
//  Bu parçalar ses çalmaz: tur aç `action`/`tradeOpen` oynatıcının `turAc`ında,
//  KAPANDI `win`/`loss` oynatıcının geçiş sesi (plan §3.3). Pilotta iz/çubuk sesi yok.
//

import SwiftUI

// MARK: - Saf sunum (swiftc fikstürü: `sk_p01_sunum_547_guard`)

// P01-SAF:BAS
// ⚠ Bu blok (BAS…SON) YALNIZ Foundation kullanır: nöbet onu kesip `swiftc` ile
// derler ve davranışı fikstüre karşı koşar. SwiftUI türü girmez.
enum SKP01Sunum {
    /// Renk rolü (görünüm `Color`a çevirir).
    enum Rol: String, Equatable { case veri, zarar, amber, metin, soluk, cizgi }

    // MARK: Tur izi (1.1)

    enum Iz: String, Equatable { case bos, kazanc, kayip, acik }

    /// Sefer uzunluğu `n` (sunucunun `hedefTur`u); kapanan turların netleri SIRAYLA; süren tur var mı.
    /// Açık tur ilk boş yere düşer; `n`i aşan kapanış izde yer almaz.
    static func turIzi(n: Int, kapananNetler: [Int], acikVar: Bool) -> [Iz] {
        guard n > 0 else { return [] }
        return (0..<n).map { i in
            if i < kapananNetler.count { return kapananNetler[i] > 0 ? .kazanc : .kayip }
            return acikVar && i == kapananNetler.count ? .acik : .bos
        }
    }

    struct IzGorunumu: Equatable {
        /// `nil` = dolgu yok.
        let dolgu: Rol?
        let dolguOpakligi: Double
        let cerceve: Rol
    }

    /// Pilot `.dots i` · `.w` · `.l` · `.o` (kazanç SK'de veri — plan §0.3 Temalar, denetim 0.7 BİLİNÇLİ).
    static func izGorunumu(_ iz: Iz) -> IzGorunumu {
        switch iz {
        case .bos: return IzGorunumu(dolgu: nil, dolguOpakligi: 0, cerceve: .cizgi)
        case .kazanc: return IzGorunumu(dolgu: .veri, dolguOpakligi: 1, cerceve: .veri)
        case .kayip: return IzGorunumu(dolgu: .zarar, dolguOpakligi: 1, cerceve: .zarar)
        case .acik: return IzGorunumu(dolgu: .veri, dolguOpakligi: acikDolgu, cerceve: .veri)
        }
    }

    /// Pilot `color-mix(var(--data) 30%, transparent)`.
    static let acikDolgu = 0.3
    /// Pilot `@keyframes nabiz{50%{opacity:.25}}` — açık dairenin nabız dibi (1 → 0,25 → 1).
    static let nabizEnAz = 0.25

    // MARK: Bilet çubuğu (1.6)

    struct Bilet: Equatable {
        /// SL payı (0…1): (giriş − SL) ÷ (TP − SL); TP payı 1 − bu.
        let slPayi: Double
        /// Giriş işaretinin konumu (= SL payı).
        let giris: Double
        /// Canlı / çıkış fiyatı işareti (0…1, kırpılır); `nil` = işaret yok.
        let fiyat: Double?
    }

    /// P01 long: SL < giriş < TP olmalı (sunucunun fiyatları); tutmazsa çubuk yok (uydurma yok).
    static func bilet(giris: Double?, tp: Double?, sl: Double?, fiyat: Double?) -> Bilet? {
        guard let giris, let tp, let sl, giris.isFinite, tp.isFinite, sl.isFinite, sl < giris, giris < tp else { return nil }
        let w = tp - sl
        let g = (giris - sl) / w
        let f = fiyat.flatMap { $0.isFinite ? min(1, max(0, ($0 - sl) / w)) : nil }
        return Bilet(slPayi: g, giris: g, fiyat: f)
    }

    // MARK: Tuş (1.5)

    /// Tur öncesi önizlemenin hâli (görünüm `SKTrainHatasi`ndan çevirir).
    enum Onizleme: String, Equatable {
        /// İlk cevap henüz gelmedi.
        case bekleniyor
        /// Canlı fiyat + ATR geldi.
        case canli
        /// Cevap geldi ama `canli`/`atr` null (taze fiyat yok).
        case fiyatYok
        /// 429 (20/dk) — fiyat düşmedi, sıradaki tikte.
        case sinirli
        /// Sunucuya ulaşılamadı / sunucu hatası.
        case ulasilamadi
        /// Hesap yok · modül kapalı · sefer kapalı · bulunamadı (satırı ayrı yazılır).
        case kalici
    }

    enum Tus: Equatable {
        case baslat(Int)
        /// Süren tur: sıra · sunucunun giriş anı (ms; yoksa süre «—»).
        case acik(Int, girisMs: Double?)
        case seferBitti
        case cevrimdisi
        case baglaniyor
        /// Kalıcı hata: tuş kapalı, metin START ROUND n (sebep hata satırında).
        case kapali(Int)

        /// Yalnız `baslat` basılır.
        var basilir: Bool { if case .baslat = self { return true } else { return false } }
    }

    /// Pilot `draw()` :646-649 sırası: açık tur · sefer bitti · bağlantı hâli · başlat.
    static func tus(seferAcik: Bool, bitenTur: Int, hedefTur: Int?, acikTur: Bool, girisMs: Double?,
                    onizleme: Onizleme) -> Tus {
        let sira = bitenTur + 1
        if acikTur { return .acik(sira, girisMs: girisMs) }
        if !seferAcik { return .seferBitti }
        if let h = hedefTur, bitenTur >= h { return .seferBitti }
        switch onizleme {
        case .bekleniyor: return .baglaniyor
        case .fiyatYok, .ulasilamadi: return .cevrimdisi
        case .kalici: return .kapali(sira)
        case .canli, .sinirli: return .baslat(sira)
        }
    }

    /// Geçen süre (sn, aşağı yuvarlanır; negatif 0) — sunucunun giriş anından cihaz saatine.
    static func gecenSaniye(girisMs: Double, simdiMs: Double) -> Int {
        let s = (simdiMs - girisMs) / 1000
        guard s.isFinite, s > 0 else { return 0 }
        return Int(s.rounded(.down))
    }
}
// P01-SAF:SON

// MARK: - Görünümler

private extension SKP01Sunum.Rol {
    var renk: Color {
        switch self {
        case .veri: return .rdlVeri
        case .zarar: return .rdlZarar
        case .amber: return .rdlAmber
        case .metin: return .rdlMetin
        case .soluk: return .rdlSoluk
        case .cizgi: return .rdlCizgi
        }
    }
}

/// 1.1 · Sefer izi: `n` daire, 6 pt aralık (pilot `.dots` gap 6).
struct SKP01TurIzi: View {
    let izler: [SKP01Sunum.Iz]

    static let cap: CGFloat = 14

    var body: some View {
        HStack(spacing: normalizeWidth(6)) {
            // Açık daire LIVE rozetinin eşi: aynı periyot, aynı faz (HAREKET).
            ForEach(Array(izler.enumerated()), id: \.offset) { _, iz in
                if iz == .acik {
                    AmbientNabizEsi(surucu: "train.oynatici.nabiz", period: SKCanliRozeti.trainNabizPeriyodu, renk: .rdlVeri,
                                    dolgu: SKP01Sunum.acikDolgu, cizgi: 1, dip: SKP01Sunum.nabizEnAz)
                        .frame(width: normalize(Self.cap), height: normalize(Self.cap))
                } else {
                    daire(iz)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(AppLocale.t("sk.train.durum.turSayaci",
                                        SKSayi.sayi(Double(izler.filter { $0 == .kazanc || $0 == .kayip }.count), hane: 0, dil: AppLocale.paraDili),
                                        SKSayi.sayi(Double(izler.count), hane: 0, dil: AppLocale.paraDili)))
    }

    private func daire(_ iz: SKP01Sunum.Iz) -> some View {
        let g = SKP01Sunum.izGorunumu(iz)
        return Circle()
            .fill(g.dolgu.map { $0.renk.opacity(g.dolguOpakligi) } ?? Color.clear)
            .overlay(Circle().stroke(g.cerceve.renk, lineWidth: 1))
            .frame(width: normalize(Self.cap), height: normalize(Self.cap))
    }
}

/// 1.6 · Bilet çubuğu: SL payı zarar %35 · TP payı amber %35 (köşe 4) · giriş işareti veri 2 pt ·
/// fiyat işareti metin 3 pt (çubuğun 4 pt üstüne/altına taşar) · altında SL · ENTRY · TP.
struct SKP01BiletCubugu: View {
    let bilet: SKP01Sunum.Bilet

    static let yukseklik: CGFloat = 14
    static let tasma: CGFloat = 4

    var body: some View {
        VStack(spacing: normalizeHeight(4)) {
            GeometryReader { g in
                let w = g.size.width
                let h = g.size.height
                ZStack(alignment: .leading) {
                    // Pilot `.bar` köşe 4 bütün çubukta (sol pay sol köşeler, sağ pay sağ köşeler) — tek kırpma.
                    HStack(spacing: 0) {
                        Rectangle().fill(SKTrainRolSunum.renk(.sl).opacity(0.35))
                            .frame(width: w * bilet.slPayi)
                        Rectangle().fill(SKTrainRolSunum.renk(.tp).opacity(0.35))
                    }
                    .frame(height: normalizeHeight(Self.yukseklik))
                    .clipShape(RoundedRectangle(cornerRadius: normalize(4)))
                    isaret(w * bilet.giris, genislik: 2, renk: SKTrainRolSunum.renk(.giris), h: h)
                    if let f = bilet.fiyat {
                        isaret(w * f, genislik: 3, renk: .rdlMetin, h: h)
                    }
                }
                .frame(height: h)
            }
            .frame(height: normalizeHeight(Self.yukseklik + 2 * Self.tasma))
            // Etiket rolü tek görünüm: soluk (`sk_etiket_rengi` E1; 546 iz etiketi emsali). Rol rengi çubuk payında ve işarette.
            HStack {
                Text(verbatim: "SL")
                Spacer(minLength: normalizeWidth(8))
                Text(AppLocale.t("sk.m3.piyasa.grafik.giris", value: "ENTRY"))
                Spacer(minLength: normalizeWidth(8))
                Text(verbatim: "TP")
            }
            .rdlYazi(.etiket)
            .foregroundStyle(Color.rdlSoluk)
            .skTekSatir()
        }
        .accessibilityHidden(true)
    }

    private func isaret(_ x: CGFloat, genislik: CGFloat, renk: Color, h: CGFloat) -> some View {
        Rectangle().fill(renk)
            .frame(width: genislik, height: h)
            .offset(x: x - genislik / 2)
    }
}

#if DEBUG
// MARK: - Fikstür önizlemesi (yalnız DEBUG · `-sk_547_p01_onizleme`)

/// Canlı pencerede gelmeyen hâllerin karesi (açık tur nabzı, sefer sonu 10 dolu iz, OFFLINE tuş). Sayılar nöbet
/// fikstürünün örnekleri; metin anahtarları ürününkü (oyuncu metni katalogdan).
struct SKP01Onizleme: View {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_547_p01_onizleme") }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            SKYuzeyKarti(baslik: "547 · FIXTURE") {
                VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                    SKP01TurIzi(izler: SKP01Sunum.turIzi(n: 10, kapananNetler: [120, -80, 0], acikVar: true))
                    if let b = SKP01Sunum.bilet(giris: 100, tp: 102, sl: 99, fiyat: 101.2) { SKP01BiletCubugu(bilet: b) }
                    SKP01Tusu(tus: .acik(4, girisMs: Date().timeIntervalSince1970 * 1000 - 754_000)) {}
                }
            }
            SKYuzeyKarti(baslik: "547 · FIXTURE") {
                VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                    SKP01TurIzi(izler: SKP01Sunum.turIzi(n: 10, kapananNetler: [120, -80, 0, 55, 70, -10, 300, -40, 15, 90], acikVar: false))
                    if let b = SKP01Sunum.bilet(giris: 100, tp: 101, sl: 98, fiyat: 101) { SKP01BiletCubugu(bilet: b) }
                    SKP01Tusu(tus: .seferBitti) {}
                    SKP01Tusu(tus: .cevrimdisi) {}
                    SKP01Tusu(tus: .baglaniyor) {}
                }
            }
        }
    }
}
#endif

/// 1.5 · P01 tuşu: metin hâli saf tablodan; süren turda geçen süre saniyede bir (sunucunun giriş anından).
struct SKP01Tusu: View {
    let tus: SKP01Sunum.Tus
    var mesgul = false
    /// İlk cevap beklenirken tuşun sözü (P11 ara hâl 1 «LOADING», `train:p11.yukleniyor`); `nil` = P01 «CONNECTING» birebir.
    var bekleniyorMetni: String? = nil
    let eylem: () -> Void

    var body: some View {
        if case .acik(let n, let girisMs?) = tus {
            // Kadans tek yardımcıdan (`countdown_kadans` K1): bitiş yok → saniyelik.
            SKSayacTakvimi(CountdownSchedule(deadline: nil, saniyelik: true)) { an in
                let saniye = TimeInterval(SKP01Sunum.gecenSaniye(girisMs: girisMs, simdiMs: an.date.timeIntervalSince1970 * 1000))
                tusGorunumu(Self.acikMetni(n, SKM3Bicim.gecen(saniye)))
            }
        } else {
            tusGorunumu(tus == .baglaniyor ? bekleniyorMetni ?? Self.metin(tus) : Self.metin(tus))
        }
    }

    private func tusGorunumu(_ metin: String) -> some View {
        SKAksiyonTusu(etiket: metin, ikon: tus.basilir ? .yanda("arrow.up") : nil, renk: .rdlVeri,
                      bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44),
                      acik: tus.basilir && !mesgul, basisHaptigi: false, basildi: eylem)
    }

    static func acikMetni(_ n: Int, _ sure: String) -> String {
        AppLocale.t("sk.train.p01.tus.acik", SKSayi.sayi(Double(n), hane: 0, dil: AppLocale.paraDili), sure)
    }

    static func metin(_ t: SKP01Sunum.Tus) -> String {
        let dil = AppLocale.paraDili
        switch t {
        case .baslat(let n), .kapali(let n):
            return AppLocale.t("sk.train.p01.tus.baslat", SKSayi.sayi(Double(n), hane: 0, dil: dil))
        case .acik(let n, _): return acikMetni(n, "—")
        case .seferBitti: return AppLocale.t("sk.train.p01.tus.bitti", value: "CAMPAIGN DONE")
        case .cevrimdisi: return AppLocale.t("sk.rozet.cevrimdisi", value: "OFFLINE")
        case .baglaniyor: return AppLocale.t("sk.rozet.baglaniyor", value: "CONNECTING")
        }
    }
}
