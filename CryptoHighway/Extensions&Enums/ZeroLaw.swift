//
//  ZeroLaw.swift
//  CryptoHighway
//
//  DOKTRİN — 2. KURAL: SIFIR YOK.
//
//    "0 yok, asla yok. Zihinleri yontulmalı: 0'ı — yani vazgeçmeyi —
//     kafalarında bir daha var etmemeleri gerekiyor."
//     (Doctrine/TRUE_MIND_EDUCATION.md §4 — 2. Kural)
//
//  Bu dosya o kuralın TEK GÖSTERİM kapısıdır. Efor / ilerleme / birikim
//  sayaçları ekranda sıfırken RAKAM basmaz, KELİME basar.
//
//  ─── KAPSAM SINIRI (kritik) ────────────────────────────────────────────
//  ZERO LAW yalnız EFOR ve İLERLEME sayaçları içindir: streak günü, chain
//  sayısı, oyun sayısı, rekor, rank, sınav/quest ilerlemesi, koleksiyon.
//
//  PARA YÜZEYLERİNE UYGULANMAZ. Bakiye, fiyat, PnL, USD/GOLD/P1X tutarı,
//  ücret, emir defteri, numpad girdisi — oralarda 0 GERÇEK BİR DEĞERDİR ve
//  olduğu gibi kalır. 0 bakiyeyi kelimeyle örtmek yalan olurdu; doktrin
//  yalan istemiyor, vazgeçmeyi istemiyor.
//
//  ─── VERİ UYDURMA YASAĞI — 🔒 DARALTMA MÜHÜRLENDİ (2026-08-17) ─────────
//  Doktrin "en kötü durumda skorları 1 olacak" diyor — ama o 1, İSTEMEKTEN
//  gelen bir skordur. El değmemiş bir sayacı ekranda "1" göstermek, oyuncu
//  adına bir iddia uydurmak olurdu. Bu yüzden burada seçilen çözüm SAHTE
//  SAYI değil KELİME: sayaç dürüstçe "henüz başlamadı" der, ama ekranda
//  vazgeçmenin glifi (0) hiçbir yerde belirmez. İki şartı da karşılar.
//
//  Bu satır aylarca *"NOT: bu daraltma The Reader'ın onayına sunulacaktır"*
//  diye durdu — yani KODA park edilmiş bir bekleme notu. Hüküm (skill ·
//  doktrin copy'si; Reader'ın VETO hakkı saklı):
//
//  **DARALTMA DOĞRUDUR VE MÜHÜRLÜDÜR.** Üç dayanak:
//   1. Sahte "1" bir UYDURMADIR ve bu depoda en üst yasa uydurmamaktır —
//      disclaimer'ın oyuncuya verdiği söz birebir *"her sayı kod kaynaklı"*.
//      El değmemiş sayaca 1 yazmak, o sözü para yüzeyinin dışında da bozar.
//   2. Doktrinin kendi cümlesi "**skorları** 1 olacak" diyor; skor İSTEMEKTEN
//      doğar. Hiç dokunulmamış sayacın arkasında isteme YOK → 1'in dayanağı
//      da yok. Kelime iki şartı da tutar, sahte sayı HİÇBİRİNİ tutmaz.
//   3. Daraltma ZATEN AYLARDIR CANLI ve beş yüzeyde çalışıyor (DAY ONE ·
//      NOT YET · UNSEALED · UNMARKED · UNMEASURED — karne kareleriyle
//      görüldü). Onaylanmamış sayılması, sevk edilmiş bir kararı belirsiz
//      göstermekti; bu da denetimi her turda aynı soruya geri gönderiyordu.
//
//  ⚠ VE BU BİR KAPSAM GENİŞLETMESİ DEĞİL: yukarıdaki PARA YÜZEYİ SINIRI
//  aynen geçerli — 0 bakiye/fiyat/PnL GERÇEK değerdir, kelimeyle örtülmez.
//
//  ─── SÖZLÜK (beş kelime, her biri ayrı anlam) ──────────────────────────
//    DAY ONE     — gün sayacı henüz başlamadı (streak)
//    NOT YET     — ilerleme sayacı henüz kımıldamadı (chain, oyun, puan)
//    UNSEALED    — henüz bir sıralama/mevki mühürlenmedi (rank)
//    UNMARKED    — henüz bir all-time rekor işaretlenmedi (best/longest)
//    UNMEASURED  — henüz bir ölçüm alınmadı (peak APS, zirve efor)
//
//  Kelimeler İngilizce, mono/tracked HUD diline uygun, RDL token'larıyla
//  boyanır (çağıran taraf renk verir — bu dosya yalnız METİN üretir).
//

