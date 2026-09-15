//
//  RDLMotion.swift
//  CryptoHighway
//
//  RDL'nin TEK hareket sözlüğü (Chrome Dalga 0, 2026-08-08).
//
//  Bu dosya yeni sayı İCAT ETMEZ — repoda zaten yaşayan süre kümelerini
//  İSİMLENDİRİR. Kaynaklar token başına yazılı; bir call-site'ı buraya
//  bağlamak çoğu yerde görsel-farksız yeniden-adlandırmadır. Aykırı kalan
//  süreler (0.25/0.3/0.4) en yakın token'a çekilir.
//
//  İKİ CÜMLELİK YASA (RDL sözleşmesi):
//  1. KALICILIK İLE SÜRE TERSTİR — bir öğe ekranda ne kadar kalıcıysa
//     hareketi o kadar kısadır. Chrome (nav / tab / header) `.state` ve
//     `.reveal` dışına ÇIKMAZ.
//  2. Bir ekran girişinde `.ceremony` sınıfı animasyon EN FAZLA BİR tanedir.
//
//  Dış dayanaklar: Apple HIG hareket bandı 100–500 ms + "sık tekrarlanan
//  etkileşime hareket EKLEME"; Material 3 süre token kümeleri (short4=200,
//  medium2=300, long2=500); sakin idle nefesi ≈ 15/dk → 4.0 s periyot.
//
import SwiftUI
import UIKit

enum RDLMotion {
    // ── SÜRE HARFLERİ ────────────────────────────────────────────────────
    // 🔴 2026-09-14 — SÜRE artık İKİ YERDE yaşamıyor.
    //    Animasyonlar aşağıda bu sabitlerden TÜRETİLİR. Hiçbir sayı
    //    değişmedi; değişen tek şey, bir sürenin ADININ olması. Bir töreni
    //    vuruşlara bölebilmek için süreye İSİMLE erişmek gerekir ve o ad
    //    `.easeOut(duration: 0.08)`ın içinden okunamaz.
    //    Ölçüm (indeks:21.195): oyunda 46 ayrı süre + 69 ayrı gecikme vardı;
    //    aynı sayının iki yazımı yan yana yaşıyordu (0.3 ve 0.30 · 0.4 ve
    //    0.40 · 0.8 ve 0.80) — kimsenin SEÇMEDİĞİNİN kanıtı.
    static let tapInSuresi: Double = 0.08
    static let stateSuresi: Double = 0.14
    static let revealSuresi: Double = 0.22
    static let arriveSuresi: Double = 0.45
    static let ceremonySuresi: Double = 0.90
    /// 🔴 KANONUN EKSİK SESİ (2026-09-15 · hüküm 21.238)
    ///
    /// Ölçüm: oyunun EN ÇOK kullandığı iki ham süre 0.3 (46 kez) ve 0.35
    /// (29 kez) — ikisi de kanonda YOKTU. Sebep yazılınca ortaya çıktı:
    /// bu tempo kanonda ZATEN VAR (`panel` = spring 0.34) ama YALNIZ YAY
    /// olarak. Yumuşama eğrisi isteyen bir yüzey onu kullanamıyor ve ham
    /// sayı yazıyordu. Kanon eksik olduğu için ihlal ediliyordu.
    ///
    /// ⚠ YENİ TEMPO İCAT EDİLMEDİ: `panel`in süresi (0.34) aynen alındı;
    ///   eklenen şey bir SES, bir SÜRE değil.
    static let settleSuresi: Double = 0.34

    // ── Basılı-bırak ──────────────────────────────────────────────────────
    /// Parmak İNERKEN. Kaynak: LFAPressStyle.swift (AYNEN — oyunun en çok
    /// dokunulan yüzeyinin kanıtlanmış hissi).
    static let tapIn: Animation = .easeOut(duration: tapInSuresi)
    /// Parmak KALKARKEN. Kaynak: LFAPressStyle.swift spring(0.22, 0.7).
    static let tapOut: Animation = .spring(response: 0.22, dampingFraction: 0.7)

    // ── Durum değişimi ───────────────────────────────────────────────────
    /// Renk/opaklık/ikon durumu, chevron dönüşü. HIG: sık etkileşime uzun
    /// hareket eklenmez — cevap veren his 140 ms'te doğar.
    static let state: Animation = .easeInOut(duration: stateSuresi)

    /// Akordiyon gövdesi, rozet varışı, satır belirişi. M3 short4 (200ms)
    /// komşuluğu + mevcut PulseMark varışının (0.25) hizalanmış hâli.
    static let reveal: Animation = .easeOut(duration: revealSuresi)

    /// Çekmece / panel giriş-çıkışı. Mevcut 0.4/0.8 spring'in aşımsız hâli —
    /// tam boy panelde aşım 120 Hz'de "gecikme" gibi okunur.
    static let panel: Animation = .spring(response: 0.34, dampingFraction: 0.86)

    /// `panel` temposunun YUMUŞAMA sesi — bir değerin/perdenin yerine
    /// oturması (fiyat değişimi · sayfa belirmesi · sütun varışı · tören
    /// geçişi). Yay değil eğri isteyen yüzeyler buraya bağlanır.
    static let settle: Animation = .easeOut(duration: settleSuresi)

    /// Sigil çizimi, başlık oturması. Kaynak: PageTitleView 0.45 (AYNEN).
    static let arrive: Animation = .easeOut(duration: arriveSuresi)

