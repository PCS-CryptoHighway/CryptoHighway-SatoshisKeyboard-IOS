//
//  SKKlavyeYuvasi.swift
//  CryptoHighway · Satoshi's Keyboard · EQUIPPED KEYBOARD (M1-D I-c)
//
//  ═══ NE (M0 `after-slice1/2.png` · mimari notu §2 · prototip `KeyboardDock.tsx`) ═
//  "EQUIPPED KEYBOARD" · ⓘ terminal.heat · `SKKlavyeSanati` (kademe, uyanık =
//  pozisyon açık || kademe ≠ standard, ısı = pnl % / 5) · klavye adı · "2.0x"
//  ⓘ terminal.leverage · "batteries N gold" ⓘ terminal.battery.
//
//  ═══ KLAVYEYİ SUNUCU BİLİR (K3 · h.29) ════════════════════════════════════
//  Ad ve kademe sunucunun klavye özetinden (`quote.keyboard` → açık
//  pozisyonun `keyboard`; birlesim-6 tur 15, nöbet `sk_manip_klavye_guard`
//  M7); özet yoksa ad "—", sanatın kademesi kaldıraçtan bantla (`SKAjan.kademe`). Fun bugün Standard 1,0× (K3) — kart bunu olduğu
//  gibi basar. Batarya = gold (K1: pozisyon başına max(1, ⌊kaldıraç⌋));
//  sayı `UserViewModel.goldItem`den, yoksa "—" (uydurma yok). Ranked K2 ile
//  kapalı: H2O satırı yazılmaz.
//
//  ═══ ISI VE BUHAR (prototip) ═════════════════════════════════════════════
//  Açık SK_1 pozisyonun işareti besleme okuyucusunun 1 s kadansında hesaplanır
//  (ısı değişimi ≤ 4 Hz, not §6); pnl % < −1 iken buhar (`SKParcacikHavuzu`,
//  en çok 5 s'de bir). Parçacık tuvali kökün overlay'idir.
//

import SwiftUI

struct SKKlavyeYuvasi: View {
    var servis = SKTerminalServisi.ortak
    var durum = SKTerminalDurumu.ortak

    @EnvironmentObject private var userVM: UserViewModel
    @State private var klavyeCercevesi: CGRect = .zero
    @State private var sonBuhar: Date = .distantPast

    /// Prototip `setHeat(m.pnlPct / 5)`.
    static let isiBoleni = 5.0
    /// Prototip `m.pnlPct < -1` → buhar.
    static let buharEsigiPct = -1.0
    static let buharAraligiSn = 5.0

    /// Kuşanılmış klavyenin SUNUCU özeti: önce kotasyonun (`quote.keyboard`),
    /// sonra açık SK_1 pozisyonun (`PositionDTO.keyboard`). Prototip
    /// `KeyboardDock.tsx` `displayName(equipped)`; RN `SkKlavyeYuvasi` aynı sıra.
    private var ozet: SKKlavyeOzetiDTO? { durum.klavye ?? pozisyon?.keyboard }
    private var kademe: SKKademe {
        ozet?.kademe ?? SKAjan.kademe(kaldirac: kaldirac) ?? .standard
    }
    /// Ad YALNIZ özetten (Paragon +30 "+30" okunur). Özet yoksa — kotasyon
    /// teminat yazılınca gelir, terminali kapalı sunucu hiç vermez — "—":
    /// kaldıraç hücresiyle aynı dürüst boşluk; bant adı + "+0" uydurmadır.
    private var ad: String { ozet?.name ?? "—" }
    private var sanatKademesi: SKKlavyeKademesi { SKKlavyeKademesi(rawValue: kademe.rawValue) ?? .standard }
    private var pozisyon: SKPozisyonDTO? { SKTerminalDurumu.sk1Pozisyonu(servis.acikPozisyonlar) }
    /// X286 · B99-a: NEW POSITION başlığıyla TEK kaynak (`SKTerminalDurumu.kusanilanKaldirac`).
    private var kaldirac: Double? { durum.kusanilanKaldirac(servis.acikPozisyonlar) }

