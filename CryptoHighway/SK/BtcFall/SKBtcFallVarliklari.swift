//
//  SKBtcFallVarliklari.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · BTC FALL sanatı ve dünya ölçüleri (I5-e)
//
//  ═══ KAYNAK — Unity `ch-repos/CryptoHighwayMergeFall` (salt okundu) ═══════
//  Sayıların hepsi Unity'den ÖLÇÜLDÜ; hiçbiri ayar değil (KARAR 10, §9 D8):
//   · kademe ölçeği = prefab kök `m_LocalScale` (`Tier_N_MergeItem.prefab`,
//     hedef 6850709917300389754); çarpışma yarıçapı 0,5 × ölçek, kütle 2 ×
//     ölçek (`MergeItem.Awake`);
//   · görsel ölçek = `MergeVisual` (hedef 6803422846867693358; T2–T4 tabanın
//     0,7'si — web eşi T2'yi 0,8 yazıyor, prefab'da geçersiz kılma yok);
//   · logo = `MergeVisual`ın sprite'ı (renderer 2868818669695188711). Prefab'
//     larda ikinci bir sprite geçersiz kılması var (3987617867587873116) ama o
//     renderer tabanda YOK; T1/T2 için "DOGE/MATIC" o ölü satırdan okunmuş.
//     Ekranda çizilen: T1 PEPE · T2 DOGE · T3 USDT · T4 XRP · T5 NEO ·
//     T6 SOL · T7 ETH · T8 BTC · T9 PIX. (`SKBtcFallKurali.kademeler.art`
//     sunucuyla eşlik taşır; ona dokunulmadı — sözleşme borcu, DURUM.)
//   · sahne `MergeFall.unity`: kamera perspektif FOV 60, z −10, y 1; Container
//     y −0,3, kutu ölçeği (0,65 × sx, 0,7); `HorizontalScreenScaler` dolgu 0,5,
//     başvuru genişliği 6; duvarlar (±3,8, −0,8) 0,5 × 8,930582; taban
//     (0, −5,1) 9 × 0,5; sensör (0, 4,35) 8 × 0,2; doğum (0, 5,35) uçlar ±3,9;
//     açılış alanı (0, −1) + (0, 0,7960152), 6 × 4,59203, dolgu 0,25;
//     kutu dışı y −5, 20 × 1.
//  Logolar 2048² sprite'ın ortak 1560² diskine kırpıldı (bütün logoların
//  saydam olmayan kutusu bunun içinde, ölçüldü) → çizim boyu × 1560/2048.
//
//  ⚠ Marka adı OYUNCU METNİNDE geçmez; yalnız sanattır (`sk_kurgusal_ad`).
//

import SpriteKit
import SwiftUI
import UIKit

enum SKBtcFallVarlik {
    /// Kök ölçek (prefab), T1…T9.
    static let olcek: [CGFloat] = [0.6, 0.8, 0.95, 1.15, 1.45, 1.8, 2.2, 2.6, 3.1]
    /// `MergeVisual` ölçeği, T1…T9.
    static let gorsel: [CGFloat] = [0.7, 0.7, 0.7, 0.7, 0.7, 0.68, 0.66, 0.66, 0.66]
    /// 2048² sprite içinden kırpılan disk karesi.
    static let kirpma: CGFloat = 1560.0 / 2048.0

    static func i(_ k: Int) -> Int { min(8, max(0, k - 1)) }
    /// Çarpışma yarıçapı (birim).
    static func yaricap(_ k: Int) -> CGFloat { 0.5 * olcek[i(k)] }
    /// Kütle (Unity `rb.mass = localScale.x × 2`).
    static func kutle(_ k: Int) -> CGFloat { 2 * olcek[i(k)] }
    /// Sprite'ın yarı genişliği (Unity `ItemRadius = spriteRenderer.bounds.extents.x`).
    static func spriteYaricapi(_ k: Int) -> CGFloat { gorsel[i(k)] * olcek[i(k)] }
    /// Kırpılmış logonun çizim kenarı (birim).
    static func cizimBoyu(_ k: Int) -> CGFloat { 2 * spriteYaricapi(k) * kirpma }

    static func logoAdi(_ k: Int) -> String { "BtcFallT\(i(k) + 1)" }
    /// `ItemDataSO.tierColor` (renk seti — kodda hex yok), T1…T9.
    static let kademeRenkleri: [UIColor?] = [
        UIColor(Color("BtcFallRenkT1")), UIColor(Color("BtcFallRenkT2")), UIColor(Color("BtcFallRenkT3")),
        UIColor(Color("BtcFallRenkT4")), UIColor(Color("BtcFallRenkT5")), UIColor(Color("BtcFallRenkT6")),
        UIColor(Color("BtcFallRenkT7")), UIColor(Color("BtcFallRenkT8")), UIColor(Color("BtcFallRenkT9")),
    ]
    static func renk(_ k: Int) -> UIColor { kademeRenkleri[i(k)] ?? .clear }
    /// Sahne renkleri (Unity sahne/prefab değerleri): tehlike (1,0,0,0,8) ·
    /// kılavuz beyaz · seçim halkası beyaz · seçildi yeşil.
    static let tehlikeRengi = UIColor(Color("BtcFallTehlike")) ?? .clear
    static let kilavuzRengi = UIColor(Color("BtcFallKilavuz")) ?? .clear
    static let secimRengi = UIColor(Color("BtcFallSecim")) ?? .clear
    static let secildiRengi = UIColor(Color("BtcFallSecildi")) ?? .clear

