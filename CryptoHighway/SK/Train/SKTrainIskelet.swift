//
//  SKTrainIskelet.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kök iskeleti + yoklama (TI-0)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Beş Train kökü (TRAIN · LESSONS · oynatıcı · PATHS/MASTERCLASS · PROGRESS)
//  bugün bu iskeletle doğar: başlık, ⓘ ve TEK SATIR gerçek durum. Hâl
//  `SKM3KokDurumu`dur (aynı beş hâl, aynı katalog `sk.m3.durum.*`); kart
//  `SKYuzeyKarti` + `SKYuzeyDurumu` — `SKM3KokIskeleti` ile aynı görünüm.
//
//  ═══ NEDEN `SKM3KokIskeleti` DEĞİL ════════════════════════════════════════
//  O iskeletin her çağıranı `SKM3KokYoklamasi(.<uç>)` kurmak zorunda
//  (`sk_kok_durum_guard` D2/D3) ve uç tablosu ham yol dizesi taşır. Train'in
//  uçları `/sk/train` dizesinin TEK evinden (`SKTrainServisi`, `sk_train_guard`
//  T6) çağrılır; bu yüzden yoklama burada, servisin tipli çağrısıyla. Sınıf
//  kuralları aynı: `.soruluyor` doğar · istek atılamazsa `.offline` · kodsuz
//  404 `.kapali` · 200 boş `.bos` · kayıt var `.acik` · çözülemeyen 200
//  "sunucu cevap verdi" = `.acik`.
//
//  ⚠ Kökü dolduran dilim (TI-1 · TI-2 · TI-4) `SKTrainKokIskeleti(` çağrısını
//    kendi ekranıyla değiştirir; `sk_train_guard` R4 tablosu yalnız küçülür.
//  MÜHÜR 2026-10-08 — `SKTrainKokIskeleti`nin bugün çağıranı yok: beş kök
//    TI-K'de doldu (R4 kök tablosu boş). Silinmez: yeni bir Train kökü doğunca
//    (ör. P02 sinyal kutusu) ilk hâli yine bu iskelettir; `SKTrainYoklamasi`
//    ve `SKM3KokDurumu(trainHatasi:)` köklerin ortak sınıflamasıdır, canlı.
//  ⚠ KİLOMETRE TAŞI OYUNCUYA ÇİZİLMEZ (`sk_insaatci_notu_guard`).
//

import SwiftUI

/// Bir Train kökünün gerçek durumu — açılışta bir kez sorulur, döngü yok.
@MainActor
@Observable
final class SKTrainYoklamasi {
    private(set) var durum: SKM3KokDurumu = .soruluyor
    /// Servisin tipli çağrısı; dönen değer "kayıt var mı".
    @ObservationIgnored private let kayitVar: @MainActor () async throws -> Bool

    init(_ kayitVar: @escaping @MainActor () async throws -> Bool) {
        self.kayitVar = kayitVar
    }

    func yokla() async {
        guard SKTrainServisi.istenebilir else { durum = SKM3Istemci.oturumsuz ? .hesap : .offline; return }
        let s = await sonuc()
        // X133: görevi iptal edilen yoklama bir şey öğrenmedi — hâle dokunmaz (görünüm dönünce `.task` yeniden sorar).
        if Task.isCancelled { return }
        durum = s
    }

    /// Hata yutulmaz: her düşüş tipli bir hâle iner (`yutan_dusus_guard` ④).
    private func sonuc() async -> SKM3KokDurumu {
        do { return try await kayitVar() ? .acik : .bos }
        catch { return .init(trainHatasi: error) }
    }
}

extension SKM3KokDurumu {
    /// Saf sınıflama (sınanabilir): kodsuz 404 → kapalı · 401/409/403 hesap
    /// kodu → hesap (Blok 210) · kayıt yok → boş · çözülemeyen 200 → açık
    /// (sunucu cevap verdi) · iptal edilen istek (`istemde`) → hâlâ soruluyor · gerisi OFFLINE (yalnız gerçek ağ).
    init(trainHatasi e: Error) {
        if let api = e as? APIError, case .decoding = api { self = .acik; return }
        switch SKTrainHatasi.sinifla(e) {
        case .modulKapali: self = .kapali
        case .hesapGerekli: self = .hesap
        case .bulunamadi, .hazirDegil: self = .bos
        // Sunucu cevap verdi, isteği kabul etmedi (tanınmayan 4xx): OFFLINE yalan (KARAR 97) — kök satırı
        // `sk.m3.durum.istekReddi` (4xx-satiri-3, Onay 212).
        case .istekReddi: self = .istekReddi
        // 429: sunucu sınırladı, istek işlenmedi — ayrı hâl, satırı kapılı (`SKM3KokDurumu.sinirli`).
        case .sinirli: self = .sinirli
        // X133 (566 izi): istek bu cihazda durduruldu — sunucu ölçülmedi, cevap gelmedi: kök hâlâ soruyor. OFFLINE
        // yalan olur; görünüm yeniden göründüğünde `.task` yeniden sorar (çağıranlar iptalde hâle hiç dokunmaz).
        case .istemde: self = .soruluyor
        default: self = .offline
        }
    }
}

/// Train kökünün iskeleti. Kaydırma bağlamı ÇAĞIRANDADIR (`ScrollView { … }`,
/// `kaydirma_baglami_guard` itilen hedefi kendi dosyasında ölçer).
struct SKTrainKokIskeleti: View {
    /// Çipin kendi anahtarı (`sk.cip.*`) — ikinci ad doğmaz.
    let dilAnahtari: String
    let baslik: String
    /// ⓘ sayfası (`train.*`, ev Server); `nil` = Server'da sayfası yok.
    let bilgi: String?
    let durum: SKM3KokDurumu
    /// Dünya içinde (ray/kök) başlığı SK chrome'u taşır; itilince ekran yazar.
    @Environment(\.skKabukIcinde) private var kabukIcinde

    var body: some View {
        if kabukIcinde {
            icerik
        } else {
            icerik.pageTitle(AppLocale.t(dilAnahtari, value: baslik))
        }
    }

    private var icerik: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            SKYuzeyKarti(baslik: baslik, dilAnahtari: dilAnahtari, bilgi: bilgi) {
                SKYuzeyDurumu(metin: durum.metin)
            }
        }
        .padding(normalize(12))
        .padding(.bottom, AltSeritAcikligi.pay)
    }
}
