//
//  SKBtcFallKatmanlari.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · BTC FALL kutu katmanları (I5-e)
//
//  Kutunun üstünde duran hâller (Unity `UIManager` popup'ları + `LeavePanel`):
//   · bekliyor  — tek satır nasıl oynanır + START (sunucu yoksa kapalı,
//                 sebebi tek satırda: `olu_tap_guard`);
//   · bitti     — kutu taştı / kenardan düştü / oyuncu bitirdi; skor
//                 SUNUCUNUN, VOID sebebiyle; gönderilemeyen defter tekrar;
//   · çıkış     — "koşu şimdi bitsin mi" (Unity `LeavePanel`: Quit/Cancel).
//  END RUN tuşu kutunun DIŞINDA (güç satırının altında): kutunun üstü
//  düşürme bölgesidir, orada bir tuş parmağın sürüklemesini keserdi.
//  Açıklama cümleleri ⓘ'dedir (`btcfall.gameover` · `btcfall.score`).
//

import SwiftUI

struct SKBtcFallKatmanlari: View {
    let oyun: SKBtcFallOyunu

    var body: some View {
        ZStack {
            switch oyun.asama {
            case .bekliyor, .basliyor:
                perde { baslangic }
            case .gonderiliyor, .bitti:
                perde { bitis }
            case .canli:
                if oyun.cikisSoruluyor {
                    perde { cikis }
                }
            }
        }
    }

