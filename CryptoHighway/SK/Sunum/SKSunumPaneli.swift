//
//  SKSunumPaneli.swift
//  CryptoHighway · Satoshi's Keyboard · sunum paneli (M5 · I6-b)
//
//  PRESENTER DOCK — web `PresenterPanel.tsx`in iOS karşılığı (yalnız M5 gücü)
//  ===========================================================================
//
//  Web panelinin 470 satırının çoğu prototipin istemci simülasyonunu sürer
//  (sahte balina, sohbet patlaması, demo gold) — 2.0'da istemci sonucu
//  ZORLAMAZ ("her şey gerçek"; M5 notu §8 D3). Burada yalnız notun güç kümesi:
//    (a) beat atlama — uyanışın 12 tablo satırı, "Replay first minute"
//    (b) ⓘ modu — ekrandaki her ⓘ nabız atar (`SKSunumBilgiNabzi`)
//    (c) sessiz — CH'nin KENDİ ses ayarı (`sfxEnabled`; `SKSesCalar` başlığı:
//        "İki ayrı 'ses kapalı' olmaz")
//    (d) gecikme p50/p95 + perf HUD kısayolu (`FPSCounterWindow`)
//    (e) saat · zorla — YALNIZ sunucu verdiyse (üretim dışı + kum havuzu)
//  Her bölüm `SKSunumDurumu.cizilir(_:)` ile çizilir; kural `SKSunumKurali`.
//
//  ⚠ METİN EN (KARAR 24 presenter istisnası) ve `Text(verbatim:)`: dizeler
//    `SKSunumMetni` / `SKSunumBicim` [K-BLOK]larında; `Localizable`a girmez.
//  ⚠ KASA: `rdlYazi` büyük harfi UYGULAMA diliyle yapar; TR'de EN metin
//    "FİRST MİNUTE" olurdu (ACTİVİTY sınıfı, `tr_buyuk_ad_guard`; kare
//    2026-10-01'de gördü). Kasalı rollerde metin önceden yerelsiz büyütülür
//    (`buyukHarf(.kod)`: i → I); büyük I, TR kasasında I kalır.
//  ⚠ Bu görünüm KÖK AĞAÇTA DEĞİL, kendi penceresinde (`SKSunumPenceresi`).
//    Sayılar 0,5 sn'de bir okunur (web `setInterval(500)`), dokunuş başına değil.
//

import SwiftUI

struct SKSunumPaneli: View {
    let kapat: () -> Void
    let vurusaAtla: (SKVurus) -> Void

