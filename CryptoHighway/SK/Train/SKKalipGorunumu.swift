//
//  SKKalipGorunumu.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp görünümü sözleşmesi (TI-0)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Oynatıcının (`SKDersOynatici`, TI-2) karar yuvası: dersin kalıbına göre
//  hangi görünüm çizilir. On üç kalıp = Server `TRAIN_KALIPLARI`
//  (`kalip.arayuz.ts`; `sk_train_guard` T7 iki listeyi birebir sayar).
//
//  ═══ NEDEN KAYIT SABİT, DOSYALAR AYRI (plan §4 K-7) ═══════════════════════
//  Yedi kalıp TI-3a…g'de PARALEL yazılır ve TI-2'yi beklemez. Kayıt bugün
//  yedi tipin hepsini adıyla çağırır; her tip kendi dosyasında
//  (`Kalip/SKKalip<Ad>.swift`) iskelet olarak doğar. Dilim YALNIZ kendi
//  dosyasının gövdesini doldurur — kayda ve birbirine dokunmaz, birleşimde
//  çakışma doğmaz.
//
//  ═══ KURAL ═══════════════════════════════════════════════════════════════
//  Kalıp görünümü HESAP YAPMAZ (§3.11, KARAR 61): ücret, net, ATR, kilit,
//  karne sunucudan (`SKTrainTurDTO.sonuc` · `gorunurDurum`). Kalıp yalnız
//  oyuncunun kararını gövdeye koyar ve oynatıcının verdiği eylemi çağırır.
//

import SwiftUI

/// Oynatıcının kalıba verdiği her şey. Tur açma ve karar verme oynatıcıdadır
/// (Idempotency-Key, hata satırı, tazeleme); kalıp yalnız gövdeyi kurar.
struct SKKalipBaglami {
    let ders: SKTrainDersDetayDTO
    let sefer: SKTrainSeferDTO
    /// Açık ya da son tur; sefer başında `nil`.
    let tur: SKTrainTurDTO?
    /// `POST /sefer/:id/tur` — `nil` = açıldı; hata tek satırdır.
    let turAc: @MainActor (_ karar: [String: SKHamJSON]) async -> SKTrainHatasi?
    /// `POST /tur/:id/karar`.
    let kararVer: @MainActor (_ turId: String, _ karar: [String: SKHamJSON]) async -> SKTrainHatasi?
    /// Son `GET /sefer` okunamadıysa sebebi (ritim durdu, ekran canlı değil); okununca `nil`.
    var okumaHatasi: SKTrainHatasi? = nil
    /// Oyuncunun dokunuşu: sunucuya yeniden sorar ve tazeleme ritmini baştan kurar.
    var yenidenSor: @MainActor () -> Void = {}
}

/// d2 B4 (P07): kalıbın kendi canlı kaynağı varsa (P07 defter önizlemesi; WS fiyatı kullanmaz) üst canlı rozeti onu
/// okur — KARAR 97 dürüst durum. `nil` = kalıp söz söylemiyor, rozet beslemeyi (`SKTerminalBeslemeOkuyucu`) okur.
struct SKKalipCanliDurumu: PreferenceKey {
    static let defaultValue: SKBeslemeDurumu? = nil
    static func reduce(value: inout SKBeslemeDurumu?, nextValue: () -> SKBeslemeDurumu?) {
        value = nextValue() ?? value
    }
}

/// Bir kalıbın karar yuvası görünümü.
protocol SKKalipGorunumu: View {
    static var kalip: SKTrainKalip { get }
    init(baglam: SKKalipBaglami)
}

/// Kalıp adı → görünüm. Yeni kalıp = Server listesine satır + burada vaka +
/// kendi dosyası (switch kapsamlıdır; eksik vaka derlenmez).
enum SKKalipKaydi {
    @MainActor
    @ViewBuilder
    static func gorunum(_ baglam: SKKalipBaglami) -> some View {
        switch baglam.ders.kart.kalip {
        case .tpSlTur:      SKKalipTpSlTur(baglam: baglam)
        case .sinyalSeferi: SKKalipSinyal(baglam: baglam)
        case .cagri:        SKKalipCagri(baglam: baglam)
        case .bolge:        SKKalipBolge(baglam: baglam)
        case .zamanaYayma:  SKKalipZamanaYayma(baglam: baglam)
        case .likidite:     SKKalipLikidite(baglam: baglam)
        case .tasfiye:      SKKalipTasfiye(baglam: baglam)
        case .rejim:        SKKalipRejim(baglam: baglam)
        case .ikili:        SKKalipIkili(baglam: baglam)
        case .sikisma:      SKKalipSikisma(baglam: baglam)
        case .itki:         SKKalipItki(baglam: baglam)
        case .kabulRet:     SKKalipKabulRet(baglam: baglam)
        case .akis:         SKKalipAkis(baglam: baglam)
        // I-P09c d1 (D1): bu build'in tanımadığı kalıbın AÇIK seferi — iskeletin «oynanabilir ders yok» cümlesi yanlış
        // olur (sefer açık); söz Server'da doğana dek soluk «—».
        case .bilinmeyen:   SKYuzeyDurumu(metin: "—", renk: .rdlSoluk)
        }
    }

    /// Turu SUNUCU mu açar (P02 sinyal teklifi · P03 kırılım çağrısı · P05 işaret).
    /// Böyle derste süren tur yokken de `siradakiTur` null'dır → oynatıcı yeni turu
    /// görmek için seferi sorar. Blok 532: cevap ders kartının `sunucuAcar`ı
    /// (Server kalıp kaydı); istemci kalıp adından türetmez.
    static func sunucuAcar(_ kart: SKTrainDersKartiDTO) -> Bool {
        kart.sunucuAcar
    }
}

/// Henüz yazılmamış kalıbın yuvası — tek dürüst satır, örnek kart yok.
/// TI-3x kendi dosyasında bunu gerçek görünümle değiştirir; TI-K'de bu
/// görünümü çağıran kalıp kalmaz (`sk_train_guard` sayar).
struct SKKalipIskeleti: View {
    var body: some View {
        SKYuzeyDurumu(metin: "No lesson is open to play.", dilAnahtari: "sk.train.kok.kapali")
    }
}
