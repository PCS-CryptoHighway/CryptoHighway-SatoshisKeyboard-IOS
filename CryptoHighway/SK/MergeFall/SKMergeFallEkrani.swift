//
//  SKMergeFallEkrani.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · SK MERGE FALL ekranı (I5-c)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Çekmecenin MERGE FALL satırının ekranı. Sıra M0 taslağının telefona
//  dizilmiş hâli (`M0/m0/ch-sk-m0.html` › mergefall; prototip `MergeFall.tsx`):
//  günün kurulu → oyun paneli (SCORE · HIGHEST · NEXT, canlı BTC hızı, kuyu)
//  → merdiven → kendi oyunların. Taslağın açıklama paragrafı yüzeyde YOK:
//  iki katman kuralı, cümle ⓘ `mf.page`de (ev Server).
//
//  ═══ HER SAYI GERÇEK ══════════════════════════════════════════════════════
//  Kurul ve oyunlar sunucudan (bot yok; boşsa dürüst boş — D10). Skor
//  sunucunun replay'i; kuyunun saydığı önizlemedir. Canlı fiyat yoksa hız
//  satırı OFFLINE yazar, uydurma aralık yok.
//

import SwiftUI

struct SKMergeFallEkrani: View {
    /// Kökün kaydırıcısı: oyun başlayınca HUD ekranın başına gelir.
    var kaydir: (String) -> Void = { _ in }
    static let hudKimligi = "mf.hud"
    @State private var oyun = SKMergeFallOyunu()
    /// Ekranda mı (onAppear/onDisappear). `\.scenePhase` bu UIKit-yaşam-döngülü
    /// uygulamada hep `.background` döner (Blok 527 ölçümü) → öne geliş bildirimden.
    @State private var gorunur = false

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            SKMergeFallKurulKarti(oyun: oyun)
            oyunPaneli
            SKMergeFallMerdiveni(enYuksek: oyun.defter?.enYuksek ?? 0)
            SKMergeFallOyunlarim(oyun: oyun)
        }
        .padding(normalize(12))
        .padding(.bottom, AltSeritAcikligi.pay)
        .overlay { SKParcacikKatmani(havuz: .ortak) }
        .onAppear { oyun.ac() }
        .onDisappear { oyun.kapat() }
        .skMergeFallProbu(oyun)
        .onChange(of: oyun.asama) { _, yeni in
            if yeni == .canli { kaydir(Self.hudKimligi) }
        }
        .onAppear { gorunur = true }
        .onDisappear { gorunur = false }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            if gorunur { Task { await oyun.yenile() } }
        }
        // #461: bağlantı dönüşü — öne gelişle AYNI tazeleme (perde kalkınca sunucudan yeniden okunur).
        .onReceive(SKBaglantiDonusu.donus) { _ in
            if gorunur { Task { await oyun.yenile() } }
        }
    }

    // ── Oyun paneli ───────────────────────────────────────────────────────

    private var oyunPaneli: some View {
        SKYuzeyKarti(baslik: SKMergeFallMetin.t("mf.play.title"), bilgi: "mf.page", rozet: beslemeRozeti) {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                hud.id(Self.hudKimligi)
                hizSatiri
                SKMergeFallKuyusu(oyun: oyun)
            }
        }
    }

    /// Üç HUD etiketi aynı satırda: ⓘ'li ve ⓘ'siz etiket aynı boyda.
    private static var etiketBoyu: CGFloat { normalize(24) }

    private var beslemeRozeti: SKRozet {
        switch oyun.besleme {
        case .canli:
            return SKRozet(metin: AppLocale.t("sk.rozet.canli", value: "LIVE"), renk: .rdlVeri, bicim: .cerceve, nokta: true)
        case .baglaniyor:
            return SKRozet(metin: SKMergeFallMetin.t("mf.feed.connecting"), renk: .rdlSoluk, bicim: .ciplak)
        case .cevrimdisi:
            return SKRozet(metin: AppLocale.t("sk.rozet.cevrimdisi", value: "OFFLINE"), renk: .rdlZarar, bicim: .cerceve)
        }
    }

    /// SCORE · HIGHEST · NEXT (prototip üç sütun).
    private var hud: some View {
        let d = oyun.defter
        let canli = oyun.asama == .canli
        return HStack(alignment: .top, spacing: normalizeWidth(8)) {
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                SKYuzeyEtiketi(metin: SKMergeFallMetin.t("mf.hud.score"), bilgi: "mf.score")
                    .frame(minHeight: Self.etiketBoyu, alignment: .leading)
                SKYuzeyDegeri(metin: SKMergeFallBicim.sayi(oyun.sonuc?.score ?? d?.skor ?? 0), renk: .rdlVurgu)
                Text(verbatim: SKMergeFallMetin.cogul("mf.hud.merges", d?.birlesme ?? 0))
                    .rdlYazi(.bilgi)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                SKYuzeyEtiketi(metin: SKMergeFallMetin.t("mf.hud.highest"))
                    .frame(minHeight: Self.etiketBoyu, alignment: .leading)
                HStack(spacing: normalizeWidth(6)) {
                    SKMfKapak(kademe: d?.enYuksek ?? 0, boy: 26)
                    Text(verbatim: SKMergeFallBicim.kademeAdi(d?.enYuksek ?? 0))
                        .rdlYazi(.satirMetni)
                        .fontWeight(.bold)
                        .foregroundStyle(Color.rdlVurgu)
                        .skTekSatir()
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                SKYuzeyEtiketi(metin: SKMergeFallMetin.t("mf.hud.next"), bilgi: "mf.next")
                    .frame(minHeight: Self.etiketBoyu, alignment: .leading)
                HStack(spacing: normalizeWidth(6)) {
                    if canli, let d {
                        SKMfKapak(kademe: d.sonraki, boy: 26)
                        Text(verbatim: SKMergeFallBicim.kademeAdi(d.sonraki))
                            .rdlYazi(.satirMetni)
                            .foregroundStyle(Color.rdlSoluk)
                            .skTekSatir()
                    } else {
                        Text(verbatim: "—")
                            .rdlYazi(.satirMetni)
                            .foregroundStyle(Color.rdlSoluk)
                    }
                }
                .frame(minHeight: normalize(26))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Canlı BTC'nin 1 dk aralığı ve satır süresi — hız GERÇEK fiyattan.
    private var hizSatiri: some View {
        HStack(spacing: normalizeWidth(6)) {
            Text(verbatim: SKMergeFallMetin.t("mf.speed.range"))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlMetinYumusak)
                .skTekSatir()
            Text(verbatim: oyun.besleme == .canli ? SKSayi.yuzde(oyun.volYuzde, dil: AppLocale.paraDili, hane: 3).replacingOccurrences(of: "+", with: "") : "—")
                .rdlYazi(.satirMetni)
                .fontWeight(.bold)
                .foregroundStyle(Color.rdlVeri)
                .skTekSatir()
            Spacer(minLength: normalizeWidth(4))
            Text(verbatim: SKMergeFallMetin.t("mf.speed.row"))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlMetinYumusak)
                .skTekSatir()
            Text(verbatim: oyun.besleme == .canli ? SKSayi.sayi(Double(oyun.dususMs) / 1000, hane: 2, dil: AppLocale.paraDili) + " s" : "—")
                .rdlYazi(.satirMetni)
                .fontWeight(.bold)
                .foregroundStyle(Color.rdlVeri)
                .skTekSatir()
            SKBilgiDugmesi(kimlik: "mf.speed")
        }
        .padding(.horizontal, normalize(8))
        .padding(.vertical, normalize(6))
        .overlay(RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)).stroke(Color.rdlCizgi, lineWidth: 1))
    }
}

