//
//  sk_uyanis_kapisi_probe.swift
//  UYANIŞ KAPISI fikstür sınavı (h.52 · h.46a) — `SKUyanisKapiKurali.swift` ile
//  birlikte swiftc'e verilip GERÇEKTEN koşturulur. Derlenmeyen kanıt kanıt
//  değildir.
//
//  İki katman:
//   1. ADLI HİKÂYELER — h.52'nin söylediği her cümle bir iddia.
//   2. TAM TABLO — 2³ × 4 = 32 girdinin HEPSİ, kuralın ikinci ve bağımsız
//      bir yazımıyla (`beklenen`) karşılaştırılır. Satır sırası kayarsa
//      (ör. cihaz işareti sunucu cevabının önüne geçerse) tablo yakalar.
//

@main
struct UyanisKapisiProbe {
    static var dusen = 0
    static var iddiaSayisi = 0

    static func iddia(_ kosul: Bool, _ ad: String) {
        iddiaSayisi += 1
        if kosul { print("  ✓ \(ad)") } else { print("  ✕ \(ad)"); dusen += 1 }
    }

    static func k(probe: Bool = false, yayinda: Bool = true, hesap: SKUyanisHesapDurumu,
                  cihaz: Bool = false) -> Bool {
        SKUyanisKapiKurali.acik(probe: probe, yayinda: yayinda, hesap: hesap, cihazBitti: cihaz)
    }

    /// Kuralın İKİNCİ yazımı — "sunucu cevap verdiyse sunucu, vermediyse cihaz".
    static func beklenen(_ probe: Bool, _ yayinda: Bool, _ hesap: SKUyanisHesapDurumu,
                         _ cihaz: Bool) -> Bool {
        if probe { return true }
        guard yayinda else { return false }
        let sunucuBitti: Bool? = hesap == .bilinmiyor ? nil : (hesap == .bitti)
        return !(sunucuBitti ?? cihaz)
    }

    static func main() {
        // ── 1 · ADLI HİKÂYELER (h.52 + tasarım ilkesi) ──────────────────
        iddia(!k(hesap: .bitti), "h.52 ikinci cihaz: hesap bitirdi, bu cihaz bilmiyor → KAPALI")
        iddia(k(hesap: .basladi), "h.52 yeni cihaz: hesap yarıda → AÇIK (baştan)")
        iddia(k(hesap: .yok), "hiç başlamamış hesap → AÇIK (1.3 hesabı için ayrı yol yok)")
        iddia(k(hesap: .yok, cihaz: true),
              "sunucu cevap verdiyse cihaz işareti okunmaz: aynı telefonda ikinci hesap → AÇIK")
        iddia(k(hesap: .bilinmiyor), "çevrimdışı/bayrak kapalı, cihazda bitmemiş → AÇIK")
        iddia(!k(hesap: .bilinmiyor, cihaz: true), "çevrimdışı/bayrak kapalı, cihazda bitmiş → KAPALI")
        for h in [SKUyanisHesapDurumu.bilinmiyor, .yok, .basladi, .bitti] {
            iddia(!k(yayinda: false, hesap: h), "yayinda=false: \(h) → KAPALI")
            iddia(k(probe: true, yayinda: false, hesap: h, cihaz: true), "probe (-skBeat) her koşulda AÇAR: \(h)")
        }

        // Cevap eşlemesi
        iddia(SKUyanisKapiKurali.durum(tamamlandi: nil, sonVurusVar: nil) == .bilinmiyor,
              "istek düştü (404/401/409/ağ/tavan) → bilinmiyor")
        iddia(SKUyanisKapiKurali.durum(tamamlandi: true, sonVurusVar: true) == .bitti, "completed → bitti")
        iddia(SKUyanisKapiKurali.durum(tamamlandi: true, sonVurusVar: false) == .bitti,
              "completed (lastBeat tanınmıyor) → bitti")
        iddia(SKUyanisKapiKurali.durum(tamamlandi: false, sonVurusVar: true) == .basladi, "lastBeat var → başladı")
        iddia(SKUyanisKapiKurali.durum(tamamlandi: false, sonVurusVar: false) == .yok, "satır yok → yok")

        // ── 2 · ÇIKIŞ (h.46a) ────────────────────────────────────────────
        iddia(SKUyanisKapiKurali.cikis(basladigindaYanitliydi: true) == .secimiKoru,
              "h.46a tekrar izleyen Classic oyuncusu Classic'te kalır (seçim ezilmez)")
        iddia(SKUyanisKapiKurali.cikis(basladigindaYanitliydi: false) == .skTerminal,
              "h.46a kabuk sorusunu hiç cevaplamamış → SK › Fun › Terminal")

        // ── 2b · VARIŞ (plan §0.3 "Open the terminal → Fun › Terminal") ──
        iddia(SKUyanisKapiKurali.varis(cikis: .secimiKoru, classic: true) == .classicTerminal,
              "korunan Classic seçimi → Classic'in Terminal'i")
        iddia(SKUyanisKapiKurali.varis(cikis: .secimiKoru, classic: false) == .skFunTerminal,
              "korunan SK seçimi (pil Ranked'de olsa da) → Fun › Terminal (orkestra denetimi 13)")
        iddia(SKUyanisKapiKurali.varis(cikis: .skTerminal, classic: false) == .skFunTerminal,
              "cevapsız oyuncu SK'ye yazıldı → Fun › Terminal")
        iddia(SKUyanisKapiKurali.varis(cikis: .skTerminal, classic: true) == .skFunTerminal,
              "SK yazılan çıkış Classic'e inmez (kabuk SK yazıldı)")

        // ── 3 · TAM TABLO (32 girdi) ─────────────────────────────────────
        var satir = 0, tutmayan: [String] = []
        let b = [false, true]
        for probe in b { for yayinda in b { for cihaz in b {
            for h in [SKUyanisHesapDurumu.bilinmiyor, .yok, .basladi, .bitti] {
                satir += 1
                let g = SKUyanisKapiKurali.acik(probe: probe, yayinda: yayinda, hesap: h, cihazBitti: cihaz)
                if g != beklenen(probe, yayinda, h, cihaz) {
                    tutmayan.append("p=\(probe) y=\(yayinda) h=\(h) c=\(cihaz) → \(g)")
                }
            }
        }}}
        iddia(satir == 32 && tutmayan.isEmpty,
              "tam tablo \(satir)/32 satır ikinci yazımla aynı" +
              (tutmayan.isEmpty ? "" : " — tutmayan: " + tutmayan.prefix(3).joined(separator: " | ")))

        print("IDDIA \(iddiaSayisi) DUSEN \(dusen)")
        if dusen > 0 { exit1() }
    }

    static func exit1() -> Never { fatalError("fikstür düştü") }
}
