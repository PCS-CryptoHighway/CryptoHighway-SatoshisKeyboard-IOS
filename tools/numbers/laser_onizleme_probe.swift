//
//  laser_onizleme_probe.swift
//  LFA LASER ÖNİZLEMESİ — fikstür sınavı (iOS Blok 348, KARAR 112 D-2).
//
//  GERÇEK `Service/BackendService/TycoonOnizleme.swift` bu dosyayla birlikte
//  swiftc'ye verilip KOŞTURULUR; koşucu `laser_onizleme_guard.py`. Derlenmeyen
//  kanıt kanıt değildir.
//
//  Fikstür gövdeleri Server `previewPassiveHarvest` dönüşünün BİÇİMİDİR
//  (sekiz alan); içindeki sayılar sınav verisidir, uygulama sabiti değil —
//  tavan bilerek 7 ve 12 iki değerle sınanır ki ekran sayıyı DTO'dan okusun.
//
//  Sınanan yasalar (her biri adıyla basılır):
//   ÇÖZ        sekiz alanlı gövde okunur; alan eksikse / tip yanlışsa / tutar
//              rakam değilse / `data` yoksa OKUNAMADI (sıfır uydurulmaz)
//   OFFLINE    okunamadı → sayı yok, düğme kapalı, rozet var
//   YÜKLENİYOR sayı yok, düğme kapalı, rozet yok
//   READY      bekleyen > 0 · canClaim → düğme açık, durum hazır, sayılar DTO'dan
//   NONE       bekleyen "0" → düğme kapalı, durum boş
//   TAVAN      capped → durum tavanDolu(saat: DTO maxHours)
//   KAPI       canClaim:false → ödül duvarı, birikim yine görünür
//   CLAIM0     son hasat claimed:false → durum boş
//

import Foundation

@main
struct LaserOnizlemeProbe {
    static var dusen = 0

    static func iddia(_ kosul: Bool, _ ad: String) {
        if kosul {
            print("  ✓ \(ad)")
        } else {
            print("  ✕ \(ad)")
            dusen += 1
        }
    }

    static func govde(pending: String = "\"4500000\"", hours: String = "3", capped: String = "false",
                      canClaim: String = "true", rate: String = "\"1500000\"", max: String = "12",
                      atla: String? = nil) -> Data {
        var alanlar: [(String, String)] = [
            ("pendingAmount", pending), ("offlineHours", hours), ("capped", capped),
            ("baselineAt", "\"2026-10-15T09:00:00.000Z\""), ("calculatedAt", "\"2026-10-15T12:00:00.000Z\""),
            ("canClaim", canClaim), ("ratePerHour", rate), ("maxHours", max),
        ]
        if let atla { alanlar.removeAll { $0.0 == atla } }
        let ic = alanlar.map { "\"\($0.0)\":\($0.1)" }.joined(separator: ",")
        return Data("{\"data\":{\(ic)}}".utf8)
    }

    static func coz(_ d: Data) -> TycoonOnizleme? {
        try? JSONDecoder().decode(TycoonOnizlemeYaniti.self, from: d).data
    }

