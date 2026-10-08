//
//  SKBtcFallEkrani.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · BTC FALL ekranı (I5-e)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Pro rayının BTC FALL çipi buraya iter. Oyun paneli tam bir görünür alan
//  yüksekliğindedir: HUD (SCORE · NEXT · BEST HERE) → kutu (`SKView`) →
//  dört güç. Altında merdiven (dokuz kademe ve doğum puanı). Açıklama ⓘ'de
//  (`btcfall.*`, ev Server) — iki katman kuralı.
//
//  ═══ PERF (notu §6) ═══════════════════════════════════════════════════════
//  `SKView` (`SKBtcFallGorunumu`) 120 Hz ister, yalnız koşu canlıyken ve ekran görünürken
//  çizer (`isPaused`); üstünde cam/malzeme YOK (HUD düz metin, kapsül dışarıda).
//  Koşu canlıyken kaydırma kapalı: sürükleme kutuya gider, sayfa kaymaz.
//

import SpriteKit
import SwiftUI

struct SKBtcFallEkrani: View {
    /// Kökün tuttuğu model (kök kaydırmayı koşu canlıyken kapatır).
    let oyun: SKBtcFallOyunu
    @State private var gorunur = false
    /// Uygulama önde mi. ⚠ `\.scenePhase` bu UIKit-yaşam-döngülü uygulamada hep
    /// `.background` döner (ölçüldü 2026-10-01) — `UIApplication` bildirimleri okunur.
    @State private var onde = UIApplication.shared.applicationState == .active
    @Environment(\.accessibilityReduceMotion) private var hareketiAzalt

