//
//  kilit_agi_cekirdek_sinav.swift
//  THE WAY IN — çekirdeğin ÇALIŞAN sınavı (2026-09-11 · 21.6 · kilit-anahtar-agi)
//
//  Nöbet (`tools/numbers/kilit_anahtar_agi_icerik_guard.py` YASA-17) bu dosyayı
//  çekirdekle BİRLİKTE derler ve ÇALIŞTIRIR. Derlenmeyen bir çekirdek kanıt
//  değildir (`Tests: 0 total` bir başarı değil bir körlüktür).
//
//  Koşum (elle):
//    xcrun swiftc -O -o /tmp/wayin_sinav \
//      CryptoHighway/Components/KeyNetwork/KilitAgiCekirdegi.swift \
//      tools/kilit-anahtar-agi/kilit_agi_cekirdek_sinav.swift && /tmp/wayin_sinav
//

import Foundation

@main
enum KilitAgiCekirdekSinavi {
    static var basarisiz = 0
    static var kosan = 0

    static func dogrula(_ ad: String, _ kosul: Bool) {
        kosan += 1
        if kosul { print("  🟢 \(ad)") } else { print("  🔴 \(ad)"); basarisiz += 1 }
    }

    static func main() {
        print("THE WAY IN — çekirdek sınavı")

        // Eşikler TESTTE de uydurulmaz: sunucunun canlı değerleri ne ise
        // sınav onları PARAMETRE olarak taşır (çekirdek hiçbirini bilmez).
        let rozetEsigi = 3      // v3-badge/badge.service.ts REQUIRED_ITEMS
        let klavyeEsigi = 1     // deployment.service.ts — takılı mı

        let rozet = KapiKurali(
            kimlik: "kapi.ucuncu_yuva",
            adAnahtari: "wayin.gate.slot.title",
            anahtarAnahtari: "wayin.gate.slot.key",
            acilanAnahtari: "wayin.gate.slot.opens",
            nasilAnahtari: "wayin.gate.slot.how",
            tip: .sayim, esik: rozetEsigi
        )
        let terminal = KapiKurali(
            kimlik: "kapi.terminal",
            adAnahtari: "wayin.gate.terminal.title",
            anahtarAnahtari: "wayin.gate.terminal.key",
            acilanAnahtari: "wayin.gate.terminal.opens",
            nasilAnahtari: "wayin.gate.terminal.how",
            tip: .takiliMi, esik: klavyeEsigi
        )

        // ── YASA-1 · DURUM ──────────────────────────────────────────────
        dogrula("sayım: eşiğin ALTI kilitli",
                KilitAgiCekirdegi.durum(rozet, KapiOkumasi(mevcut: rozetEsigi - 1, koken: .yok)) == .kilitli)
        dogrula("sayım: eşikte AÇIK",
                KilitAgiCekirdegi.durum(rozet, KapiOkumasi(mevcut: rozetEsigi, koken: .kazanilmis)) == .acik)
        dogrula("sayım: eşiğin ÜSTÜ hâlâ açık",
                KilitAgiCekirdegi.durum(rozet, KapiOkumasi(mevcut: rozetEsigi + 5, koken: .kazanilmis)) == .acik)
        dogrula("takılı mı: 0 kilitli",
                KilitAgiCekirdegi.durum(terminal, KapiOkumasi(mevcut: 0, koken: .yok)) == .kilitli)
        dogrula("takılı mı: 1 açık",
                KilitAgiCekirdegi.durum(terminal, KapiOkumasi(mevcut: 1, koken: .kazanilmis)) == .acik)

        // ── YASA-2 · SIFIR YOK ──────────────────────────────────────────
        dogrula("sayaç 0 → RAKAM YOK, kelime var",
                KilitAgiCekirdegi.sayacMetni(mevcut: 0, esik: rozetEsigi, sifirKelimesi: "TO 3") == "TO 3")
        dogrula("sayaç 0 → '0' karakteri HİÇ geçmez",
                !KilitAgiCekirdegi.sayacMetni(mevcut: 0, esik: rozetEsigi, sifirKelimesi: "NOT YET").contains("0"))
        dogrula("sayaç 1 → X/Y",
                KilitAgiCekirdegi.sayacMetni(mevcut: 1, esik: rozetEsigi, sifirKelimesi: "TO 3") == "1/3")
        dogrula("sıfır kelimesi ÇEKİRDEKTE tanımlı değil (boş verilirse boş döner)",
                KilitAgiCekirdegi.sayacMetni(mevcut: 0, esik: rozetEsigi, sifirKelimesi: "") == "")
        dogrula("esik 0 ise bölme KAZASI yok, payda 1'e düşer",
                KilitAgiCekirdegi.sayacMetni(mevcut: 2, esik: 0, sifirKelimesi: "NOT YET") == "2/1")

        // ── YASA-3 · ORAN ───────────────────────────────────────────────
        dogrula("oran: yarı yol", KilitAgiCekirdegi.oran(mevcut: 1, esik: 2) == 0.5)
        dogrula("oran: eşikte 1", KilitAgiCekirdegi.oran(mevcut: rozetEsigi, esik: rozetEsigi) == 1)
        dogrula("oran: taşma KIRPILIR", KilitAgiCekirdegi.oran(mevcut: 99, esik: rozetEsigi) == 1)
        dogrula("oran: negatif sayaç 0'a kırpılır", KilitAgiCekirdegi.oran(mevcut: -4, esik: rozetEsigi) == 0)
        dogrula("oran: esik 0 → 0 (sonsuz/NaN yok)", KilitAgiCekirdegi.oran(mevcut: 5, esik: 0) == 0)

        // ── YASA-4 · KAZANILAN ≠ SATIN ALINAN ───────────────────────────
        dogrula("kazanılmış + açık → brandGold",
                KilitAgiCekirdegi.token(durum: .acik, koken: .kazanilmis) == "brandGold")
        dogrula("TESLİM EDİLMİŞ + açık → brandGold DEĞİL",
                KilitAgiCekirdegi.token(durum: .acik, koken: .teslimEdilmis) != "brandGold")
        dogrula("teslim edilmiş → kervanAltini (satın alınabilir tarafın sarısı)",
                KilitAgiCekirdegi.token(durum: .acik, koken: .teslimEdilmis) == "kervanAltini")
        dogrula("kilitli + kazanılmış iddiası bile NÖTR kalır",
                KilitAgiCekirdegi.token(durum: .kilitli, koken: .kazanilmis) == "brandMuted")
        dogrula("köken yok → nötr",
                KilitAgiCekirdegi.token(durum: .acik, koken: .yok) == "brandMuted")

        // ── YASA-5 · KİLİT GİZLENEMEZ ───────────────────────────────────
        let kurallar = [rozet, terminal]
        let bosSatirlar = KilitAgiCekirdegi.satirlar(
            kurallar: kurallar, okumalar: [:],
            sifirKelimeleri: ["kapi.ucuncu_yuva": "TO 3", "kapi.terminal": "NOT YET"]
        )
        dogrula("okuma HİÇ yokken bile her kapı listede",
                bosSatirlar.count == kurallar.count)
        dogrula("okuma yokken satır KİLİTLİ ve nötr",
                bosSatirlar.allSatisfy { $0.durum == .kilitli && $0.tokenAdi == "brandMuted" })
        dogrula("kilitli satır anahtarının ADINI taşır (boş değil)",
                bosSatirlar.allSatisfy { !$0.anahtarAnahtari.isEmpty })
        dogrula("kilitli satır a11y anahtarı locked",
                bosSatirlar.allSatisfy { $0.a11yAnahtari == "wayin.a11y.locked" })
        dogrula("gizleme bayrağı KAPALI ve sabittir",
                KilitAgiCekirdegi.kilitGizlenebilir == false)

        let karisik = KilitAgiCekirdegi.satirlar(
            kurallar: kurallar,
            okumalar: [
                "kapi.ucuncu_yuva": KapiOkumasi(mevcut: 2, koken: .kazanilmis),
                "kapi.terminal": KapiOkumasi(mevcut: 1, koken: .teslimEdilmis),
            ],
            sifirKelimeleri: ["kapi.ucuncu_yuva": "TO 3", "kapi.terminal": "NOT YET"]
        )
        dogrula("2/3 kilitli kalır", karisik[0].durum == .kilitli && karisik[0].sayacMetni == "2/3")
        dogrula("açık ama TESLİM EDİLMİŞ kapı altın DEĞİL", karisik[1].tokenAdi == "kervanAltini")
        dogrula("açık satır a11y anahtarı open", karisik[1].a11yAnahtari == "wayin.a11y.open")

        // ── YASA-6 · ÇUBUK OLASILIK GÖSTERMEZ ───────────────────────────
        dogrula("olasılık bayrağı KAPALI", KilitAgiCekirdegi.cubukOlasilikGosterir == false)

        // ── YASA-7 · 44pt ───────────────────────────────────────────────
        dogrula("hedef alanı ≥ 44pt", KilitAgiCekirdegi.hedefAlaniPt >= 44)

        print("\n\(kosan) iddia · \(basarisiz) düşük")
        if basarisiz > 0 { exit(1) }
    }
}