    static func main() {
        // ── ÇÖZ
        let tam = coz(govde())
        iddia(tam != nil, "ÇÖZ sekiz alanlı Server gövdesi okunur")
        iddia(tam?.pendingAmount == "4500000" && tam?.ratePerHour == "1500000" && tam?.maxHours == 12
              && tam?.canClaim == true && tam?.capped == false && tam?.offlineHours == 3,
              "ÇÖZ alanlar DTO'dan bayt bayt")
        for alan in ["pendingAmount", "offlineHours", "capped", "baselineAt", "calculatedAt",
                     "canClaim", "ratePerHour", "maxHours"] {
            iddia(coz(govde(atla: alan)) == nil, "ÇÖZ `\(alan)` eksik → okunamadı")
        }
        iddia(coz(govde(pending: "\"12.5\"")) == nil, "ÇÖZ tutar ondalıklı → okunamadı")
        iddia(coz(govde(pending: "\"abc\"")) == nil, "ÇÖZ tutar harf → okunamadı")
        iddia(coz(govde(pending: "\"\"")) == nil, "ÇÖZ tutar boş → okunamadı")
        iddia(coz(govde(pending: "4500000")) == nil, "ÇÖZ tutar sayı tipinde → okunamadı")
        iddia(coz(govde(rate: "\"x\"")) == nil, "ÇÖZ oran rakam değil → okunamadı")
        iddia(coz(govde(canClaim: "\"true\"")) == nil, "ÇÖZ canClaim dize → okunamadı")
        iddia(coz(Data("{\"pendingAmount\":\"1\"}".utf8)) == nil, "ÇÖZ `data` sarmalı yok → okunamadı")
        iddia(coz(Data("{\"data\":null}".utf8)) == nil, "ÇÖZ `data: null` → okunamadı")

        // ── OFFLINE
        let off = LaserHasatGorunumu.hesapla(.cevrimdisi, sonucClaimed: nil)
        iddia(off.cevrimdisi && !off.yukleniyor, "OFFLINE rozet var")
        iddia(off.bekleyenP1X == nil && off.oranP1X == nil && off.tavanSaat == nil && off.durum == nil,
              "OFFLINE sayı yok (birikim · oran · tavan · durum)")
        iddia(off.dugme == .kapali, "OFFLINE düğme kapalı")

        // ── YÜKLENİYOR
        let yuk = LaserHasatGorunumu.hesapla(.yukleniyor, sonucClaimed: nil)
        iddia(yuk.yukleniyor && !yuk.cevrimdisi && yuk.bekleyenP1X == nil && yuk.dugme == .kapali,
              "YÜKLENİYOR sayı yok, düğme kapalı, rozet yok")

        // ── READY
        guard let o = tam else { iddia(false, "READY fikstür okunamadı"); bitir(); return }
        let hazir = LaserHasatGorunumu.hesapla(.okundu(o), sonucClaimed: nil)
        iddia(hazir.durum == .hazir && hazir.dugme == .acik && !hazir.cevrimdisi, "READY düğme açık, durum hazır")
        iddia(hazir.bekleyenP1X == "4500000" && hazir.oranP1X == "1500000" && hazir.tavanSaat == 12,
              "READY birikim · oran · tavan DTO'dan")

        // ── NONE
        if let sifir = coz(govde(pending: "\"0\"", hours: "0")) {
            let bos = LaserHasatGorunumu.hesapla(.okundu(sifir), sonucClaimed: nil)
            iddia(bos.durum == .bos && bos.dugme == .kapali, "NONE bekleyen 0 → düğme kapalı, durum boş")
            iddia(bos.bekleyenP1X == "0", "NONE sıfır da Server sayısıdır (gösterilir)")
        } else {
            iddia(false, "NONE fikstür okunamadı")
        }

        // ── TAVAN (iki ayrı tavanla: sayı DTO'dan)
        for tavan in [7.0, 12.0] {
            if let c = coz(govde(pending: "\"9000000\"", hours: String(tavan), capped: "true", max: String(tavan))) {
                let g = LaserHasatGorunumu.hesapla(.okundu(c), sonucClaimed: nil)
                iddia(g.durum == .tavanDolu(saat: tavan) && g.tavanSaat == tavan && g.dugme == .acik,
                      "TAVAN maxHours \(tavan) → tavanDolu(\(tavan))")
            } else {
                iddia(false, "TAVAN fikstür \(tavan) okunamadı")
            }
        }

        // ── KAPI
        if let k = coz(govde(canClaim: "false")) {
            let g = LaserHasatGorunumu.hesapla(.okundu(k), sonucClaimed: nil)
            iddia(g.dugme == .odulDuvari, "KAPI canClaim:false → ödül duvarı")
            iddia(g.bekleyenP1X == "4500000" && g.durum == .hazir, "KAPI birikim yine görünür")
        } else {
            iddia(false, "KAPI fikstür okunamadı")
        }
        if let k0 = coz(govde(pending: "\"0\"", canClaim: "false")) {
            iddia(LaserHasatGorunumu.hesapla(.okundu(k0), sonucClaimed: nil).dugme == .odulDuvari,
                  "KAPI bekleyen 0 iken de duvar (kapı önce)")
        } else {
            iddia(false, "KAPI fikstür 0 okunamadı")
        }

        // ── CLAIM0
        let c0 = LaserHasatGorunumu.hesapla(.okundu(o), sonucClaimed: false)
        iddia(c0.durum == .bos, "CLAIM0 claimed:false → durum boş")
        let c1 = LaserHasatGorunumu.hesapla(.okundu(o), sonucClaimed: true)
        iddia(c1.durum == .hazir, "CLAIM1 claimed:true → durum tazelenen önizlemeden")
        bitir()
    }

    static func bitir() {
        print(dusen == 0 ? "PROBE YEŞİL" : "PROBE KIRMIZI \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
