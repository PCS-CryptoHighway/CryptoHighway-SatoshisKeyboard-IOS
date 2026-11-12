//
//  SKTema.swift
//  CryptoHighway
//
//  DOKUZ TEMA — rol tablosu, ölçümle (M1-B1, 2026-09-21)
//  ====================================================
//
//  🔴 NEDEN DOĞDU: 2.0'ın kabuğu dokuz temayla doğuyor (plan §0.3
//  "Temalar"), ama iOS tarafında bir tema KAVRAMI yoktu: renk, punto ve
//  ölçü sabitleri tek bir görünüm için yazılmıştı. Bir tema anahtarı
//  eklemenin tek yolu 700'den fazla çağrı yerini elle dolaşmaktı.
//
//  ⚠ BU DOSYA HİÇBİR ŞEYİ GÖRÜNTÜLEMEZ VE `Color(hex:)` ÇAĞIRMAZ.
//    Renkler burada DİZE olarak durur; `Color`a çevirme işi kanon
//    dosyasında (`Color.swift`) yapılır. Sebep bir tercih değil bir KAPI:
//    `rdl_token_guard` kanon DIŞINDAKİ her `Color(hex: "…")` çağrısını borç
//    sayar. Paleti burada `Color`a çevirseydik tek hamlede ~130 yeni borç
//    yazmış olurduk — yasayı kurarken yasayı çiğnemek.
//
//  ═══ DEĞERLER NEREDEN GELDİ (hiçbiri uydurulmadı) ══════════════════════
//
//  · SEKİZ TEMA (Default · Simple · Focus · V · Highway · Phosphor · Dōjō ·
//    Ledger): M0 taslak sayfasının CSS'inden ÖLÇÜLDÜ —
//    `M0/m0/ch-sk-m0.html` içindeki `.dev[data-theme=<ad>]` blokları.
//    Default teması ayrıca sitenin kendi token'larıdır
//    (`Server/src/features/app/site.shell.ts` `:root` bloğu: --bg #031822,
//    --panel #0a2230, --cyan #2DD4A8, --amber #FFC24B, --text #dbe7ee,
//    --muted #7d95a3) — ikisi bire bir aynı çıktı, ölçüm iki kaynakla
//    çaprazlandı.
//
//  · PRO TEMASI: **bugünkü iOS görünümünün kendisi**. Web'deki "Pro"
//    yaklaşıklığı DEĞİL (o, App Store karesine bakarak yapılmış bir
//    tahmindi: #061a24/#0b2431). Buradaki değerler depodan ölçüldü:
//    asset kataloğu (`Assets.xcassets/Colors/*.colorset`) ve `Color.swift`
//    kanon token'ları. Kabul ölçütü bunu şart koşuyor: "Pro teması
//    bugünkü görünümün kendisidir" — yani Pro'da hiçbir piksel oynamaz.
//
//  · ROL ADLARI: M0 tema tahtasının on dört rolü (`M0/build/theme-tokens.js`
//    ROLES dizisi): zemin · kart · girdi · çizgi · metin · soluk · vurgu ·
//    kazanç · veri · zarar · amber · kor · menekşe · vurgu üstü.
//
//  ⚠ AÇIK HÜKÜM (Reader'a): **açılış teması hangisi olacak?** Bugün
//    varsayılan `.pro`dur, çünkü bu katman görünümü DEĞİŞTİRMEMELİ; plan
//    ise lansmanda ilk seçicide Default + Simple diyor (§0.3 "Temalar").
//    Anahtar Ayarlar'a M1-B4'te giriyor; o güne kadar varsayılan `.pro`
//    kalır. Karar gelmeden değiştirilmez.
//
//  ⚠ AÇIK HÜKÜM h.47 (plan §0.4): Default temada KAZANÇ rengi. M0
//    tablosunun kuralı "gain yoksa vurgu" olduğu için burada Default'un
//    kazancı vurguyla (mint #2DD4A8) aynıdır. Bugünkü CH'nin kazancı
//    #10B981'dir ve o Pro temasında aynen durur. Hüküm gelince değişecek
//    tek satır `SKPalet.varsayilan.kazanc`tır.
//

