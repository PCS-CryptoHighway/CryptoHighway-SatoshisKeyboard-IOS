//
//  SKTrainIlerleme.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · PROGRESS (TI-4)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Train › Lessons rayının PROGRESS çipi (`.yol(.trainIlerleme)`). Kaynak
//  `GET /sk/train/ilerleme` → `SKTrainIlerlemeDTO`: ders başına ilerleme
//  (biten sefer · en iyi karne · son oynama) ve sefer geçmişi (durum · karne
//  puanı · bitiş). M0'da ayrı ekran yok (PROGRESS → `train` kökü); bölüm
//  dili kökün ve LESSONS listesinin satır grameri.
//
//  ═══ KURALLAR ═════════════════════════════════════════════════════════════
//  · İstemci HESAP YAPMAZ: karne puanı sunucunun `karne.puan`ı (kalıp
//    tanımlar; puansız karne → satırda puan yok, uydurma yok). Sıra sunucunun.
//  · Ders adı `GET /dersler` kartından; yayında olmayan dersin adı yoksa
//    dersin KODU yazılır (P01…) — ad uydurulmaz.
//  · ⓘ: ekranın Server'da `train.progress` sayfası YOK (ölçüldü,
//    `train.icerik.json` 15 sayfa) → başlık ⓘ'sizdir; ders satırı kendi
//    `train.ders.<id>` sayfasını taşır (katalogda yoksa çizilmez).
//  · P02 kişisel süre (`kisiselSure`): oyuncu P02 oynadıysa PROGRESS
//    kartının sonunda tek satır (`SKKisiselSureSatiri`, P02 kartıyla aynı);
//    5 ölçümden önce sunucu `null` verir → değer "—" (sayı uydurulmaz).
//  · Öne gelişte yeniden sorulur (WS olayı yok, plan §0).
//

import SwiftUI

struct SKTrainIlerleme: View {
    static let dilAnahtari = "sk.cip.progress"
    @State private var veri = SKTrainVeri(getir: SKTrainIlerleme.getir,
                                          kayitVar: { !$0.ilerleme.seferler.isEmpty || !$0.ilerleme.dersler.isEmpty })
    @Environment(\.skKabukIcinde) private var kabukIcinde
    /// Öne gelişte yeniden sorulur, yalnız ekran görünürken (Blok 527 scenePhase
    /// ölçümü: `\.scenePhase` bu UIKit-yaşam-döngülü uygulamada hep `.background`
    /// döner — öndeyken de; `.onChange` hiç tetiklenmedi). Bildirim okunur.
    @State private var gorunur = false

    var body: some View {
        let ekran = ScrollView {
            LazyVStack(alignment: .leading, spacing: normalizeHeight(12)) {
                if let v = veri.deger, veri.durum == .acik {
                    dersler(v)
                    seferler(v)
                } else {
                    SKYuzeyKarti(baslik: "PROGRESS", dilAnahtari: "sk.train.bolum.ilerleme") {
                        SKYuzeyDurumu(metin: veri.durum.metin)
                    }
                }
            }
            .padding(normalize(12))
            .padding(.bottom, AltSeritAcikligi.pay)
        }
        .skM3KokZemini()
        .task { await veri.yukle() }
        .refreshable { await veri.yukle() }
        .onAppear { gorunur = true }
        .onDisappear { gorunur = false }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            if gorunur { Task { await veri.yukle() } }
        }
        // #461: bağlantı dönüşü — öne gelişle AYNI tazeleme (perde kalkınca sunucudan yeniden okunur).
        .onReceive(SKBaglantiDonusu.donus) { _ in
            if gorunur { Task { await veri.yukle() } }
        }

