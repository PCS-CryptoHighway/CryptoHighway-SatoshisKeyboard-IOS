//
//  gorunum_slotu_probe.swift
//  GÖRÜNÜM SLOTU fikstür sınavı — `IdentityAppearanceSlot.swift` (GERÇEK
//  dosya) + `gorunum_slotu_probe_stub.swift` ile birlikte swiftc'ye verilip
//  KOŞTURULUR. Derlenmeyen kanıt kanıt değildir; yeşil kalan mutasyon kanıt
//  değildir (koşucu: `gorunum_slotu_fikstur_mutasyon.py`).
//
//  Sınanan yasalar (her biri adıyla basılır):
//   EŞİK           3/5 açar, köken SORMAZ (Gold'la alan oyuncu hâlsiz kalmaz)
//   KANIT TAM      brandGold rütbesi ancak sahip olunan HER parça EARNED ise;
//                  nil köken kanıt DEĞİLDİR
//   USTA = YALDIZ  5/5 usta yapmaz; yaldız (kullanım) yapar; 2/5 yaldız açmaz
//   SAHİPLİK       quantity > 0 · kod başına bir · hat dışı sayılmaz
//   ÇÖZÜM          seçim > otomatik > nötr; kapalı/tanınmayan seçim geçemez
//   GÖÇ            güncelleme günü yürürlük otomatiğin kendisidir (kayıp yok)
//   DURUM          seç · ekipman değiştir · bırak · sat — UserDefaults
//                  üstünde uçtan uca; tören yalnız oyuncunun elinde; köprü
//                  yürürlük çözüldükten SONRA tazelenir
//
//  ⚠ `UserDefaults.standard` bir komut satırı ikilisinde de kalıcıdır;
//  fikstür başta ve sonda kendi dört anahtarını siler.
//

import Foundation

@main
struct GorunumSlotuProbe {
    static var dusen = 0
    static var toplam = 0

    typealias S = IdentityAppearanceSlot

    static let anahtarlar = [
        S.secimAnahtari, S.acikHatlarAnahtari, S.yururlukAnahtari, S.otomatikAnahtari,
    ]

    static func iddia(_ kosul: Bool, _ ad: String) {
        toplam += 1
        if kosul {
            print("  ✓ \(ad)")
        } else {
            print("  ✕ \(ad)")
            dusen += 1
        }
    }

    static func temizle() {
        for k in anahtarlar { UserDefaults.standard.removeObject(forKey: k) }
    }

    static func yururluk() -> String? {
        UserDefaults.standard.string(forKey: S.yururlukAnahtari)
    }

    static func parca(_ code: String,
                      adet: Int = 1,
                      koken: String? = "EARNED",
                      yaldiz: Bool = false,
                      zincir: Int? = nil) -> UserItem {
        UserItem(itemCode: code, quantity: adet, masteryCount: zincir,
                 gildedAt: yaldiz ? "2026-09-10T00:00:00Z" : nil, origin: koken)
    }

