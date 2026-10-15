//
//  sk_uyanis_kayit_probe.swift
//  UYANIŞ KAYDI fikstür sınavı (Blok 245 · T1) — `SKUyanisKayitKurali.swift` +
//  `SKUyanisKapiKurali.swift` ile birlikte swiftc'e verilip GERÇEKTEN koşturulur.
//
//  Kural istek LİSTESİ döndürür; bu sınav listeyi SAYAR (sunucu stub'ı yerine
//  sayaç): kaç `beat`, kaç `complete` gider.
//
//   K1 `yayinda=false` + oturum → beat ve complete GİDER (kural `yayinda` okumaz)
//   K2 oturum yok → hiçbir istek gitmez (probe da yalıtımdır)
//   K3 kapı kararı DEĞİŞMEDİ: önbellek `bilinmiyor` iken vuruş/bitiş önbelleği
//      değiştirmez; `yayinda=false` kapısı her girdide kapalı kalır
//   K4 cihaz bitti ∧ sunucu `completed:false` → TEK complete
//   K7 garanti yalnız uyanışı bu cihazda BİTİREN uid için (ikinci hesap · eski kurulum → 0)
//   K5 garanti complete'ten ÖNCE son vuruşu (`arcade-result`) yollar — 245'ten
//      önce bitmiş hesabın beat satırı yok, yoksa Server 409 ONBOARDING_NOT_STARTED
//

@main
struct UyanisKayitProbe {
    static var dusen = 0
    static var iddiaSayisi = 0

    static func iddia(_ kosul: Bool, _ ad: String) {
        iddiaSayisi += 1
        if kosul { print("  ✓ \(ad)") } else { print("  ✕ \(ad)"); dusen += 1 }
    }

    typealias R = SKUyanisKayitKurali

    static func say(_ l: [SKUyanisKayitIstegi], _ hedef: SKUyanisKayitIstegi) -> Int {
        l.filter { $0 == hedef }.count
    }