    var body: some View {
        VStack(alignment: .leading, spacing: normalize(8)) {
            HStack(spacing: normalize(6)) {
                SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.klavye.baslik", value: "EQUIPPED KEYBOARD"))
                Spacer(minLength: 0)
                SKBilgiDugmesi(kimlik: "terminal.heat")
            }
            if let p = pozisyon {
                SKTerminalBeslemeOkuyucu(sembol: p.marketId) { d, tik, _ in
                    let isi = (d == .canli ? tik?.price : nil).map { f -> Double in
                        let m = SKPerpsKotasyon.isaretle(Self.cekirdek(p), fiyat: f,
                                                         simdiMs: Date().timeIntervalSince1970 * 1000)
                        return max(-1, min(1, m.pnlPct / Self.isiBoleni))
                    } ?? 0
                    sanat(uyanik: true, isi: isi)
                        .onChange(of: isi) { _, yeni in
                            guard yeni * Self.isiBoleni < Self.buharEsigiPct,
                                  Date().timeIntervalSince(sonBuhar) > Self.buharAraligiSn,
                                  klavyeCercevesi.width > 0 else { return }
                            sonBuhar = Date()
                            SKParcacikHavuzu.ortak.yay(.steam, nokta: CGPoint(x: klavyeCercevesi.midX,
                                                                              y: klavyeCercevesi.minY + klavyeCercevesi.height * 0.3),
                                                       sayi: 1, guc: 1)
                        }
                }
            } else {
                sanat(uyanik: kademe != .standard, isi: 0)
            }
            Text(verbatim: ad)
                .rdlYazi(.satirMetni).bold()
                .foregroundStyle(Color.rdlMetin)
                .skTekSatir()
            HStack(spacing: normalize(12)) {
                HStack(spacing: normalize(4)) {
                    Text(verbatim: kaldirac.map { SKKlavyeMerdiveni.kaldiracYazisi($0, dil: AppLocale.paraDili) } ?? "—")
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .foregroundStyle(Color.rdlVurgu)
                        .skTekSatir()
                    SKBilgiDugmesi(kimlik: "terminal.leverage")
                }
                HStack(spacing: normalize(4)) {
                    Text(verbatim: AppLocale.t("sk.terminal.klavye.batarya",
                                               userVM.goldMetni))
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                    SKBilgiDugmesi(kimlik: "terminal.battery")
                }
                Spacer(minLength: 0)
            }
        }
        .padding(RDLOlcu.yogunKartIcBosluk)
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
    }

    private func sanat(uyanik: Bool, isi: Double) -> some View {
        SKKlavyeSanati(kademe: sanatKademesi, uyanik: uyanik, uyanmaAni: nil, koken: nil,
                       basildi: { _, _ in }, isi: isi)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { klavyeCercevesi = $0 }
    }

    private static func cekirdek(_ p: SKPozisyonDTO) -> SKAcikPozisyon {
        SKAcikPozisyon(
            yon: SKYon(rawValue: p.side) ?? .long, marj: p.marginUsd, buyukluk: p.sizeUsd, miktar: p.qty,
            girisFiyati: p.entryPrice, teminat: p.collateralUsd,
            acilisMs: (SKZamanYazisi.tarih(p.openedAt)?.timeIntervalSince1970 ?? 0) * 1000,
            kapanisUcretiBps: p.feeSnapshot.closeFeeBps, odunçYuzdeSaatlik: p.feeSnapshot.borrowPctPerHour,
            kaymaBps: p.feeSnapshot.slippageBps, tp: p.tp, sl: p.sl, trailPct: p.trailPct,
            trailCapasi: p.trailAnchor ?? p.entryPrice)
    }
}
