//
//  CountdownCadence.swift
//  CryptoHighway
//
//  GERİ SAYIM KADANSI — tek kaynak. (envanter PK-teknik-21, 2026-08-22)
//
//  ═══ KUSUR NEYDİ ═════════════════════════════════════════════════════════
//  Sekiz yüzey `TimelineView(.periodic(from: .now, by: 1))` kuruyordu:
//  DailyChallengeActivityCard · FounderCountdownLabel · RailOfferCountdownLabel
//  · TimeWindowLabel · DailyReturnSceneHost · FounderPeakCardHost ·
//  StreakHubView · DailyChallengeView. Kadans SABİTTİ — kalan süreye BAKMIYOR.
//
//  NASIL GÖRÜNÜYORDU: reset 20 saat uzaktayken de saniyede bir uyanılıyordu.
//  O tikin ürettiği fark yok: "19:23:45" → "19:23:44". Ekran açık kaldığı her
//  saatte 3.600 gereksiz render; sekiz yüzeyde ve iç içe gösterimlerde katlanır.
//  Kayıp SESSİZDİR — hiçbir yerde kırmızı yanmaz, yalnız pil erir.
//  (feedback-performance-budget: 120Hz'de her uyanma bütçeden yer.)
//
//  ═══ NEDEN BU ÇÖZÜM ══════════════════════════════════════════════════════
//  `by:` argümanı TEK SEFER, view kurulurken okunur. Oraya dinamik bir sayı
//  yazmak kadansı DONDURUR: 20 saat uzakta kurulan sayaç son 5 dakikaya
//  girdiğinde de dakikada bir tiklardı — geri sayımın son saniyeleri ATLARDI.
//  Bu yüzden çözüm bir sayı değil bir TAKVİM: `CountdownSchedule` her tikte
//  bir sonraki adımı kalan süreden YENİDEN hesaplar. Uzakken seyrek, yaklaşınca
//  sıklaşır; tek bir abonelik içinde kendiliğinden.
//
//  ═══ NE DEĞİŞMEZ ═════════════════════════════════════════════════════════
//  Yalnız TİK KADANSI. Animasyon eğrisi, spring, ölçek, ses, tören zamanlaması
//  ve gösterilen METNİN kendisi (her tik yine `context.date`ten türetilir)
//  AYNEN kalır. `onExpire` / `remaining <= 0` dalları da aynen: sıfıra son 5
//  dakika 1sn kadansıyla inilir, bitiş en fazla 1 saniyede fark edilir.
//
//  ═══ GECİKME SINIRI (bilerek kabul edilen) ═══════════════════════════════
//  Metin tik anında DOĞRUdur, tikler arasında en fazla bir kadans kadar eskir:
//  >1sa'te ≤60sn, 5dk–1sa'te ≤10sn, son 5dk'da 0. Yani hata yalnız kararın
//  DEĞİŞMEDİĞİ ufuklarda var; oyuncunun "yetişir miyim" dediği pencerede
//  (son 5 dakika) sayaç saniye saniye tamdır. Eşikler ATLANMAZ: adım bir
//  sonraki eşiğe kırpılır, böylece 1sa/5dk geçişleri (ve onlara bağlı
//  "son saat" vurgusu — DayClock.isFinalHour) TAM zamanında olur.
//
//  ═══ X341 (TF 2017 söz doğrulaması, 2026-11-16) — ÇÖZÜNÜRLÜK ═══════════════
//  Yukarıdaki "tikin ürettiği fark yok" öncülü SAAT:DAKİKA:SANİYE basan
//  yüzeyde yanlıştı: Günlük Operasyon «SONRAKİ ROTASYON 09:22:10» 14 sn arayla
//  iki karede aynıydı (kare `soz/tr/s26` · `s27`) — saniye hanesi 60 sn donup
//  sonra 60 atlıyordu (swiftc ölçümü: 9 sa kala tik aralığı 60, 60, 60, 60).
//  Kadans artık metnin ÇÖZÜNÜRLÜĞÜNÜ aşamaz: `cozunurluk` = metnin en ince
//  birimi (saniye basan sayaç 1 sn — varsayılan; yalnız dakika çözünürlüklü
//  metin, ör. `TimeWindow.Format.ledger` «2 sa 11 dk», 60 sn ile seyrek kalır).
//  Tablo (60/10/1, 3600/300) ve eşik kırpması aynen; düşük frekans kipi aynen.
//

import SwiftUI

enum CountdownCadence {
    // Eşikler (sn) — kalan süre bunlardan BÜYÜKSE kadans kabalaşır.
    static let coarseThreshold: TimeInterval = 3600
    static let mediumThreshold: TimeInterval = 300

    // Kadanslar (sn).
    static let coarse: TimeInterval = 60
    static let medium: TimeInterval = 10
    static let fine: TimeInterval = 1

    /// SAF kadans: kalan süreye düşen tik aralığı. Yalnız sayı döner —
    /// hiçbir animasyon/ses parametresine dokunmaz.
    static func interval(remaining: TimeInterval) -> TimeInterval {
        if remaining > coarseThreshold { return coarse }
        if remaining > mediumThreshold { return medium }
        return fine
    }