    /// Sahne çizilsin mi: görünür + uygulama önde + koşu canlı.
    private var cizer: Bool { gorunur && onde && oyun.asama == .canli && !oyun.cikisSoruluyor }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            oyunPaneli
                .containerRelativeFrame(.vertical) { boy, _ in boy - AltSeritAcikligi.pay - normalize(24) }
            SKBtcFallMerdiveni(oyun: oyun)
        }
        .padding(normalize(12))
        .padding(.bottom, AltSeritAcikligi.pay)
        .onAppear {
            gorunur = true
            oyun.sahne.hareketiAzalt = hareketiAzalt
            oyun.ac()
        }
        .onDisappear {
            gorunur = false
            oyun.kapat()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            onde = false
            oyun.sakla()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            onde = true
        }
        .skBtcFallProbu(oyun)
    }

    // ── Oyun paneli ───────────────────────────────────────────────────────

    private var oyunPaneli: some View {
        SKYuzeyKarti(baslik: SKBtcFallMetin.t("btcfall.play.title"), bilgi: "btcfall.page", rozet: rozet) {
            VStack(spacing: normalizeHeight(8)) {
                SKBtcFallHud(oyun: oyun)
                GeometryReader { g in
                    let oran = oyun.sahne.dunya.pencereOrani
                    let y = min(g.size.height, g.size.width / oran)
                    kutu
                        .frame(width: y * oran, height: y)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                SKBtcFallGucleri(oyun: oyun)
            }
        }
    }

    private var rozet: SKRozet? {
        switch oyun.asama {
        case .canli: return SKRozet(metin: AppLocale.t("sk.rozet.canli", value: "LIVE"), renk: .rdlVeri, bicim: .cerceve, nokta: true)
        case .gonderiliyor: return SKRozet(metin: SKBtcFallMetin.t("btcfall.verify.wait.short"), renk: .rdlSoluk, bicim: .ciplak)
        default: return nil
        }
    }

    private var kutu: some View {
        ZStack {
            SKBtcFallGorunumu(sahne: oyun.sahne, duraklat: !cizer,
                              zemin: UIColor(Color.rdlKart), metin: UIColor(Color.rdlMetin))
                .accessibilityElement()
                .accessibilityLabel(SKBtcFallMetin.t("btcfall.a11y.box"))
                .accessibilityHint(SKBtcFallMetin.t("btcfall.a11y.hint"))
                .accessibilityAdjustableAction { yon in
                    guard let x = oyun.sahne.eldekiX else { return }
                    let adim = (oyun.sahne.eldekiSinir.upperBound - oyun.sahne.eldekiSinir.lowerBound) / 8
                    oyun.sahne.eldekiniTasi(yon == .increment ? x + adim : x - adim)
                }
                .accessibilityAction { oyun.sahne.birak() }
            SKBtcFallKatmanlari(oyun: oyun)
        }
        .clipShape(RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
    }
}

// MARK: - HUD

/// SCORE · NEXT · BEST HERE (Unity HUD skoru + `NextItemPanelUI`). Ayrı görünüm:
/// sayılar her olayda değişir, yalnız bu kutu yeniden çizilir (ekranın gövdesi değil).
struct SKBtcFallHud: View {
    let oyun: SKBtcFallOyunu

    var body: some View {
        HStack(alignment: .top, spacing: normalizeWidth(8)) {
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                SKYuzeyEtiketi(metin: SKBtcFallMetin.t("btcfall.hud.score"), bilgi: "btcfall.score")
                SKYuzeyDegeri(metin: SKBtcFallBicim.sayi(oyun.sonuc?.serverScore ?? oyun.gosterilenPuan), renk: .rdlVurgu)
                    .contentTransition(.numericText(value: Double(oyun.gosterilenPuan)))
                Text(verbatim: String(format: SKBtcFallMetin.t("btcfall.hud.counts"), oyun.birlesme, oyun.dusus))
                    .rdlYazi(.bilgi)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(spacing: normalizeHeight(2)) {
                SKYuzeyEtiketi(metin: SKBtcFallMetin.t("btcfall.hud.next"), bilgi: "btcfall.tiers")
                ZStack {
                    Image("BtcFallSiradakiKutu").resizable().scaledToFit()
                    if oyun.asama == .canli, let k = oyun.siradakiKademe {
                        SKBtcFallLogo(kademe: k, boy: 22).id(oyun.dusus)
                    }
                }
                .frame(width: normalize(40), height: normalize(36))
                .accessibilityElement()
                .accessibilityLabel(oyun.siradakiKademe.map { String(format: SKBtcFallMetin.t("btcfall.hud.tier"), $0) } ?? "—")
            }
            VStack(alignment: .trailing, spacing: normalizeHeight(2)) {
                SKYuzeyEtiketi(metin: SKBtcFallMetin.t("btcfall.hud.best"))
                SKYuzeyDegeri(metin: SKBtcFallBicim.sayi(oyun.enIyi), renk: .rdlMetin)
                Text(verbatim: String(format: SKBtcFallMetin.t("btcfall.hud.tier"), max(1, oyun.enYuksek)))
                    .rdlYazi(.bilgi)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }
}

// MARK: - Logo

/// Kademenin logosu (sanat; marka adı metinde geçmez).
struct SKBtcFallLogo: View {
    let kademe: Int
    var boy: CGFloat = 24

    var body: some View {
        Image(SKBtcFallVarlik.logoAdi(kademe))
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: normalize(boy), height: normalize(boy))
            .accessibilityLabel(String(format: SKBtcFallMetin.t("btcfall.hud.tier"), kademe))
    }
}

enum SKBtcFallBicim {
    private static let bicim: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.maximumFractionDigits = 0
        return f
    }()

    static func sayi(_ n: Int) -> String { bicim.string(from: NSNumber(value: n)) ?? "\(n)" }

    /// P1X → sanal dolar (h.34: 100 P1X = 1 $, P1X adı görünmez).
    static func dolar(_ p1x: Int) -> String { SKSanalDolar.metin(Double(p1x) / 100, dil: AppLocale.paraDili) }
}

// MARK: - Güçler (Unity `PowerUpUI` · `PowerUpButton`)

struct SKBtcFallGucleri: View {
    let oyun: SKBtcFallOyunu

    var body: some View {
        VStack(spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(6)) {
                ForEach(SKBtcFallGucu.allCases, id: \.self) { g in
                    SKBtcFallGucTusu(oyun: oyun, guc: g)
                }
            }
            // Seçim yönergesi + END RUN — satır her zaman yer tutar (kutu boyu oynamaz).
            HStack(spacing: normalizeWidth(8)) {
                if let g = oyun.secilenGuc {
                    SKYuzeyDurumu(metin: SKBtcFallMetin.t(SKBtcFallSahnesi.hedefSayisi(g) == 2
                                                          ? "btcfall.powers.pick2" : "btcfall.powers.pick1"),
                                  renk: .rdlVurgu)
                }
                Spacer(minLength: 0)
                if oyun.asama == .canli && !oyun.cikisSoruluyor {
                    SKAksiyonTusu(etiket: SKBtcFallMetin.t("btcfall.leave"), renk: .rdlSoluk, bicim: .tus(golge: 0),
                                  boy: .sabit(genislik: 150, yukseklik: 30)) {
                        oyun.cikisiSor(true)
                    }
                }
            }
            .frame(minHeight: normalize(30))
        }
    }
}

struct SKBtcFallGucTusu: View {
    let oyun: SKBtcFallOyunu
    let guc: SKBtcFallGucu

    private var ikon: String {
        switch guc {
        case .tokenBurn: return "BtcFallGucBurn"
        case .pumpIt: return "BtcFallGucPump"
        case .p2pSwap: return "BtcFallGucSwap"
        case .dustSweep: return "BtcFallGucDustSweep"
        }
    }

