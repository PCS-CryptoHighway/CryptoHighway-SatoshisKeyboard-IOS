//
//  Color.swift
//  CryptoHighway
//
//  Reader Design Language (RDL) — kanonik renk paleti
//  ===================================================
//  RDL = CryptoHighway iOS'un resmi tasarım dili (2026-05-10).
//  Felsefe: Maximinimalist (max dopamin + minimal noise).
//
//  Bu dosya **RDL'nin renk + opacity + card/divider modifier merkezi**dir.
//  Yeni feature/element eklenirken hardcoded `Color(hex:)` YASAK; aşağıdaki
//  semantic token'lardan birini kullan (`.brandCyan`, `.brandRed`, `.coinBTC`,
//  `.tierAncient` vb.). Opacity için literal yerine `.glowShadow()`,
//  `.accentBorder()` semantic helper'ları.
//
//  Trigger: "RDL'de aç", "RDL'ye uygun" → bu dosyaya başvur.
//  Memory referansı: glossary_rdl.md
//

import SwiftUI

extension Color {
    // MARK: - Hex initializer

    /// 13.6 (2026-09-10): eski gövde `Scanner` hatasını YUTUYORDU — bozuk girdi
    /// ("", "#GGG", "abc", 8 haneli RGBA) sessizce SİYAH oluyordu. Ölçüldü: 173 dize
    /// literali 6 haneli ve geçerli (nöbet `hex_gecerli_guard`); 67 çağrı VERİ
    /// GÜDÜMLÜ (sunucu/config'ten gelen dize) — sessiz siyah tam orada oyuncuya
    /// değer. Artık: girdi 6 (RRGGBB) ya da 8 (RRGGBBAA) hex hane değilse
    /// DEBUG'da `assertionFailure` (geliştirici derhal görür); Release'de siyah
    /// (davranış korunur — ve BİLEREK log yok: GEREK-1262 üretimde çıplak `print`
    /// yasaklar, `ciplak_print_guard` bunu ısırdı). Sessizlik Release'de sürer;
    /// kusur DEBUG'da ve nöbette (173 literal + veri güdümlü girdilerin kaynağı) yakalanır.
    init(hex: String) {
        var s = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("#") { s.removeFirst() }
        guard (s.count == 6 || s.count == 8), let rgb = UInt64(s, radix: 16) else {
            assertionFailure("Color(hex:) geçersiz girdi: \"\(hex)\" — 6 ya da 8 hex hane bekleniyor")
            self.init(red: 0, green: 0, blue: 0)
            return
        }
        if s.count == 8 {
            self.init(
                red: Double((rgb >> 24) & 0xFF) / 255.0,
                green: Double((rgb >> 16) & 0xFF) / 255.0,
                blue: Double((rgb >> 8) & 0xFF) / 255.0,
                opacity: Double(rgb & 0xFF) / 255.0
            )
            return
        }
        self.init(
            red: Double((rgb >> 16) & 0xFF) / 255.0,
            green: Double((rgb >> 8) & 0xFF) / 255.0,
            blue: Double(rgb & 0xFF) / 255.0
        )
    }

    // MARK: - Maximinimalist brand palette
    //
    // Tek dil: dominant hardcoded hex değerleri burada token olarak tanımlı.
    // Kanon dışındaki ham hex'ler yavaş yavaş bu tokenlere migrate edilebilir.
    // Yeni kod doğrudan token kullanmalı; eski kod refactor turu opsiyonel.
    //
    // ⚠ AŞAĞIDAKİ SAYILAR 2026-05-10 AUDIT'İNİN DONMUŞ FOTOĞRAFIDIR — güncel
    // sayım DEĞİLDİR. Burada yıllarca "Mevcut 149 adet çağrı" yazdı ve güncel
    // sanıldı; ilk kez ÖLÇÜLDÜĞÜNDE (2026-08-22) gerçek tablo şu çıktı:
    // 248 çağrı = 25 kanon token + 156 kanon dışı ham hex + 3 ternary'ye
    // gizlenmiş + 64 veri güdümlü. Sayı ELLE yazıldığı için sessizce çürüdü —
    // ölçülmeyen bir sözleşme tam olarak böyle ölür. Bu yüzden buraya bir daha
    // elle sayı yazılmaz; güncel sayımın TEK kaynağı nöbettir:
    //     python3 tools/numbers/rdl_token_guard.py
    // Yukarıdaki "hardcoded Color(hex:) YASAK" kuralı artık bir dilek değil,
    // mandallı bir kapıdır: taban tools/numbers/rdl_token_baseline.txt içinde
    // dosya dosya tutulur ve yalnız AŞAĞI iner.
    //
    // Dominant kullanım sıklığına göre seçildi (audit 2026-05-10):
    //   #2DD4A8 (149) → brandCyan
    //   #FFD700 ( 49) → brandGold
    //   #EF4444 ( 40) → brandRed
    //   #F59E0B ( 39) → brandAmber
    //   #8B5CF6 ( 35) → brandPurple
    //   #F97316 ( 33) → tierAncient
    //   #60A5FA ( 29) → brandBlue
    //   #0A1128 ( 23) → deepNavy
    //   #94A3B8 ( 19) → brandMuted
    //
    // Buy/Sell semantic (terminal):
    //   #10B981 → brandGreen (long/buy)
    //   #EF4444 → brandRed   (short/sell, brandRed ile aynı)

    // Brand
    /// 13.2 (2026-09-10): kanon hex TEK YERDE — 21 dosya `color: "2DD4A8"` dizesini elle taşıyordu.
    /// M1-B1 (2026-09-21): TEMA ROLÜ — `vurgu`. Değer artık yürürlükteki
    /// temadan okunur; Pro teması bugünkü değerdir (#2DD4A8), yani bu
    /// satırın bugünkü çıktısı DEĞİŞMEDİ. Tablo: `SKTema.palet`.
    static var brandCyanHex: String { TemaYonetici.palet.vurgu }
    static var brandCyan: Color { Color(hex: brandCyanHex) }
    static let brandBlue   = Color(hex: "60A5FA")
    static let brandBlueHex = "60A5FA"  // 13.2: veri güdümlü dizeler için kanon hex
    /// TEMA ROLÜ — `menekşe` (Pro: #8B5CF6).
    static var brandPurple: Color { Color(hex: brandPurpleHex) }

    // KADEME 1 — AKIŞ SICAKLIĞI (Görsel Devrim inişi). Sayının kendi dili:
    // artış ısıtır, silme buz tutar. "brandRed ASLA (kayıp dili)" kanunu
    // (PnLCelebrationOverlay) akış canlılığına da uygulanır — bu jetonlar
    // KAZANÇ/KAYIP değil SICAKLIK söyler.
    /// Köz — ısı rampasının tepesi. Değer RealizePop'un UNSTOPPABLE köz
    /// literaliyle BİLEREK aynı: iki sistem tek sıcaklık dili konuşur.
    static let pulseEmber = Color(hex: "FF6B2C")
    /// Buz çifti — donun açık ve derin ucu (azalış gradyanı; yargısız nötr,
    /// brandBlue'dan ayrı iş: o marka mavisi, bu SICAKLIK dilidir).
    static let pulseIceLight = Color(hex: "9BE8FF")
    static let pulseIceDeep = Color(hex: "3E7DFF")

    // THE READER MÜREKKEBİ — ustanın gövde gölgesi. `ReaderLoadingView`in
    // silüetinde zaten yaşayan değer burada kanonlaşır: karakter AYNI DNA'dan
    // büyür, yeni renk icat edilmez (VIZYON-GORSEL §2).
    static let readerInk = Color(hex: "0F4D3E")

    // ONE LANGUAGE (K60/K67) — bu altı renk canlıda ZATEN vardı ama ADI
    // yoktu: 27 ham kopya hâlinde yirmi yerde tekrarlanıyordu. Aynı rengi
    // iki yerde farklı yazmak bir dil değil bir kazadır. Değerler birebir
    // korundu; değişen tek şey artık TEK kaynaktan konuşmaları.
    /// Combo merdiveninin PRIMAL basamağı — magenta. LFA zincirinde
    /// `.primal` ve 100K bandı bu adı paylaşır (iki yerde AYNI dil).
    static let comboPrimal = Color(hex: "EC4899")
    /// Combo merdiveninin TRANSCENDENT basamağı — altın parıltı.
    /// brandGold DEĞİL: o kazanılmış 5/5 dilidir, bu bir combo basamağı.
    static let comboTranscendent = Color(hex: "FCD34D")
    /// ENSŌ KÂĞIDI — dōjō'nun kâğıt beyazı. Kırık beyaz; saf beyazın
    /// sert kenarı yerine mürekkebin üzerine düştüğü yüzey.
    static let ensoKagit = Color(hex: "E8E0CD")
    /// KERVAN ALTINI — tüccar/kervan ve kuşanmasız oyuncunun nötr sarısı.
    /// brandGold ASLA (kazanılmış 5/5 dili korunur): bu SATIN ALINABİLİR
    /// tarafın sarısıdır, kazanılmışın değil.
    static let kervanAltiniHex = "FACC15"
    static let kervanAltini = Color(hex: kervanAltiniHex)
    /// brandPurple'ın PARLAK eşi — Pro kademesinin vurgu ucu.
    static let tierProParlak = Color(hex: "C084FC")
    /// Basic/geri-düşüş gümüşü — kademesiz olanın rengi.
    static let tierGumus = Color(hex: "CBD5E1")
    static var brandPurpleHex: String { TemaYonetici.palet.menekse }  // 13.2: veri güdümlü dizeler için kanon hex
    /// TEMA ROLÜ — `amber` (Pro: #F59E0B).
    static var brandAmber: Color { Color(hex: brandAmberHex) }
    static var brandAmberHex: String { TemaYonetici.palet.amber }  // 13.2: veri güdümlü dizeler için kanon hex
    static let brandGold   = Color(hex: "FFD700")
    static let brandGoldHex = "FFD700"  // 13.2: veri güdümlü dizeler için kanon hex
    /// TEMA ROLÜ — `soluk` (Pro: #94A3B8).
    static var brandMuted: Color { Color(hex: brandMutedHex) }
    static var brandMutedHex: String { TemaYonetici.palet.soluk }  // 13.2: veri güdümlü dizeler için kanon hex
    static let deepNavy    = Color(hex: "0A1128")
    // 2026-07-19 görsel denetim — "1A2345" 12 dosyada token'sız geziyordu;
    // biri elle değişirse yüzeyler sessizce ayrışır. Tek RDL token'ı.
    static let bgDeepEnd   = Color(hex: "1A2345")