import Foundation
import CoreGraphics

enum ZeroLaw {

    // MARK: - Dil (dil-rol düzeltme turu 2, 2026-10-07)
    //
    // Sözlük bir DURUM SÖZÜDÜR, kazanılmış ad değil: TR ekranda "DAY ONE ·
    // NOT YET" İngilizce kalıyordu (orkestra SK-m1c karesi). KARAR 58 (b) —
    // durum sözü o dilde ekranda göründüğü sözle; KARAR 61 (a) — NOT_YET'in
    // TR'si "Henüz değil". 2026-09-21'in "[K] bilerek çevrilmez" notu bu iki
    // KARAR'dan önceydi. Kelimeler katalogda DEĞİL burada durur:
    // `kilit_anahtar_agi` YASA-12 ZeroLaw kelimesinin dizeye kopyalanmasını
    // yasaklar. Rütbe/kimlik adları (UNSWORN · STILL HAND …) F3.1 unvanıdır,
    // bu sözlükte değildir ve tek dilde kalır. `dayOneTight` "D1" kalır
    // (≤20pt rozet; TR "g" kısaltması KARAR 58 d ile yasak).
    private static func dil(_ en: String, _ tr: String) -> String {
        AppLocale.paraDili == .tr ? tr : en
    }

    // MARK: - Sözlük

    /// Gün sayacı henüz başlamadı.
    static var dayOne: String { dil("DAY ONE", "İLK GÜN") }
    /// İki parçalı yerleşim (değer + birim) için aynı söz: "DAY"/"ONE" · "İLK"/"GÜN".
    static var dayOneParcalari: (ust: String, alt: String) {
        let p = dayOne.split(separator: " ", maxSplits: 1).map(String.init)
        return (p.first ?? dayOne, p.count > 1 ? p[1] : "")
    }
    /// İlerleme sayacı henüz kımıldamadı.
    static var notYet: String { dil("NOT YET", "HENÜZ DEĞİL") }
    /// Henüz bir sıralama mühürlenmedi.
    ///
    /// ═══ MÜHÜR SÖZLÜĞÜ — ÜÇ KOVA, YAZIYA GEÇTİ (2026-08-21, envanter [107])
    ///
    /// `SEALED` bu oyunda ÜÇ ayrı anlamda kullanılıyor ve ikisi birbirinin
    /// TERSİ. Ölçüldü (18 anahtar + 3 Swift literali):
    ///
    ///   A · MÜHÜR = KAZANILDI, ARTIK KALICI
    ///      `identity.claim.sealed` ("The board carries this name from now on")
    ///      `activity.dailyReturn.sealed` ("Sealed for today — gate reopens at …")
    ///      Burada mühür bir BAŞARI damgasıdır: iş bitti, kayıt kapandı.
    ///
    ///   B · MÜHÜR = HENÜZ AÇILMADI
    ///      `menu.sealed` · `events.sealed` · `caravan.sealed` · `vip.sealed`
    ///      `guest.entry.disabledBody` · `Text("SEALED")` (3 yer)
    ///      Burada mühür bir KAPIDIR. Kelime BİLİNÇLİ seçildi:
    ///      `SideMenuView`in kendi yorumu *"'SOON' zımni vaatti — mühür
    ///      bugünün gerçeği"* diyor. "Yet"in vaadinden kaçınmak için.
    ///
    ///   C · MÜHÜRSÜZ = HENÜZ YOK  ← BU ALAN
    ///      `unsealed` / `a11y.rank.zero` ("No rank yet, unsealed")
    ///      Sıralama kazanılmamış: yokluğun kendisi.
    ///
    /// ⚠ A ile C AYNI EKRANDA BULUŞMAZ. Buluştuğu TEK yer ölçümle bulundu ve
    /// düzeltildi: `OrderHubView` hem `ZeroLaw.rank()` → "UNSEALED" (satır
    /// ~388) hem *"the week is almost sealed"* (satır ~1000) basıyordu —
    /// oyuncu aynı ekranda mührü hem yokluk hem tamamlanma olarak okuyordu.
    /// O dize "the week closes soon" oldu. Nöbet
    /// (`tools/numbers/muhur_sozlugu_guard.py`) bu buluşmayı bir daha
    /// yakalar.
    ///
    /// ⚠ B KOVASI DEĞİŞTİRİLMEDİ: ana planın sözlük kararı yazılı —
    /// *"'Sealed' çift anlamı kayıt altında, KOD DEĞİŞMEZ."* Bu blok o
    /// kararı SİLMİYOR, EKSİĞİNİ kapatıyor: karar A ve B'yi kabul etmişti,
    /// C ile A'nın çakışması hiç ele alınmamıştı.
    static var unsealed: String { dil("UNSEALED", "MÜHÜRSÜZ") }
    /// Henüz bir all-time rekor işaretlenmedi.
    static var unmarked: String { dil("UNMARKED", "İŞARETSİZ") }
    /// Henüz bir ölçüm alınmadı.
    static var unmeasured: String { dil("UNMEASURED", "ÖLÇÜLMEDİ") }

