//
//  SKTerminalKoku.swift
//  CryptoHighway · Satoshi's Keyboard · CryptoTerminal kökü (M1-D I-a)
//
//  ═══ KÖK CÜMLE (mimari notu §2) ═══════════════════════════════════════════
//  Fun ve Ranked'in gövdesi. Kabuk, üst çubuk, ray, pil ve alt kapsül
//  MEVCUT (`SKKokKabuk`); terminal yalnız gövdedir: yerleşim B (plan §0.3),
//  jup.ag yoğunluğu (kart içi 10, bölüm arası 8, grafik 240), tek satır
//  sözleşmesi, iki katman kuralı (`SKYuzeyEtiketi` · ⓘ).
//
//  ═══ KÖK DİSİPLİNİ (not §6 · kök yaprak kuralı) ═══════════════════════════
//  Bu gövde `PriceStore`u, saati ve kaydırma ofsetini OKUMAZ. Yüksek
//  frekanslı kaynak yalnız yapraklarda (`SKTerminalBeslemeOkuyucu`,
//  `TimelineView`). Kök `SKTerminalServisi.ortak`ı gözler (pozisyon
//  listesi, işlem kaydı, bayrak) — o nesne saniyede değil olayda değişir.
//  Tip denetleyici duvarı: gövde alt görünümlere bölünür (not §8 riskler).
//
//  ═══ İKİ KANAL (plan §0.3 alt navigatör) ═════════════════════════════════
//  `skTepeye` → gerçek tepeye, animasyonsuz (CryptoView emsali A4).
//  `skTekrarBasis` → tepedeyken yenile: `SKTerminalServisi.yenile()`.
//  ⚠ Tepe işareti 1 pt, 0 değil — ölçüldü (CryptoView, iOS 27 sim):
//    0 pt'lik işarete `scrollTo` sayfayı oynatmadı.
//
//  ═══ BUGÜN NE VAR (not §8) ════════════════════════════════════════════════
//  I-a kök + kanallar + `SKGrafikBasligi` · I-b `SKPazarListesi` ·
//  `SKFiyatGrafigi` (price line yuvası) · `SKEmirPaneli` + kotasyon · I-d
//  [Ranked] `SKKulvarPaneli` · `SKAkisPaneli` · `SKJetonKarti` (dürüst
//  kapalı) · [Fun] `SKAjanPaneli` (h.45) · `SKTahtaPaneli` · `SKSohbetPaneli`.
//  Pozisyon kartı, işlem kaydı ve klavye yuvası I-c'de (S1-c). Olmayan
//  parçanın yerine sahte kart konmaz — kök yalnız gerçek olanı çizer.
//

import SwiftUI

struct SKTerminalKoku: View {
    let mod: SKMod

    @Environment(\.skTepeye) private var tepeye
    @Environment(\.skTekrarBasis) private var tekrarBasis
    /// Kökün gözlediği tek nesne (seçili piyasa · form · kotasyon · durum).
    private var durum = SKTerminalDurumu.ortak

    private static let tepe = "sk.terminal.tepe"
    private static let kulvar = "sk.terminal.kulvar"
    private static let akis = "sk.terminal.akis"
    private static let ajan = "sk.terminal.ajan"
    private static let tahta = "sk.terminal.tahta"
    /// SK·AI paneli Fun'da açık, Ranked'de kapalı doğar (prototip; ⓘ agent.panel).
    @State private var ajanAcik: Bool

    init(mod: SKMod) {
        self.mod = mod
        _ajanAcik = State(initialValue: mod == .fun)
    }

    var body: some View {
        ScrollViewReader { okuyucu in
            ScrollView {
                LazyVStack(spacing: normalize(8)) {
                    Color.clear.frame(height: 1).id(Self.tepe)
                    SKPazarListesi()
                    SKGrafikBasligi(sembol: durum.sembol)
                    SKFiyatGrafigi(sembol: durum.sembol, cizgiler: SKTerminalCizgiler.onizleme(durum))
                    SKEmirPaneli(mod: mod)
                    if mod == .ranked { SKKulvarPaneli().id(Self.kulvar) }
                    SKAkisPaneli().id(Self.akis)
                    SKJetonKarti()
                    if mod == .fun {
                        SKAjanPaneli(mod: mod, acik: $ajanAcik).id(Self.ajan)
                        SKTahtaPaneli().id(Self.tahta)
                        SKSohbetPaneli()
                    }
                }
                .padding(.horizontal, normalize(16))
                .padding(.bottom, normalize(16))
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color.rdlZemin)
            .onChange(of: tepeye) { _, _ in
                // Dünya girişi / çift dokunuş (A4 · A5): gerçek tepeye, ANİMASYONSUZ.
                var t = Transaction()
                t.disablesAnimations = true
                withTransaction(t) { okuyucu.scrollTo(Self.tepe, anchor: .top) }
            }
            .onChange(of: tekrarBasis) { _, _ in
                Task { await SKTerminalServisi.ortak.yenile() }
            }
            .task { await SKTerminalServisi.ortak.yukle() }
            .onAppear { kareProbu(okuyucu) }
        }
    }