    private var ad: String { SKBtcFallMetin.t("btcfall.power.\(guc.rawValue.lowercased())") }

    /// Tuş neden kapalı: stok yok · bekliyor · koşu yok.
    private var kapaliNedeni: String {
        // Stok koşunun `start` cevabıyla gelir; ondan önce bilinmez (0 değil).
        if !oyun.stokBilinir { return SKBtcFallMetin.t("btcfall.powers.unknown") }
        if oyun.kalanStok(guc) == 0 { return SKBtcFallMetin.t("btcfall.powers.none") }
        if oyun.beklemeBitisi(guc) != nil { return SKBtcFallMetin.t("btcfall.powers.wait") }
        if oyun.asama != .canli {
            return String(format: SKBtcFallMetin.t("btcfall.powers.idle"), oyun.kalanStok(guc))
        }
        return SKBtcFallMetin.t("btcfall.powers.busy")
    }

    var body: some View {
        let acik = oyun.gucKullanilabilir(guc)
        let secili = oyun.secilenGuc == guc
        Button {
            hapticFeedback(style: .light)
            oyun.gucTusu(guc)
        } label: {
            VStack(spacing: normalizeHeight(2)) {
                Image(ikon)
                    .resizable()
                    .scaledToFit()
                    .overlay(alignment: .bottom) {
                        // Bekleme göstergesi (Unity `cooldownOverlay.fillAmount`): 5 sn'de
                        // boşalır. Sistem zamanlayıcılı ilerleme — kare döngüsü/animasyon yok.
                        if let bitis = oyun.beklemeBitisi(guc) {
                            ProgressView(timerInterval: bitis.addingTimeInterval(-Double(SKBtcFallKurali.gucBeklemeMs) / 1000)...bitis,
                                         countsDown: true, label: { EmptyView() }, currentValueLabel: { EmptyView() })
                                .progressViewStyle(.linear)
                                .tint(Color.rdlVurgu)
                                .padding(.horizontal, normalize(4))
                        }
                    }
                if !acik && !secili {
                    // Kapalı tuş NEDENİNİ söyler (`olu_tap_guard`).
                    Text(verbatim: kapaliNedeni)
                        .rdlYazi(.bilgi)
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                } else {
                    Text(verbatim: String(format: SKBtcFallMetin.t("btcfall.powers.stock"), oyun.kalanStok(guc)))
                        .rdlYazi(.bilgi)
                        .foregroundStyle(secili ? Color.rdlVurgu : Color.rdlSoluk)
                        .skTekSatir()
                }
            }
            .padding(normalize(2))
            .overlay(RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
                .stroke(secili ? Color.rdlVurgu : Color.rdlCizgi, lineWidth: secili ? 2 : 1))
        }
        .buttonStyle(.plain)
        .disabled(!acik && !secili)
        .opacity(acik || secili ? 1 : 0.4)
        .frame(maxWidth: .infinity)
        .accessibilityLabel(ad)
        .accessibilityHint(SKBtcFallMetin.t("btcfall.power.\(guc.rawValue.lowercased()).describe"))
    }
}

// MARK: - Merdiven

struct SKBtcFallMerdiveni: View {
    let oyun: SKBtcFallOyunu

    var body: some View {
        let enYuksek = oyun.enYuksek
        SKYuzeyKarti(baslik: SKBtcFallMetin.t("btcfall.ladder.title"), bilgi: "btcfall.tiers") {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                ForEach(1...SKBtcFallKurali.tepeKademe, id: \.self) { k in
                    HStack(spacing: normalizeWidth(8)) {
                        Text(verbatim: "\(k)")
                            .rdlYazi(.satirMetni)
                            .fontWeight(.bold)
                            .foregroundStyle(k <= enYuksek ? Color.rdlVurgu : Color.rdlSoluk)
                            .frame(width: normalize(16), alignment: .trailing)
                        SKBtcFallLogo(kademe: k, boy: 22)
                        Text(verbatim: String(format: SKBtcFallMetin.t("btcfall.hud.tier"), k))
                            .rdlYazi(.satirMetni)
                            .foregroundStyle(k <= enYuksek ? Color.rdlMetin : Color.rdlSoluk)
                            .skTekSatir()
                        Spacer(minLength: normalizeWidth(4))
                        Text(verbatim: k == 1 ? "—" : "+\(SKBtcFallBicim.sayi(SKBtcFallKurali.kademePuani(k)))")
                            .rdlYazi(.satirMetni)
                            .foregroundStyle(k <= enYuksek ? Color.rdlVurgu : Color.rdlSoluk)
                    }
                }
                SKYuzeyDurumu(metin: SKBtcFallMetin.t("btcfall.ladder.points"))
            }
        }
    }
}