        if kabukIcinde {
            ekran
        } else {
            ekran.pageTitle(AppLocale.t(Self.dilAnahtari))
        }
    }

    // ── Ders başına ────────────────────────────────────────────────────────

    private func dersler(_ v: SKTrainIlerlemeVerisi) -> some View {
        SKYuzeyKarti(baslik: "PROGRESS", dilAnahtari: "sk.train.bolum.ilerleme") {
            if v.ilerleme.dersler.isEmpty {
                SKYuzeyDurumu(metin: SKM3KokDurumu.bos.metin)
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(v.ilerleme.dersler.enumerated()), id: \.element.id) { i, d in
                        if i > 0 { Rectangle().fill(Color.rdlCizgi).frame(height: 1) }
                        SKIlerlemeSatiri(
                            ad: v.ad(d.dersId),
                            bilgi: Self.dersBilgisi(d.dersId),
                            durum: "\(AppLocale.t("sk.train.etiket.sefer", value: "CAMPAIGN")) · \(d.bitenSefer)",
                            durumRengi: .rdlSoluk,
                            puan: d.enIyiKarne?["puan"]?.sayi,
                            an: d.sonOynama
                        )
                    }
                    if v.ilerleme.kisiselSure != nil || v.ilerleme.dersler.contains(where: { $0.dersId == "P02" }) {
                        Rectangle().fill(Color.rdlCizgi).frame(height: 1)
                        SKKisiselSureSatiri(sure: v.ilerleme.kisiselSure)
                            .padding(.vertical, normalizeHeight(8))
                    }
                    // I-P12b (P12-PLAN §4 S4 · d1 K9): P12 «Loss mirror» kartı — SON BİTEN P12 seferinin aynası (üst düzey
                    // `kayipAynasi`, P02 `kisiselSure` emsali); oynatıcı karnesiyle AYNI bileşen (`SKP12Aynasi` ← saf katman).
                    // Biten P12 seferi yoksa alan `nil` → kart çizilmez (süren sefer oynatıcıda görünür).
                    if let a = v.ilerleme.kayipAynasi {
                        Rectangle().fill(Color.rdlCizgi).frame(height: 1)
                        SKP12Aynasi(ayna: SKP12KarneSunum.ayna(a.karne, hedef: v.p12Hedef, ucretOrani: v.p12Ucret, soz: .uygulama))
                            .padding(.vertical, normalizeHeight(8))
                    }
                }
            }
        }
    }

    // ── Sefer geçmişi ──────────────────────────────────────────────────────

    private func seferler(_ v: SKTrainIlerlemeVerisi) -> some View {
        SKYuzeyKarti(baslik: "CAMPAIGN", dilAnahtari: "sk.train.etiket.sefer") {
            if v.ilerleme.seferler.isEmpty {
                SKYuzeyDurumu(metin: SKM3KokDurumu.bos.metin)
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(v.ilerleme.seferler.enumerated()), id: \.element.id) { i, s in
                        if i > 0 { Rectangle().fill(Color.rdlCizgi).frame(height: 1) }
                        SKIlerlemeSatiri(
                            ad: v.ad(s.dersId),
                            bilgi: nil,
                            durum: Self.durumMetni(s.durum),
                            durumRengi: Self.durumRengi(s.durum),
                            puan: s.karne?["puan"]?.sayi,
                            an: s.bitti
                        )
                    }
                }
            }
        }
    }

    /// Dersin ⓘ sayfası (`train.ders.p01` …; ders kimliği büyük harf). Kimlik
    /// çalışma anında kurulur: katalogda yoksa `SKBilgiDugmesi` çizmez.
    static func dersBilgisi(_ dersId: String) -> String { "train.ders." + dersId.lowercased() }

    /// Sefer hâlinin tek satırı — `sk.train.durum.*` (Server i18n aynası).
    static func durumMetni(_ d: SKTrainSeferDurumu) -> String {
        switch d {
        case .acik: return AppLocale.t("sk.train.durum.acik", value: "OPEN")
        case .bitti: return AppLocale.t("sk.train.durum.bitti", value: "DONE")
        case .iflas: return AppLocale.t("sk.train.durum.iflas", value: "BUST")
        case .void: return AppLocale.t("sk.train.durum.void", value: "VOID · NO DATA")
        case .suresiDoldu: return AppLocale.t(SKTrainDurumSozu.suresiDoldu, value: "—")
        case .bilinmeyen: return "—"
        }
    }

    static func durumRengi(_ d: SKTrainSeferDurumu) -> Color {
        switch d {
        case .acik: return .rdlVurgu
        case .bitti: return .rdlAmber
        case .iflas: return .rdlZarar
        case .void, .suresiDoldu, .bilinmeyen: return .rdlSoluk
        }
    }

    /// İki okuma: ilerleme + (kayıt varsa) ders kartları — yalnız ad için.
    /// Kartlar gelmezse satır dersin kodunu yazar; ilerleme yine çizilir.
    @MainActor
    static func getir() async throws -> SKTrainIlerlemeVerisi {
        let i = try await SKTrainServisi.ortak.ilerleme()
        guard !i.seferler.isEmpty || !i.dersler.isEmpty else { return .init(ilerleme: i, adlar: [:]) }
        let kartlar = (try? await SKTrainServisi.ortak.dersler()) ?? []
        let p12 = i.kayipAynasi == nil ? nil : try? await SKTrainServisi.ortak.ders("P12")
        return .init(ilerleme: i, adlar: Dictionary(kartlar.map { ($0.id, $0.baslik) }, uniquingKeysWith: { a, _ in a }),
                     p12Ucret: p12?.sabitler["FEE"]?.deger.sayi,
                     p12Hedef: p12?.sabitler["N"]?.deger.sayi.flatMap { $0.isFinite && $0 >= 0 && $0 <= 1_000 ? Int($0) : nil })
    }
}

