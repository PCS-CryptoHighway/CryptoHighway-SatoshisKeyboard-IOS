//
//  hat_derinligi_sinav.swift — HatDerinligiCekirdegi'nin ÇALIŞAN sınavı
//  (2026-09-10 · indeks 21.6 · hat-ocagi)
//
//  Nöbet (`tools/numbers/hat_ocagi_guard.py` Y2/Y3/Y11) bu dosyayı çekirdekle
//  birlikte DERLER ve ÇALIŞTIRIR:
//      xcrun swiftc -O -o <tmp> CryptoHighway/Components/Identity/HatDerinligiCekirdegi.swift \
//                             tools/hat-ocagi/hat_derinligi_sinav.swift && <tmp>
//  Çıkış 0 = bütün iddialar tuttu; 1 = bir iddia düştü (düşenler basılır).
//
//  Neden statik regex değil: "min( var mı" sorusu VARLIK sorgusudur ve
//  kördür — mandal silinip `min(` bir yorumda kalsa regex yine geçer. Çalışan
//  sınav DAVRANIŞI ölçer: 250 zincir + 3 gün → 3 düğüm, 7'si tavanda.
//
//  ⚠ Bu dosya `CryptoHighway/` dışında durur: Xcode hedefine girmez, yalnız
//    nöbet derler. `@main` ile giriş noktası.
//  ⚠ Buradaki `25` bir TEST GİRDİSİDİR, kural değil — kural çekirdekte
//    yazılı değildir (çağıran `IdentityAppearanceSlot.ustaEsik` geçirir).
//

import Foundation

@main
enum HatDerinligiSinavi {
    static var dusen: [String] = []
    static var sayac = 0
    static func iddia(_ kosul: Bool, _ ad: String) {
        sayac += 1
        if !kosul { dusen.append(ad) }
    }

    static let bushido = ["BUSHIDO_ZANSHIN_BLADE", "BUSHIDO_ENSO_BRUSH", "BUSHIDO_MUSHIN_KEYS",
                          "BUSHIDO_FUDO_EMBER", "BUSHIDO_IKKEN_TAIKO"]

