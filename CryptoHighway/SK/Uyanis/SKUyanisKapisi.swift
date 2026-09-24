//
//  SKUyanisKapisi.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (M1-C1)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Uyanışı KİM görür ve uyanış BİTİNCE ne yazılır. İki soru, tek dosya:
//  kapıyı açan koşul ile kapıyı kapatan kayıt ayrı yerlerde yaşarsa bir gün
//  ayrışırlar (`SKKabukKarti`nin "tek anahtar, üç hâl" gerekçesi).
//
//  ═══ KAPI (DURUM.md › M1-C › MİMARİ NOTU §2) ══════════════════════════════
//  `acik = yayinda && !bitti && !SKKabukKarti.yanitlandi && yeniOyuncu`
//    · `yeniOyuncu` Classic'in KENDİ işaretidir (`RootView` Onboarding
//      bitişinde `welcomeCarouselPending = true` yazar; mevcut kullanıcı o
//      yoldan geçmez). Burada yalnız OKUNUR.
//    · 1.3'ten gelen hesap → kapı kapalı → bugünkü tek seferlik kart.
//    · ⚠ Sınır (Reader'a): yeni cihazda ESKİ hesabıyla giren de uyanışı
//      görür — Classic karşılama turunun "cihaz-yeni" kuralının aynısı.
//
//  ⚠ AÇIK HÜKÜM (orkestra denetimi 2026-09-24, Reader'da): Server
//    `@83345d36` HESAP başına `SkOnboarding` kaydı kurdu (`GET /sk/onboarding`);
//    bu kapı CİHAZ işaretini okuyor. Denetçi önerisi: hesap başına karar,
//    cihaz işareti yalnız OFFLINE/bayrak kapalıyken yedek. Karar gelene kadar
//    kural YALNIZ `acik`ta yaşar — `sk_uyanis_kapisi_guard` U2/U3 bunu tutar,
//    U1 cihaz kaynağının (`RootView` yazımı) canlı olduğunu.
//
//  ═══ `yayinda` — BAYRAKLA KAPALI DOĞAR ════════════════════════════════════
//  Plan §0.1 madde 5: *"kararsız kalan şey bayrakla kapalı doğar."* Uyanış
//  bugün İSKELETTİR: strike, leaderboard, cüzdan ve arcade vuruşları henüz
//  yok, yani "Open the terminal" düğmesi de yok. Kapı doğal yoldan açılsaydı
//  yeni oyuncu çıkışsız bir sahnede kalırdı. `yayinda` son vuruş ("Open the
//  terminal") yazıldığı gün `true` olur; o güne kadar uyanışı yalnız
//  `-skBeat` (DEBUG) açar. Kapının geri kalan koşulları BUGÜNDEN yazılı ve
//  ölçülü — bayrak yalnız zamanı tutar, kuralı değil.
//
//  ═══ KAYIT ════════════════════════════════════════════════════════════════
//  `sk_uyanis` CİHAZ anahtarıdır (`HesapKapsami.cihazAnahtarlari`,
//  `sk_kabuk_karti` komşusu). Yarıda kalan uyanış kayıt YAZMAZ: sonraki
//  açılış baştan başlar (prototip: *"a reload starts the minute again"*).
//

import Foundation

@MainActor
enum SKUyanisKapisi {

    static let anahtar = "sk_uyanis"

    /// Son vuruş ("Open the terminal") yazılana kadar `false` (dosya başlığı).
    static let yayinda = false

    /// Uyanış bu cihazda bitirildi mi.
    static var bitti: Bool {
        UserDefaults.standard.bool(forKey: anahtar)
    }

    /// Classic'in yeni-kullanıcı işareti — YALNIZ OKUNUR.
    static var yeniOyuncu: Bool {
        let d = UserDefaults.standard
        return d.bool(forKey: "welcomeCarouselPending") && !d.bool(forKey: "welcomeCarouselShown")
    }

    /// `startMainFlow()`in TEK sorusu. Senkron: kök kurulmadan cevaplanır.
    static var acik: Bool {
        if SKUyanisProbu.baslangic != nil && !SKUyanisProbu.tuketildi { return true }
        return yayinda && !bitti && !SKKabukKarti.yanitlandi && yeniOyuncu
    }
}

// MARK: - Çıkış

@MainActor
enum SKUyanisKaydi {

    /// "Open the terminal" — uyanışın TEK çıkışı (not §3). Sıra önemlidir:
    /// kayıt → kart cevabı (kabuk SK) → Fun › Terminal → karşılama turu
    /// kapalı. Yeni oyuncuya Classic SORULMAZ (§0.3); kart hiç doğmaz.
    static func tamamla() {
        UserDefaults.standard.set(true, forKey: SKUyanisKapisi.anahtar)
        SKKabukKarti.yanitla(.sk)
        SKKabukDurumu.ortak.sec(.terminal, "fun")
        // Plan Ek B iOS-A: karşılama turu SK kohortunda tetiklenmez. Tur
        // kodda kalır (eksiltme yok); yalnız bu oyuncu için bekleyen iş söner.
        UserDefaults.standard.set(false, forKey: "welcomeCarouselPending")
        SKUyanisProbu.tuketildi = true
    }
}

// MARK: - `-skBeat <vuruş>` (yalnız DEBUG)

/// Kapıyı zorla açar ve akışı o vuruşta başlatır (prototipin `jumpToBeat`ı).
/// Vuruşun ihtiyacı gerçek kaynaktan gelir; yoksa dürüst OFFLINE. Sahte
/// oturum, sahte fiyat, kayıt oynatma YOK. Release'te argüman okunmaz.
enum SKUyanisProbu {
    /// Probe kapıyı süreç başına BİR KEZ açar: uyanış bitince
    /// `startMainFlow()` yeniden koşar ve kabuğa inmelidir, uyanışa değil.
    @MainActor static var tuketildi = false

    static let baslangic: SKVurus? = {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        guard let ix = a.firstIndex(of: "-skBeat"), ix + 1 < a.count else { return nil }
        return SKVurus(rawValue: a[ix + 1])
        #else
        return nil
        #endif
    }()
}
