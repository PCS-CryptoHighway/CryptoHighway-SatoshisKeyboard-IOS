//
//  SKDefter.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · defter: turlar + dolumlar + funding (TI-2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Seferin akan defteri (KARAR 2: defter = turların listesi), en yeni tur
//  üstte. Her tur bir satır: `TUR n` · sembol · aralık · durum · net. Altında
//  satırın kanıtı: dolumlar (yön · fiyat · adet · ücret, `kaynak` sunucunun
//  söylediği) ve P08 perp turunda funding satırları.
//
//  ═══ FUNDING SATIRI (KARAR 41 · plan E3g) ═════════════════════════════════
//  Funding bir DOLUM DEĞİLDİR ve ücret DEĞİLDİR: ayrı satır türü, kendi
//  sözüyle. Kaynak `sonuc.funding.satirlar[{anMs, oran, tutarP1x, …}]`;
//  tutar ve işaret sunucudan (istemci oran × nominal HESAPLAMAZ).
//  Sözü: `sk.train.etiket.funding` (Server `train` grubu, ayna) — EN
//    FUNDING · TR FONLAMA (KARAR 49); TEK yer `SKFundingSatiri.etiket`
//    (defter satırı ve karne aynı sözü okur).
//
//  ═══ SAF SUNUM (Blok 534-d6 S) ════════════════════════════════════════════
//  Tur başlığı (rozet dahil), P01 · P05 · P02 defter satırları, kaçırma ve neden satırları
//  `SKDefterSunum.tur` (Foundation, SwiftUI'siz) üretir: metin · rol · dal orada. Bu dosyadaki
//  View'lar yalnız `[SKDefterSatiri]` çizer; rol → renk tek tablo (`SKDefterRol.renk`). Kapı
//  `sk_train_guard` K: `sonuc`/model okuyan tek yer `SKDefterTurGirdisi(tur)` + P08 funding
//  (`fundingSatirlari`) + dolum satırı (`SKTrainDolumDTO`). Davranış `sk_defter_sunum_534_guard`
//  (swiftc, Server biçimli fikstür, EN + TR) ile kanıtlanır.
//
//  ═══ PERF · YERLEŞİM (Blok 538) ═══════════════════════════════════════════
//  Satırlar düz `VStack` (bir seferin turları, onlarca değil); gölge yok; saat yok (geri sayım
//  `SKTurDurumu`nda). `LazyVStack` KART İÇİNDE KULLANILMAZ: kaydırmanın doğrudan içeriği değilken
//  yüksekliği çizilmemiş satırlardan TAHMİN edilir; dolumlu turlar (3 satır) tek satırlı turlardan
//  uzun olduğundan kart zemini kısa kalıyor, içerik iki yana taşıyordu (EN P03 10-30: «LEDGER»
//  üst kenara biniyor, «ROUND 1 … BUY» alt kenarda kesik). Nöbet `sk_defter_kirpma_538_guard`.
//

import SwiftUI

struct SKDefter: View {
    let turlar: [SKTrainTurDTO]
    /// P05 `time` nedeninin süresi — ders sabiti `ROUND_MS` (ms); biçim pilot `mmss(ROUND_MS)` (P05-T030:625) saf katmanda.
    /// Sabit yoksa `nil` → «time» nedeni çizilmez (uydurma süre yok).
    var turSuresiMs: Double? = nil
    /// P05 kaçırılan tur `expired` nedeninin süresi — ders sabiti `FLAG_MS` (ms, pilot `mmss(FLAG_MS)`); yoksa çizilmez.
    var kararSuresiMs: Double? = nil

    var body: some View {
        SKYuzeyKarti(baslik: "LEDGER", dilAnahtari: "sk.train.etiket.defter", bilgi: "train.lesson") {
            if turlar.isEmpty {
                SKYuzeyDurumu(metin: SKM3KokDurumu.bos.metin)
            } else {
                let sirali = turlar.sorted { $0.sira > $1.sira }
                VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    ForEach(sirali) { tur in
                        SKDefterTuru(tur: tur, turSuresiMs: turSuresiMs, kararSuresiMs: kararSuresiMs)
                        if tur.id != sirali.last?.id {
                            Rectangle().fill(Color.rdlCizgi).frame(height: 1)
                        }
                    }
                }
            }
        }
    }
}

