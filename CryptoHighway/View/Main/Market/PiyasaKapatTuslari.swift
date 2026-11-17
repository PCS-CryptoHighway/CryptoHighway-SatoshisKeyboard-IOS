//
//  PiyasaKapatTuslari.swift
//  CryptoHighway
//
//  Onay 294 · 3.b + Onay 295 — Piyasa'nın üç kapatma tuşu (Short · Long · Tümünü) ve onay sayfası (`SKKapatOnaySayfasi`,
//  Pro'nunkiyle aynı gövde). Kendi tipinde: `Market` zaten yedi sunum yuvası taşıyor; sheet_zinciri kuralı «bir tip,
//  bir yuva» — bu tipin tek yuvası `.sheet(item:)`. Kapatma gövdesi (yön süzgeci, kutlama, yenileme) `Market`te kalır,
//  buraya `kapat` olarak gelir; `bitti` başarıda sayfayı kapatır.
//

import SwiftUI

struct PiyasaKapatTuslari: View {
    @EnvironmentObject var positionsVM: PositionsViewModel
    /// `Market.kapat(direction:bitti:)`.
    let kapat: (TradeDirection?, @escaping () -> Void) -> Void
    /// X414 · K163 (b): tuşların üstündeki boş alan — yapışkan başlığın kendi üst boşluğu (`Market.stickyHeader` bu
    /// değerle iter, tek kaynak). Altta komşu beyan şerididir (iz kodu oradadır): alta taşma yok, yetmeyen pay satırı
    /// büyütür (44 − 16 = 28 pt satır; sekme seçicisi ≈ 26,5 → başlık ≈ 1,5 pt uzar, ilk karede).
    static var basUstBoslugu: CGFloat { normalizeHeight(16) }

    var body: some View {
        // X414: kardeşler bitişik — her tuşun hücresi ≥ 44 pt ve kendi yatay payını taşır; aralık boşluğu ölü alan olurdu.
        HStack(spacing: 0) {
            closeButton(direction: .short, text: AppLocale.t("market.close.short"))
            closeButton(direction: .long, text: AppLocale.t("market.close.long"))
            closeButton(direction: nil, text: AppLocale.t("market.close.all"))
        }
        // geri alınamaz toplu kapatma onay ister (D4); Pro'nun sayfası, aynı sunum.
        .sheet(
            item: $kapatOnayi,
            onDismiss: {
                // emsal `CryptoView` realize sayfası: hüküm bandı sayfa kapanınca temizlenir.
                positionsVM.closeAllPositionsError = nil
            }
        ) { onay in
            kapatOnaySayfasi(onay)
                .skKapatSayfaSunumu()
                .onAppear { tumListeyiYukle() }
                .onChange(of: positionsVM.openPositions.count) { tumListeyiYukle() }
        }
    }

    // KAPAT-ONAY:BAS
    /// Onay 294 · 3.b — kapatma onayları: «Tümünü Kapat» (`direction: nil`) + Onay 295 «Short / Long Kapat».
    enum KapatOnayi: Identifiable {
        case tumu
        case yon(TradeDirection)
        var id: String {
            switch self {
            case .tumu: return "tumu"
            case .yon(let d): return d.isShort ? "short" : "long"
            }
        }
    }
    @State private var kapatOnayi: KapatOnayi?

    /// Onay 295 § 5 Ş1 — sunucunun kapatacağı küme: kilitsiz (`signalLocked != true`) açık pozisyonlar (+ yön).
    /// Liste 20'şer sayfalanır; tam değilken sayı bilinmez → `nil` (sayfa «—», onay kapalı).
    private func kapanacaklar(_ direction: TradeDirection?) -> [Position]? {
        guard !positionsVM.canLoadMoreOpen else { return nil }
        return positionsVM.openPositions.filter { p in
            p.signalLocked != true
                && (direction == nil || resolveDirection(direction: p.direction, side: p.side) == direction)
        }
    }

    /// Sayfa açıkken kalan açık sayfaları yükler (her yeni sayfa satır sayısını değiştirir → yeniden çağrılır).
    private func tumListeyiYukle() {
        guard kapatOnayi != nil, positionsVM.canLoadMoreOpen else { return }
        positionsVM.loadMorePositions(targetStatus: "OPEN", mode: "MARKET")
    }

