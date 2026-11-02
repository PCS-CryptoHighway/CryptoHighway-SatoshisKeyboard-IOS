//
//  SKMergeFallKatmanlari.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · SK MERGE FALL kuyu katmanları (I5-c)
//
//  Kuyunun üstünde duran dört hâl (prototip `MergeFall.tsx` alt katmanları):
//   · bekliyor  — kural cümlesi + START (canlı fiyat ve sunucu yoksa kapalı,
//                 sebebi tek satırda: `olu_tap_guard`);
//   · bitti     — kutu taştı; skor SUNUCUNUN, önizlemeyle eşleşmesi yazılı;
//                 sayılmayan oyun (VOID) sebebiyle; gönderilemeyen defter
//                 tekrar gönderilir;
//   · PAL       — tepe kademe doğdu, oyun 2,6 sn durur;
//   · OFFLINE   — canlı BTC sustu, oyun durdu (notu §4.5 · D5).
//  Açıklama cümleleri ⓘ'dedir (`mf.merge` · `mf.pal` · `mf.score`).
//

import SwiftUI

struct SKMergeFallKatmanlari: View {
    let oyun: SKMergeFallOyunu

    var body: some View {
        ZStack {
            if oyun.palAni != nil {
                palToreni
            }
            if oyun.cevrimdisiDurdu {
                cevrimdisiKatmani
            }
            switch oyun.asama {
            case .bekliyor, .basliyor:
                perde { baslangic }
            case .dogruluyor, .bitti:
                perde { bitis }
            case .canli:
                EmptyView()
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
        // M0: iki satırlık büyük kural cümlesi — her satır tek satır sözleşmesiyle.
        kuralSatiri(SKMergeFallMetin.t("mf.idle.title"))
        kuralSatiri(SKMergeFallMetin.t("mf.idle.title2"))
        Text(verbatim: SKMergeFallMetin.t("mf.idle.hint"))
            .rdlYazi(.satirMetni)
            .foregroundStyle(Color.rdlMetinYumusak)
            .multilineTextAlignment(.center)
            .lineLimit(2)
        SKAksiyonTusu(etiket: SKMergeFallMetin.t("mf.start"), bicim: .birincil,
                      boy: .sabit(genislik: 160, yukseklik: 44), acik: oyun.baslatilabilir) {
            oyun.basla()
        }
        .padding(.top, normalize(4))
        HStack(spacing: normalizeWidth(6)) {
            SKYuzeyDurumu(metin: baslangicDurumu, renk: oyun.baslatilabilir ? .rdlSoluk : .rdlZarar)
            SKBilgiDugmesi(kimlik: "mf.merge")
        }
    }

    private func kuralSatiri(_ metin: String) -> some View {
        Text(verbatim: metin)
            .rdlYazi(.ekranDegeri)
            .foregroundStyle(Color.rdlVurgu)
            .skTekSatir()
    }

    /// START'ın altındaki tek satır: neden kapalı, ya da ne olacak.
    private var baslangicDurumu: String {
        if oyun.asama == .basliyor { return SKMergeFallMetin.t("mf.start.wait") }
        switch oyun.baslatmaHatasi {
        case .piyasaYok?: return SKMergeFallMetin.t("mf.start.market")
        case .modulKapali?: return SKM3KokDurumu.kapali.metin
        case .hesapGerekli?: return SKM3KokDurumu.hesap.metin
        case .ulasilamadi?: return SKM3KokDurumu.offline.metin
        case .sinirli?: return SKIstekReddiSatiri.sinirliMetin
        case .istekReddi?: return SKIstekReddiSatiri.metin
        case nil: break
        }
        if !SKM3Istemci.istenebilir || oyun.baglanti == .offline {
            return oyun.hesap || SKM3Istemci.oturumsuz ? SKM3KokDurumu.hesap.metin : (oyun.kapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin)
        }
        if oyun.besleme != .canli { return SKMergeFallMetin.t("mf.start.market") }
        return SKMergeFallMetin.t("mf.start.ready")
    }

    // ── Bitiş ─────────────────────────────────────────────────────────────

    @ViewBuilder
    private var bitis: some View {
        SKRozet(metin: SKMergeFallMetin.t("mf.over.title"), renk: .rdlKor, bicim: .ciplak)
        if let d = oyun.defter {
            let s = oyun.sonuc
            Text(verbatim: SKMergeFallBicim.sayi(s?.score ?? d.skor))
                .rdlYazi(.sonucDegeri)
                .foregroundStyle(s?.sayildi == false ? Color.rdlSoluk : Color.rdlVurgu)
                .skTekSatir()
            let enYuksek = s?.tierMax ?? d.enYuksek
            HStack(spacing: normalizeWidth(6)) {
                SKMfKapak(kademe: enYuksek, boy: 28)
                Text(verbatim: SKMergeFallBicim.kademeAdi(enYuksek))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
            }
            Text(verbatim: SKMergeFallMetin.cogul("mf.over.stats",
                                  s?.merges ?? d.birlesme, s?.chainMax ?? d.enUzunZincir, s?.gold ?? 0))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            dogrulamaSatiri
            if let s, !s.drops.isEmpty {
                dropSatiri(s.drops)
            }
        }
        if oyun.asama == .bitti {
            if oyun.bitisHatasi != nil {
                SKAksiyonTusu(etiket: SKMergeFallMetin.t("mf.verify.retry"), bicim: .birincil,
                              boy: .sabit(genislik: 160, yukseklik: 44)) {
                    oyun.bitisiYenidenGonder()
                }
            } else {
                SKAksiyonTusu(etiket: SKMergeFallMetin.t("mf.again"), bicim: .birincil,
                              boy: .sabit(genislik: 160, yukseklik: 44), acik: oyun.baslatilabilir) {
                    oyun.basla()
                }
                if !oyun.baslatilabilir {
                    SKYuzeyDurumu(metin: baslangicDurumu, renk: .rdlZarar)
                }
            }
        }
    }

    /// Gönderilemeyen bitişin satırı: kök hâlleri (hesap · kapalı · OFFLINE) ve dürüst 4xx (KARAR 97; `SKIstekReddiSatiri`).
    private func bitisHatasiMetni(_ h: SKMfHata?) -> String {
        switch h {
        case .hesapGerekli?: return SKM3KokDurumu.hesap.metin
        case .modulKapali?: return SKM3KokDurumu.kapali.metin
        case .sinirli?: return SKIstekReddiSatiri.sinirliMetin
        case .istekReddi?: return SKIstekReddiSatiri.metin
        case .ulasilamadi?, .piyasaYok?, nil: return SKM3KokDurumu.offline.metin
        }
    }

    /// Skoru kim saydı — sunucunun replay'i (notu §4.6 · D2).
    @ViewBuilder
    private var dogrulamaSatiri: some View {
        HStack(spacing: normalizeWidth(6)) {
            switch (oyun.asama, oyun.sonuc, oyun.bitisHatasi) {
            case (.dogruluyor, _, _):
                SKYuzeyDurumu(metin: SKMergeFallMetin.t("mf.verify.wait"))
            case (_, let s?, _) where !s.sayildi:
                SKRozet(metin: SKMergeFallMetin.t("mf.verify.void"), renk: .rdlZarar)
                SKYuzeyDurumu(metin: voidSebebi(s.voidReason), renk: .rdlZarar)
            case (_, let s?, _):
                SKRozet(metin: SKMergeFallMetin.t("mf.verify.ok"), renk: .rdlKazanc, nokta: true)
                if oyun.onizlemeEslesti == false, let d = oyun.defter {
                    SKYuzeyDurumu(metin: String(format: SKMergeFallMetin.t("mf.verify.preview"),
                                                SKMergeFallBicim.sayi(d.skor)), renk: .rdlZarar)
                }
            case (_, nil, _?):
                SKRozet(metin: SKMergeFallMetin.t("mf.verify.unsent"), renk: .rdlZarar)
                SKYuzeyDurumu(metin: bitisHatasiMetni(oyun.bitisHatasi), renk: .rdlZarar)
            default:
                EmptyView()
            }
            SKBilgiDugmesi(kimlik: "mf.score")
        }
    }

    private func voidSebebi(_ kod: String?) -> String {
        switch kod {
        case "TOO_SLOW": return SKMergeFallMetin.t("mf.void.slow")
        case "ABANDONED": return SKMergeFallMetin.t("mf.void.abandoned")
        default: return SKMergeFallMetin.t("mf.void.ledger")
        }
    }

    /// Drop'lar nadirliğe göre sayılır (bir oyunda onlarca olabilir; rozet
    /// başına bir drop kuyuyu taşırırdı — ölçüldü, 1044 kapaklık oyun).
    private func dropSatiri(_ drops: [SKMfDropDTO]) -> some View {
        let sira = ["relic", "epic", "rare", "common"]
        let sayim = sira.compactMap { n -> (String, Int)? in
            let k = drops.filter { $0.rarity == n }.count
            return k > 0 ? (n, k) : nil
        }
        return VStack(spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(6)) {
                Text(verbatim: SKMergeFallMetin.t("mf.drop.title"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                SKBilgiDugmesi(kimlik: "mf.drops")
            }
            // Dört nadirlik tek satıra sığmazsa ikiye bölünür (sıkışmaz).
            ViewThatFits(in: .horizontal) {
                rozetler(sayim)
                VStack(spacing: normalizeHeight(6)) {
                    rozetler(Array(sayim.prefix(2)))
                    rozetler(Array(sayim.dropFirst(2)))
                }
            }
            if oyun.sonuc?.dropsGrant != nil {
                SKYuzeyDurumu(metin: SKMergeFallMetin.t("mf.drop.pending"))
            }
        }
    }

    private func rozetler(_ sayim: [(String, Int)]) -> some View {
        HStack(spacing: normalizeWidth(6)) {
            ForEach(sayim, id: \.0) { n, k in
                SKRozet(metin: "\(SKMergeFallRenk.nadirlikAdi(n)) " + SKSayi.carpan(Double(k), dil: AppLocale.paraDili),   // KARAR 62 c: "3x"
                        renk: SKMergeFallRenk.nadirlik(n))
            }
        }
    }

    // ── PAL töreni ────────────────────────────────────────────────────────

    private var palToreni: some View {
        VStack(spacing: normalizeHeight(8)) {
            SKMfKapak(kademe: SKMergeFall.palKademesi, boy: 96)
            Text(verbatim: SKMergeFallBicim.kademeAdi(SKMergeFall.palKademesi))
                .rdlYazi(.ekranDegeri)
                .foregroundStyle(Color.rdlVurgu)
                .multilineTextAlignment(.center)
                .skTekSatir()
            Text(verbatim: String(format: SKMergeFallMetin.t("mf.pal.born"),
                                  SKMergeFallBicim.sayi(SKMergeFall.kademePuani(SKMergeFall.palKademesi))))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlMetin)
                .skTekSatir()
            SKBilgiDugmesi(kimlik: "mf.pal")
        }
        .padding(normalize(12))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.rdlZemin.opacity(0.8))
    }

    // ── OFFLINE ───────────────────────────────────────────────────────────

    private var cevrimdisiKatmani: some View {
        VStack(spacing: normalizeHeight(8)) {
            SKRozet(metin: AppLocale.t("sk.rozet.cevrimdisi", value: "OFFLINE"), renk: .rdlZarar)
            SKYuzeyDurumu(metin: SKMergeFallMetin.t("mf.paused.offline"), renk: .rdlMetin)
            SKBilgiDugmesi(kimlik: "mf.speed")
        }
        .padding(normalize(12))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.rdlZemin.opacity(0.85))
    }
}

/// Nadirliğin rengi — rol okur (hex yok).
enum SKMergeFallRenk {
    static func nadirlik(_ n: String) -> Color {
        switch n {
        case "rare": return .rdlVeri
        case "epic": return .rdlMenekse
        case "relic": return .rdlVurgu
        default: return .rdlSoluk
        }
    }

    /// Nadirliğin adı — I5-0'ın `mf.rarity.*` anahtarları.
    static func nadirlikAdi(_ n: String) -> String {
        switch n {
        case "rare": return SKMergeFallMetin.t("mf.rarity.rare")
        case "epic": return SKMergeFallMetin.t("mf.rarity.epic")
        case "relic": return SKMergeFallMetin.t("mf.rarity.relic")
        default: return SKMergeFallMetin.t("mf.rarity.common")
        }
    }
}
