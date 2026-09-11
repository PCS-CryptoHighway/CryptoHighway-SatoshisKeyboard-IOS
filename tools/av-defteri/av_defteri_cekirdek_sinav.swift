//
//  av_defteri_cekirdek_sinav.swift — AvDefteriCekirdegi'nin ÇALIŞAN sınavı (2026-09-10)
//
//  Nöbet (`tools/numbers/av_defteri_icerik_guard.py` Y17) bu dosyayı çekirdekle
//  birlikte DERLER ve ÇALIŞTIRIR:
//      xcrun swiftc -O -o <tmp> CryptoHighway/Components/LFAGame/AvDefteri/AvDefteriCekirdegi.swift \
//                             tools/av-defteri/av_defteri_cekirdek_sinav.swift && <tmp>
//  Çıkış 0 = bütün iddialar tuttu; 1 = bir iddia düştü (düşenler basılır).
//
//  Neden statik regex değil: "316 yazıyor mu" sorusu VARLIK sorgusudur ve
//  kördür — `return [.temel, .seri, .tahta]` da regex'i geçer. Çalışan sınav
//  DAVRANIŞI ölçer: slot 315 günde açılmaz, 316'da açılır.
//
//  ⚠ Bu dosya `CryptoHighway/` dışında durur: Xcode hedefine girmez, yalnız
//    nöbet derler. `@main` ile giriş noktası.
//

import Foundation

@main
enum AvDefteriCekirdekSinavi {
    static var dusen: [String] = []
    static func iddia(_ kosul: Bool, _ ad: String) { if !kosul { dusen.append(ad) } }

