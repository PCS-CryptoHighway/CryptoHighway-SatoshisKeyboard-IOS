//
//  SKKarne.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · karne: brüt → ücret → net (TI-2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  İki katman, tek kart (`SKYuzeyKarti`, `sk.train.etiket.karne`):
//   1. TUR SONUCU — son kapanan turun sırası: GROSS RESULT (kalıbın `sonuc.
//      brutP1x`i varsa) → FEE (`ucretP1x`) → [funding net, yalnız P08 perp]
//      → NET RESULT (`netP1x`). Terminalin kapanış karnesiyle aynı dil
//      (KARAR 10 analiz dili: önce sayı, cümle ⓘ'de).
//   2. SEFER — bakiye ya da NET (KARAR 39: `baslangicP1x == 0` → bakiye
//      satırı YOK, `bakiyeP1x` = Σ tur net = NET RESULT) · karne puanı
//      (`karne.puan`, yalnız sunucu verdiyse) · ödül (yalnız `odul` geldiyse).
//
//  ═══ KURAL (§3.11 · KARAR 61 · `sk_train_guard` T1) ══════════════════════
//  İstemci HESAP YAPMAZ: her sayı DTO'dan okunur. Brüt satırı sunucu
//  `brutP1x` göndermediyse ÇİZİLMEZ — net + ücretten geri türetilmez.
//  Funding satırı ücret DEĞİLDİR (KARAR 41): ayrı satır, ayrı söz.
//  P1X → ekranda VIRTUAL $ (h.34): birim çevrimi kesin `Decimal`de
//  (`SKCoinPara.p1xDolar`, `dolarMetni` ile aynı yol), metin ve renk tek
//  geçitlerden (`SKSanalDolar.metin/pnl` · `skParaYonRengi`, KARAR 52 ·
//  `sk_pnl_renk_guard`) — burada para matematiği yok, yalnız gösterim.
//
//  ═══ ÖĞRETMEN CÜMLESİ (Blok 534 · KARAR 10) ═══════════════════════════════
//  Karnenin `cumle[]` satırları (P04 `ders.cumle[]`, P02 ayrıca `bitis[]`)
//  dersin `sonucCumleleri` şablonuyla yazılır: DALI ve SAYIYI sunucu seçer,
//  istemci yalnız `{{ad}}` yerine değeri türünün rol kuralıyla biçimler
//  (`SKCumleSatiri.metin`); değer `null` ya da şablon yoksa «—» / satır yok.
//  Sefer sürerken `araKarne`den (P05 ölçüm yetince), bitince `karne`den.
//  Görsel rol `.karakter` (`SKKarakterSatiri`, R3 I1 · KARAR 141); geliş
//  anı `SKKarakterGelisi` — P02 sefer bitince 2,4 sn sonra (P02:23 `.sonra`).
//
//  ═══ ÖDÜL (KARAR 35) ══════════════════════════════════════════════════════
//  Bugün KARAR 4 tablosunun 9 Train satırı `null` → `odul` alanı hiç gelmez →
//  satır yok. Gelirse yalnız `gold` çizilir (nötr renk: altın çapası
//  `altin_yasasi` izin listesinden geçmeden açılmaz — ödül ilk geldiğinde
//  TI-K sınıflar); `rozetId` ham kimliktir, oyuncu
//  sözü değil (rozetin adı TI-4'ün yol merdiveninde).
//

import SwiftUI

// MARK: - Para (gösterim)

/// P1X tamsayısının ekran metni — hesap değil, birim (100 P1X = $1). Birim çevrimi (`dolar`) Foundation'da,
/// `SKDefterSunum.swift`te (Blok 534-d6 S: saf sunum katmanı aynı yolu okur); burası SwiftUI yarısı.
extension SKTrainPara {
    /// `$1,234.56` · `-$0.75` (TR `$1.234,56`).
    static func metin(_ p1x: Int) -> String {
        SKSanalDolar.metin(dolar(p1x), dil: AppLocale.paraDili)
    }

