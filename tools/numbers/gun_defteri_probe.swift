//
//  gun_defteri_probe.swift — GÜN DEFTERİ çekirdek sınavı
//
//  Kullanım (nöbet bunu kendisi koşar):
//     xcrun swiftc -O CryptoHighway/Components/DayLedger/DayLedgerReading.swift \
//                     tools/numbers/gun_defteri_probe.swift -o /tmp/gun_defteri_probe
//     /tmp/gun_defteri_probe
//
//  Derlenmeyen mutasyon kanıt değildir; bu yüzden kurallar PROZA değil KOD
//  olarak sınanır. Her sınav kendi yasasının adını basar.
//

import Foundation

var kirmizi = 0
var kosan = 0

func sina(_ ad: String, _ kosul: @autoclosure () -> Bool) {
    kosan += 1
    if kosul() {
        print("  ✅ \(ad)")
    } else {
        kirmizi += 1
        print("  ✕ \(ad)")
    }
}

print("══ GÜN DEFTERİ ÇEKİRDEK SINAVI ══")

// ── S1 · SUNUCU SUSUYORSA SATIR YOK (elle yazılı tavana düşmek YASAK) ──────
sina("S1a nil kota → .yok", DayLedgerReading.okuma(kota: nil) == .yok)
sina(
    "S1b tavan 0 → .yok (sıfır tavan bir vaat değildir)",
    DayLedgerReading.okuma(kota: DayLedgerKota(metric: "LOGIN", dailyCap: 0, used: 0, remaining: 0)) == .yok
)
sina("S1c nil düz değer → .yok", DayLedgerReading.okuma(duzDeger: nil) == .yok)
sina("S1d negatif düz değer → .yok", DayLedgerReading.okuma(duzDeger: -3) == .yok)
sina("S1e .yok için sayı metni nil", DayLedgerReading.sayiMetni(.yok) == nil)
sina("S1f .yok için a11y anahtarı nil", DayLedgerReading.a11yAnahtari(.yok) == nil)

// ── S2 · KULLANIM TAVANA KIRPILIR ("52/50" ekrana çıkamaz) ────────────────
let sisen = DayLedgerKota(metric: "OMEGATSU_COMPLETE", dailyCap: 50, used: 52, remaining: 0)
sina("S2a kullanım tavana kırpılır", DayLedgerReading.okuma(kota: sisen) == .kotali(kullanilan: 50, tavan: 50))
sina("S2b kırpılan okuma DOLU sayılır", DayLedgerReading.okuma(kota: sisen).dolu)
sina("S2c metin 50/50", DayLedgerReading.sayiMetni(DayLedgerReading.okuma(kota: sisen)) == "50/50")
let normal = DayLedgerKota(metric: "OMEGATSU_COMPLETE", dailyCap: 50, used: 38, remaining: 12)
sina("S2d 38/50 aynen okunur", DayLedgerReading.sayiMetni(DayLedgerReading.okuma(kota: normal)) == "38/50")
sina("S2e 38/50 dolu DEĞİL", DayLedgerReading.okuma(kota: normal).dolu == false)

// ── S3 · BAYRAĞI KAPALI SATIR HİÇ ÇİZİLMEZ (kilitli/soluk değil) ──────────
let arena = DayLedgerSatir(
    kimlik: "gun.hxp.arena", ritim: .gun, adAnahtari: "dayLedger.row.gun.hxp.arena",
    bayraklar: ["SEASON_ENABLED", "FIGHTARENA_ENABLED"], kotaVar: true
)
let zincir = DayLedgerSatir(
    kimlik: "gun.zincir", ritim: .gun, adAnahtari: "dayLedger.row.gun.zincir",
    bayraklar: [], kotaVar: true
)
sina(
    "S3a iki bayraklı satır tek bayrak açıkken GİZLİ",
    DayLedgerReading.satirDurumu(arena, acikBayraklar: ["SEASON_ENABLED"], okuma: .kotali(kullanilan: 1, tavan: 10))
        == .gizle(.bayrakKapali)
)
sina(
    "S3b iki bayrak da açıkken ÇİZİLİR",
    DayLedgerReading.satirDurumu(
        arena, acikBayraklar: ["SEASON_ENABLED", "FIGHTARENA_ENABLED"], okuma: .kotali(kullanilan: 1, tavan: 10)
    ) == .ciz(.kotali(kullanilan: 1, tavan: 10))
)
sina(
    "S3c bayraksız satır boş bayrak kümesiyle de çizilir",
    DayLedgerReading.satirDurumu(zincir, acikBayraklar: [], okuma: .duz(deger: 3)) == .ciz(.duz(deger: 3))
)
sina(
    "S3d sunucu susuyorsa sebep BAYRAK değil SUNUCU",
    DayLedgerReading.satirDurumu(zincir, acikBayraklar: [], okuma: .yok) == .gizle(.sunucuSusuyor)
)

// ── S4 · DÖRT RİTİM, TAM BİRİ DÖNMEZ ──────────────────────────────────────
sina("S4a dört ritim", DayLedgerRitim.allCases.count == 4)
sina("S4b tam biri dönmez", DayLedgerRitim.allCases.filter { !$0.doner }.count == 1)
sina("S4c dönmeyen KALICI", DayLedgerRitim.allCases.first { !$0.doner } == .kalici)
sina("S4d kalıcı saat cümlesi ayrı anahtar", DayLedgerRitim.kalici.saatAnahtari == "dayLedger.clock.permanent")
sina(
    "S4e her ritmin başlık+saat anahtarı benzersiz",
    Set(DayLedgerRitim.allCases.map(\.saatAnahtari)).count == 4
        && Set(DayLedgerRitim.allCases.map(\.baslikAnahtari)).count == 4
)