import CoreGraphics
import SwiftUI

// MARK: - Yazı aileleri
//
// ⚠ PAKETTE YALNIZ İKİ AİLE VAR (ölçüldü 2026-09-21: `Info.plist`
//   `UIAppFonts` 18 kayıt, hepsi Inter; mono sistemden gelir). Taslağın
//   yazı presetleri altı aile daha istiyor (JetBrains Mono · Cinzel ·
//   Share Tech Mono · VT323 · Chakra Petch · Orbitron · IBM Plex Mono ·
//   Cormorant Garamond) ve BUNLAR PAKETTE YOK. Font eklemek bir boyut ve
//   telif kararıdır, sessizce yapılmaz. Bu yüzden her preset en yakın
//   MEVCUT aileye düşer ve eksik olanın adı `eksikAile`de YAZILI kalır —
//   "ölçülemeyen şey ölçülemedi yazılır" kuralının yazı karşılığı.
enum SKYaziAilesi {
    /// SF Mono (sistem, `design: .monospaced`) — RDL'nin HUD/etiket katmanı.
    case sfMono
    /// Inter (pakette, 18 kesim) — gövde ve başlık.
    case inter
    /// SF Pro (sistem sans, `Font.system`) — Simple ve Focus'un tek ailesi.
    /// KARAR 2026-09-21 "sistem yazısı" (DENETIM-M1B #18, M1-E · E-0): açık
    /// temalar pakete font eklemeden sistemin sans'ını kullanır. Dynamic Type
    /// ile ölçekli (`Font.sistemOlcekli`). Serif DEĞİL — aşağıdaki not aynen.
    case sistem

    /// Ailenin gerçek adı (özel ad, çevrilmez).
    var ad: String {
        switch self {
        case .sfMono: return "SF Mono"
        case .inter:  return "Inter"
        case .sistem: return "SF Pro"
        }
    }
}

// ⚠ SİSTEM SERİFİ BİLEREK YOK. İlk yazımda `sistemSerif` vardı (V ve
//   Ledger'ın başlıkları için) ve `tipografi_alfabesi_guard` T4'ü kırdı:
//   düz `.system` ile yazılan METİN sayısı 5 → 6. Nöbet haklıydı — pakette
//   serif olmadığı için o dal marka sesine ÜÇÜNCÜ bir alfabe sokuyordu, üstelik
//   bugün hiçbir çağrısı olmayan bir yol için. Serif, fontuyla birlikte gelir
//   (M1-E, font kararı Reader'ın); o güne kadar eksikliği `eksikAile`de YAZILI.

/// Bir temanın yazı üçlüsü: gövde · başlık · etiket.
struct SKYaziPreseti {
    let govde: SKYaziAilesi
    let baslik: SKYaziAilesi
    let etiket: SKYaziAilesi
    /// Taslağın istediği ama pakette OLMAYAN aileler. `nil` = eksik yok.
    let eksikAile: String?

    /// Ekranda GERÇEKTEN çizilen ailelerin adı (seçici bunu yazar). Takma ad
    /// yok (Reader 2026-09-25: *"sans olmayan şeyin adını sans koyma, gerçek
    /// isimlerini koy"*): M0'nun Mono/Sans/Forge/CRT/Serif/Tech adları değil,
    /// üçlüden türetilen font adı — eksik fontla SF Mono'ya düşen V teması da
    /// "SF Mono" yazar, "Forge" değil.
    var ad: String {
        let aileler = [govde, baslik, etiket]
        if aileler.allSatisfy({ $0 == .sfMono }) { return SKYaziAilesi.sfMono.ad }
        if aileler.allSatisfy({ $0 == .inter }) { return SKYaziAilesi.inter.ad }
        if aileler.allSatisfy({ $0 == .sistem }) { return SKYaziAilesi.sistem.ad }
        return "\(govde.ad) + \(etiket.ad)"
    }
}

