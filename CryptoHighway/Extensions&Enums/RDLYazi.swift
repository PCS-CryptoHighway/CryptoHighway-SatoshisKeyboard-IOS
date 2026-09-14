//
//  RDLYazi.swift
//  CryptoHighway
//
//  RDL YAZI ROLLERİ — bir ŞEKİL değil, bir ROL seçilir
//  ===================================================
//
//  🔴 NEDEN DOĞDU (2026-09-14, G-serisi · G7/G10):
//  The Reader: *"baştan sonra kopuk bir deneyim veriyor."*
//
//  Dört alfabe ölçeğe çekildikten sonra (yarıçap 21→9 · punto 41→20 ·
//  boşluk 64→13 · harf aralığı 20→6) geriye asıl kusur kaldı ve o bir
//  SAYI kusuru değildi:
//
//      ⚠ Oyunun ~4 gerçek yazı ROLÜ var ama 22 ayrı İMZASI vardı.
//        Kopukluk "çok fazla imza olması" değil, imzaların role
//        KARŞILIK GELMEMESİYDİ. İki farklı rol aynı şekli paylaşıyor,
//        bir rol dört ayrı şekille kuruluyordu. Oyuncunun gözü
//        "bu şekil şu anlama gelir" diye ÖĞRENEMİYOR.
//
//  ═══ ÖLÇÜM (2026-09-14, tahmin değil) ═══════════════════════════════════
//  Mono ailesinde `Text` + ağır punto (8-11) + `tracking` bitişik ikilisi:
//      **75 saha · 20 dosya · 22 ayrı imza**
//  ve o 75 sahanın taşıdığı roller anahtar adlarından okundu:
//      `*.title` `*.header` `*.section.*`  → bölüm başlığı
//      `*.cta` `*.action.*` `*.close`      → eylem etiketi
//      `*.mantra*`                          → vecize
//      geri kalan (durum · ad · sayaç)      → satır başlığı
//
//  ⚠ INTER AİLESİ (27 saha) BİLEREK DIŞARIDA. Metinleri okundu:
//    `barter.sheet.title` · `clash.lobby.title` · `friends.gift.cta` ·
//    `lfa.drop.locked.banner` — bunlar BAŞLIK ve CTA'dır, eyebrow DEĞİL.
//    Mono'ya çevirmek gerçek rolleri yok ederdi. (Ham sayı yanıltır:
//    "108 dönüştürülebilir saha" sınıflandırılınca 75'e indi.)
//
//  ═══ ROLLER ═════════════════════════════════════════════════════════════
//      rol       ne                        punto/aralık        KASA
//      .bolum    bölüm başlığı             mono 10 black · 1    BÜYÜK
//      .satir    satır başlığı / DURUM     mono  9 black · 1    BÜYÜK
//      .eylem    CTA etiketi               mono 10 black · 1.5  BÜYÜK
//      .ad       bir şeyin ADI             mono 10 black · 1    dokunulmaz
//      .mantra   vecize                    mono  9 black · 1.5  dokunulmaz
//
//  Puntolar ölçekte (T1), harf aralıkları ölçekte (T5) — yeni harf doğmaz.
//
//  🔴 KASA NEDEN ROLE BAĞLI (2026-09-14, kare kanıtı):
//  `karne/serit/rol-sonra.png` dört ekranı üst üste bindirdi ve tek bir
//  tutarsızlık kaldı: AYNI ROL İKİ KASADA konuşuyordu —
//      `WHAT YOU GIVE UP` (büyük)  ↔  `No mark yet.` (cümle düzeni)
//      `OPEN THE WATCH` (büyük)    ↔  `Go chain` (cümle düzeni)
//  Sebep ölçüldü: büyük harf kararı Swift'te DEĞİL `.strings` içinde
//  yaşıyordu — **853 EN değeri ALL-CAPS** (TR paritesi 851/853). Yani bir
//  STİL kararı İÇERİĞE sızmıştı ve her çevirmen/her yeni dize onu yeniden
//  vermek zorundaydı. ⇒ Kasa artık ROLÜN parçası.
//
//  ⚠ `.textCase(.uppercase)` ile yapılır, `.uppercased()` ile DEĞİL:
//    birincisi YERELE DUYARLIDIR. Elle çevirmek Türkçe'de `i → I`
//    (noktasız) üretirdi — `İSTATİSTİK` değil `ISTATISTIK`. (hüküm 21.179)
//
//  ⚠ `.ad` ve `.mantra` KASAYA DOKUNMAZ: bir eşyanın/sigilin adı ve bir
//    vecize CÜMLEDİR; büyütmek onları bağırtır ve anlamı bozar. Bu yüzden
//    `.ad` `.bolum`dan ayrı bir rol olarak durur — görünüşleri AYNI, kasa
//    kuralları FARKLI. Tek fark bir satırsa bile, o satır yasadır.
//
//  ═══ BU BİLEŞENİN YAPMADIĞI ═════════════════════════════════════════════
//  · RENK KOYMAZ. Aksan ekrandan ekrana değişir ve bu kasıtlıdır; renk
//    `.foregroundStyle` ile çağıranda kalır.
//  · Dizelerdeki hazır büyük harfleri SÖKMEZ — `.uppercase` onlar için
//    etkisizdir (zaten büyük). Dizeleri cümle düzenine indirmek ayrı bir
//    tur ve ayrı bir karardır; burada yapılmadı, **borç olarak yazıldı**.
//
//  ⚠ Çağıran görünüm `@Environment(\.dynamicTypeSize)` OKUMALIDIR —
//    `monoOlcekli` `UIFontMetrics` ile ölçekler, okunmazsa punto donar.
//

import SwiftUI

/// Oyunun yazı ROLLERİ. Bir şekil değil, bir rol seçilir.
enum RDLYaziRolu {
    /// Bölüm başlığı — `COLLECTION` · `LINE DEPTH`
    case bolum
    /// Yoğun satır başlığı ya da durum — `LOCKED` · `OPEN`
    case satir
    /// Eylem etiketi (CTA) — `OPEN THE WATCH` · `CLAIM`
    case eylem
    /// Bir şeyin ADI — sigil, set, eşya. Kasası dokunulmaz.
    case ad
    /// Vecize — *"A mark is not a wish."* Kasası dokunulmaz.
    case mantra

    /// Tasarım puntosu (ölçek T1 içinde).
    var punto: CGFloat {
        switch self {
        case .bolum, .eylem, .ad: return 10
        case .satir, .mantra: return 9
        }
    }

    /// Harf aralığı (ölçek T5 içinde: 0 · 0,5 · 1 · 1,5 · 2 · 3).
    var araliki: CGFloat {
        switch self {
        case .bolum, .satir, .ad: return 1
        case .eylem, .mantra: return 1.5
        }
    }

    /// Kasa rolün parçasıdır. `nil` = dokunma (ad ve vecize cümledir).
    var kasa: Text.Case? {
        switch self {
        case .bolum, .satir, .eylem: return .uppercase
        case .ad, .mantra: return nil
        }
    }
}

extension View {
    /// RDL yazı rolü uygular — punto + ağırlık + harf aralığı + KASA.
    ///
    /// Renk KOYMAZ (bkz. dosya başlığı: aksan bilerek çağıranda bırakıldı).
    func rdlYazi(_ rol: RDLYaziRolu) -> some View {
        self
            .font(.monoOlcekli(normalize(rol.punto),
                               relativeTo: .caption2,
                               weight: .black))
            .tracking(rol.araliki)
            .textCase(rol.kasa)
    }
}
