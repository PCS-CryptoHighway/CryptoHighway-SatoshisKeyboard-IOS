//
//  IdentityAppearanceSlot.swift
//  CryptoHighway
//
//  🥋 GÖRÜNÜM SLOTU — "hâl" gücün yan ürünü DEĞİL, ayrı bir slottur.
//  (indeks:21.6 · aday `gorunum-slotu` · 2026-09-10)
//
//  ═══ ÖLÇÜLEN KUSUR ═══════════════════════════════════════════════════════
//  Oyuncunun kuşandığı DÜNYA (The Still Dōjō / The Storm / The Forge) bugün
//  bir SEÇİM değil bir YAN ÜRÜNDÜ. `LFAViewModel.syncWornDoctrine()` üç
//  ekipman listesini tarar, baskın öneki bulur ve `identityAmbienceLine`a
//  YAZAR; hiç kimlik item'ı takılı değilse anahtarı SİLER. Kodun kendi
//  yorumu kuralı zaten açık söylüyordu:
//
//      "Ownership (userItems) KAYNAK DEĞİL — karar EQUIP durumundan."
//
//  Sonucu oyuncunun dilinde: **kazandığın hâl, eşyayı slottan çıkarınca
//  kayboluyordu.** Kazanılmış bir görünüm geçici bir yan etki gibi
//  davranıyordu; oysa kazanılan şey bir MÜLKTÜR ([[user_zorluk_gece_bekcisi]]
//  — zorluk kazanılanı koruyan duvardır; duvarın koruduğu şey buhar olamaz).
//
//  ═══ NE YAPILDI — İKİNCİ BİR ANAHTAR, İKİNCİ BİR GERÇEK DEĞİL ═══════════
//  Yeni anahtar: `identityWornChoice` (oyuncunun SEÇİMİ).
//  Var olan anahtar: `identityAmbienceLine` (yaklaşık 30 yüzeyin okuduğu
//  YÜRÜRLÜKTEKİ hat) — DEĞİŞMEDİ ve tek kaldı.
//
//  🔴 NİYE 30 YÜZEYİ DEĞİŞTİRMEDİM: `identityAmbienceLine` bu depoda zaten
//  kanonik bir KÖPRÜDÜR (bir VM yazar, ~30 yüzey `@AppStorage` ile okur —
//  `refreshSetCompleteBridge` da aynı deseni kullanıyor). Otuz okuyucuyu
//  ikinci bir anahtara taşımak, bir gün ayrışacak İKİ GERÇEK üretirdi.
//  Bu dosya o köprünün YAZARINI tekilleştirir: bundan sonra yürürlükteki
//  hattı yalnız `cozumle(...)` belirler.
//
//  ═══ ÇÖZÜM SIRASI (tek kural, tek yer) ══════════════════════════════════
//      1. Oyuncu bir hâl SEÇTİYSE ve o hâl hâlâ AÇIKSA        → seçim
//      2. Seçim yoksa / seçim kapandıysa                      → bugünkü
//         otomatik davranış (ekipmandan türeyen `dominant`)   → aynen
//      3. İkisi de yoksa                                      → nötr
//
//  ⇒ Kimse fakirleşmez: hiç seçim yapmayan oyuncunun gördüğü şey BİREBİR
//    bugünkü davranıştır (B0 yasası — `b0_dusus_guard.py`).
//  ⇒ "Gücüm TETSU, hâlim BUSHIDŌ" mümkün olur.
//  ⇒ Eşya slottan çıkınca hâl KAYBOLMAZ — seçim ekipmandan bağımsızdır.
//
//  ═══ AÇILIŞ EŞİĞİ KÖKEN SORMAZ — VE BU BİLİNÇLİ ════════════════════════
//  Hâl, hattın **3/5** parçası sahiplenildiğinde açılır. Parçanın NASIL
//  geldiğine BAKILMAZ. Sorsaydı, bugün parçasını `system_caravan_trader`dan
//  Gold'la almış oyuncular bir gecede hâlsiz kalırdı — söylenmeden yaşanan
//  kayıp, ağırlık merdiveninin 1. basamağı. Aynı karar sunucuda bir kez daha
//  verilmiş ve gerekçesi yazılmış: `leaderboard.service.ts` → "YAPILMAYAN VE
//  NİYE" notu ("unvanı 'yalnız kazanılmışa ver' diye KAPATMAK bugün HERKESİ
//  unvansız bırakırdı"). Kapı ileride gerçek köken birikince sıkılaşabilir.
//
//  ═══ AMA GÖRSEL DİL KÖKENE GÖRE AYRILIR — RÜTBE MERDİVENİ ══════════════
//  Açılış köken sormaz; ROZET sorar. Üç basamak:
//
//    · `.acik`    3/5 sahiplik              → NÖTR (hat aksanı). Satın
//                                             alınmış olabilir; kanıt DEĞİL.
//    · `.kanitli` sahip olunan parçaların   → brandGold ince halka.
//                 HEPSİ `origin == EARNED`    Bilinmeyen köken kanıt SAYILMAZ
//                                             (nil ≠ kazanılmış).
//    · `.usta`    hattın bir parçası         → brandGold dolu çip.
//                 `gildedAt != nil`           YAPISAL OLARAK satın alınamaz.
//
//  🔴 `.usta` NİYE 5/5 DEĞİL, YALDIZ: ölçüm (aynı havuz, 41 aktif item) 5/5
//  için ≈94 tiered item bekliyor — 3/5'in (≈32) üç katı, ve o üç kat yalnız
//  KUPON TOPLAMA şansıdır, ustalık değil. Yaldızın eşiği ise sunucuda
//  yazılı: `identity-mastery.service.ts` → `GILD_THRESHOLD = 25` (kimlik
//  item'ı TAKILIYKEN tamamlanan 25 Omegatsu zinciri). Yani yaldız hem hatta
//  ÖZEL, hem oyuncunun kendi elinden geçmiş, hem de Gold'un ne `EARNED_DROP`
//  ne `EARNED_RANK` üretebilmesi sayesinde parayla ÜRETİLEMEZ. 5/5 bir
//  koleksiyon rozeti olarak kalır (unvan + `IdentityLinesRail`in altını).
//
//  ⚠ VE BU BİR İRONİDİR, ÖRTMÜYORUM: yaldız `userItemEquipment` ister, yani
//  ustalık hâlâ GÜCE bağlıdır. Ayrılan şey GÖRÜNÜMÜN SEÇİMİDİR; ustalığın
//  bedeli değil. Bu doğrudur: usta hâli, relic'i gerçekten TAŞIMIŞ olmayı
//  ister — görünümü seçmek bedava, ustalığı bedava değildir.
//
//  ═══ LFA'YA SIFIR TEMAS ═════════════════════════════════════════════════
//  Bu dosya combo/drop/tier/sıralama/quantum/pasif okumaz ve yazmaz. Tek
//  yazdığı iki `UserDefaults` anahtarı kozmetiktir; zemin zaten
//  `allowsHitTesting(false)`. Skor çiğ APS'tir ⇒ hâl seçimi skoru, çarpanı
//  ve drop'u DEĞİŞTİREMEZ (yapısal). Sınav: aynı hesapta üç farklı hâlle
//  aynı vuruş dizisi → aynı skor.
//
//  Nöbet: `tools/numbers/gorunum_slotu_guard.py`
//