    // Semantic (trading)
    /// TEMA ROLÜ — `kazanç` (Pro: #10B981). buy / long / profit
    static var brandGreen: Color { Color(hex: TemaYonetici.palet.kazanc) }
    /// TEMA ROLÜ — `zarar` (Pro: #EF4444). sell / short / loss
    static var brandRed: Color { Color(hex: brandRedHex) }
    static var brandRedHex: String { TemaYonetici.palet.zarar }  // 13.2: veri güdümlü dizeler için kanon hex

    // RDL PROGRAMI DALGA-1 (2026-08-16) — token'ı OLMAYAN ama tekrar eden
    // iki renk isimlendirildi. İsimler ölçümden çıktı, uydurulmadı:
    //
    // `inkOnAccent` — 30 dosyada 50 çağrı; DAİMA accent/parlak zeminin
    // ÜSTÜNDEKİ yazı/glif rengi (UpgradeBadge rozeti, ProActionPanel buton
    // etiketi, QuestStrip tint). Yani rolü "koyu renk" değil MÜREKKEP.
    // `deepNavy` DEĞİLDİR (0A1128) — ayrı değer, ayrı iş.
    /// TEMA ROLÜ — `vurgu üstü` (Pro: #020E14).
    ///
    /// ⚠ YALNIZ `rdlVurgu` DOLGUSUNUN MÜREKKEBİDİR (M1-E G6, mimari notu
    ///   §5.2). 17 satır bunu ALTIN dolgunun üstüne de sürüyordu; Simple'da
    ///   vurgu üstü #FFFFFF olur ve altın (#FFD700) üstünde 1,40:1'e düşer.
    ///   Altın ve doktrin aksanı KİMLİKTİR, temaya bağlanmaz — mürekkebi de
    ///   bağlanmaz: `inkOnGold`.
    static var inkOnAccent: Color { Color(hex: TemaYonetici.palet.vurguUstu) }
    /// VURGU ÜSTÜ METİN — X127-1 (`X95-SIYAH-ROL-NOTU`, orkestra kabulü): `rdlVurgu` dolgusunun üstünde BUGÜN SİYAH
    /// (`colorBlack` / `.black`) yazılan yazı. Pro: varlık kataloğunun `colorBlack`'i — bugünkü piksel (`kartZemini` emsali,
    /// `inkOnAccent`in Pro değeri #020E14 birebir değil). Öteki temalar `inkOnAccent` (`vurguUstu`): Simple/Focus'ta vurgu
    /// #111111 ve siyah yazı 1,1:1'di, beyaz 18,9:1. ⚠ Zemin `rdlVurgu` olmalı: `.brand` asset'i temaya bağlı değildir
    /// (#2DD4A8 her temada) ve üstünde beyaz 1,9:1 kalır — çift birlikte göçer (`vurgu_ustu_metin_guard`).
    static var rdlVurguUstuMetin: Color {
        TemaYonetici.ortak.etkinTema == .pro ? .colorBlack : inkOnAccent
    }
    /// ÖRTÜ — X127-2 (`X95-SIYAH-ROL-NOTU`, dilim 2/5): sayfa, çekmece ya da modalın ARKASINI örten renk. α çağrı yerinde
    /// kalır (`Color.rdlOrtu.opacity(0.4)`). Pro: varlık kataloğunun `colorBlack`'i — bugünkü piksel (`kartZemini` emsali).
    /// Öteki temalar palet `ortu`: koyularda 000000 (bugünkü), Simple/Focus'ta FFFFFF (M0 `.sheet`/`.drawer` açıkta
    /// `rgba(255,255,255,.72)`). Siyah örtü beyaz sayfayı gri perdeye çeviriyordu (çekmece #A9A9A9 · ⓘ #A0A0A0).
    /// ⚠ PERDE (tam ekran tören, α ≥ 0,85 ya da opak) bu rol DEĞİLDİR, siyah kalır (`ortu_rol_guard`).
    static var rdlOrtu: Color {
        TemaYonetici.ortak.etkinTema == .pro ? .colorBlack : Color(hex: TemaYonetici.palet.ortu)
    }
    /// ÇUKUR — X127-3 (`X95-SIYAH-ROL-NOTU`, dilim 3/5): kart İÇİNDEKİ gömük zemin (segment, çip, rozet, beyan kutusu).
    /// Pro ve koyu temalar: varlık kataloğunun `colorBlack`'i, α çağrıdan — bugünkü piksel (`kartZemini` emsali).
    /// Açık temalar (`cukurOpak`): palet `girdi` opak, α yok sayılır (M0 açıkta gömük alan `--in` #EBEBED). Siyah α beyaz
    /// zeminde gri leke oluyordu (Quantum beyan kutusu #BFBFBF). ⚠ α'yı yalnız seçim farkı için kullanan yerler (çip
    /// seçili 0,4 / seçisiz 0,2) açıkta aynı görünür; seçim orada ✓ ya da aksan kenarıyla da işaretli (`cukur_rol_guard`).
    static func rdlCukur(_ alfa: Double) -> Color {
        TemaYonetici.ortak.etkinTema != .pro && TemaYonetici.palet.cukurOpak
            ? Color(hex: TemaYonetici.palet.girdi)
            : Color.colorBlack.opacity(alfa)
    }
    /// GÖLGE — X127-4 (`X95-SIYAH-ROL-NOTU`, dilim 4/5): kart / tost / modal gölgesi, vinyet ve atmosfer karartması,
    /// kabartma kenarının alt yüzü. Pro: varlık kataloğunun `colorBlack`'i, α çağrıdan — bugünkü piksel (`kartZemini`
    /// emsali). Öteki temalar α × palet `golgeOrani`: koyularda 1 (bugünkü), Simple/Focus'ta 0,27 (M0 `.tabbar` gölgesi
    /// koyuda `.45`, açıkta `.12`). Beyaz zeminde tam siyah gölge kirli gri leke bırakıyordu (`golge_rol_guard`).
    static func rdlGolge(_ alfa: Double) -> Color {
        TemaYonetici.ortak.etkinTema == .pro
            ? Color.colorBlack.opacity(alfa)
            : Color.colorBlack.opacity(alfa * TemaYonetici.palet.golgeOrani)
    }
    /// ÖRTÜ PANELİ — X127-4: `rdlOrtu`nun ÜSTÜNDE duran opak panel (ⓘ sayfası, ☰ çekmece, yeni kabuk kartı). Açık temalarda
    /// palet `kart` (M0 `.sheet .pane` / `.drawer .pane` = `--panel` #F4F4F5): beyaz örtü üstünde beyaz panel kenarsız
    /// kalıyordu. Pro ve koyu temalar `rdlZemin` — bugünkü değer (saydam kart malzemesi perdeyi okutmaz, bkz. SKYeniKabukKarti).
    static var rdlOrtuPaneli: Color {
        TemaYonetici.ortak.etkinTema.acik ? Color(hex: TemaYonetici.palet.kart) : rdlZemin
    }
    /// KAZIMA — X127-5 (`X95-SIYAH-ROL-NOTU`, dilim 5/5): oyma yazının alt-ofset katmanı ve TEMALI glifin halesi (yıldız, ✓).
    /// Pro: varlık kataloğunun `colorBlack`'i, α çağrıdan — bugünkü piksel (`kartZemini` emsali). Öteki temalar palet `kazima`
    /// α'lı: koyularda 000000 (bugünkü), Simple/Focus'ta FFFFFF (koyu yazının altında ışık; karede sınandı, X127-5-kare).
    /// ⚠ SABİT açık ya da kimlik renkli yazının okunurluk KONTURU bu rol değildir (LFA kombo · LFA rakamı): orada açıkta beyaz
    /// da saydam da yazıyı okunmaz bırakır, siyah kalır — perde sahneleri de öyle (`kazima_rol_guard`).
    static func rdlKazima(_ alfa: Double) -> Color {
        TemaYonetici.ortak.etkinTema == .pro
            ? Color.colorBlack.opacity(alfa)
            : Color(hex: TemaYonetici.palet.kazima).opacity(alfa)
    }
    /// KİMLİK DOLGUSUNUN MÜREKKEBİ — `brandGold` ve doktrin aksanları
    /// (`IdentitySet.accent`: bushido/tempest/tetsu) üstündeki yazı. Değer
    /// bugünkü `inkOnAccent` ile aynı (#020E14) — Pro'da piksel oynamaz —
    /// ama KÖR: tema değişince altın değişmez, mürekkebi de değişmez.
    static let inkOnGold = Color(hex: "020E14")
    /// ALTIN METİN (M1-E E1-7): `brandGold` YAZI ya da GLİF olarak — dolgu
    /// değil. Ölçüldü: Simple'da açık kart üstünde altın başlık **3,73:1**
    /// (`karne/m1e/kontrast.tsv`, PurchaseScreen). Altın DOLGU kimliktir ve
    /// temaya bağlanmaz (mürekkebi `inkOnGold`); altın YAZI ise bir metin
    /// rolüdür ve zeminini okumak zorundadır. Koyu temalarda bugünkü
    /// `brandGold` (Pro piksel 0); açık temalarda M0'ın amber kuralı
    /// (`ch-sk-m0.html` simple/focus `--amber: #4a4a4a` — renkli vurgu koyu
    /// griye iner, gövde metninden bir kademe ayrı kalır) = `palet.amber`.
    /// KARAR dayanağı (KARAR 16): SM › Full Web Design Project Walkthrough
    /// (2026)/02-ALTYAZI.md:483 "Design — a lot of it's about CONSISTENCY".
    static var rdlAltinMetin: Color {
        TemaYonetici.ortak.etkinTema.acik ? Color(hex: TemaYonetici.palet.amber) : brandGold
    }
    //
    // `brandAmberBright` — 15 çağrı; brandAmber'ın gradyanlardaki PARLAK EŞİ
    // (CaravanSection gold gradyanı, StreakBadge t2 — kodun kendi yorumu
    // "bright amber" diyordu). Tek başına değil, hep amber'la çift kullanılır.
    static let brandAmberBright = Color(hex: "FBBF24")
    static let brandAmberBrightHex = "FBBF24"  // 13.2: veri güdümlü dizeler için kanon hex
    //
    // RDL DALGA-3 — `textBright`: koyu zeminde okunan yumuşak-beyaz metin.
    // SAHİPSİZDİ: aynı sabit ALTI ayrı dosyada `private static let
    // textBright` olarak yeniden tanımlanmış, üstüne 9 yerde ham hex
    // kopyalanmıştı (toplam 15 kaçak). Kodun kendi yorumu adını zaten
    // koymuştu: "phase text — soft white". Tek kaynak burasıdır.
    static let textBright = Color(hex: "E5E7EB")
    //
    // RDL DALGA-3 — DURUM ailesi: bir SİSTEMİN iyi/kötü olduğunu söyleyen
    // iki renk. Marka renkleri DEĞİL, ticaret renkleri de değil.
    // `statusAlarm` ile `brandRed` (EF4444) ayrı işlerdir: brandRed
    // "short/zarar" demek — bir OYUN olayı; statusAlarm "bir şey çalışmıyor"
    // demek. Aynı yüzeyde ikisi birden görünebilir, karışmamaları gerekir.
    static let statusOk    = Color(hex: "34D399")  // akıcı · açık · sağlıklı
    static let statusAlarm = Color(hex: "F87171")  // bütçe aşımı · hata yüzeyi

