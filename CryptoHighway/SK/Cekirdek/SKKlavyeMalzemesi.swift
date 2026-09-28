//
//  SKKlavyeMalzemesi.swift
//  CryptoHighway · SK çekirdeği (M1-C3)
//
//  KLAVYENİN MALZEMESİ — kademe başına dokuz renk + uyanış ve flaş renkleri
//  ======================================================================
//
//  ═══ KAYNAK ═══════════════════════════════════════════════════════════════
//    · `sk-prototype/src/components/keyboard/tierPalette.ts` — yedi kademe +
//      efsane görünümü (`TIER_LOOK`, `LEGEND_LOOK`), her biri 8 renk + parlama.
//    · `sk-prototype/src/styles/keyboard.css` — `.kb.awake` (uyanış) ve
//      `.kb .key.flash` (aynı kare basış) kuralları + geçiş süreleri.
//    · `KeyboardArt.tsx` — flaş katmanının dolgusu (`flashlayer`).
//
//  ═══ NEDEN DİZE, NEDEN ÇEKİRDEKTE ═════════════════════════════════════════
//  Emsal `SKTema.swift`: hex'ler DİZE tablosunda durur, renk görünümde
//  `Color(hex: malzeme.alan)` ile kurulur (DINAMIK sınıfı — `rdl_token_guard`
//  literal mandalı artmaz). Tablo `kanon_hex_guard` ve `kanon_disi_hex_guard`
//  için KANONDUR. Dosya SwiftUI'sız olduğu için `sk_cekirdek_guard`ın swiftc
//  harness'ine girer ve prototiple ALAN ALAN eşlenir (bölüm `malzeme`).
//
//  ⚠ `describe` cümleleri TAŞINMADI: oyuncunun okuduğu metindir ve dil
//    katmanına aittir (`SKUyanisVuruslari`nın etiket kararıyla aynı gerekçe).
//

import Foundation

/// Bir kademenin görünümü — prototipin `TierLook`u (renkler `#`sız, büyük harf).
public struct SKKlavyeGorunumu: Equatable, Sendable {
    public let kasaUst: String      // caseTop
    public let kasaAlt: String      // caseBottom
    public let kasaKenar: String    // caseEdge
    public let kapak: String        // cap
    public let kapakKenar: String   // capEdge
    public let canak: String        // dish
    public let harf: String         // legend
    public let parlama: String      // glow
    public let parlamaTabani: Double // glowBase
}

/// Uyanık klavyenin renkleri (`.kb.awake` — standard ve paragon).
public struct SKKlavyeUyanik: Equatable, Sendable {
    public let kapakKenar: String       // .keycap stroke
    public let canak: String            // .dish fill
    public let harf: String             // .legend fill
    public let paragonKasaKenar: String // .tier-paragon .case stroke
    public let standardParlama: Double  // --glow-base (standard)
    public let paragonParlama: Double   // --glow-base (paragon)
}

/// Aynı kare basış (`.kb .key.flash`) ve flaş katmanı (`.flashlayer`).
public struct SKKlavyeFlas: Equatable, Sendable {
    public let kapak: String
    public let kapakKenar: String
    public let canak: String
    public let harf: String
    public let katman: String
    public let katmanOpaklik: Double    // kb-flash 0%
}

/// Prototipin `Tier`ı — sıra `TIER_LOOK` sırası.
public enum SKKlavyeKademesi: String, CaseIterable, Sendable {
    case standard
    case paragon
    case ancient
    case legendary
    case ancientLegendary = "ancient-legendary"
    case primal
    case pal
}

public enum SKKlavyeMalzemesi {

