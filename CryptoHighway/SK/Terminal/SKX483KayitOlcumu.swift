//
//  SKX483KayitOlcumu.swift
//  CryptoHighway · Satoshi's Keyboard · #483 imzalı işlem kaydı sığma ölçümü (YALNIZ DEBUG)
//
//  ═══ NE · NİYE ═════════════════════════════════════════════════════════════
//  #483 (TF 2017 son tarama 13, 2a4d4c9c EN AX1 402 pt): Terminal «SIGNED TRADE RECORD» satırında PnL yüzdesi «−1.…»,
//  maliyet «c…», sütun başlığı «TRADE · … · P…» kesik. Canlı yolda kayıt yalnız kapanmış işlemi olan hesapta görünür;
//  bu kök `-sk_x483_kayit_olcum` ile oturumsuz açılır ve GERÇEK bileşenleri (`SKIslemGecmisi` başlık + ay maliyeti +
//  sütun başlığı + `SKIslemSatirKarti` · `SKKapanisKarnesi`) Terminal'in kendi yatay payıyla (16 pt) ve kendi sarma
//  ortamıyla (`skDurumSarar`) çizer. Kayıt Terminal probunun `kapali-satir` durumu (`x483OlcumuKur`: süreç içi Ed25519
//  imzası, fiyat #469 ölçüm kökünün sayısı $60.777,38); ikinci satır aynı kaydın likidasyon hâli (RANKED · SHORT · 50x,
//  imzasız dal) — en uzun rozet, sebep ve PnL. Kare `simctl io screenshot`, yazı boyu simin `content_size`ı, dil
//  `-app_language`, tema `-sk_tema` (TF cihazı `default`: gövde mono, en geniş); `-sk_x483_karne` karneleri çizer. Ağ yok, yazım yok, hesap yok. Release'te derlenmez.
//

#if DEBUG
import SwiftUI

struct SKX483KayitOlcumu: View {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_x483_kayit_olcum") }

    static let fiyat = 60_777.38
    /// `-sk_x483_karne`: tek ekranda iki kapanış karnesi (kayıt yerine; ekran boyu kaydırmasız kare için).
    static var karne: Bool { ProcessInfo.processInfo.arguments.contains("-sk_x483_karne") }

    var servis = SKTerminalServisi.ortak

    /// Durum ilk çizimden ÖNCE kurulur (onAppear'da kurulan kayıt kök gövdesini yeniden çizdirmiyordu: ilk kare satır kartı
    /// ve karnesiz çıktı).
    init() { SKTerminalServisi.ortak.x483OlcumuKur(fiyat: Self.fiyat) }

    /// Kaydın likidasyon hâli: teminat kaybedilir (ödeme 0, net −marj, −%100), kapanış ücreti kaybedilen teminattan.
    static func likidasyon(_ t: SKKapaliIslemDTO) -> SKKapaliIslemDTO {
        SKKapaliIslemDTO(id: t.id + "-liq", marketId: t.marketId, side: "short", mode: "ranked", leverage: 50,
                         marginUsd: t.marginUsd, sizeUsd: t.marginUsd * 50, entryPrice: t.entryPrice,
                         exitPrice: t.entryPrice * 1.02, openedAt: t.openedAt, closedAt: t.closedAt, reason: "liquidation",
                         payoutUsd: 0, pnlNetUsd: -t.marginUsd, pnlPct: -100, gross: -t.marginUsd + t.costs.total,
                         costs: t.costs, breakEvenMovePct: t.breakEvenMovePct, movePct: 2, atr15m: nil,
                         signature: nil, signatureKeyId: nil, signatureVersion: nil)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: normalize(8)) {
                if let t = servis.islemler.first, Self.karne {
                    SKKapanisKarnesi(kayit: t)
                    SKKapanisKarnesi(kayit: Self.likidasyon(t))
                } else {
                    SKIslemGecmisi()
                    if let t = servis.islemler.first {
                        SKIslemSatirKarti(kayit: Self.likidasyon(t))
                    }
                }
            }
            .padding(.horizontal, normalize(16))
            .padding(.vertical, normalize(16))
            .environment(\.skDurumSarar, true)
        }
        .background(Color.rdlZemin)
        .preferredColorScheme(.dark)
    }
}
#endif