    // Tier (item rarity ladder)
    //
    // ⚠ TUZAK — bu üç token `ItemTier.nameColor` DEĞİLDİR ve onunla
    // birleştirilmeye ÇALIŞILMAMALIDIR. İki ayrı eksen var (ölçüldü 2026-08-16):
    //   · `ItemTier.nameColor`        → eşya ADININ yazı rengi
    //     (paragon 60A5FA · ancient FB923C · primalAncient F87171)
    //   · aşağıdaki `tier*` tokenları  → ÇERÇEVE/aksan rengi
    //     (`tierAncient` tek başına 36 çağrı — canlı görsel kimlik)
    // Değerler kasıtlı olarak farklı; "aynı tier, farklı hex" bir kaçak değil,
    // iki farklı işin iki farklı rengidir.
    static let tierParagon = Color(hex: "3B82F6")
    static let tierParagonHex = "3B82F6"  // 13.2: veri güdümlü dizeler için kanon hex
    static let tierAncient = Color(hex: "F97316")
    static let tierAncientHex = "F97316"  // 13.2: veri güdümlü dizeler için kanon hex
    // MÜHÜR 2026-08-16 — `tierPrimal` çağrısı SIFIR ve değeri gerçek primal
    // tier'le (F87171) uyuşmuyor. Silinmiyor ([[feedback-transform-dont-delete]]):
    // primal çerçevesi gerekirse doğru kaynak `ItemTier.primalAncient` ailesidir,
    // bu satır değil. Yeni çağrı eklenmeden önce bu not okunur.
    static let tierPrimal  = Color(hex: "EF4444")  // brandRed ile aynı

    // Crypto coin (per-coin tint)
    // ═══ KİMLİK DOKTRİNİ AKSANLARI (2026-09-13, G-serisi) ═════════════════
    // BUSHIDO · TEMPEST · TETSU — `IdentitySet.accent`ın üç rengi. Kanona
    // ALINDILAR, değiştirilmediler: bunlar bir sürüklenme değil, kasıtlı ve
    // anlamı olan bir aileydi (kazanılan kimliğin rengi). `kare_uyumu_guard`
    // onları "kanon dışı" sayıyordu ÇÜNKÜ kanonda yoktu — kusur tabloda
    // değil, tablonun EKSİKLİĞİNDEYDİ.
    //
    // ⚠ VE AYNI ÜÇ DEĞER `SetCompletionHost`ta İKİ KEZ ELLE TUTULUYORDU
    //   (`accent` + `accentHex`); dosyanın kendi yorumu bunu itiraf ediyordu:
    //   *"accent Color'ı ile senkron tutulmalı"*. Senkronu yorum değil TİP
    //   tutar: ikisi de artık bu sabitlerden okur.
    // ⚠ Değerler burada DEĞİL `KimlikRenkleri`de durur: `MantraVault` ve
    //   `RecordsLedger` bu dizileri kullanıyor ve ikisi de BİLEREK
    //   `Foundation`-only (saf veri katmanı). Tek bir dize uğruna oraya
    //   SwiftUI sokmak, kusuru düzeltirken mimariyi bozmak olurdu.
    static let setBushidoHex = KimlikRenkleri.bushido
    static let setTempestHex = KimlikRenkleri.tempest
    static let setTetsuHex   = KimlikRenkleri.tetsu
    static let setBushido = Color(hex: setBushidoHex)
    static let setTempest = Color(hex: setTempestHex)
    static let setTetsu   = Color(hex: setTetsuHex)

    static let coinBTC = Color(hex: "F7931A")
    static let coinBTCHex = "F7931A"  // 13.2: veri güdümlü dizeler için kanon hex
    static let coinETH = Color(hex: "627EEA")
    static let coinETHHex = "627EEA"  // 13.2: veri güdümlü dizeler için kanon hex
    static let coinSOL = Color(hex: "9945FF")
    static let coinSOLHex = "9945FF"  // 13.2: veri güdümlü dizeler için kanon hex

    // MARK: - Maximinimalist opacity helpers
    //
    // En sık tekrarlanan opacity pattern'leri token'a indirir. Audit'e göre
    // top 5 opacity: 0.4 (179), 0.6 (146), 0.2 (98), 0.5 (92), 0.3 (83).
    //
    // Kullanım: `Color.brandCyan.accentFill()` → opacity 0.10
    //          `Color.brandCyan.accentBorder()` → opacity 0.18
    //          `Color.brandCyan.glowShadow()` → opacity 0.40
    //          `Color.brandCyan.dimmed()` → opacity 0.60

    /// Subtle background fill (highlight, badge bg). 0.10 opacity.
    func accentFill() -> Color { opacity(0.10) }

    /// Hairline stroke / accent border. 0.18 opacity.
    func accentBorder() -> Color { opacity(0.18) }

    /// Shadow / glow halo radius. 0.40 opacity.
    func glowShadow() -> Color { opacity(0.40) }

    /// Secondary text / muted state. 0.60 opacity.
    func dimmed() -> Color { opacity(0.60) }

    /// Very subtle decorative overlay. 0.04 opacity.
    func ghost() -> Color { opacity(0.04) }
}