    /// PnL: `+$0.75` · `-$0.75` · sıfır İŞARETSİZ `$0.00` (`SKSanalDolar.pnl`).
    static func pnl(_ p1x: Int) -> String {
        SKSanalDolar.pnl(dolar(p1x), dil: AppLocale.paraDili)
    }

    /// Yön rengi — metnin yönünden (`skParaYonRengi`; sıfır nötr).
    static func renk(_ p1x: Int) -> Color {
        skParaYonRengi(dolar(p1x))
    }

    static func metin(ortalama p1x: Double) -> String { SKSanalDolar.metin(dolar(ortalama: p1x), dil: AppLocale.paraDili) }
    static func pnl(ortalama p1x: Double) -> String { SKSanalDolar.pnl(dolar(ortalama: p1x), dil: AppLocale.paraDili) }
    static func renk(ortalama p1x: Double) -> Color { skParaYonRengi(dolar(ortalama: p1x)) }
}

// MARK: - Sonuç ağacı okuyucusu

extension Dictionary where Key == String, Value == SKHamJSON {
    /// Sunucunun tamsayı P1X alanı (`brutP1x` · `funding.netP1x`); yoksa `nil`.
    func p1x(_ anahtar: String) -> Int? {
        guard let n = self[anahtar]?.sayi, n.isFinite, n == n.rounded() else { return nil }
        return Int(exactly: n)
    }
}

extension SKHamJSON {
    var nesneDegeri: [String: SKHamJSON]? {
        if case .nesne(let o) = self { return o }
        return nil
    }

    var metinDegeri: String? {
        if case .metin(let s) = self { return s }
        return nil
    }
}

// MARK: - Karne

struct SKKarne: View {
    let sefer: SKTrainSeferDTO
    /// Son KAPANAN tur (net'i olan); yoksa tur bölümü çizilmez.
    let tur: SKTrainTurDTO?
    /// Dersin cümle şablonları (`sonucCumleleri`) ve kalıbı; yoksa cümle bölümü çizilmez.
    var ders: SKTrainDersDetayDTO? = nil