    public static func gorunum(_ k: SKKlavyeKademesi) -> SKKlavyeGorunumu {
        switch k {
        case .standard:
            return SKKlavyeGorunumu(kasaUst: "2C2822", kasaAlt: "1F1C18", kasaKenar: "3A352D",
                                    kapak: "3B362E", kapakKenar: "2A2620", canak: "433D34",
                                    harf: "6B6255", parlama: "FFB000", parlamaTabani: 0)
        case .paragon:
            return SKKlavyeGorunumu(kasaUst: "2F2A24", kasaAlt: "1C1915", kasaKenar: "B3A07A",
                                    kapak: "342F29", kapakKenar: "6F624A", canak: "3C362F",
                                    harf: "A08B62", parlama: "FFB000", parlamaTabani: 0.25)
        case .ancient:
            return SKKlavyeGorunumu(kasaUst: "24262A", kasaAlt: "121315", kasaKenar: "5B5E63",
                                    kapak: "26282C", kapakKenar: "45484D", canak: "2E3034",
                                    harf: "E8C27A", parlama: "FFC766", parlamaTabani: 0.42)
        case .legendary:
            return SKKlavyeGorunumu(kasaUst: "2C2924", kasaAlt: "17140F", kasaKenar: "8C7446",
                                    kapak: "2A2620", kapakKenar: "6E5A36", canak: "332D24",
                                    harf: "FFCF70", parlama: "FFB000", parlamaTabani: 0.34)
        case .ancientLegendary:
            return SKKlavyeGorunumu(kasaUst: "161615", kasaAlt: "0B0B0A", kasaKenar: "6B5A38",
                                    kapak: "1B1A18", kapakKenar: "4D4130", canak: "22201C",
                                    harf: "FFD98F", parlama: "FFBE3D", parlamaTabani: 0.58)
        case .primal:
            return SKKlavyeGorunumu(kasaUst: "1C130E", kasaAlt: "0E0907", kasaKenar: "7A3A1C",
                                    kapak: "20160F", kapakKenar: "5C2F18", canak: "281B12",
                                    harf: "FF9A4D", parlama: "FF7A1F", parlamaTabani: 0.36)
        case .pal:
            return SKKlavyeGorunumu(kasaUst: "140C08", kasaAlt: "070403", kasaKenar: "FF5A1F",
                                    kapak: "1A0F09", kapakKenar: "A8431A", canak: "231208",
                                    harf: "FFD27A", parlama: "FF5A1F", parlamaTabani: 0.72)
        }
    }

    /// Tek Satoshi's Keyboard (`LEGEND_LOOK`).
    public static let efsane = SKKlavyeGorunumu(kasaUst: "1B1406", kasaAlt: "0B0803", kasaKenar: "FFD27A",
                                                kapak: "15100A", kapakKenar: "FFB000", canak: "1F170B",
                                                harf: "FFF1C9", parlama: "FFC233", parlamaTabani: 0.85)

    public static let uyanik = SKKlavyeUyanik(kapakKenar: "FFB000", canak: "2A2112", harf: "FFB000",
                                              paragonKasaKenar: "D9C08A",
                                              standardParlama: 0.5, paragonParlama: 0.4)

    /// 🔴 KARAR h.54 (Reader 2026-09-24: *"focus temasındaki gibi istiyorum
    /// hepsini"*) — uyanık klavye HER TEMADA M0'nun Focus görünümüyle çizilir:
    /// kapak kenarı ve harf koyu (#111111), çanak açık gri (#D4D4D4 — M0'da
    /// `color-mix(vurgu %18, zemin)` Focus'ta), parlama amber 0,5. Değerler
    /// M0 taslağından ÖLÇÜLDÜ (computed style, KeyG, `awake`).
    /// ⚠ `uyanik` (üstte) PROTOTİPİN değeridir ve `sk_cekirdek_guard`
    ///   eşliğinde kalır — port ölçüsü bozulmasın. Ekran BUNU okur.
    public static let uyanikKarar = SKKlavyeUyanik(kapakKenar: "111111", canak: "D4D4D4", harf: "111111",
                                                   paragonKasaKenar: "D9C08A",
                                                   standardParlama: 0.5, paragonParlama: 0.4)

    public static let flas = SKKlavyeFlas(kapak: "FFB000", kapakKenar: "FFD27A", canak: "FFC233",
                                          harf: "0A0806", katman: "FFD27A", katmanOpaklik: 0.9)