// MARK: - KART ZEMİNİ — oyunun kart malzemesi (2026-09-15 · indeks:21.208)
//
// 🔴 OYUNUN 141 AYRI KART MALZEMESİ VARDI. Ölçüldü (yorum değil, tarama):
//    679 kap çizimi · 141 ayrı dolgu · 175 kap çizen yüzey dosyası.
//    Kanonik kabuk (`cardStyle`) bunların YALNIZ 15'inde kullanılıyordu (%9).
//
// ⚠ VE KANON, AZINLIK OLDUĞU İÇİN YABANCI GÖRÜNÜYORDU. Reader FOOTING
//   kartını işaret etti — *"gri background ... bizim tasarımdan kopuk"* —
//   ama FOOTING kanonu KULLANAN 15 yüzeyden biriydi. Yabancı görünen şey
//   yamanın kendisi değil, KANONUN VARSAYILANIYDI:
//
//        cardStyle varsayılanı   .colorSurfaceDark          OPAK gri   14 kullanım
//        oyunun fiilî kartı      .colorBlack.opacity(0.2)   ŞEFFAF     28 kullanım
//
//   Yani Sefer · Hunt · DayLedger · KeyNetwork · Footing — eklediğimiz her
//   YENİ yüzey o gri kabı miras aldı ve hepsi birden oyundan koptu.
//
// ⇒ BİR KANONU KİMSE BENİMSEMİYORSA, KANON YANLIŞTIR — görmezden
//   gelinmiyordur. Malzeme çoğunluğun seçtiği şeye çekildi ve ADLANDIRILDI:
//   artık bir tercih değil bir TOKEN. Opak zemin gerektiğinde (ör. üstte
//   duran coachmark perdesi) `fill:` AÇIKÇA verilir — istisna görünür kalır.
extension Color {
    /// Oyunun kart zemini. Koyu zeminin üstünde YÜZER, onu boyamaz.
    ///
    /// M1-B1: TEMA ROLÜ — `kart`. Pro teması bugünkü değerdir (siyah α0,2),
    /// yani bu satırın bugünkü çıktısı DEĞİŞMEDİ; açık temalarda opak panel
    /// olur (Simple #F4F4F5), çünkü beyaz zemin üstünde "siyah α0,2" bir
    /// kart değil bir leke olurdu.
    static var kartZemini: Color {
        // ⚠ PRO, BUGÜNKÜ DEĞERİ DEĞİL BUGÜNKÜ KAYNAĞI OKUR — asset
        //   kataloğunun kendisini. Değer ikisinde de aynı (#000000 α0,2);
        //   ayrı tutulmasının sebebi "Pro = bugünkü görünümün KENDİSİ"
        //   kuralını yol düzeyinde de doğru kılmak.
        //
        //   ⚠ DÜRÜSTLÜK NOTU: bu dal önce bir HİPOTEZ için kondu (asset
        //   rengi dinamik `UIColor`dur, bileşikte 1/255 yuvarlama üretebilir
        //   diye) ve hipotez ÖLÇÜMLE ÇÜRÜDÜ: dal konmadan önce görülen 31
        //   piksellik Δ=1 farkı dal konduktan sonra da aynen duruyordu, ve
        //   AYNI BUILD iki kez koşturulduğunda da çıkıyordu (2026-09-21,
        //   `reports/M1-B1-token-katmani.md` §4). Yani o 31 piksel koşum
        //   gürültüsüydü, renk yolu değil. Dal yine de kaldı — çürüyen şey
        //   gerekçenin biri, dalın kendisi değil.
        TemaYonetici.ortak.etkinTema == .pro
            ? Color.colorBlack.opacity(0.2)
            : Color(hex: TemaYonetici.palet.kart).opacity(TemaYonetici.palet.kartOpaklik)
    }

    // ═════════════════════════════════════════════════════════════════════════
    // METİN KADEMESİ — adı olmayan bir karar 250 kez elle yazılmıştı (21.255)
    //
    // ÖLÇÜM (2026-09-15): 485 metin yüzeyinin 310'u kendi WCAG eşiğini
    // geçemiyordu. Üçe ayrıldı: 250 TAŞIYICI · 11 kasten sönük kilitli durum ·
    // 49 ikon. Sonra DESEN soruldu ve asıl bulgu oradaydı:
    //     250'nin 245'i (%98) BEYAZ ailesinden
    //     234'ü (%94) yalnız DÖRT α değerinde: 0.4 (120) · 0.45 (68) ·
    //     0.35 (31) · 0.3 (15)
    // ⇒ Oyunda ADI OLMAYAN bir "ikincil metin" kademesi vardı, değeri ≈0.4.
    //   Kimse onu SEÇMEDİ; 250 kez elle yazıldığı için VARDI. Adı olmayan
    //   karar denetlenemez, tartışılamaz, tek yerden değiştirilemez.
    //
    // 🔴 OKUNURLUK İLE HİYERARŞİ ÇELİŞMİYOR — ölçüldü:
    //   kart zemini #080E20 üstünde beyaz metin
    //     α=1.00 → 19.20      α=0.62 →  7.62      α=0.50 →  5.30
    //     α=0.45 →  4.48 ✗    α=0.40 →  3.78 ✗    (WCAG normal metin 4.5 ister)
    //   Birincil ↔ ikincil oranı 19.20/7.62 = **2.52×** — kademe GÖZLE okunur.
    //   Yani 0.4, hiyerarşi için gerekli değildi; yalnızca tabanın altındaydı.
    //
    // ⚠ 0.5'İN ALTI BİR METİN KADEMESİ DEĞİLDİR. Orası doku/süstür ve
    //   taşıyıcı olarak kullanılırsa kararı AYRICA yazılır (filigranın
    //   α=0.08 kararı gibi — 21.237).
    // ═════════════════════════════════════════════════════════════════════════

    /// ① Olgunun kendisi. Sayı, ad, karar. Kırpılmaz, soldurulmaz.
    /// M1-B1: TEMA ROLÜ — `metin` (Pro: #FFFFFF = `colorTextDark`).
    static var metinBirincil: Color { rdlMetin }

    /// ② Olguyu taşıyan bağlam: birim, etiket, alt satır.
    /// Birincilin 2.52× altında — kademe görünür; 7.62:1 — okunur.
    static var metinIkincil: Color { rdlMetin.opacity(0.62) }

    /// ③ En sessiz OKUNUR kademe: dipnot, zaman damgası, yasal fısıltı.
    /// 5.30:1 — WCAG normal metin eşiğini hâlâ geçer.
    ///
    /// ⚠ Yukarıdaki kontrast oranları KOYU temalar için ölçüldü (#080E20
    ///   kart zemini). Açık temalarda (Simple · Focus) yeniden ölçülmeleri
    ///   gerekir; o ölçüm M1-E'de, ekranlar göçerken yapılır — bugün
    ///   iddia edilmiyor.
    static var metinUcuncul: Color { rdlMetin.opacity(0.5) }
}

// MARK: - Maximinimalist card / surface modifiers
//
// Audit (2026-05-10) ile mevcut 15+ tekrarlı pattern saptandı:
//   RoundedRectangle(cornerRadius: N).fill(surface)
//     .overlay(RoundedRectangle(cornerRadius: N).stroke(accent.opacity(0.18)))
//
// `cardStyle` modifier bu kalıbı tek satıra indirger. Aynı dilden tüm card'lar
// nefes alır — accent rengi, corner radius, fill ayarlanabilir; default'lar
// Maximinimalist palette ile.

extension View {
    /// Standart Maximinimalist card kabuğu — RoundedRectangle background +
    /// hairline accent border (accentBorder = 0.18 opacity).
    /// Default fill: `kartZemini` — OYUNUN kart malzemesi (ölçümle seçildi,
/// zevkle değil: 28 kullanım vs 14). Opak zemin isteyen AÇIKÇA verir.
    /// Default cornerRadius: 12 (audit'te en sık kullanılan).
    func cardStyle(
        cornerRadius: CGFloat = RDLOlcu.kartKosesi,
        accent: Color = .brandCyan,
        fill: Color = .kartZemini
    ) -> some View {
        self.background(
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(fill)
                // 🔴 HER KAP DÜZ BİR DİKDÖRTGENDİ (2026-09-15 · indeks:21.211)
                //
                // Reader: *"VIP sayfasındaki her hangi ne içerikse İNŞAAT
                // OLARAK GEOMETRİK İNŞA EDİLMİŞ ANATOMİK NİZAM VAR"* —
                // yani mesele sayfanın ekseni değil, HER ÖĞENİN KENDİ
                // İNŞASI. VIP'in basamak ikonlarında kenar payı, bizote,
                // köşe taşı var: her biri bir NESNE. Ekipmanda ise her şey
                // aynı farksız yuvarlak dikdörtgendi — dolgu + saç teli.
                //
                // ⚠ VE OYUNUN KENDİ "DÖVÜLMÜŞ" DİLİ ZATEN VARDI, ölçüldü:
                //   `TierFrameView`in metal bizotesi — üstten ışık, alttan
                //   gölge — depoda YALNIZ 2 yerde kullanılıyordu, ikisi de
                //   eşya çerçevesinde. O dosyanın kendi yorumu şunu yazıyor:
                //   *"dövülmüş metal bevel ... METALİN KENDİSİ HER TIER'DA
                //   VARDIR."* Dil vardı, yüzeylere hiç uygulanmamıştı.
                //
                // ⇒ Bizote artık KANONİK KABUĞUN parçası: her kart dövülmüş
                //   bir kenarla doğar. Yeni görsel dil icat edilmedi; var
                //   olan dil yüzeylere taşındı.
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    .white.opacity(0.14),
                                    .clear,
                                    Color.rdlGolge(0.35),
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 1
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .stroke(accent.accentBorder(), lineWidth: 0.5)
                )
        )
    }

    /// Hairline horizontal divider — accent border opacity (0.18).
    /// Tüm app'te 0.5pt ince çizgi tutarlı; Color.swift token'ı tek dil.
    func hairlineDivider(accent: Color = .colorTextDark) -> some View {
        overlay(alignment: .bottom) {
            Rectangle()
                .fill(accent.accentBorder())
                .frame(height: 0.5)
        }
    }
}


