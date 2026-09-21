//
//  SKKlavyeDuzeni.swift
//  CryptoHighway · SK çekirdeği
//
//  KLAVYENİN SAF DÜZENİ — prototipin `KeyboardArt` verisi, arayüzsüz
//  ======================================================================
//
//  Uyanışta (M1-C) çizilecek klavye bir RESİM değil, bir DÜZENDİR: beş satır,
//  61 tuş, her tuşun birim genişliği ve o birimden türeyen yeri. Bu dosya
//  yalnız o veriyi taşır — hiçbir görünüm, hiçbir animasyon, hiçbir renk.
//  Çizen kod (SKKlavyeSanati, Canvas) M1-C'de ayrı doğar.
//
//  ═══ KAYNAK ═══════════════════════════════════════════════════════════════
//  `sk-prototype/src/components/keyboard/KeyboardArt.tsx` — sayılar oradan
//  ÖLÇÜLDÜ, elle kopyalanmadı: `tools/sk-cekirdek/referans-uret.mjs`
//  prototipin kendi kaynağını çalıştırıp JSON'a döküyor ve
//  `tools/numbers/sk_cekirdek_guard.py` bu dosyayı o JSON'la karşılaştırıyor.
//  Prototip değişirse nöbet kırmızı yanar; bir sayı burada sessizce çürüyemez.
//
//  ⚠ PİKSEL DEĞİL BİRİM. `birim = 56` bir ekran pikseli değil, düzenin kendi
//    ölçü birimidir; telefonda ölçeklenir. Oran korunur: `genislik` her zaman
//    `sutun × birim + 2 × kenar`.
//
//  ⚠ DALGA GECİKMESİ BİR TASARIM KARARIDIR, SÜS DEĞİL: uyanışta tuşlar
//    basılan tuştan başlayarak dalga hâlinde uyanır ve gecikme MESAFEYLE
//    orantılıdır (`round(uzaklık / birim × 55)` ms). Formül prototipin
//    kendi satırından okundu.
//

import Foundation

/// Düzendeki bir tuş — yalnız kimliği, yazısı ve birim genişliği.
public struct SKTus: Equatable, Sendable {
    /// `KeyQ`, `Space`, `ShiftLeft` … (DOM `event.code` ailesi; iki dünyada
    /// aynı ad kullanılsın diye prototipin kodları korundu).
    public let kod: String
    /// Tuşun üstünde yazan (boş olabilir — `Space`).
    public let etiket: String
    /// Birim genişlik: 1 = tek kare tuş, 6.25 = boşluk çubuğu.
    public let birim: Double
}

/// Yerleştirilmiş tuş — düzen koordinat sisteminde.
public struct SKYerlesikTus: Equatable, Sendable {
    public let kod: String
    public let etiket: String
    public let birim: Double
    public let x: Double
    public let y: Double
    public let genislik: Double
    public let yukseklik: Double
    public let merkezX: Double
    public let merkezY: Double
}

public enum SKKlavyeDuzeni {

    // MARK: - Ölçüler (prototip: U · GAP · PAD · COLS · CHIN)

    /// Tek tuş karesinin kenarı.
    public static let birim: Double = 56
    /// Tuşlar arası boşluk (yarısı her iki yana düşer).
    public static let bosluk: Double = 6
    /// Gövde kenar payı.
    public static let kenar: Double = 22
    /// Düzenin birim cinsinden genişliği.
    public static let sutun: Int = 15
    /// Tuşların altındaki gövde ("çene").
    public static let cene: Double = 44

    public static let genislik: Double = Double(sutun) * birim + kenar * 2
    public static let tuslarAlt: Double = kenar + Double(satirlar.count) * birim
    public static let yukseklik: Double = tuslarAlt + kenar + cene

    /// Uyanış dalgasının hız katsayısı (ms / birim uzaklık).
    public static let dalgaKatsayisi: Double = 55
    /// Basılan tuşun parlama süresi.
    public static let parlamaSuresiMs: Int = 110

    // MARK: - Satırlar

    private static func harfler(_ s: String) -> [SKTus] {
        s.map { SKTus(kod: "Key\($0)", etiket: String($0), birim: 1) }
    }

    private static func rakamlar(_ s: String) -> [SKTus] {
        s.map { SKTus(kod: "Digit\($0)", etiket: String($0), birim: 1) }
    }

