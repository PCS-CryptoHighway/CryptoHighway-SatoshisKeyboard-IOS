//
//  SKUyanisKayitKurali.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (Blok 245 · T1 · h.52)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Uyanış KAYDININ (Server `SkOnboarding`) ne zaman YAZILDIĞI — kapının
//  KARARINDAN ayrı, saf hâli. Kapı (`SKUyanisKapiKurali.acik`) uyanışı kimin
//  göreceğine karar verir ve `yayinda`ya bağlı kalır; bu dosya `yayinda`
//  OKUMAZ. Foundation yok, saat yok, yan etki yok: nöbet
//  (`sk_uyanis_kayit_guard`) bu dosyayı `swiftc` ile derleyip istek listesini
//  SAYAR.
//
//  ═══ KARAR (`IOS-RN-TRIAL-MIMARI-NOTU.md` §5, Server D6) ══════════════════
//  Oturum (uid) varsa `POST /sk/onboarding/beat` ve `/complete` yazılır.
//  Server `trialBaslat` `completedAt` ister; `complete` beat satırı olmadan
//  409 ONBOARDING_NOT_STARTED döner. Kayıt yazılmazsa 30 dk deneme mobilde
//  hiç başlamaz. Güvenli: beat monoton (geri düşürmez), complete idempotent.
//
//  ═══ ÖNBELLEK = KAPININ GİRDİSİ ═══════════════════════════════════════════
//  Yazma önbelleği değiştirmez; önbellek yalnız sunucu cevap vermişse
//  (`bilinmiyor` değilse) bugünkü gibi ilerler. Böylece kapı kararı aynı kalır.
//
//  ═══ PROBE ════════════════════════════════════════════════════════════════
//  `-skBeat` (DEBUG) bir YALITIMDIR: anahtarlıkta oturum kalmış olsa da
//  sunucuya atlanmış vuruş ya da bitiş yazmaz.
//

/// Sunucuya giden uyanış kaydı isteği.
enum SKUyanisKayitIstegi: Equatable {
    /// `POST /sk/onboarding/beat` `{beat}`.
    case vurus(String)
    /// `POST /sk/onboarding/complete`.
    case tamamla
}

enum SKUyanisKayitKurali {

    /// Uyanışın son vuruşu (`SKVurus.arcadeResult`'ın adı; nöbet K5 eşler).
    /// Bu dosya Foundation'sız tek başına derlendiği için ad burada yazılı.
    static let sonVurus = "arcade-result"

    /// Kayıt yazılır mı: oturum var ve probe değil. `yayinda` girdisi YOK.
    static func yazilir(uid: String?, probe: Bool) -> Bool {
        uid != nil && !probe
    }

    /// Akış her vuruşa girişte.
    static func vurusIstekleri(_ vurus: String, uid: String?, probe: Bool) -> [SKUyanisKayitIstegi] {
        yazilir(uid: uid, probe: probe) ? [.vurus(vurus)] : []
    }

    /// "Open the terminal".
    static func tamamlaIstekleri(uid: String?, probe: Bool) -> [SKUyanisKayitIstegi] {
        yazilir(uid: uid, probe: probe) ? [.tamamla] : []
    }

    /// Vuruştan sonra önbellek (kapının girdisi). `bilinmiyor` DEĞİŞMEZ.
    static func vurusSonrasi(_ d: SKUyanisHesapDurumu) -> SKUyanisHesapDurumu {
        d == .yok ? .basladi : d
    }

    /// Bitişten sonra önbellek. `bilinmiyor` DEĞİŞMEZ.
    static func tamamlaSonrasi(_ d: SKUyanisHesapDurumu) -> SKUyanisHesapDurumu {
        d == .bilinmiyor ? .bilinmiyor : .bitti
    }

    /// Bitişte cihaza yazılacak "bitiren hesap": oturumun uid'si; probe ve
    /// oturumsuz bitiş YAZMAZ (hangi hesabın bitirdiği kanıtlanamaz).
    static func bitirenUidYazilir(uid: String?, probe: Bool) -> String? {
        yazilir(uid: uid, probe: probe) ? uid : nil
    }

    /// Bitiş garantisi (açılış): bu cihazda bitti, oturum var VE uyanışı bu
    /// cihazda bitiren hesap bu oturumsa sunucuya sorulur — `complete`
    /// kaybolduysa yeniden gönderilecek (h.52 açık maddesi). İkinci hesap ya da
    /// bitiren uid'si yazılmamış eski kurulum → sorulmaz (Server D6: "uyanış
    /// bitti" yalnız gerçekten bitirmiş hesaba yazılır; karar 3 yeniden açıldı).
    static func garantiOkunur(uid: String?, probe: Bool, cihazBitti: Bool, bitirenUid: String?) -> Bool {
        yazilir(uid: uid, probe: probe) && cihazBitti && bitirenUid != nil && bitirenUid == uid
    }

    /// Sunucu `completed:false` derse önce son vuruş, sonra TEK `complete`
    /// (T1b, web 247 sırası): 245'ten önce uyanışı bitirmiş hesabın beat
    /// satırı yok ve Server `complete`e 409 ONBOARDING_NOT_STARTED der; beat
    /// monoton olduğundan satırı olan hesapta zararsız. `true`, düşüş (`nil`)
    /// ya da cihazda bitmemiş uyanış → istek yok.
    static func garantiIstekleri(uid: String?, probe: Bool, cihazBitti: Bool, bitirenUid: String?,
                                 sunucuTamamlandi: Bool?) -> [SKUyanisKayitIstegi] {
        garantiOkunur(uid: uid, probe: probe, cihazBitti: cihazBitti, bitirenUid: bitirenUid)
            && sunucuTamamlandi == false
            ? [.vurus(sonVurus), .tamamla] : []
    }
}
