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
    /// Canlı bölümün başlığı; `nil` = «LIVE VALUES». I-P08c: P08 YENİ POZİSYON kutusu «IF YOU OPEN NOW»
    /// (pilot `sheetHTML` `o.preview`) — değerler hâlâ açan yerden, başlık yalnız ne olduklarını söyler.
    var canliBasligi: SKCanliBaslik? = nil
}

/// Katalog anahtarı + EN varsayılanı (`AppLocale.t(anahtar, value:)`).
struct SKCanliBaslik: Equatable {
    let anahtar: String
    let ingilizce: String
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
    var canliBasligi: SKCanliBaslik? = nil
    /// 44'lük dokunma alanının DİKEY kayması (pt); glif yerinden oynamaz.
    /// Yalnız iki ⓘ'nin alanı çakışınca (uyanış gold çipi ↔ fiyat satırı,
    /// orkestra denetimi 9). Sıfır = alan glifin ortasında (varsayılan).
    var dokunmaKaymasi: CGFloat = 0

    @Environment(\.skBilgiAc) private var ac
    /// Katalog arka planda çözülür (#49); hazır olana dek düğme çizilmez —
    /// ilk kare ana iş parçacığında 36 JSON beklemez.
    @ObservedObject private var katalog = SKBilgiKatalog.Durum.ortak

    /// Dokunulabilir alanın (44) glif çapından (16) HER KENARDA taşması.
    /// Hedef bir yerleşim çerçevesi DEĞİL, bir dokunma şeklidir (aşağıda).
    private var hedefTasmasi: CGFloat { (RDLOlcu.dokunmaTabani - RDLOlcu.bilgiCapi) / 2 }

    var body: some View {
        // ⚠ YERLEŞİM AYAĞI KATALOĞA BAĞLI DEĞİLDİR (2026-10-08, ölçüldü).
        //   Düğme katalog çözülene dek HİÇ çizilmiyor, çizilince 44'lük hedef
        //   çerçevesi satırı büyütüyordu: ray satırı ~22 pt zıplıyor, altındaki
        //   içerik kayıyordu (TR karesinde 10–25 sn sonra; hareket kanonu
        //   ihlali). Beş ekran bunu kendi başına `.frame(height: bilgiCapi)`
        //   kelepçesiyle örtmüştü — rol tek yerde yaşar, kelepçe burada.
        //   Ayak HER ZAMAN glif çapıdır: katalog gelmeden de, sayfa yokken de
        //   (kapsam nöbeti her ekrandaki kimliğin sayfası olduğunu ölçer; boş
        //   ayak yalnız o nöbetin kırmızısında görünür). Glif katalog hazır
        //   olunca İÇİNE doğar; 44'lük hedef yerleşime girmeden şekil olarak
        //   taşar (`hedefTasmasi`). Kayma: 0.
        ZStack {
            if katalog.hazir, SKBilgiGorunurlugu.cizilir(kimlik) {
                Button {
                    hapticFeedback(style: .light)
                    ac(SKBilgiIstegi(kimlik: kimlik, canli: canli, canliBasligi: canliBasligi))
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
                        // ⚠ HEDEF ALANI GLİFTEN BÜYÜKTÜR AMA YERLEŞİME GİRMEZ.
                        //   Glif 16, dokunulabilir şekil 44: daire büyümez,
                        //   satır büyümez; çevresindeki boşluk dokunulur olur.
                        //   Dar bir kapta (ray ScrollView'ı) taşan kısım kabın
                        //   sınırında kırpılır — ölçüldü, raporda.
                        .contentShape(Rectangle().inset(by: -hedefTasmasi).offset(y: dokunmaKaymasi))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(AppLocale.t("sk.bilgi.ac", value: "What is this?"))
                // I-P08c d1 Z2: aynı sayfayı açan iki ⓘ (P08 kutusu · pozisyon) canlı bölüm başlığıyla ayrışır.
                .accessibilityHint([SKBilgiKatalog.sayfa(kimlik)?.baslik, canliBasligi.map { AppLocale.t($0.anahtar, value: $0.ingilizce) }]
                    .compactMap { $0 }.joined(separator: " · "))
            }
        }
        .frame(width: RDLOlcu.bilgiCapi, height: RDLOlcu.bilgiCapi)
    }
}
