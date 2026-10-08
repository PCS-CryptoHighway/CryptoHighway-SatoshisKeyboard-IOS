//
//  BildirimKonuKaydi.swift
//  CryptoHighway
//
//  IOS-SIGNAL (2026-10-02) — bildirim tercihlerinde KONU KORUMASI ve
//  GERÇEKTEN TUTAN HİDRASYON KİLİDİ. Saf tip: SwiftUI yok, ağ yok; ekran
//  (`NotificationsSettingsView`) yazıp yazmayacağını YALNIZ buradan sorar.
//  `bildirim_konu_koruma_guard` bu dosyayı swiftc ile derleyip koşturur.
//

import Foundation

/// Ekranın çizdiği tercih hâli: ana anahtar + ekranda anahtarı olan konular.
struct BildirimEkranHali: Equatable {
    var push: Bool
    /// Anahtar: ekran konusunun sunucu kodu (BÜYÜK harf, yerelsiz).
    var konular: [String: Bool]
}

/// `POST /notifications/preferences` gövdesinin tercih kısmı.
struct BildirimKayitGovdesi: Equatable {
    let pushEnabled: Bool
    let allowedTopics: [String]
}

/// 🔴 NEDEN VAR — ölçüldü 2026-10-02 00:4x (simülatör + DB, `IOS-stats-sekil`).
///
/// Bildirim Ayarları'na DOKUNMADAN girmek yetiyordu: GET (sunucu varsayılanı
/// SIGNAL'li doğdu) → 1,24 sn sonra POST `allowedTopics` = ekrandaki beş
/// anahtardan açık olanlar → DB'de SIGNAL YOK → Server'ın kampanya süzgeci
/// (`allowedTopics has SIGNAL`) oyuncuyu düşürüyordu. İki kusur üst üsteydi:
///
///  ① KONU SÜZGECİ: kayıt listesi yalnız EKRANDAKİ konulardan kuruluyordu;
///     ekranda anahtarı olmayan konu (SIGNAL, ileride gelecek her konu) her
///     kayıtta sessizce siliniyordu.
///  ② KİLİT TUTMUYORDU: `togglesHydrated = true` toggle'larla AYNI `main.async`
///     bloğunda yazılıyordu; `.onChange` durum işlendikten SONRA koştuğu için
///     kilit çoktan açıktı → programatik doldurma autosave'i tetikliyordu.
///     `.onDisappear` ise hiç kilit taşımıyordu: GET düşerse ekrandan çıkmak
///     varsayılan `@State`leri (`pushEnabled:false, allowedTopics:[]`) yazardı.
///
/// ÇÖZÜM — iki kural, tek kapı (`kayitGovdesi`):
///  · Gönderilen liste = SUNUCUNUN listesi AYNEN (sıra + yazım) ± yalnız
///    oyuncunun ekranda DEĞİŞTİRDİĞİ konular. Ekranda olmayan konu
///    (SIGNAL, MARKETING'in rızasız hâli, bilinmeyen) olduğu gibi geri yazılır.
///  · Taban yalnız TAZE bir sunucu okumasıyla doğar. Taban yoksa (okuma
///    gelmedi, düştü, ya da yazma düştü ve yeniden okunmadı) hiçbir yazma yok.
///    Fark yoksa (açılış, programatik doldurma, aç-kapa) yazma yok.
///    Yani kilidin anlamı bir bayrağın SIRASINA değil, verinin kendisine bağlı.
struct BildirimKonuKaydi {
    /// Ekranda anahtarı olan konular, ekran sırasıyla. SIGNAL bilerek YOK:
    /// sunucu onu ana anahtar açıkken konu düzeyinde kapatılamaz sayar
    /// (`checkUserNotificationPreference`); ekrana satır ekleme kararı ayrı
    /// dilimdir (KARAR 37 zil dilimi). Burada yalnız KORUNUR.
    static let ekranKonulari = ["SYSTEM", "MARKETPLACE", "TRADE", "MARKETING", "SOCIAL"]

    /// Sunucunun son söylediği tercih.
    struct Taban: Equatable {
        let push: Bool
        let konular: [String]
    }

    /// nil = KİLİT KAPALI — hiçbir yol (onChange, debounce, onDisappear) yazamaz.
    private(set) var taban: Taban?

    var hidrasyonTamam: Bool { taban != nil }

    /// Sunucu listesinin ekrandaki karşılığı (önbellekten çizim de bunu kullanır).
    static func ekranHali(push: Bool, konular: [String]) -> BildirimEkranHali {
        let acik = Set(konular.map { $0.buyukHarf(.kod) })
        var harita: [String: Bool] = [:]
        for kod in ekranKonulari { harita[kod] = acik.contains(kod) }
        return BildirimEkranHali(push: push, konular: harita)
    }

    /// TAZE sunucu okuması geldi → kilit açılır; ekranın çizeceği hâl döner.
    mutating func sunucuOkundu(push: Bool, konular: [String]) -> BildirimEkranHali {
        taban = Taban(push: push, konular: konular)
        return Self.ekranHali(push: push, konular: konular)
    }

    /// Okuma ya da yazma düştü → kilit kapanır; taze okuma gelene dek yazma yok.
    mutating func kilitle() {
        taban = nil
    }

    /// onChange (debounce) ve onDisappear'ın TEK kapısı. nil = yazma YOK.
    func kayitGovdesi(ekran: BildirimEkranHali) -> BildirimKayitGovdesi? {
        guard let taban else { return nil }
        let once = Self.ekranHali(push: taban.push, konular: taban.konular)

        var konular = taban.konular
        var degisti = ekran.push != taban.push
        for kod in Self.ekranKonulari {
            guard let simdi = ekran.konular[kod], simdi != once.konular[kod] else { continue }
            degisti = true
            if simdi {
                konular.append(kod)
            } else {
                konular.removeAll { $0.buyukHarf(.kod) == kod }
            }
        }
        guard degisti else { return nil }
        return BildirimKayitGovdesi(pushEnabled: ekran.push, allowedTopics: konular)
    }

    /// POST yola çıktı → taban gönderilen hâl olur: debounce ile onDisappear
    /// aynı farkı ikinci kez yazmaz. Yazma düşerse ekran `kilitle()` + taze
    /// okuma yapar; sunucu gerçeği geri gelir.
    mutating func gonderildi(_ govde: BildirimKayitGovdesi) {
        guard taban != nil else { return }
        taban = Taban(push: govde.pushEnabled, konular: govde.allowedTopics)
    }
}