import Foundation
import SwiftUI

enum IdentityAppearanceSlot {

    // MARK: - Anahtarlar

    /// Oyuncunun SEÇTİĞİ hâl. `""` = seçim yok ⇒ bugünkü otomatik davranış.
    static let secimAnahtari = "identityWornChoice"

    /// AÇIK hatların önbelleği (virgülle) — `otomatikYaz` çağrıldığı yerde
    /// `userItems` YOKTUR (`syncWornDoctrine` yalnız ekipman listelerini
    /// görür). Bayat seçim altın vermesin diye açıklık ayrıca çivilenir;
    /// tazeleyen tek yer `kalibiTazele(items:)`dir.
    static let acikHatlarAnahtari = "identityWornOpenLines"

    /// Yürürlükteki hat — DEĞİŞMEDİ, deponun kanonik köprüsü.
    static let yururlukAnahtari = "identityAmbienceLine"

    // MARK: - Eşikler

    /// Hâl bu kadar parça sahiplenildiğinde KALICI olarak kuşanılabilir olur.
    static let acikEsik = 3

    /// Usta hâli eşiği — sunucudaki `GILD_THRESHOLD` AYNASI (25 zincir).
    /// ⚠ Burada yalnız İLERLEME METNİ için kullanılır; kararı sunucu verir
    /// (`gildedAt`). İki yerde iki eşik olmasın diye sayı tek satırda durur.
    static let ustaEsik = 25