    var body: some View {
        // I-P09b d1 (Z9): VIRTUAL $ rozetinin rolü para işaretidir — P09 rejimde para yok, rozet yok.
        SKYuzeyKarti(baslik: "SCORECARD", dilAnahtari: "sk.train.etiket.karne", bilgi: "train.lesson",
                     rozet: rejim ? nil : SKRozet(metin: AppLocale.t("sk.rozet.sanal", value: "VIRTUAL $"), renk: .rdlSoluk, bicim: .ciplak)) {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                if let tur, let net = tur.netP1x {
                    // P04: kapanan turun bölgeleri (sunucunun `sonuc.bolgeler`i) brüt/ücret/net'in üstünde.
                    if tur.kalip == .bolge {
                        SKBolgeKarnesi(tur: tur)
                    }
                    // I-P07b: kapanan likidite turunun defteri (pilot P07 kare 3/4) brüt/ücret/net'in üstünde.
                    if tur.kalip == .likidite {
                        SKP07TurDefteri(tur: tur, sefer: sefer, sabitler: ders?.sabitler ?? [:])
                    }
                    // I-P08b: kapanan pozisyonun kartı (pilot P08 kare 5) brüt/ücret/funding/net'in üstünde.
                    if tur.kalip == .tasfiye {
                        SKP08SonKapanis(tur: tur, ucretOrani: ders?.sabitler["FEE"]?.deger.sayi)
                    }
                    // I-P09b (orkestra onayı): P09 rejimde dolum, ücret ve para yok (plan §0) — brüt/ücret/net satırı çizilmez.
                    if !rejim {
                        SKTurSonucu(tur: tur, net: net, ucretOrani: ders?.sabitler["FEE"]?.deger.sayi)
                        Rectangle().fill(Color.rdlCizgi).frame(height: 1)
                    }
                }
                // Blok 534-e: dersin kendi karne sayıları (P01 · P03 · P05; `SKKalipKarnesi`).
                if let id = ders?.kart.id, SKKalipKarnesi.varMi(id), let k = gecerliKarne {
                    // Brif 548: P02 eğrisinin yatay ekseni dersin `TOTAL` sabiti (pilot `span`); öteki dersler okumaz.
                    SKKalipKarnesi(dersId: id, karne: k, toplam: SKP02Sunum.toplam(ders?.sabitler ?? [:]), odulGold: sefer.odul?.gold,
                                   seferAcik: sefer.durum == .acik,
                                   ucretOrani: ders?.sabitler["FEE"]?.deger.sayi, sablonlar: ders?.sonucCumleleri ?? [:],
                                   hedefTur: sefer.hedefTur, bitenTur: sefer.bitenTur, p11Acik: p11Acik,
                                   p15VoidSebepleri: p15VoidSebepleri, seferId: sefer.id, p16TurYeri: p16TurYeri,
                                   p16TurBoyu: p16TurBoyu, p16VoidSebepleri: p16VoidSebepleri)
                        .p17Baglami(bolgeler: p17Bolgeler, seferDurumu: sefer.durum.rawValue,
                                    turVoid: sefer.turlar.last?.durum == .void)
                    // I-P09b d1: rejimde sefer bölümü boş (aşağıda) — çizgi yalnız ardından satır gelen derslerde.
                    if !rejim {
                        Rectangle().fill(Color.rdlCizgi).frame(height: 1)
                    }
                }
                seferBolumu
                if let ders, !cumleler.isEmpty {
                    Rectangle().fill(Color.rdlCizgi).frame(height: 1)
                    SKOgretmenCumlesi(satirlar: cumleler, sablonlar: ders.sonucCumleleri,
                                      gelis: SKKarakterGelisi.gelis(kalip: ders.kart.kalip, seferId: sefer.id,
                                                                    seferAcik: sefer.durum == .acik))
                    .environment(\.skOgretmenSozBicimi, SKOgretmenSozu.bicim(dersId: ders.kart.id))
                }
            }
        }
    }

    /// I-P09b: P09 «Trend or Range» (kalıp `rejim`) — dolum, ücret ve para yok (plan §0). Tek bayrak; kullanıldığı yerler
    /// `sk_p09_karne_guard` K ile sayılı (öteki derslerin yolu birebir). I-P10b: P10 `ikili` de parasız (plan P10 §3,
    /// `paraliMi` false; sonuç `netP1x 0` brüt/ücret/net diye basılmaz) — aynı bayrak, `sk_p10_karne_guard` K.
    /// I-P16b: P16 `itki` de parasız (tanıma kartı, dolum/ücret yok; P16-PLAN §2.1) — aynı bayrak, `sk_p16_itki_guard` K.
    /// I-P18b: P18 `akis` de parasız (pencere okuması, dolum/ücret yok; `paraliMi` false) — aynı bayrak, `sk_p18_akis_guard` K.
    /// I-P17b: P17 `kabul-ret` de parasız (net 0; doğruluk yalnız karnede, KARAR 148) — aynı bayrak, `sk_p17_kabul_ret_guard` K.
    private var rejim: Bool { ders?.kart.kalip == .rejim || ders?.kart.kalip == .ikili || ders?.kart.kalip == .itki || ders?.kart.kalip == .akis || ders?.kart.kalip == .kabulRet }

    /// Bitmiş seferde `karne`, sürende `araKarne` — sunucunun kurduğu tek karne.
    private var gecerliKarne: [String: SKHamJSON]? { sefer.karne ?? sefer.araKarne }

    /// P11-PLAN §6 S1 (P07 `SKP07TurDefteri` emsali): süren P11 turu defterin açık satırına — sunucunun görünür durumu
    /// (`iv` · `ucretOrani` · `girisMs`); istemci hesaplamaz. I-P12b: P12 de aynı ekten açık satırını çizer (yalnız
    /// `girisMs`; P12'nin `iv`/`ucretOrani`'sı sunucuda null). P11 · P12 dışı ders ya da açık tur yoksa `nil`.
    private var p11Acik: SKP11KarneSunum.AcikTur? {
        guard ["P11", "P12"].contains(ders?.kart.id ?? ""), let t = sefer.turlar.last(where: { $0.durum == .acik }) else { return nil }
        let g = t.gorunurDurum ?? [:]
        return SKP11KarneSunum.AcikTur(iv: g["iv"]?.metinDegeri,
                                       ucretOrani: g["ucretOrani"]?.sayi.flatMap { $0.isFinite ? $0 : nil },
                                       girisMs: g["girisMs"]?.sayi.flatMap { $0.isFinite ? $0 : nil })
    }

    /// I-P15b (iniş denetimi engel 1): P15 VOID dipnotu sebebe göre — seferin VOID turlarının sunucunun yazdığı
    /// `sonuc.void` sebebi (`nodata` · `offline`, Server `voidEt`); OKUMA, sayı yok. P15 dışı derste `nil`.
    private var p15VoidSebepleri: [String]? {
        guard ders?.kart.id == "P15" else { return nil }
        return sefer.turlar.compactMap { $0.kalip == .sikisma && $0.durum == .void ? $0.sonuc?["void"]?.metinDegeri : nil }
    }

    /// I-P16b: P16 VOID dipnotu sebebe göre (P15 emsali) — VOID itki turlarının sunucunun `sonuc.void`u; OKUMA, sayı yok.
    private var p16VoidSebepleri: [String]? {
        guard ders?.kart.id == "P16" else { return nil }
        return sefer.turlar.compactMap { $0.kalip == .itki && $0.durum == .void ? $0.sonuc?["void"]?.metinDegeri : nil }
    }

    /// I-P16b: «Your calls» rozeti — sunucunun yazdığı en son tur yeri (`gorunurDurum.turYeri`, VOID olsa da kalır).
    private var p16TurYeri: SKTrainTurYeri? {
        guard ders?.kart.id == "P16" else { return nil }
        return sefer.turlar.reversed().lazy.compactMap { SKTrainTurYeri($0.gorunurDurum?["turYeri"]) }.first
    }

    /// I-P16b: tur boyu — ders sabiti `ROUND` (pilot «/6»).
    private var p16TurBoyu: Int? {
        guard ders?.kart.id == "P16", let r = ders?.sabitler["ROUND"]?.deger.sayi, r.isFinite, r >= 1 else { return nil }
        return Int(r)
    }

    /// I-P17b: P17 tablosunun satırları — sunucunun bölge kayıtları: kapanan turda `sonuc.bolgeKayitlari`, açık turda
    /// `gorunurDurum.bolgeler` (sefer = 1 tur; Server karnesi de aynı turları okur). P17 dışı derste boş.
    private var p17Bolgeler: [SKHamJSON] {
        guard ders?.kart.kalip == .kabulRet else { return [] }
        return sefer.turlar.flatMap { $0.sonuc?["bolgeKayitlari"]?.dizi ?? $0.gorunurDurum?["bolgeler"]?.dizi ?? [] }
    }

    /// `cumle[]` (P04: `ders.cumle[]`) + P02 `bitis[]`; şekli tutmayan satır düşer.
    private var cumleler: [SKCumleSatiri] {
        guard let k = gecerliKarne else { return [] }
        // I-P18b (e55c7669): P18 karnesi `{tur, ders}` — tur cümlesi (açıkken `turBitmedi`, KAPANDI'da sonuç) varsa o, yoksa
        // ders cümlesi (sayılan ≥ ROUND). Öteki dersler birebir.
        if ders?.kart.kalip == .akis {
            let tur = k["tur"]?.nesneDegeri?["cumle"]?.dizi
            let ana = (tur?.isEmpty == false ? tur : nil) ?? k["ders"]?.nesneDegeri?["cumle"]?.dizi ?? []
            // X63: okuma adı `etiket` · dağılım `onEtiket` (`SKCumleBicimi`); çözülmeyen ad «—», ham kod basılmaz.
            return ana.compactMap(SKCumleSatiri.init)
        }
        let ana = k["cumle"] ?? k["ders"]?.nesneDegeri?["cumle"]
        return ((ana?.dizi ?? []) + (k["bitis"]?.dizi ?? [])).compactMap(SKCumleSatiri.init)
    }

    @ViewBuilder
    private var seferBolumu: some View {
        // I-P09b: P09 rejimde CAMPAIGN · NET RESULT para satırı yok (puan sunucuda null); gold çipi pilot sırasıyla
        // `SKP09Karnesi` «Round close» bölümünde (d1 Z4).
        if !rejim {
            SKKarneSatiri(etiket: seferEtiketi, deger: seferDegeri.0, renk: seferDegeri.1, buyuk: true)
            if let puan = gecerliKarne?["puan"]?.sayi, puan.isFinite {
                SKKarneSatiri(etiket: AppLocale.t("sk.train.etiket.karne", value: "SCORECARD"),
                              deger: SKSayi.sayi(puan, hane: 0, dil: AppLocale.paraDili), renk: .rdlMetin)
            }
            if let gold = sefer.odul?.gold {
                HStack {
                    Spacer(minLength: 0)
                    SKParaCipi(deger: "+\(gold)", birim: .gold)
                }
            }
        }
    }

    /// KARAR 39: başlangıç 0 → seferin sayısı NET RESULT'tır, bakiye yok.
    private var seferEtiketi: String {
        let sefer = AppLocale.t("sk.train.etiket.sefer", value: "CAMPAIGN")
        guard self.sefer.baslangicP1x == 0 else { return sefer }
        return sefer + " · " + AppLocale.t("sk.train.etiket.net", value: "NET RESULT")
    }

    private var seferDegeri: (String, Color) {
        if sefer.baslangicP1x == 0 {
            return (SKTrainPara.pnl(sefer.bakiyeP1x), SKTrainPara.renk(sefer.bakiyeP1x))
        }
        return (SKTrainPara.metin(sefer.bakiyeP1x), .rdlMetin)
    }
}