// ── S5 · KOTA CÜMLESİ — sessiz kaybın söze döküldüğü yer ──────────────────
sina(
    "S5a bir satır dolduysa cümle GEREKLİ",
    DayLedgerReading.kotaCumlesiGerekliMi([.kotali(kullanilan: 12, tavan: 30), .kotali(kullanilan: 50, tavan: 50)])
)
sina(
    "S5b hiçbiri dolmadıysa cümle YOK (gereksiz uyarı da gürültüdür)",
    DayLedgerReading.kotaCumlesiGerekliMi([.kotali(kullanilan: 12, tavan: 30), .duz(deger: 9)]) == false
)
sina("S5c 0 kullanımda a11y 'henüz bir şey yok' der", DayLedgerReading.a11yAnahtari(.kotali(kullanilan: 0, tavan: 50)) == "dayLedger.a11y.none")
sina("S5d dolu kotada a11y AYRI cümle", DayLedgerReading.a11yAnahtari(.kotali(kullanilan: 50, tavan: 50)) == "dayLedger.a11y.quotaFull")
sina("S5e yolda olan kota normal cümle", DayLedgerReading.a11yAnahtari(.kotali(kullanilan: 38, tavan: 50)) == "dayLedger.a11y.quota")

// ── S6 · TAVAN OLAY SAYAR, PUAN DEĞİL (×2 tavanı OYNATMAZ) ────────────────
sina("S6a çarpan açıkken tavan değişmez", DayLedgerReading.tavanDegisirMi(carpanAktif: true) == false)
sina("S6b çarpan kapalıyken de değişmez", DayLedgerReading.tavanDegisirMi(carpanAktif: false) == false)
sina("S6c tavan sayısı aynı kalır", DayLedgerReading.tavan(50, carpanAktif: true) == 50)

// ── S7 · HAREKET BÜTÇESİ KODLA ÇİVİLİ ─────────────────────────────────────
sina("S7a Reduce Motion'da gecikme 0", DayLedgerReading.varisGecikmesi(5, reduceMotion: true) == 0)
sina("S7b Reduce Motion'da kademe 0", DayLedgerReading.varisKademesi(5, reduceMotion: true) == 0)
sina("S7c kademe tavanı 6", DayLedgerReading.varisKademesi(99, reduceMotion: false) == 6)
sina(
    "S7d varış tavanı 0.21 sn (RDLMotion.stagger × staggerCap)",
    abs(DayLedgerReading.varisGecikmesi(99, reduceMotion: false) - 0.21) < 0.0001
)
sina("S7e negatif indeks 0'a düşer", DayLedgerReading.varisKademesi(-4, reduceMotion: false) == 0)
sina("S7f sürekli efekt YOK", DayLedgerReading.surekliEfektSayisi == 0)
sina(
    "S7g hiçbir gecikme tavanı aşmaz",
    (0...20).allSatisfy { DayLedgerReading.varisGecikmesi($0, reduceMotion: false) <= DayLedgerReading.varisTavaniSn }
)

// ── S8 · SATILMAZ · ERTELEME YOK ──────────────────────────────────────────
sina("S8a satılık öge 0", DayLedgerReading.satilikOgeSayisi == 0)
sina("S8b kota yenileme afordansı REDDEDİLİR", DayLedgerReading.afordansGecerliMi("KOTA_YENILE") == false)
sina("S8c streak freeze REDDEDİLİR", DayLedgerReading.afordansGecerliMi("STREAK_FREEZE") == false)
sina("S8d telafi jetonu REDDEDİLİR", DayLedgerReading.afordansGecerliMi("TELAFI_JETONU") == false)
sina("S8e bilinmeyen ad da REDDEDİLİR (beyaz liste)", DayLedgerReading.afordansGecerliMi("YENI_SATIS_KAPISI") == false)
sina("S8f okuma afordansı geçerli", DayLedgerReading.afordansGecerliMi("SATIR_ACIKLAMASI"))
sina("S8g yasak ile izinli küme kesişmez", DayLedgerReading.izinliAfordanslar.isDisjoint(with: DayLedgerReading.yasakAfordanslar))

// ── S9 · TAKVİM — dürüst yazar, SUÇLAMAZ ──────────────────────────────────
sina("S9a kaçırılan gün etiketlenir", DayLedgerReading.takvimEtiketAnahtari(.kacirildi) == "dayLedger.calendar.missedTag")
sina("S9b gelecek gün etiketsiz", DayLedgerReading.takvimEtiketAnahtari(.gelecek) == nil)
sina("S9c suçlama kapalı", DayLedgerReading.takvimSuclamasi == false)

// ── S10 · GÜN KAPANIŞI dört kalıcı sayacı ADIYLA sayar ────────────────────
sina("S10a dört kalıcı sayaç", DayLedgerReading.gunKapanisSayaclari().count == 4)
sina(
    "S10b sıra metindeki sırayla aynı",
    DayLedgerReading.gunKapanisSayaclari() == [
        "kalici.enUzunSeri", "kalici.enUzunZincir", "kalici.enYuksekAps", "kalici.muhurler",
    ]
)
sina("S10c boş durum anahtarı tanımlı", DayLedgerReading.bosDurumAnahtari == "dayLedger.empty")

print("──────────────────────────────────────────")
if kirmizi == 0 {
    print("✅ ÇEKİRDEK SINAVI: \(kosan) sınav, KIRMIZI YOK")
    exit(0)
} else {
    print("🔴 ÇEKİRDEK SINAVI: \(kosan) sınavdan \(kirmizi) KIRMIZI")
    exit(1)
}