/// Oyuncunun yazı seçimi (h.53 eşik seçicisi · M0 `PRESETS`). `nil` = "Auto":
/// temanın kendi preseti. Seçicide GERÇEK adlarıyla (Reader 2026-09-25):
/// **Auto · SF Mono · Inter + SF Mono · Inter** — ad `preset.ad`dan türer.
/// Listede YALNIZ pakette ailesi olan presetler var: Forge · CRT · Serif · Tech
/// eksik fontlarla en yakın aileye düşerdi ve SF Mono'dan ayırt edilemezdi —
/// seçicide aynı görünen iki satır yalan olurdu (font kararı Reader'da,
/// `SKYaziPreseti.eksikAile`). Ham değerler (`mono`/`sans`/`sansall`) M0
/// preset kimliğidir ve `sk_yazi`de saklanır; ekranda görünmez.
enum SKYaziSecimi: String, CaseIterable, Identifiable {
    case mono       // SF Mono
    case sans       // Inter + SF Mono (Inter gövde · SF Mono etiket)
    case sansall    // Inter

    var id: String { rawValue }

    var preset: SKYaziPreseti {
        switch self {
        case .mono:    return SKYaziPreseti(govde: .sfMono, baslik: .sfMono, etiket: .sfMono, eksikAile: nil)
        case .sans:    return SKYaziPreseti(govde: .inter, baslik: .inter, etiket: .sfMono, eksikAile: nil)
        case .sansall: return SKYaziPreseti(govde: .inter, baslik: .inter, etiket: .inter, eksikAile: nil)
        }
    }
}

// MARK: - Palet (renk rolleri · dize)

/// On dört renk rolü. Değerler DİZEDİR; `Color`a çevirme kanon dosyasının
/// işidir (dosya başlığındaki kapı gerekçesi).
struct SKPalet {
    let zemin: String
    /// Kart zemini. Pro'da yarı saydam siyah (oyunun kart malzemesi,
    /// `Color.kartZemini` · 2026-09-15 ölçümü); ötekilerde opak panel.
    let kart: String
    let kartOpaklik: Double
    /// ÖRTÜ — X127-2: sayfa, çekmece ya da modalın arkasını örten renk; α çağrı yerinde kalır (`Color.rdlOrtu`).
    /// Koyu temalar 000000 (bugünkü siyah) · açık temalar FFFFFF (M0 `.sheet`/`.drawer` açıkta `rgba(255,255,255,.72)`).
    let ortu: String
    /// ÇUKUR — X127-3: kart içindeki gömük zemin (segment, çip, rozet, beyan kutusu) opak mı. Koyu temalar `false`:
    /// bugünkü siyah α (çağrıdaki α). Açık temalar `true`: `girdi` opak, α yok sayılır (M0 açıkta gömük alan `--in`).
    let cukurOpak: Bool
    /// GÖLGE ORANI — X127-4: siyah gölge, vinyet ve kabartma kenarının α çarpanı (`Color.rdlGolge`). Koyu temalar 1 (bugünkü α).
    /// Açık temalar 0,27: M0 `.tabbar` gölgesi koyuda `.45`, açıkta `.12` → oran 0,27.
    let golgeOrani: Double
    /// KAZIMA — X127-5: oyma yazının ve temalı glif halesinin alt katmanı (`Color.rdlKazima`). Koyu temalar 000000 (bugünkü);
    /// açık temalar FFFFFF: koyu yazının altında ışık (letterpress), siyah alt katman koyu yazıyı bulandırıyordu.
    let kazima: String
    let girdi: String
    /// Çizgi rengi + opaklığı — rgba, tek hex yetmiyor.
    let cizgi: String
    let cizgiOpaklik: Double
    let metin: String
    let soluk: String
    let vurgu: String
    let kazanc: String
    let veri: String
    let zarar: String
    let amber: String
    let kor: String
    let menekse: String
    let vurguUstu: String
}

// MARK: - Ölçü rolleri

