//
//  KunyeMetin.swift
//  CryptoHighway
//
//  KÜNYE — ÜÇ BLOĞUN METİN KAPISI: kendi tablosu, kendi yedeği (2026-09-10).
//
//  ═══ NİYE AYRI TABLO — ÖLÇÜLMÜŞ BİR ÇAKIŞMA, İKİNCİ KEZ ═══════════════════
//  `SicilMetin.swift` künyesi 2026-09-10 00:19'u anlatıyor: `Localizable.strings`
//  aynı gün paralel bir oturum tarafından TAM DOSYA olarak yeniden yazıldı ve
//  eklenen blok iz bırakmadan kayboldu. `ContentPacks/set-merdiveni-*` aynı
//  kaybı İKİ KEZ yaşadı. Üçüncü kez aynı dosyada kapışmak, kaybedeni yine
//  sessiz yapardı: ekranda `kunye.block.play` yazar, kimse hata görmezdi.
//
//  Karar: bu yüzey KENDİ tablosunu taşır (`Kunye.strings`). Kural değişmedi —
//  gerçek `.strings`, gerçek EN↔TR paritesi, nöbetle denetlenir — yalnız
//  çakışma yüzeyi sıfırlandı.
//
//  ═══ YEDEK BİR AYNADIR, İKİNCİ BİR GERÇEK DEĞİL ══════════════════════════
//  `enYedek` EN gövdeyi taşır; tablo bundle'a ulaşmazsa ekranda anahtar adı
//  değil DOĞRU İNGİLİZCE görünür ([[feedback_vakum_basari]]). İki kopya bir
//  kural değil bir AYNADIR: `kunye_uc_blok_guard.py` Y8 yasası `enYedek` ile
//  `en.lproj/Kunye.strings` arasında anahtar VE değer farkı bulursa kırmızı.
//
import Foundation

enum KunyeMetin {
    static let tablo = "Kunye"

    /// EN KANONİK GÖVDE — `en.lproj/Kunye.strings` ile BİREBİR aynıdır (Y8).
    static let enYedek: [String: String] = [
        "kunye.mantra": "A CARD IS A CONTRACT. EVERY LINE HAS A WORKING BRANCH BEHIND IT.",
        "kunye.block.play": "IN PLAY",
        "kunye.block.ladder": "THE LADDER",
        "kunye.block.hand": "IN HAND",
        "kunye.effect.ATACK_MASTER": "+%@ combo on every strike while worn.",
        "kunye.effect.APS_MASTER": "Up to %@ APS a second count, each one paying a full extra strike.",
        "kunye.effect.OMEGATSU_MASTER": "%@ on every strike inside the Omegatsu phase.",
        "kunye.effect.FIRE_MASTER": "Fire stacks cap at %@. Ten APS lights one; Ultimate spends them all.",
        "kunye.effect.PRISM_REFRACTOR": "Omegatsu phase multiplier 10 + %@ = %@.",
        "kunye.effect.ULTIMATE_MASTER": "+%@%% Virtual $ on every Ultimate payout.",
        "kunye.effect.KEYBOARD": "%@ leverage on every Terminal position. This level sets it; nothing else does.",
        "kunye.effect.REFINE_MASTER": "Opens the Reforge for every item at %@ or below. Exempt from its own gate.",
        "kunye.effect.zero": "NOTHING YET AT THIS LEVEL. THE REFORGE IS THE ONLY WAY UP.",
        "kunye.effect.none": "CARRIES NO STAT — WORN, NOT WIELDED.",
        "kunye.effect.consumable": "NO STAT — SPENT IN THE REFORGE, NOT WORN.",
        "kunye.effect.consumable.material": "NO STAT — USED UP IN THE REFORGE, NOT WORN.",
        "kunye.ladder.range": "+0 → +%@",
        "kunye.ladder.range.max": "MAX",
        "kunye.ladder.state.here": "HERE",
        "kunye.ladder.state.climbed": "CLIMBED",
        "kunye.ladder.state.after": "AFTER %@",
        "kunye.ladder.state.rank.one": "RANK %@ LANDS A PIECE",
        "kunye.ladder.state.rank.band": "RANK %@–%@ LANDS A PIECE",
        "kunye.ladder.consumable": "NO LADDER. SPENT IN THE REFORGE, NOT CLIMBED.",
        "kunye.ladder.consumable.material": "NO LADDER. USED UP IN THE REFORGE, NOT CLIMBED.",
        "kunye.ladder.next": "NEXT · %@",
        "kunye.ladder.cost": "%@ · %@ GOLD · BASE %@%%",
        "kunye.ladder.copy.scroll": "Uses up a %@ copy. A Copy Scroll can stand in for it.",
        "kunye.ladder.copy.crossing": "Uses up a %@ copy. No scroll covers this crossing.",
        "kunye.ladder.copy.tier": "Uses up a %@ copy, or one at %@ for +%@ on the roll.",
        "kunye.ladder.hundred": "Same level +%@, five Boost Scrolls +%@: the hundred is always within reach.",
        "kunye.ladder.gate": "Needs your Refine Master at %@ or above.",
        "kunye.ladder.max": "MAX. The ladder ends here; the Reforge refuses before it takes a single cent.",
        "kunye.ladder.noPath": "The Reforge does not take this name. Its rung is where it was earned.",
        "kunye.ladder.reading": "READING THE REFORGE",
        "kunye.ladder.silent": "THE REFORGE DID NOT ANSWER. NOTHING IS GUESSED HERE.",
        "kunye.hand.free.all": "%@ · ALL FREE",
        "kunye.hand.free.some": "%@ FREE OF %@ · %@ LISTED ON THE TERMINAL",
        "kunye.hand.burn.material": "Sacrificed only into its own name, and used up. At the target's level: +%@ on the roll.",
        "kunye.hand.burn.spent": "Spent in the Reforge. Cost, not material.",
        "kunye.hand.burn.spent.material": "Used up in the Reforge. It stands in for the sacrificed copy.",
        "kunye.hand.burn.none": "Cannot be sacrificed. The Reforge does not take this name.",
        "kunye.hand.set": "%@ · %@/%@ HELD",
        "kunye.hand.set.none": "NO SET · STANDS ALONE",
        "kunye.hand.more": "MORE OF THESE FALL IN LFA DROP AND GO TO THE LEADERBOARD'S TOP 25 EACH DAY.",
        "kunye.hand.more.consumable": "MORE OF THESE FALL AT BASIC IN LFA DROP AND GO TO LEADERBOARD RANKS 26–100.",
    ]

    /// Anahtarı UYGULAMA dilinde çözer — `SicilMetin.t` ile aynı zincir:
    /// cihaz dili değil, oyuncunun SEÇTİĞİ dil.
    static func t(_ key: String) -> String {
        let yedek = enYedek[key] ?? key
        let cozulen = AppLocale.bundle(for: AppLocale.code)
            .localizedString(forKey: key, value: yedek, table: tablo)
        return cozulen.isEmpty ? yedek : cozulen
    }

    /// Biçimli metin (`%@`). Ayrı ad — `t` ile aynı adı taşısaydı iki
    /// argümanlı çağrı belirsiz olurdu.
    static func tf(_ key: String, _ args: CVarArg...) -> String {
        TurkceSayiEki.bicimle(t(key), args, dil: AppLocale.code)
    }
}
