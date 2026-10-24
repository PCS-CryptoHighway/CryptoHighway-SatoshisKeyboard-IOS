//
//  sefer_cekirdek_sinav.swift — SeferCekirdegi'nin ÇALIŞAN sınavı (2026-09-10)
//
//  Nöbet (`tools/numbers/sefer_icerik_guard.py` Y4/Y8) bu dosyayı çekirdekle
//  birlikte DERLER ve ÇALIŞTIRIR:
//      xcrun swiftc -O -o <tmp> CryptoHighway/Components/LFAGame/Sefer/SeferCekirdegi.swift \
//                             <SKSayi + bağımlıları (K6 · I-K6-5)> \
//                             tools/sefer/sefer_cekirdek_sinav.swift && <tmp>
//  Çıkış 0 = bütün iddialar tuttu; 1 = bir iddia düştü (düşenler basılır).
//
//  Neden statik regex değil: "hasPrefix var mı" sorusu VARLIK sorgusudur ve
//  kördür — `return true` da regex'i geçer. Çalışan sınav DAVRANIŞI ölçer.
//
//  ⚠ Bu dosya `CryptoHighway/` dışında durur: Xcode hedefine girmez, yalnız
//    nöbet derler. `@main` ile giriş noktası — çok dosyalı derlemede üst düzey
//    ifade yalnız main.swift'te serbesttir.
//

import Foundation

@main
enum SeferCekirdekSinavi {
    static var dusen: [String] = []
    static func iddia(_ kosul: Bool, _ ad: String) { if !kosul { dusen.append(ad) } }