    static func main() {
        // ── Y2 · kazanım aynası — FAIL-CLOSED ───────────────────────────────
        iddia(HatDerinligi.kazanilmisMi("EARNED_DROP") == true, "Y2 · EARNED_DROP kazanılmış")
        iddia(HatDerinligi.kazanilmisMi("EARNED_RANK") == true, "Y2 · EARNED_RANK kazanılmış")
        iddia(HatDerinligi.kazanilmisMi("EARNED_EVENT") == true, "Y2 · EARNED_EVENT kazanılmış")
        iddia(HatDerinligi.kazanilmisMi("PURCHASED_GOLD") == false, "Y2 · PURCHASED_GOLD kazanılmamış")
        iddia(HatDerinligi.kazanilmisMi("PURCHASED_CASH") == false, "Y2 · PURCHASED_CASH kazanılmamış")
        iddia(HatDerinligi.kazanilmisMi("GRANT_SUB") == false, "Y2 · GRANT_SUB kazanılmamış")
        iddia(HatDerinligi.kazanilmisMi("UNKNOWN") == false, "Y2 · UNKNOWN rozet basmaz")
        iddia(HatDerinligi.kazanilmisMi(nil) == false, "Y2 · nil FAIL-CLOSED")
        iddia(HatDerinligi.kazanilmisMi("") == false, "Y2 · boş FAIL-CLOSED")
        iddia(HatDerinligi.kazanilmisMi("earned_drop") == false, "Y2 · küçük harf sözlük dışı")

        // ── Y2 · satın alınan katkı ALTIN GİYEMEZ ───────────────────────────
        iddia(HatDerinligi.katkiTonu(acquisition: "EARNED_DROP") == "brandGold", "Y2 · kazanılmış katkı altın")
        iddia(HatDerinligi.katkiTonu(acquisition: "PURCHASED_GOLD") == "brandMuted", "Y2 · Gold'la alınan katkı NÖTR")
        iddia(HatDerinligi.katkiTonu(acquisition: "GRANT_SUB") == "brandMuted", "Y2 · abonelik hediyesi NÖTR")
        iddia(HatDerinligi.katkiTonu(acquisition: nil) == "brandMuted", "Y2 · bilinmeyen katkı NÖTR")
        iddia(HatDerinligi.toplamTonu(zincir: 0, kazanilmisZincir: 0) == "brandMuted", "Y2 · sıfır altın değildir")
        iddia(HatDerinligi.toplamTonu(zincir: 10, kazanilmisZincir: 10) == "brandGold", "Y2 · tamamı kazanılmış → altın")
        iddia(HatDerinligi.toplamTonu(zincir: 10, kazanilmisZincir: 9) == "brandMuted", "Y2 · karışım → nötr")

        // ── Y3 · tavan yalnız streak'ten; taban yok, abonelik yok ────────────
        iddia(HatDerinligi.tavan(currentStreak: 0) == 0, "Y3 · streak 0 → tavan 0")
        iddia(HatDerinligi.tavan(currentStreak: -3) == 0, "Y3 · negatif streak → 0")
        iddia(HatDerinligi.tavan(currentStreak: 1) == 1, "Y3 · streak 1 → tavan 1 (abonelik tabanı YOK)")
        iddia(HatDerinligi.tavan(currentStreak: 3) == 3, "Y3 · streak 3 → tavan 3")
        iddia(HatDerinligi.tavan(currentStreak: 400) == 400, "Y3 · streak 400 → 400 (316/640 basamağı YOK)")

        // ── Y5 · düğüm sayısı: aşağı yuvarlar, maliyet çağırandan ───────────
        iddia(HatDerinligi.dugumSayisi(zincir: 0, maliyet: 25) == 0, "Y5 · 0 zincir → 0")
        iddia(HatDerinligi.dugumSayisi(zincir: 24, maliyet: 25) == 0, "Y5 · 24 zincir → 0 (yarım düğüm yok)")
        iddia(HatDerinligi.dugumSayisi(zincir: 25, maliyet: 25) == 1, "Y5 · 25 zincir → 1")
        iddia(HatDerinligi.dugumSayisi(zincir: 74, maliyet: 25) == 2, "Y5 · 74 zincir → 2")
        iddia(HatDerinligi.dugumSayisi(zincir: 300, maliyet: 25) == 12, "Y5 · 300 zincir → 12")
        iddia(HatDerinligi.dugumSayisi(zincir: 300, maliyet: 0) == 0, "Y5 · maliyet 0 → FAIL-CLOSED 0")
        iddia(HatDerinligi.sonrakiDugumZinciri(zincir: 60, maliyet: 25) == 75, "Y5 · 60 zincir → sonraki düğüm 75")
        iddia(HatDerinligi.sonrakiDugumZinciri(zincir: 0, maliyet: 25) == 25, "Y5 · 0 zincir → ilk düğüm 25")

        // ── TÜREV · aile toplamı, sahiplik süzgeci, karışım tonu ─────────────
        let karisik: [HatParcasi] = [
            HatParcasi(itemCode: "BUSHIDO_ZANSHIN_BLADE", masteryCount: 30, quantity: 1, acquisition: "EARNED_DROP"),
            HatParcasi(itemCode: "BUSHIDO_ENSO_BRUSH",    masteryCount: 20, quantity: 1, acquisition: "EARNED_RANK"),
            HatParcasi(itemCode: "BUSHIDO_MUSHIN_KEYS",   masteryCount: 10, quantity: 1, acquisition: "PURCHASED_GOLD"),
            HatParcasi(itemCode: "BUSHIDO_FUDO_EMBER",    masteryCount: 99, quantity: 0, acquisition: "EARNED_DROP"),  // sahip DEĞİL
            HatParcasi(itemCode: "TEMPEST_RAIKO_FANG",    masteryCount: 500, quantity: 1, acquisition: "EARNED_DROP"), // başka hat
        ]
        let a = HatDerinligi.hesapla(kodlar: bushido, envanter: karisik, currentStreak: 3, maliyet: 25)
        iddia(a.sahiplenilen == 3, "Y2 · sahiplenilen 3 (quantity 0 sayılmaz, başka hat sayılmaz)")
        iddia(a.zincir == 60, "Y2 · aile toplamı 60 — parçanın değil HATTIN sayısı")
        iddia(a.kazanilmisZincir == 50, "Y2 · kazanılmış zincir 50")
        iddia(a.dugumHakki == 2, "Y2 · 60/25 → 2 düğüm hakkı")
        iddia(a.tavan == 3, "Y2 · tavan 3")
        iddia(a.dugum == 2, "Y2 · açık düğüm 2 (hak < tavan)")
        iddia(a.tavaninTuttugu == 0, "Y2 · tavanın tuttuğu 0")
        iddia(a.kazanilmisDugum == 2, "Y2 · kazanılmış düğüm 2 (50/25)")
        iddia(a.ton == "brandMuted", "Y2 · karışımda toplam NÖTR")

        // ── Y3 · TAVAN GERÇEKTEN TUTAR (mandal işler) ────────────────────────
        let dolu: [HatParcasi] = [
            HatParcasi(itemCode: "BUSHIDO_ZANSHIN_BLADE", masteryCount: 100, quantity: 1, acquisition: "EARNED_DROP"),
            HatParcasi(itemCode: "BUSHIDO_ENSO_BRUSH",    masteryCount: 100, quantity: 2, acquisition: "EARNED_RANK"),
            HatParcasi(itemCode: "BUSHIDO_MUSHIN_KEYS",   masteryCount: 100, quantity: 1, acquisition: "EARNED_EVENT"),
        ]
        let b = HatDerinligi.hesapla(kodlar: bushido, envanter: dolu, currentStreak: 5, maliyet: 25)
        iddia(b.dugumHakki == 12, "Y3 · 300/25 → 12 hak")
        iddia(b.dugum == 5, "Y3 · tavan 5 → 5 düğüm (mandal)")
        iddia(b.tavaninTuttugu == 7, "Y3 · 7 düğüm tavanda — gizlenmez, yazılır")
        iddia(b.kazanilmisDugum == 5, "Y3 · kazanılmış düğüm de tavanla sınırlı")
        iddia(b.ton == "brandGold", "Y3 · tamamı kazanılmış → altın")
        let c = HatDerinligi.hesapla(kodlar: bushido, envanter: dolu, currentStreak: 0, maliyet: 25)
        iddia(c.dugum == 0 && c.tavaninTuttugu == 12, "Y3 · gün 0 → hiçbir düğüm açılmaz, 12'si tavanda yazılır")
        let d = HatDerinligi.hesapla(kodlar: bushido, envanter: dolu, currentStreak: 40, maliyet: 25)
        iddia(d.dugum == 12 && d.tavaninTuttugu == 0, "Y3 · tavan hakkın üstünde → hak kadar")

        // ── satın alınan yalnız → sayılır ama altın yok ──────────────────────
        let alinmis: [HatParcasi] = [
            HatParcasi(itemCode: "BUSHIDO_ZANSHIN_BLADE", masteryCount: 250, quantity: 1, acquisition: "PURCHASED_GOLD"),
        ]
        let e = HatDerinligi.hesapla(kodlar: bushido, envanter: alinmis, currentStreak: 10, maliyet: 25)
        iddia(e.zincir == 250 && e.dugum == 10, "Y2 · satın alınan parça SAYILIR (gizlenmez)")
        iddia(e.kazanilmisDugum == 0, "Y2 · …ama kazanılmış düğüm 0")
        iddia(e.ton == "brandMuted", "Y2 · …ve altın giymez")

        // ── kenarlar ──────────────────────────────────────────────────────────
        iddia(HatDerinligi.hesapla(kodlar: bushido, envanter: [], currentStreak: 9, maliyet: 25) == .bos
              || HatDerinligi.hesapla(kodlar: bushido, envanter: [], currentStreak: 9, maliyet: 25).zincir == 0,
              "Y2 · boş envanter → sıfır")
        iddia(HatDerinligi.hesapla(kodlar: bushido, envanter: [], currentStreak: 9, maliyet: 25).ton == "brandMuted",
              "Y2 · boşluk altın değildir")
        let eksi: [HatParcasi] = [
            HatParcasi(itemCode: "BUSHIDO_ZANSHIN_BLADE", masteryCount: -7, quantity: 1, acquisition: "EARNED_DROP"),
        ]
        iddia(HatDerinligi.hesapla(kodlar: bushido, envanter: eksi, currentStreak: 1, maliyet: 25).zincir == 0,
              "Y2 · negatif sayaç sıfıra kırpılır")

        // ── Y11 · merdiven dürüst: kesin artan, ilk düğüm 1, beş kademe ──────
        let k = HatDerinligi.kademeDugumleri
        iddia(k.count == 5, "Y11 · beş kademe")
        iddia(k.first == 1, "Y11 · ilk kademe 1. düğümde — ilk düğüm bir şey AÇAR")
        iddia(zip(k, k.dropFirst()).allSatisfy { $0 < $1 }, "Y11 · kesin artan")
        iddia(HatDerinligi.acikKademeler(dugum: 5) == [1, 3, 5], "Y11 · 5 düğüm → [1,3,5]")
        iddia(HatDerinligi.acikKademeler(dugum: 0) == [], "Y11 · 0 düğüm → hiçbiri")
        iddia(HatDerinligi.sonrakiKademe(dugum: 0) == 1, "Y11 · sonraki(0) → 1")
        iddia(HatDerinligi.sonrakiKademe(dugum: 5) == 8, "Y11 · sonraki(5) → 8")
        iddia(HatDerinligi.sonrakiKademe(dugum: 12) == nil, "Y11 · sonraki(12) → yok")

        // ── [K] kademeler: 15 kayıt, her hatta 5, adlar tekil, düğümler merdivenle bire bir ─
        let hepsi = HatDerinligiKademeleri.hepsi
        iddia(hepsi.count == 15, "Y4 · 15 kademe")
        for hat in ["bushido", "tempest", "tetsu"] {
            let h = HatDerinligiKademeleri.hattin(hat)
            iddia(h.count == 5, "Y4 · \(hat) 5 kademe")
            iddia(h.map(\.dugum) == k, "Y4 · \(hat) düğümleri merdivenle birebir")
            iddia(h.allSatisfy { !$0.ad.isEmpty && !$0.cumle.isEmpty }, "Y4 · \(hat) ad+cümle dolu")
        }
        iddia(Set(hepsi.map(\.ad)).count == 15, "Y4 · kademe adları tekil")
        iddia(HatDerinligiKademeleri.kademe(hat: "tetsu", dugum: 1)?.ad == "COLD IRON", "Y4 · tetsu.d1 = COLD IRON")
        iddia(HatDerinligiKademeleri.ulasilan(hat: "bushido", dugum: 4)?.ad == "QUIET EDGE", "Y4 · bushido 4 düğüm → QUIET EDGE")
        iddia(HatDerinligiKademeleri.sonraki(hat: "bushido", dugum: 4)?.ad == "NO WASTED MOTION", "Y4 · bushido 4 → sonraki NO WASTED MOTION")
        iddia(HatDerinligiKademeleri.ulasilan(hat: "bushido", dugum: 0) == nil, "Y4 · 0 düğüm → kademe yok")
        iddia(HatDerinligiKademeleri.sonraki(hat: "tetsu", dugum: 12) == nil, "Y4 · 12 → sonraki yok")
        iddia(HatDerinligiKademeleri.hattin("nope").isEmpty, "Y4 · bilinmeyen hat → boş (uydurulmaz)")
        iddia(HatDerinligiKademeleri.hatMantrasi("bushido") != nil, "Y4 · bushido mantrası var")
        iddia(HatDerinligiKademeleri.hatMantrasi("nope") == nil, "Y4 · bilinmeyen hat mantrası yok")
        iddia(!HatDerinligiKademeleri.sistemMantrasi.isEmpty, "Y4 · sistem mantrası dolu")

        // ── Sonuç ───────────────────────────────────────────────────────────
        if dusen.isEmpty {
            print("HAT DERİNLİĞİ ÇEKİRDEK SINAVI 🟢 — \(sayac) iddia tuttu")
            exit(0)
        } else {
            print("HAT DERİNLİĞİ ÇEKİRDEK SINAVI 🔴 — \(dusen.count)/\(sayac) düştü: \(dusen.joined(separator: " | "))")
            exit(1)
        }
    }
}
