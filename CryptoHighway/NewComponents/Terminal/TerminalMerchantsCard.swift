//
//  TerminalMerchantsCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import Kingfisher
import SwiftUI

struct TerminalMerchantsCard: View {
    @EnvironmentObject var userVM: UserViewModel
    var pair: PairData?
    var userItem: UserItem?
    /// Gösterilen eşya adedi — okunmadıysa `nil` → "—" (okunamaz rolü; 0
    /// uydurulmaz). Kaynak `NewTerminalViewModel.baseAdedi/quoteAdedi`.
    var adet: Int?
    var isBuyMode: Bool = true
    var action: () -> Void = {}
    /// Yüzey-14 (2026-08-15) — ÖLÜ ROTA CANLANDI: pushCoinDetail tanımlıydı,
    /// sıfır çağıranı vardı. Doğal tetik fiyatın kendisi: "fiyata dokun →
    /// grafiği gör". nil ise fiyat bloğu eskisi gibi pasif (sıfır regresyon);
    /// iç Button dış kart-Button'ından tap'i kendine alır.
    var onDetail: (() -> Void)? = nil

    private var displayAsset: String? {
        guard let pair = pair else { return nil }
        if isBuyMode {
            // Quote tarafını göster - önce quoteItemName, yoksa quoteAsset.
            // Kısa etiket (R2, h.34): ham "USD"/"P1X" kodu sticky pair
            // başlığına sızıyordu; oyuncunun birimi sanal $.
            return P1XSymbol.kisaAd(pair.quoteItemName ?? pair.quoteAsset)
        } else {
            // Base tarafını göster
            return pair.baseItemName
        }
    }

    private var displayImageUrl: String {
        if let pair = pair {
            return isBuyMode
                ? (userItem?.imageUrl ?? pair.quoteItemImageUrl ?? "")
                : (userItem?.imageUrl ?? pair.baseItemImageUrl)
        }
        return ""
    }

    private var displayItemCode: String? {
        guard let pair = pair else { return nil }
        return isBuyMode
            ? (userItem?.itemCode ?? pair.quoteItemCode)
            : (userItem?.itemCode ?? pair.baseItemCode)
    }

    /// Kuşanılan doktrin accent'i — terminal'in en çok bakılan non-yapısal
    /// yüzeyi (sticky pair kartı) her an kimlik bağını taşısın. Kuşanma yoksa
    /// nil → çerçeve yok (nötr parite, sıfır ek iz).
    private var wornAccent: Color? {
        IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.accent
    }

    // Canlı tick nabzı — CoinValue "Live Pulse" grameri (kanıtlı desen):
    // fiyat her DEĞİŞTİĞİNDE yön saptanır, tek-atış glow söner. Veri-tetikli
    // → repeatForever YOK; fiyat değişmiyorsa sıfır iş (120Hz bütçe-dostu).
    @State private var tickFlash: CGFloat = 0
    @State private var tickUp: Bool = true
    private var tickColor: Color { tickUp ? Color.rdlKazancCH : Color.rdlZararCH }