/// Bir turun brüt → ücret → (funding) → net sırası.
struct SKTurSonucu: View {
    let tur: SKTrainTurDTO
    let net: Int
    /// Dersin `FEE` sabiti (0.001 → «%0,1»); pilot etiketi «ÜCRET · %0,1». Yoksa etiket «ÜCRET».
    var ucretOrani: Double? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            // I-P08b: P08 tasfiyesinde brüt = kartın PRICE LOSS satırı (aynı sayı) — ikinci kez yazılmaz.
            if let brut = tur.sonuc?.p1x("brutP1x"), tur.sonuc?["kapanis"]?.metinDegeri != "tasfiye" {
                SKKarneSatiri(etiket: AppLocale.t("sk.train.etiket.brut", value: "GROSS RESULT"),
                              deger: SKTrainPara.pnl(brut), renk: SKTrainPara.renk(brut))
            }
            // I-P08b d1 (Z2): P08 tasfiyesinde ücretler kartın EXIT FEE · OPEN FEE satırlarında — toplam üçüncü kez yazılmaz.
            if tur.sonuc?["kapanis"]?.metinDegeri != "tasfiye" {
                SKKarneSatiri(etiket: SKUcretSatiri.etiket(oran: ucretOrani), deger: SKUcretSatiri.deger(tur.ucretP1x), renk: SKUcretSatiri.renk(tur.ucretP1x))
            }
            if let funding = tur.sonuc?["funding"]?.nesneDegeri, let fNet = funding.p1x("netP1x") {
                SKKarneSatiri(etiket: SKFundingSatiri.etiket, deger: SKTrainPara.pnl(fNet), renk: SKTrainPara.renk(fNet))
            }
            // #548: üst blok SON TURUN netidir; altındaki sefer satırı girişler toplamıdır (NET RESULT) — ikisi ayrık etiketli.
            SKKarneSatiri(etiket: AppLocale.t("sk.train.etiket.sonTurNet", value: "LAST ROUND · NET RESULT"),
                          deger: SKTrainPara.pnl(net), renk: SKTrainPara.renk(net), buyuk: true)
        }
    }
}

