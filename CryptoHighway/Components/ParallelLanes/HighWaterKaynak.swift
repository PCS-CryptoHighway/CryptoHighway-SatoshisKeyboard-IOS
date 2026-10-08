//
//  HighWaterKaynak.swift
//  CryptoHighway
//
//  HIGH WATER'IN VERİ KAPISI — beş ölçü tek yerden doğar (2026-09-11).
//
//  ═══ NİYE AYRI DOSYA ══════════════════════════════════════════════════════
//  `HighWaterHall` bir ÇİZİCİDİR: hesap yapmaz, veri kaynağı bilmez. Basamak
//  tabloları ve değerlerin ADRESİ ise içeriğin kararıdır
//  (`ContentPacks/paralel-kulvar/paralel-kulvar-icerik.json` → `olculer`).
//  İkisini aynı dosyaya koymak, bir gün tablonun ekranda düzeltilip içerikte
//  düzeltilmemesi demekti — kural iki yerde duramaz.
//
//  ═══ BASAMAKLAR İÇERİĞİN AYNASI ═══════════════════════════════════════════
//  Aşağıdaki beş dizi `olculer[*].basamaklar` ile BİREBİRDİR. Sayı uydurmak
//  yasak: bir basamak değişecekse önce içerik paketinde değişir.
//
//  ═══ DEĞER ADRESLERİ ══════════════════════════════════════════════════════
//  Beşi de `AchievementsViewModel`in `RecordsLedger.evaluate` çağrısıyla AYNI
//  kaynaklardan okunur — ikinci bir gerçek üretilmez:
//    combo  → UserDefaults "lfaPeakCombo" (Sensei Memory)
//    chains → signalProgress.longestChainCount
//    aps    → signalProgress.bestPeakAps (aşağı yuvarlanmış)
//    plays  → signalProgress.totalExecutions
//    watch  → signalProgress.longestStreak
//
//  ⚠ VERİ YOKSA SIFIR BASILMAZ: `signalProgress == nil` iken ölçüler 0 ile
//    doldurulur ve çekirdek onları `notMeasured` sayar — "0" bir başarı gibi
//    değil bir BOŞLUK gibi görünür. Bu, salonun boş durumunu da tetikler.
//  🔴 DEVRİLDİ (2026-10-08, okunamaz rolü · RN `sk-rn-okunamaz` emsali):
//    "ölçülmedi" de bir SIFIR sözüdür (sunucu 0 dedi). Okunmamış oyuncuya
//    "henüz ölçülmedi + LFA'ya git" demek, rekorları olan oyuncuya yokluk
//    iddia etmekti. Okunmayan ölçü artık `bilinen: false` doğar → `.bilinmiyor`
//    ("—"); salon boş durumuna DÜŞMEZ. Nöbet: `okunamaz_sifir_guard` O6.
//
import Foundation

enum HighWaterKaynak {
    /// İçerik paketinin `basamaklar` aynası — anahtar → basamak tablosu.
    static let basamaklar: [String: [Int]] = [
        "combo":  [10, 25, 50, 100, 250, 500, 1000, 2500, 5000],
        "chains": [3, 5, 25, 50, 250],
        "aps":    [5, 10, 15, 20, 25],
        "plays":  [10, 50, 100, 500, 1000, 5000],
        "watch":  [2, 5, 14, 50],
    ]

    /// Salonun çizilme SIRASI — içerikteki dizi sırası (üslup değil, karar).
    static let sira = ["combo", "chains", "aps", "plays", "watch"]

    /// Beş ölçüyü kur. `ilerleme` sunucudan gelen kayıt; `nil` ise hepsi 0
    /// doğar ve salon boş durumunu basar.
    static func olculer(comboTepe: Int,
                        zincir: Int?,
                        apsTepe: Int?,
                        oynama: Int?,
                        nobet: Int?) -> [HighWaterMeasure] {
        // `nil` = sunucudan OKUNMADI (combo cihazın kendi hafızası, daima bilinir).
        let deger: [String: Int?] = ["combo": comboTepe, "chains": zincir, "aps": apsTepe,
                                     "plays": oynama, "watch": nobet]
        return sira.map { anahtar in
            let okunan = deger[anahtar] ?? nil
            return HighWaterMeasure(key: anahtar,
                                    rungs: basamaklar[anahtar] ?? [],
                                    value: max(0, okunan ?? 0),
                                    bilinen: okunan != nil)
        }
    }
}