    // ── Geçiş süreleri (ms) — keyboard.css ───────────────────────────────
    /// `.keycap` / `.dish` / `.legend` fill-stroke geçişi (gecikme = dalga).
    public static let kapakGecisMs: Int = 420
    /// `.case` stroke geçişi.
    public static let kasaGecisMs: Int = 600
    /// `.glowlayer` opaklık geçişi.
    public static let parlamaGecisMs: Int = 500
    /// `kb-flash` — flaş katmanının sönmesi.
    public static let flasKatmaniMs: Int = 900
    /// `.key.flash` basış çökmesi (px, `translate3d(0, 3px, 0)`).
    public static let basisCokmesi: Double = 3
    /// `.key` transform geçişi — flaş bitince tuşun geri kalkışı (`90ms ease-out`).
    public static let tusKalkisMs: Int = 90

    // ── Isı (`setHeat`, −1…1) — keyboard.css `.glowlayer` / `.emberlayer` ─
    /// Kârda parlama artışı: `+ var(--heat-pos) * 0.45`.
    public static let isiParlamaArtisi: Double = 0.45
    /// Zararda parlama azalışı: `− var(--heat-neg) * 0.25`.
    public static let isiParlamaAzalisi: Double = 0.25
    /// Köz katmanı eşiği ve çarpanı: `max(0, heat-pos − 0.5) * 1.3`.
    public static let kozEsigi: Double = 0.5
    public static let kozCarpani: Double = 1.3
    /// Köz katmanının dolgusu (`KeyboardArt.tsx` emberlayer `#ff5a1f`).
    public static let koz = "FF5A1F"
}

// MARK: - Parçacık boyası (M1-C4)

/// Kutlama parçacıklarının BOYASI — prototipin `fx/particles.tsx` kare
/// döngüsünün çizim yarısı (fizik yarısı `SKParcacikFizigi`nde). Aynı dosyada
/// durmasının sebebi aynı: hex'ler DİZE tablosunda, iki hex nöbetinin
/// kanonu, `sk_cekirdek_guard` bölüm `parcacik.boya` ile alan alan eşli.
/// ⚠ `k` = kalan ömür oranı (`SKParcacikFizigi.kalanOran`).
public struct SKParcacikBoyasi: Equatable, Sendable {
    // köz — `k > esik ? sıcak : soğuk`, gölge bulanık, opaklık `k·(taban + rnd·oynak)`
    public let kozSicak: String
    public let kozSoguk: String
    public let kozGolge: String
    public let kozEsik: Double
    public let kozBulanik: Double
    public let kozOpaklikTaban: Double
    public let kozOpaklikOynak: Double
    // kıvılcım — hızın tersine `iz` kare boyunca çizgi, kalınlık = boy
    public let kivilcim: String
    public let kivilcimGolge: String
    public let kivilcimBulanik: Double
    public let kivilcimIz: Double
    // tuş konfetisi — opaklık `min(1, k·çarpan)`, köşeli kare + harf
    public let tusOpaklikCarpani: Double
    public let tusZemin: String
    public let tusKenar: String
    public let tusKenarKalinlik: Double
    public let tusKose: Double
    public let tusHarf: String
    public let tusHarfOrani: Double
    // buhar — opaklık `k·oran`, yarıçap `boy·(taban − k·çarpan)`
    public let buharOpaklik: Double
    public let buhar: String
    public let buharTaban: Double
    public let buharCarpan: Double
}

public extension SKParcacikBoyasi {
    static let prototip = SKParcacikBoyasi(
        kozSicak: "FFB000", kozSoguk: "FF5A1F", kozGolge: "FF8A00",
        kozEsik: 0.5, kozBulanik: 8, kozOpaklikTaban: 0.6, kozOpaklikOynak: 0.4,
        kivilcim: "FFD27A", kivilcimGolge: "FFB000", kivilcimBulanik: 6, kivilcimIz: 2,
        tusOpaklikCarpani: 1.5, tusZemin: "1A140C", tusKenar: "FFB000",
        tusKenarKalinlik: 1.5, tusKose: 3, tusHarf: "FFB000", tusHarfOrani: 0.55,
        buharOpaklik: 0.18, buhar: "D9D2C5", buharTaban: 1.6, buharCarpan: 0.6)
}

// MARK: - Doku (M2 · I3-i)