/// Brüt → ÜCRET → net sırasının ücret satırı (X261 S18, TF 2017 elle deneme kare 26). Önce tutar ETİKETİN içindeydi
/// («ÜCRET · $2,50», değer sütunu boş) — aynı karnede öteki satırların değeri sağda. Rol emsali P08 karnesi
/// (`SKP08KarneSunum.kapanis`) ve pilot `P01-T024` kare 4 (`<dt>FEE · 0.1%</dt><dd class="dn">`): etikette ORAN, tutar
/// değer sütununda «−$2,50», zarar rengi (sıfırsa soluk). Oran bilinmiyorsa etiket «ÜCRET» (`sk.train.p12.ucret`;
/// yeni söz yok). Karne · kalıp karnesi (P01/P05/P03) · canlı sonuç · P05 canlı satırı bu TEK yoldan.
enum SKUcretSatiri {
    static func etiket(oran: Double? = nil) -> String {
        guard let oran else { return AppLocale.t("sk.train.p12.ucret", value: "FEE") }
        return String(format: AppLocale.t("sk.train.etiket.ucret", value: "FEE · %@"), SKSayi.bps(oran * 10_000, dil: AppLocale.paraDili))
    }
    static func deger(_ p1x: Int) -> String { SKP08KarneSunum.eksi(p1x, AppLocale.paraDili) }
    static func renk(_ p1x: Int) -> Color { SKP08KarneSunum.kayipRolu(p1x) == .zarar ? .rdlZarar : .rdlSoluk }
}

