//
//  SKUyanisKapiKurali.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (M1-C · h.52 · h.46a)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Uyanışı KİM görür ve bitince oyuncu NEREYE iner — iki kuralın SAF hâli.
//  Girdiler dışarıda okunur (`SKUyanisKapisi`: UserDefaults + hesap
//  önbelleği), karar burada verilir. Foundation yok, saat yok, yan etki yok:
//  nöbet (`sk_uyanis_kapisi_guard` U4) bu dosyayı `swiftc` ile derleyip
//  tabloyu satır satır KOŞTURUR.
//
//  ═══ h.52 KARAR + TASARIM İLKESİ (Reader 2026-09-24) ══════════════════════
//  Kapı hesap başına: sunucunun `SkOnboarding` kaydı (`GET /sk/onboarding`)
//  karar verir; sunucu cevap vermezse (bağlantı yok, bayrak kapalı) cihaz
//  işareti (`sk_uyanis`). App Store'da 0 oyuncu ⇒ 1.3 hesabı, tek seferlik
//  kart ya da Classic'in yeni-kullanıcı işareti için AYRI YOL YOK: bitirmemiş
//  her hesap uyanışı bir kez görür.
//
//  ═══ h.46a KARAR (Reader 2026-09-24) ══════════════════════════════════════
//  Uyanış oyuncunun KABUK seçimini EZMEZ: kabuk sorusunu daha önce
//  cevaplamış oyuncu (Classic'teyse Classic) seçtiği kabuğa döner; yalnız hiç
//  cevaplamamış oyuncu SK'ye geçer.
//
//  ═══ VARIŞ (plan §0.3 "Open the terminal → Fun › Terminal") ═══════════════
//  Kabuk korunur, VARIŞ düğmenin dediği yerdir: SK'de Fun › Terminal (pil
//  Ranked'de kalmış olsa da — orkestra denetimi 13, 2026-09-26), Classic'te
//  Classic'in Terminal ekranı. Kabuk bir seçimdir, pil bir konumdur.
//

/// Hesabın sunucudaki uyanış kaydı — önbellekten okunur.
enum SKUyanisHesapDurumu: Equatable {
    /// Sunucu cevap vermedi, bayrak kapalı (404), oturum yok, adres yok ya
    /// da önbellek başka bir hesaba ait. Karar cihaz yedeğine düşer.
    case bilinmiyor
    /// Sunucu cevap verdi, bu hesabın uyanış satırı YOK.
    case yok
    /// Satır var, `completedAt` boş — uyanış başlamış, bitmemiş.
    case basladi
    /// `completedAt` dolu — bu hesap uyanışı (bir cihazda) bitirdi.
    case bitti
}

/// Uyanış bitince KABUK ne olur (h.46a).
enum SKUyanisCikis: Equatable {
    /// Kabuk sorusu hiç cevaplanmamıştı: SK kabuğu yazılır.
    case skTerminal
    /// Oyuncu kabuğunu zaten seçmişti: kabuk seçimi OLDUĞU GİBİ kalır.
    case secimiKoru
}

/// Uyanış bitince oyuncunun İNDİĞİ yer — "Open the terminal" ne diyorsa oraya.
enum SKUyanisVaris: Equatable {
    /// SK kabuğu, Fun › Terminal (pil Fun'a alınır; plan §0.3).
    case skFunTerminal
    /// Classic kabuğu, Classic'in Terminal ekranı (kabuk korunur).
    case classicTerminal
}

enum SKUyanisKapiKurali {

    /// Kapı. Sıra: probe → yayın → hesap kaydı → (yalnız sunucu
    /// bilinmiyorsa) cihaz işareti.
    static func acik(
        probe: Bool,
        yayinda: Bool,
        hesap: SKUyanisHesapDurumu,
        cihazBitti: Bool
    ) -> Bool {
        if probe { return true }                  // `-skBeat` (DEBUG)
        if !yayinda { return false }              // çıkış yazılana kadar
        switch hesap {
        case .bitti: return false                 // bu hesap bitirdi (hangi cihazda olursa)
        case .yok, .basladi: return true          // bitirmemiş hesap
        case .bilinmiyor: return !cihazBitti      // sunucu yok → cihaz yedeği
        }
    }

    /// `GET /sk/onboarding` cevabının eşlemesi. `nil` gövde = istek düştü
    /// (404 · 401 · 409 · ağ · tavan · çözümleme) ⇒ bilinmiyor.
    static func durum(tamamlandi: Bool?, sonVurusVar: Bool?) -> SKUyanisHesapDurumu {
        guard let tamamlandi, let sonVurusVar else { return .bilinmiyor }
        if tamamlandi { return .bitti }
        return sonVurusVar ? .basladi : .yok
    }

    /// Çıkış (h.46a). Girdi uyanış BAŞLARKEN okunur: başlangıçta cevapsız
    /// oyuncunun seçimi hemen SK yazılır (yarıda kesilirse Classic'te
    /// açılmasın), bu yüzden bitişteki `yanitlandi` artık bir şey söylemez.
    static func cikis(basladigindaYanitliydi: Bool) -> SKUyanisCikis {
        basladigindaYanitliydi ? .secimiKoru : .skTerminal
    }

    /// Varış: kabuk çıkışı + o anki kabuk. Yalnız KORUNAN bir Classic seçimi
    /// Classic'e iner; SK'de varış her durumda Fun › Terminal'dir.
    static func varis(cikis: SKUyanisCikis, classic: Bool) -> SKUyanisVaris {
        switch cikis {
        case .skTerminal: return .skFunTerminal
        case .secimiKoru: return classic ? .classicTerminal : .skFunTerminal
        }
    }
}