    /// Dar rozetler için DAY ONE'ın sıkı biçimi (≤20pt yuvarlak/kapsül).
    /// Uydurma sayı DEĞİL — "day one" mührünün kısaltması.
    static let dayOneTight = "D1"

    // MARK: - YOKLUK ≠ SIFIR (2026-09-14)
    //
    // 🔴 BU SÖZLÜKTE BİR BOŞLUK VARDI ve ölçüldü: yukarıdaki üç kelimenin
    // (`NOT YET` · `UNMARKED` · `UNMEASURED`) HEPSİ *"değer sıfır ve sıfırın
    // bir anlamı var"* der. Hiçbiri *"sunucu bunu SÖYLEMEDİ"* demez. Kelime
    // olmayınca her yüzey aynı şeyi uyduruyordu: `?? 0`.
    //
    // Bulunduğu yer bunun neden pahalı olduğunu gösteriyor — DŌJŌ ödül kartı
    // (`REWARD TABLE — FIXED, NO CHANCE`) eksik kuşağı `brandGold` ile "0g"
    // basıyordu; oyuncu *"bu kuşak hiç ödemiyor"* okuyordu, gerçek ise
    // *"bilmiyoruz"*du. Aynı şekil CLASH kart rozetinde "⚡0 · 0" üretiyordu:
    // bir kart oyununda **bedava** ve **güçsüz** iddiası.
    //
    // ⇒ Yokluğun kendi kelimesi var. Sıfır kelimeleriyle KARIŞTIRILMAZ.

    /// Sunucu bu değeri SÖYLEMEDİ. `unmeasured`ın tersi: orada ölçüm alınıp
    /// sıfır çıkmış değildir — ölçüm HİÇ YOKTUR.
    static var unknown: String { dil("UNKNOWN", "BİLİNMİYOR") }

    /// Dar rozetler için `unknown`ın sıkı biçimi (≤20pt kapsül/çip).
    /// Uydurma sayı DEĞİL — yokluğun işareti.
    static let unknownTight = "—"

    /// Sunucudan gelen İSTEĞE BAĞLI bir sayı. `nil` ise yokluk işareti basar,
    /// asla `0` uydurmaz. Değer gerçekten 0 ise `0` basılır — çünkü o zaman
    /// sıfır SÖYLENMİŞTİR ve söylenmiş sıfır dürüsttür.
    static func reported(_ value: Int?, missing: String = unknownTight) -> String {
        guard let value else { return missing }
        return "\(value)"
    }

    /// Kesir (X/N) yüzeylerinde pay sıfırken kullanılan İLERİ BAKAN biçim:
    /// "TO 42" = hedefe doğru. Yokluk işareti DEĞİL; hedefi korur, sıfır
    /// glifini basmaz. Halka/çip/grid gibi dar yerlerde NOT YET'in yerine.
    /// X313 G21: hedef uygulamanın binlik ayracıyla (`formattedQuantity`; «HEDEF 1.000.000», ayraçsız «1000000» değil).
    static func toTarget(_ target: Int) -> String {
        let n = formattedQuantity(target, dil: AppLocale.paraDili)
        return dil("TO \(n)", "HEDEF \(n)")
    }

    // MARK: - Sayaç → metin

    /// Gün sayacı (streak). 0 → `DAY ONE`.
    static func days(_ value: Int) -> String {
        value > 0 ? "\(value)" : dayOne
    }

    /// Genel ilerleme sayacı. 0 → verilen kelime (varsayılan `NOT YET`).
    static func count(_ value: Int, empty: String = notYet) -> String {
        value > 0 ? "\(value)" : empty
    }