    /// 🔴 KARE ARGÜMANI — `-sk_terminal_kaydir <kulvar|akis|ajan|tahta>`,
    /// DEBUG-ONLY (emsal `-sk_yol`, `-sk_cekmece`: `xcrun simctl` kaydıramaz,
    /// bu Mac'te dokunma sürücüsü kapalı; ölçülemeyen şeye "ölçüldü" demek
    /// yerine ölçülebilir kapı). Gecikme: ilk kurulum + servis cevabı.
    private func kareProbu(_ okuyucu: ScrollViewProxy) {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        guard let ix = a.firstIndex(of: "-sk_terminal_kaydir"), ix + 1 < a.count else { return }
        let hedef: String
        switch a[ix + 1] {
        case "kulvar": hedef = Self.kulvar
        case "akis": hedef = Self.akis
        case "ajan": hedef = Self.ajan
        case "tahta": hedef = Self.tahta
        default: return
        }
        // LazyVStack: hedef henüz kurulmamış olabilir; birkaç kez denenir (ölçüldü:
        // tek 2,5 s'lik deneme ikinci koşuda tepede kaldı).
        for gecikme in [1.5, 3.0, 4.5, 6.0] {
            DispatchQueue.main.asyncAfter(deadline: .now() + gecikme) {
                var t = Transaction()
                t.disablesAnimations = true
                withTransaction(t) { okuyucu.scrollTo(hedef, anchor: .top) }
            }
        }
        #endif
    }
}

// MARK: - Grafik başlığı (yaprak)

/// "BTC / USDT · 1 MIN" · `$81,100.00` · ● LIVE · VIRTUAL $ · ⓘ terminal.chart
/// (M0 `after-tall.png` fiyat başlığı). Fiyat yalnız canlı: LIVE değilken
/// büyük değer "—", OFFLINE'da son görülen fiyat "son görülen · N s" ile durur.
struct SKGrafikBasligi: View {
    let sembol: String

    var body: some View {
        SKTerminalBeslemeOkuyucu(sembol: sembol) { durum, tik, yasMs in
            VStack(alignment: .leading, spacing: normalize(6)) {
                HStack(spacing: normalize(6)) {
                    SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.grafik.baslik", sembol))
                    Spacer(minLength: 0)
                    SKCanliRozeti(durum: durum, nabiz: true)
                    SKSanalDolarRozeti()
                    SKBilgiDugmesi(kimlik: "terminal.chart")
                        .frame(height: RDLOlcu.bilgiCapi)   // 44'lük dokunma alanı taşar, satır ince kalır
                }
                HStack(alignment: .firstTextBaseline, spacing: normalize(8)) {
                    SKYuzeyDegeri(metin: durum == .canli ? SKSanalDolar.metin(tik?.price ?? .nan) : "—",
                                  renk: .rdlVeri)
                        .monospacedDigit()
                        .contentTransition(.numericText())
                    switch durum {
                    case .cevrimdisi:
                        if let tik, let yasMs {
                            SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.sonGorulen",
                                                             SKSanalDolar.metin(tik.price), yasMs / 1000))
                        }
                        SKIzKodu("FK6JTC1W")
                    case .baglaniyor:
                        SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.baglaniyor", value: "Connecting to live prices · up to 8 s"))
                    case .canli:
                        EmptyView()
                    }
                }
            }
            .padding(RDLOlcu.yogunKartIcBosluk)
            .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
            .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
        }
    }
}

// MARK: - Fiyat çizgileri (form önizlemesi)

enum SKTerminalCizgiler {
    /// Emir formundaki TP / SL / TRAIL girdileri grafiğe çizgi olarak iner
    /// (girildiği an; stil ⓘ terminal.chart ile aynı). Pozisyon çizgileri
    /// (ENTRY · LIQ · TRAIL) I-c'de eklenir.
    @MainActor static func onizleme(_ d: SKTerminalDurumu) -> [SKFiyatCizgisi] {
        var c: [SKFiyatCizgisi] = []
        if let tp = d.tp, tp > 0 {
            c.append(SKFiyatCizgisi(id: "form.tp", fiyat: tp, renkHex: SKTemaHex.amber, stil: .kesik, baslik: "TP"))
        }
        if let sl = d.sl, sl > 0 {
            c.append(SKFiyatCizgisi(id: "form.sl", fiyat: sl, renkHex: SKTemaHex.zarar, stil: .noktali, baslik: "SL"))
        }
        return c
    }
}
