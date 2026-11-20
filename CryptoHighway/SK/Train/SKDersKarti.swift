//
//  SKDersKarti.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · ders kartı (TI-2)
//
//  ═══ NE (M0 `train-lessons` kartı) ════════════════════════════════════════
//  Başlık + ⓘ (`train.ders.<id>`) + tür rozeti (KARAR · ALGI · BİLGİ) ·
//  vaat (sarar, #443) · alt satır: gerçek süre (`aralık × tur`, KARAR 39: yoksa
//  satır yok) + oyuncu durumu + START. Kilitliyse START yok; yerine
//  sunucunun TEK satır koşulu (KARAR 15/61; "LOCKED" sözü yok).
//
//  ═══ M0'DAN GEÇMEYENLER (bilerek; TRAIN notu §1.6) ═══════════════════════
//  "9 min" (uydurma dakika — süre mumdan gelir) · "quiz 5 questions" (veriden
//  kopuk quiz yok, KARAR 30) · "+25 gold" (ödül tablosu null → satır yok,
//  KARAR 35) · M0'nun üç maddelik açıklaması (ⓘ'de, iki katman kuralı).
//
//  ═══ DOKUNUŞ ══════════════════════════════════════════════════════════════
//  Kartın TEK eylemi START → `pushSkTrainDers(id:)` (TI-0 sapma (a)). Kart
//  gövdesi düğme değildir: ⓘ ile START iki ayrı hedef (iç içe düğme yok).
//

import SwiftUI

struct SKDersKarti: View {
    let kart: SKTrainDersKartiDTO
    let ac: () -> Void