// MARK: - Günün kurulu

struct SKMergeFallKurulKarti: View {
    let oyun: SKMergeFallOyunu

    var body: some View {
        SKYuzeyKarti(baslik: SKMergeFallMetin.t("mf.board.title"), bilgi: "mf.board") {
            if oyun.baglanti == .offline || !SKM3Istemci.istenebilir {
                SKYuzeyDurumu(metin: oyun.hesap || SKM3Istemci.oturumsuz ? SKM3KokDurumu.hesap.metin : (oyun.kapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin))
                if !(oyun.hesap || SKM3Istemci.oturumsuz) && oyun.kapali { SKKapaliYonDugmesi(kendi: .mergeFall) }   // KARAR 167 (2) · #231
            } else if let k = oyun.kurul {
                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                    HStack(spacing: normalizeWidth(6)) {
                        if let sen = k.you {
                            Text(verbatim: "#\(sen.rank)")   // etiket sayı gruplanmaz (KARAR 52 i)
                                .rdlYazi(.satirMetni).fontWeight(.bold)
                                .foregroundStyle(Color.rdlVurgu)
                        } else {
                            Text(verbatim: SKMergeFallMetin.t("mf.board.unranked"))
                                .rdlYazi(.satirMetni)
                                .foregroundStyle(Color.rdlSoluk)
                        }
                        Text(verbatim: String(format: SKMergeFallMetin.t("mf.board.of"), SKMergeFallBicim.sayi(k.total)))
                            .rdlYazi(.satirMetni)
                            .foregroundStyle(Color.rdlSoluk)
                        Text(verbatim: String(format: SKMergeFallMetin.t("mf.board.best"),
                                              SKMergeFallBicim.sayi(k.you?.score ?? 0)))
                            .rdlYazi(.satirMetni)
                            .foregroundStyle(Color.rdlVurgu)
                    }
                    .skTekSatir()
                    if let lider = k.rows.first {
                        SKYuzeyDurumu(metin: String(format: SKMergeFallMetin.t("mf.board.leader"),
                                                    SKMergeFallBicim.sayi(lider.score), lider.handle))
                    } else {
                        SKYuzeyDurumu(metin: SKM3KokDurumu.bos.metin)
                    }
                }
            } else {
                SKYuzeyDurumu(metin: SKMergeFallMetin.t("mf.feed.connecting"))
            }
        }
    }
}

