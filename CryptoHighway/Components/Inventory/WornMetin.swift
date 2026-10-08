//
//  WornMetin.swift
//  CryptoHighway
//
//  KULLANIM YALDIZI — "WORN INSCRIPTION" ailesinin METİN KAPISI
//  (2026-09-11 · tür: item-ailesi · sunucu bildirimi
//   src/content/kullanim-yaldizi/kullanim-yaldizi.icerik.ts §8 METINLER)
//
//  ═══ NİYE AYRI TABLO ══════════════════════════════════════════════════════
//  `KanitMetin` / `SicilMetin` künyelerinde ölçülü: `Localizable.strings` bu
//  tur da başka hatların elinde (git status: M, iki dil, 2026-09-10 23:00+).
//  Aynı dosyada kapışmak kaybedeni SESSİZ yapar — ekranda "worn.rule" yazar
//  ve kimse bir hata görmez. Bu aile KENDİ tablosunu taşır (`Worn.strings`,
//  EN + TR, gerçek parite, nöbetle).
//
//  ═══ TEK GERÇEK SUNUCUDADIR — BU BİR AYNADIR, İKİNCİ BİR GERÇEK DEĞİL ═══
//  EN gövde sunucu bildirimi `METINLER[].enMetin` ile BİREBİR; TR gövde
//  `trMetin` ile birebir. Nöbet (`tools/numbers/kullanim_yaldizi_guard.py`
//  Y2) üç aynayı eşitler: `enYedek` ≡ `en.lproj/Worn.strings` ≡ sunucu.
//  Biri düzeltilip öteki unutulursa o gün öğrenilir; tablo bundle'a hiç
//  ulaşmazsa ekranda anahtar adı değil DOĞRU İNGİLİZCE görünür.
//
//  ═══ EŞİK METİNDE SÖZCÜK, KODDA SAYI ═════════════════════════════════════
//  "Twenty-five" sözcüğü sunucu `GILD_THRESHOLD`un metin hâlidir. Sunucu
//  nöbeti YASA-3 sözcüğü sayıya eşitler; iOS nöbeti Y3 aynı sözcüğü
//  `IdentityAppearanceSlot.ustaEsik`e eşitler. Bu dosyada sayı YAZILMAZ —
//  iki yerde iki eşik olmasın (ikiz sayı yasağı).
//
//  ═══ KANAL — kanalsız içerik üretilmez ═══════════════════════════════════
//  Omegatsu zinciri, parça TAKILIYKEN (`registerIdentityMasteryTick`,
//  lfa.socket.ts Omegatsu faz bloğu, BAYRAKSIZ). Satılmaz · sıfırlanmaz ·
//  devredilmez · stat vermez. Parça satın alınabilir — `worn.confession`
//  bunu oyuncuya AÇIKÇA söyler; inkâr kazanılanı da şüpheli yapar.
//
//  ═══ DİL SINIFI ═══════════════════════════════════════════════════════════
//  Bu tablo yalnız CHROME metinlerini taşır ⇒ hepsi TR paritelidir. Yazıtlar
//  (15 parça) ve mantra [K-BLOK]'tur: sunucu bildirimi §5/§9'da EN kalır,
//  `RelicLore` gibi `Text(verbatim:)` ile basılır — bu tabloya GİRMEZ.
//
import Foundation

enum WornMetin {
    static let tablo = "Worn"

    /// EN KANONİK GÖVDE — `en.lproj/Worn.strings` ile BİREBİR aynıdır (Y2).
    static let enYedek: [String: String] = [
        "worn.label": "WORN",
        "worn.rule": "Gilding is written by use: Twenty-five Omegatsu chains completed while this piece is equipped. It cannot be bought, gifted, traded or reset.",
        "worn.progress": "Worn through %d of Twenty-five chains.",
        "worn.empty.collected": "COLLECTED, NEVER CARRIED. The shelf counts what you own. This line counts what you took into the chain. Equip a piece and the count starts.",
        "worn.empty.none": "NOTHING WORN YET. No identity piece is equipped, so nothing is being counted. The count belongs to the piece, not to the account.",
        "worn.takeoff": "Taking it off does not erase what is written. It only stops the count.",
        "worn.confession": "The piece can be bought. The mark on it cannot. That is the whole difference between owning a thing and having used it.",
        "worn.a11y.gilded": "Gilded. Worn through Twenty-five chains.",
        "worn.a11y.counter": "Owned %1$d of %2$d. Gilded %3$d of %2$d.",
    ]

    /// Anahtarı UYGULAMA dilinde çözer — `AppLocale.bundle(for:)` zinciri:
    /// cihaz dili değil, oyuncunun SEÇTİĞİ dil.
    static func t(_ key: String) -> String {
        let yedek = enYedek[key] ?? key
        let cozulen = AppLocale.bundle(for: AppLocale.code)
            .localizedString(forKey: key, value: yedek, table: tablo)
        return cozulen.isEmpty ? yedek : cozulen
    }

    /// Biçimli metin (`%d` / `%1$d`). Ayrı ad — `t` ile aynı adı taşısaydı iki
    /// argümanlı çağrı belirsiz olurdu.
    static func tf(_ key: String, _ args: CVarArg...) -> String {
        TurkceSayiEki.bicimle(t(key), args, dil: AppLocale.code)
    }
}