    static func main() {
        // ── Y4 · yalnız kazanılmış parça sefere girer — FAIL-CLOSED ─────────
        iddia(SeferGonderimKapisi.uygunMu(acquisition: "EARNED_DROP") == true, "EARNED_DROP geçer")
        iddia(SeferGonderimKapisi.uygunMu(acquisition: "EARNED_RANK") == true, "EARNED_RANK geçer")
        iddia(SeferGonderimKapisi.uygunMu(acquisition: "EARNED_EVENT") == true, "EARNED_EVENT geçer")
        iddia(SeferGonderimKapisi.uygunMu(acquisition: "PURCHASED_CASH") == false, "PURCHASED_CASH geçmez")
        iddia(SeferGonderimKapisi.uygunMu(acquisition: "PURCHASED_GOLD") == false, "PURCHASED_GOLD geçmez")
        iddia(SeferGonderimKapisi.uygunMu(acquisition: "GRANT_SUB") == false, "GRANT_SUB geçmez")
        iddia(SeferGonderimKapisi.uygunMu(acquisition: "UNKNOWN") == false, "UNKNOWN geçmez")
        iddia(SeferGonderimKapisi.uygunMu(acquisition: nil) == false, "nil FAIL-CLOSED")
        iddia(SeferGonderimKapisi.uygunMu(acquisition: "") == false, "boş FAIL-CLOSED")
        iddia(SeferGonderimKapisi.uygunMu(acquisition: "earned_drop") == false, "küçük harf sözlük dışı — geçmez")
        iddia(SeferGonderimKapisi.retAnahtari(acquisition: "EARNED_DROP") == nil, "uygun parçanın ret cümlesi yok")
        iddia(SeferGonderimKapisi.retAnahtari(acquisition: "PURCHASED_GOLD") == "sefer.reject.bought", "satın alınan → bought cümlesi")
        iddia(SeferGonderimKapisi.retAnahtari(acquisition: "GRANT_SUB") == "sefer.reject.bought", "abonelik hediyesi → bought cümlesi")
        iddia(SeferGonderimKapisi.retAnahtari(acquisition: "UNKNOWN") == "sefer.reject.unknown", "UNKNOWN → unknown cümlesi")
        iddia(SeferGonderimKapisi.retAnahtari(acquisition: nil) == "sefer.reject.unknown", "nil → unknown cümlesi (sebep gizlenmez)")
        // ── Blok 437-I · yol yalnız teçhizat alır (Server seferNesneRedi; KARAR 125 d) ──
        let k = SeferGonderimKapisi.self
        iddia(k.nesneRetAnahtari(itemCode: "GOLD", consumable: false, gameId: "lfa") == "sefer.reject.spent", "GOLD bayraktan bağımsız tüketilir")
        iddia(k.nesneRetAnahtari(itemCode: "H2O", consumable: false, gameId: nil) == "sefer.reject.spent", "H2O tüketilir (teçhizat kolundan önce)")
        iddia(k.nesneRetAnahtari(itemCode: "SCROLL_X", consumable: true, gameId: "lfa") == "sefer.reject.spent", "consumable tüketilir")
        iddia(k.nesneRetAnahtari(itemCode: "SK_SKIN", consumable: false, gameId: nil) == "sefer.reject.notGear", "oyunsuz eşya teçhizat değil")
        iddia(k.nesneRetAnahtari(itemCode: "LFA_BLADE", consumable: false, gameId: "lfa") == nil, "oyuna bağlı teçhizat geçer")
        iddia(k.adayGosterilir(itemCode: "GOLD", consumable: true, gameId: "lfa") == false, "GOLD aday listesinde yok")
        iddia(k.adayGosterilir(itemCode: "SK_SKIN", consumable: false, gameId: nil) == false, "kozmetik aday listesinde yok")
        iddia(k.adayGosterilir(itemCode: "LFA_BLADE", consumable: false, gameId: "lfa") == true, "teçhizat aday listesinde")

        // ── Y8 · kırılım sunucu sayısını yeniden üretir; üretmiyorsa basılmaz ─
        // Sayılar `tools/sefer/ornek.ts` (sunucu) 2026-09-10 koşumundan — elle değil.
        let ornek1 = SeferKirilimi(temelSaatlikP1x: 250_000, saatSayisi: 4,  kademe: "STANDARD",       kademeYuz: 100, seriYuz: 110, siralamaYuz: 100, toplamP1x: 1_100_000)
        let ornek2 = SeferKirilimi(temelSaatlikP1x: 250_000, saatSayisi: 12, kademe: "PARAGON",        kademeYuz: 200, seriYuz: 170, siralamaYuz: 150, toplamP1x: 15_300_000)
        let ornek3 = SeferKirilimi(temelSaatlikP1x: 320_000, saatSayisi: 12, kademe: "ANCIENT",        kademeYuz: 300, seriYuz: 300, siralamaYuz: 200, toplamP1x: 69_120_000)
        let tavan  = SeferKirilimi(temelSaatlikP1x: 500_000, saatSayisi: 12, kademe: "PRIMAL_ANCIENT", kademeYuz: 500, seriYuz: 300, siralamaYuz: 300, toplamP1x: 270_000_000)
        for (ad, k) in [("örnek1", ornek1), ("örnek2", ornek2), ("örnek3", ornek3), ("tavan", tavan)] {
            iddia(SeferKirilimDogrulama.tutarliMi(k), "\(ad) tutarlı")
            iddia(SeferKirilimDogrulama.sunum(k) == .kirilimla(k), "\(ad) kırılımla basılır")
        }
        let sisik = SeferKirilimi(temelSaatlikP1x: 250_000, saatSayisi: 4, kademe: "STANDARD", kademeYuz: 100, seriYuz: 110, siralamaYuz: 100, toplamP1x: 1_100_001)
        iddia(SeferKirilimDogrulama.tutarliMi(sisik) == false, "1 P1X şişik toplam TUTARSIZ")
        iddia(SeferKirilimDogrulama.sunum(sisik) == .yalnizToplam(1_100_001), "tutarsız → yalnız toplam (banka gerçeği), kırılım YOK")
        let eksik = SeferKirilimi(temelSaatlikP1x: 0, saatSayisi: 4, kademe: "STANDARD", kademeYuz: 100, seriYuz: 110, siralamaYuz: 100, toplamP1x: 0)
        iddia(SeferKirilimDogrulama.tutarliMi(eksik) == false, "sıfır taban TUTARSIZ")
        let tasan = SeferKirilimi(temelSaatlikP1x: Int.max / 2, saatSayisi: 12, kademe: "STANDARD", kademeYuz: 500, seriYuz: 300, siralamaYuz: 300, toplamP1x: 1)
        iddia(SeferKirilimDogrulama.tutarliMi(tasan) == false, "taşma sessizce yuvarlanmaz — TUTARSIZ")

        // Dönüş kartı: tutarsız kırılım KUTLANMAZ.
        let etiketler = SeferDonusKarti.Etiketler(tier: "TIER", streak: "STREAK", rank: "RANK")
        let kart = SeferDonusKarti.metin(seferId: "abc", kirilim: ornek3, etiketler: etiketler, dil: .en)
        iddia(kart != nil, "tutarlı kırılım kart üretir")
        iddia(kart?.description == "TIER 3.00x · STREAK 3.00x · RANK 2.00x", "kırılım satırı üç girdiyi RAKAMLA yazar")
        let kartTR = SeferDonusKarti.metin(seferId: "abc", kirilim: ornek3,
                                           etiketler: .init(tier: "KADEME", streak: "SERİ", rank: "SIRALAMA"), dil: .tr)
        iddia(kartTR?.description == "KADEME 3,00x · SERİ 3,00x · SIRALAMA 2,00x", "TR kırılım satırı virgül + sonda x (KARAR 62)")
        iddia(kart?.id == "sefer-abc", "kart kimliği sefer id'sinden")
        iddia(kart?.isMilestone == false, "sefer kilometre taşı değildir")
        iddia(kart?.categoryColorToken == "brandCyan", "kart aksanı mekanik TOKEN (brandCyan) — altın değil, hex değil")
        iddia(kart?.headerKey == "sefer.title" && kart?.titleKey == "sefer.returned.title", "kart anahtarları sözlükten")
        iddia(SeferDonusKarti.metin(seferId: "x", kirilim: sisik, etiketler: etiketler, dil: .en) == nil, "tutarsız kırılım KUTLANMAZ")

        // Çarpan metni (KARAR 62 c): sonda x, iki hane, dilin ayracı.
        iddia(SeferCarpanMetni.carpan(200, dil: .en) == "2.00x", "200 → 2.00x")
        iddia(SeferCarpanMetni.carpan(110, dil: .en) == "1.10x", "110 → 1.10x")
        iddia(SeferCarpanMetni.carpan(105, dil: .en) == "1.05x", "105 → 1.05x")
        iddia(SeferCarpanMetni.carpan(5, dil: .en) == "0.05x", "5 → 0.05x")
        iddia(SeferCarpanMetni.carpan(110, dil: .tr) == "1,10x", "110 → TR 1,10x")
        iddia(SeferCarpanMetni.carpan(5, dil: .tr) == "0,05x", "5 → TR 0,05x")
        iddia(SeferCarpanMetni.carpan(123_456, dil: .tr) == "1.234,56x", "123456 → TR 1.234,56x (binlik)")
        iddia((0...100_000).allSatisfy { y in
            SeferCarpanMetni.carpan(y, dil: .en) == "\(y / 100).\(y % 100 < 10 ? "0" : "")\(y % 100)x".replacingOccurrences(of: "^(\\d+)(\\d{3})\\.", with: "$1,$2.", options: .regularExpression)
        }, "0…100000: yüz tabanlı çarpan tam sayı bölmesiyle aynı rakamı basar (yuvarlama sapmaz)")

        // ── Y8 · dönüş MUTLAK saattir; geri sayım yok ───────────────────────
        var takvim = Calendar(identifier: .gregorian)
        takvim.timeZone = TimeZone(identifier: "Europe/Istanbul")!
        let locale = Locale(identifier: "en_GB")
        let simdi = takvim.date(from: DateComponents(year: 2026, month: 9, day: 10, hour: 9, minute: 40))!
        let ayniGun = takvim.date(byAdding: .hour, value: 12, to: simdi)!
        let ertesiGun = takvim.date(byAdding: .hour, value: 16, to: simdi)!
        let e1 = SeferDonusSaati.etiket(donus: ayniGun, simdi: simdi, takvim: takvim, locale: locale)
        let e2 = SeferDonusSaati.etiket(donus: ertesiGun, simdi: simdi, takvim: takvim, locale: locale)
        iddia(e1 == "21:40", "aynı gün → yalnız saat (\(e1))")
        iddia(e2.contains("01:40") && e2 != "01:40", "başka gün → tarih + saat (\(e2))")
        iddia(SeferDonusSaati.donduMu(donus: ayniGun, simdi: simdi) == false, "henüz dönmedi")
        iddia(SeferDonusSaati.donduMu(donus: ayniGun, simdi: ayniGun) == true, "tam saatinde döndü")

        // ── Sonuç ───────────────────────────────────────────────────────────
        if dusen.isEmpty {
            print("SEFER ÇEKİRDEK SINAVI 🟢 — bütün iddialar tuttu")
            exit(0)
        } else {
            print("SEFER ÇEKİRDEK SINAVI 🔴 — düşen: \(dusen.joined(separator: " | "))")
            exit(1)
        }
    }
}
