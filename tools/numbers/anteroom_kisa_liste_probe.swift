//
//  anteroom_kisa_liste_probe.swift
//  THE ANTEROOM ② — kısa liste fikstür sınavı (2026-09-10, üçüncü dalga).
//
//  `AnteroomShortlist.swift` (GERÇEK) + `Model/LFAEquipment.swift` (GERÇEK) +
//  `anteroom_kisa_liste_probe_stub.swift` birlikte swiftc'ye verilip KOŞTURULUR.
//  Derlenmeyen kanıt kanıt değildir; yeşil kalan mutasyon kanıt değildir
//  (koşucu: `anteroom_kisa_liste_mutasyon.py`).
//
//  NİYE VAR: ikinci dalga bu süzgeci CANLIYA indirdi ama derleyemedi — tam
//  build başka bir hattın dosyasında (KanitRafiView.swift:176) öldü
//  (karne/anteroom/build-2026-09-10.log). "Kod var, kanıt yok" hâli bu
//  fikstürle kapanır: pure süzgeç gerçek motor sayılarıyla koşar.
//
//  Sınanan yasalar (her biri adıyla basılır):
//   MOTOR AYNASI   çip türleri `motoraBagli`den TÜRER — tür icat edilmez
//                  (ULTIMATE/ATACK asla çip olmaz; olmayan güç yazılmaz)
//   MEVCUT TÜR     yalnız listede adayı olan tür çip olur ⇒ süzgeç boş liste
//                  ÜRETEMEZ; sıra motorun sırasıdır, ekleme sırası değil
//   KİMLİK         süzgeç seçili değilken (nil) liste OLDUĞU GİBİ döner
//   TEK BİRİM      süzülmüş listede yalnız seçilen tür vardır — adet ile
//                  çarpan tek sıraya dizilmez
//   BÜYÜKTEN       aynı tür içinde `computeStat(level:)` büyükten küçüğe
//   NİL SEVİYE     seviyesi bilinmeyen eşya 0 okunur ve sona düşer —
//                  bilinmeyen sayı sessizce "yüksek" olamaz
//   YABANCI KOD    motorun tanımadığı itemCode çip üretmez, süzülünce düşer,
//                  süzgeçsizken (kimlik) yerinde kalır
//

import Foundation

@main
struct AnteroomKisaListeProbe {
    static var dusen = 0
    static var toplam = 0

    static func iddia(_ kosul: Bool, _ ad: String) {
        toplam += 1
        if kosul {
            print("  ✓ \(ad)")
        } else {
            print("  ✕ \(ad)")
            dusen += 1
        }
    }

    static func esya(_ id: String, _ code: String, level: Int?) -> UserGameItem {
        UserGameItem(id: id, name: id, imageUrl: "", itemCode: code, availableQuantity: 1, level: level)
    }

    static func turu(_ e: UserGameItem) -> ItemBlueprint? { ItemBlueprint.from(itemCode: e.itemCode) }