    // ── Dokular: tek seferlik yükleme, ölçülen bellek ─────────────────────
    @MainActor static let dokular: [SKTexture] = (1...9).map { SKTexture(imageNamed: logoAdi($0)) }
    @MainActor static let kutu = SKTexture(imageNamed: "BtcFallKutu")
    @MainActor static let ustCizgi = SKTexture(imageNamed: "BtcFallKutuUstCizgi")

    /// Sahnenin dokularının çözülmüş (RGBA8) bellek toplamı, MB.
    @MainActor static var dokuBellegiMB: Double {
        let hepsi = dokular + [kutu, ustCizgi]
        let bayt = hepsi.reduce(0.0) { t, d in
            guard let g = d.cgImage() as CGImage? else { return t }
            return t + Double(g.width * g.height * 4)
        }
        return bayt / 1_048_576
    }
}

/// Unity dünyası — birim cinsinden, y yukarı.
struct SKBtcFallDunya {
    /// Kamera düzlemi yarı yüksekliği: 10 · tan(30°).
    static let yariYukseklik: CGFloat = 10 * tan(30 * .pi / 180)
    static let kameraY: CGFloat = 1
    /// Görünen pencerenin dikey kesiti: tabanın altı → doğum noktasının üstü.
    /// (Unity'de bunun dışı HUD'du; burada HUD ve güçler SwiftUI'da.)
    static let pencereAlt: CGFloat = -4.3
    static let pencereUst: CGFloat = 4.25

    let sx: CGFloat
    let yariGenislik: CGFloat
    let duvarIc: CGFloat, duvarDis: CGFloat, duvarUst: CGFloat, duvarAlt: CGFloat
    let tabanUst: CGFloat, tabanAlt: CGFloat, tabanYari: CGFloat
    let sensorY: CGFloat, sensorYariG: CGFloat, sensorYariY: CGFloat
    let dogumY: CGFloat, dogumUc: CGFloat
    let alanMinX: CGFloat, alanMaxX: CGFloat, alanMinY: CGFloat, alanMaxY: CGFloat
    let disariUst: CGFloat
    let kutuMerkezY: CGFloat, kutuG: CGFloat, kutuY: CGFloat
    let ustCizgiMerkezY: CGFloat, ustCizgiG: CGFloat, ustCizgiY: CGFloat
    let kutuKirpMerkezY: CGFloat, kutuKirpG: CGFloat, kutuKirpY: CGFloat

    /// `oran` = ekran genişlik / yükseklik (Unity kamerası ekranın kendisiydi).
    init(oran: CGFloat) {
        let ekranG = 2 * Self.yariYukseklik * oran
        sx = (ekranG - 0.5) / 6
        yariGenislik = Self.yariYukseklik * oran
        let bx = 0.65 * sx, by: CGFloat = 0.7, cy: CGFloat = -0.3
        let duvarMX = 3.8 * bx, duvarYG = 0.25 * bx
        duvarIc = duvarMX - duvarYG
        duvarDis = duvarMX + duvarYG
        let duvarMY = -0.8 * by + cy, duvarYY = 4.465291 * by
        duvarUst = duvarMY + duvarYY
        duvarAlt = duvarMY - duvarYY
        let tabanMY = -5.1 * by + cy
        tabanUst = tabanMY + 0.25 * by
        tabanAlt = tabanMY - 0.25 * by
        tabanYari = 4.5 * bx
        sensorY = 4.35 * by + cy
        sensorYariG = 4 * bx
        sensorYariY = 0.1 * by
        dogumY = 5.35 * by + cy
        dogumUc = 3.9 * bx
        let alanMY = (-1 + 0.7960152) * by + cy
        alanMinX = -3 * bx + 0.25
        alanMaxX = 3 * bx - 0.25
        alanMinY = alanMY - 2.296015 * by + 0.25
        alanMaxY = alanMY + 2.296015 * by - 0.25
        disariUst = -5 + 0.5
        kutuMerkezY = cy
        kutuG = 10.24 * bx
        kutuY = 15.36 * by
        // Kırpılmış kutu (piksel kutusu x 3…1012, y 109…1502 / 1024×1536; 100 px = 1 birim).
        kutuKirpG = 10.09 * bx
        kutuKirpY = 13.93 * by
        kutuKirpMerkezY = cy + ((7.68 - 1.09) - 13.93 / 2) * by
        // Üst çizgi (x 184…838, y 404…476).
        ustCizgiG = 6.54 * bx
        ustCizgiY = 0.72 * by
        ustCizgiMerkezY = cy + (7.68 - 4.04 - 0.36) * by
    }

    var pencereGenislik: CGFloat { 2 * yariGenislik }
    var pencereYukseklik: CGFloat { Self.pencereUst - Self.pencereAlt }
    var pencereOrani: CGFloat { pencereGenislik / pencereYukseklik }
    /// Defterin `x`i: kutu genişliğinde 0…1.
    func defterX(_ x: CGFloat) -> Double { Double((x + duvarIc) / (2 * duvarIc)) }

    /// Cihaz ekranının oranı (dikey).
    @MainActor static var cihazOrani: CGFloat {
        let ekran = (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.screen.bounds.size
            ?? CGSize(width: 393, height: 852)
        return min(ekran.width, ekran.height) / max(ekran.width, ekran.height)
    }
}
