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
//  ═══ M1-B1 (2026-09-21) — HANGİ ÖLÇÜ TEMAYA BAĞLI, HANGİSİ DEĞİL ═══════
//  İki cins sabit var ve karıştırılmaları pahalı olurdu:
//
//    · EKRANIN FİZİĞİ   `altBarPayi` — bir kareden ölçüldü. Tema değişince
//                       alt bar 92pt'den 80pt'ye inmez. TEMASIZ kalır.
//    · TASARIM ROLÜ     kart köşesi, iç boşluk, rozet yüksekliği, ⓘ çapı,
//                       düğme/tuş köşesi — plan §0.3'ün rol kuralları.
//                       Tema BUNLARI değiştirir (`SKTema.olcu`).
//
//  Pro teması bugünkü ölçülerdir: kart köşesi 12 (ölçüm: `cornerRadius: 12`
//  17 çağrıyla dağılımın tepesi ve `cardStyle` varsayılanı), kart iç boşluğu
//  12 (ölçüm: `.padding(normalize(12))` 86 + `.padding(normalizeWidth(12))`
//  45 = 131 çağrı). Yani bugünkü ekranlarda hiçbir ölçü oynamaz.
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
    /// TEMASIZ: bu bir ekran ölçüsüdür (dosya başlığı).
    static let altBarPayi: CGFloat = 92

    /// Çip ve yaka köşesi (ray çipi, pil seçeneği, Mode anahtarı, GUIDE
    /// yakası). TEMASIZ ölçü; değer bugünkü 4 (DENETIM-M1B #16: ham sayı
    /// dört yerde yazılıydı, ad doğdu — ekranda hiçbir şey oynamaz).
    static let cipKosesi: CGFloat = 4

    /// Dokunma tabanı — bir parmağın güvenle bastığı en küçük boy (Apple HIG 44 pt).
    /// TEMASIZ ve ÖLÇEKSİZ: `normalize` ile çarpılmaz; SE'de küçülürse taban olmaktan çıkar.
    /// X60-C (548 çapraz #1–2): Pro'da Long/Short şeridi SE'de 34 pt, sekme dilimi 40 pt'ydi.
    static let dokunmaTabani: CGFloat = 44

    /// RAY SATIRI — SK kabuğunda üst çubuğun altındaki pil + çip satırının GÖRÜNEN boyu.
    /// M0: 36 + 1 px çizgi = 37 (X114-Ö1 kararı, X124-i). ÖLÇEKSİZ: SE'de küçülmez.
    /// Dokunma alanı bu değil, `dokunmaTabani` (44); ray kendi şekliyle ona ulaşır.
    static let rayYuksekligi: CGFloat = 37

    /// Sekme şeridinin kap payı (seçili hap ile kabın kenarı arası). ÖLÇEKSİZ.
    static let seritKapPayi: CGFloat = 2

    /// ŞERİT BOYU — yan yana tuş dizisi taşıyan yatay şeritlerin (aksiyon şeridi ·
    /// sekme şeridi) ORTAK dış boyu: 44 pt dilim + 2 × kap payı = 48 pt.
    /// Aksiyon şeridi bu boyu doğrudan alır, sekme şeridi dilim 44 + kap payıyla
    /// aynı boya varır. İki şerit alt alta durduğunda eşit görünür.
    static let seritBoyu: CGFloat = dokunmaTabani + 2 * seritKapPayi
    // ⚠ Etkin çip dolgusunun opaklığına (0,10) AD VERİLMEDİ (#16'nın ikinci
    //   yarısı): dolgu kanonla yazılır (`kap_zemini_guard` alfabesi —
    //   `Color.brandCyan.opacity(0.10)`); takma adlı yazım aynı malzemenin
    //   ikinci yazımı sayılır ve Z1'i 139 → 140 kırdı (2026-09-28, ölçüldü).

    // ── Temaya bağlı roller (SKTema.olcu) ─────────────────────────────────

    /// Yürürlükteki temanın ölçü seti.
    static var aktif: SKOlcu { TemaYonetici.olcu }

    /// Kart köşe yarıçapı. Pro 12 · ötekiler 8.
    static var kartKosesi: CGFloat { aktif.kartKosesi }
    /// Kart iç boşluğu (yoğun kartlar için `yogunKartIcBosluk`).
    static var kartIcBosluk: CGFloat { aktif.kartIcBosluk }
    /// Terminalin yoğun kartları.
    static var yogunKartIcBosluk: CGFloat { aktif.yogunKartIcBosluk }
    /// Birincil düğme köşesi.
    static var dugmeKosesi: CGFloat { aktif.dugmeKosesi }
    /// Aksiyon tuşu köşesi.
    static var tusKosesi: CGFloat { aktif.tusKosesi }
    /// Rozet yüksekliği.
    static var rozetYuksekligi: CGFloat { aktif.rozetYuksekligi }
    /// ⓘ dairesinin çapı.
    static var bilgiCapi: CGFloat { aktif.bilgiCapi }
}
