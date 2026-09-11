//
//  dolap_cekirdek_sinav.swift
//  THE PROOF LOCKER — çekirdek sınavı (ÇALIŞAN kanıt, 2026-09-11).
//
//  Koşum:
//    swiftc -O CryptoHighway/Components/Locker/KazanimDolabiCekirdegi.swift \
//           tools/kazanim-dolabi/dolap_cekirdek_sinav.swift -o /tmp/dolap && /tmp/dolap
//
//  Çıkış 0 → yeşil. Başka her şey KIRMIZI.
//  "Tests: 0 total" bir başarı değil bir körlüktür: aşağıda çalıştırılan
//  iddia sayısı basılır ve SIFIRSA sınav kendini düşürür.
//
//  ⚠ `@main` ile giriş noktası: çok dosyalı derlemede üst düzey ifade
//    yalnız main.swift'te serbesttir (emsal: tools/kavsak-sinavi/…).
//
import Foundation

var kosan = 0
var dusen: [String] = []

func iddia(_ ad: String, _ kosul: @autoclosure () -> Bool) {
    kosan += 1
    if !kosul() { dusen.append(ad) }
}

// KANONİK merdiven — `StreakBadge.swift`ten AYNEN. Çekirdek bu diziyi
// İÇERMEZ; sınav onu dışarıdan verir ve nöbet ikisinin eşitliğini denetler.
let KANONIK: [Int] = [7, 30, 90, 365, 730, 1280]

func kazanilmisAdet(_ seri: Int) -> Int {
    KazanimDolabi.nobetKarolari(seri: seri, basamaklar: KANONIK)
        .filter { $0.hal.kazanilmisMi }.count
}