    static func main() {
        let APS = ItemBlueprint.apsMaster.rawValue
        let OMG = ItemBlueprint.omegatsuMaster.rawValue
        let FIRE = ItemBlueprint.fireMaster.rawValue
        let ULT = ItemBlueprint.ultimateMaster.rawValue
        let ATK = ItemBlueprint.atackMaster.rawValue

        // ── MOTOR AYNASI ─────────────────────────────────────────────────────
        print("── MOTOR AYNASI: çip türleri motoraBagli'den türer")
        let okunur = AnteroomShortlist.readableKinds
        iddia(okunur == [.apsMaster, .omegatsuMaster, .fireMaster],
              "MOTOR AYNASI · okunur türler = [APS, OMEGATSU, FIRE] (motorun sırası)")
        iddia(okunur.allSatisfy { $0.motoraBagli },
              "MOTOR AYNASI · her okunur tür motora bağlı")
        iddia(!okunur.contains(.ultimateMaster) && !okunur.contains(.atackMaster),
              "MOTOR AYNASI · ULTIMATE/ATACK okunur tür DEĞİL (olmayan güç yazılmaz)")
        iddia(okunur.count == ItemBlueprint.allCases.filter { $0.motoraBagli }.count,
              "MOTOR AYNASI · ikinci liste yok — sayı motorla eşit")

        // ── MEVCUT TÜR ───────────────────────────────────────────────────────
        print("── MEVCUT TÜR: yalnız adayı olan tür çip olur")
        iddia(AnteroomShortlist.kindsPresent(in: []) == [],
              "MEVCUT TÜR · boş envanter → çip yok")
        let yalnizMotorsuz = [esya("u1", ULT, level: 3), esya("a1", ATK, level: 9)]
        iddia(AnteroomShortlist.kindsPresent(in: yalnizMotorsuz) == [],
              "MEVCUT TÜR · yalnız ULTIMATE/ATACK → çip yok (motora bağlı değil)")
        let fireOnceAps = [esya("f1", FIRE, level: 2), esya("f2", FIRE, level: 4), esya("p1", APS, level: 1)]
        iddia(AnteroomShortlist.kindsPresent(in: fireOnceAps) == [.apsMaster, .fireMaster],
              "MEVCUT TÜR · FIRE önce eklense de sıra motorun sırası: [APS, FIRE]")
        iddia(!AnteroomShortlist.kindsPresent(in: fireOnceAps).contains(.omegatsuMaster),
              "MEVCUT TÜR · adayı olmayan OMEGATSU çip olmaz ⇒ süzgeç boş liste üretemez")
        iddia(AnteroomShortlist.kindsPresent(in: [esya("o1", OMG, level: 5)]).count == 1,
              "MEVCUT TÜR · tek türlü liste → 1 tür (görünüm <2'de çip satırını çizmez)")
        for tur in AnteroomShortlist.kindsPresent(in: fireOnceAps) {
            iddia(!AnteroomShortlist.apply(fireOnceAps, kind: tur).isEmpty,
                  "MEVCUT TÜR · çip olan her tür süzülünce en az 1 aday verir (\(tur.rawValue))")
        }

        // ── KİMLİK ───────────────────────────────────────────────────────────
        print("── KİMLİK: nil süzgeç listeyi olduğu gibi döner")
        let karisik = [
            esya("p3", APS, level: 3), esya("o0", OMG, level: 0), esya("p12", APS, level: 12),
            esya("x", "FOO_BAR", level: 7), esya("pN", APS, level: nil), esya("o5", OMG, level: 5),
            esya("p7", APS, level: 7), esya("u", ULT, level: 20),
        ]
        let kimlik = AnteroomShortlist.apply(karisik, kind: nil)
        iddia(kimlik.map(\.id) == karisik.map(\.id),
              "KİMLİK · nil süzgeç: aynı elemanlar, aynı sıra (bugünkü davranış korunur)")
        iddia(kimlik.contains { $0.id == "x" } && kimlik.contains { $0.id == "u" },
              "KİMLİK · yabancı kod ve motorsuz taslak süzgeçsizken YERİNDE kalır")

        // ── TEK BİRİM ────────────────────────────────────────────────────────
        print("── TEK BİRİM: süzülmüş listede yalnız seçilen tür")
        let aps = AnteroomShortlist.apply(karisik, kind: .apsMaster)
        iddia(aps.allSatisfy { turu($0) == .apsMaster },
              "TEK BİRİM · APS süzgeci yalnız APS verir (adet ile çarpan karışmaz)")
        iddia(aps.count == karisik.filter { turu($0) == .apsMaster }.count,
              "TEK BİRİM · APS adaylarının hiçbiri düşmez (\(aps.count))")
        for tur in AnteroomShortlist.readableKinds {
            let sonuc = AnteroomShortlist.apply(karisik, kind: tur)
            iddia(sonuc.allSatisfy { turu($0) == tur },
                  "TEK BİRİM · \(tur.rawValue) süzgeci başka tür sızdırmaz")
        }
        iddia(AnteroomShortlist.apply(karisik, kind: .fireMaster).isEmpty,
              "TEK BİRİM · adayı olmayan tür (FIRE) saf fonksiyonda boş — görünüm o çipi hiç çizmez")

        // ── BÜYÜKTEN ─────────────────────────────────────────────────────────
        print("── BÜYÜKTEN: aynı tür içinde computeStat büyükten küçüğe")
        let apsStat = aps.map { ItemBlueprint.apsMaster.computeStat(level: $0.level ?? 0) }
        iddia(zip(apsStat, apsStat.dropFirst()).allSatisfy { $0 >= $1 },
              "BÜYÜKTEN · APS statları azalmayan sıra: \(apsStat)")
        iddia(aps.first?.id == "p12",
              "BÜYÜKTEN · en yüksek seviye (12 → stat \(ItemBlueprint.apsMaster.computeStat(level: 12))) başta")
        let omg = AnteroomShortlist.apply(karisik, kind: .omegatsuMaster)
        iddia(omg.map(\.id) == ["o5", "o0"],
              "BÜYÜKTEN · OMEGATSU ×6 (lvl 5) önce, ×1 (lvl 0) sonra — motorun sayısı okunur")

        // ── NİL SEVİYE ───────────────────────────────────────────────────────
        print("── NİL SEVİYE: bilinmeyen seviye 0 okunur, sona düşer")
        iddia(aps.last?.id == "pN",
              "NİL SEVİYE · seviyesi nil eşya APS listesinin SONUNDA (0 > hiçbir şey değil)")
        iddia(ItemBlueprint.apsMaster.computeStat(level: 0) == 0,
              "NİL SEVİYE · 0 seviye APS statı 0 — 'yüksek' okunamaz")

        // ── YABANCI KOD ──────────────────────────────────────────────────────
        print("── YABANCI KOD: motorun tanımadığı itemCode")
        iddia(ItemBlueprint.from(itemCode: "FOO_BAR") == nil,
              "YABANCI KOD · FOO_BAR motorda yok")
        iddia(AnteroomShortlist.kindsPresent(in: [esya("x", "FOO_BAR", level: 1)]) == [],
              "YABANCI KOD · yabancı kod çip üretmez")
        iddia(AnteroomShortlist.readableKinds.allSatisfy { AnteroomShortlist.apply(karisik, kind: $0).allSatisfy { $0.itemCode != "FOO_BAR" } },
              "YABANCI KOD · süzülünce her türden düşer")

        // ── DAYANIKLILIK ─────────────────────────────────────────────────────
        print("── DAYANIKLILIK: 60 rastgele aday")
        var g = SystemRandomNumberGenerator()
        let kodlar = [APS, OMG, FIRE, ULT, "ZZZ"]
        let buyuk = (0..<60).map { i -> UserGameItem in
            esya("r\(i)", kodlar[Int.random(in: 0..<kodlar.count, using: &g)],
                 level: Bool.random(using: &g) ? nil : Int.random(in: 0...15, using: &g))
        }
        var duzgun = true
        for tur in AnteroomShortlist.readableKinds {
            let s = AnteroomShortlist.apply(buyuk, kind: tur).map { tur.computeStat(level: $0.level ?? 0) }
            if !zip(s, s.dropFirst()).allSatisfy({ $0 >= $1 }) { duzgun = false }
        }
        iddia(duzgun, "DAYANIKLILIK · üç türde de sıra azalmayan")
        iddia(AnteroomShortlist.apply(buyuk, kind: nil).count == 60,
              "DAYANIKLILIK · nil süzgeç 60/60 korur")

        print("──")
        print("toplam \(toplam) iddia · düşen \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