// MARK: - Abonelik tier renkleri (RDL token, 2026-07-17)
// Kasıtlı marka renkleri — PurchaseScreen kartlarından token'a çıkarıldı
// (görsel fark yok; tek kaynak hijyeni).
extension Color {
    // ═══ 🔴 TEK KAYNAK GERÇEKTEN TEK OLDU (2026-08-17) ════════════════════
    // Yukarıdaki blok "tek kaynak hijyeni" diyordu ama ÜÇÜNCÜ bir değer
    // gözden kaçmıştı: `PurchaseScreen.SubscriptionProductID.ascension` her
    // kademe için AYRI bir accentHex taşıyor — ve **Pro'da ÇELİŞİYORDU**:
    //     token `tierPro` = FF8C00 (turuncu)  ·  ascension.pro = A78BFA (mor)
    //
    // Ve ikisi AYNI EKRANDA kullanılıyordu: `PurchaseScreen` Pro kartında
    // `rank`ı ascension'dan, `tierColor`/`accent`i token'dan okuyor. Yani
    // oyuncu browse'da TURUNCU görüyor, satın alınca taç töreni
    // (`PackRevealHost:147` → `ascension.accentHex`) MOR açıyordu — oysa
    // ascension'ın kendi sözü birebir: *"browse tarafı satın alınca DÜŞECEK
    // TACI önizler"*. Söz YALNIZ Pro'da kırıktı (Premium/Ultimate eşleşiyor).
    //
    // HÜKÜM: kazanan `ascension`ın MOR'u. Üç gerekçe: (1) taç töreninin
    // fiilen gösterdiği renk odur — oyuncunun ALDIĞI şey; (2) tasarlanmış
    // merdiven tutarlı (teal → mavi → mor → kırmızı), turuncu o dizide bir
    // sıçrama; (3) turuncu `tierAncient` (F97316) ile ÇAKIŞIYOR — "tier"
    // adının iki ayrı ailesi (abonelik / item) aynı renge düşmemeli.
    //
    // VE SAPMA YAPISAL OLARAK KAPANDI: palet artık BURADA (doğru katman) ve
    // `ascension` bu sabitleri OKUR, kendi literalini taşımaz. İki yerde iki
    // değer yazma imkânı kalktı.
    /// C-17 — toast payload'ı hex STRING taşıdığı için tek-kaynak sabit:
    /// AppDelegate bu değeri kullanır; renk ile string ayrışamaz. Aynı
    /// gerekçe dördüne de uygulandı: taç töreni payload'ı hex taşıyor.
    static var tierBasicHex: String { brandCyanHex }  // = brandCyan; tier "basic" rengi markanın kendisidir
    static let tierPremiumHex = "00BFFF"
    static let tierProHex = "A78BFA"
    static let tierUltimateHex = "FF0033"

    static var tierBasic: Color { Color(hex: tierBasicHex) }
    static let tierPremium = Color(hex: tierPremiumHex)
    static let tierPro = Color(hex: tierProHex)
    static let tierUltimate = Color(hex: tierUltimateHex)
}


// MARK: - TEMA ROLLERİ (M1-B1, 2026-09-21)
//
// On dört rol; kaynakları ve ölçümleri `SKTema.swift` başlığında. Bu blok
// paletin DİZE değerlerini `Color`a çeviren TEK yerdir — `rdl_token_guard`ın
// kanonu bu dosya olduğu için çevirme başka yerde yapılamaz.
//
// ⚠ TEMA ROLÜ OLMAYAN RENKLER BİLEREK SABİT KALDI: coin renkleri (BTC/ETH/
//   SOL — piyasanın kendi kimliği), eşya kademesi (`tier*`, `ItemTier`),
//   kimlik aksanları (bushido/tempest/tetsu), `statusOk`/`statusAlarm`
//   (bir SİSTEMİN durumu; tema değişince "hata" rengi kaybolmamalı) ve
//   sıcaklık jetonları (`pulse*`). Bunlar tema değil KİMLİK taşır; temaya
//   bağlanmaları rolleri yok ederdi.
extension Color {
    /// Ekranın zemini.
    static var rdlZemin: Color {
        TemaYonetici.ortak.etkinTema == .pro ? .colorBackgroundDark
                                        : Color(hex: TemaYonetici.palet.zemin)
    }
    /// Kart/panel malzemesi (bkz. `kartZemini` — aynı rol).
    static var rdlKart: Color { kartZemini }
    /// Girdi (input) zemini.
    static var rdlGirdi: Color {
        TemaYonetici.ortak.etkinTema == .pro ? .colorSurfaceDark
                                        : Color(hex: TemaYonetici.palet.girdi)
    }
    /// Saç teli çizgi. Pro'da vurgu α0,18 = bugünkü `accentBorder()`.
    static var rdlCizgi: Color {
        Color(hex: TemaYonetici.palet.cizgi).opacity(TemaYonetici.palet.cizgiOpaklik)
    }

    // ⚠ YUKARIDAKİ BEŞ ROLDE "PRO → ASSET" DALI NEDEN VAR (ve nerede yok):
    //   Pro'nun bugünkü kaynağı bir ASSET olan roller o asset'i okur
    //   (`kartZemini` · `rdlZemin` · `rdlGirdi` · `rdlMetin` · `rdlVeri`);
    //   bugünkü kaynağı zaten bir `Color(hex:)` kanonu olan roller
    //   (`brandCyan`, `brandRed`, `brandAmber`…) paletten okur, çünkü orada
    //   yol da değer de aynıdır.
    /// Birincil metin.
    static var rdlMetin: Color {
        TemaYonetici.ortak.etkinTema == .pro ? .colorTextDark
                                        : Color(hex: TemaYonetici.palet.metin)
    }
    /// RAY MÜREKKEBİ (seçili hap yazısı + pasif yazının ucu) — #514 (ölçüldü: SK › Train › Dōjō sim kareleri, `X514TemaKontrastKare`): LFA rayında seçili hapın
    /// (DOKUN) yazısı ve ikonu, hapın kendi seçim göstergesinin (`brandCyan` = palet `vurgu` %30 + cam) ÜSTÜNDEDİR. Rol
    /// `rdlMetin` iken V'de metin = vurgu = #FFB000: yazı kendi renginin camında, alt yazı 3,02:1 · ad 3,82:1; Default
    /// (#DBE7EE metin, #2DD4A8 gösterge) alt yazı 4,02:1. M0 `.lfab` seçili hap `color:#fff` (`ch-sk-m0.html`, TAP
    /// `background:rgba(var(--glow),.35)` + `color:#fff`) — mürekkep temanın metni DEĞİL, beyazdır. Koyu temalarda
    /// #FFFFFF (V 5,03 · Default 4,88 · model = kare ±0,05); Pro `rdlMetin` (= `colorTextDark` #FFFFFF, bugünkü piksel);
    /// açık temalar (Simple · Focus) `rdlMetin` — açık camın üstünde beyaz 1:1'di (#457 Y5), koyu metin 4,95:1.
    /// Aynı rol PASİF hap yazısının karıştığı uçtur (`LFAPlayView.lfaDugmeYazisi`, %45): V pasif ONE 4,41 → 5,97.
    static var rdlRayMurekkebi: Color {
        let t = TemaYonetici.ortak.etkinTema
        return t == .pro || t.acik ? rdlMetin : Color(hex: "FFFFFF")
    }
    /// Soluk metin (= `brandMuted`).
    static var rdlSoluk: Color { brandMuted }
    /// Vurgu: düğme, aktif çip, LIVE (= `brandCyan`).
    static var rdlVurgu: Color { brandCyan }
    /// ⓘ dairesinin rengi — plan §0.3 rol tablosu: *"vurgu renginde 10 px ·
    /// %40 opaklık"*. α BURADA ADLANDIRILIR, çağrı yerinde değil:
    /// `metin_kademesi_guard` taşıyıcı metne uygulanan ADSIZ düşük α'yı
    /// sayar ve haklıdır — çağrı yerine serpilmiş bir `.opacity(0.4)` bir
    /// karar değil bir alışkanlıktır. Rolün alfası rolün parçasıdır.
    /// ⚠ h.44 AÇIK (§0.4): ⓘ görünür mü, uzun basış mı. Görünür hâlin
    ///   opaklığı budur; karar uzun basışa dönerse bu rol boşa düşer, ve
    ///   o gün tek satır değişir.
    static var rdlBilgi: Color { brandCyan.opacity(0.40) }
    /// ⓘ dairesinin çerçevesi: §0.3 *"soluk çerçeve · %40 opaklık"*. Önceki
    /// hâl çerçeveyi de vurgu renginde çiziyordu (denetim #8). %40 bütün
    /// düğmenindir; iki parça ayrı renkte olduğu için alfa her birinin kendi
    /// adlı rolünde (adsız `.opacity` taşıyıcıya serpilmez).
    static var rdlBilgiCerceve: Color { rdlSoluk.opacity(0.40) }
    /// Kazanç, yukarı mum (= `brandGreen`).
    static var rdlKazanc: Color { brandGreen }
    /// SK long/yukarı, veri değerleri. Pro'da `lfa-second-blue` (#53EAFD).
    static var rdlVeri: Color {
        TemaYonetici.ortak.etkinTema == .pro ? .lfaSecondBlue
                                        : Color(hex: TemaYonetici.palet.veri)
    }
    /// Zarar, aşağı mum, SHORT, SL (= `brandRed`).
    static var rdlZarar: Color { brandRed }
    /// Altın, uyarı, TP (= `brandAmber`).
    static var rdlAmber: Color { brandAmber }
    /// Forge, kor. Pro'da `tierAncient` (#F97316).
    static var rdlKor: Color { Color(hex: TemaYonetici.palet.kor) }
    /// Kimlik, lavanta (= `brandPurple`).
    static var rdlMenekse: Color { brandPurple }
    /// Vurgu zemininin ÜSTÜNDEKİ mürekkep (= `inkOnAccent`).
    static var rdlVurguUstu: Color { inkOnAccent }
    /// Tuşun altındaki katı gölge (plan §0.3 "Tuş gölgesi tema değişkeni").
    /// M0 `--keyshadow`: koyu temalarda kart %55 + siyah (`color-mix`),
    /// Simple/Focus #C9C9CC, V #2A1F0C (prototipin sabit kahverengisi),
    /// Ledger #000. İlk kullanıcı: uyanışın strike tuşları (M1-C4).
    static var rdlTusGolgesi: Color {
        switch TemaYonetici.ortak.etkinTema {
        case .simple, .focus: return Color(hex: "C9C9CC")
        case .v: return Color(hex: "2A1F0C")
        case .ledger: return Color(hex: "000000")
        default:
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            UIColor(Color(hex: TemaYonetici.palet.kart)).getRed(&r, green: &g, blue: &b, alpha: &a)
            return Color(red: r * 0.55, green: g * 0.55, blue: b * 0.55)
        }
    }
    /// DERİNLİK (h.49 · M1-E D4): zeminden bir kademe içerdeki yüzey — oda
    /// zemini, sahne perdesi, hero arka planı. Formül `TemaYonetici.derinlik`
    /// (zemin↔metin %6, açılışta bir kez). Pro dalı BUGÜNKÜ kaynağı okur:
    /// `colorTabBar` #031822 — DoctrineAtmosphere'in kuşanmasız dalı,
    /// ThresholdBackdrop'un tabanı ve FocusChamber'ın nötr odası bugün bu
    /// asset'i boyuyor (83 satır). Yani Classic'te ve SK Pro'da piksel oynamaz.
    static var rdlDerinlik: Color {
        TemaYonetici.ortak.etkinTema == .pro ? .colorTabBar
                                        : Color(hex: TemaYonetici.derinlik)
    }
    /// Cam chrome'un tüle rengi: zemin α0,62 — M0 `.chrome` kuralı
    /// `color-mix(in srgb, var(--bg) 62%, transparent)` + bulanıklık. Malzeme
    /// (`.ultraThinMaterial`) bulanıklığı verir, bu rol zeminin kimliğini.
    /// Plan §0.3 "Üst chrome" (hüküm 37).
    static var rdlCam: Color { rdlZemin.opacity(0.62) }

