//
//  SKBilgiDugmesi.swift
//  CryptoHighway · Satoshi's Keyboard · ⓘ tetiği (M1-B3)
//
//  ═══ TETİK TEK YERDEDİR (h.44, Reader 2026-09-22) ═════════════════════════
//  Hüküm KARARA bağlandı: *"ⓘ görünür kalır."* Ama karar bir gün dönebilir —
//  ⓘ'ler solabilir, uzun basmaya inebilir, yalnız bir ayar açıkken
//  görünebilir. O gün DEĞİŞECEK TEK YER burasıdır: `SKBilgiGorunurlugu`.
//  61 çipin ve gelecek yüzlerce kartın her biri bu düğmeyi çağırır; hiçbiri
//  kendi ⓘ'sini çizmez.
//
//  ⚠ KATALOGDA KARŞILIĞI OLMAYAN ⓘ ÇİZİLMEZ. Bir düğme çalışmıyorsa
//    çalışan bir düğmeyle aynı görünmemeli (M1-B2'nin kapalı çipleriyle
//    aynı doktrin). Sarkan ⓘ'yi ayrıca `sk_bilgi_kapsami_guard` ölçer:
//    ekranda duran her kimliğin katalogda sayfası olmak ZORUNDA.
//
//  ═══ AÇMA YOLU: `Environment`, `.sheet` DEĞİL ═════════════════════════════
//  Sebep `SKCekmece`nin başlığında yazılı ve aynısı: `.sheet` TabView
//  içindeki bir gövdeye REAKTİF modifier ekler — `root_purity_guard`ın
//  başlığındaki cihaz donması tam olarak o desendir ve simülatör onu
//  TOLERE EDER. Yani o kusur burada değil, Reader'ın telefonunda görünürdü.
//  Sayfa kökün `ZStack` kardeşidir; buradan yalnız bir kapanış çağrılır.
//

import SwiftUI

// MARK: - Canlı değer

/// ⓘ sayfasının "LIVE VALUES" bölümünü besleyen çift. Sayfayı AÇAN yer
/// doldurur, çünkü canlı olan şey ekranda duran şeydir.
///
/// ⚠ HİÇBİR DEĞER BURADA ÜRETİLMEZ. Boş dizi geçilirse bölüm ÇİZİLMEZ;
///   "veri yok" yerine uydurma bir sayı basmak bu deponun yasağı.
struct SKCanliDeger: Identifiable, Equatable {
    let etiket: String
    let deger: String
    var id: String { etiket + "\u{1F}" + deger }
}

// MARK: - Açma isteği

struct SKBilgiIstegi: Equatable {
    let kimlik: String
    let canli: [SKCanliDeger]
}

private struct SKBilgiAcKey: EnvironmentKey {
    static let defaultValue: (SKBilgiIstegi) -> Void = { _ in }
}

extension EnvironmentValues {
    var skBilgiAc: (SKBilgiIstegi) -> Void {
        get { self[SKBilgiAcKey.self] }
        set { self[SKBilgiAcKey.self] = newValue }
    }
}

// MARK: - Görünürlük (h.44'ün tek yeri)

enum SKBilgiGorunurlugu {
    /// h.44 · KARAR (2026-09-22): ⓘ görünür kalır.
    static let gorunur = true

    /// Bir kimlik ekranda ⓘ hak ediyor mu: karar açık VE sayfası var.
    static func cizilir(_ kimlik: String) -> Bool {
        gorunur && SKBilgiKatalog.sayfa(kimlik) != nil
    }
}

// MARK: - Düğme

/// ⓘ. Rol tablosu §0.3: *16 px daire · soluk çerçeve · vurgu renginde
/// 10 px · aralık 0 · %40 opaklık.* Çap `RDLOlcu.bilgiCapi`den, renk
/// `Color.rdlBilgi`den gelir — ikisi de temayla değişir.
struct SKBilgiDugmesi: View {
    let kimlik: String
    var canli: [SKCanliDeger] = []
    /// 44'lük dokunma alanının DİKEY kayması (pt); glif yerinden oynamaz.
    /// Yalnız iki ⓘ'nin alanı çakışınca (uyanış gold çipi ↔ fiyat satırı,
    /// orkestra denetimi 9). Sıfır = alan glifin ortasında (varsayılan).
    var dokunmaKaymasi: CGFloat = 0

    @Environment(\.skBilgiAc) private var ac
    /// Katalog arka planda çözülür (#49); hazır olana dek düğme çizilmez —
    /// ilk kare ana iş parçacığında 36 JSON beklemez.
    @ObservedObject private var katalog = SKBilgiKatalog.Durum.ortak

    var body: some View {
        if katalog.hazir, SKBilgiGorunurlugu.cizilir(kimlik) {
            Button {
                hapticFeedback(style: .light)
                ac(SKBilgiIstegi(kimlik: kimlik, canli: canli))
            } label: {
                // Rol tablosu §0.3 birebir (denetim #8): glif `.bilgi` rolü
                // (gövde ailesi, 400, 10, aralık 0, kasasız) + vurgu %40;
                // çerçeve SOLUK %40.
                Text(verbatim: "i")
                    .rdlYazi(.bilgi)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlBilgi)
                    .frame(width: RDLOlcu.bilgiCapi, height: RDLOlcu.bilgiCapi)
                    .overlay(Circle().stroke(Color.rdlBilgiCerceve, lineWidth: 1))
                    .modifier(SKSunumBilgiNabzi())   // M5 · I6-b: presenter ⓘ modu (kapalıyken aynen)
                    // ⚠ HEDEF ALANI GLİFTEN BÜYÜKTÜR. Glif 16, dokunulabilir
                    //   alan 44 (`hedef_alani_guard`ın kendi eşiği). Daire
                    //   büyümez; çevresindeki boşluk dokunulur olur.
                    .frame(width: normalize(44), height: normalize(44))
                    .contentShape(Rectangle().offset(y: dokunmaKaymasi))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(AppLocale.t("sk.bilgi.ac", value: "What is this?"))
            .accessibilityHint(SKBilgiKatalog.sayfa(kimlik)?.baslik ?? "")
        }
    }
}
