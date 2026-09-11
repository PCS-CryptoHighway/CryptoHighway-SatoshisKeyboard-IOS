//
//  KilitAgiCekirdegi.swift
//  CryptoHighway
//
//  THE WAY IN — kilit/anahtar ağının SAF ÇEKİRDEĞİ (2026-09-11 · hat 21.6)
//
//  ═══ NE YAPAR ═══════════════════════════════════════════════════════════
//  Bir kapının ÜSTÜNDE yazacak üç şeyi üretir: (1) anahtarın adı, (2) o
//  anahtarın ilerlemesi (X/Y), (3) kapının durumu. Hiçbir kapıyı GİZLEMEZ ve
//  hiçbir eşiği KENDİ İÇİNDE TAŞIMAZ — eşik de sayaç da dışarıdan, sunucunun
//  tek kaynağından gelir:
//      eşik  → src/features/v3-badge/badge.service.ts          REQUIRED_ITEMS
//      sayaç → /lfa/badge → equippedCount
//      fiyat → vendor-liquidity.config.ts                      GOLD_PRICES
//  Kopyalanan eşik, iki defterin sessizce ayrıştığı yerdir; bu dosyada o
//  yüzden tek bir eşik rakamı yoktur.
//
//  ═══ NİYE SAF ═══════════════════════════════════════════════════════════
//  Foundation dışında hiçbir şey import etmez: SwiftUI yok, UIKit yok, Timer
//  yok, Date yok, DispatchQueue yok, jest yok. İki sebebi var:
//   1. LFA DONUK — ağ LFA'nın ETRAFINDA kurulur, içine değil. Tap zone'a
//      dokunabilecek hiçbir tip buraya giremez.
//   2. Derlenmeyen kanıt kanıt değildir: nöbet bu dosyayı sınavıyla birlikte
//      `swiftc` ile DERLER ve ÇALIŞTIRIR.
//
//  ═══ TAŞIDIĞI ÜÇ YASA ═══════════════════════════════════════════════════
//  · KAZANILAN ≠ SATIN ALINAN: `token(...)` teslim edilmiş bir kopyaya
//    brandGold ÜRETEMEZ — switch'in öyle bir dalı yoktur.
//  · SIFIR YOK: sayaç 0 iken rakam basılmaz, çağıranın verdiği ZeroLaw
//    kelimesi basılır (sözlük burada KOPYALANMAZ, parametreyle gelir).
//  · KİLİT GİZLENEMEZ: `satirlar(...)` girdideki her kapıyı döndürür;
//    süzgeç yoktur, `nil` dönüşü yoktur.
//

import Foundation

// MARK: - Girdiler

/// Anahtarın oyuncunun eline NASIL geçtiği. Görsel dili bu belirler.
/// Kaynak: `userItem.origin` / `acquisition` (sunucu: lfa.drop.ts
/// `origin:'EARNED', acquisition:'EARNED_DROP'` + `kazanimIziniYukselt`).
public enum AnahtarKokeni: String, Equatable, Sendable {
    /// Oynayarak düştü / kazanıldı — EARNED izi var.
    case kazanilmis
    /// Abonelik kademesi ya da paketle TESLİM EDİLDİ (tier-grant.config.ts).
    case teslimEdilmis
    /// Henüz elde yok.
    case yok
}

/// Kapının kuralı hangi biçimde sayılır.
public enum KapiKuralTipi: String, Equatable, Sendable {
    /// Belirli bir SAYIYA ulaşmak (canlı rozet kuralı: takılı eşya sayısı).
    case sayim
    /// Tek bir şeyin TAKILI olması (Terminal'in klavye kapısı).
    case takiliMi
}

public enum KapiDurumu: String, Equatable, Sendable {
    case kilitli
    case acik
}

/// Kapının DEĞİŞMEYEN yarısı — adı, anahtarı, eşiği.
public struct KapiKurali: Equatable, Sendable {
    public let kimlik: String
    public let adAnahtari: String
    public let anahtarAnahtari: String
    public let acilanAnahtari: String
    public let nasilAnahtari: String
    public let tip: KapiKuralTipi
    /// Eşik DIŞARIDAN gelir; çekirdek onu üretmez, saklamaz, varsaymaz.
    public let esik: Int

    public init(kimlik: String, adAnahtari: String, anahtarAnahtari: String,
                acilanAnahtari: String, nasilAnahtari: String,
                tip: KapiKuralTipi, esik: Int) {
        self.kimlik = kimlik
        self.adAnahtari = adAnahtari
        self.anahtarAnahtari = anahtarAnahtari
        self.acilanAnahtari = acilanAnahtari
        self.nasilAnahtari = nasilAnahtari
        self.tip = tip
        self.esik = esik
    }
}

/// Kapının DEĞİŞEN yarısı — oyuncunun bugünkü sayacı.
public struct KapiOkumasi: Equatable, Sendable {
    public let mevcut: Int
    public let koken: AnahtarKokeni

    public init(mevcut: Int, koken: AnahtarKokeni) {
        self.mevcut = mevcut
        self.koken = koken
    }
}

// MARK: - Çıktı

