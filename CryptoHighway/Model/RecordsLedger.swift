//
//  RecordsLedger.swift
//  CryptoHighway
//
//  FIRST MARKS — Brawl Stars "Masteries → Records" erken-tutundurma katmanı.
//  Yeni oyuncu İLK oturumlarında kırılabilir KİŞİSEL rekorlar görür: düşük
//  basamaklar (10 combo, 10 play, 2-gün nöbet...) sık kırılır, yukarı doğru
//  seyrekleşir. Tamamı client-side türetme (lfaPeakCombo + signalProgress) —
//  LFA mekaniğine SIFIR temas (salt-okuma), backend yok.
//
//  Disiplin:
//   • Achievement baseline dersi (build 206): veri yokken NE mühürle NE ateşle;
//     ilk değerli geçişte mevcut seviye SESSİZCE tohumlanır → dönen oyuncuya
//     sahte "yeni rekor" yağmuru yok (mevcut kullanıcı sıfır davranış değişimi).
//   • Kutlama routing'i achievement host üzerinden (.achievementUnlocked +
//     "◇ NEW RECORD ◇") — StreakHubView/VIP header-reuse deseniyle birebir;
//     host worn.sting + worn accent'le konuşur (kimlik sesi).
//   • Pass başına EN FAZLA 1 rekor + 8s min aralık; achievement'la aynı
//     pass'te ASLA (üst üste seremoni yok — minimalist).
//   • Basamaklar achievement eşikleriyle ÇAKIŞMAZ (çift kutlama yok):
//     chains 1/10/100/500/1000 achievement → rekor 3/5/25/50/250; APS 30/50
//     achievement → rekor 5..25; streak 3/7/30/100/365 achievement → nöbet
//     rekoru 2/5/14/50. Combo + plays'in achievement'ı yok.
//

import Foundation

@MainActor
enum RecordsLedger {

    /// Tek rekor ekseni — Chronicle deed key'iyle AYNI isim uzayı
    /// (watch/chains/aps/plays/combo) → "▲ NEW" izi doğrudan banda oturur.
    private struct Metric {
        let key: String       // records.* anahtar tabanı + chronicle band eşleşmesi
        let icon: String
        let rungs: [Int]      // erken-yoğun, yukarı seyrek basamaklar
        let title: (Int) -> String
    }

    // Sıra = pass başına tek-seçim önceliği (en visceral önce).
    // Başlık High Water listesinin AYNI anahtarı (ParallelLanes tablosu, EN+TR):
    // kutlama ile liste aynı sözü uygulama dilinde basar (Y7, 2026-10-08).
    private static let metrics: [Metric] = [
        Metric(key: "combo", icon: "scope",
               rungs: [10, 25, 50, 100, 250, 500, 1000, 2500, 5000],
               title: { ParallelLanesMetin.tf("highwater.measure.combo.title", $0) }),
        Metric(key: "chains", icon: "link",
               rungs: [3, 5, 25, 50, 250],
               title: { ParallelLanesMetin.tf("highwater.measure.chains.title", $0) }),
        Metric(key: "aps", icon: "bolt.fill",
               rungs: [5, 10, 15, 20, 25],
               title: { ParallelLanesMetin.tf("highwater.measure.aps.title", $0) }),
        Metric(key: "plays", icon: "circle.hexagongrid.fill",
               rungs: [10, 50, 100, 500, 1000, 5000],
               title: { ParallelLanesMetin.tf("highwater.measure.plays.title", $0) }),
        Metric(key: "watch", icon: "flame.fill",
               rungs: [2, 5, 14, 50],
               title: { ParallelLanesMetin.tf("highwater.measure.watch.title", $0) }),
    ]

    private static let hwPrefix    = "records.hw."     // all-time yüksek-su
    private static let rungPrefix  = "records.rung."   // kutlanan en yüksek basamak
    private static let tracePrefix = "records.trace."  // Chronicle "▲ NEW" izi (epoch)
    private static let baselineKey = "records.baseline.v1"
    private static let freshWindow: TimeInterval = 72 * 3600

    /// Son rekor post'u (in-memory) — back-to-back recompute pass'lerinde
    /// seremoni üst üste binmesin (host dwell 3.5s + pay).
    private static var lastFiredAt: Date = .distantPast
    private static let minFireInterval: TimeInterval = 8