    // MARK: - Rütbe

    /// Bir hattın oyuncudaki rütbesi. Sıralama ANLAMLIDIR: yukarı doğru
    /// kanıt sertleşir.
    enum Rutbe: Int, Comparable {
        case kilitli = 0   // < 3/5
        case acik = 1      // ≥ 3/5, köken sorulmadı
        case kanitli = 2   // sahip olunan parçaların hepsi EARNED
        case usta = 3      // yaldız — parayla ÜRETİLEMEZ

        static func < (l: Rutbe, r: Rutbe) -> Bool { l.rawValue < r.rawValue }
    }

    struct HatDurumu {
        let set: IdentitySet
        /// Sahiplenilen parça sayısı (0…5).
        let sahiplenilen: Int
        let rutbe: Rutbe
        /// Hattın en yüksek `masteryCount`u — dürüst ilerleme (0 = hiç).
        let zincir: Int

        var acikMi: Bool { rutbe >= .acik }
        // ⚠ `self.` ZORUNLU: `{ set.` ile başlayan bir hesaplanmış özellik
        // gövdesini derleyici SETTER bloğu sanıyor ("expected '{' to start
        // setter definition"). Alan adı `set` kalsın diye tek karakterlik
        // niteleme; ad değişseydi çağrı yerleri `d.set` okunurluğunu kaybederdi.
        var toplam: Int { self.set.codes.count }
    }

    // MARK: - Ölçüm (saf — VM'siz, sınanabilir)

    /// Bir hattın durumu. `items` oyuncunun TÜM envanteri.
    ///
    /// ⚠ `quantity > 0` filtresi `IdentitySet.isComplete` ile BİREBİR aynı —
    /// ikinci bir sahiplik tanımı yazılmadı ([[feedback_mutasyon_yesil_kalirsa]]
    /// — kural İKİ YERDE durursa mutasyon yeşil kalır).
    static func durum(_ set: IdentitySet, items: [UserItem]) -> HatDurumu {
        let hattinkiler = items.filter { $0.quantity > 0 && set.codes.contains($0.itemCode) }
        let sahiplenilen = Set(hattinkiler.map(\.itemCode)).count
        let zincir = hattinkiler.compactMap(\.masteryCount).max() ?? 0

        guard sahiplenilen >= acikEsik else {
            return HatDurumu(set: set, sahiplenilen: sahiplenilen, rutbe: .kilitli, zincir: zincir)
        }
        if hattinkiler.contains(where: { $0.isGilded }) {
            return HatDurumu(set: set, sahiplenilen: sahiplenilen, rutbe: .usta, zincir: zincir)
        }
        // 🔴 KANIT TAM OLMAK ZORUNDA: bilinmeyen köken (`nil`) kanıt DEĞİLDİR.
        // `UserItem.giftable` nil'i oyuncunun LEHİNE yorumluyor — orada doğru,
        // burada yanlış olurdu: orada bir KİLİT, burada bir MADALYA var.
        let hepsiKazanilmis = !hattinkiler.isEmpty && hattinkiler.allSatisfy { $0.origin == "EARNED" }
        return HatDurumu(set: set,
                         sahiplenilen: sahiplenilen,
                         rutbe: hepsiKazanilmis ? .kanitli : .acik,
                         zincir: zincir)
    }

    static func tumDurumlar(_ items: [UserItem]) -> [HatDurumu] {
        IdentitySet.allCases.map { durum($0, items: items) }
    }

    // MARK: - Çözüm kuralı (saf — TEK YER)