/// Uygulamanın sözlüğü — `AppLocale` + `.buyukHarf(.dil)` (saf katman `SKDefterSozlugu`yu parametre alır; Blok 534-d6 S).
extension SKDefterSozlugu {
    static var uygulama: SKDefterSozlugu {
        SKDefterSozlugu(dil: AppLocale.paraDili,
                        t: { AppLocale.t($0, value: $1) },
                        cogul: { AppLocale.plural($0, $1, $2) },
                        buyukHarf: { $0.buyukHarf(.dil) })
    }
}

extension SKDefterTurGirdisi {
    /// `SKTrainTurDTO`nun sunuma giren alanları — tek okuma yeri (kapı K: `sonuc`/model okuyan View yok).
    init(_ tur: SKTrainTurDTO) {
        self.init(sira: tur.sira, sembol: tur.sembol, aralik: tur.aralik, durum: tur.durum, kalip: tur.kalip,
                  netP1x: tur.netP1x, karar: tur.karar, sonuc: tur.sonuc)
    }
}

/// Rol → renk · yazı rolü (plan §0.3 rol tablosu; `SKDefterSunum.swift` başlığı). View'ın TEK tablosu — hesap yok.
extension SKDefterRol {
    var renk: Color {
        switch self {
        case .govde: return .rdlMetin
        case .etiket, .soluk: return .rdlSoluk
        case .veri: return .rdlVeri
        case .zarar: return .rdlZarar
        case .vurgu: return .rdlVurgu
        case .amber: return .rdlAmber
        }
    }

    var yaziRolu: RDLYaziRolu { self == .etiket ? .etiket : .satirMetni }
}

/// Defterin bir turu: saf katmanın satırları (başlık · P01 · P05 · kaçırma · P02) + kanıt satırları (dolum · funding).
/// Blok 534-d6 S: metin, sayı, rol ve dal `SKDefterSunum.tur`dan gelir; burada yalnız çizim.
private struct SKDefterTuru: View {
    let tur: SKTrainTurDTO
    let turSuresiMs: Double?
    let kararSuresiMs: Double?

    var body: some View {
        let satirlar = SKDefterSunum.tur(SKDefterTurGirdisi(tur), turSuresiMs: turSuresiMs, kararSuresiMs: kararSuresiMs,
                                         sozluk: .uygulama)
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            ForEach(Array(satirlar.enumerated()), id: \.offset) { _, satir in
                SKDefterSatirGorunumu(satir: satir)
            }
            ForEach(Array(tur.dolumlar.enumerated()), id: \.offset) { _, d in
                SKDolumSatiri(dolum: d)
            }
            ForEach(Array(fundingSatirlari.enumerated()), id: \.offset) { _, f in
                SKFundingSatiri(satir: f)
            }
        }
    }

    /// P08 funding satırları (KARAR 41) — `sonuc.funding.satirlar`; S kapsamı dışı (dolum gibi kanıt satırı), kapı K listesinde.
    private var fundingSatirlari: [[String: SKHamJSON]] {
        (tur.sonuc?["funding"]?["satirlar"].dizi ?? []).compactMap(\.nesneDegeri)
    }
}

/// Bir satır: sol parçalar · esnek boşluk · sağ parçalar, ya da etiket/değer kotasyonu.
private struct SKDefterSatirGorunumu: View {
    let satir: SKDefterSatiri

    var body: some View {
        switch satir {
        case .sutunlar(let sol, let sag):
            HStack(spacing: normalizeWidth(8)) {
                ForEach(Array(sol.enumerated()), id: \.offset) { _, p in SKDefterParcaGorunumu(parca: p) }
                Spacer(minLength: 0)
                ForEach(Array(sag.enumerated()), id: \.offset) { _, p in SKDefterParcaGorunumu(parca: p) }
            }
        case .kotasyon(let etiket, let deger, let rol):
            SKKotasyonSatiri(etiket: etiket, deger: deger, degerRengi: rol.renk)
        }
    }
}