    // ── M1-B5 · İKİ ROL DAHA, VE İKİSİNİN DE SEBEBİ BİR ÖLÇÜM ────────────
    //
    // Activity yüzeyi ölçüldüğünde (22 dosya) iki renk, TEMA ROLÜ TAŞIDIĞI
    // HÂLDE temaya sağır çıktı: `colorTextMutedDark2` (25 çağrı) ve
    // `textBright` (6). İkisi de "metin" ailesinden — biri soluğun ikinci
    // kademesi, öteki beyazın bir tık altı.
    //
    // ⚠ DOĞRUDAN `rdlSoluk`/`rdlMetin`E BAĞLANAMAZLARDI, ÇÜNKÜ DEĞER TUTMUYOR:
    //   `colorTextMutedDark2` = 8E8E8E · Pro paletinin `soluk`u = 94A3B8.
    //   `textBright` = E5E7EB · Pro paletinin `metin`i = FFFFFF.
    //   Bağlamak Classic'in bugünkü görünümünü kaydırırdı ve §0.3 Classic
    //   kararı *"bugünkü renkler"* diyor. B1'in kuralı da aynı yerde duruyor:
    //   **yaklaşık eşleme yapılmaz.**
    //
    // ⇒ Yukarıdaki beş rolün deseni uygulandı: Pro dalı BUGÜNKÜ kaynağı okur
    //   (değer baytı baytına korunur), öteki sekiz tema paletten okur. Yeni
    //   palet alanı doğmadı — mevcut `soluk`/`metin` alanları okunuyor.
    /// Soluğun ikinci kademesi (alt satır, ikincil etiket). Pro'da 8E8E8E.
    static var rdlSolukIkincil: Color {
        TemaYonetici.ortak.etkinTema == .pro ? .colorTextMutedDark2
                                        : Color(hex: TemaYonetici.palet.soluk)
    }
    /// Metnin yumuşak kademesi (gövde, uzun satır). Pro'da E5E7EB.
    static var rdlMetinYumusak: Color {
        TemaYonetici.ortak.etkinTema == .pro ? textBright
                                        : Color(hex: TemaYonetici.palet.metin)
    }

    // ═══ T1 · CH TONLU DÖRT ROL (X95 T1, 2026-11-10) ═════════════════════
    // `View/Main`teki CH ekranları kazancı, kaybı, uyarıyı ve açık soluğu
    // asset kataloğundan okuyordu: `colorPrimary1` 32D77E · `colorError`
    // FF3B30 · `colorPrimary2` F7A600 · `colorTextMutedDark` BEBEBE. Pro
    // paletinin karşılıkları (10B981 · EF4444 · F59E0B · 94A3B8) değer
    // tutmuyor; yaklaşık eşleme yapılmaz (yukarıdaki kural). Desen aynı:
    // Pro dalı bugünkü asset'i okur (bayt bayt), öteki temalar paletten.
    /// Kazanç, CH tonu (PnL artı, onay). Pro'da 32D77E.
    static var rdlKazancCH: Color {
        TemaYonetici.ortak.etkinTema == .pro ? .colorPrimary1
                                        : Color(hex: TemaYonetici.palet.kazanc)
    }
    /// Kayıp ve hata, CH tonu (PnL eksi, hata satırı). Pro'da FF3B30.
    static var rdlZararCH: Color {
        TemaYonetici.ortak.etkinTema == .pro ? .colorError
                                        : Color(hex: TemaYonetici.palet.zarar)
    }
    /// Uyarı ve ikinci vurgu, CH tonu (amber). Pro'da F7A600.
    static var rdlAmberCH: Color {
        TemaYonetici.ortak.etkinTema == .pro ? .colorPrimary2
                                        : Color(hex: TemaYonetici.palet.amber)
    }
    /// Soluğun açık kademesi (CH ikincil etiket). Pro'da BEBEBE.
    static var rdlSolukAcik: Color {
        TemaYonetici.ortak.etkinTema == .pro ? .colorTextMutedDark
                                        : Color(hex: TemaYonetici.palet.soluk)
    }
    /// Saç teli, CH tonu (`colorBorder` 2C2C2C, T4 başlık çizgisi). Pro'da
    /// bugünkü asset; öteki temalarda `rdlCizgi` (palet çizgisi + opaklığı).
    static var rdlCizgiCH: Color {
        TemaYonetici.ortak.etkinTema == .pro ? .colorBorder : rdlCizgi
    }
    /// Vurgu dolgusunun mürekkebi, CH tonu (X95 T3): giriş CTA'larında
    /// `rdlVurgu` zeminin üstündeki yazı (`brandTunes950` 002420). Pro'da
    /// bugünkü asset; öteki temalarda `inkOnAccent` (Simple/Focus'ta vurgu
    /// 111111, 002420 yazı orada okunmazdı — çift birlikte göçer).
    static var rdlVurguUstuCH: Color {
        TemaYonetici.ortak.etkinTema == .pro ? .brandTunes950 : inkOnAccent
    }
    /// PERDE ÜSTÜ (X131): sabit siyah perdenin (Reader yükleme perdesi + Matrix
    /// yağmuru) üstündeki yazı ve vurgu. Perde her temada siyah kalır (X127
    /// kuralı) → üstündeki yazı da temaya bağlanmaz: her temada Pro'nun bugünkü
    /// değeri (`colorTextDark` FFFFFF · `brand` 2DD4A8). Önce `rdlMetin` /
    /// `brandCyan` okuyordu; Simple/Focus'ta 111111 siyah üstünde 1,1:1'di.
    static var rdlPerdeMetni: Color { .colorTextDark }
    static var rdlPerdeVurgu: Color { .brand }
}