    /// Beş satır, 61 tuş.
    public static let satirlar: [[SKTus]] = [
        [SKTus(kod: "Escape", etiket: "esc", birim: 1)]
            + rakamlar("1234567890")
            + [
                SKTus(kod: "Minus", etiket: "-", birim: 1),
                SKTus(kod: "Equal", etiket: "=", birim: 1),
                SKTus(kod: "Backspace", etiket: "del", birim: 2),
            ],
        [SKTus(kod: "Tab", etiket: "tab", birim: 1.5)]
            + harfler("QWERTYUIOP")
            + [
                SKTus(kod: "BracketLeft", etiket: "[", birim: 1),
                SKTus(kod: "BracketRight", etiket: "]", birim: 1),
                SKTus(kod: "Backslash", etiket: "\\", birim: 1.5),
            ],
        [SKTus(kod: "CapsLock", etiket: "caps", birim: 1.75)]
            + harfler("ASDFGHJKL")
            + [
                SKTus(kod: "Semicolon", etiket: ";", birim: 1),
                SKTus(kod: "Quote", etiket: "'", birim: 1),
                SKTus(kod: "Enter", etiket: "enter", birim: 2.25),
            ],
        [SKTus(kod: "ShiftLeft", etiket: "shift", birim: 2.25)]
            + harfler("ZXCVBNM")
            + [
                SKTus(kod: "Comma", etiket: ",", birim: 1),
                SKTus(kod: "Period", etiket: ".", birim: 1),
                SKTus(kod: "Slash", etiket: "/", birim: 1),
                SKTus(kod: "ShiftRight", etiket: "shift", birim: 2.75),
            ],
        [
            SKTus(kod: "ControlLeft", etiket: "ctrl", birim: 1.25),
            SKTus(kod: "AltLeft", etiket: "opt", birim: 1.25),
            SKTus(kod: "MetaLeft", etiket: "cmd", birim: 1.25),
            SKTus(kod: "Space", etiket: "", birim: 6.25),
            SKTus(kod: "MetaRight", etiket: "cmd", birim: 1.25),
            SKTus(kod: "AltRight", etiket: "opt", birim: 1.25),
            SKTus(kod: "ArrowLeft", etiket: "←", birim: 1.25),
            SKTus(kod: "ArrowRight", etiket: "→", birim: 1.25),
        ],
    ]

    // MARK: - Yerleşim

    /// Satırlardan türetilen yerleşim. Elle yazılmış koordinat YOKTUR:
    /// x satır içinde biriken birimden, y satır sırasından gelir.
    public static let tuslar: [SKYerlesikTus] = {
        var cikti: [SKYerlesikTus] = []
        for (satirIndeksi, satir) in satirlar.enumerated() {
            var birikenBirim: Double = 0
            for tus in satir {
                let x = kenar + birikenBirim * birim + bosluk / 2
                let y = kenar + Double(satirIndeksi) * birim + bosluk / 2
                birikenBirim += tus.birim
                let g = tus.birim * birim - bosluk
                let h = birim - bosluk
                cikti.append(
                    SKYerlesikTus(kod: tus.kod, etiket: tus.etiket, birim: tus.birim,
                                  x: x, y: y, genislik: g, yukseklik: h,
                                  merkezX: x + g / 2, merkezY: y + h / 2))
            }
        }
        return cikti
    }()

    public static let tusIndeksi: [String: SKYerlesikTus] =
        Dictionary(uniqueKeysWithValues: tuslar.map { ($0.kod, $0) })

    // MARK: - Uyanış dalgası

    /// Basılan tuştan yayılan dalganın tuş başına gecikmesi (ms).
    /// Bilinmeyen kaynak `Space` sayılır — prototipin davranışı budur.
    public static func dalgaGecikmeleriMs(kaynak: String = "Space") -> [String: Int] {
        let bas = tusIndeksi[kaynak] ?? tusIndeksi["Space"]!
        var cikti: [String: Int] = [:]
        cikti.reserveCapacity(tuslar.count)
        for t in tuslar {
            let dx = t.merkezX - bas.merkezX
            let dy = t.merkezY - bas.merkezY
            let uzaklik = (dx * dx + dy * dy).squareRoot()
            // Yön açık (`asagi_yuvarlama_guard`): prototipin `Math.round`u.
            cikti[t.kod] = Int((uzaklik / birim * dalgaKatsayisi).rounded(.toNearestOrAwayFromZero))
        }
        return cikti
    }

    // MARK: - Gövdeye kazınanlar

    /// Efsanevi ve Ancient Legendary klavyelerin gövdesine kazınan iki satır:
    /// **genesis block**ın alanları. Metin oyunun kurgusu değil, Bitcoin'in
    /// ilk bloğunun kendi verisidir.
    public static let kazima: [String] = [
        "nVersion=1  hashPrevBlock=00000000  nTime=1231006505  nBits=0x1d00ffff  nNonce=2083236893",
        "hashMerkleRoot=4a5e1e4baab89f3a32518a88c31bc87f618f76673e2cc77ab2127b7afdeda33b  reward=50",
    ]

    /// Gövdedeki çatlakların yolu (SVG path verisi; çizen kod M1-C'de).
    public static let catlaklar: [String] = [
        "M118 348 L150 300 L138 262 L184 210 L174 168 L212 128",
        "M702 22 L690 72 L732 112 L716 162 L760 214 L748 250",
        "M428 364 L452 322 L438 292 L480 262 L472 232",
    ]
}