    private let durum = SKSunumDurumu.ortak
    private let saat = SKOyunSaati.ortak
    @AppStorage("sfxEnabled") private var sesAcik = true
    @AppStorage(EffectsSettings.kFPSCounter) private var fpsAcik = false

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            baslik
            sunucuSatiri
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                    if durum.cizilir(.beat) { beatBolumu }
                    yerelDugmeler
                    if durum.cizilir(.gecikme) { cevapBolumu }
                    saatBolumu
                    if durum.cizilir(.zorla) { zorlaBolumu }
                    if durum.bekliyor {
                        satir(SKSunumMetni.bekliyor, renk: .rdlSoluk)
                    } else if let islem = durum.islem {
                        satir(islem, renk: .rdlSoluk)
                    }
                }
            }
        }
        .padding(RDLOlcu.yogunKartIcBosluk)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .cardStyle(accent: .rdlVurgu, fill: .rdlZemin)
    }

    // MARK: Başlık + sunucu

    private var baslik: some View {
        HStack {
            Text(verbatim: SKSunumMetni.baslik.buyukHarf(.kod))
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            Spacer(minLength: 0)
            Button {
                hapticFeedback(style: .light)
                kapat()
            } label: {
                Image(systemName: "xmark")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color.rdlSoluk)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(verbatim: SKSunumMetni.kapat))
        }
    }

    /// Tek satır: yetki özeti, ya da dürüst sebep.
    private var sunucuSatiri: some View {
        let metin: String
        let renk: Color
        if durum.sunucuKapali || durum.hal == .ulasilamadi {
            metin = SKSunumMetni.sunucuKapali
            renk = .rdlAmber
        } else if let y = durum.yetki {
            metin = ([y.ortam.rawValue] + y.roller + (y.kumHavuzu ? [SKSunumMetni.kumHavuzu] : [])
                     + (y.saatOfsetMs != 0 ? [SKSunumBicim.saatOzeti(y.saatOfsetMs)] : []))
                .joined(separator: " · ")
            renk = .rdlSoluk
        } else if durum.sonYanit == .oturumYok {
            metin = SKSunumMetni.oturumYok
            renk = .rdlAmber
        } else {
            metin = SKSunumMetni.sunucuYok
            renk = .rdlAmber
        }
        return satir(metin, renk: renk)
    }

    // MARK: (a) beat

    private var beatBolumu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            bolumBasligi(SKSunumMetni.ilkDakika)
            Menu {
                ForEach(SKUyanisVuruslari.tablo, id: \.self) { v in
                    Button {
                        hapticFeedback(style: .light)
                        vurusaAtla(v)
                    } label: {
                        Text(verbatim: SKSunumMetni.vuruslar[v] ?? v.rawValue)
                    }
                }
            } label: {
                SKSunumDugmesi(metin: SKSunumMetni.atla, aktif: false)
            }
            Button {
                hapticFeedback(style: .light)
                vurusaAtla(.intro)
            } label: {
                SKSunumDugmesi(metin: SKSunumMetni.tekrar, aktif: false)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: (b) (c) (d) yerel anahtarlar

    private var yerelDugmeler: some View {
        HStack(spacing: normalizeWidth(6)) {
            if durum.cizilir(.bilgi) {
                Button {
                    hapticFeedback(style: .light)
                    durum.bilgiModunuDegistir()
                } label: {
                    SKSunumDugmesi(metin: SKSunumMetni.bilgiModu, aktif: durum.bilgiModu)
                }
                .buttonStyle(.plain)
                // Kare/ölçüm sondası (`-probeAction sunum.bilgi`, yalnız DEBUG): SwiftUI'da
                // `-probeTap` tutmuyor (`ProbeActions` başlığı); düğmenin eylemini çağırır.
                .probeEylem("sunum.bilgi") { durum.bilgiModunuDegistir() }
            }
            if durum.cizilir(.sessiz) {
                Button {
                    hapticFeedback(style: .light)
                    sesAcik.toggle()
                } label: {
                    SKSunumDugmesi(metin: SKSunumMetni.sessiz, aktif: !sesAcik)
                }
                .buttonStyle(.plain)
            }
            if durum.cizilir(.gecikme) {
                Button {
                    hapticFeedback(style: .light)
                    fpsAcik.toggle()
                    FPSCounterWindow.sync()
                } label: {
                    SKSunumDugmesi(metin: SKSunumMetni.perfHud, aktif: fpsAcik)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var cevapBolumu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            bolumBasligi(SKSunumMetni.cevap)
            TimelineView(.periodic(from: .now, by: 0.5)) { _ in
                let o = durum.gecikme.ozet
                satir(o.sayi == 0 ? SKSunumMetni.ornekYok : SKSunumBicim.gecikme(o), renk: .rdlMetin)
            }
        }
    }

    // MARK: (e) saat · zorla

    private var saatBolumu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            bolumBasligi(SKSunumMetni.saat)
            TimelineView(.periodic(from: .now, by: 0.5)) { _ in
                satir(saat.durum == .hizalandi ? SKSunumBicim.oyunSaati(saat.simdiEpochMs, rttMs: saat.gidisDonusMs)
                                               : SKSunumMetni.hizalanmadi,
                      renk: saat.durum == .hizalandi ? .rdlMetin : .rdlAmber)
            }
            if durum.cizilir(.saat) {
                HStack(spacing: normalizeWidth(6)) {
                    ForEach(SKSunumKurali.saatAdimlariMs, id: \.self) { adim in
                        Button {
                            hapticFeedback(style: .light)
                            Task { await durum.saatKaydir(adim) }
                        } label: {
                            SKSunumDugmesi(metin: SKSunumBicim.adim(adim), aktif: false)
                        }
                        .buttonStyle(.plain)
                    }
                    Button {
                        hapticFeedback(style: .light)
                        Task { await durum.saatKaydir(nil) }
                    } label: {
                        SKSunumDugmesi(metin: SKSunumMetni.gercek, aktif: durum.yetki?.saatOfsetMs == 0)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var zorlaBolumu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            bolumBasligi(SKSunumMetni.zorla)
            HStack(spacing: normalizeWidth(6)) {
                ForEach(durum.yetki?.zorlaTurleri ?? [], id: \.self) { tur in
                    Button {
                        hapticFeedback(style: .light)
                        Task { await durum.zorla(tur) }
                    } label: {
                        SKSunumDugmesi(metin: tur == "relic" ? SKSunumMetni.zorlaRelic : SKSunumMetni.zorlaItem,
                                       aktif: false)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: Parçalar

    private func bolumBasligi(_ metin: String) -> some View {
        Text(verbatim: metin.buyukHarf(.kod))
            .rdlYazi(.etiket)
            .foregroundStyle(Color.rdlSoluk)
            .skTekSatir()
    }

    private func satir(_ metin: String, renk: Color) -> some View {
        Text(verbatim: metin)
            .rdlYazi(.satirMetni)
            .monospacedDigit()
            .foregroundStyle(renk)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Panelin düğmesi — çip geometrisi (`RDLOlcu.cipKosesi`), seçiliyken vurgu dolgusu.
struct SKSunumDugmesi: View {
    let metin: String
    let aktif: Bool

    var body: some View {
        Text(verbatim: metin.buyukHarf(.kod))
            .rdlYazi(.dugme)
            .skTekSatir()
            .foregroundStyle(aktif ? Color.rdlVurguUstu : Color.rdlVurgu)
            .rdlTusIcBoslugu(.dugme, 8)
            .frame(minHeight: 44)
            .background(aktif ? Color.rdlVurgu : .clear,
                        in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
            .overlay(RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
                .stroke(Color.rdlCizgi, lineWidth: 1))
            .contentShape(Rectangle())
    }
}

// MARK: - ⓘ modu

/// `SKBilgiDugmesi`nin TEK kancası: ⓘ modu açıkken her ⓘ nabız atar.
/// Kapalıyken boş kapanış: sürücü yok, kare başına iş yok.
///
/// ⓘ'nin kendisi (`content`) TEK kez çizilir; ⓘ modu yalnız arka/ön katmanı
/// açıp kapar (Blok 384 · DERSLER KARAR 119 O1, rol kuralı). Eski hâl
/// `if bilgiModu { content.modifier(…) } else { content }` idi: ⓘ modu her
/// açılıp kapandığında ekrandaki her ⓘ YENİ kimlikle yeniden kuruluyordu.
/// Nöbet: `tools/perf/kabuk_kimlik_guard.py` Y5.
struct SKSunumBilgiNabzi: ViewModifier {
    func body(content: Content) -> some View {
        let acik = SKSunumDurumu.ortak.bilgiModu
        content
            .background { if acik { SKSunumBilgiNabziArka() } }
            .overlay { if acik { SKSunumBilgiNabziHalka() } }
    }
}

/// Sürücü `AmbientNabiz` (543-b katman kipi · 20 fps taban, Hareketi Azalt · Düşük Güç · ön plan
/// kapıları — kapalıyken statik vurgu). Anahtar katman ÖRNEĞİ başınadır: ⓘ
/// modu ekranın birden çok ⓘ'sini bilerek birlikte yakar; faz zamandan
/// türediği için hepsi — ve bir ⓘ'nin arka dolgusu ile halkası — AYNI nefesi
/// alır. Periyot M0 `animate-pulse` (2 sn). Dolgu ⓘ'nin ARKASINDA, halka
/// ÖNÜNDE (eski `.background` / `.overlay` sırası aynen).
private struct SKSunumBilgiNabziArka: View {
    @State private var anahtar = "sk.sunum.bilgi.arka." + UUID().uuidString
    #if DEBUG
    @Environment(\.accessibilityReduceMotion) private var hareketAzalt
    #endif

    var body: some View {
        // 543-b: `Circle().fill(Color.rdlVurgu.opacity(0.18 + 0.22 * faz))` → katman kipi, aynı eğri.
        AmbientNabiz(screenKey: anahtar, period: SKCanliRozeti.nabizPeriyodu,
                     renk: .rdlVurgu, bicim: .nokta(dip: 0.18, tepe: 0.40))
        #if DEBUG
        .onAppear {
            // Kare koşusu: nabız kapısının dört şartı (AmbientNabiz `nabizAcik`).
            NSLog("[skSunum] ⓘ nabız kapısı: ambient %d · hareketAzalt %d · düşükGüç %d · önde %d",
                  EffectsSettings.ambientOn ? 1 : 0, hareketAzalt ? 1 : 0,
                  ProcessInfo.processInfo.isLowPowerModeEnabled ? 1 : 0,
                  UIApplication.shared.applicationState == .active ? 1 : 0)
        }
        #endif
    }
}

private struct SKSunumBilgiNabziHalka: View {
    @State private var anahtar = "sk.sunum.bilgi.halka." + UUID().uuidString

    var body: some View {
        // 543-b: `Circle().stroke(Color.rdlVurgu, lineWidth: 1).scaleEffect(1 + 0.35 * faz).opacity(1 - faz)`
        // → katman kipi, aynı eğri.
        AmbientNabiz(screenKey: anahtar, period: SKCanliRozeti.nabizPeriyodu,
                     renk: .rdlVurgu, bicim: .halka(cizgi: 1, olcek: 0.35))
    }
}