/// Tema başına ölçü sabitleri. Yalnız TEMAYA BAĞLI olanlar burada;
/// ekranın fiziğinden gelen ölçüler (alt bar payı) `RDLOlcu`da kalır.
struct SKOlcu {
    /// Kart köşe yarıçapı. Pro = 12 (ölçüldü: `cornerRadius: 12` 17 çağrı,
    /// dağılımın tepesi; `cardStyle` varsayılanı da 12). Ötekiler = 8
    /// (plan §0.3 rol kuralı: "Kart köşe 8").
    let kartKosesi: CGFloat
    /// Kart iç boşluğu. Pro = 12 (ölçüldü: `.padding(normalize(12))` 86 +
    /// `.padding(normalizeWidth(12))` 45 = 131 çağrı, dağılımın tepesi).
    let kartIcBosluk: CGFloat
    /// Terminalin yoğun kartları (plan §0.3: "terminalin yoğun kartları 10").
    let yogunKartIcBosluk: CGFloat
    /// Birincil düğme köşesi (§0.3: köşe 6).
    let dugmeKosesi: CGFloat
    /// Aksiyon tuşu köşesi (§0.3: köşe 8).
    let tusKosesi: CGFloat
    /// Rozet yüksekliği (§0.3: 18 px).
    let rozetYuksekligi: CGFloat
    /// ⓘ dairesinin çapı (§0.3: 16 px).
    let bilgiCapi: CGFloat
}

// MARK: - Temalar

/// Oyunun dokuz teması. `rawValue` hem `UserDefaults` anahtarı hem de
/// `-sk_tema <ad>` başlatma argümanının değeridir (M0 sayfasındaki
/// `data-theme` adlarıyla BİREBİR aynı — iki dünya tek adla konuşsun).
enum SKTema: String, CaseIterable, Identifiable {
    case varsayilan = "default"
    case simple
    case focus
    case pro
    case v
    case highway
    case phosphor
    case dojo
    case ledger

    var id: String { rawValue }

    /// Sistemin renk şeması — SK kökünün `preferredColorScheme`i (2026-09-25).
    /// Ölçüldü: SK kökü şema bildirmiyordu ve simülatör `light` iken iOS 26
    /// cam sekme çubuğu AÇIK GRİ çiziliyordu; Classic kökü `.dark` bildirir
    /// (`MainTabView.selectedColorScheme`). Cam, malzeme ve sistem denetimleri
    /// temanın zeminiyle aynı tarafta olmalı: açık zeminli iki tema (Simple,
    /// Focus) `.light`, öteki yedisi `.dark`.
    var renkSemasi: ColorScheme {
        switch self {
        case .simple, .focus: return .light
        default:              return .dark
        }
    }

    /// Seçicide görünen ad (plan §0.3 sırası).
    var ad: String {
        switch self {
        case .varsayilan: return "Default"
        case .simple:     return "Simple"
        case .focus:      return "Focus"
        case .pro:        return "Pro"
        case .v:          return "V"
        case .highway:    return "Highway"
        case .phosphor:   return "Phosphor"
        case .dojo:       return "Dōjō"
        case .ledger:     return "Ledger"
        }
    }