    /// Yürürlükteki hat. Saf fonksiyon: yan etkisiz, doğrudan sınanabilir.
    ///
    /// - Parameters:
    ///   - secim:     oyuncunun seçtiği hat (`""` = seçim yok)
    ///   - otomatik:  ekipmandan türeyen baskın hat (`nil` = kimlik item'ı yok)
    ///   - acikHatlar: bugün AÇIK olan hatların ham değerleri
    static func cozumle(secim: String, otomatik: String?, acikHatlar: Set<String>) -> String? {
        if !secim.isEmpty, acikHatlar.contains(secim), IdentitySet(rawValue: secim) != nil {
            return secim
        }
        return otomatik
    }

    // MARK: - Yazarlar

    private static var kullanicilar: UserDefaults { .standard }

    static var secim: String {
        kullanicilar.string(forKey: secimAnahtari) ?? ""
    }

    static var acikHatlar: Set<String> {
        let ham = kullanicilar.string(forKey: acikHatlarAnahtari) ?? ""
        return Set(ham.split(separator: ",").map(String.init).filter { !$0.isEmpty })
    }

    /// Envanter her tazelendiğinde çağrılır (`UserViewModel.userItems.didSet`).
    /// Açıklığı çiviler ve gerekiyorsa yürürlüğü yeniden çözer — oyuncu bir
    /// relic'ini kervanda sattıysa hâl sessizce kapanır ve otomatiğe düşer.
    static func kalibiTazele(items: [UserItem], toren: Bool = false) {
        let acik = tumDurumlar(items).filter(\.acikMi).map(\.set.rawValue)
        kullanicilar.set(acik.sorted().joined(separator: ","), forKey: acikHatlarAnahtari)
        yururlugeYaz(cozumle(secim: secim,
                             otomatik: otomatikHat,
                             acikHatlar: Set(acik)),
                     toren: toren)
    }

    /// Bugünkü otomatik hat — `syncWornDoctrine`ın yazdığı son değer.
    /// ⚠ AYRI SAKLANIR: yürürlük seçimle ezilebildiği için, seçim bırakılınca
    /// otomatiğe DÖNEBİLMEK gerekir. Tek anahtar olsaydı "bırak" komutu
    /// oyuncuyu nötre düşürürdü — bu bir kayıp olurdu, bir geri dönüş değil.
    static let otomatikAnahtari = "identityWornAuto"

    /// 🔴 GÖÇ, SESSİZ KAYIP DEĞİL: bu slot canlıya inmeden önce yürürlükteki
    /// hattı YALNIZ ekipman yolu yazıyordu. Anahtar HİÇ yazılmamışsa
    /// (`object(forKey:) == nil`) bugünkü yürürlük değeri otomatiğin
    /// KENDİSİDİR. Boş string ile "hiç yazılmamış"ı ayırmasaydım, güncellemeyi
    /// alan her kuşanılı oyuncu ilk açılışta dünyasını nötr görürdü —
    /// söylenmeden yaşanan kayıp, ağırlık merdiveninin 1. basamağı.
    ///
    /// ⚠ Bu ayrımın öbür yarısı `otomatikYaz`dadır: "ekipman yok" HER ZAMAN
    /// boş dize olarak YAZILIR, anahtar asla silinmez. Silinseydi miras
    /// dalı ikinci kez çalışır ve oyuncunun seçimini "otomatik" diye geri
    /// okurdu (fikstürün yakaladığı kusur, `otomatikYaz` içinde yazılı).
    static var otomatikHat: String? {
        if kullanicilar.object(forKey: otomatikAnahtari) == nil {
            let miras = kullanicilar.string(forKey: yururlukAnahtari) ?? ""
            return miras.isEmpty ? nil : miras
        }
        let v = kullanicilar.string(forKey: otomatikAnahtari) ?? ""
        return v.isEmpty ? nil : v
    }