// MARK: - M1-B1 İKİNCİ YARI — ADI OLMAYAN 81 RENK (2026-09-22)
//
// ═══ NE ÖLÇÜLDÜ ══════════════════════════════════════════════════════════
// `rdl_token_guard` 2026-09-22'de şunu bastı: 210 `Color(hex:` / 767 dosya —
// 46 kanon · **98 kanon dışı ham literal** · 0 karma · 66 veri güdümlü.
// 98'in 17'si ikinci-derece token tablolarında (DoctrineAtmosphere ·
// ItemTier · StarfieldBackdrop), 6'sı `SideMenuView`da (M1-B4'e kadar
// DOKUNULMAZ: B2'nin tek ölçülebilir garantisi o dosyanın sıfır satır
// diff'i). Kalan 81, adı olmayan renklerdi.
//
// ═══ NİYE "AD VERMEK", "TOKEN'A BAĞLAMAK" DEĞİL ══════════════════════════
// 81 literalin 65 ayrı değerinin HİÇBİRİ kanondaki bir token'ın değerine
// eşit değildi. Yani bu bir "hex'i token adıyla değiştir" süpürmesi olamazdı:
// `787D8F`yi `brandMuted`e (94A3B8) bağlamak rengi DEĞİŞTİRİRDİ. Süpürmenin
// tek dürüst biçimi, değeri BİREBİR koruyup hex'in EVİNİ taşımaktı — emsal
// bu dosyanın kendi tarihi: DALGA-1, DALGA-3 ve K60/K67 aynen böyle yapıldı
// (*"Değerler birebir korundu; değişen tek şey artık TEK kaynaktan
// konuşmaları"*).
//
// ⚠ BURADAKİ HİÇBİR TOKEN TEMAYA BAĞLI DEĞİLDİR. Bunlar kimlik, kademe,
//   metal ve atmosfer renkleridir; bu dosyanın kendi hükmü (TEMA ROLLERİ
//   bloğu) tam olarak bu aileleri sabit bırakmıştı. Temaya bağlanmaları
//   ayrı bir KARAR'dır ve M1-E'de, ekranlar göçerken konuşulur.
//
// ⚠ AYNI DEĞER İKİ ROLDE GÖRÜNÜYORSA DEĞER BİR KEZ TANIMLANIR, ROL İKİNCİ
//   ADI ALIR (`dropNormal = madalyaGumus`). Gerekçe bu dosyanın kendi
//   K60/K67 cümlesi: *"Aynı rengi iki yerde farklı yazmak bir dil değil bir
//   kazadır."* İkisi bir gün ayrışmalıysa o ayrışma BİLEREK yazılır.
extension Color {

    // ── METAL MERDİVENİ — podyum madalyası ───────────────────────────────
    // Altın zaten kanonda (`brandGold`); gümüş ve bronz İKİ dosyada elle
    // tutuluyordu (`SignalStreakBar.levelColor` · `UserStats.rankColor`),
    // yani merdivenin üçte biri kanonda üçte ikisi dışındaydı.
    // ⚠ `tierGumus` (CBD5E1) DEĞİLDİR — o eşya kademesinin gümüşü, bu
    //   podyumun metali; değerler farklı, bağlamak rengi değiştirirdi.
    static let madalyaGumusHex = "C0C0C0"
    static let madalyaGumus = Color(hex: madalyaGumusHex)
    static let madalyaBronzHex = "CD7F32"
    static let madalyaBronz = Color(hex: madalyaBronzHex)

    // ── SIGNAL SEVİYE MERDİVENİ (#519 · #525) ────────────────────────────
    // `SignalStreakBar` seviye çipinin rengi. Sunucu `computeLevel` 1…4
    // üretir; 4 yalnız Ultimate aboneliğiyle gelir (`mission.progress
    // .service.ts:102` `paidTier === 4`) → rengi abonelik kademesinin
    // kendi Ultimate rengi `tierUltimate` (M0'da ayrı seviye token'ı yok).
    // Tanınmayan seviye `nil`: çağıran nötr role düşer, bronza DÜŞMEZ.
    static func signalSeviyeRengi(_ seviye: Int) -> Color? {
        switch seviye {
        case 4: return tierUltimate
        case 3: return brandGold
        case 2: return madalyaGumus
        case 1: return madalyaBronz
        default: return nil
        }
    }

    // ── DROP KADEME MERDİVENİ ────────────────────────────────────────────
    // `StreakHubView.dropTiers` ile `PurchaseScreen`in DropRateRow listesi
    // AYNI tabloyu iki kez yazıyor. Primal ve Paragon zaten kanondan geliyor.
    // "Basic" satırı StreakHubView'da `808080`, PurchaseScreen'de `.gray` idi —
    //   M1-E E-1 süpürme (e) ile ikisi de `dropBasicGri` (aşağıdaki karar notu).
    // M1-E E-1 süpürme (e) — KARAR (dersler, KARAR 16): "Ancient" TEK DEĞER =
    //   kanon `tierAncient` (F97316); FF4500 düştü. "Basic" TEK DEĞER = 808080
    //   (PurchaseScreen `.gray` de buna indi). Dayanak: SM › Full Web Design
    //   Project Walkthrough (2026) 02-ALTYAZI.md:483 "Design — a lot of it's
    //   about CONSISTENCY", :766 "design system: to make sure it's consistent".
    static let dropAncientKorHex = tierAncientHex
    static let dropAncientKor = tierAncient
    static let dropBasicGriHex = "808080"
    static let dropBasicGri   = Color(hex: dropBasicGriHex)
    /// Aynı gümüş, ikinci rol: drop tablosunun "Normal" kademesi.
    static let dropNormal = madalyaGumus

    // ── ÇELİK AİLESİ — kazanılmamışın, nötrün, sönmüşün rengi ────────────
    // Dört ayrı gri/çelik değeri depoda birbirinden habersiz yaşıyordu ve
    // adlarını KODUN KENDİ YORUMLARI zaten koymuştu:
    //   `FightStance`  → *"nötr çelik — kazanılmamış hiçbir hat rengini
    //                     taşımaz"*
    //   `LFAOmegatsuResultHost` → *"muted slate (token borcu)"* — borç
    //                     yorumda İTİRAF EDİLMİŞTİ, kapısı yoktu.
    /// Nötr çelik. Üç yüzeyde paylaşılıyor: `FightStance.ronin` aksanı,
    /// dōjō "C" bandı, tören MISS istatistiği.
    static let celikNotr = Color(hex: "8FA3AD")
    /// Çeliğin koyu ucu — rakip glifi (kazanılmamışın gölgesi).
    static let celikKoyu = Color(hex: "5A6B75")
    /// Arduvaz — LFA tarafının sönük kademesi ("Basic").
    static let celikArduvaz = Color(hex: "64748B")
    /// Soluk glif çeliği. Üç yüzey: Pro ticker satırı, terminal nakit kartı,
    /// dairesel ikon düğmesi. `brandMuted` (94A3B8) DEĞİLDİR.
    static let celikSoluk = Color(hex: "787D8F")
    /// Devralınan nötr gri — dil seçici satırı.
    static let griNotr = Color(hex: "8C8C8C")
    /// Demir grisi — kademe çerçevesinin ve `ItemTier.standard`ın ortak
    /// metali. İki dosya aynı değeri elle taşıyordu.
    static let demirGri = Color(hex: "6B7280")

    // ── KOYU ZEMİNLER ────────────────────────────────────────────────────
    /// Boşluk lacivertı. Depoda ALTI kez, ÜÇ dosyada elle yazılıydı
    /// (`FocusChamberEnvironment` nötr oda · `StarfieldBackdrop` varsayılan
    /// zemin · `Wallet` perdesi). `deepNavy` (0A1128) DEĞİLDİR.
    static let zeminBosluk = Color(hex: "020617")
    /// Boşluğun orta durağı — nötr odanın gradyan beli.
    static let zeminBoslukOrta = Color(hex: "0A1526")
    /// Derinlik — disclaimer perdesinin üst durağı (`deepNavy` ile çift).
    static let zeminDerinlik = Color(hex: "020610")
    /// Disclaimer panelinin kart laciverti — o dosyada ÜÇ kez tekrarlıydı.
    static let kartLacivert = Color(hex: "0F1A2E")
    /// Klavye silüetinin arka levhası (`ReaderLoadingView` Canvas).
    /// `readerInk` (0F4D3E) DEĞİLDİR — o ustanın mürekkebi, bu levha.
    static let zeminKlavye = Color(hex: "0F1D3A")
    /// Panel yüzeyi — açılır seçici ve fiyat sayfası AYNI değeri iki dosyada
    /// ve ikisi de `#` önekiyle yazıyordu.
    static let panelYuzeyi = Color(hex: "072736")