    /// Önceden formatlanmış sayaç metni ("1.2K" gibi). Sayısal içerik
    /// taşımıyorsa ya da tümü sıfırsa kelimeye düşer.
    static func count(formatted text: String, empty: String = notYet) -> String {
        let digits = text.filter { $0.isNumber }
        guard !digits.isEmpty, digits.contains(where: { $0 != "0" }) else { return empty }
        return text
    }

    /// All-time rekor. 0 → `UNMARKED`.
    static func record(_ value: Int) -> String {
        value > 0 ? "\(value)" : unmarked
    }

    /// Ölçüm (peak APS vb.). ≤0 → `UNMEASURED`.
    static func measure(_ value: Double) -> String {
        value > 0 ? "\(Int(value.rounded()))" : unmeasured
    }

    /// Sıralama. nil / ≤0 → `UNSEALED`, aksi halde `#N`.
    static func rank(_ value: Int?) -> String {
        guard let value, value > 0 else { return unsealed }
        return "#\(value)"
    }

    // MARK: - Erişilebilirlik
    //
    // VoiceOver sessizce kelimeye düşmemeli: hem durumu hem yasayı söyler.
    // "0" telaffuzu hiçbir efor sayacında duyulmaz.
    //
    // DİL (2026-08-16): bu yardımcılar EN CÜMLE kuruyordu — ekran Türkçeyken
    // ses İngilizce konuşuyordu. Hem kalıplar hem çağıranın verdiği SAYAÇ
    // ADI anahtarlandı; ad çevrilmezse cümle "3 chains" olurdu.

    /// Streak gün sayacının VoiceOver metni.
    static func daysVoice(_ value: Int, noun: String? = nil) -> String {
        // ⚠ SIFIR DALI DA İSMİ KULLANIR (2026-08-16): eski hâlde `noun`
        // yalnız değer VARKEN okunuyordu; sıfırda herkes "No streak yet"
        // duyuyordu — DailyReturn'ün DÖNÜŞ serisi bile. Yani VoiceOver
        // kullanıcısı YANLIŞ sayacın adını işitiyordu.
        // AD ≠ ÖLÇÜ (2026-10-08, KARAR 60 + 64 a): TR'de sayıyla "5 günlük
        // Streak" ölçüdür, sayısız cümlede ise adın kendisi söylenir —
        // "Henüz Daily Streak yok". Çağıran kendi adını verirse ikisi aynı.
        let ad = noun ?? AppLocale.t("a11y.noun.dayStreak")
        let olcu = noun ?? AppLocale.t("a11y.noun.dayStreak.count")
        return value > 0 ? String(format: AppLocale.t("a11y.days.has"), value, olcu)
                         : AppLocale.t("a11y.days.zero", ad)
    }

    /// Genel sayaç VoiceOver metni. `label` sayacın adı ("chains", "plays").
    static func countVoice(_ value: Int, label: String) -> String {
        value > 0 ? String(format: AppLocale.t("a11y.count.has"), value, label)
                  : AppLocale.t("a11y.count.zero", label)
    }

    /// Rekor VoiceOver metni.
    static func recordVoice(_ value: Int, label: String) -> String {
        value > 0 ? String(format: AppLocale.t("a11y.record.has"), label, value)
                  : AppLocale.t("a11y.record.zero", label)
    }

    /// Ölçüm VoiceOver metni.
    static func measureVoice(_ value: Double, label: String) -> String {
        value > 0 ? String(format: AppLocale.t("a11y.measure.has"), label, Int(value.rounded()))
                  : AppLocale.t("a11y.measure.zero", label)
    }

    /// Sıralama VoiceOver metni.
    static func rankVoice(_ value: Int?) -> String {
        guard let value, value > 0 else { return AppLocale.t("a11y.rank.zero") }
        return AppLocale.t("a11y.rank.has", value)
    }

    // MARK: - Tipografi yardımcısı
    //
    // Rakam yerine kelime basıldığında punto düşer (80pt bir rakam kadar yer
    // kaplayan 7 harfli kelime yok). Layout sıçramasını çağıran taraf sabit
    // yükseklikli bir kap ile önler; oran burada tek yerden verilir.

    /// Kelime hâli için punto oranı — rakam puntosunun bu katı kullanılır.
    /// (80 → 34, 28 → 15, 22 → 11 gibi; her yüzeyde ayrıca clamp'lenir.)
    static let wordScale: CGFloat = 0.42

    /// Metin sayısal mı? (kelimeye düşülüp düşülmediğini anlamak için)
    static func isWord(_ text: String) -> Bool {
        !(text.first?.isNumber ?? false)
    }
}