/// Etiket solda, değer sağda; tek satır sözleşmesi.
struct SKKarneSatiri: View {
    let etiket: String
    let deger: String?
    var renk: Color = .rdlMetin
    /// NET satırı büyük değer rolünde (`.buyukDeger`).
    var buyuk = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
            Text(verbatim: etiket)
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            Spacer(minLength: 0)
            if let deger {
                Text(verbatim: deger)
                    .rdlYazi(buyuk ? .buyukDeger : .satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(renk)
                    .skTekSatir()
            }
        }
    }
}

// MARK: - Öğretmen cümlesi

/// Şablon doldurma + tür biçimi (veri tipi `SKCumleSatiri` modellerde, `SKTrainModelleri.swift`).
extension SKCumleSatiri {
    /// Şablonu doldurur; şablon yoksa `nil` (satır çizilmez, uydurma cümle yok). `train:` anahtarı
    /// (KARAR 140) dersin şablonuna değil i18n kataloğuna gider: değerler sırayla `katalog`a; katalogda
    /// yoksa da `nil` (ders şablonuna düşmez).
    func metin(_ sablonlar: [String: String], dil: SKParaDili = AppLocale.paraDili,
               katalog: (String, [CVarArg]) -> String? = Self.katalogdan) -> String? {
        if let k = katalogAnahtari {
            guard let d = siraliDegerler else { return nil }
            if Self.cogulKatalog.contains(k) {
                // Çoğul katalog satırı (Server `index.json` `cogul` → `p1`): stringsdict `%2$#@n@` sayısı p1'in HAM değeri
                // (biçimli metin `%1$@`). Sayı değilse satır yok — çoğul yanlış biçimde basılmaz.
                guard let n = d.first?.deger.sayi else { return nil }
                return katalog(k, d.map { Self.bicim($0, dil: dil) } + [Int(n)])
            }
            return katalog(k, d.map { Self.bicim($0, dil: dil) })
        }
        guard var m = sablonlar[anahtar] else { return nil }
        for (ad, d) in degerler {
            m = m.replacingOccurrences(of: "{{" + ad + "}}", with: Self.bicim(d, dil: dil))
        }
        return m
    }

    /// Uygulama dilinin tablosu (`AppLocale`, TR sayı eki dahil); anahtar yoksa `nil` — anahtarın kendisi basılmaz.
    static func katalogdan(_ anahtar: String, _ args: [CVarArg]) -> String? {
        let sablon = AppLocale.t(anahtar)
        guard sablon != anahtar else { return nil }
        if cogulKatalog.contains(anahtar) { return AppLocale.cogul(tablo: nil, anahtar, args) }
        return TurkceSayiEki.bicimle(sablon, args, dil: AppLocale.code)
    }