// MARK: - Merdiven

struct SKMergeFallMerdiveni: View {
    let enYuksek: Int

    var body: some View {
        SKYuzeyKarti {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                HStack(spacing: normalizeWidth(6)) {
                    Text(verbatim: SKMergeFallMetin.t("mf.ladder.title"))
                        .rdlYazi(.kartBasligi)
                        .foregroundStyle(Color.rdlMetin)
                        .skTekSatir()
                    SKBilgiDugmesi(kimlik: "mf.score")
                    SKBilgiDugmesi(kimlik: "mf.drops")
                }
                ForEach(0...SKMergeFall.palKademesi, id: \.self) { k in
                    satir(k)
                }
                SKYuzeyDurumu(metin: SKMergeFallMetin.t("mf.ladder.foot"))
            }
        }
    }

    private func satir(_ k: Int) -> some View {
        let renk: Color = k <= enYuksek ? .rdlVurgu : .rdlSoluk
        let sans = SKMergeFall.dusmeSansi(kademe: k)
        return HStack(spacing: normalizeWidth(8)) {
            Text(verbatim: "\(k + 1)")
                .rdlYazi(.satirMetni).fontWeight(.bold)
                .foregroundStyle(renk)
                .frame(width: normalizeWidth(14), alignment: .trailing)
            SKMfKapak(kademe: k, boy: 22)
            Text(verbatim: SKMergeFallBicim.kademeAdi(k))
                .rdlYazi(.satirMetni)
                .foregroundStyle(renk)
                .skTekSatir()
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(verbatim: k == 0 ? "—" : "+\(SKMergeFallBicim.sayi(SKMergeFall.kademePuani(k)))")
                .rdlYazi(.satirMetni)
                .foregroundStyle(renk)
                .skTekSatir()
                .frame(width: normalizeWidth(56), alignment: .trailing)
            Text(verbatim: sans > 0 ? "\(Int((sans * 100).rounded()))%" : "")
                .rdlYazi(.bilgi)
                .foregroundStyle(Color.rdlSoluk)
                .frame(width: normalizeWidth(34), alignment: .trailing)
        }
    }
}

// MARK: - Kendi oyunların

struct SKMergeFallOyunlarim: View {
    let oyun: SKMergeFallOyunu

    var body: some View {
        SKYuzeyKarti(baslik: SKMergeFallMetin.t("mf.games.title")) {
            if oyun.baglanti == .offline || !SKM3Istemci.istenebilir {
                SKYuzeyDurumu(metin: oyun.hesap || SKM3Istemci.oturumsuz ? SKM3KokDurumu.hesap.metin : (oyun.kapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin))
            } else if oyun.oyunlar.isEmpty {
                SKYuzeyDurumu(metin: SKMergeFallMetin.t("mf.games.empty"))
            } else {
                VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                    ForEach(oyun.oyunlar.prefix(SKMergeFallOyunu.oyunSayisi)) { g in satir(g) }
                }
            }
        }
    }

    private func satir(_ g: SKMfOyunOzetiDTO) -> some View {
        HStack(spacing: normalizeWidth(8)) {
            SKMfKapak(kademe: g.tierMax ?? 0, boy: 22)
            Text(verbatim: g.status == "DONE" ? SKMergeFallBicim.kademeAdi(g.tierMax ?? 0)
                 : g.status == "OPEN" ? SKMergeFallMetin.t("mf.games.open") : SKMergeFallMetin.t("mf.verify.void"))
                .rdlYazi(.satirMetni)
                .foregroundStyle(g.status == "DONE" ? Color.rdlMetinYumusak : Color.rdlSoluk)
                .skTekSatir()
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(verbatim: g.score.map(SKMergeFallBicim.sayi) ?? "—")
                .rdlYazi(.satirMetni).fontWeight(.bold)
                .foregroundStyle(Color.rdlVurgu)
                .skTekSatir()
            Text(verbatim: g.status == "DONE"
                 ? String(format: SKMergeFallMetin.t("mf.games.gold"), g.gold ?? 0) : "")
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
                .frame(width: normalizeWidth(44), alignment: .trailing)
            // Blok 383: yaş saat sınırsız («31 sa 05 dk») — sütun en az 40, yaş kesilmez (KARAR 97).
            Text(verbatim: SKMergeFallBicim.once(SKM3Istemci.an(g.finishedAt ?? g.startedAt)))
                .rdlYazi(.bilgi)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
                .fixedSize(horizontal: true, vertical: false)
                .frame(minWidth: normalizeWidth(40), alignment: .trailing)
        }
    }
}
