//
//  SKPazarListesi.swift
//  CryptoHighway · Satoshi's Keyboard · MARKETS şeridi (M1-D I-b)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Taslağın MARKETS başlığı (etiket + ⓘ terminal.markets · sağda besleme
//  rozeti + ⓘ terminal.feed) ve yatay şerit: 4 × `SKPazarKarti` (BTC · ETH ·
//  SOL · JUP; h.42 KEY yok, h.31 coin eşyası yok). Kart en az 124 pt
//  (`min-w-[124px]`): sembol 12 kalın · ad 10 soluk · fiyat 12 tabular `rdlVeri`.
//  Seçili kart: vurgu çerçevesi + vurgu %10 zemin (M0 `border-amber bg-amber/10`).
//
//  ═══ ROZET (KARAR 161 c · X287 · X253) ═════════════════════════════════════
//  Başlıktaki rozet ŞERİDİN bütününü anlatır (pilot `MarketList.tsx:35-42` · web
//  `MarketList.tsx:45-53`): bir coin çevrimdışıysa sayısıyla («1 ÇEVRİMDIŞI», web
//  `feed.offlineCount` baytı), dördü canlı ya da sessizse CANLI (sessiz coin canlı
//  akıştadır, OFFLINE sayılmaz), değilse BAĞLANIYOR. Seçili coinin tazeliği kendi
//  çipinde (soluk fiyat + yaş) ve grafik başlığının rozetinde durur — eskiden rozet
//  seçili coini okuyordu, seçili coin iki rozetle anlatılıyor, şerit hiçbiriyle.
//
//  ═══ YAPRAK KURALI ═══════════════════════════════════════════════════════
//  Her kart KENDİ sembolünün fiyatını `SKTerminalBeslemeOkuyucu` ile okur;
//  şerit ve kök `PriceStore` okumaz. Piyasa listesi sunucudan
//  (`SKTerminalServisi.pazarlar`); sunucu kapalıyken dört sembol yine
//  çizilir (fiyat canlı WS'den) — ücret tablosu olmadan kotasyon yok, kart
//  yalnız fiyat söyler.
//

import SwiftUI

struct SKPazarListesi: View {
    /// Sunucu yoksa da çizilen dört piyasa (sözleşme §3.7 tablosu).
    static let semboller = ["BTC", "ETH", "SOL", "JUP"]
    /// Ad `.etiket` kasasıyla çizilir: BÜYÜK saklanır (TR yereli "Bitcoin" →
    /// "BİTCOİN" yapardı; `SKCoinKumesi.adlar` ile aynı biçim).
    static let adlar = ["BTC": "BITCOIN", "ETH": "ETHEREUM", "SOL": "SOLANA", "JUP": "JUPITER"]

    var durum = SKTerminalDurumu.ortak

    var body: some View {
        VStack(alignment: .leading, spacing: normalize(6)) {
            HStack(spacing: normalize(6)) {
                SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.markets", value: "MARKETS"), bilgi: "terminal.markets")
                Spacer(minLength: 0)
                // X287 (KARAR 161 c): rozet dört coinin hâlinden (seçili coin değil).
                SKPazarSeritRozeti(semboller: Self.semboller)
                SKBilgiDugmesi(kimlik: "terminal.feed")
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: normalize(6)) {
                    ForEach(Self.semboller, id: \.self) { s in
                        SKPazarKarti(sembol: s, ad: Self.adlar[s] ?? s, secili: durum.sembol == s) {
                            durum.sembol = s
                        }
                    }
                }
            }
        }
        .padding(RDLOlcu.yogunKartIcBosluk)
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
    }
}

/// Bir piyasa kartı — yaprak: kendi fiyatını okur.
struct SKPazarKarti: View {
    let sembol: String
    let ad: String
    let secili: Bool
    let sec: () -> Void

