import Foundation

enum LBPeriod: String, CaseIterable {
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"

    /// 🔴 EKRANDA GÖRÜNEN AD — YERELDEN (25.16, 2026-09-07).
    ///
    /// `rawValue` bir İÇ KİMLİKTİR ve İngilizcedir; ekrana doğrudan
    /// basılıyordu ⇒ **Türk oyuncu sıralama ekranında "Daily / Weekly /
    /// Monthly" görüyordu.** Bu 25.13'ün EKRAN İKİZİDİR: sunucu yarısı
    /// 2026-09-04'te inmişti (`periyot-etiketi.ts` — bildirim başlığı artık
    /// cihaz diliyle geliyor), ama aynı kelimeler EKRANDA hâlâ İngilizceydi.
    /// Tek yerde kapatılan kusur ikizinde yaşar ([[feedback_ikiz_ekran]]).
    ///
    /// ⚠ Sözlük sunucununkiyle AYNI: GÜNLÜK · HAFTALIK · AYLIK
    /// (`periyotEtiketi`). İki yüzey aynı dönemi başka türlü adlandırırsa
    /// oyuncu iki farklı şey sanır.
    var baslik: String {
        switch self {
        case .daily:   return AppLocale.t("leaderboard.period.daily")
        case .weekly:  return AppLocale.t("leaderboard.period.weekly")
        case .monthly: return AppLocale.t("leaderboard.period.monthly")
        }
    }

    var query: String {
        switch self {
        case .daily: return "periodType==DAILY"
        case .weekly: return "periodType==WEEKLY"
        case .monthly: return "periodType==MONTHLY"  // FIX (audit HIGH): 'periodT' typo → backend boş/yanlış sonuç döndürüyordu
        }
    }
}

enum LBModule: String, CaseIterable {
    // 2026-05-04 — dropdown'a 6 modül girdi; üçü (dailyChallenge / achievements /
    // wallet) sunucuda `getEmptyLeaderboard` STUB'uydu: oyuncu ne yaparsa
    // yapsın dolmayan üç seçenek, "Mühürlü." metniyle.
    // 2026-08-11 — `streak` stub olmaktan çıktı (gerçek seri tahtası, bot/misafir
    // hariç); Mind League kendi adını aldı ('mindleague').
    // 2026-09-04 İÇ-A3 — ÖLÜ ÜÇLÜ SÖKÜLDÜ. Burada seçilebilen her tahta DOLAR:
    // lfa · market · streak · mindLeague. Sunucu case'leri bu turda DURUYOR
    // (sıra: iOS önce, sunucu sonra — eski build'ler 400 görmesin);
    // `muhurlu_tahta_guard.py` iOS slug'larının stub kümesiyle kesişmediğini ve
    // sunucuda karşılığı olduğunu ölçer.
    case lfa            = "Laser Focus Again"
    case market         = "Crypto Market"
    case streak         = "Streak"
    /// T7 — MIND LEAGUE (TRUE MIND). Sunucu tarafı 2026-08-11'de hazırdı
    /// (`leaderboard.service.ts` `case 'mindleague'` → `TmeState.mindScore`)
    /// ama iOS'ta modül YOKTU: tahta vardı, kapısı yoktu.
    /// ⚠ Ad [K] — "Mind League" kanonik, çevrilmez.
    case mindLeague     = "Mind League"

    /// Backend slug — `/leaderboards/{slug}` endpoint path parametre.
    var slug: String {
        switch self {
        case .lfa:            return "lfa"
        case .market:         return "market"
        case .streak:         return "streak"
        case .mindLeague:     return "mindleague"
        }
    }
}

// MARK: - 🥇 ÖDÜL ÖNİZLEMESİ EŞLEMESİ (2026-08-31)

extension LBPeriod {
    /// Sunucunun ödül konfigürasyonundaki periyot adı.
    ///
    /// ⚠ `queryFragment`ten TÜRETİLMEZ, ayrı yazılır: o dize bir SORGU
    /// parçası (`periodType==DAILY`), bu ise bir DEĞER. İkisini tek yerden
    /// üretmek bir gün birini kırar ([[glossary_naming]]: her şeyin TEK adı,
    /// ama aynı ad iki farklı işi yapamaz).
    var rewardPeriodType: String {
        switch self {
        case .daily:   return "DAILY"
        case .weekly:  return "WEEKLY"
        case .monthly: return "MONTHLY"
        }
    }
}

extension LBModule {
    /// Ödül konfigürasyonundaki tahta kimliği.
    ///
    /// 🔴 VE BU `slug` İLE AYNI DEĞİL — ölçüldü: ödül konfigürasyonu yalnız
    /// BEŞ tahta için var (`minerift · fightarena · mergefall · market · lfa`).
    /// `streak` · `mindleague` tahtalarının ödülü **YOK** ve olmadığı
    /// söylenmelidir. (2026-09-04 İÇ-A3: ölü üçlü enum'dan söküldü.)
    ///
    /// ⚠ `nil` DÖNMÜYOR, boş dize de dönmüyor: sunucu `active:false` +
    /// boş liste ile cevap veriyor ve ekran şeridi çizmiyor. Uydurma bir
    /// tahta adı göndermek, "ödül yok" cevabını "yanlış soru" hâline
    /// getirirdi.
    var rewardBoardId: String { slug }
}
