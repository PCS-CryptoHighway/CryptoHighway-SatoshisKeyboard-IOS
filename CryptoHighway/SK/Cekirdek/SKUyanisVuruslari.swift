//
//  SKUyanisVuruslari.swift
//  CryptoHighway · SK çekirdeği
//
//  UYANIŞIN ON ÜÇ VURUŞU — ilk 60 saniyenin iskeleti
//  =================================================
//
//  Uyanış (M1-C) bir animasyon değil bir ZAMAN ÇİZELGESİdir: her vuruşun bir
//  adı, bir sırası ve bir anı vardır. Bu dosya o çizelgeyi taşır; hiçbir
//  ekran, hiçbir ses tetiklemesi, hiçbir geçiş YOK.
//
//  ═══ KAYNAK ═══════════════════════════════════════════════════════════════
//  İki dosya, iki ayrı iş:
//    · `sk-prototype/src/config/onboarding-beats.ts` — **12 satırlık tablo**
//      (sunum panelinin atladığı vuruşlar) ve her satırın etiketi
//      ("9 s · LONG or SHORT").
//    · `sk-prototype/src/screens/Landing.tsx` — **13'lük SIRA** (`ORDER`) ve
//      adlandırılmış zamanlamalar (`T_PROMPT`, `WAKE_MS` …).
//
//  ⚠ 12 Mİ 13 MÜ — İKİSİ DE DOĞRU, AYRI ŞEYLER SAYILIYOR. Tabloda 12 satır
//    var; `BeatId` tipinde bir tane daha: **`waking`**. O bir satır değil bir
//    GEÇİŞtir — tuşa basıldığı an başlar, `WAKE_MS` (900 ms) sonra `awake`e
//    düşer, ve sunum panelinde atlanacak bir "an"ı yoktur. Yani çizelge 13
//    vuruş, tablo 12 satır. Bu ayrımı silmek, uyanışın tek gerçek
//    OYUNCU-TETİKLİ anını kaybetmek olurdu.
//
//  ⚠ TABLO SANİYELERİ SAHNE ANLARIDIR, ZAMANLAYICI DEĞİL. `.strikeResult`
//    27. saniyede yazıyor çünkü strike 15 saniye sürüyor; ekran o sayıyı bir
//    geri sayımdan alır. Zamanlayıcıyla yürüyen kısım `zamanlar` bloğudur.
//
//  ⚠ METİNLER BURADA YOK. `LINE1`, `LINE2`, `AI_LINE` oyuncunun OKUDUĞU
//    metindir; dil katmanı ve çeviri kararıyla birlikte M1-C'de doğar
//    (`strings_doctor` sınıfları onları orada görmeli). Çizelge metinsiz de
//    ölçülebilir; ölçülemeyecek olan, yanlış katmana konmuş bir cümledir.
//

import Foundation

/// Uyanışın vuruşları — `Landing.tsx` `ORDER` sırasıyla.
/// `rawValue`lar prototiple BİREBİR aynı (`strike-offer` gibi), iki dünya
/// aynı adı kullansın diye.
public enum SKVurus: String, CaseIterable, Sendable {
    case intro
    case prompt
    /// Oyuncu bir tuşa bastı; klavye uyanıyor. Tablo satırı YOK (dosya başlığı).
    case waking
    case awake
    case strikeOffer = "strike-offer"
    case strikeLive = "strike-live"
    case strikeResult = "strike-result"
    case leaderboard
    case connect
    case identity
    case arcadeCall = "arcade-call"
    case arcadeLocked = "arcade-locked"
    case arcadeResult = "arcade-result"

    /// Çizelgedeki sıra (0-tabanlı).
    public var sira: Int { SKVurus.allCases.firstIndex(of: self)! }

