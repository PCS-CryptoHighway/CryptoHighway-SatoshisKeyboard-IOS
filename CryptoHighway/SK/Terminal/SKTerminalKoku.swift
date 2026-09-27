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
//  ═══ I-a'DA NE VAR ═══════════════════════════════════════════════════════
//  Kök + kanallar + `SKGrafikBasligi` (canlı BTC fiyatı · LIVE/CONNECTING/
//  OFFLINE rozeti · VIRTUAL $ · ⓘ terminal.chart). Market şeridi, grafik,
//  emir paneli I-b'de; pozisyon kartı ve işlem kaydı I-c'de; SK·AI, tahta,
//  sohbet, akış, kulvar I-d'de (not §8). Olmayan parçanın yerine sahte kart
//  konmaz — kök yalnız gerçek olanı çizer.
//

import SwiftUI

struct SKTerminalKoku: View {
    let mod: SKMod

    @Environment(\.skTepeye) private var tepeye
    @Environment(\.skTekrarBasis) private var tekrarBasis

    private static let tepe = "sk.terminal.tepe"

    var body: some View {
        ScrollViewReader { okuyucu in
            ScrollView {
                LazyVStack(spacing: normalize(8)) {
                    Color.clear.frame(height: 1).id(Self.tepe)
                    SKGrafikBasligi(sembol: "BTC")
                }
                .padding(.horizontal, normalize(16))
            }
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
        }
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