    var body: some View {
        Button(action: {
            SFXManager.shared.playEnhanced(.tab)
            action()
        }) {
            HStack {
                ItemIcon(
                    itemCode: displayItemCode,
                    imageUrl: displayImageUrl,
                    size: normalizeWidth(32)
                )
                .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 0) {
                        Text(displayAsset ?? AppLocale.t("terminal.selectPair"))
                            .font(.inter(normalize(13), weight: .semibold))
                            .foregroundStyle(Color.rdlMetin)

                        Image("CaretRight")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundStyle(Color.rdlSoluk)
                            .frame(
                                width: normalizeWidth(16),
                                height: normalizeWidth(16)
                            )
                    }

                    HStack {
                        Image("Wallet")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundStyle(Color.rdlSoluk)
                            .frame(
                                width: normalizeWidth(10),
                                height: normalizeWidth(10)
                            )

                        if let pair = pair {
                            let assetToShow =
                                isBuyMode
                                ? P1XSymbol.birimAdi(pair.quoteAsset, itemAdi: pair.quoteItemName, dil: AppLocale.paraDili)
                                : pair.baseItemName

                            // 🔴 İKİZ (2026-09-09) — ham `== "USD"` mandalı
                            // ALIM modunda hiç tutmuyordu (sunucu `"P1X"`
                            // gönderiyor) ⇒ else dalı çalışıp `quoteUserItem`
                            // adedini basıyordu; o da P1X çiftinde hiç
                            // dolmadığı için yapışkan kartta CÜZDAN 0
                            // görünüyordu. Bu satırın ikizi TerminalCashCard
                            // içindedir (aynı cüzdan satırı, ters mod).
                            if P1XSymbol.isSoftCurrency(assetToShow) {
                                // Wallet'tan gelen P1X metni → sanal $ (÷100,
                                // h.34): kardeş dal ITEM ADEDİ basıyor, iki
                                // kap $ işaretiyle ayrılır.
                                Text(P1XSymbol.dolar(userVM.wallet?.usdBalance, dil: AppLocale.paraDili))
                                .font(.inter(normalize(11), weight: .regular))
                                .monospacedDigit()
                                .foregroundStyle(Color.rdlMetin)
                                // Dolumun ele düşüşü — trade sonrası bakiye
                                // ışınlanmaz, yuvarlanır (veri-tetikli tek-atış).
                                .contentTransition(.numericText())
                                .animation(
                                    RDLMotion.settle,
                                    value: userVM.wallet?.usdBalance
                                )
                            } else {
                                // Item ise UserItem'dan gelen adedi göster —
                                // tek sayı lehçesi (en_US grouping; `\(Int)`
                                // interpolasyonu cihaz locale'inde gruplardı).
                                // Gold bakiyesi TEK kaynaktan (K3).
                                let goldMu = (isBuyMode ? pair.quoteItemCode : pair.baseItemCode) == "GOLD"
                                Text(goldMu ? userVM.goldMetni
                                            : (adet.map { formattedQuantity($0, dil: AppLocale.paraDili) } ?? ZeroLaw.unknownTight))
                                    .font(
                                        .inter(normalize(11), weight: .regular)
                                    )
                                    .monospacedDigit()
                                    .foregroundStyle(Color.rdlMetin)
                                    .contentTransition(.numericText())
                                    .animation(
                                        RDLMotion.settle,
                                        value: adet
                                    )
                            }
                        } else {
                            Text(AppLocale.t("terminal.selectPair"))
                                .font(.inter(normalize(11), weight: .regular))
                                .foregroundStyle(
                                    Color.rdlSoluk
                                )
                        }
                    }
                }
                Spacer()

                // 2026-07-08 — kart artık bilgi taşıyor: seçili pair'in canlı
                // fiyatı + 24h değişim çipi (SelectPairSheet satır diliyle aynı).
                // "Kısa, öz, faydalı bilgi": kullanıcı sheet açmadan piyasayı görür.
                // Yüzey-14 — onDetail verildiyse fiyat bloğu CoinDetail kapısı
                // olur (iç Button dış kart-tap'ini gölgeler; verilmediyse
                // eski pasif hâl birebir).
                if let pair = pair, let lastPrice = pair.lastPrice {
                    if let onDetail {
                        Button {
                            SFXManager.shared.playEnhanced(.tab)
                            onDetail()
                        } label: {
                            priceBlock(pair: pair, lastPrice: lastPrice, showsChart: true)
                        }
                        .buttonStyle(.plain)
                    } else {
                        priceBlock(pair: pair, lastPrice: lastPrice, showsChart: false)
                    }
                }
            }
            // Tick yönü — 5sn'lik pairs yenilemesinde fiyat değiştiyse tek-atış
            // nabız (yeşil↑/kırmızı↓). Pazar havası: kart gezinirken nefes alır.
            .onChange(of: pair?.lastPrice) { old, new in
                guard let new, let newV = Double(new),
                      let old, let oldV = Double(old),
                      oldV > 0, newV != oldV else { return }
                tickUp = newV >= oldV
                tickFlash = 1
                withAnimation(RDLMotion.honest(RDLMotion.arrive)) { tickFlash = 0 }
            }
            // 2026-05-04 — Pro/LFA pair-card pattern parite.
            // 12pt all-side padding, full 12pt corner, semi-transparent
            // colorBlack.opacity(0.2) bg. Stack'taki diğer 3 kart (Value,
            // Cash, CashInfo) da aynı stile çekildi → 4 standalone kart,
            // aralarında gap.
            .padding(normalizeWidth(12))
            // 🔴 KANONİK KABUĞA ÇEKİLDİ (2026-09-15 · hüküm 21.222 · sınıf turu)
            //    Dolgu ZATEN `Color.kartZemini` idi, elle yazılmış hâli. Kanonu
            //    KOPYALAYAN kod kanonu ÇAĞIRMIYORSA kanondan yararlanamaz:
            //    dövülmüş bizote bu yüzeye HİÇ ulaşmıyordu.
            .cardStyle()   // X60: dört Terminal kartı tek köşe — belirteç `RDLOlcu.kartKosesi`, ölçeksiz (547 B3 kuralı)
            // Kuşanılan doktrinin imza hairline'ı — pro terminal'in kalıcı
            // pair yüzeyinde sessiz kimlik bağı. Statik 1pt strokeBorder;
            // kuşanma yoksa .clear (nötr, sıfır ek iz). ShowcaseHeroCard ile
            // aynı gramer (static accent çizgi, animasyonsuz).
            .overlay(
                RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi)
                    .strokeBorder((wornAccent ?? .clear).opacity(0.28), lineWidth: 1)
            )
        }
        .buttonStyle(LFAPressStyle())
    }

    /// Fiyat + 24h çipi — Yüzey-14 ile fonksiyona çıktı (tetikli/pasif iki
    /// kullanım aynı görüntüyü paylaşır). showsChart: keşif işareti — küçük
    /// grafik glifi yalnız kapı canlıyken çizilir (ölü işaret basılmaz).
    @ViewBuilder
    private func priceBlock(pair: PairData, lastPrice: String, showsChart: Bool) -> some View {
        VStack(alignment: .trailing, spacing: 2) {
            HStack(spacing: normalizeWidth(4)) {
                if showsChart {
                    Image(systemName: "chart.xyaxis.line")
                        .font(.system(size: normalize(9), weight: .semibold))
                        .foregroundStyle(Color.rdlSoluk)
                }
                // Görsel tur 2 — ham "60000" kur satırının "60,000.00"
                // biçimiyle çelişiyordu (girilen tutar sanılıyordu);
                // aynı yüzey = aynı formatter (formattedPrice).
                // 🔴 BAYAT FİYAT İŞARETLENİR (2026-08-21, envanter [54]).
                // Sunucu 24 saatte işlem görmeyen çiftte `lastPrice`ı KORUYOR
                // ama artık "son fiyat" değil ESKİ bir fiyattır. Prod'da 26
                // çift bunu 38-626 SAATLİK yaşlarla taşıyordu ve hiçbir yüzey
                // söylemiyordu — sayı gerçek, bağlamı yalandı.
                // ⚠ `== true` KONTROLÜ: alan gelmezse (eski sunucu) `nil`dir
                // ve `nil` "bilinmiyor"dur; bilinmeyeni "bayat" saymak sağlam
                // bir fiyatı soldurur, "taze" saymak yalanı geri getirir.
                if pair.lastPriceStale == true {
                    Image(systemName: "clock.badge.exclamationmark")
                        .font(.system(size: normalize(9), weight: .semibold))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .accessibilityLabel(AppLocale.t("market.price.stale.a11y"))
                }
                // X377 · Onay 292 Kalem 4: aynı rol, aynı kapı (çift listesiyle `SKCiftFiyati`; P1X kotada ÷100).
                Text(SKCiftFiyati.metin(lastPrice, quoteAsset: pair.quoteAsset, quoteItemName: pair.quoteItemName, dil: AppLocale.paraDili))
                    .font(.inter(normalize(13), weight: .bold))
                    // Bayat fiyat SÖNÜK basılır — silinmez (tarihsel bilgi
                    // değerlidir), ama bugünün fiyatı gibi de parlamaz.
                    .foregroundStyle(pair.lastPriceStale == true
                                     ? Color.rdlSoluk
                                     : Color.rdlMetin)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    // Roll animasyonu — contentTransition animasyonsuz
                    // değişimde ÇALIŞMAZ; canlı fiyat artık yuvarlanır.
                    .animation(RDLMotion.honest(.easeOut(duration: 0.3)), value: lastPrice)
                    .skKendiKatmani()   // X256: yuvarlanan rakam kendi katmanında (kart her karede yeniden çizilmez)
                    // Tek-atış tick glow — yön renginde ışır, söner (X256 rol kuralı: `SKTikIsiltisi`, sabit gölge + opaklık).
                    .skTikIsiltisi(tickColor, guc: 0.5, yaricap: normalize(5), flash: tickFlash)
            }

            // X371: 24 saatte işlem yoksa (bayat fiyat dahil) değişim bilinmiyor → «—» soluk; bilinen sıfır yön rengi almaz.
            let degisim = SKCiftDegisim.bilinen(hacim: pair.volume24h, degisim: pair.priceChange24h)
            let yon = SKCiftDegisim.yon(degisim)
            let cipRengi = skYonRengi(yon, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)   // X381: tek kural `skYonRengi`
            Text(verbatim: SKSayi.yuzde(degisim ?? .nan, dil: AppLocale.paraDili, hane: 2))   // EN -1.23% · TR -%1,23; bilinmeyen — (KARAR 52 i)
                .font(.inter(normalize(10), weight: .bold))
                .monospacedDigit()
                .foregroundStyle(cipRengi)
                .padding(.horizontal, normalizeWidth(6))
                .padding(.vertical, 2)
                .background(Capsule().fill(cipRengi.opacity(0.12)))
                .skTekSatir()
                // Onay 292 Kalem 2: kalıcı «—» → «24 saatlik değişim BİLİNMİYOR»; bilinen değer görünen baytla.
                .accessibilityLabel(SKCiftDegisim.sesi(degisim, metin: SKSayi.yuzde(degisim ?? .nan, dil: AppLocale.paraDili, hane: 2)))
        }
    }
}