    /// Bir sonraki tike kalan süre — `interval` üstüne İKİ dürüstlük kuralı:
    ///
    /// 1. `nil` (kalan BİLİNMİYOR: veri henüz gelmedi / ISO çözülemedi) →
    ///    saniyelik. Bilinmeyeni "bol zaman var" saymak, veri düştüğü anda
    ///    ekranı bir dakika SYNCING'te dondururdu; bilinmeyen ACELEDİR.
    /// 2. Eşik ATLANMAZ: adım, bir sonraki eşiğe kalan süreden büyük olamaz.
    ///    Yoksa 3.660sn'de atılan 60sn'lik adım 3.600 eşiğini 60sn geç görür
    ///    ve "son saat" vurgusu geç yanar.
    ///
    /// Süre dolduysa (<= 0) metin artık DEĞİŞEMEZ; saniyelik uyanmaya devam
    /// etmek saf israftır — kaba kadansa düşülür (bitişi zaten sıfıra inen
    /// 1sn'lik adım yakaladı, `onExpire` çoktan ateşlendi).
    ///
    /// 3. (X341) Adım metnin çözünürlüğünü aşmaz: `cozunurluk` metnin en ince
    ///    birimi (saniye basan sayaç 1 sn). Saniye hanesi hiçbir zaman donmaz.
    static func step(remaining: TimeInterval?, cozunurluk: TimeInterval = fine) -> TimeInterval {
        guard let remaining else { return fine }
        guard remaining > 0 else { return coarse }
        let base = interval(remaining: remaining)
        let adim: TimeInterval
        if remaining > coarseThreshold {
            adim = min(base, max(fine, remaining - coarseThreshold))
        } else if remaining > mediumThreshold {
            adim = min(base, max(fine, remaining - mediumThreshold))
        } else {
            adim = base
        }
        return min(adim, max(fine, cozunurluk))
    }
}

/// Kalan süreye göre SIKLAŞAN TimelineView takvimi.
///
/// Neden closure değil DEĞER (Date?) taşıyor: kalan süre kaynaklarının hepsi
/// `@MainActor` ViewModel'lerde (FounderOfferViewModel.remainingSeconds,
/// DailyReturnViewModel.secondsUntilNextClaim, …). `entries(from:mode:)` ise
/// izole DEĞİLDİR — oradan bir @MainActor closure'ı çağırmak izolasyon ihlali
/// olurdu. Bitiş anı view gövdesinde (MainActor) BİR KEZ okunur, takvime
/// düz bir `Date` olarak girer; gösterilen metin yine her tikte kendi
/// kaynağından türetilir, yani takvim metnin doğruluğunu ELLEMEZ.
struct CountdownSchedule: TimelineSchedule {
    /// Pencerenin bitişi — CİHAZ saati ekseninde (server offset'i çağıran uygular).
    /// `nil` = kalan bilinmiyor → saniyelik (bkz. `CountdownCadence.step`).
    let deadline: Date?
    /// Metnin en ince birimi (sn) — kadans bunu aşmaz (X341). Saniye basan
    /// sayaç 1 (varsayılan); yalnız dakika çözünürlüklü metin 60 verir.
    var cozunurluk: TimeInterval = CountdownCadence.fine

    func entries(from startDate: Date, mode: TimelineScheduleMode) -> AnyIterator<Date> {
        let deadline = self.deadline
        let cozunurluk = self.cozunurluk
        var next = startDate
        var ilkMi = true
        return AnyIterator {
            if ilkMi {
                ilkMi = false
                return next
            }
            var adim = CountdownCadence.step(remaining: deadline.map { $0.timeIntervalSince(next) }, cozunurluk: cozunurluk)
            // Always-On / düşük frekans modunda sistem zaten seyrek çizer;
            // saniyelik istemek orada anlamsız (Apple sözleşmesi).
            if case .lowFrequency = mode {
                adim = max(adim, CountdownCadence.coarse)
            }
            next = next.addingTimeInterval(adim)
            return next
        }
    }
}

extension TimelineSchedule where Self == CountdownSchedule {
    /// Bitiş anı elde varken (ISO çözülmüş reset saati gibi).
    static func countdown(deadline: Date?, cozunurluk: TimeInterval = CountdownCadence.fine) -> CountdownSchedule {
        CountdownSchedule(deadline: deadline, cozunurluk: cozunurluk)
    }

    /// Elde yalnız "kalan saniye" varken (VM'lerin `remainingSeconds` deseni).
    /// `asOf` ölçümün alındığı an — bitişe çevirmek için.
    static func countdown(secondsLeft: TimeInterval?, asOf: Date = Date(),
                          cozunurluk: TimeInterval = CountdownCadence.fine) -> CountdownSchedule {
        CountdownSchedule(deadline: secondsLeft.map { asOf.addingTimeInterval($0) }, cozunurluk: cozunurluk)
    }
}