    /// Chronicle bandı "▲ NEW" izi — bu deed'in rekoru son 72 saatte mi kırıldı?
    static func isFresh(_ key: String) -> Bool {
        let t = UserDefaults.standard.double(forKey: tracePrefix + key)
        guard t > 0 else { return false }
        return Date().timeIntervalSince1970 - t < freshWindow
    }

    /// AchievementsViewModel.recompute kuyruğundan çağrılır (mevcut debounce'lu
    /// tek yol — yeni watcher YOK). Idempotent + çok-instance güvenli: rung,
    /// post'tan ÖNCE UserDefaults'a senkron yazılır (achievement one-shot flag
    /// disipliniyle aynı sınıf).
    static func evaluate(
        comboPeak: Int, chains: Int, aps: Int, plays: Int, watch: Int,
        hasData: Bool, achievementJustFired: Bool
    ) {
        let d = UserDefaults.standard
        let baselineDone = d.bool(forKey: baselineKey)
        // Build 206 dersi — soğuk açılışta boş veriyle NE mühürle NE ateşle.
        guard hasData || baselineDone else { return }

        let values: [String: Int] = [
            "combo": comboPeak, "chains": chains, "aps": aps,
            "plays": plays, "watch": watch,
        ]

        if !baselineDone {
            // İlk değerli geçiş — mevcut seviye SESSİZCE tohumlanır: geçilmiş
            // basamaklar tüketilir (dönen oyuncuya sahte rekor yok), iz yok.
            for m in metrics {
                let v = values[m.key] ?? 0
                d.set(v, forKey: hwPrefix + m.key)
                d.set(m.rungs.last(where: { $0 <= v }) ?? 0, forKey: rungPrefix + m.key)
            }
            d.set(true, forKey: baselineKey)
            return
        }

        // Yüksek-su güncelle (yalnız yükselir) + kutlanacak TEK adayı seç
        // (öncelik sırası; diğerleri pending kalır → sonraki pass'te doğal pacing).
        var candidate: (metric: Metric, rung: Int)? = nil
        for m in metrics {
            let v = values[m.key] ?? 0
            if v > d.integer(forKey: hwPrefix + m.key) { d.set(v, forKey: hwPrefix + m.key) }
            guard candidate == nil else { continue }
            let celebrated = d.integer(forKey: rungPrefix + m.key)
            if let rung = m.rungs.last(where: { $0 <= v }), rung > celebrated {
                candidate = (m, rung)
            }
        }

        guard let (metric, rung) = candidate,
              !achievementJustFired,                                    // aynı pass'te çift seremoni yok
              Date().timeIntervalSince(lastFiredAt) >= minFireInterval  // dwell + pay
        else { return }

        // Post'tan ÖNCE senkron tüket (re-entrancy / çok-instance güvenli).
        d.set(rung, forKey: rungPrefix + metric.key)
        d.set(Date().timeIntervalSince1970, forKey: tracePrefix + metric.key)  // Chronicle "▲ NEW"
        lastFiredAt = Date()

        // Kimlik sesi — worn doktrin accent'i; kuşanmasız nötr brandCyan
        // (DailyReturnViewModel worn-hex deseni; brandGold ASLA — satın alınana gold yok).
        let accentHex = IdentitySet(
            rawValue: d.string(forKey: "identityAmbienceLine") ?? ""
        // 🔴 HAM HEX KOPYASI SÖKÜLDÜ (2026-09-13, G-serisi).
        // Kimlik doktrini renkleri (BUSHIDO/TEMPEST/TETSU) depoda SEKİZ dosyada
        // elle kopyalanmıştı. `kanon_hex_guard` bunları göremiyordu ÇÜNKÜ kanonda
        // yoktu: kopya tespiti kanona bağlı ve kanon eksikti. Üçü `Color.swift`e
        // alınınca nöbet AYNI GÜN 15 kopya saydı.
        // Renkler DEĞİŞMEDİ; yalnız kaynak tekilleşti.
        )?.accentHex ?? KimlikRenkleri.tempest

        let payload = AchievementUnlockPayload(
            id: "record-\(metric.key)-\(rung)",
            title: metric.title(rung),
            description: AppLocale.t("records.newPersonalRecord"),
            categoryColor: accentHex,
            icon: metric.icon,
            headerLabel: AppLocale.t("records.header.newRecord"),
            isMilestone: false
        )
        // Next-tick post — detectAndFireUnlocks disipliniyle aynı (onChange
        // pass'i içinden senkron post AttributeGraph cycle uyarısı üretiyordu).
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .achievementUnlocked, object: payload)
        }
    }
}