    /// Sunum panelindeki sahne anı (saniye). `waking`in yoktur.
    ///
    /// ⚠ ETİKET METNİ BURADA YOK ve bu bir eksik değil bir YER kararı.
    ///   Prototipin tablosu satır başına bir cümle taşıyor
    ///   ("9 s · LONG or SHORT"); o cümle sunum panelinin METNİdir ve
    ///   `strings_doctor` onu ulaşılamaz İngilizce literal sayar — haklı
    ///   olarak: dil katmanından geçmemiş bir metin çeviriye de erişime de
    ///   kapalıdır. Çekirdeğin ihtiyacı olan şey cümle değil ANdır; cümle
    ///   sunum paneliyle birlikte, dil katmanının içinde M1-C'de doğar.
    ///   (Ölçüldü 2026-09-21: 12 etiket taşınınca C12 mandalı 5 → 17.)
    public var tabloSaniyesi: Double? {
        switch self {
        case .intro: return 0
        case .prompt: return 4
        case .waking: return nil
        case .awake: return 5
        case .strikeOffer: return 9
        case .strikeLive: return 12
        case .strikeResult: return 27
        case .leaderboard: return 28
        case .connect: return 33
        case .identity: return 40
        case .arcadeCall: return 48
        case .arcadeLocked: return 55
        case .arcadeResult: return 115   // 1:55
        }
    }

    /// Sıradaki vuruş; son vuruşta `nil`.
    public var sonraki: SKVurus? {
        let hepsi = SKVurus.allCases
        let i = sira + 1
        return i < hepsi.count ? hepsi[i] : nil
    }
}

/// Uyanışın adlandırılmış zamanlamaları (ms).
/// Kaynak: `Landing.tsx`in "Beat timings from the first-60-seconds table"
/// bloğu. Adlar prototipteki adların Türkçesi; sayılar ölçümle bağlı.
public enum SKUyanisZamanlari {
    /// İlk satırın yazılmaya başladığı an.
    public static let satir1BaslamaMs: Int = 300        // T_LINE1
    /// İlk satırın bittiği an.
    public static let satir1BitisMs: Int = 2_500        // T_LINE1_END
    /// İkinci satırın bittiği an.
    public static let satir2BitisMs: Int = 3_700        // T_LINE2_END
    /// "Press any key" isteminin göründüğü an.
    public static let istemMs: Int = 4_000              // T_PROMPT
    /// Tuşa basıldıktan sonra klavyenin uyanması (`waking` → `awake`).
    public static let uyanmaMs: Int = 900               // WAKE_MS
    /// SK·AI'ın konuşmadan önce beklediği süre.
    public static let aiGecikmesiMs: Int = 1_000        // AI_DELAY_MS
    /// AI konuştuktan sonra LONG/SHORT teklifinin gelmesi.
    public static let teklifAiSonrasiMs: Int = 900      // OFFER_AFTER_AI_MS
    /// Sonuç kartından leaderboard'a geçiş.
    public static let sonuctanTabloyaMs: Int = 1_800    // RESULT_TO_BOARD_MS
    /// Leaderboard'dan cüzdan bağlama sahnesine geçiş.
    public static let tablodanBaglantiyaMs: Int = 5_200 // BOARD_TO_CONNECT_MS
    /// LONG/SHORT basışından pozisyonun açılmasına ("TRANSFORMING"): deneme
    /// klavyesi Paragon'a döner, sonra strike açılır. Kaynak `StrikeStage.tsx`.
    public static let donusumMs: Int = 900              // TRANSFORM_MS
    /// Kimlik sahnesinin süresi (identity → arcade-call). Kaynak `ConnectStage.tsx`.
    public static let kimlikMs: Int = 8_000             // IDENTITY_MS
}

public enum SKUyanisVuruslari {
    /// Çizelgenin tamamı, sırasıyla.
    public static let sira: [SKVurus] = SKVurus.allCases

    /// Sunum panelinin tablosu — `waking` HARİÇ (tabloda satırı yok).
    public static let tablo: [SKVurus] = SKVurus.allCases.filter { $0.tabloSaniyesi != nil }

    /// Zamanlayıcısız, tablo anlarına göre: verilen saniyede hangi vuruş?
    /// `waking` bir oyuncu eylemiyle doğduğu için bu aramaya GİRMEZ.
    public static func tabloVurusu(saniye: Double) -> SKVurus? {
        var bulunan: SKVurus?
        for v in tablo {
            guard let an = v.tabloSaniyesi else { continue }
            if saniye + 1e-9 >= an { bulunan = v } else { break }
        }
        return bulunan
    }
}