    var palet: SKPalet {
        switch self {
        // ── Default · cryptohighway.app (site.shell.ts :root + M0 :root) ──
        case .varsayilan:
            return SKPalet(zemin: "031822", kart: "0A2230", kartOpaklik: 1, ortu: "000000", cukurOpak: false, golgeOrani: 1, kazima: "000000",
                           girdi: "062330", cizgi: "2DD4A8", cizgiOpaklik: 0.25,
                           metin: "DBE7EE", soluk: "7D95A3", vurgu: "2DD4A8",
                           // h.47 açık: M0 tablosunun kuralı "gain yoksa vurgu".
                           kazanc: "2DD4A8", veri: "53EAFD", zarar: "FF7A6B",
                           amber: "FFC24B", kor: "FF8A3D", menekse: "A78BFA",
                           vurguUstu: "03231A")
        // ── Simple (KARAR v7: kazanç mint #0f9d6e; h.48 kapandı) ──────────
        //   K32 (orkestra 2026-11-06): zarar #D6453D → #C23A33 (AA: beyaz 5,32 · kart 4,84); M0 `--loss` aynı (kayit/k32).
        //   X127-3 (orkestra 2026-11-12): soluk #707070 → #6A6A6A (AA: çukur `girdi` 4,54 · kart 4,92 · zemin 5,41; #707070 çukurda 4,16 idi); M0 `--muted` aynı (kayit/x127-3).
        case .simple:
            return SKPalet(zemin: "FFFFFF", kart: "F4F4F5", kartOpaklik: 1, ortu: "FFFFFF", cukurOpak: true, golgeOrani: 0.27, kazima: "FFFFFF",
                           girdi: "EBEBED", cizgi: "000000", cizgiOpaklik: 0.14,
                           metin: "111111", soluk: "6A6A6A", vurgu: "111111",
                           kazanc: "0F9D6E", veri: "0F9D6E", zarar: "C23A33",
                           amber: "4A4A4A", kor: "1F1F1F", menekse: "3A3A3A",
                           vurguUstu: "FFFFFF")
        // ── Focus (tasarım gereği renksiz: siyah ▲, gri ▼) ────────────────
        //   K32: zarar #8D8D8D → #5A5A5A (AA: beyaz 6,90 · kart 6,27; soluk #707070'ten koyu — açık tuş kapalıdan
        //   soluk görünemez, rol kuralı); M0 `--loss` aynı (kayit/k32).
        //   X127-3: soluk #707070 → #6A6A6A (Simple ile aynı gerekçe) ve zarar #5A5A5A → #555555: K32 kuralı gri zarar ≤ 0,7 × soluk
        //   parlaklık; #5A5A5A yeni solukta 0,71 olurdu. #555555 = 0,63 (K32'nin oranı) · beyaz 7,46 · kart 6,78; M0 aynı (kayit/x127-3).
        case .focus:
            return SKPalet(zemin: "FFFFFF", kart: "F4F4F5", kartOpaklik: 1, ortu: "FFFFFF", cukurOpak: true, golgeOrani: 0.27, kazima: "FFFFFF",
                           girdi: "EBEBED", cizgi: "000000", cizgiOpaklik: 0.14,
                           metin: "111111", soluk: "6A6A6A", vurgu: "111111",
                           kazanc: "2B2B2B", veri: "2B2B2B", zarar: "555555",
                           amber: "4A4A4A", kor: "1F1F1F", menekse: "3A3A3A",
                           vurguUstu: "FFFFFF")
        // ── Pro = BUGÜNKÜ CH (asset kataloğu + Color.swift kanonu) ────────
        //   zemin     color-background-dark #121212   (98 çağrı, dağılımın tepesi)
        //   kart      colorBlack α0,2                 (oyunun kart malzemesi)
        //   girdi     color-surface-dark   #2E2E2E    (CustomSegmentedPicker,
        //                                              ControllersItem zemini)
        //   çizgi     brandCyan α0,18                 (`accentBorder()`)
        //   metin     color-text-dark      #FFFFFF    (1.409 çağrı)
        //   soluk     brandMuted           #94A3B8
        //   vurgu     brandCyan            #2DD4A8
        //   kazanç    brandGreen           #10B981
        //   veri      lfa-second-blue      #53EAFD
        //   zarar     brandRed             #EF4444
        //   amber     brandAmber           #F59E0B
        //   kor       tierAncient          #F97316
        //   menekşe   brandPurple          #8B5CF6
        //   vurgu üstü inkOnAccent         #020E14
        case .pro:
            return SKPalet(zemin: "121212", kart: "000000", kartOpaklik: 0.2, ortu: "000000", cukurOpak: false, golgeOrani: 1, kazima: "000000",
                           girdi: "2E2E2E", cizgi: "2DD4A8", cizgiOpaklik: 0.18,
                           metin: "FFFFFF", soluk: "94A3B8", vurgu: "2DD4A8",
                           kazanc: "10B981", veri: "53EAFD", zarar: "EF4444",
                           amber: "F59E0B", kor: "F97316", menekse: "8B5CF6",
                           vurguUstu: "020E14")
        // ── V · local SK (forge) ──────────────────────────────────────────
        case .v:
            return SKPalet(zemin: "0A0806", kart: "120E09", kartOpaklik: 1, ortu: "000000", cukurOpak: false, golgeOrani: 1, kazima: "000000",
                           girdi: "0F0B07", cizgi: "FFB000", cizgiOpaklik: 0.14,
                           metin: "FFB000", soluk: "B57A00", vurgu: "FFB000",
                           kazanc: "FFB000", veri: "8CC6D9", zarar: "FF5A1F",
                           amber: "FFD166", kor: "FF5A1F", menekse: "C9A0FF",
                           vurguUstu: "1A1200")
        // ── Highway ───────────────────────────────────────────────────────
        case .highway:
            return SKPalet(zemin: "02121A", kart: "062230", kartOpaklik: 1, ortu: "000000", cukurOpak: false, golgeOrani: 1, kazima: "000000",
                           girdi: "041A25", cizgi: "FFC24B", cizgiOpaklik: 0.22,
                           metin: "E6F1F5", soluk: "7FA0AD", vurgu: "2DD4A8",
                           kazanc: "2DD4A8", veri: "53EAFD", zarar: "FF7A6B",
                           amber: "FFC24B", kor: "FF8A3D", menekse: "A78BFA",
                           vurguUstu: "03231A")
        // ── Phosphor (CRT) ────────────────────────────────────────────────
        case .phosphor:
            return SKPalet(zemin: "020A05", kart: "06140B", kartOpaklik: 1, ortu: "000000", cukurOpak: false, golgeOrani: 1, kazima: "000000",
                           girdi: "04100A", cizgi: "33FF66", cizgiOpaklik: 0.25,
                           metin: "D9FFE0", soluk: "5F9E70", vurgu: "33FF66",
                           kazanc: "33FF66", veri: "7DFFD0", zarar: "FF6B4A",
                           amber: "B8FF5A", kor: "FFB347", menekse: "9DFFB0",
                           vurguUstu: "02150A")
        // ── Dōjō ──────────────────────────────────────────────────────────
        case .dojo:
            return SKPalet(zemin: "070B1A", kart: "0F1530", kartOpaklik: 1, ortu: "000000", cukurOpak: false, golgeOrani: 1, kazima: "000000",
                           girdi: "0B1026", cizgi: "DAB2FF", cizgiOpaklik: 0.22,
                           metin: "E8ECFF", soluk: "8B93B8", vurgu: "53EAFD",
                           kazanc: "53EAFD", veri: "DAB2FF", zarar: "FF5D8F",
                           amber: "DAB2FF", kor: "FF8A3D", menekse: "DAB2FF",
                           vurguUstu: "06131A")
        // ── Ledger ────────────────────────────────────────────────────────
        case .ledger:
            return SKPalet(zemin: "0B0B0D", kart: "141417", kartOpaklik: 1, ortu: "000000", cukurOpak: false, golgeOrani: 1, kazima: "000000",
                           girdi: "0F0F12", cizgi: "FFC24B", cizgiOpaklik: 0.25,
                           metin: "EFE9DC", soluk: "8C877A", vurgu: "FFC24B",
                           kazanc: "FFC24B", veri: "9AD1FF", zarar: "FF6B6B",
                           amber: "F0E6C8", kor: "FF9F43", menekse: "C7B4FF",
                           vurguUstu: "2A1E00")
        }
    }