    /// EKİPMAN YOLU — `LFAViewModel`in üç yazma noktası buraya bağlanır.
    ///
    /// - Parameter toren: `true` yalnız equip akışında (`.doctrineInvested`
    ///   yayınlanır). `syncWornDoctrine` sessiz reconcile'dir ⇒ `false`;
    ///   bugünkü "çift-tören yok" davranışı BİREBİR korunur.
    static func otomatikYaz(_ hat: String?, toren: Bool) {
        if let hat, !hat.isEmpty {
            kullanicilar.set(hat, forKey: otomatikAnahtari)
        } else {
            // 🔴 "" YAZILIR, ANAHTAR SİLİNMEZ (2026-09-10, ikinci tur — fikstür
            // `gorunum_slotu_fikstur_guard.py` ilk koşusunda yakaladı). İlk
            // yazım `removeObject` çağırıyordu; `otomatikHat` silinmiş anahtarı
            // "göç günü / hiç yazılmamış" sanıp YÜRÜRLÜKTEN okuyordu — yürürlük
            // ise o an oyuncunun SEÇİMİYDİ. Sonuç: eşyası çıkarılmış oyuncunun
            // "HÂLİ BIRAK" komutu sessizce yutuluyor, relic satıp kapanan hâl
            // "otomatik" kılığında kalıyordu. Boş dize = "ekipman yok, bunu
            // BİLİYORUM"; yokluk = "henüz hiç sorulmadı". İkisi aynı şekle
            // sahip olamaz. Mutasyon MS6 bu satırı geri koyar, fikstür düşer.
            kullanicilar.set("", forKey: otomatikAnahtari)
        }
        yururlugeYaz(cozumle(secim: secim, otomatik: hat, acikHatlar: acikHatlar), toren: toren)
    }

    /// OYUNCU YOLU — Dōjō'daki "HÂLİNİ KUŞAN" şeridi buraya bağlanır.
    /// `nil` = hâli BIRAK (dünya yine ekipmanı izler).
    @discardableResult
    static func sec(_ set: IdentitySet?, items: [UserItem]) -> Bool {
        // Kapalı bir hâl seçilemez — yüzey zaten göstermez, ama kural
        // yüzeyde DEĞİL burada durur (yüzey bir gün değişir, kural kalır).
        if let set {
            guard durum(set, items: items).acikMi else { return false }
        }
        kullanicilar.set(set?.rawValue ?? "", forKey: secimAnahtari)
        // 🔴 TÖREN BURADADIR, ÇÜNKÜ SEÇİM BURADADIR. Ekipman yolu sessiz
        // reconcile yapar; oyuncunun KENDİ eliyle hâl değiştirdiği an ise
        // `DoctrineInvestitureHost`un tam olarak var olma sebebidir
        // ("The Investiture": kuşandığın saniyede duruş+renk+ses tek anda).
        kalibiTazele(items: items, toren: true)
        // 🔴 5/5 KÖPRÜSÜ BURADA DA TAZELENİR (2026-09-10, ikinci tur). Yürürlük
        // az önce DEĞİŞMİŞ olabilir; köprü (`identitySetComplete/For`) ise
        // yalnız envanter tazelenince yazılıyordu. Tazelenmeseydi 5/5 bir
        // hattı şeritten kuşanan oyuncu unvanını bir sonraki fetch'e kadar
        // AKSANLA görürdü — altın GEÇ gelir (güvenli yön, ama yine de yanlış;
        // köprünün çivisi hak edilmemiş altını zaten engelliyor). Envanter
        // elde, köprü ucuz: dört UserDefaults yazımı.
        IdentitySet.refreshSetCompleteBridge(items: items)
        return true
    }

    // MARK: - Köprü yazımı

    /// Yürürlüğü yazan TEK yer. Değer değişmediyse hiçbir şey yapmaz —
    /// gereksiz `@AppStorage` uyandırması ~30 yüzeyi boşuna yeniden çizerdi.
    private static func yururlugeYaz(_ hat: String?, toren: Bool) {
        let onceki = kullanicilar.string(forKey: yururlukAnahtari) ?? ""
        let yeni = hat ?? ""
        guard yeni != onceki else { return }
        if yeni.isEmpty {
            kullanicilar.removeObject(forKey: yururlukAnahtari)
        } else {
            kullanicilar.set(yeni, forKey: yururlukAnahtari)
        }
        guard toren, !yeni.isEmpty else { return }
        // 🔴 YENİ TÖREN YAZILMADI: var olan `DoctrineInvestitureHost` dinliyor.
        // Yeni bir kutlama açmak "izole ses = gürültü" yasağına çarpardı;
        // kanona katılmak bedava ve daha doğru.
        NotificationCenter.default.post(name: .doctrineInvested,
                                        object: nil,
                                        userInfo: ["line": yeni])
    }
}