    var body: some View {
        // X283 (Onay 285 NOT-7): tür rozeti başlık satırında DEĞİL — başlığın yanında EN başlıklar %79–98'e küçülüyor,
        // aynı roldeki başlıklar farklı boyda çiziliyordu (ölçüm `SKDersKartiOlcumu`). M0 `train-lessons` kartında başlık
        // satırı yalnız başlık + ⓘ; Train kökü «Bugünün dersi» kartı rozeti vaatin altında kendi satırında çizer → aynısı.
        // #443 (TF 2017 son tarama 7 AX1): ders başlığı «Emir defterini oku, çıkışı fiyat…» diye kesiliyor, vaatler aynı
        // listede iki boyda çiziliyordu → başlık ve vaat CÜMLE sözleşmesinde (`skSatirSarar`): sarar, küçülmez.
        SKYuzeyKarti(baslik: kart.baslik, bilgi: bilgiKimligi, baslikSarar: true) {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                Text(verbatim: kart.vaat)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlMetin)
                    .skSatirSarar()
                HStack(spacing: normalizeWidth(8)) {
                    turRozeti
                    Spacer(minLength: 0)
                }
                if kart.oyuncuDurumu == .kilitli {
                    SKYuzeyDurumu(metin: kart.kosul ?? AppLocale.t("sk.train.hata.LESSON_LOCKED", value: "Not yet: the condition is written above."), sarar: true)
                } else {
                    altSatir
                    // KARAR 139: biten seferin ertesi UTC günü — açılış saati sunucunun.
                    if let satir = SKTrainZaman.yeniSeferSatiri(kart.yeniSeferAcilis) {
                        SKYuzeyDurumu(metin: satir)
                    }
                }
            }
        }
    }

    /// Süre satırı KENDİ satırında, tam genişlik (oynatıcı kartı emsali; I-P09b K2-1: rozet ve START ile aynı satırda
    /// «3 OKUMA · KİLİTTEN ~4 SA SONRA PUANLAN…» kesiliyordu — metin kısalmaz, yerleşim açılır). Tek satır sözleşmesi aynen.
    private var altSatir: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            if let sure = Self.sureMetni(kart) {
                Text(verbatim: sure)
                    .rdlYazi(.etiket)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
                    .skSatirSarar()   // #446 meta satırı sarar («…KAPATINCA Bİ…»)
            }
            // S-P12-3 (P12-PLAN §4 S4 · pilot kare 1 `dl`): dersin sonucu kartın dışında da okunuyorsa o yer — Server'ın
            // `aynaYeri`'nden (ders kimliğinden DEĞİL); yalnız `'ilerleme'` iken «MIRROR IN · TRAIN › PROGRESS».
            if let a = Self.aynaYeriSatiri(kart) {
                SKKotasyonSatiri(etiket: a.etiket, deger: a.deger, degerRengi: .rdlMetin)
            }
            // X20 · S-P15-K (P15-PLAN §2 kare 1 · pilot P15-T099 :88/:697): canlı akış kapsam satırı «MEASURED · FULL · FLOOR».
            // Varlığı Server'ın `akisKapsam`ından (kalıp adından DEĞİL); değer pilotta `dd.soluk`.
            if let a = Self.akisKapsamSatiri(kart) {
                SKKotasyonSatiri(etiket: a.etiket, deger: a.deger, degerRengi: .rdlSoluk)
            }
            // I-P09c d2: rozet (AÇIK · BİTTİ) varken tuş KENDİ satırında — `.fixedSize` mini/393'te 13–20 pt taşıyordu; metin
            // kısalmaz, yerleşim açılır. Tanınmayan kalıpta tuş tam genişlik, sözü «uygulamayı güncelle», kapalı.
            if let durum = durumRozeti {
                HStack(spacing: normalizeWidth(8)) {
                    durum
                    Spacer(minLength: 0)
                }
            }
            if kart.kalip.oynanirMi {
                HStack(spacing: normalizeWidth(8)) {
                    Spacer(minLength: 0)
                    SKAksiyonTusu(etiket: kart.oyuncuDurumu.girisTusu, bicim: .birincil, basildi: ac)
                        .fixedSize()
                }
            } else {
                SKAksiyonTusu(etiket: SKTrainDurumSozu.guncelle, bicim: .birincil,
                              boy: .esnek(asgariYukseklik: normalizeHeight(44)), acik: false, basildi: ac)
            }
        }
    }

    /// ⓘ kimliği Server sayfasıyla (`train.ders.p01`); katalogda yoksa ⓘ çizilmez.
    private var bilgiKimligi: String { SKDersOynatici.bilgiKimligi(kart.id) }

    private var turRozeti: SKRozet {
        SKRozet(metin: kart.tur.metin, renk: .rdlAmber, bicim: .cerceve)
    }

    /// Bitti → BİTTİ · süren sefer → AÇIK · açık ders → rozet yok (START yeter).
    /// X261 S15 (TF 2017 elle deneme kare 20): ikisi AYNI rol (dersin durum rozeti) → aynı çerçeveli biçim; renk
    /// durumu söyler (süren sefer vurgu + nokta, biten soluk). Önce BİTTİ çerçevesiz düz griydi.
    private var durumRozeti: SKRozet? {
        switch kart.oyuncuDurumu {
        case .bitti: return SKRozet(metin: AppLocale.t("sk.train.durum.bitti", value: "DONE"), renk: .rdlSoluk, bicim: .cerceve)
        case .devam: return SKRozet(metin: SKTrainOyuncuDurumu.devam.durumSozu ?? "—", renk: .rdlVurgu, bicim: .cerceve, nokta: true)
        case .acik, .kilitli, .bilinmeyen: return nil
        }
    }

    // (TF 2015 T6) Durum sözü ve giriş tuşu `SKTrainOyuncuDurumu.durumSozu` · `.girisTusu` — Train kökü ile TEK kaynak.

    /// Kartın süre satırı — ders kartı · oynatıcı · Train kökü bu TEK yoldan (R3 kapanış ZAYIF #1 · P06 kapanış Z1 · P07 K1).
    ///  · Adım (`adim`, P14, S-P14-2c): `30 DAYS · 1 STEP A DAY` / `30 GÜN · GÜNDE 1 ADIM` — `train:kart.adim.<aralik>`.
    ///  · Parçalı alım (`yayma`, P06): `7 DAYS · 1 SLICE A DAY` / `7 GÜN · GÜNDE 1 PARÇA` — Server
    ///    `train:kart.yayma.<aralik>_one/_other` (ayna stringsdict `%2$#@n@`, p1 = parça sayısı; ikinci argüman Int).
    ///  · Mum × tur (`sure`): `15DK MUM · 12 TUR` · EN `5M CANDLES · 1 ROUND` — Server `train:kart.sure_one/_other`
    ///    (`%3$#@n@`, üçüncü argüman tur sayısı).
    ///  · Tur başına (`turSuresi`, P07 likidite · K1): `ONE ROUND ~1 MIN` / `BİR TUR ~1 DK` — Server `train:kart.birTur`
    ///    (çoğul değil; p1 = `yaklasikDk`). Mum yok → «— CANDLES» basılmaz.
    ///  · Koşulla biten (`bitis`, P08 tasfiye · S-P08 S2): `ENDS WHEN YOU CLOSE AFTER A LEVERAGE CHANGE` / `KALDIRAÇ
    ///    DEĞİŞTİRİP KAPATINCA BİTER` (Onay 285 b: 46 harflik yuvaya küçülmeden) — Server `train:kart.bitis.pozisyon` (ayna); ilk dal.
    ///  · Okuma kalıbı (`okuma`, P09 rejim · §4 S4): `3 READS · EACH SCORED ~4H AFTER YOU LOCK` / `3 OKUMA · KİLİTTEN ~4 SA
    ///    SONRA PUANLANIR` — Server `train:kart.okuma_one/_other` (ayna stringsdict `%3$#@n@`, üçüncü argüman okuma sayısı).
    ///    Mum × tur yok → «— CANDLES» / «1 × 15M» basılmaz.
    ///  · Akış kalıbı (`akis`, P18 · S-P18-1): `6 WINDOWS · 3 COINS · 15M` / `6 PENCERE · 3 COIN · 15DK` — Server
    ///    `train:p18.kart.sefer_one/_other` (ayna stringsdict `%3$#@n@`, üçüncü argüman pencere sayısı).
    ///  · Bölge kalıbı (`bolge`, P04 · S-P04k): `5M CANDLES · MAX 3 ZONES` / `5DK MUM · EN ÇOK 3 BÖLGE` — Server
    ///    `train:kart.bolge_one/_other` (ayna stringsdict `%3$#@n@`, üçüncü argüman `enCok`). Mum × tur yok → «1 ROUND» basılmaz.
    ///  Hiçbiri yoksa `nil` (sefer kalıpla biter, KARAR 39).
    /// Kartın «sonuç başka yerde» satırı (S-P12-3): Server `aynaYeri == "ilerleme"` → `sk.train.kart.aynaYeri` + `.deger`
    /// (P12 «MIRROR IN · TRAIN › PROGRESS» / «AYNA · TRAIN › İLERLEME»); başka değer ya da alan yoksa satır yok.
    static func aynaYeriSatiri(_ kart: SKTrainDersKartiDTO) -> (etiket: String, deger: String)? {
        guard kart.aynaYeri == "ilerleme" else { return nil }
        return (AppLocale.t("sk.train.kart.aynaYeri", value: "MIRROR IN"),
                AppLocale.t("sk.train.kart.aynaYeri.deger", value: "TRAIN › PROGRESS"))
    }

    /// Kartın akış kapsam satırı (X20 · S-P15-K): Server `akisKapsam` yok/null → satır yok · `{olcum: null}` → «—» ·
    /// `tam` → `sk.train.p15.kapsam.tam` «FULL · FLOOR» · değilse `.kismi` «PART · FLOOR»; etiket `sk.train.kart.akisKapsam`
    /// «MEASURED / ÖLÇÜM» (Server X20b, Onay 241).
    static func akisKapsamSatiri(_ kart: SKTrainDersKartiDTO) -> (etiket: String, deger: String)? {
        guard let hal = SKTrainKartKapsamHali.hal(kart.akisKapsam) else { return nil }
        let deger: String
        switch hal {
        case .okunamadi: deger = "—"
        case .tam: deger = AppLocale.t("sk.train.p15.kapsam.tam", value: "FULL · FLOOR")
        case .kismi: deger = AppLocale.t("sk.train.p15.kapsam.kismi", value: "PART · FLOOR")
        }
        return (AppLocale.t("sk.train.kart.akisKapsam", value: "MEASURED"), deger)
    }

    static func sureMetni(_ kart: SKTrainDersKartiDTO) -> String? {
        // S-P08 · §4 S2 (P08): sefer koşulla biter — mum/tur yok, «— CANDLES» basılmaz; tanınmayan `bitis` satırsız.
        if let b = kart.bitis {
            return b == "pozisyon"
                ? AppLocale.t("sk.train.kart.bitis.pozisyon", value: "ENDS WHEN YOU CLOSE AFTER A LEVERAGE CHANGE") : nil
        }
        // S-P09 · §4 S4 (P09): sefer okumayla biter — satır okuma sayısı ve puanlama penceresi, mum/tur değil.
        if let o = kart.okuma {
            return AppLocale.plural("sk.train.kart.okuma", SKSayi.sayi(Double(o.sayi), hane: 0, dil: AppLocale.paraDili),
                                    SKSayi.sayi(Double(o.pencereSaat), hane: 0, dil: AppLocale.paraDili), o.sayi)
        }
        // I-P10b (S-P10-1 · §4 S5): sefer ölçülen tahminle biter — «5 GUESSES · DAILY CLOSES», mum/tur değil
        // («— CANDLES» / «1 × 1D» basılmaz). TR'de sayıdan sonra çoğul yok (Blok 166; stringsdict one = other).
        if let t = kart.tahmin {
            return AppLocale.plural("sk.train.kart.tahmin", SKSayi.sayi(Double(t.sayi), hane: 0, dil: AppLocale.paraDili), t.sayi)
        }
        // I-P11b (S-P11-1 · P11-PLAN §4 S5): mumu oyuncu seçer — «10 ROUNDS · 1M OR 15M», «10 × 15M» değil (`sure`dan
        // ÖNCE; Server `sure`yu doldursa da basılmaz). TR'de sayıdan sonra çoğul yok (Blok 166; stringsdict one = other).
        // I-P16a-2 (S-P16-M · S-P16-1n): sefer itki çağrısıyla ölçülür — «6 IMPULSES · 3 COINS · 15M» / «6 İTKİ · 3 COIN · 15M»
        // (Server `train:kart.itki_one/_other`: p1 itki, p2 coin, p3 = `train:p11.mum.<aralik>`; çoğul `sayi`da, TR one = other).
        // N2 (DENETIM-INIS-IP18 · P18-PLAN §2 kare 1): sefer pencereyle ölçülür — «6 WINDOWS · 3 COINS · 15M» / «6 PENCERE ·
        // 3 COIN · 15DK» (Server `train:p18.kart.sefer_one/_other`: p1 pencere, p2 coin; çoğul `sayi`da, TR one = other). Söz
        // «15M»i sabit taşır → başka aralıkta satır yok (uydurma söz yok).
        if let a = kart.akis {
            guard a.aralik == "15m" else { return nil }
            let dil = AppLocale.paraDili
            return AppLocale.plural("sk.train.p18.kart.sefer", SKSayi.sayi(Double(a.sayi), hane: 0, dil: dil),
                                    SKSayi.sayi(Double(a.sembolSayisi), hane: 0, dil: dil), a.sayi)
        }
        if let i = kart.itki {
            let dil = AppLocale.paraDili
            return AppLocale.plural("sk.train.kart.itki", SKSayi.sayi(Double(i.sayi), hane: 0, dil: dil),
                                    SKSayi.sayi(Double(i.sembol), hane: 0, dil: dil), mumEtiketi(i.aralik), i.sayi)
        }
        if let m = kart.mumSecimi {
            // Server `train:kart.mumSecimi_one/_other` «%1$@ ROUNDS · %2$@ OR %3$@» (p1 tur, p2/p3 iki mum; n = tur).
            let dil = AppLocale.paraDili
            return AppLocale.plural("sk.train.kart.mumSecimi", SKSayi.sayi(Double(m.tur), hane: 0, dil: dil),
                                    mumEtiketi(m.araliklar.first), mumEtiketi(m.araliklar.dropFirst().first), m.tur)
        }
        // S-P04k (P04 · KUYRUK P09 K8): sefer bölgeyle ölçülür — «5M CANDLES · MAX 3 ZONES», «1 ROUND» değil.
        if let b = kart.bolge {
            return AppLocale.plural("sk.train.kart.bolge", SKTrainZaman.aralik(b.aralik),
                                    SKSayi.sayi(Double(b.enCok), hane: 0, dil: AppLocale.paraDili), b.enCok)
        }
        if let t = kart.turSuresi {
            return String(format: AppLocale.t("sk.train.kart.birTur", value: "ONE ROUND ~%@ MIN"),
                          SKSayi.sayi(Double(t.yaklasikDk), hane: 0, dil: AppLocale.paraDili))
        }
        if let a = kart.adim {
            // S-P14-2c (K7): P14 «30 DAYS · 1 STEP A DAY» — Server `train:kart.adim.<aralik>_one/_other` (p1 = adım sayısı,
            // çoğul `sayi`da). P06 `yayma` dalından ÖNCE: P14'te Server `yayma`yı nil verir; ikisi birlikte gelirse P14 sözü.
            let p = SKSayi.sayi(Double(a.sayi), hane: 0, dil: AppLocale.paraDili)
            switch a.aralik {
            case "1m": return AppLocale.plural("sk.train.kart.adim.1m", p, a.sayi)
            case "1h": return AppLocale.plural("sk.train.kart.adim.1h", p, a.sayi)
            case "1d": return AppLocale.plural("sk.train.kart.adim.1d", p, a.sayi)
            default: return nil
            }
        }
        if let y = kart.yayma {
            // Anahtar dize olarak yazılı (en_cogul E4 · sk_train T4 görür); tanınmayan aralıkta satır yok (uydurma söz yok).
            let p = SKSayi.sayi(Double(y.parca), hane: 0, dil: AppLocale.paraDili)
            switch y.aralik {
            case "1m": return AppLocale.plural("sk.train.kart.yayma.1m", p, y.parca)
            case "1h": return AppLocale.plural("sk.train.kart.yayma.1h", p, y.parca)
            case "4h": return AppLocale.plural("sk.train.kart.yayma.4h", p, y.parca)
            case "1d": return AppLocale.plural("sk.train.kart.yayma.1d", p, y.parca)
            default: return nil
            }
        }
        guard let sure = kart.sure else { return nil }
        return AppLocale.plural("sk.train.kart.sure", SKTrainZaman.aralik(sure.aralik),
                                SKSayi.sayi(Double(sure.tur), hane: 0, dil: AppLocale.paraDili), sure.tur)
    }
}