/// Ekrana basılacak TEK satır. Renk değil TOKEN ADI taşır — çekirdek saf kalır.
public struct KapiSatiri: Equatable, Sendable {
    public let kimlik: String
    public let durum: KapiDurumu
    public let adAnahtari: String
    public let anahtarAnahtari: String
    public let acilanAnahtari: String
    public let nasilAnahtari: String
    /// "2/3" ya da — sayaç 0 iken — çağıranın verdiği ZeroLaw kelimesi.
    public let sayacMetni: String
    /// 0…1 arası, kırpılmış. Çubuk BUNU çizer; olasılık asla çizilmez.
    public let oran: Double
    /// RDL token ADI: brandGold · kervanAltini · brandMuted.
    public let tokenAdi: String
    /// VoiceOver satırının dize anahtarı.
    public let a11yAnahtari: String
}

// MARK: - Çekirdek

public enum KilitAgiCekirdegi {

    // ── Sabitler (yasa taşıyanlar) ──────────────────────────────────────

    /// Dokunulabilir satır yüksekliği tabanı — RDL/HIG kapısı.
    public static let hedefAlaniPt: CGFloat = 44

    /// Çubuk ASLA olasılık göstermez. Belirli bir master'ın düşme şansı
    /// ≈ %0,002/Omegatsu; onu ilerleme diye çizmek SAHTE İLERLEMEDİR.
    public static let cubukOlasilikGosterir = false

    /// Kilit gizlenemez — bu bayrak açılamaz, `satirlar(...)` süzmez.
    public static let kilitGizlenebilir = false

    public static let tokenKazanilmis = "brandGold"
    public static let tokenTeslimEdilmis = "kervanAltini"
    public static let tokenKilitli = "brandMuted"

    public static let a11yKilitli = "wayin.a11y.locked"
    public static let a11yAcik = "wayin.a11y.open"

    // ── Yasa 1 · durum ──────────────────────────────────────────────────

    public static func durum(_ kural: KapiKurali, _ okuma: KapiOkumasi) -> KapiDurumu {
        switch kural.tip {
        case .sayim:
            return okuma.mevcut >= kural.esik ? .acik : .kilitli
        case .takiliMi:
            // Sahip olmak yetmez: TAKILI olmak gerekir. Sayaç bunu taşır
            // (sunucu: userItemEquipment gameSlug='crypto' findFirst).
            return okuma.mevcut >= max(kural.esik, 1) ? .acik : .kilitli
        }
    }

    // ── Yasa 2 · SIFIR YOK ──────────────────────────────────────────────

    /// Sayaç metni. `sifirKelimesi` ZeroLaw'dan ÇAĞIRAN tarafından verilir —
    /// sözlük burada kopyalanmaz (ikinci sözlük = sessiz ayrışma).
    public static func sayacMetni(mevcut: Int, esik: Int, sifirKelimesi: String) -> String {
        guard mevcut > 0 else { return sifirKelimesi }
        return "\(mevcut)/\(max(esik, 1))"
    }

    // ── Yasa 3 · oran ───────────────────────────────────────────────────

    public static func oran(mevcut: Int, esik: Int) -> Double {
        guard esik > 0 else { return 0 }
        let ham = Double(max(mevcut, 0)) / Double(esik)
        return min(max(ham, 0), 1)
    }

    // ── Yasa 4 · KAZANILAN ≠ SATIN ALINAN ───────────────────────────────

    /// Kilitli satır NÖTR; açık satırın rengini KÖKEN belirler.
    /// `teslimEdilmis` için brandGold üreten bir dal YOKTUR.
    public static func token(durum: KapiDurumu, koken: AnahtarKokeni) -> String {
        guard durum == .acik else { return tokenKilitli }
        switch koken {
        case .kazanilmis:    return tokenKazanilmis
        case .teslimEdilmis: return tokenTeslimEdilmis
        case .yok:           return tokenKilitli
        }
    }

    // ── Yasa 5 · KİLİT GİZLENEMEZ ───────────────────────────────────────

    /// Girdideki HER kapı için bir satır döner. Süzgeç yok, `nil` yok:
    /// kilitli olan da tam metniyle, tam puntosuyla listede kalır.
    public static func satirlar(
        kurallar: [KapiKurali],
        okumalar: [String: KapiOkumasi],
        sifirKelimeleri: [String: String]
    ) -> [KapiSatiri] {
        kurallar.map { kural in
            let okuma = okumalar[kural.kimlik] ?? KapiOkumasi(mevcut: 0, koken: .yok)
            let d = durum(kural, okuma)
            return KapiSatiri(
                kimlik: kural.kimlik,
                durum: d,
                adAnahtari: kural.adAnahtari,
                anahtarAnahtari: kural.anahtarAnahtari,
                acilanAnahtari: kural.acilanAnahtari,
                nasilAnahtari: kural.nasilAnahtari,
                sayacMetni: sayacMetni(
                    mevcut: okuma.mevcut,
                    esik: kural.esik,
                    sifirKelimesi: sifirKelimeleri[kural.kimlik] ?? ""
                ),
                oran: oran(mevcut: okuma.mevcut, esik: kural.esik),
                tokenAdi: token(durum: d, koken: okuma.koken),
                a11yAnahtari: d == .acik ? a11yAcik : a11yKilitli
            )
        }
    }
}