    /// Server `index.json` `cogul` tablosundaki cümle anahtarları (`train:` öneki → `sk.train.`; sayı `p1`). Ayna
    /// stringsdict'e yazar (`ayna.py --i18n`); nöbet `sk_p12_karne_guard` bu kümenin Server tablosuyla aynı olduğunu ve n = 1 / > 1 dallarını sınar.
    static let cogulKatalog: Set<String> = ["sk.train.p12.cumle.izleniyor"]

    /// Türün rol kuralı (Server `sonuc.cumlesi.ts` başlığı); sayı sunucunun, `null` → «—». Kural saf blokta
    /// (`SKCumleBicimi`, CUMLE-BICIM:BAS…SON — `sk_p07_karne_guard` swiftc'de sınar); burada yalnız uygulamanın
    /// plan etiketi (`AppLocale`) ve süre biçimi (`SKM3Bicim`) bağlanır.
    static func bicim(_ d: Deger, dil: SKParaDili) -> String {
        SKCumleBicimi.metin(tur: d.tur, deger: d.deger, ondalik: d.ondalik, sinir: d.sinir, onEtiket: d.onEtiket, dil: dil,
                            planAdi: { p in
                                // S-P06: iki planlı kalıbın plan anahtarı (`now` · `spread`) → plan etiketi (ALL NOW · SPREAD);
                                // tanınmayan «—». Etiket `SKIkiPlan.ad` ile aynı anahtar (SKIkiPlan swiftc sınavlarında yok).
                                switch p {
                                case "now": return AppLocale.t("sk.train.ikiplan.simdi")
                                case "spread": return AppLocale.t("sk.train.ikiplan.parcali")
                                default: return nil
                                }
                            },
                            sure: { SKM3Bicim.gecen($0 / 1000) }, // Server `p05Cumleleri` gecikme: pilot `mmss` (aşağı)
                            etiketAdi: etiketAdi)
    }

    /// X63: `train:` i18n anahtarı (`etiket` değeri · `onEtiket`) → uygulama dilindeki ad (`sk.train.*`); öneksiz ya da
    /// katalogda yoksa `nil` → «—» (ham anahtar basılmaz). Server `zil.metni.ts › katalogMetni` eşi.
    static func etiketAdi(_ anahtar: String) -> String? {
        guard anahtar.hasPrefix(katalogOneki) else { return nil }
        let k = "sk.train." + anahtar.dropFirst(katalogOneki.count)
        let m = AppLocale.t(k)
        return m == k || m.isEmpty ? nil : m
    }
}

// CUMLE-BICIM:BAS
/// Cümle değerinin metni — Server `sonuc.cumlesi.ts` › `CUMLE_DEGER_TURLERI` + `CUMLE_SINIRLARI` (yalnız Foundation).
/// Bilinmeyen tür ya da sayı olmayan değer «—» (uydurma biçim yok); `sinir` değerin önüne AYNEN yazılır.
/// X63: `etiket` değeri `train:` i18n anahtarıdır → `etiketAdi`; `onEtiket` varsa «ad + boşluk + [sınır] + değer».
/// Ad çözülmezse (değer ya da ön ad) ham anahtar basılmaz, hücre «—».
enum SKCumleBicimi {
    static func metin(tur: String, deger: SKHamJSON, ondalik: Int, sinir: String?, onEtiket: String? = nil, dil: SKParaDili,
                      planAdi: (String) -> String?, sure: (Double) -> String,
                      etiketAdi: (String) -> String? = { _ in nil }) -> String {
        guard let govde = govde(tur: tur, deger: deger, ondalik: ondalik, dil: dil, planAdi: planAdi, sure: sure,
                                etiketAdi: etiketAdi) else { return "—" }
        guard let onEtiket else { return (sinir ?? "") + govde }
        guard let ad = etiketAdi(onEtiket) else { return "—" }
        return ad + " " + (sinir ?? "") + govde
    }