    static func main() {
        temizle()
        let B = IdentitySet.bushido.codes

        // ── EŞİK ────────────────────────────────────────────────────────────
        print("── EŞİK: 3/5 açar, köken sormaz")
        let iki = [parca(B[0]), parca(B[1])]
        let d2 = S.durum(.bushido, items: iki)
        iddia(d2.rutbe == .kilitli && !d2.acikMi && d2.sahiplenilen == 2,
              "EŞİK · 2/5 → KİLİTLİ (kanıt tam olsa da eşik açmaz)")
        iddia(d2.toplam == 5, "EŞİK · toplam hattın kod sayısından türer (5)")
        let ucSatin = [parca(B[0]), parca(B[1]), parca(B[2], koken: "PURCHASE")]
        let d3s = S.durum(.bushido, items: ucSatin)
        iddia(d3s.acikMi && d3s.rutbe == .acik,
              "EŞİK · 3/5 + satın alınmış parça → AÇIK (Gold'la alan oyuncu hâlsiz kalmaz)")
        iddia(d3s.rutbe < .kanitli,
              "EŞİK · satın alınmış parça varken KANIT rütbesi yok (altın yok)")

        // ── KANIT TAM ───────────────────────────────────────────────────────
        print("── KANIT TAM: her parça EARNED; nil kanıt değil")
        let ucKazanilmis = [parca(B[0]), parca(B[1]), parca(B[2])]
        iddia(S.durum(.bushido, items: ucKazanilmis).rutbe == .kanitli,
              "KANIT · 3/5 hepsi EARNED → KANITLI")
        let ucNil = [parca(B[0]), parca(B[1]), parca(B[2], koken: nil)]
        iddia(S.durum(.bushido, items: ucNil).rutbe == .acik,
              "KANIT · 3/5 biri köken-bilinmez (nil) → AÇIK, kanıt DEĞİL (nil ≠ kazanılmış)")

        // ── USTA = YALDIZ ───────────────────────────────────────────────────
        print("── USTA: yaldızla, 5/5 ile değil")
        let besSatin = B.map { parca($0, koken: "PURCHASE") }
        iddia(S.durum(.bushido, items: besSatin).rutbe == .acik,
              "USTA · 5/5 hepsi satın alınmış, yaldız yok → AÇIK (para usta üretemez)")
        let ucYaldiz = [parca(B[0], koken: "PURCHASE"), parca(B[1]), parca(B[2], yaldiz: true, zincir: 25)]
        let dY = S.durum(.bushido, items: ucYaldiz)
        iddia(dY.rutbe == .usta, "USTA · 3/5 + bir parça yaldızlı → USTA (yaldız yalnız kullanımla)")
        iddia(dY.zincir == 25, "USTA · zincir = hattın en ileri relic'i (25)")
        let ikiYaldiz = [parca(B[0]), parca(B[1], yaldiz: true, zincir: 25)]
        iddia(S.durum(.bushido, items: ikiYaldiz).rutbe == .kilitli,
              "USTA · 2/5 yaldızlı olsa bile KİLİTLİ — açılış eşiği ustalıktan önce")

        // ── SAHİPLİK ────────────────────────────────────────────────────────
        print("── SAHİPLİK: quantity > 0 · kod başına bir · hat dışı sayılmaz")
        let sifirAdet = [parca(B[0]), parca(B[1]), parca(B[2], adet: 0)]
        iddia(S.durum(.bushido, items: sifirAdet).rutbe == .kilitli,
              "SAHİPLİK · miktarı 0 satır sayılmaz (harcanmış parça sahiplik değil)")
        let cift = [parca(B[0]), parca(B[0]), parca(B[1])]
        iddia(S.durum(.bushido, items: cift).sahiplenilen == 2, "SAHİPLİK · aynı kod iki satır → 1 sayılır")
        iddia(S.durum(.tempest, items: ucKazanilmis).sahiplenilen == 0,
              "SAHİPLİK · başka hattın parçası bu hatta sayılmaz")
        iddia(S.tumDurumlar(ucKazanilmis).count == IdentitySet.allCases.count,
              "SAHİPLİK · tumDurumlar her hattı döndürür (kilitli dahil — kimse gizlenmez)")

        // ── ÇÖZÜM ───────────────────────────────────────────────────────────
        print("── ÇÖZÜM: seçim > otomatik > nötr")
        let acik: Set<String> = ["bushido"]
        iddia(S.cozumle(secim: "bushido", otomatik: "tetsu", acikHatlar: acik) == "bushido",
              "ÇÖZÜM · gücüm TETSU, hâlim BUSHIDŌ: açık seçim ekipmanı ezer")
        iddia(S.cozumle(secim: "tempest", otomatik: "tetsu", acikHatlar: acik) == "tetsu",
              "ÇÖZÜM · KAPALI seçim yürürlüğe geçemez → otomatiğe düşer")
        iddia(S.cozumle(secim: "", otomatik: "tetsu", acikHatlar: acik) == "tetsu",
              "ÇÖZÜM · seçim yok → bugünkü otomatik davranış (B0 — kimse fakirleşmez)")
        iddia(S.cozumle(secim: "", otomatik: nil, acikHatlar: []) == nil, "ÇÖZÜM · ikisi de yok → nötr")
        iddia(S.cozumle(secim: "bushido", otomatik: nil, acikHatlar: acik) == "bushido",
              "ÇÖZÜM · ekipman yokken de seçim ayakta (eşya çıkınca hâl kaybolmaz)")
        iddia(S.cozumle(secim: "foo", otomatik: "tetsu", acikHatlar: ["foo"]) == "tetsu",
              "ÇÖZÜM · tanınmayan hat adı yürürlüğe geçemez")

        // ── GÖÇ ─────────────────────────────────────────────────────────────
        print("── GÖÇ: güncelleme günü sessiz kayıp yok")
        temizle()
        UserDefaults.standard.set("tetsu", forKey: S.yururlukAnahtari)
        iddia(S.otomatikHat == "tetsu",
              "GÖÇ · otomatik anahtar hiç yazılmamışken miras yürürlük otomatiğin kendisidir")

        // ── DURUM MAKİNESİ ──────────────────────────────────────────────────
        print("── DURUM: seç · ekipman değiştir · bırak · sat (UserDefaults, uçtan uca)")
        temizle()
        IdentitySet.kopruCagrisi = 0
        IdentitySet.koprununGordugu = nil
        var torenler: [String] = []
        let gozlemci = NotificationCenter.default.addObserver(
            forName: .doctrineInvested, object: nil, queue: nil
        ) { n in
            torenler.append((n.userInfo?["line"] as? String) ?? "?")
        }

        S.otomatikYaz("tetsu", toren: false)          // ekipman TETSU, sessiz reconcile
        iddia(yururluk() == "tetsu", "DURUM · seçim yokken ekipman yürürlüğü belirler (bugünkü davranış)")
        iddia(torenler.isEmpty, "DURUM · sessiz reconcile (toren:false) tören YAYINLAMAZ")

        iddia(S.sec(.bushido, items: ucKazanilmis), "DURUM · açık hat seçilebilir")
        iddia(yururluk() == "bushido", "DURUM · seçim yürürlüğe geçti (gücüm TETSU, hâlim BUSHIDŌ)")
        iddia(torenler == ["bushido"], "DURUM · oyuncunun kendi seçimi TEK tören yayınlar (The Investiture)")
        iddia(IdentitySet.kopruCagrisi >= 1 && IdentitySet.koprununGordugu == "bushido",
              "DURUM · 5/5 köprüsü seçimden SONRA, YENİ yürürlüğü görerek tazelendi")

        S.otomatikYaz("tetsu", toren: true)           // ekipman yine TETSU
        iddia(yururluk() == "bushido", "DURUM · ekipman değişimi SEÇİMİ EZEMEZ")
        S.otomatikYaz(nil, toren: false)              // tüm eşya çıkarıldı
        iddia(yururluk() == "bushido", "DURUM · eşya slottan çıkınca KAZANILMIŞ HÂL KAYBOLMAZ")
        iddia(torenler == ["bushido"], "DURUM · ekipman yolu, yürürlük değişmeyince tören yayınlamaz (çift-tören yok)")

        // 🔴 Eşya YOKKEN bırakmak: dünya ekipmanı izler, ekipman yok → nötr.
        // İlk yazımda `otomatikYaz(nil)` anahtarı SİLİYORDU ve `otomatikHat`
        // "hiç yazılmamış"ı miras heuristiğiyle yürürlükten (= SEÇİMDEN)
        // okuyordu: "HÂLİ BIRAK" sessizce yok sayılıyordu.
        _ = S.sec(nil, items: ucKazanilmis)
        iddia(yururluk() == nil, "DURUM · eşya yokken BIRAKMAK nötre döner — bırakma sessizce yutulmaz")
        iddia(torenler == ["bushido"], "DURUM · nötre dönüş tören değildir (boş dünyaya tören yok)")

        S.otomatikYaz("tetsu", toren: false)          // ekipman geri: TETSU
        iddia(yururluk() == "tetsu", "DURUM · seçim bırakılmışken ekipman yine yürürlüğü belirler")
        iddia(S.sec(.bushido, items: ucKazanilmis) && yururluk() == "bushido", "DURUM · yeniden seçildi")
        _ = S.sec(nil, items: ucKazanilmis)           // hâli bırak (ekipman var)
        iddia(yururluk() == "tetsu", "DURUM · BIRAKMAK otomatiğe döner, nötre DÜŞMEZ (ekipman varken)")
        iddia(torenler == ["bushido", "bushido", "tetsu"],
              "DURUM · bırakınca dünya değişti → tören (oyuncunun eli)")

        let kapali = S.sec(.tempest, items: ucKazanilmis)
        iddia(!kapali && yururluk() == "tetsu", "DURUM · KAPALI hat seçilemez, yürürlük kıpırdamaz")

        _ = S.sec(.bushido, items: ucKazanilmis)
        S.kalibiTazele(items: iki)                    // bir relic satıldı: 3/5 → 2/5
        iddia(yururluk() == "tetsu", "DURUM · relic satılınca kapanan hâl otomatiğe düşer (kilit ekranda görünür)")
        iddia(S.secim == "bushido", "DURUM · seçim anahtarı SİLİNMEZ — hat yeniden açılınca geri gelir")
        S.kalibiTazele(items: ucKazanilmis)
        iddia(yururluk() == "bushido", "DURUM · hat yeniden açılınca seçim geri geldi")
        iddia(S.acikHatlar == ["bushido"], "DURUM · açık hat önbelleği gerçeğe eşit")

        NotificationCenter.default.removeObserver(gozlemci)
        temizle()

        if dusen == 0 {
            print("✅ GÖRÜNÜM SLOTU FİKSTÜRÜ — \(toplam) iddia, hepsi ayakta")
            exit(0)
        }
        print("✕ GÖRÜNÜM SLOTU FİKSTÜRÜ — \(dusen)/\(toplam) iddia DÜŞTÜ")
        exit(1)
    }
}