    static func main() {
        let relic = Hedef(tur: .kilitliRelic, kod: "BUSHIDO_ZANSHIN_BLADE", ad: "Zanshin Blade")
        let ilan = Hedef(tur: .kervanIlani, kod: "TETSU_ANVIL", ad: "Tetsu Anvil")
        let klavye = Hedef(tur: .kusanilamayanKlavye, kod: "KEYBOARD", ad: "Keyboard")
        let paket = Hedef(tur: .nakitPaket, kod: "starter_499", ad: "Starter")

        // ── KURAL 1 · TEK HEDEF; eşikler sunucu aynası ──────────────────────
        iddia(AvDefteriAynasi.seriSeviye2Gun == 316, "STREAK_LEVEL_2 aynası 316")
        iddia(AvDefteriAynasi.tahtaEsyaSiraTavani == 25, "Normal rankEnd aynası 25")
        iddia(SlotHesabi.acikSlotlar(seriGunu: 0, aylikTahtayiEsyaSiralarindaBitirdiMi: false) == [.temel], "gün 1: yalnız temel slot")
        iddia(SlotHesabi.acikSlotlar(seriGunu: 315, aylikTahtayiEsyaSiralarindaBitirdiMi: false) == [.temel], "315 gün: seri slotu AÇILMAZ")
        iddia(SlotHesabi.acikSlotlar(seriGunu: 316, aylikTahtayiEsyaSiralarindaBitirdiMi: false) == [.temel, .seri], "316 gün: seri slotu açılır")
        iddia(SlotHesabi.acikSlotlar(seriGunu: 0, aylikTahtayiEsyaSiralarindaBitirdiMi: true) == [.temel, .tahta], "aylık eşya sırası: tahta slotu açılır")
        iddia(SlotHesabi.kapasite(seriGunu: 640, aylikTahtayiEsyaSiralarindaBitirdiMi: true) == 3, "tavan 3 slot")
        iddia(SlotHesabi.aylikBitisSayilirMi(sonAylikSira: 25) == true, "aylık 25. sıra sayılır (eşya öder)")
        iddia(SlotHesabi.aylikBitisSayilirMi(sonAylikSira: 26) == false, "aylık 26. sıra SAYILMAZ (Basic consumable)")
        iddia(SlotHesabi.aylikBitisSayilirMi(sonAylikSira: nil) == false, "aylık sıra yok → sayılmaz")
        iddia(SlotHesabi.aylikBitisSayilirMi(sonAylikSira: 0) == false, "sıra 0 geçersiz → sayılmaz")
        iddia(AvSlotu.temel.esik == nil, "temel slotun eşiği yok")
        iddia(AvSlotu.seri.esik == 316 && AvSlotu.tahta.esik == 25, "slot eşikleri aynadan")
        // Temel slot NÖTR DEĞİL: bedelsiz açık olmak satın alınmış olmak
        // değildir; nötr dil SATIN ALINANA ayrılmıştır (sunucu A2).
        iddia(AvSlotu.temel.tokenAdi == "brandGold", "temel slot da kazanım dilinde")
        iddia(AvSlotu.seri.tokenAdi == "brandGold" && AvSlotu.tahta.tokenAdi == "brandGold", "kazanılan slot brandGold")
        iddia(SlotHesabi.seritAnahtari(.seri, acik: false) == "hunt.slot.streak.opens", "kilitli slot ŞARTINI yazar")
        iddia(SlotHesabi.seritAnahtari(.tahta, acik: true) == "hunt.slot.earned", "açık slot EARNED")

        // ── KURAL 2 · HAK: günün ilk zincirinden, günde bir ─────────────────
        iddia(AvDefteriAynasi.gunlukHakSayisi == 1, "günde 1 hak")
        iddia(HakHesabi.hakVarMi(bugunIlkZincirTamamlandi: true, bugunHakKullanildi: false) == true, "ilk zincir + kullanılmamış → hak var")
        iddia(HakHesabi.hakVarMi(bugunIlkZincirTamamlandi: true, bugunHakKullanildi: true) == false, "bugün kullanıldı → hak yok")
        iddia(HakHesabi.hakVarMi(bugunIlkZincirTamamlandi: false, bugunHakKullanildi: false) == false, "zincir yok → hak yok")
        iddia(HakHesabi.hedefKonabilirMi(mevcutHedefSayisi: 0, kapasite: 1, hakVarMi: true) == true, "boş slot + hak → konur")
        iddia(HakHesabi.hedefKonabilirMi(mevcutHedefSayisi: 1, kapasite: 1, hakVarMi: true) == false, "slot dolu → hak olsa da konmaz")
        iddia(HakHesabi.hedefKonabilirMi(mevcutHedefSayisi: 0, kapasite: 1, hakVarMi: false) == false, "hak yok → boş slot olsa da konmaz")
        iddia(HakHesabi.birakmaHakIsterMi() == false, "bırakmak hak istemez")
        iddia(HakHesabi.durumAnahtari(bugunIlkZincirTamamlandi: false, bugunHakKullanildi: false) == "hunt.right.none", "zincir yok → right.none")
        iddia(HakHesabi.durumAnahtari(bugunIlkZincirTamamlandi: true, bugunHakKullanildi: false) == "hunt.right.ready", "hazır → right.ready")
        iddia(HakHesabi.durumAnahtari(bugunIlkZincirTamamlandi: true, bugunHakKullanildi: true) == "hunt.right.used", "kullanıldı → right.used")

        // ── KURAL 3 · MESAFE hedefin dilinde; okunur, üretilmez ─────────────
        let k = MesafeHesabi.kervan(enUcuzIlanP1x: 2_400_000, bakiyeP1x: 0)
        iddia(k?.birim == .p1x && k?.deger == 2_400_000 && k?.menzilde == false, "kervan: 2.4M P1X kalan")
        iddia(k?.anahtar == "hunt.distance.p1x", "kervan uzak → distance.p1x")
        let kMenzil = MesafeHesabi.kervan(enUcuzIlanP1x: 2_400_000, bakiyeP1x: 2_400_000)
        iddia(kMenzil?.menzilde == true && kMenzil?.deger == 0, "bakiye = fiyat → menzilde, kalan 0")
        iddia(kMenzil?.anahtar == "hunt.distance.inRange.caravan", "kervan menzil → inRange.caravan")
        iddia(MesafeHesabi.kervan(enUcuzIlanP1x: 100, bakiyeP1x: 5_000)?.deger == 0, "bakiye > fiyat → negatif basılmaz")
        iddia(MesafeHesabi.kervan(enUcuzIlanP1x: nil, bakiyeP1x: 5_000) == nil, "ilan yok → mesafe yok (uydurma fiyat yok)")
        iddia(MesafeHesabi.kervan(enUcuzIlanP1x: 0, bakiyeP1x: 5_000) == nil, "fiyat 0 geçersiz → mesafe yok")
        let t = MesafeHesabi.tahta(gunlukSira: 37)
        iddia(t?.birim == .basamak && t?.deger == 12 && t?.menzilde == false, "sıra 37 → 12 basamak")
        iddia(t?.anahtar == "hunt.distance.places", "tahta uzak → distance.places")
        iddia(MesafeHesabi.tahta(gunlukSira: 25)?.menzilde == true, "sıra 25 → menzilde (eşya sırası)")
        iddia(MesafeHesabi.tahta(gunlukSira: 26)?.menzilde == false, "sıra 26 → menzil DIŞI (Basic)")
        iddia(MesafeHesabi.tahta(gunlukSira: 1)?.deger == 0, "sıra 1 → kalan 0")
        iddia(MesafeHesabi.tahta(gunlukSira: nil) == nil, "sıra yok → mesafe yok")
        iddia(MesafeHesabi.tahta(gunlukSira: 0) == nil, "sıra 0 geçersiz → mesafe yok")
        let z = MesafeHesabi.zincir(bugunTamamlanan: 3)
        iddia(z.birim == .zincir && z.deger == 3 && z.menzilde == false, "zincir: SAYIM 3, menzil kavramı yok")
        iddia(z.anahtar == "hunt.compass.drop", "zincir → compass.drop")
        iddia(MesafeHesabi.zincir(bugunTamamlanan: -4).deger == 0, "negatif zincir → 0")
        let relicSatirlar = MesafeHesabi.hedefIcin(relic, enUcuzIlanP1x: 2_400_000, bakiyeP1x: 100, gunlukSira: 37, bugunTamamlananZincir: 3)
        iddia(relicSatirlar.map(\.birim) == [.p1x, .basamak, .zincir], "relic: P1X · places · chains")
        let relicIlansiz = MesafeHesabi.hedefIcin(relic, enUcuzIlanP1x: nil, bakiyeP1x: 100, gunlukSira: nil, bugunTamamlananZincir: 0)
        iddia(relicIlansiz.map(\.birim) == [.zincir], "relic ilansız+sırasız: yalnız chains")
        let ilanSatirlar = MesafeHesabi.hedefIcin(ilan, enUcuzIlanP1x: 900_000, bakiyeP1x: 100, gunlukSira: 3, bugunTamamlananZincir: 9)
        iddia(ilanSatirlar.map(\.birim) == [.p1x], "kervan ilanı: yalnız P1X (mesafe_birimleri aynası)")
        let klavyeSatirlar = MesafeHesabi.hedefIcin(klavye, enUcuzIlanP1x: nil, bakiyeP1x: 0, gunlukSira: 5, bugunTamamlananZincir: 1)
        iddia(klavyeSatirlar.map(\.birim) == [.basamak, .zincir], "klavye ilansız: places · chains")
        iddia(MesafeHesabi.menzildeMi(relic, satirlar: relicSatirlar) == false, "relic uzak → menzilde değil")
        let relicMenzil = MesafeHesabi.hedefIcin(relic, enUcuzIlanP1x: 100, bakiyeP1x: 100, gunlukSira: 40, bugunTamamlananZincir: 0)
        iddia(MesafeHesabi.menzildeMi(relic, satirlar: relicMenzil) == true, "kervan karşılandı → menzilde")
        // PARA KISALTILMAZ — eski sınav "2.4M" bekliyordu ve o beklenti
        // yasanın kendisini sınıyordu (bkz. `p1xYazimi` künyesi).
        iddia(MesafeHesabi.p1xYazimi(2_400_000) == "2,400,000", "milyon gruplu")
        iddia(MesafeHesabi.p1xYazimi(312_000) == "312,000", "yüz bin gruplu")
        iddia(MesafeHesabi.p1xYazimi(950) == "950", "üç basamak ayraçsız")
        iddia(MesafeHesabi.p1xYazimi(1_000) == "1,000", "dört basamakta ilk ayraç")
        // 🔴 YUVARLAMA YÖNÜ: kısaltıcı bunu "2.5M" yazıyordu — borcu EKSİK
        //    gösteren, yani oyuncunun LEHİNE bir yuvarlama.
        iddia(MesafeHesabi.p1xYazimi(2_450_000) == "2,450,000", "yuvarlama yok")
        iddia(MesafeHesabi.p1xYazimi(-5) == "0", "negatif → 0")

        // ── KURAL 4 · PAKET sayaçsız ────────────────────────────────────────
        iddia(HedefTuru.nakitPaket.ilerlemeCubuguVarMi == false, "paket: çubuk yok")
        iddia(HedefTuru.nakitPaket.bildirimVarMi == false, "paket: bildirim yok")
        iddia(HedefTuru.nakitPaket.daraltmaVarMi == false, "paket: daraltma yok")
        iddia(HedefTuru.kilitliRelic.ilerlemeCubuguVarMi && HedefTuru.kervanIlani.ilerlemeCubuguVarMi && HedefTuru.kusanilamayanKlavye.ilerlemeCubuguVarMi, "kazanılabilir türler çubuk alır")
        iddia(MesafeHesabi.hedefIcin(paket, enUcuzIlanP1x: 100, bakiyeP1x: 0, gunlukSira: 1, bugunTamamlananZincir: 9).isEmpty, "paket: mesafe satırı BOŞ")
        iddia(MesafeHesabi.menzildeMi(paket, satirlar: [Mesafe(birim: .p1x, deger: 0, menzilde: true, anahtar: "x")]) == false, "paket: menzil hiç doğmaz")
        iddia(PusulaAnahtari.satirlar(paket, enUcuzIlanP1x: nil, ilanKalktiMi: false, gunlukSira: nil) == ["hunt.pack.note"], "paket: yalnız nötr not")

        // ── PUSULA ──────────────────────────────────────────────────────────
        iddia(PusulaAnahtari.satirlar(relic, enUcuzIlanP1x: nil, ilanKalktiMi: false, gunlukSira: nil) == ["hunt.compass.noListing", "hunt.compass.unranked", "hunt.compass.drop"], "relic ilansız+sırasız pusula")
        iddia(PusulaAnahtari.satirlar(relic, enUcuzIlanP1x: 5, ilanKalktiMi: false, gunlukSira: 8) == ["hunt.compass.board", "hunt.compass.drop"], "relic ilanlı+sıralı pusula")
        iddia(PusulaAnahtari.satirlar(ilan, enUcuzIlanP1x: nil, ilanKalktiMi: true, gunlukSira: 1) == ["hunt.compass.listingGone"], "ilan kalktı → listingGone, hedef silinmez")
        iddia(PusulaAnahtari.satirlar(ilan, enUcuzIlanP1x: 7, ilanKalktiMi: false, gunlukSira: 1).isEmpty, "ilan canlı → pusula boş (mesafe konuşur)")

        // ── AİLE (sunucu daraltma sözleşmesinin aynası) ─────────────────────
        iddia(AileAnahtari.aile(relic) == "set:BUSHIDO", "relic → set:BUSHIDO")
        iddia(AileAnahtari.aile(ilan) == "set:TETSU", "ilan (set parçası) → set:TETSU")
        iddia(AileAnahtari.aile(klavye) == "keys", "klavye → keys")
        iddia(AileAnahtari.aile(paket) == nil, "paket → aile yok")
        iddia(AileAnahtari.aile(Hedef(tur: .kervanIlani, kod: "TEMPEST_ARASHI_KEYS", ad: "")) == "set:TEMPEST", "set klavyesi ilanı → önce set")
        iddia(AileAnahtari.aile(Hedef(tur: .kervanIlani, kod: "KEYBOARD", ad: "")) == "keys", "düz klavye ilanı → keys")
        iddia(AileAnahtari.aile(Hedef(tur: .kervanIlani, kod: "PRISM_REFRACTOR", ad: "")) == "item:PRISM_REFRACTOR", "set dışı ilan → item:CODE")
        iddia(AileAnahtari.aile(Hedef(tur: .kilitliRelic, kod: "MOMENTUM_LENS", ad: "")) == "item:MOMENTUM_LENS", "set dışı relic → item:CODE")
        iddia(AileAnahtari.uyeMi("BUSHIDO_ENSO_BRUSH", aile: "set:BUSHIDO") == true, "aynı set üye")
        iddia(AileAnahtari.uyeMi("TEMPEST_RAIKO_FANG", aile: "set:BUSHIDO") == false, "başka set üye değil")
        iddia(AileAnahtari.uyeMi("BUSHIDOX_FAKE", aile: "set:BUSHIDO") == false, "önek alt-dizesi üye DEĞİL ('_' zorunlu)")
        iddia(AileAnahtari.uyeMi("TEMPEST_ARASHI_KEYS", aile: "keys") == true, "*_KEYS keys ailesinde")
        iddia(AileAnahtari.uyeMi("KEYBOARD", aile: "keys") == true, "KEYBOARD keys ailesinde")
        iddia(AileAnahtari.uyeMi("KEYBOARDX", aile: "keys") == false, "KEYBOARDX keys DEĞİL")
        iddia(AileAnahtari.uyeMi("GOLD", aile: "item:GOLD") == true, "item:CODE tam eşleşir")
        iddia(AileAnahtari.uyeMi("GOLD", aile: "yok:GOLD") == false, "bilinmeyen aile → üye değil (fail-closed)")

        // ── KURAL 5 · BİLDİRİM satış cümlesi taşımaz; görsel dil ────────────
        iddia(BildirimKurali.satisCumlesiIceriyorMu("Zanshin Blade is within reach — your P1X covers the cheapest listing.") == false, "menzil cümlesi temiz")
        iddia(BildirimKurali.satisCumlesiIceriyorMu("2 days left — buy Gold now") == true, "satış cümlesi yakalanır (EN)")
        iddia(BildirimKurali.satisCumlesiIceriyorMu("Hedefine 2 gün kaldı, şimdi Gold satın al") == true, "satış cümlesi yakalanır (TR)")
        iddia(BildirimKurali.satisCumlesiIceriyorMu("Premium bundle unlocked") == true, "premium yakalanır")
        iddia(BildirimKurali.basilirMi(relic, metin: "within reach") == true, "relic temiz metin → basılır")
        iddia(BildirimKurali.basilirMi(relic, metin: "within reach — upgrade now") == false, "satış cümlesi → basılmaz")
        iddia(BildirimKurali.basilirMi(paket, metin: "within reach") == false, "paket → asla basılmaz")
        iddia(GorselDil.token(edinim: "kazanilan") == "brandGold", "kazanılan → brandGold")
        iddia(GorselDil.token(edinim: "menzilde") == "brandCyan", "menzilde → brandCyan")
        iddia(GorselDil.token(edinim: "acik") == "colorTextDark", "açık → nötr")
        iddia(GorselDil.token(edinim: "satin-alinan") == "colorTextDark", "satın alınan → nötr")
        iddia(GorselDil.hedefKartiToken(relic, menzilde: false) == "colorTextDark", "hedef kartı nötr")
        iddia(GorselDil.hedefKartiToken(relic, menzilde: true) == "brandCyan", "menzilde okuma rengi")
        iddia(GorselDil.hedefKartiToken(paket, menzilde: true) == "colorTextDark", "paket hep nötr")
        iddia(GorselDil.hedefKartiToken(relic, menzilde: true) != "brandGold" && GorselDil.hedefKartiToken(relic, menzilde: false) != "brandGold", "hedef kartı ASLA brandGold")

        if dusen.isEmpty {
            print("✅ AvDefteriCekirdegi sınavı: bütün iddialar tuttu")
            exit(0)
        }
        print("🔴 AvDefteriCekirdegi sınavı: \(dusen.count) iddia düştü")
        for d in dusen { print("   ✕ \(d)") }
        exit(1)
    }
}