    static func main() {
        let hesaplar: [SKUyanisHesapDurumu] = [.bilinmiyor, .yok, .basladi, .bitti]

        // ── K1 · oturum varsa yazılır (yayinda kuralın girdisi DEĞİL) ─────
        for v in ["intro", "prompt", "waking", "terminal"] {
            let l = R.vurusIstekleri(v, uid: "uid-1", probe: false)
            iddia(l == [.vurus(v)], "K1 oturum + yayinda=false: vuruş \(v) → 1 beat")
        }
        let t = R.tamamlaIstekleri(uid: "uid-1", probe: false)
        iddia(say(t, .tamamla) == 1 && t.count == 1, "K1 oturum + yayinda=false: Open the terminal → 1 complete")
        iddia(R.yazilir(uid: "uid-1", probe: false), "K1 yazilir(uid) = true")

        // ── K2 · oturum yok → hiçbir şey ─────────────────────────────────
        iddia(R.vurusIstekleri("intro", uid: nil, probe: false).isEmpty, "K2 oturum yok: beat yok")
        iddia(R.tamamlaIstekleri(uid: nil, probe: false).isEmpty, "K2 oturum yok: complete yok")
        iddia(!R.yazilir(uid: nil, probe: false), "K2 yazilir(nil) = false")
        iddia(R.garantiIstekleri(uid: nil, probe: false, cihazBitti: true, bitirenUid: "uid-1", sunucuTamamlandi: false).isEmpty,
              "K2 oturum yok: garanti complete yok")
        iddia(!R.garantiOkunur(uid: nil, probe: false, cihazBitti: true, bitirenUid: "uid-1"), "K2 oturum yok: garanti GET yok")
        // Probe (`-skBeat`, DEBUG) yalıtımdır: oturum kalmış olsa da sunucuya atlanmış vuruş yazmaz.
        iddia(R.vurusIstekleri("waking", uid: "uid-1", probe: true).isEmpty, "K2 probe: beat yok (yalıtım)")
        iddia(R.tamamlaIstekleri(uid: "uid-1", probe: true).isEmpty, "K2 probe: complete yok (yalıtım)")
        iddia(!R.garantiOkunur(uid: "uid-1", probe: true, cihazBitti: true, bitirenUid: "uid-1"), "K2 probe: garanti GET yok")

        // ── K3 · kapı kararı değişmedi ───────────────────────────────────
        iddia(R.vurusSonrasi(.bilinmiyor) == .bilinmiyor, "K3 bilinmiyor + vuruş → önbellek bilinmiyor kalır")
        iddia(R.tamamlaSonrasi(.bilinmiyor) == .bilinmiyor, "K3 bilinmiyor + bitiş → önbellek bilinmiyor kalır")
        iddia(R.vurusSonrasi(.yok) == .basladi, "K3 yok + vuruş → başladı (h.52 bugünkü gibi)")
        iddia(R.vurusSonrasi(.basladi) == .basladi, "K3 başladı + vuruş → başladı")
        iddia(R.vurusSonrasi(.bitti) == .bitti, "K3 bitti + vuruş → bitti (monoton)")
        for h in [SKUyanisHesapDurumu.yok, .basladi, .bitti] {
            iddia(R.tamamlaSonrasi(h) == .bitti, "K3 \(h) + bitiş → bitti (h.52 bugünkü gibi)")
        }
        // Yazma sonrası kapı: her girdide aynı karar (yazma kapıyı oynatmaz).
        for h in hesaplar {
            for cihaz in [false, true] {
                for yayinda in [false, true] {
                    let once = SKUyanisKapiKurali.acik(probe: false, yayinda: yayinda, hesap: h, cihazBitti: cihaz)
                    let sonra = SKUyanisKapiKurali.acik(probe: false, yayinda: yayinda,
                                                         hesap: R.vurusSonrasi(h), cihazBitti: cihaz)
                    if h == .bilinmiyor || h == .basladi || h == .bitti {
                        iddia(once == sonra, "K3 vuruş kapıyı oynatmaz: \(h) cihaz=\(cihaz) yayinda=\(yayinda)")
                    }
                    if !yayinda { iddia(!sonra, "K3 yayinda=false: \(h) cihaz=\(cihaz) → kapı KAPALI") }
                }
            }
        }

        // ── K4 · bitiş garantisi: tek complete ───────────────────────────
        iddia(R.garantiOkunur(uid: "uid-1", probe: false, cihazBitti: true, bitirenUid: "uid-1"), "K4 oturum ∧ cihaz bitti → GET okunur")
        iddia(!R.garantiOkunur(uid: "uid-1", probe: false, cihazBitti: false, bitirenUid: "uid-1"), "K4 cihaz bitmedi → GET yok")
        let g = R.garantiIstekleri(uid: "uid-1", probe: false, cihazBitti: true, bitirenUid: "uid-1", sunucuTamamlandi: false)
        iddia(say(g, .tamamla) == 1, "K4 cihaz bitti ∧ sunucu completed:false → TEK complete")
        iddia(R.garantiIstekleri(uid: "uid-1", probe: false, cihazBitti: true, bitirenUid: "uid-1", sunucuTamamlandi: true).isEmpty,
              "K4 sunucu completed:true → istek yok")
        iddia(R.garantiIstekleri(uid: "uid-1", probe: false, cihazBitti: true, bitirenUid: "uid-1", sunucuTamamlandi: nil).isEmpty,
              "K4 sunucu cevap vermedi (404/ağ) → istek yok")
        iddia(R.garantiIstekleri(uid: "uid-1", probe: false, cihazBitti: false, bitirenUid: "uid-1", sunucuTamamlandi: false).isEmpty,
              "K4 cihaz bitmedi → istek yok (yarıda kalan uyanış bitiş yazmaz)")

        // ── K5 · garanti: önce son vuruş, sonra complete (web 247 sırası) ──
        iddia(R.sonVurus == "arcade-result", "K5 son vuruş arcade-result (SKVurus son vakası)")
        iddia(g == [.vurus("arcade-result"), .tamamla], "K5 garanti sırası: beat arcade-result → complete")
        iddia(say(g, .vurus("arcade-result")) == 1 && g.count == 2, "K5 garanti tam iki istek (1 beat + 1 complete)")
        iddia(R.garantiIstekleri(uid: "uid-1", probe: false, cihazBitti: true, bitirenUid: "uid-1", sunucuTamamlandi: true).isEmpty,
              "K5 sunucu bitti → beat de yok")

        // ── K7 · garanti yalnız uyanışı BİTİREN hesap için (karar 3 yeniden açıldı) ──
        iddia(R.garantiIstekleri(uid: "uid-2", probe: false, cihazBitti: true, bitirenUid: "uid-1",
                                 sunucuTamamlandi: false).isEmpty, "K7 ikinci hesap (uid ≠ bitiren) → istek yok")
        iddia(!R.garantiOkunur(uid: "uid-2", probe: false, cihazBitti: true, bitirenUid: "uid-1"),
              "K7 ikinci hesap → GET de yok")
        iddia(R.garantiIstekleri(uid: "uid-1", probe: false, cihazBitti: true, bitirenUid: "uid-1",
                                 sunucuTamamlandi: false) == [.vurus("arcade-result"), .tamamla],
              "K7 aynı hesap → beat + complete")
        iddia(R.garantiIstekleri(uid: "uid-1", probe: false, cihazBitti: true, bitirenUid: nil,
                                 sunucuTamamlandi: false).isEmpty, "K7 eski kurulum (bitiren uid yok) → istek yok")
        iddia(!R.garantiOkunur(uid: "uid-1", probe: false, cihazBitti: true, bitirenUid: nil),
              "K7 eski kurulum → GET de yok")
        iddia(R.bitirenUidYazilir(uid: "uid-1", probe: false) == "uid-1", "K7 bitişte oturum uid'si yazılır")
        iddia(R.bitirenUidYazilir(uid: "uid-1", probe: true) == nil, "K7 probe bitişi uid yazmaz (yalıtım)")
        iddia(R.bitirenUidYazilir(uid: nil, probe: false) == nil, "K7 oturumsuz bitiş uid yazmaz")

        print("IDDIA \(iddiaSayisi) DUSEN \(dusen)")
    }
}