    // ── TEKİL KİMLİKLER ──────────────────────────────────────────────────
    /// OAuth sağlayıcı mürekkebi — `OAuthReauthSheet` aynı değeri hem zemin
    /// hem yazı rengi olarak kullanıyor (sağlayıcının kendi chrome'u).
    static let oauthMurekkep = Color(hex: "1C1C1E")
    /// Likidasyon turuncusu — pozisyon ve işlem kartlarının marj uyarısı.
    /// Üç çağrı, iki dosya. `tierAncient` (F97316) DEĞİLDİR.
    static let likidasyonTuruncu = Color(hex: "FF8900")
    /// Aksiyon düğmesinin varsayılan zemini (`NewActionButton`).
    static let aksiyonZemini = Color(hex: "0E7471")
    /// DURUM ailesinin üçüncü üyesi: `statusOk` ve `statusAlarm` vardı,
    /// "yönlendirme" hâlinin adı yoktu (`AuthGuardLine.guidance`).
    static let statusRehberHex = RenkHex.statusRehber  // evi RenkHex (süpürme d)
    static let statusRehber = Color(hex: statusRehberHex)
    /// Hata mercanı — eşya sahne uyarısı. `brandRed` (EF4444) DEĞİLDİR.
    static let hataMercanHex = RenkHex.hataMercan  // evi RenkHex (süpürme d)
    static let hataMercan = Color(hex: hataMercanHex)
    /// Mühür kırmızısı — kademe çerçevesinin dövülmüş kızıl damgası.
    static let muhurKirmizi = Color(hex: "A32C2C")
    /// Lavanta. `LFAActivityCard` adını zaten koymuştu (`private let
    /// lavender`); aynı değer combo merdiveninin godlike üst durağıdır.
    static let brandLavanta = Color(hex: "C4B5FD")
    /// Dōjō band merdiveninin "B" basamağı. Merdivenin öteki üç basamağı
    /// ZATEN kanondaydı (S=`brandGold` · A=`brandCyan` · C=`celikNotr`);
    /// adsız kalan tek basamak buydu.
    static let bandYesili = Color(hex: "6FBF8F")
    /// Dövüş fiili "art". Aynı biçimde: `strike` ve `parry` kanondaydı,
    /// üçüncü fiil adsızdı.
    static let fiilMenekse = Color(hex: "9D6CFF")

    // ── ALTIN VE YEŞİL PARILTILARI ───────────────────────────────────────
    /// Altın parıltısı — günlük getiri patlamasının en açık durağı.
    static let altinParilti = Color(hex: "FFF3B0")
    /// Sıcak altın — rozet gradyanında `brandGold` ile çift kullanılır.
    /// `brandAmberBright` (FBBF24) DEĞİLDİR.
    static let altinSicak = Color(hex: "FFA500")
    /// Parlak başarı yeşili — forge sonucu gradyanı (`brandCyan` ile çift).
    static let yesilParlak = Color(hex: "22C55E")
    /// Seçim gradyanının açık ucu — seçili coin çipi.
    static let secimYesili = Color(hex: "B5E3A3")

    // ── KERVAN KARTI ─────────────────────────────────────────────────────
    // Üçü de `#` önekliydi; `CaravanCardBase`in kendi malzemesi.
    static let kervanYuzeyUst  = Color(hex: "464646")
    static let kervanYuzeyAlt  = Color(hex: "343232")
    static let kervanYesiliKoyu = Color(hex: "1A7142")

    // ── DOKTRİN ATMOSFERİ ────────────────────────────────────────────────
    // 🔴 ÖLÇÜLEN SÜRÜKLENME (düzeltilmedi — Reader kararı).
    // `DoctrineAtmosphere.palette()` ile `FocusChamberEnvironment`in
    // `WorldConfig`i AYNI doktrin→gradyan tablosunu İKİ KEZ yazıyor ve
    // DoctrineAtmosphere'in kendi yorumu *"FocusChamberEnvironment
    // WorldConfig ile aynı damar"* diyerek AYNILIK İDDİA EDİYOR.
    // Ölçüldü: dokuz değerin YEDİSİ farklı. Üst duraklar ikisinde de birebir
    // aynı (bushido 0C0800 · tetsu 0C0400), alt durak bushido'da aynı
    // (060400) — kalanlar ayrışmış ve fark HER YERDE aynı yönde
    // (FocusChamber daima bir tık daha açık).
    // ⇒ Ortak olanlar `doktrin*` adını, ayrışanlar `oda*` adını aldı: adlandırma
    //   sürüklenmeyi GİZLEMİYOR, GÖRÜNÜR kılıyor. Değerler DEĞİŞTİRİLMEDİ;
    //   birleştirme ancak Reader kasıtsızlığı onaylarsa ve ayrı bir kalemde.
    /// İki tabloda da birebir aynı.
    static let doktrinBushidoUst = Color(hex: "0C0800")
    /// İki tabloda da birebir aynı.
    static let doktrinBushidoAlt = Color(hex: "060400")
    /// İki tabloda da birebir aynı.
    static let doktrinTetsuUst = Color(hex: "0C0400")
    // M1-E E-1 süpürme (a) (arşiv Parti 4 hükmü): ikinci-derece tabloların kalan
    // 11 literali kanon adı aldı, DEĞER BİREBİR. Doktrin atmosferinin ayrışan altı
    // ara tonu (FocusChamber ile farkı D5: birleşmez, iki kare) + eşya kademesinin
    // dört zemini ve ancient ad rengi. Tablolar artık tek dil konuşuyor.
    static let doktrinBushidoOrta = Color(hex: "1E1305")
    static let doktrinTempestUst  = Color(hex: "00070C")
    static let doktrinTempestOrta = Color(hex: "05141F")
    static let doktrinTempestAlt  = Color(hex: "00050C")
    static let doktrinTetsuOrta   = Color(hex: "1E0C06")
    static let doktrinTetsuAlt    = Color(hex: "160600")
    /// Eşya kademesi ad rengi (ancient) — `tierAncient`in (F97316) parlak eşi, kimlik.
    static let kademeAncientAd    = Color(hex: "FB923C")
    /// Eşya kademesi kart zeminleri (`ItemTier.backgroundColor`), kimlik — temaya bağlanmaz.
    /// `TierSystemTutorialView` aynı dört zemini VERİ DİZESİ olarak taşıyordu
    /// (kanon adı doğunca `kanon_hex_guard` 4 ham kopya yakaladı) → `<token>Hex`.
    static let kademeZeminStandartHex = "1F2937"
    static let kademeZeminParagonHex  = "1E3A5F"
    static let kademeZeminAncientHex  = "3D1F00"
    static let kademeZeminPrimalHex   = "3B0000"
    static let kademeZeminStandart = Color(hex: kademeZeminStandartHex)
    static let kademeZeminParagon  = Color(hex: kademeZeminParagonHex)
    static let kademeZeminAncient  = Color(hex: kademeZeminAncientHex)
    static let kademeZeminPrimal   = Color(hex: kademeZeminPrimalHex)
    /// Yalnız odanın (FocusChamber) değeri — DoctrineAtmosphere'de 1E1305.
    static let odaBushidoOrta = Color(hex: "241705")
    /// Yalnız odanın değeri — DoctrineAtmosphere'de 00070C.
    static let odaTempestUst = Color(hex: "00080E")
    /// Yalnız odanın değeri — DoctrineAtmosphere'de 05141F.
    static let odaTempestOrta = Color(hex: "06182A")
    /// Yalnız odanın değeri — DoctrineAtmosphere'de 00050C.
    static let odaTempestAlt = Color(hex: "00060E")
    /// Yalnız odanın değeri — DoctrineAtmosphere'de 1E0C06.
    static let odaTetsuOrta = Color(hex: "26100A")
    /// Yalnız odanın değeri — DoctrineAtmosphere'de 160600.
    static let odaTetsuAlt = Color(hex: "1A0800")

    // ── COMBO MERDİVENİ (LFAPlayView `fillGradient`) ─────────────────────
    // ⚠ BU TABLO BUGÜN HİÇBİR PİKSEL BOYAMIYOR. `LFAPlayView:2224`ün kendi
    //   ölçümü: *"Sıfır okuyucu."* `fillGradient` mühürlü ve bilerek
    //   bağlanmamış; geri açılması Reader'ın "$+5 tek dil" kararının
    //   iptaline bağlı. Yani buradaki 15 token'ın görsel riski SIFIR —
    //   ama ölü bir tabloya 15 kanon adı açmak da bir maliyettir ve
    //   tablonun hükmü Reader'a soruldu.
    // Merdivenin `glow` sütunu ZATEN kanona bağlıydı (brandMuted, brandCyan,
    // brandAmberBright, tierAncient, brandRed, comboPrimal, tierPro,
    // brandPurple, comboTranscendent); adsız kalan `fillGradient` sütunuydu.
    // ⚠ comboPrimal (EC4899) / comboTranscendent (FCD34D) BU DURAKLAR DEĞİL:
    //   aynı basamak, başka sütun. Yaklaşık eşleme yapılmadı.
    static let comboSparkSlate       = Color(hex: "E2E8F0")
    static let comboComboUst         = Color(hex: "5EEAD4")
    static let comboHighUst          = Color(hex: "FDE68A")
    static let comboMassiveUst       = Color(hex: "FED7AA")
    static let comboMassiveAlt       = Color(hex: "EA580C")
    static let comboLegendaryUst     = Color(hex: "FCA5A5")
    static let comboLegendaryAlt     = Color(hex: "DC2626")
    static let comboPrimalUst        = Color(hex: "F9A8D4")
    static let comboPrimalAlt        = Color(hex: "BE185D")
    static let comboMythicUst        = Color(hex: "DDD6FE")
    static let comboMythicAlt        = Color(hex: "7C3AED")
    static let comboGodlikeAlt       = Color(hex: "5B21B6")
    static let comboTranscendentUst  = Color(hex: "FEF3C7")
    static let comboTranscendentAlt  = Color(hex: "B45309")
    /// Aynı lavanta, ikinci rol: merdivenin godlike üst durağı.
    static let comboGodlikeUst = brandLavanta
}