extension SKDersKarti {
    /// P11 kart satırının mum sözü — mum seçicinin katalog sözü (`train:p11.mum.<aralik>`, ayna; rol: aynı mum aynı söz).
    /// P11-PLAN K8 (KARAR 149 güvenlik ağı): tanınmayan ya da eksik aralık «—» (anahtar dize olarak yazılı, T4 görür).
    static func mumEtiketi(_ aralik: String?) -> String {
        switch aralik {
        case "1m": return AppLocale.t("sk.train.p11.mum.1m", value: "1M")
        case "15m": return AppLocale.t("sk.train.p11.mum.15m", value: "15M")
        default: return "—"
        }
    }
}

extension SKTrainDersTuru {
    /// DERSLER tür kuralının sözü — anahtar adıyla (ayna; elle yazılmaz).
    var metin: String {
        switch self {
        case .karar: return AppLocale.t("sk.train.kart.tur.KARAR", value: "DECISION")
        case .algi:  return AppLocale.t("sk.train.kart.tur.ALGI", value: "PERCEPTION")
        case .bilgi: return AppLocale.t("sk.train.kart.tur.BILGI", value: "KNOWLEDGE")
        case .bilinmeyen: return "—"
        }
    }
}

// MARK: - Oyuncu durumu sözü (TF 2015 T6 · rol kuralı)

