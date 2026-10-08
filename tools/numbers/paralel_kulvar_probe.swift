//
//  paralel_kulvar_probe.swift — HIGH WATER / BOARD DISTANCE saf çekirdek sınavı
//
//  Derle ve koş:
//    xcrun swiftc -O -parse-as-library -o /tmp/pkprobe \
//      CryptoHighway/Components/ParallelLanes/ParallelLanesReading.swift \
//      tools/numbers/paralel_kulvar_probe.swift && /tmp/pkprobe
//
//  ⚠ DERLENMEYEN MUTASYON KANIT DEĞİLDİR. Bu sınav çekirdeğin KURALLARINI
//    koşturarak sınar; mutasyon koşucusu (paralel_kulvar_mutasyon.py) aynı
//    ikiliyi derleyip koşar ve kırmızıyı burada görür.
//
import Foundation

// ⚠ `@main` + `-parse-as-library`: üst düzey ifade YASAK (dosya adı main.swift
//   değil). Sınav gövdesi tek bir fonksiyonda yaşar.
var hata = 0
func sina(_ ad: String, _ kosul: Bool) {
    if kosul { print("  ✓ \(ad)") } else { print("  ✕ \(ad)"); hata += 1 }
}

@main
struct PKProbe {
static func main() {
print("PARALEL KULVAR — saf çekirdek sınavı")

// ── ① MESAFE UYDURULMAZ ────────────────────────────────────────────────────
let market = LaneFacts(
    slug: "market", layers: [.rank, .score, .reward], rank: 12,
    scoreText: "3.4500", rewardMaxRank: 10
)
let marketSatirlar = ParallelLanesReading.distanceLines(market)
sina("market ÜSTÜNDEKİ cümlesi üretmez (katmanı yok)",
     !marketSatirlar.contains { if case .aboveHuman = $0 { return true }; return false })
sina("market RAKİP cümlesi üretmez",
     !marketSatirlar.contains { if case .rival = $0 { return true }; return false })
sina("market ödül MESAFESİ verir (12 − 10 = 2)",
     marketSatirlar.contains(.placesToReward(2)))
sina("market TIK mesafesi ÜRETMEZ (skor ondalıklı)",
     !marketSatirlar.contains { if case .ticksToLine = $0 { return true }; return false })

// ── ② above == nil ZİRVE DEĞİLDİR ──────────────────────────────────────────
let streak = LaneFacts(slug: "streak", layers: [.rank, .score], rank: 7, scoreText: "7")
let streakSatirlar = ParallelLanesReading.distanceLines(streak)
sina("above yok ama rank 7 ⇒ ZİRVE DEĞİL", !streakSatirlar.contains(.summit))
sina("ödülsüz tahta SESSİZ KALMAZ — 'ödül yok' der", streakSatirlar.contains(.noReward))
sina("kendi satırı çizilir", streakSatirlar.contains(.rankAndScore(rank: 7, score: "7")))

let zirve = LaneFacts(slug: "streak", layers: [.rank, .score], rank: 1, scoreText: "31")
sina("rank 1 ⇒ ZİRVE", ParallelLanesReading.distanceLines(zirve).contains(.summit))

// ── ③ RAKİP KAZANILIR (≥2 gün) ─────────────────────────────────────────────
let lfaTek = LaneFacts(
    slug: "lfa", layers: [.rank, .score, .above, .rival, .reward], rank: 4,
    scoreText: "880", aboveName: "KAIRO", gap: 120, rivalDays: 1,
    rewardMaxRank: 10, lineRowScore: 400
)
let lfaTekSatir = ParallelLanesReading.distanceLines(lfaTek)
sina("rivalDays 1 ⇒ RAKİP cümlesi YOK",
     !lfaTekSatir.contains { if case .rival = $0 { return true }; return false })
sina("üstündeki insan çizilir", lfaTekSatir.contains(.aboveHuman(name: "KAIRO", gap: 120)))
sina("ödül aralığının İÇİNDE (4 ≤ 10)", lfaTekSatir.contains(.insideReward))

let lfaRakip = LaneFacts(
    slug: "lfa", layers: [.rank, .score, .above, .rival, .reward], rank: 14,
    scoreText: "300", aboveName: "KAIRO", gap: 120, rivalDays: 3,
    rewardMaxRank: 10, lineRowScore: 400
)
let lfaRakipSatir = ParallelLanesReading.distanceLines(lfaRakip)
sina("rivalDays 3 ⇒ RAKİP çizilir", lfaRakipSatir.contains(.rival(name: "KAIRO", days: 3)))
sina("ödül SIRA mesafesi (14 − 10 = 4)", lfaRakipSatir.contains(.placesToReward(4)))
sina("TIK mesafesi (400 − 300 = 100)", lfaRakipSatir.contains(.ticksToLine(100)))

let lfaCizgisiz = LaneFacts(
    slug: "lfa", layers: [.rank, .score, .above, .rival, .reward], rank: 14,
    scoreText: "300", rewardMaxRank: 10, lineRowScore: nil
)
sina("çizgi satırı sayfada yoksa TIK mesafesi ÇİZİLMEZ",
     !ParallelLanesReading.distanceLines(lfaCizgisiz).contains {
         if case .ticksToLine = $0 { return true }; return false
     })

// ── ④ TAHTADA DEĞİLSİN / KARANLIK ──────────────────────────────────────────
let yok = LaneFacts(slug: "lfa", layers: [.rank, .score, .above, .rival, .reward])
sina("satır yoksa TEK cümle: tahtada değilsin",
     ParallelLanesReading.distanceLines(yok) == [.notOnBoard])
let karanlik = LaneFacts(slug: "mindleague", layers: [.rank, .score], isDark: true, rank: 3, scoreText: "9")
sina("karanlık tahta TEK cümle basar ve SAYILMAZ",
     ParallelLanesReading.distanceLines(karanlik) == [.boardDark])
sina("karanlık tahtanın giriş kapısı YOK",
     ParallelLanesReading.entryKey(slug: "mindleague", isDark: true) == nil)
sina("canlı tahtanın giriş kapısı VAR",
     ParallelLanesReading.entryKey(slug: "streak", isDark: false) == "boards.enter.streak")

// ── ⑤ MERDİVEN ─────────────────────────────────────────────────────────────
let comboRungs = [10, 25, 50, 100, 250, 500, 1000, 2500, 5000]
sina("değer 0 ⇒ ÖLÇÜLMEDİ",
     ParallelLanesReading.rung(for: .init(key: "combo", rungs: comboRungs, value: 0)) == .notMeasured)
sina("değer 10 ⇒ sonraki 25, kalan 15",
     ParallelLanesReading.rung(for: .init(key: "combo", rungs: comboRungs, value: 10))
       == .next(now: 10, next: 25, toGo: 15))
sina("tepe geçildi ⇒ TEPE (sonraki sayı yok)",
     ParallelLanesReading.rung(for: .init(key: "combo", rungs: comboRungs, value: 5000))
       == .top(now: 5000))
sina("bozuk sıralı tablo yanlış 'sonraki' üretmez",
     ParallelLanesReading.rung(for: .init(key: "combo", rungs: [50, 10, 25], value: 10))
       == .next(now: 10, next: 25, toGo: 15))

// ── ⑥ MANTRA — beş ölçünün BEŞİNDE de bir basamak ─────────────────────────
let hepsi = [
    HighWaterMeasure(key: "combo", rungs: comboRungs, value: 10),
    HighWaterMeasure(key: "chains", rungs: [3, 5, 25, 50, 250], value: 3),
    HighWaterMeasure(key: "aps", rungs: [5, 10, 15, 20, 25], value: 5),
    HighWaterMeasure(key: "plays", rungs: [10, 50, 100, 500, 1000, 5000], value: 10),
    HighWaterMeasure(key: "watch", rungs: [2, 5, 14, 50], value: 2),
]
sina("beş ölçüde de basamak ⇒ mantra KAZANILDI",
     ParallelLanesReading.mantraEarned(hepsi))
var eksik = hepsi
eksik[4] = HighWaterMeasure(key: "watch", rungs: [2, 5, 14, 50], value: 1)
sina("NÖBET ölçüsü eksikse mantra kazanılmaz (gün 1'de imkânsız)",
     !ParallelLanesReading.mantraEarned(eksik))
sina("boş salon ⇒ hepsi 0",
     ParallelLanesReading.hallIsEmpty(hepsi.map {
         HighWaterMeasure(key: $0.key, rungs: $0.rungs, value: 0)
     }))
sina("tek ölçü ölçülmüşse salon BOŞ DEĞİL", !ParallelLanesReading.hallIsEmpty(hepsi))

// ── ⑦ OKUNAMAZ — okunmayan ölçü "ölçülmedi" (sıfır sözü) DEĞİL (2026-10-08) ─
sina("okunmayan ölçü ⇒ BİLİNMİYOR (ölçülmedi değil)",
     ParallelLanesReading.rung(for: .init(key: "chains", rungs: [3, 5], value: 0, bilinen: false)) == .bilinmiyor)
sina("okunmayan ölçülerle salon BOŞ sayılmaz",
     !ParallelLanesReading.hallIsEmpty(hepsi.map {
         HighWaterMeasure(key: $0.key, rungs: $0.rungs, value: 0, bilinen: $0.key == "combo")
     }))
var okunmayan = hepsi
okunmayan[4] = HighWaterMeasure(key: "watch", rungs: [2, 5, 14, 50], value: 2, bilinen: false)
sina("okunmayan ölçü mantrayı KAZANDIRMAZ", !ParallelLanesReading.mantraEarned(okunmayan))

print(hata == 0 ? "✅ SAF ÇEKİRDEK TEMİZ" : "🔴 \(hata) KIRMIZI")
exit(hata == 0 ? 0 : 1)
}
}