    private static func govde(tur: String, deger: SKHamJSON, ondalik: Int, dil: SKParaDili,
                              planAdi: (String) -> String?, sure: (Double) -> String,
                              etiketAdi: (String) -> String?) -> String? {
        if tur == "metin" || tur == "plan" || tur == "etiket" {
            guard case .metin(let m) = deger else { return nil }
            switch tur {
            case "metin": return m
            case "plan": return planAdi(m)
            default: return etiketAdi(m)
            }
        }
        guard case .sayi(let n) = deger, n.isFinite else { return nil }
        let h = max(0, ondalik)
        switch tur {
        case "para":  return Int(exactly: n.rounded()).map { SKSanalDolar.pnl(SKTrainPara.dolar($0), dil: dil) }
        case "tutar": return Int(exactly: n.rounded()).map { SKSanalDolar.metin(SKTrainPara.dolar($0), dil: dil) }
        case "fiyat": return SKSayi.fiyat(n, dil: dil, hane: h) // sunucunun `ondalik`ı (P06 ort. 2 · P04 değme 0)
        case "yuzde": return SKSayi.yuzdeIsaretsiz(n, dil: dil, hane: h)
        case "yuzdeIsaretli": return SKSayi.yuzde(n, dil: dil, hane: h)
        // S-P07: oran / sapma katı (pilot `CK.kx`) — EN `2.3x` · TR `2,3x` · `127x` (KARAR 62 c, sonda ASCII x).
        case "carpan": return SKSayi.carpan(n, dil: dil, hane: h...h)
        case "sure":  return sure(n)
        case "sayi", "kat", "r": return SKSayi.sayi(n, hane: h, dil: dil)
        default:      return nil
        }
    }
}
// CUMLE-BICIM:SON

/// Karnenin altında öğretmenin cümlesi — `.karakter` rolü (`SKKarakterSatiri`, KARAR 141); beş ders bu tek yoldan.
/// Geliş kuralı saf katmanda (`SKKarakterGelisi`): ilk dolu okumada `RDLMotion.reveal` tek geçiş (P02 bitince
/// 2,4 sn sonra); aynı gelişte metin yenilenirse ikinci animasyon yok.
struct SKOgretmenCumlesi: View {
    let satirlar: [SKCumleSatiri]
    let sablonlar: [String: String]
    let gelis: SKKarakterGelisi.Gelis
    /// Bu görünümün en son gösterdiği geliş kimliği.
    @State private var gorulen: String?
    @State private var gorunur = false
    /// KARAR 171 N1: kutu sayısı = pilottaki söz sayısı (biçimi karne verir).
    @Environment(\.skOgretmenSozBicimi) private var bicim

    var body: some View {
        let metinler = satirlar.compactMap { $0.metin(sablonlar) }
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            ForEach(Array(SKOgretmenSozu.kutular(metinler, bicim: bicim).enumerated()), id: \.offset) { _, k in
                SKKarakterSatiri(metin: k.metin, ikinci: k.soluk, paragraflar: k.paragraflar)
            }
        }
        .opacity(gorunur ? 1 : 0)
        .task(id: GelisAnahtari(kimlik: gelis.kimlik, dolu: !metinler.isEmpty)) {
            switch SKKarakterGelisi.karar(gorulen: gorulen, gelis: gelis, dolu: !metinler.isEmpty) {
            case .gizle:
                gorunur = false
            case .koru:
                gorunur = true
            case .goster(let gecikme):
                gorunur = false
                if gecikme > 0 { try? await Task.sleep(for: .seconds(gecikme)) } else { await Task.yield() }
                guard !Task.isCancelled else { return }
                RDLMotion.akici(RDLMotion.reveal) { gorunur = true }
                gorulen = gelis.kimlik
            }
        }
    }

    /// Görev kimliği: yeni geliş ya da cümlenin doluluğu değişince yeniden koşar (metin değişimi koşturmaz).
    private struct GelisAnahtari: Equatable {
        let kimlik: String
        let dolu: Bool
    }
}