@main
struct DolapSinavi {
  static func main() {

// ══════════════════════════════════════════════════════════════════════════
// 1. NÖBET — sınır sınavı. Bu on dört satır, StreakHubView'ın CANLI
//    `earned = streak > 0 && tier.rawValue >= current.rawValue` kuralının
//    ürettiği sayılarla BİREBİR aynıdır. İki yüzey aynı merdiveni saymazsa
//    dolap üçüncü bir merdiven doğurmuş olur.
// ══════════════════════════════════════════════════════════════════════════
let sinirlar: [(Int, Int)] = [
    (0, 0), (1, 1), (6, 1),
    (7, 2), (29, 2),
    (30, 3), (89, 3),
    (90, 4), (364, 4),
    (365, 5), (729, 5),
    (730, 6), (1279, 6),
    (1280, 7), (5000, 7),
]
for (seri, beklenen) in sinirlar {
    iddia("nobet sınır seri=\(seri) → \(beklenen)", kazanilmisAdet(seri) == beklenen)
}

iddia("nöbet karo sayısı = basamak+1", KazanimDolabi.nobetKarolari(seri: 0, basamaklar: KANONIK).count == KANONIK.count + 1)
iddia("sıfırda hiçbiri kazanılmış değil", KazanimDolabi.nobetKarolari(seri: 0, basamaklar: KANONIK).allSatisfy { $0.hal == .kilitli })
iddia("sıfırda karolar YİNE ÇİZİLİR (gizlenmez)", KazanimDolabi.nobetKarolari(seri: 0, basamaklar: KANONIK).count == 7)
iddia("her nöbet karosu anahtarını taşır", KazanimDolabi.nobetKarolari(seri: 0, basamaklar: KANONIK).allSatisfy { !$0.anahtarAnahtari.isEmpty && $0.anahtarSayilari.count == 1 })

// Merdiven MONOTON: seri büyüdükçe kazanılmış sayısı asla azalmaz.
var oncekiAdet = -1
for seri in 0...1400 {
    let a = kazanilmisAdet(seri)
    if a < oncekiAdet { dusen.append("monotonluk kırıldı seri=\(seri)") ; break }
    oncekiAdet = a
}
kosan += 1

// ══════════════════════════════════════════════════════════════════════════
// 2. KAVŞAK — sahipsiz PREMIUM karo ÇİZİLMEZ · HXP sunucudan TÜRETİLİR
// ══════════════════════════════════════════════════════════════════════════
let satirlar = [
    DolapSezonSatiri(kademe: 1,  serit: "FREE",    alindi: true,  alinabilir: false),
    DolapSezonSatiri(kademe: 10, serit: "FREE",    alindi: false, alinabilir: true),
    DolapSezonSatiri(kademe: 30, serit: "FREE",    alindi: false, alinabilir: false),
    DolapSezonSatiri(kademe: 10, serit: "PREMIUM", alindi: false, alinabilir: false),
    DolapSezonSatiri(kademe: 1,  serit: "PREMIUM", alindi: true,  alinabilir: false),
]
let kavsak = KazanimDolabi.kavsakKarolari(satirlar: satirlar, xpPerTier: 400, sezonKodu: "S3")

iddia("sahipsiz PREMIUM karo ÇİZİLMEZ", kavsak.count == 4)
iddia("sahipsiz PREMIUM hiçbir karoda yok", !kavsak.contains { $0.id == "kavsak.10.PREMIUM" })
iddia("sahiplenilmiş PREMIUM = satın alınan dili", kavsak.first { $0.id == "kavsak.1.PREMIUM" }?.hal == .satinAlinmis)
iddia("alınmış FREE = kazanılan dili", kavsak.first { $0.id == "kavsak.1.FREE" }?.hal == .kazanilmis)
iddia("alınabilir FREE kazanılmıştır ve BEKLER", kavsak.first { $0.id == "kavsak.10.FREE" }.map { $0.hal == .kazanilmis && $0.bekliyor } == true)
iddia("ulaşılmamış FREE kilitli ama çizili", kavsak.first { $0.id == "kavsak.30.FREE" }?.hal == .kilitli)
iddia("kilitli karo anahtarını YAZAR", kavsak.first { $0.id == "kavsak.30.FREE" }?.anahtarSayilari == [30, 12000])
iddia("HXP sunucunun xpPerTier'ından TÜRETİLİR", kavsak.first { $0.id == "kavsak.10.FREE" }?.anahtarSayilari == [10, 4000])
iddia("sezon kodu SUNUCUDAN taşınır", kavsak.allSatisfy { $0.anahtarMetni == "S3" })

// Eski ekonomi (1000/kademe) hâlâ canlıysa DOLAP KENDİNİ DÜZELTİR —
// istemcide düzeltilecek bir sabit yok.
let eski = KazanimDolabi.kavsakKarolari(satirlar: satirlar, xpPerTier: 1000, sezonKodu: "S1")
iddia("ekonomi değişince eşik KENDİLİĞİNDEN değişir", eski.first { $0.id == "kavsak.10.FREE" }?.anahtarSayilari == [10, 10000])

// ══════════════════════════════════════════════════════════════════════════
// 3. MÜHÜR — TEK karo · nil ≠ 0 · vaat yok
// ══════════════════════════════════════════════════════════════════════════
iddia("mühür nil → kilitli + kendi reçetesi", KazanimDolabi.muhurKarosu(sayac: nil).hal == .kilitli
    && KazanimDolabi.muhurKarosu(sayac: nil).anahtarAnahtari == "locker.key.seal.noOrder")
iddia("mühür nil'de sayaç BASMAZ", KazanimDolabi.muhurKarosu(sayac: nil).anahtarSayilari.isEmpty)
iddia("mühür 0 ≠ nil (ayrı reçete)", KazanimDolabi.muhurKarosu(sayac: 0).anahtarAnahtari == "locker.key.seal")
iddia("mühür 0 → kilitli", KazanimDolabi.muhurKarosu(sayac: 0).hal == .kilitli)
// 🔴 ZEROLAW — kımıldamamış sayaç RAKAM BASMAZ.
iddia("ZeroLaw: 0'da sayı yazılmaz", KazanimDolabi.muhurKarosu(sayac: 0).anahtarSayilari.isEmpty)
iddia("mühür 1 → kazanılmış", KazanimDolabi.muhurKarosu(sayac: 1).hal == .kazanilmis)
iddia("mühür 1 → sayılı reçete", KazanimDolabi.muhurKarosu(sayac: 1).anahtarAnahtari == "locker.key.seal.held")
iddia("mühür 3 → sayaç taşınır", KazanimDolabi.muhurKarosu(sayac: 3).anahtarSayilari == [3])
iddia("üç mühür reçetesi AYRI", Set([
    KazanimDolabi.muhurKarosu(sayac: nil).anahtarAnahtari,
    KazanimDolabi.muhurKarosu(sayac: 0).anahtarAnahtari,
    KazanimDolabi.muhurKarosu(sayac: 2).anahtarAnahtari,
]).count == 3)

// ══════════════════════════════════════════════════════════════════════════
// 4. GÖRSEL DİL — kazanılan ile satın alınan ASLA aynı hex
// ══════════════════════════════════════════════════════════════════════════
iddia("kazanılmış = brandGold", KaroHali.kazanilmis.token == "brandGold")
iddia("satın alınmış = kervanAltini", KaroHali.satinAlinmis.token == "kervanAltini")
iddia("kilitli = brandMuted", KaroHali.kilitli.token == "brandMuted")
iddia("üç token de AYRI", Set([KaroHali.kazanilmis, .satinAlinmis, .kilitli].map { $0.token }).count == 3)
iddia("satın alınan brandGold'a ASLA dokunmaz", KaroHali.satinAlinmis.token != KaroHali.kazanilmis.token)
// Ham hex bir KOPYADIR; kopyalar ayrışır. Hex'in tek evi Color.swift.
iddia("çekirdek HAM HEX taşımaz", [KaroHali.kazanilmis, .satinAlinmis, .kilitli]
    .allSatisfy { !$0.token.allSatisfy { c in c.isHexDigit } })
iddia("kilitli renksiz ve solar", KaroHali.kilitli.doygunluk == 0 && KaroHali.kilitli.opaklik == 0.35)
iddia("satın alınan SOLMAZ (kilit değil)", KaroHali.satinAlinmis.doygunluk == 1 && KaroHali.satinAlinmis.opaklik == 1)

// ══════════════════════════════════════════════════════════════════════════
// 5. SAYAÇ — satın alınan kanıt PAYDASINA girmez
// ══════════════════════════════════════════════════════════════════════════
let tam = KazanimDolabi.dolap(
    seri: 30, basamaklar: KANONIK,
    sezonSatirlari: satirlar, xpPerTier: 400, sezonKodu: "S3",
    muhurSayaci: 1
)
let sayac = KazanimDolabi.kanitSayaci(tam)
iddia("satın alınan karo paydaya girmez", sayac.toplam == tam.count - 1)
iddia("kazanılmış sayısı doğru", sayac.kazanilmis == 3 + 2 + 1)
iddia("boş dolap sıfır kanıt demek", KazanimDolabi.bos(KazanimDolabi.dolap(
    seri: 0, basamaklar: KANONIK, sezonSatirlari: [], xpPerTier: 400, sezonKodu: "S3", muhurSayaci: nil)))
iddia("bir kanıt varsa dolap boş DEĞİL", !KazanimDolabi.bos(tam))

// ══════════════════════════════════════════════════════════════════════════
// 6. KANAL — her rayın canlı yazıcısı ve varış ekranı YAZILI
// ══════════════════════════════════════════════════════════════════════════
for ray in DolapRayi.allCases {
    iddia("kanal boş değil: \(ray.rawValue)", !ray.kanalKaynagi.isEmpty && ray.kanalKaynagi.hasPrefix("src/"))
    iddia("rol çapası boş değil: \(ray.rawValue)", !ray.rolCapasi.isEmpty)
    iddia("varış ekranı yazılı: \(ray.rawValue)", ray.varisEkrani.hasSuffix("View"))
    iddia("ad DEVRALINIR: \(ray.rawValue)", !ray.adAnahtari.hasPrefix("locker."))
}
iddia("üç ray, dördüncüsü yok", DolapRayi.allCases.count == 3)

// ══════════════════════════════════════════════════════════════════════════
// 7. ERİŞİLEBİLİRLİK — çekirdek CÜMLE değil ANAHTAR verir
// ══════════════════════════════════════════════════════════════════════════
iddia("kilitli → kilitli anahtarı", KazanimDolabi.halAnahtari(KazanimDolabi.muhurKarosu(sayac: 0)) == "locker.state.locked")
iddia("kazanılmış → kazanılmış anahtarı", KazanimDolabi.halAnahtari(KazanimDolabi.muhurKarosu(sayac: 2)) == "locker.state.earned")
iddia("bekleyen AYRI okunur", KazanimDolabi.halAnahtari(kavsak.first { $0.id == "kavsak.10.FREE" }!) == "locker.state.waiting")
iddia("satın alınan AYRI okunur", KazanimDolabi.halAnahtari(kavsak.first { $0.id == "kavsak.1.PREMIUM" }!) == "locker.state.owned")
// İstemci metin ÜRETMEZ: dönen her şey bir anahtardır, cümle değil.
iddia("hâl çıktısı ANAHTARDIR", KazanimDolabi.dolap(
    seri: 30, basamaklar: KANONIK, sezonSatirlari: satirlar, xpPerTier: 400,
    sezonKodu: "S3", muhurSayaci: 1
).allSatisfy { KazanimDolabi.halAnahtari($0).hasPrefix("locker.state.") })
iddia("varış çıktısı ANAHTARDIR", DolapRayi.allCases.allSatisfy { ray in
    KazanimDolabi.varisAnahtari(DolapKarosu(id: "x", ray: ray, hal: .kilitli, anahtarAnahtari: "k"))
        .hasPrefix("locker.goto.")
})
iddia("hedef alanı ≥ 44pt", KazanimDolabi.hedefAlaniPt >= 44)

// ══════════════════════════════════════════════════════════════════════════
if kosan == 0 {
    FileHandle.standardError.write("KIRMIZI — SIFIR iddia koştu. Vakum yeşili kanıt değildir.\n".data(using: .utf8)!)
    exit(2)
}
if dusen.isEmpty {
    print("YESIL — \(kosan) iddia koştu, hepsi geçti.")
    exit(0)
}
FileHandle.standardError.write("KIRMIZI — \(dusen.count)/\(kosan) düştü:\n".data(using: .utf8)!)
for d in dusen { FileHandle.standardError.write("  ✗ \(d)\n".data(using: .utf8)!) }
exit(1)
  }
}