    @ViewBuilder
    private func kapatOnaySayfasi(_ onay: KapatOnayi) -> some View {
        switch onay {
        case .tumu:
            // 36. denetim şart 3 (Onay 295 § 5 «aynı şart Tümünü için de»): sayı VE uPnL aynı kümeden — kilitsiz +
            // tam liste; uPnL Ş3 kapılarıyla (P1X · okunamayan satırda «—» · en eski satırın anı). Hesap toplamı
            // (Pro sayfasının kaynağı) kilitli satırı da sayardı.
            let kume = kapanacaklar(nil)
            let ozet = Self.yonPnl(kume)
            SKKapatOnaySayfasi(
                baslik: AppLocale.t("terminal.realizeAll"),
                sayiAdi: AppLocale.t("terminal.openPositions"),
                sayi: kume?.count,
                govde: kume.map { AppLocale.plural("positions.closeAll.body", $0.count) },
                pnl: ozet.pnl,
                pnlBilinen: ozet.bilinen,
                pnlAn: ozet.an,
                onayMetni: AppLocale.t("etiket.realizeAllConfirm"),
                suruyorMetni: AppLocale.t("etiket.realizing"),
                isClosingAll: positionsVM.isClosingAllPositions,
                hataVar: positionsVM.closeAllPositionsError != nil
            ) {
                kapat(nil) { kapatOnayi = nil }
            }
        case .yon(let d):
            // Onay 295 U4 — yön sayfası; sözler `market.closeSide.*` (§ 1.2), sayı / uPnL yalnız o yönün kilitsiz kümesi.
            let kume = kapanacaklar(d)
            let ozet = Self.yonPnl(kume)
            SKKapatOnaySayfasi(
                baslik: d.isShort ? AppLocale.t("market.closeSide.title.short") : AppLocale.t("market.closeSide.title.long"),
                sayiAdi: d.isShort ? AppLocale.t("market.closeSide.openPositions.short") : AppLocale.t("market.closeSide.openPositions.long"),
                sayi: kume?.count,
                govde: kume.map { d.isShort ? AppLocale.plural("market.closeSide.body.short", $0.count)
                                            : AppLocale.plural("market.closeSide.body.long", $0.count) },
                pnl: ozet.pnl,
                pnlBilinen: ozet.bilinen,
                pnlAn: ozet.an,
                onayMetni: d.isShort ? AppLocale.t("market.closeSide.confirm.short") : AppLocale.t("market.closeSide.confirm.long"),
                suruyorMetni: AppLocale.t("market.closeSide.closing"),
                isClosingAll: positionsVM.isClosingAllPositions,
                hataVar: positionsVM.closeAllPositionsError != nil
            ) {
                kapat(d) { kapatOnayi = nil }
            }
        }
    }

    // YON-PNL:BAS
    /// Onay 295 Ş3 (KARAR İSTER 2 · A, kapılı) — yön sayfasının uPnL'i: süzülen satırların `pnlUsd` toplamı (P1X; sayfa
    /// `P1XSymbol` ile basar). Kapı 2: liste bilinmiyorsa ya da bir satırın tutarı okunamıyorsa «—» (`compactMap`'in
    /// sessizce düşürdüğü toplam basılmaz). Kapı 3: an = satırların EN ESKİSİ; hiçbirinde an yoksa yaş basılmaz.
    static func yonPnl(_ kume: [Position]?) -> (pnl: Decimal, bilinen: Bool, an: TimeInterval?) {
        guard let kume else { return (0, false, nil) }
        var toplam = 0.0
        for p in kume {
            // kutlamayla aynı okuma (`Double(pnlUsd)`); okunamayan satır toplamı «—» yapar
            guard let d = Double(p.pnlUsd) else { return (0, false, nil) }
            toplam += d
        }
        let anlar = kume.compactMap { PnlYas.an($0.pnlAsOf) }
        return (Decimal(toplam), true, anlar.min())
    }
    // YON-PNL:SON

    /// Onay 295 Ş2 — tuşun kapısı: «Tümünü» için bugünkü gibi bütün açık liste; yön tuşu için o yönün kilitsiz
    /// pozisyonları (yoksa tuş kapalı; sayfa 0 pozisyonla açılmaz — Pro / Cüzdan emsali). Liste henüz tam değilken
    /// görünen sayfada o yön boşsa tuş yine açık kalır (bilinmeyen «0» sayılmaz): sayfa kalan sayfaları yükleyip sayar.
    private func yondekiler(_ direction: TradeDirection?) -> [Position] {
        guard let direction else { return positionsVM.openPositions }
        if positionsVM.canLoadMoreOpen && !positionsVM.openPositions.isEmpty { return positionsVM.openPositions }
        return kapanacaklar(direction) ?? []
    }
    // KAPAT-ONAY:SON

    // Close Button Helper
    private func closeButton(direction: TradeDirection?, text: String) -> some View {
        return CloseBearBullButton(
            action: {
                // Onay 294 · 3.b + Onay 295 U4: üç tuş da önce onay sayfasını açar (geri alınamaz toplu kapatma, D4).
                if let direction {
                    kapatOnayi = .yon(direction)
                } else {
                    kapatOnayi = .tumu
                }
            },
            text: text,
            ustPay: Self.basUstBoslugu
        )
        // «Tümünü»nün kapısı bugünkü gibi; yön tuşu o yönde pozisyon yokken kapalı (Onay 295 Ş2).
        .disabled(yondekiler(direction).isEmpty)
        .opacity(yondekiler(direction).isEmpty ? 0.2 : 1.0)
    }
}