/// Tek parça: rozet (`SKRozet` çerçeve) ya da tek satır yazı (rolün yazı rolü + rengi; sayısal kasa).
private struct SKDefterParcaGorunumu: View {
    let parca: SKDefterParca

    var body: some View {
        if parca.bicim == .rozet {
            SKRozet(metin: parca.metin, renk: parca.rol.renk, bicim: .cerceve)
        } else {
            let yazi = Text(verbatim: parca.metin)
            (parca.sayisal ? yazi.monospacedDigit() : yazi)
                .rdlYazi(parca.rol.yaziRolu)
                .foregroundStyle(parca.rol.renk)
                .skTekSatir()
        }
    }
}

/// Dolum: `BUY · $81,108.11 × 0.0123 · FEE · $0.10`.
private struct SKDolumSatiri: View {
    let dolum: SKTrainDolumDTO

    var body: some View {
        HStack(spacing: normalizeWidth(6)) {
            Text(verbatim: yon)
                .rdlYazi(.satirMetni)
                .foregroundStyle(dolum.yon == .alis ? Color.rdlVeri : Color.rdlZarar)
                .skTekSatir()
            Text(verbatim: fiyat + " × " + adet)
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(Color.rdlMetin)
                .skTekSatir()
            Spacer(minLength: 0)
            Text(verbatim: AppLocale.t("sk.train.etiket.ucret", value: "FEE · %@").replacingOccurrences(of: "%@", with: SKTrainPara.metin(dolum.ucretP1x)))
                .rdlYazi(.etiket)
                .monospacedDigit()
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
        }
    }

    private var yon: String {
        dolum.yon == .alis
            ? AppLocale.t("sk.m3.piyasa.emir.al", value: "BUY")
            : AppLocale.t("sk.m3.piyasa.emir.sat", value: "SELL")
    }

    /// Dec(36,6) dize → piyasa fiyatı biçimi (`fiyatBasamagi`); biçimsizse ham dize.
    private var fiyat: String {
        guard let p = Double(dolum.fiyat), p.isFinite else { return dolum.fiyat }
        return SKSanalDolar.fiyat(p, dil: AppLocale.paraDili)
    }

    private var adet: String { dolum.adetMetni }
}

extension SKTrainDolumDTO {
    /// Adet dizesi float'a uğramaz; yalnız ayraç dile göre (KARAR 52 i). Defter ve tur kartlarının BÜYÜKLÜK satırı
    /// aynı biçimi okur (Blok 534-f: tur kartı ham dizeyi basıyordu, TR «0.224915»).
    var adetMetni: String {
        guard let d = SKCoinPara.ondalik(adet) else { return adet }
        return SKCoinPara.adetMetni(d, dil: AppLocale.paraDili)
    }
}

/// P08 funding satırı — ücret değil, dolum değil (KARAR 41).
struct SKFundingSatiri: View {
    /// KARAR 49: EN FUNDING · TR FONLAMA (Server `train.etiket.funding`).
    static var etiket: String { AppLocale.t("sk.train.etiket.funding", value: "FUNDING") }

    let satir: [String: SKHamJSON]

    var body: some View {
        HStack(spacing: normalizeWidth(6)) {
            Text(verbatim: Self.etiket)
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            if let an = anMetni {
                Text(verbatim: an)
                    .rdlYazi(.etiket)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
            if let oran = satir["oran"]?.sayi {
                Text(verbatim: SKSanalDolar.yuzde(oran * 100, dil: AppLocale.paraDili))
                    .rdlYazi(.etiket)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
            Spacer(minLength: 0)
            if let tutar = satir.p1x("tutarP1x") {
                Text(verbatim: SKTrainPara.pnl(tutar))
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(SKTrainPara.renk(tutar))
                    .skTekSatir()
            }
        }
    }

    /// Funding anı (UTC saat:dakika) — sunucunun `anMs`i.
    private var anMetni: String? {
        guard let ms = satir["anMs"]?.sayi, ms.isFinite else { return nil }
        return SKM3Istemci.utc(Date(timeIntervalSince1970: ms / 1000)) + " UTC"
    }
}
