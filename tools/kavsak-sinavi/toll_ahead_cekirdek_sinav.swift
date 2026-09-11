//
//  toll_ahead_cekirdek_sinav.swift
//  THE TOLL AHEAD — çekirdeğin ÇALIŞAN sınavı (2026-09-11 · 21.6 · kavsak-sinavi)
//
//  Nöbet (`tools/numbers/kavsak_sinavi_icerik_guard.py`) bu dosyayı ÇEKİRDEKLE
//  BİRLİKTE derler ve ÇALIŞTIRIR. Derlenmeyen bir çekirdek kanıt değildir; bu
//  deponun kayıtlı dersi budur (`Tests: 0 total` bir başarı değil bir körlüktür).
//
//  Koşum (elle):
//    swiftc -O -o /tmp/toll_sinav \
//      CryptoHighway/Components/LFAGame/TollTrial/TollAheadCekirdegi.swift \
//      tools/kavsak-sinavi/toll_ahead_cekirdek_sinav.swift && /tmp/toll_sinav
//

//  ⚠ `@main` ile giriş noktası: çok dosyalı derlemede üst düzey ifade yalnız
//    main.swift'te serbesttir (emsal: tools/sefer/sefer_cekirdek_sinav.swift).
//

import Foundation

@main
enum TollAheadCekirdekSinavi {
    static var basarisiz = 0
    static var kosan = 0

    static func dogrula(_ ad: String, _ kosul: Bool) {
        kosan += 1
        if kosul { print("  🟢 \(ad)") } else { print("  🔴 \(ad)"); basarisiz += 1 }
    }

