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
//  ═══ X341 (TF 2017 söz doğrulaması, 2026-11-16) — METNİN ÇÖZÜNÜRLÜĞÜ ═══════
//  Yukarıdaki "tikin ürettiği fark yok" öncülü SANİYE basan metinde yanlıştı:
//  Günlük Operasyon «SONRAKİ ROTASYON 09:22:10» 14 sn arayla iki karede aynıydı
//  (kare `soz/tr/s26` · `s27`) — saniye hanesi 60 sn donup 60 atlıyordu.
//  Kusurun kökü kadans değil METİN: metin kadanstan İNCE çözünürlük basıyordu.
//  Tablo (60 / 10 / 1 · 3600 / 300) AYNEN kalır (GEREK-1947: reset uzaktayken
//  koşulsuz 1 Hz yok). Değişen iki şey:
//   • METİN kadansın çözünürlüğünü basar: saniye hanesi yalnız takvim saniyelikken
//     (`saniyeBasilir`, kalan ≤ 5 dk) görünür; öncesinde metin dakika
//     çözünürlüklüdür (`TimeWindow.sayac` → uygulamanın uzak pencere biçimi
//     `TimeWindow.ledger` «9 sa 22 dk»). Ekranda basılan hiçbir hane donmaz.
//   • HİZA: kaba / orta kadansta tik, metnin DEĞİŞTİĞİ ana oturur (kalan sürenin
//     kadans katının 1 sn ötesi). Böylece dakika hanesi kendi dakikasında döner
//     ve aynı ana sayan iki yüzey aynı dakikayı gösterir. İlk adım kısalır,
//     sonrakiler tablodaki kadansın kendisidir — uyanma sayısı artmaz.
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

    /// HİZA payı (sn): kaba / orta kadansta tik, kalan sürenin kadans katından bu
    /// kadar SONRAYA oturur — kalanı tam saniyeye kırpan çağıran da (ör.
    /// `TimeWindowLabel`) o tikte yeni dakikayı okur.
    static let hiza: TimeInterval = 1

    /// METNİN ÇÖZÜNÜRLÜĞÜ (X341): saniye hanesi yalnız takvim saniyelikken basılır.
    /// Kalan süre orta / kaba kadanstayken (> 5 dk) metin dakika çözünürlüklüdür —
    /// 10 ya da 60 sn'de bir tazelenen ekranda saniye hanesi donmuş görünürdü.
    static func saniyeBasilir(kalan: TimeInterval) -> Bool {
        interval(remaining: kalan) <= fine
    }

    /// Bir sonraki tike kalan süre — `interval` üstüne ÜÇ dürüstlük kuralı:
    ///
    /// 1. `nil` → saniyelik adım; bunu yalnız bilerek saniyelik bitişsiz takvim
    ///    (`CountdownSchedule(deadline: nil, saniyelik: true)`: geçen süre) okur.
    ///    Bitişi BİLİNMEYEN geri sayım takvimi tek kare çizer (X347b; «—» için
    ///    1 Hz yok) ve bilinmeyen → bilinen geçişinde `SKSayacTakvimi` kimlik
    ///    değiştirip yeniden kurulur: veri gelince SYNCING'te donma yok.
    /// 2. Eşik ATLANMAZ: adım, bir sonraki eşiğe kalan süreden büyük olamaz.
    ///    Yoksa 3.660sn'de atılan 60sn'lik adım 3.600 eşiğini 60sn geç görür
    ///    ve "son saat" vurgusu geç yanar.
    /// 3. HİZA (X341): kaba / orta kadansta adım, kalan süreyi kadansın katının
    ///    `hiza` sn ötesine oturtur (9 sa 22 dk 10 sn kala ilk adım 11 sn, sonra
    ///    60, 60 …): dakika metni kendi dakikasında döner. Adım tablodaki kadansı
    ///    AŞMAZ; yalnız ilk adım kısalır.
    ///
    /// Süre dolduysa (<= 0) metin artık DEĞİŞEMEZ; saniyelik uyanmaya devam
    /// etmek saf israftır — kaba kadansa düşülür (bitişi zaten sıfıra inen
    /// 1sn'lik adım yakaladı, `onExpire` çoktan ateşlendi).
    static func step(remaining: TimeInterval?) -> TimeInterval {
        guard let remaining else { return fine }
        guard remaining > 0 else { return coarse }
        let base = interval(remaining: remaining)
        guard base > fine else { return base }
        var adim = remaining.truncatingRemainder(dividingBy: base) + hiza
        if adim > base { adim -= base }
        let esik = remaining > coarseThreshold ? coarseThreshold : mediumThreshold
        return max(fine, min(adim, remaining - esik))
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
    /// `nil` = kalan bilinmiyor → takvim TEK KARE çizer, uyanmaz (X347b): bitişi bilinmeyen geri sayım yalnız «—»
    /// basar; onu saniyede bir yeniden çizmek boşa 1 Hz'dir. Bitiş öğrenilince gövde yeniden koşar, takvim yeni bitişle
    /// kurulur. Bitişsiz BİLEREK saniyelik sayaç (GEÇEN süre · sunucu ekseninde sayan) `saniyelik: true` yazar.
    let deadline: Date?
    /// Yalnız `deadline == nil` iken anlamlı: `true` → saniyelik (`CountdownCadence.step(remaining: nil)`), `false` → tek kare.
    var saniyelik: Bool = false

    /// Takvimin KİMLİĞİ (`SKSayacTakvimi`): bitişin tam saniyesi (yukarı), bilinmiyorsa `nil`. Yineleyici kurulduğu bitişi
    /// tutar; bitiş değişince (bilinmeyen → bilinen · tur → yeni tur) kimlik değişir ve takvim yeni bitişle kurulur.
    /// Yukarı yuvarlama: `kalan saniye` (tam sayıya kırpılmış) + `şimdi` biçiminde kurulan bitiş (bitiş − 1, bitiş]
    /// aralığında oynar; tam saniyeli bitişte hep aynı kimliği verir — gövde her yeniden koştuğunda takvim yeniden kurulmaz.
    var kimlik: Double? { deadline.map { $0.timeIntervalSince1970.rounded(.up) } }

    func entries(from startDate: Date, mode: TimelineScheduleMode) -> AnyIterator<Date> {
        let deadline = self.deadline
        let durur = deadline == nil && !saniyelik
        var next = startDate
        var ilkMi = true
        return AnyIterator {
            if ilkMi {
                ilkMi = false
                return next
            }
            if durur { return nil }
            var adim = CountdownCadence.step(remaining: deadline.map { $0.timeIntervalSince(next) })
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
    static func countdown(deadline: Date?) -> CountdownSchedule {
        CountdownSchedule(deadline: deadline)
    }

    /// Elde yalnız "kalan saniye" varken (VM'lerin `remainingSeconds` deseni).
    /// `asOf` ölçümün alındığı an — bitişe çevirmek için.
    static func countdown(secondsLeft: TimeInterval?, asOf: Date = Date()) -> CountdownSchedule {
        CountdownSchedule(deadline: secondsLeft.map { asOf.addingTimeInterval($0) })
    }
}

/// GERİ SAYIM YAPRAĞI — TEK KAPI (X347b · denetim tur 14). Bütün `CountdownSchedule` yaprakları bunu kurar
/// (`TimelineView(CountdownSchedule…)` doğrudan yazılmaz). Bitişi bilinmeyen takvim tek kare çizip durur; SwiftUI aynı
/// kimlikteki `TimelineView`in takvimini sonradan yeniden istemeyebilir (`by:` bir kez okunur — dosya başı; durmuş doğan
/// takvim «yeniden akmadı» — `SKUyanisSatirlari.swift`). Yineleyici kurulduğu bitişi tutar; bu yüzden kimlik bitişin
/// DEĞERİNE bağlı (`CountdownSchedule.kimlik`, tam saniye): bilinmeyen → bilinen, bilinen → bilinmeyen ve bir bitişten
/// ötekine (Arcade turu, P08 funding anı) geçişte takvim yeni bitişle yeniden kurulur — eski bitiş geçtikten sonra 60 sn'lik
/// adımda saniye donmaz. Bedel: geçişte yaprak yeniden kurulur (o tek geçişte `numericText` canlandırması yok).
struct SKSayacTakvimi<Icerik: View>: View {
    let takvim: CountdownSchedule
    let icerik: (TimelineViewDefaultContext) -> Icerik

    init(_ takvim: CountdownSchedule, @ViewBuilder content: @escaping (TimelineViewDefaultContext) -> Icerik) {
        self.takvim = takvim
        self.icerik = content
    }

    var body: some View {
        TimelineView(takvim) { icerik($0) }
            .id(takvim.kimlik)
    }
}