    /// Hero bloom, seremonik tek an. Kaynak: OrderHubView/SideMenuView 0.9
    /// sınıfı. Ekran girişi başına EN FAZLA BİR (yasa 2).
    static let ceremony: Animation = .easeOut(duration: ceremonySuresi)

    // ── TÖREN VURUŞLARI — tek atış, ÜÇ vuruş ─────────────────────────────
    // 🔴 2026-09-14 (indeks:21.195) — oyunda 0 adet çok-vuruşlu tören vardı.
    //    Her hareket TEK bir A→B geçişiydi; "ikinci vuruş" istendiğinde 48
    //    yerde `asyncAfter` ile ELLE kuruluyordu — yani ritim kodun içinde
    //    değil, ZAMANLAYICININ içinde yaşıyordu ve iki vuruş birbirini
    //    tanımıyordu (hızlı tekrar dokunuşta ilki ikincisini söndürüyordu;
    //    PrimaryCTAStyle bu kusuru kendi başına `hideWorkItem` ile yamamıştı).
    //
    //    Bir törenin üç vuruşu vardır ve üçü de ZATEN VAR OLAN harflerden
    //    kurulur — yeni süre İCAT EDİLMEZ:
    //        ① ÇARPMA  0.08  (tapIn)   — sert giriş, olayın kendisi
    //        ② TUTUŞ   0.22  (reveal)  — tepede tutma, gözün yakalaması
    //        ③ OTURUŞ  0.14  (state)   — sakinleşme, olayın bitmesi
    //    Toplam 0.44 ≈ `arrive` (0.45): tören UZUN değil, TEK jesttir.
    static let vurusCarpma: Double = tapInSuresi
    static let vurusTutus: Double = revealSuresi
    static let vurusOturus: Double = stateSuresi
    static let vurusToplam: Double = vurusCarpma + vurusTutus + vurusOturus

    // ── Kademeli varış ───────────────────────────────────────────────────
    /// Kademe adımı. Tavanla birlikte: 0.035 × 6 = 210 ms — cascade, panelin
    /// kendi kaymasının (0.34 s) İÇİNDE biter; iki animasyon değil TEK jest.
    static let stagger: Double = 0.035
    static let staggerCap: Int = 6

    /// Kademe gecikmesi — tavanlı. index 6+ aynı anda gelir.
    static func staggerDelay(_ index: Int) -> Double {
        Double(min(index, staggerCap)) * stagger
    }

    // ── Ambient ──────────────────────────────────────────────────────────
    /// Sakin nefes periyodu (s). Idle kanonu ≈ 15 nefes/dk.
    static let breathPeriod: Double = 4.0

    // ── TEK Reduce Motion kapısı ─────────────────────────────────────────
    /// Kullanıcı Reduce Motion açtıysa YOL ALAN (travel) animasyonlar kısa
    /// çapraz-geçişe iner; travel=false (yalnız opaklık/renk) animasyonlar
    /// aynen kalır — HIG'in ayrımı budur. Repo genelinde Reduce Motion
    /// yalnız 2 dosyada denetleniyordu; yeni hareketler BU kapıdan geçer.
    /// `withAnimation` + 120 Hz talebi — hareketin AKICI görünmesi için
    /// ikisi birden gerekir.
    ///
    /// Ölçüm (2026-08-24): bu depoda 558 SwiftUI animasyonu var ve hiçbiri
    /// yüksek kare hızı istemiyordu. `withAnimation` tek başına animasyonun
    /// SÜRESİNİ söyler, KAÇ KAREDE çizileceğini değil — iPhone'da o ikincisi
    /// açıkça istenmezse sistem düşük hızda kalmayı seçer.
    ///
    /// Kullanım: `RDLMotion.akici(.panel) { showSidebar = true }`
    @MainActor
    @discardableResult
    static func akici<R>(_ animation: Animation?, _ govde: () -> R) -> R {
        // 🔴 OYUNCU HAREKETİ KAPATTIYSA POMPA DA İSTENMEZ (2026-09-14).
        //    Kapalı hareket için 120 Hz istemek, kimsenin görmeyeceği kareler
        //    için pil yakmaktır. Kapı ANİMASYONDAN ÖNCE gelir.
        guard EffectsSettings.motionOn else { return withAnimation(nil, govde) }
        FrameRatePump.iste(0.45)
        return withAnimation(honest(animation), govde)
    }

    /// TEK KAPI — üç sorunun sırası ÖNEMLİ:
    ///   ① oyuncunun kendi düğmesi (`fx.motion`) → kapalıysa hareket YOK
    ///   ② sistem "Hareketi Azalt" + yol alan hareket → kısa çapraz geçiş
    ///   ③ aksi hâlde istenen hareket
    ///
    /// ⚠ ① ÖNCE gelir çünkü oyuncunun AÇIK tercihi, sistemin genel ayarından
    ///   daha spesifiktir. `nil` döndürmek "anında" demektir — bilgi kaybı
    ///   YOKTUR, yalnız geçiş yoktur.
    static func honest(_ animation: Animation?, travel: Bool = true) -> Animation? {
        guard EffectsSettings.motionOn else { return nil }
        guard travel, UIAccessibility.isReduceMotionEnabled else { return animation }
        return .easeInOut(duration: 0.12)
    }
}