    var body: some View {
        let kose = RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi)
        Button {
            hapticFeedback(style: .light)
            sec()
        } label: {
            SKTerminalBeslemeOkuyucu(sembol: sembol) { d, tik, yasMs in
                // E2E 09-28 C2: OFFLINE'da başlık "son görülen $X · N s" derken kart "—"
                // diyordu — iki yüzey iki dil. Kart da aynı yasayı konuşur (§4.5): son
                // görülen fiyat SOLUK durur, adın yerine "son görülen · N s"; tik hiç
                // gelmediyse "—" (uydurma yok).
                let sonGorulen = (d == .cevrimdisi || d == .sonIslem) && tik != nil && yasMs != nil
                HStack(alignment: .center, spacing: normalize(8)) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(verbatim: sembol)
                            .rdlYazi(.kartBasligi)
                            .foregroundStyle(secili ? Color.rdlVurgu : Color.rdlMetin)
                            .skTekSatir()
                        // X249 (S10, TF 2017 elle deneme 10 · 11 · 12): ad tazelik yazısına geçince kayboluyor, çip
                        // genişleyip şeridi kaydırıyor, sağ kenarda kesik kalıyordu. Ad her hâlde yerinde.
                        Text(ad)
                            .rdlYazi(.etiket)
                            .foregroundStyle(Color.rdlSoluk)   // etiket rolü soluk (sk_etiket_rengi E1); OFFLINE rengini rozet taşır
                            .skTekSatir()
                    }
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 0) {
                        Text(verbatim: d == .canli || sonGorulen ? SKSanalDolar.fiyat(tik?.price ?? .nan, dil: AppLocale.paraDili) : "—")
                            .rdlYazi(.satirMetni)
                            .monospacedDigit()
                            .foregroundStyle(d == .canli ? Color.rdlVeri : Color.rdlSoluk)
                            .skTekSatir()
                        if sonGorulen {
                            // Yaş (başlıkla aynı tik, aynı saniye) soluk fiyatın altında; sıfır genişlikli çerçeve:
                            // metin sola taşar ama çipin genişliğine GİRMEZ (yerleşim sıçraması yok).
                            Text(verbatim: SKGecenSure.kisa(Double(yasMs ?? 0) / 1000, dil: AppLocale.paraDili))
                                .rdlYazi(.etiket)
                                .foregroundStyle(Color.rdlSoluk)
                                .monospacedDigit()
                                .skTekSatir()
                                .fixedSize()
                                .frame(width: 0, alignment: .trailing)
                                .accessibilityLabel(Text(AppLocale.t("sk.terminal.sonGorulenKisa", (yasMs ?? 0) / 1000)))
                        }
                    }
                }
                .padding(.horizontal, normalize(8))
                .frame(minWidth: normalize(124), minHeight: 44)
                .background(secili ? Color.rdlVurgu.opacity(0.10) : Color.rdlGirdi, in: kose)
                .overlay(kose.stroke(secili ? Color.rdlVurgu : Color.rdlCizgi, lineWidth: 1))
                .contentShape(kose)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: "\(ad) \(sembol)"))
        .accessibilityAddTraits(secili ? .isSelected : [])
    }
}

/// X287 (KARAR 161 c · X253): PİYASALAR rozeti — dört coinin hâli tek rozette (`SKTerminalSeritOkuyucu`: kartlarla AYNI
/// hesap ve kadans). Yaprak: şerit ve kök `PriceStore` okumaz; eski seçili-coin okuyucusunun yerini alır (zamanlayıcı
/// sayısı aynı).
struct SKPazarSeritRozeti: View {
    let semboller: [String]

    var body: some View {
        SKTerminalSeritOkuyucu(semboller: semboller) { durumlar in
            switch SKSeritRozeti.hal(durumlar) {
            case .canli: SKCanliRozeti(durum: .canli)
            case .baglaniyor: SKCanliRozeti(durum: .baglaniyor)
            case .cevrimdisi(let n): SKCanliRozeti(durum: .cevrimdisi, cevrimdisiSayisi: n)
            }
        }
    }
}

// SERIT-ROZETI-SAF:BAS
// ⚠ Bu blok (BAS…SON) yalnız `SKBeslemeDurumu` adını kullanır: nöbet onu kesip `swiftc` ile derler (`x287_serit_rozeti_guard`).
/// Şeridin rozeti (web `MarketList.tsx:45-53` kuralı, birebir): çevrimdışı coin varsa sayısı; yoksa hepsi canlı ya da sessizse
/// (LAST TRADE canlı akıştadır) CANLI; değilse (en az biri bağlanıyor) BAĞLANIYOR. Boş liste canlı sayılmaz.
enum SKSeritRozeti {
    enum Hal: Equatable {
        case canli
        case baglaniyor
        case cevrimdisi(Int)
    }

    static func hal(_ durumlar: [SKBeslemeDurumu]) -> Hal {
        let cevrimdisi = durumlar.filter { $0 == .cevrimdisi }.count
        if cevrimdisi > 0 { return .cevrimdisi(cevrimdisi) }
        let canli = durumlar.filter { $0 == .canli || $0 == .sonIslem }.count
        return !durumlar.isEmpty && canli == durumlar.count ? .canli : .baglaniyor
    }
}
// SERIT-ROZETI-SAF:SON
