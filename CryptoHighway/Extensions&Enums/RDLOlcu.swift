//
//  RDLOlcu.swift
//  CryptoHighway
//
//  RDL ÖLÇÜ SABİTLERİ — kareyle ölçülmüş, tahminle konmamış
//  ========================================================
//
//  🔴 NEDEN DOĞDU (2026-09-13, G-serisi · G9):
//  `karne/probe/inventory-alt.png` — sayfanın DİBİ — şunu gösterdi:
//  "OPEN QUANTUM REFOR…" tuşu yüzen alt sekme barının ALTINDA kalıyor ve
//  yazısı kesiliyor. Sayfa artık kaydırılamıyor, yani oyuncu o tuşa
//  **ulaşamıyor**. Bir boş-durum kapısının kendisi ulaşılamaz hâle gelmişti.
//
//  Sebep ölçüldü: kaydırılan içeriğin altına `normalizeHeight(60)` payı
//  konuyordu ve bu sayı depoda **17 yerde elle** yazılıydı; hiçbir yerde
//  adı yoktu. `kanon_hex_guard`ın renklerde yakaladığı desenin aynısı —
//  tek kaynağı olmayan bir sabit sessizce çürür.
//
//  ⚠ VE 17'NİN HEPSİ AYNI İŞİ YAPMIYORDU (ham sayı sınıflandırılmadan
//    kullanılmaz): 5'i tuş yüksekliği ya da ÜST boşluktu, 12'si alt-bar
//    payıydı. Kör bir arama-değiştirme, tuşları da büyütürdü.
//
//  ═══ ÖLÇÜM (tahmin değil) ═══════════════════════════════════════════════
//  `karne/probe/*.png` 414×900 · alt bar pilinin ÜST kenarı y ≈ 818
//      900 − 818 = 82pt   ← pilin kapladığı dikey alan (alt boşluk dahil)
//      + 10pt nefes payı
//      = 92pt
//  Eski değer 60pt idi: **22pt eksik**, ve tam o kadarı kesiliyordu.
//
//  ⚠ BU SAYI BİR EKRAN ÖLÇÜSÜDÜR, BİR TASARIM TERCİHİ DEĞİL. Alt bar
//    taşınır ya da yeniden boyutlanırsa bu sabit ESKİR; o gün kare yeniden
//    ölçülüp burası güncellenir. Sabitin adı olması, onu ölçümsüz
//    değiştirilebilir yapmaz.
//

import CoreGraphics

/// RDL ölçü sabitleri — hepsi kareyle ölçülmüştür.
enum RDLOlcu {
    /// Yüzen alt sekme barının altında kalan içeriği kurtaran dip payı.
    ///
    /// Kaydırılabilir her yüzeyin SONUNA konur:
    /// `.padding(.bottom, normalizeHeight(RDLOlcu.altBarPayi))`
    ///
    /// Ölçüm: pil üst kenarı y≈818 / 900 ⇒ 82pt + 10pt nefes = 92pt.
    static let altBarPayi: CGFloat = 92
}