/// `GET /ilerleme` + ders adları (`GET /dersler` kartlarından).
struct SKTrainIlerlemeVerisi {
    let ilerleme: SKTrainIlerlemeDTO
    let adlar: [String: String]
    /// I-P12b: P12 ayna kartının FEE oranı ve hedef tur sayısı (dersin sabitleri `FEE` · `N`, `GET /dersler/P12`) —
    /// yalnız `kayipAynasi` varken sorulur; gelmezse etiket «FEE · —», rozet yalnız `n` (sayı uydurulmaz).
    var p12Ucret: Double? = nil
    var p12Hedef: Int? = nil

    /// Dersin adı; kart yoksa dersin kodu (ad uydurulmaz).
    func ad(_ dersId: String) -> String { adlar[dersId] ?? dersId }
}

// MARK: - Satır

/// Ad (+ ⓘ) · tek satır durum · sağda karne puanı ve ne kadar önce.
private struct SKIlerlemeSatiri: View {
    let ad: String
    let bilgi: String?
    let durum: String
    let durumRengi: Color
    /// Sunucunun `karne.puan`ı; yoksa puan satırı çizilmez.
    let puan: Double?
    /// ISO an (son oynama / bitiş); yoksa çizilmez.
    let an: String?

    var body: some View {
        HStack(alignment: .center, spacing: normalizeWidth(8)) {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                HStack(spacing: normalizeWidth(6)) {
                    Text(ad)
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlMetin)
                        .skTekSatir()
                    if let bilgi { SKBilgiDugmesi(kimlik: bilgi) }
                }
                SKYuzeyDurumu(metin: durum, renk: durumRengi)
            }
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: normalizeHeight(4)) {
                if let puan {
                    Text("\(AppLocale.t("sk.train.etiket.karne", value: "SCORECARD")) · \(SKSayi.sayi(puan, hane: 0, dil: AppLocale.paraDili))")
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .foregroundStyle(Color.rdlAmber)
                        .skTekSatir()
                }
                if let t = SKPiyasaBicim.tarih(an) {
                    HStack(spacing: normalizeWidth(4)) {
                        Image(systemName: "clock").imageScale(.small)
                        Text(SKPiyasaBicim.once(Date().timeIntervalSince(t))).rdlYazi(.satirMetni).monospacedDigit()
                    }
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                }
            }
        }
        .padding(.vertical, normalizeHeight(8))
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Kişisel süre (P02)

/// P02 kişisel süre (tetikten girişe, KARAR 14) — `GET /ilerleme` ve
/// `GET /sinyaller` aynı ölçümü taşır, iki ekran aynı satırı çizer. Sayılar
/// sunucudan; 5 ölçümden önce `nil` → değer "—" (sayı uydurulmaz).
struct SKKisiselSureSatiri: View {
    let sure: SKTrainKisiselSureDTO?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                SKYuzeyEtiketi(metin: "SIGNAL-TO-ENTRY", dilAnahtari: "sk.train.etiket.kisiselSure", bilgi: "train.ders.p02")
                if let s = sure {
                    SKYuzeyDurumu(metin: AppLocale.t("sk.train.etiket.olcum", TrueScale.exact(s.olcum, dil: AppLocale.paraDili)))
                }
            }
            Spacer(minLength: 0)
            Text(verbatim: degerMetni)
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(sure == nil ? Color.rdlSoluk : .rdlMetin)
                .skTekSatir()
        }
        .accessibilityElement(children: .combine)
    }

    /// "AVG 41s · MEDIAN 38s" / "ORT. 41 sn · MEDYAN 38 sn"; ölçüm yoksa "—".
    private var degerMetni: String {
        guard let s = sure else { return "—" }
        let dil = AppLocale.paraDili
        return AppLocale.t("sk.train.etiket.ortalama", value: "AVG") + " " + SKGecenSure.kisa(s.ortalamaMs / 1000, dil: dil)
            + " · " + AppLocale.t("sk.train.etiket.medyan", value: "MEDIAN") + " " + SKGecenSure.kisa(s.medyanMs / 1000, dil: dil)
    }
}