    static func main() {
    print("THE TOLL AHEAD — çekirdek sınavı")

// ── YASA-1 · SAHNE KAPISI ────────────────────────────────────────────────────
let tamKayit = TollKayit(dailyChainCount: 999, longestChainCount: 999,
                         currentStreak: 999, bestPeakAps: 34)
let kolaySart = TollSart(catal: 1, olcu: .dailyChainCount, esik: 50)

dogrula("SAHA ÜSTÜNDE KART YOK (sirasinda ⇒ nil)",
        TollAheadCekirdegi.kart(sahne: .sirasinda, sart: kolaySart, kayit: tamKayit) == nil)
dogrula("koşudan ÖNCE kart doğar",
        TollAheadCekirdegi.kart(sahne: .oncesi, sart: kolaySart, kayit: tamKayit) != nil)
dogrula("koşudan SONRA kart doğar",
        TollAheadCekirdegi.kart(sahne: .sonrasi, sart: kolaySart, kayit: tamKayit) != nil)
dogrula("sahne kapısı ŞARTTAN bağımsız (sirasinda + park ⇒ yine nil)",
        TollAheadCekirdegi.kart(sahne: .sirasinda,
                                sart: TollSart(catal: 2, olcu: .currentStreak, esik: nil),
                                kayit: tamKayit) == nil)

// ── YASA-2 · ANLIK GÖRÜNTÜ (saf fonksiyon) ──────────────────────────────────
let a = TollAheadCekirdegi.kart(sahne: .oncesi, sart: kolaySart, kayit: tamKayit)
let b = TollAheadCekirdegi.kart(sahne: .oncesi, sart: kolaySart, kayit: tamKayit)
dogrula("aynı girdi → aynı çıktı (saf)", a == b)

// ── YASA-3 · PARK DÜRÜSTLÜĞÜ (fail-closed) ──────────────────────────────────
let parkOlcuSayiIle = TollSart(catal: 2, olcu: .longestChainCount, esik: 50)
let parkOkuma = TollAheadCekirdegi.kart(sahne: .oncesi, sart: parkOlcuSayiIle, kayit: tamKayit)
dogrula("park ÖLÇEK + sunucudan gelen SAYI ⇒ yine park",
        parkOkuma?.hal == .park(sebep: .olcekPark))
dogrula("park hâlinde eşik BASILMAZ", parkOkuma?.basilacakEsik == nil)
dogrula("park hâlinde kayıt değeri YİNE basılır (kanıt gizlenmez)",
        parkOkuma?.kayitDegeri == 999)

let esikYok = TollAheadCekirdegi.kart(sahne: .oncesi,
                                      sart: TollSart(catal: 3, olcu: .currentStreak, esik: nil),
                                      kayit: tamKayit)
dogrula("eşik NIL ⇒ park(esikYok)", esikYok?.hal == .park(sebep: .esikYok))
dogrula("eşik NIL'de sayı basılmaz", esikYok?.basilacakEsik == nil)

// ── YASA-4 · HİLE TAVANI KOPYALANAMAZ ───────────────────────────────────────
dogrula("APS eşiği 35 (tek parmak tavanı) ⇒ yasadışı",
        TollAheadCekirdegi.kart(sahne: .oncesi,
                                sart: TollSart(catal: 1, olcu: .bestPeakAps, esik: 35),
                                kayit: tamKayit)?.hal == .yasadisi(.hileBandinda))
dogrula("APS eşiği 140 (hile eşiği) ⇒ yasadışı",
        TollAheadCekirdegi.kart(sahne: .oncesi,
                                sart: TollSart(catal: 1, olcu: .bestPeakAps, esik: 140),
                                kayit: tamKayit)?.hal == .yasadisi(.hileBandinda))
dogrula("görevin çürümüş adayı 30 APS tavanın ALTINDA ⇒ yasadışı DEĞİL",
        {
            if case .kaldi = TollAheadCekirdegi.kart(sahne: .oncesi,
                                                     sart: TollSart(catal: 1, olcu: .bestPeakAps, esik: 30),
                                                     kayit: TollKayit(bestPeakAps: 11))?.hal { return true }
            return false
        }())
dogrula("hile tavanı YALNIZ APS'ye uygulanır (streak 140 yasadışı değil)",
        {
            if case .kaldi = TollAheadCekirdegi.kart(sahne: .oncesi,
                                                     sart: TollSart(catal: 3, olcu: .currentStreak, esik: 140),
                                                     kayit: TollKayit(currentStreak: 3))?.hal { return true }
            return false
        }())
dogrula("eşik 0 ⇒ yasadışı (süs sınav değildir)",
        TollAheadCekirdegi.kart(sahne: .oncesi,
                                sart: TollSart(catal: 1, olcu: .dailyChainCount, esik: 0),
                                kayit: tamKayit)?.hal == .yasadisi(.esikPozitifDegil))
dogrula("negatif eşik ⇒ yasadışı",
        TollAheadCekirdegi.kart(sahne: .oncesi,
                                sart: TollSart(catal: 1, olcu: .dailyChainCount, esik: -5),
                                kayit: tamKayit)?.hal == .yasadisi(.esikPozitifDegil))
dogrula("hile tavanı aynası: 35 × 4 = 140", TollHileTavani.hileEsigi == 140)

// ── YASA-5 · MESAFE ÖLÇÜNÜN KENDİ BİRİMİNDE ─────────────────────────────────
let mesafe = TollAheadCekirdegi.kart(sahne: .oncesi,
                                     sart: TollSart(catal: 1, olcu: .dailyChainCount, esik: 50),
                                     kayit: TollKayit(dailyChainCount: 37))
dogrula("50 eşiğine 37 kayıtla 13 KALDI", mesafe?.hal == .kaldi(13))
dogrula("tam eşikte GEÇİLDİ (≥, > değil)",
        TollAheadCekirdegi.kart(sahne: .oncesi,
                                sart: TollSart(catal: 1, olcu: .dailyChainCount, esik: 50),
                                kayit: TollKayit(dailyChainCount: 50))?.hal == .gecildi)
dogrula("eşiğin üstünde GEÇİLDİ",
        TollAheadCekirdegi.kart(sahne: .oncesi,
                                sart: TollSart(catal: 1, olcu: .dailyChainCount, esik: 50),
                                kayit: TollKayit(dailyChainCount: 51))?.hal == .gecildi)

// ── YASA-6 · KAZANILAN ≠ SATIN ALINAN ───────────────────────────────────────
dogrula("GEÇİLDİ altın taşır",
        TollAheadCekirdegi.kart(sahne: .oncesi,
                                sart: TollSart(catal: 1, olcu: .dailyChainCount, esik: 50),
                                kayit: TollKayit(dailyChainCount: 50))?.token == "brandGold")
dogrula("KALDI altın TAŞIMAZ", mesafe?.token == "colorTextMutedDark2")
dogrula("PARK altın TAŞIMAZ", parkOkuma?.token == "colorTextMutedDark2")
dogrula("YASADIŞI altın TAŞIMAZ",
        TollAheadCekirdegi.kart(sahne: .oncesi,
                                sart: TollSart(catal: 1, olcu: .bestPeakAps, esik: 140),
                                kayit: tamKayit)?.token == "colorTextMutedDark2")

// ── Satır anahtarları — ikiz cümle yok ──────────────────────────────────────
let gecilmis = TollAheadCekirdegi.kart(sahne: .oncesi,
                                       sart: TollSart(catal: 1, olcu: .dailyChainCount, esik: 50),
                                       kayit: TollKayit(dailyChainCount: 50))!
let satirlar = TollAheadCekirdegi.satirAnahtarlari(gecilmis)
dogrula("bedava+sınırsız cümlesi KARDEŞ anahtarla çağrılır",
        satirlar.contains("interchange.rule.toll"))
dogrula("imza cümlesi her hâlde basılır", satirlar.contains("toll.ahead.snapshot"))
dogrula("park hâlinde kardeş park cümleleri çağrılır",
        TollAheadCekirdegi.satirAnahtarlari(parkOkuma!).contains("olcek.park.bos"))
dogrula("park hâlinde ŞART satırı basılmaz (uydurma sayı yok)",
        !TollAheadCekirdegi.satirAnahtarlari(parkOkuma!).contains("toll.ahead.requirement"))

// ── Ölçü aynası ─────────────────────────────────────────────────────────────
dogrula("longestChainCount ölçeği PARK (sunucu aynası)",
        TollOlcu.longestChainCount.sayiKabulEder == false)
dogrula("dailyChainCount ölçeği sayı kabul eder",
        TollOlcu.dailyChainCount.sayiKabulEder == true)
dogrula("dört ölçü, fazlası yok", TollOlcu.allCases.count == 4)
dogrula("üç sahne, fazlası yok", TollSahne.allCases.count == 3)
dogrula("hedef alanı ≥ 44pt", TollAheadCekirdegi.hedefAlaniPt >= 44)

    print("")
    print("\(kosan - basarisiz)/\(kosan) geçti")
    exit(basarisiz == 0 ? 0 : 1)
    }
}