/// Keyframe noktası: `oran` 0…1 (yüzde/100), `deger` opaklık.
public struct SKKareNoktasi: Equatable, Sendable {
    public let oran: Double
    public let deger: Double
    public init(_ oran: Double, _ deger: Double) { self.oran = oran; self.deger = deger }
}

/// KADEMENİN DOKUSU — renk DIŞINDA kalan malzeme: aşınma, kazıma, çatlak,
/// dikiş, filtreler ve nefes eğrileri. Çizim (`SK/Klavye/SKKlavyeDokusu`)
/// sayı taşımaz; her sayı burada, prototipteki adıyla, `sk_cekirdek_guard`
/// bölüm `malzeme.doku` ile alan alan eşli. Kaynak: `KeyboardArt.tsx`
/// (`ENGRAVED`, `CRACKS`, `wear`, `seams`, `glow`/`soft`, köz sızıntısı) ·
/// `keyboard.css` (`.engrave*`, `.cracks`, `.seams`) · `app.css`
/// (`@keyframes heartbeat` · `ember-flicker`).
/// ⚠ Kazıma satırları oyuncuya okunan METİN değil, metalin deseni (genesis
///   bloğunun alanları) — dil katmanına girmez.
public enum SKKlavyeDokuVerisi {
    // ── Filtreler (`<filter>` stdDeviation) ──────────────────────────────
    public static let parlamaBulanik: Double = 9      // glow
    public static let yumusakBulanik: Double = 2.4    // soft

    // ── Ancient aşınma (`<pattern id="wear">`) ──────────────────────────
    public static let asinmaAdimi: Double = 18
    public static let asinmaAcisi: Double = 28
    public static let asinmaKalinlik: Double = 0.6
    public static let asinmaOpaklik: Double = 0.05
    public static let asinma = "FFFFFF"

    // ── Kazıma (Legendary · Ancient Legendary) ───────────────────────────
    public static let kazima = [
        "nVersion=1  hashPrevBlock=00000000  nTime=1231006505  nBits=0x1d00ffff  nNonce=2083236893",
        "hashMerkleRoot=4a5e1e4baab89f3a32518a88c31bc87f618f76673e2cc77ab2127b7afdeda33b  reward=50",
    ]
    public static let kazimaPunto: Double = 11        // .engrave font-size
    public static let kazimaAralikEm: Double = 0.06   // .engrave letter-spacing
    public static let kazimaParilti: Double = 0.7     // .engrave-glow
    public static let kazimaPariltiAL: Double = 1     // .tier-ancient-legendary .engrave-glow

    // ── Çatlak (Primal · PAL) — SVG `d` dizeleri birebir ─────────────────
    public static let catlaklar = [
        "M118 348 L150 300 L138 262 L184 210 L174 168 L212 128",
        "M702 22 L690 72 L732 112 L716 162 L760 214 L748 250",
        "M428 364 L452 322 L438 292 L480 262 L472 232",
    ]
    public static let catlakPariltiKalinlik: Double = 7
    public static let catlakCekirdek = "FFD27A"
    public static let catlakCekirdekKalinlik: Double = 2

    // ── PAL dikişleri (`.seams`) ─────────────────────────────────────────
    public static let dikis = "FF6A1F"
    public static let dikisTasma: Double = 2          // x = PAD − 2
    public static let dikisKose: Double = 10          // rx

    // ── Nefes eğrileri (`app.css`; her aralıkta `ease-in-out`) ───────────
    public static let kalpAtisiMs = 1_150
    public static let kalpAtisi: [SKKareNoktasi] = [
        .init(0, 0.35), .init(0.12, 1), .init(0.24, 0.5), .init(0.36, 0.95), .init(0.60, 0.4), .init(1, 0.35),
    ]
    public static let korTitremesiMs = 1_600
    public static let korTitremesi: [SKKareNoktasi] = [
        .init(0, 0.75), .init(0.30, 1), .init(0.55, 0.6), .init(0.80, 0.95), .init(1, 0.75),
    ]

    // ── PAL köz sızıntısı (`useEffect`: `setInterval(…, 380)`, güç 0,6) ──
    public static let korSizintisiMs = 380
    public static let korSizintisiGucu: Double = 0.6
}
