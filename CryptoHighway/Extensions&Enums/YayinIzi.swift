//
//  YayinIzi.swift
//  CryptoHighway
//
//  YAYIN İZİ — takılmanın adresini BİR EKRAN genişliğinden BİR YAYINCI
//  genişliğine indirir.
//  ====================================================================
//
//  🔴 NEDEN DOĞDU (2026-09-13, prod ölçümü):
//  `scripts/perf-hitch-adresi.ts` cihazdan şu adresi getirdi:
//
//      tab.main·diger    ms= 3881 · takılma= 414 · örnek= 23
//      tab.main          ms=  971 · takılma= 114 · örnek=  6
//      tab.main·fiyat    ms=  110 · takılma=   9 · örnek=  8
//
//  İki şey birden söylüyor:
//   ① `PriceStore` AKLANDI. Uzun süredir baş şüpheliydi; takılmanın yalnız
//      **%2,2**'si fiyat yayınının 20 ms yakınında. `·fiyat` / `·diger`
//      ayrımı tam bu hipotezi sınamak için konmuştu ve cevabı SAYIYLA verdi.
//   ② Ama geriye kalan **%78** `·diger` adlı İSİMSİZ bir kovada. İsimsiz
//      kova bir ADRES değil bir ALARMDIR — `hnA` bir zamanlar `tab.main`
//      deyip "zaten bildiğimiz şeyi" söylediğinde de aynı kusur vardı.
//
//  ⇒ Bu dosya o kovayı açar. Terminal kökünün gözlediği yayıncılar kendi
//    son yayın anlarını damgalar; HUD takılma anında hangisinin 20 ms
//    içinde yayın yaptığına bakar ve adresi ONUN adıyla yazar.
//
//  ═══ ÖNCE ÖLÇTÜM, SONRA YAZDIM ══════════════════════════════════════════
//  Kolay hipotez şuydu: *"kökte boşuna abonelik vardır"* — `MainTabView`de
//  tam bu kusur bulunmuştu (üç abonelik yalnız metot çağırıyordu). Terminal
//  kökünün yedi aboneliği de ÖLÇÜLDÜ ve **yedisi de gerçek property
//  okuyor**:
//
//      marketplaceVM 26 · vm 65 · router 10 · coachmark 4 · authVM 1
//      userVM 1 · disclaimerVM 2
//
//  Yani `kok_gozlem_guard` yasası burada ZATEN sağlanıyor; kolay düzeltme
//  YOK. İkiz hipotezim (`coachmark` boşuna gözleniyor) ölçümle ÇÜRÜDÜ.
//  Bu yüzden tahminle refaktör edilmedi: önce ADRES ölçülür.
//
//  ═══ MALİYET ════════════════════════════════════════════════════════════
//  Damga tek bir `CFTimeInterval` yazımıdır — sözlük değil, kilit değil,
//  ayırma değil. Ölçüm aracının kendisi ölçtüğü şeyi bozarsa ölçüm değildir.
//
//  ⚠ VE DAMGA BİR SUÇLAMA DEĞİL: bir yayıncının adreste üstte olması onun
//    PAHALI olduğunu söyler, YANLIŞ olduğunu değil. Hüküm ölçümden sonra
//    kurulur.
//

import QuartzCore

/// Terminal kökündeki yayıncıların son `objectWillChange` anı.
///
/// Her alan YALNIZ kendi sınıfı tarafından yazılır; okuyan tek yer
/// `FPSCounterHUD`ın adres hesabıdır.
enum YayinIzi {
    /// `UserViewModel` — 16 `@Published`, Terminal kökü yalnız `wallet` okur.
    static var userVM: CFTimeInterval = 0
    // ⚠ `TutorialCoordinator` BU LİSTEDE YOK — ÖLÇÜMLE ELENDİ.
    //   Hipotezim "tur aktifken her scroll karesinde yayınlıyor" idi ve
    //   YANLIŞ ÇIKTI: anchor frame'leri 20.43'te `@Published` OLMAYAN ayrı
    //   bir kutuya taşınmış. Geriye üç düşük frekanslı yayın kalıyor
    //   (`activeScreen` · `stepIndex` · `scrollToken`). Damgalanmadı, çünkü
    //   damgalanmayan bir alan sessizce hep 0 okur ve "kapsandı" sanılır.
    /// `MarketPlaceViewModel` — Terminal kökünün en çok okuduğu kaynak (26).
    static var marketplaceVM: CFTimeInterval = 0
    /// `NewTerminalViewModel` — ekranın kendi durumu (65 okuma).
    static var terminalVM: CFTimeInterval = 0

    /// Takılma anına en yakın yayıncının adı (`pencere` içinde kalmak şartıyla).
    ///
    /// `nil` dönerse: hiçbiri pencerede değil ⇒ adres gerçekten `·diger`
    /// kalır ve bu da bir bilgidir (kaynak gözlenen yayıncılar değil).
    static func enYakin(_ an: CFTimeInterval, pencere: CFTimeInterval = 0.020) -> String? {
        var enAd: String? = nil
        var enFark = pencere
        for (ad, t) in [("userVM", userVM), ("market", marketplaceVM),
                        ("terminal", terminalVM)] {
            let fark = an - t
            if fark >= 0, fark < enFark {
                enFark = fark
                enAd = ad
            }
        }
        return enAd
    }
}