    private func perde<I: View>(@ViewBuilder _ icerik: () -> I) -> some View {
        VStack(spacing: normalizeHeight(8)) { icerik() }
            .padding(normalize(12))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.rdlZemin.opacity(0.92))
    }

    // ── Başlangıç ─────────────────────────────────────────────────────────

    @ViewBuilder
    private var baslangic: some View {
        Text(verbatim: SKBtcFallMetin.t("btcfall.play.title"))
            .rdlYazi(.ekranDegeri)
            .foregroundStyle(Color.rdlVurgu)
            .skTekSatir()
        Text(verbatim: SKBtcFallMetin.t("btcfall.start.hint"))
            .rdlYazi(.satirMetni)
            .foregroundStyle(Color.rdlMetinYumusak)
            .multilineTextAlignment(.center)
            .lineLimit(2)
        // KARAR 167 (2) · #231: modül kapalıysa START yerine TEK yön düğmesi (kapalı yere giden düğme çizilmez).
        if oyun.baslatmaHatasi == .modulKapali {
            SKKapaliYonDugmesi(kendi: .btcFall)
                .padding(.top, normalize(4))
        } else {
            SKAksiyonTusu(etiket: SKBtcFallMetin.t("btcfall.start"), bicim: .birincil,
                          boy: .sabit(genislik: 160, yukseklik: 44), acik: oyun.baslatilabilir) {
                oyun.basla()
            }
            .padding(.top, normalize(4))
        }
        HStack(spacing: normalizeWidth(6)) {
            SKYuzeyDurumu(metin: baslangicDurumu, renk: oyun.baslatmaHatasi == nil && oyun.baslatilabilir ? .rdlSoluk : .rdlZarar)
            SKBilgiDugmesi(kimlik: "btcfall.page")
        }
    }

    private var baslangicDurumu: String {
        if oyun.asama == .basliyor { return SKBtcFallMetin.t("btcfall.start.wait") }
        switch oyun.baslatmaHatasi {
        case .modulKapali?: return SKM3KokDurumu.kapali.metin
        case .hesapGerekli?: return SKM3KokDurumu.hesap.metin
        case .ulasilamadi?, .bicim?, .zatenBitti?: return SKM3KokDurumu.offline.metin
        case .sinirli?: return SKIstekReddiSatiri.sinirliMetin
        case .istekReddi?: return SKIstekReddiSatiri.metin
        case nil: break
        }
        if !SKM3Istemci.istenebilir { return SKM3Istemci.oturumsuz ? SKM3KokDurumu.hesap.metin : SKM3KokDurumu.offline.metin }
        return SKBtcFallMetin.t("btcfall.start.ready")
    }

    // ── Canlı: bitirme onayı ─────────────────────────────────────────────

    @ViewBuilder
    private var cikis: some View {
        Text(verbatim: SKBtcFallMetin.t("btcfall.leave.title"))
            .rdlYazi(.kartBasligi)
            .foregroundStyle(Color.rdlMetin)
            .skTekSatir()
        SKYuzeyDurumu(metin: SKBtcFallMetin.t("btcfall.leave.later"))
        SKAksiyonTusu(etiket: SKBtcFallMetin.t("btcfall.leave.yes"), bicim: .birincil,
                      boy: .sabit(genislik: 180, yukseklik: 44)) {
            oyun.simdiBitir()
        }
        SKAksiyonTusu(etiket: SKBtcFallMetin.t("btcfall.leave.no"), renk: .rdlSoluk, bicim: .tus(golge: 0),
                      boy: .sabit(genislik: 180, yukseklik: 40)) {
            oyun.cikisiSor(false)
        }
    }

    // ── Bitiş ─────────────────────────────────────────────────────────────

    @ViewBuilder
    private var bitis: some View {
        SKRozet(metin: SKBtcFallMetin.t("btcfall.over.title"), renk: .rdlKor, bicim: .ciplak)
        SKYuzeyDurumu(metin: bitisSebebi, renk: .rdlMetin)
        let s = oyun.sonuc
        Text(verbatim: SKBtcFallBicim.sayi(s?.serverScore ?? oyun.puan))
            .rdlYazi(.sonucDegeri)
            .foregroundStyle(s?.valid == false ? Color.rdlSoluk : Color.rdlVurgu)
            .skTekSatir()
        HStack(spacing: normalizeWidth(6)) {
            SKBtcFallLogo(kademe: max(1, s?.summary.tierMax ?? oyun.enYuksek), boy: 28)
            Text(verbatim: SKBtcFallMetin.cogul("btcfall.over.stats",
                                  s?.summary.merges ?? oyun.birlesme, s?.summary.drops ?? oyun.dusus,
                                  s?.summary.powers ?? 0))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
        }
        dogrulamaSatiri
        if oyun.asama == .bitti {
            if oyun.bitisHatasi == .ulasilamadi || oyun.bitisHatasi == .modulKapali || oyun.bitisHatasi == .hesapGerekli
                || oyun.bitisHatasi == .sinirli {   // 429: istek işlenmedi, aynı koşu kimliğiyle yeniden
                SKAksiyonTusu(etiket: SKBtcFallMetin.t("btcfall.verify.retry"), bicim: .birincil,
                              boy: .sabit(genislik: 180, yukseklik: 44)) {
                    oyun.bitisiYenidenGonder()
                }
            }
            SKAksiyonTusu(etiket: SKBtcFallMetin.t("btcfall.over.again"), bicim: .birincil,
                          boy: .sabit(genislik: 180, yukseklik: 44), acik: oyun.baslatilabilir) {
                oyun.basla()
            }
            if oyun.baslatmaHatasi != nil {
                SKYuzeyDurumu(metin: baslangicDurumu, renk: .rdlZarar)
            }
        }
    }

    private var bitisSebebi: String {
        if !oyun.defterVar { return "" }
        if oyun.disariDustu { return SKBtcFallMetin.t("btcfall.over.out") }
        return SKBtcFallMetin.t(oyun.oyuncuBitirdi ? "btcfall.over.quit" : "btcfall.over.sensor")
    }

    /// Gönderilemeyen bitişin satırı: kök hâlleri (hesap · kapalı · OFFLINE) ve dürüst 4xx (KARAR 97; `SKIstekReddiSatiri`).
    private func bitisHatasiMetni(_ h: SKBtcFallHata?) -> String {
        switch h {
        case .hesapGerekli?: return SKM3KokDurumu.hesap.metin
        case .modulKapali?: return SKM3KokDurumu.kapali.metin
        case .sinirli?: return SKIstekReddiSatiri.sinirliMetin
        case .istekReddi?: return SKIstekReddiSatiri.metin
        case .ulasilamadi?, .bicim?, .zatenBitti?, nil: return SKM3KokDurumu.offline.metin
        }
    }

    /// Skoru kim saydı — sunucunun denetimi (notu §4.4 · D2).
    @ViewBuilder
    private var dogrulamaSatiri: some View {
        HStack(spacing: normalizeWidth(6)) {
            switch (oyun.asama, oyun.sonuc, oyun.bitisHatasi) {
            case (.gonderiliyor, _, _):
                SKYuzeyDurumu(metin: SKBtcFallMetin.t("btcfall.verify.wait"))
            case (_, let s?, _) where !s.valid:
                SKRozet(metin: SKBtcFallMetin.t("btcfall.verify.void"), renk: .rdlZarar)
                SKYuzeyDurumu(metin: voidSebebi(s.voidKodu), renk: .rdlZarar)
            case (_, _?, _):
                SKRozet(metin: SKBtcFallMetin.t("btcfall.verify.ok"), renk: .rdlKazanc, nokta: true)
            case (_, nil, .zatenBitti?):
                SKRozet(metin: SKBtcFallMetin.t("btcfall.verify.ok"), renk: .rdlSoluk)
                SKYuzeyDurumu(metin: SKBtcFallMetin.t("btcfall.verify.already"))
            case (_, nil, .bicim?):
                SKRozet(metin: SKBtcFallMetin.t("btcfall.verify.unsent"), renk: .rdlZarar)
                SKYuzeyDurumu(metin: SKBtcFallMetin.t("btcfall.verify.format"), renk: .rdlZarar)
            case (_, nil, _?):
                SKRozet(metin: SKBtcFallMetin.t("btcfall.verify.unsent"), renk: .rdlZarar)
                SKYuzeyDurumu(metin: bitisHatasiMetni(oyun.bitisHatasi), renk: .rdlZarar)
            default:
                EmptyView()
            }
            SKBilgiDugmesi(kimlik: "btcfall.score")
        }
        if let s = oyun.sonuc, s.valid {
            SKYuzeyDurumu(metin: String(format: SKBtcFallMetin.t("btcfall.verify.paid"),
                                        SKBtcFallBicim.dolar(s.payoutP1x)), renk: .rdlKazanc)
        }
        if oyun.onizlemeEslesti == false {
            SKYuzeyDurumu(metin: String(format: SKBtcFallMetin.t("btcfall.verify.preview"),
                                        SKBtcFallBicim.sayi(oyun.puan)), renk: .rdlZarar)
        }
    }

    private func voidSebebi(_ kod: String?) -> String {
        switch kod {
        case "LATE_FINISH": return SKBtcFallMetin.t("btcfall.void.late")
        case "POWER_STOCK", "POWER_COOLDOWN", "POWER_TARGET": return SKBtcFallMetin.t("btcfall.void.power")
        case "DROP_INTERVAL", "EVENT_RATE", "DURATION", "TIME_ORDER": return SKBtcFallMetin.t("btcfall.void.clock")
        default: return SKBtcFallMetin.t("btcfall.void.ledger")
        }
    }
}