    /// Açık zeminli tema mı (Simple · Focus). Açık temalar M1-E'nin kontrast
    /// kapısı yeşil olana dek seçicide YOK (ORKESTRA 2026-09-22 ölçümü: koyu
    /// kart üstünde siyah yazı, 1,00:1). Liste değil kural: zemin parlaklığı.
    var acik: Bool {
        guard let n = UInt32(palet.zemin, radix: 16) else { return false }
        let r = Double((n >> 16) & 0xFF), g = Double((n >> 8) & 0xFF), b = Double(n & 0xFF)
        return (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255 > 0.5
    }

    /// SK lansman seçicisinin renk listesi — üç tema KARARI (Reader
    /// 2026-09-25, plan §0.3 "Temalar"): Default · Simple · Focus, paletler
    /// bugünkü gibi. Öteki altı tema kodda kalır, seçicide yok.
    static let lansmanSecicisi: [SKTema] = [.varsayilan, .simple, .focus]

    /// M1-E açık tema kontrast kapısı (her ekran ≥ 4,5:1). Kapı yeşil olana dek
    /// açık temalar (Simple · Focus) seçicide GİZLİ; bugün listede yalnız
    /// Default. Kapıyı M1-E'nin ölçümü açar, bu satır elle çevrilmez.
    static let acikTemaKapisiYesil = false

    /// Seçicide bugün görünen temalar: lansman listesi ∩ kontrast kapısı.
    static var seciciyeAcik: [SKTema] {
        lansmanSecicisi.filter { !$0.acik || acikTemaKapisiYesil }
    }

    /// Temanın yazı üçlüsü. Kaynak: M0 sayfasının `THEMES[...].type` alanı
    /// ve `PRESETS` tablosu (mono · sans · sansall · forge · crt · tech ·
    /// serif). Pakette olmayan aileler `eksikAile`de yazılı kalır.
    var yazi: SKYaziPreseti {
        switch self {
        case .varsayilan, .highway:   // preset: mono
            return SKYaziPreseti(govde: .sfMono, baslik: .sfMono,
                                 etiket: .sfMono, eksikAile: nil)
        case .simple, .focus:         // KARAR 2026-09-21: sistem yazısı (tek aile, #18)
            return SKYaziPreseti(govde: .sistem, baslik: .sistem,
                                 etiket: .sistem, eksikAile: nil)
        case .pro:                    // preset: sans (Inter gövde · mono etiket)
            return SKYaziPreseti(govde: .inter, baslik: .inter,
                                 etiket: .sfMono, eksikAile: nil)
        case .v:                      // preset: forge
            return SKYaziPreseti(govde: .sfMono, baslik: .sfMono,
                                 etiket: .sfMono,
                                 eksikAile: "JetBrains Mono · Cinzel")
        case .phosphor:               // preset: crt
            return SKYaziPreseti(govde: .sfMono, baslik: .sfMono,
                                 etiket: .sfMono,
                                 eksikAile: "Share Tech Mono · VT323")
        case .dojo:                   // preset: tech
            return SKYaziPreseti(govde: .inter, baslik: .inter,
                                 etiket: .sfMono,
                                 eksikAile: "Chakra Petch · Orbitron · Share Tech Mono")
        case .ledger:                 // preset: serif
            return SKYaziPreseti(govde: .sfMono, baslik: .sfMono,
                                 etiket: .sfMono,
                                 eksikAile: "IBM Plex Mono · Cormorant Garamond")
        }
    }

    /// Temanın ölçüleri. Pro bugünkü değerleri taşır; ötekiler plan §0.3
    /// rol kurallarını. Bugün ÇAĞRISI OLMAYAN roller (rozet yüksekliği, ⓘ
    /// çapı, düğme/tuş köşesi) her temada aynıdır: korunacak bir "bugün"
    /// yok, uydurulmuş bir Pro değeri olmasın (M1-E'de Pro ekranları
    /// göçerken ölçülür).
    var olcu: SKOlcu {
        switch self {
        case .pro:
            return SKOlcu(kartKosesi: 12, kartIcBosluk: 12, yogunKartIcBosluk: 10,
                          dugmeKosesi: 6, tusKosesi: 8,
                          rozetYuksekligi: 18, bilgiCapi: 16)
        default:
            return SKOlcu(kartKosesi: 8, kartIcBosluk: 12, yogunKartIcBosluk: 10,
                          dugmeKosesi: 6, tusKosesi: 8,
                          rozetYuksekligi: 18, bilgiCapi: 16)
        }
    }
}