/// Ders kartı (LESSONS) ve Train kökü (Bugünün Dersi) AYNI rolü çizer: dersin oyuncu durumu + derse giriş tuşu. İkisi
/// ayrı yazılınca açık seferde kart «START/BAŞLAT», kök «CONTINUE/DEVAM» diyordu → tek kaynak. Sözler katalogdan
/// (yeni söz yok): `daily.return.cta.continue` · `sk.train.eylem.basla` · `sk.train.etiket.sefer` · `sk.train.durum.*`.
extension SKTrainOyuncuDurumu {
    /// Giriş tuşu: süren sefer → CONTINUE/DEVAM · biten ders → SCORECARD → / KARNE → · öteki her hâl → START/BAŞLAT.
    /// Onay 285 (a) · TF 2017 S15: bitmiş kartta «START» sefer başlatmıyordu — oynatıcı son biten seferin karnesini açar
    /// (`SKSonSefer` `.bitti → .sonBitenSefer`; yeni sefer oynatıcıda ayrı tuş, KARAR 139). Söz katalogdaki onaylı P14
    /// baytı (`sk.train.p14.kosu.karneOk`, anahtar eklenmez; Onay 285 NOT-4: P14 değiştirirse `eylem.karne` olarak ayrılır).
    /// Kök (Bugünün Dersi) aynı kaynaktan okur; sunucu köke `bitti` ders vermez (NOT-2).
    var girisTusu: String {
        switch self {
        case .devam: return AppLocale.t("daily.return.cta.continue", value: "CONTINUE")
        case .bitti: return AppLocale.t("sk.train.p14.kosu.karneOk", value: "SCORECARD →")
        case .acik, .kilitli, .bilinmeyen: return AppLocale.t("sk.train.eylem.basla", value: "START")
        }
    }

    /// Durum sözü; `kilitli`nin sözü koşul satırıdır (`nil`).
    var durumSozu: String? {
        switch self {
        case .acik:    return AppLocale.t("sk.train.durum.acik", value: "OPEN")
        case .bitti:   return AppLocale.t("sk.train.durum.bitti", value: "DONE")
        case .devam:   return AppLocale.t("sk.train.etiket.sefer", value: "CAMPAIGN") + " · " + AppLocale.t("sk.train.durum.acik", value: "OPEN")
        case .kilitli, .bilinmeyen: return nil
        }
    }
}
