//
//  SKP18Parcalari.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P18 «Delta reading» parçaları (I-P18b ← Server S-P18-2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  `SKP18Sunum` — saf karar katmanı (görünüm yok): kendiliğinden kart açma kapısı, 2 sn kısa ritim (§3 ders 8),
//  kart durumunun sözü ve rengi, defter satırı, ölçü satırları. `SKP18FarkSeridi` — birikimli fark şeridi
//  (pilot kare 2–3: pencere başında 0, delikte kırık, «itiş yok» bandı). Şerit SwiftUI `Path`tır; grafik motoru
//  (tek WKWebView) yalnız fiyatı çizer.
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · KARAR 146) ═════════════════════════════
//  Okuma, dX, pX, alınan/satılan, ATR, isabet, deneme sayısı, bant sınırları sunucunun (`gorunurDurum`,
//  `p18Izleme`). İstemci yalnız biçimler ve yerleştirir. Pencere anı (W) da sunucunundur: istemci pencere başını
//  yalnız «bu pencereye kart açıldı mı» sorusu için kendi saatinden bölüştürür; kartın W'sini sunucu yazar.
//

import SwiftUI

// P18-SAF:BAS — saf kapı (Foundation + çekirdek `SKSayi` dışında bağımlılık yok; `sk_p18_akis_guard` D bunu swiftc'de derleyip sınar)
enum SKP18Kapi {
    /// Kapanış sonrası kısa ritmin süresi (pilot `DUE_MS` + kayıt payı; plan «kapanıştan sonraki 30 sn»).
    static let kisaRitimPayiMs = 30_000
    /// Kısa ritim adımı (sn).
    static let kisaRitim: Double = 2
    /// Ritmin üst sınırı (oynatıcının süren tur ritmi, P04 `tazelemeRitmi`).
    static let uzunRitim: Double = 15

    /// Oynatıcının bekleme süresi (sn) — kart «pencere sürüyor» ya da «kayıt bekleniyor» iken: kapanışa dek kapanış anına
    /// (en az 1, en çok 15 sn), kapanıştan sonraki 30 sn boyunca 2 sn. Öteki hâllerde `nil` (oynatıcının kendi ritmi).
    static func ritim(durum: SKTrainAkisKartDurumu?, W: Int?, winMs: Int?, simdiMs: Int) -> Double? {
        guard let durum, let W, let winMs, winMs > 0, durum == .PENCERE || durum == .KAYIT else { return nil }
        let kapanis = W + winMs
        if simdiMs < kapanis {
            return min(uzunRitim, max(1, Double(kapanis - simdiMs) / 1000))
        }
        return simdiMs - kapanis <= kisaRitimPayiMs ? kisaRitim : nil
    }

    /// İstemcinin bölüştürdüğü pencere başı (yalnız açma kapısı için; kartın W'si sunucunun).
    static func pencereBasi(simdiMs: Int, winMs: Int) -> Int {
        winMs > 0 ? (simdiMs / winMs) * winMs : simdiMs
    }

    /// Ekran açıkken kart kendiliğinden açılır mı (pilot H:558-570 · d1 E2): sefer açık · okuma düşmemiş · etkin kart yok ·
    /// bu pencerenin kartı yok · bu pencere bu ekranda denenmekte ya da bitmiş değil (409 yinelenmez; geçici sonuç
    /// `kartGeriCekilme` ile sınırlı yinelenir, 566).
    static func kartAcilir(seferAcik: Bool, okumaDustu: Bool, etkinVar: Bool, kartlarW: [Int], pencere: Int,
                           denenen: Set<Int>) -> Bool {
        seferAcik && !okumaDustu && !etkinVar && pencere > 0 && !kartlarW.contains(pencere) && !denenen.contains(pencere)
    }

    /// N1 (DENETIM-INIS-IP18): ağda düşen açılışın `Idempotency-Key`i hangi denemenin — eylem + o eylemin kartı. Yalnız aynı
    /// kapsamın yinelemesi aynı anahtarı taşır: kart düşünce sonraki seçim, seçim düşünce sonraki pencerenin kartı yeni anahtar
    /// alır (Server tekrarı anahtarla tanır; eski eylemin anahtarı yeni eylemi «tekrar» diye yutardı). `kart` → istemcinin
    /// gördüğü son kartın W'si (kart indiyse okuma onu getirir, kapsam değişir) · `sec` → çağrıdaki kartın W'si.
    static func idemKapsami(islem: String?, etkinW: Int?, sonW: Int?) -> String {
        switch islem {
        case "kart": return "kart:\(sonW ?? -1)"
        case "sec": return "sec:\(etkinW ?? -1)"
        default: return islem ?? ""
        }
    }

    /// Etkin kartın şeridi için sabit eksen (pencere başı W … son dakika).
    static func seritEkseni(W: Int, winMs: Int?) -> ClosedRange<Int>? {
        guard let winMs, winMs > 60_000 else { return nil }
        return W...(W + winMs - 60_000)
    }

    /// 566: aynı penceredeki kart denemesinin üst sınırı (ilk deneme + 3 yeniden deneme).
    static let kartDenemeTavani = 4

    /// 566: kendiliğinden kart geçici sonuçla döndüyse (`SKTrainHatasi.yinelenir`: ağ · istemde · 429 · eşzamanlı) aynı
    /// pencerede kaç saniye sonra yeniden denenir — `deneme` = bu pencerede yapılmış deneme sayısı; 2 · 4 · 8 sn, tavanda
    /// `nil` (pencere bırakılır, sonraki pencere yeniden dener). Kalıcı sonuç (kabul · 409 ret · sefer kapalı) `nil` (sel yok).
    static func kartGeriCekilme(yinelenir: Bool, deneme: Int) -> Double? {
        guard yinelenir, deneme >= 1, deneme < kartDenemeTavani else { return nil }
        return Double(1 << deneme)
    }

    /// X195: CUM. DELTA şeridinin noktaları. Kart PENCERE'deyken sunucunun `seri`si boştur (`akis.ts` `e.ol` yokken `[]`);
    /// o zaman kartın sembolünün nöbet şeridi (`serit` + `olusan`) kartın penceresine [W, W + WIN_MS) süzülür. İki seri
    /// aynı formül (pencere başından birikimli alınan − satılan), kapanışta kartın kendi `seri`sine sıçramasız geçilir.
    /// Kart yokken nöbetin bütün şeridi; kartın serisi geldiyse o.
    static func seritNoktalari(kart: (W: Int, durum: SKTrainAkisKartDurumu, seri: [SKTrainAkisSeritNoktasi])?, winMs: Int?,
                               serit: [SKTrainAkisSeritNoktasi], olusan: SKTrainAkisSeritNoktasi?) -> [SKTrainAkisSeritNoktasi] {
        let nobet = serit + (olusan.map { [$0] } ?? [])
        guard let k = kart else { return nobet }
        guard k.seri.isEmpty, k.durum == .PENCERE else { return k.seri }
        return nobet.filter { n in n.dakikaMs >= k.W && (winMs.map { n.dakikaMs < k.W + $0 } ?? true) }
    }

    /// X195: «This window» (oluşan dakika) satırı kart yokken ve kart PENCERE'deyken görünür; kayıt/çağrı/kilitte kartın
    /// kendi ölçüsü konuşur.
    static func buPencereGorunur(etkinDurum: SKTrainAkisKartDurumu?) -> Bool {
        etkinDurum == nil || etkinDurum == .PENCERE
    }

    // X200 (KARAR 155 · pilot P18-T095 :956/:564): çip HER AN dokunulur; seçim bir sonraki kendiliğinden kartın sembolüdür.
    // Grafik, şerit ve «This window» etkin kart varken kartın sembolünde kalır; çağrı açılınca seçim geri çekilmez (KARAR 155 b).

    /// Çipin üç hâli: `secili` dolu (kart varken kartın sembolü; yokken oyuncunun seçimi), `siradaki` çerçeve + NEXT rozeti
    /// (kart varken oyuncunun seçimi kartınkinden farklı), `bos`.
    enum CipHali: Equatable { case bos, secili, siradaki }

    static func cipHali(sembol: String, etkinSym: String?, secili: String?, ilk: String?) -> CipHali {
        guard let e = etkinSym else { return sembol == (secili ?? ilk) ? .secili : .bos }
        if sembol == e { return .secili }
        return secili.map { $0 == sembol && $0 != e } == true ? .siradaki : .bos
    }

    /// Dokunuş seçimi her an yazar (eski kural `etkin == nil` iken yazıyordu: kart her pencere açıldığından hep BTC).
    static func cipDokunusu(dokunulan: String) -> String { dokunulan }

    /// Grafiğin (ve şerit/«This window»ın) sembolü: etkin kart varken kartınki, yoksa oyuncunun seçimi, o da yoksa ilk sembol.
    static func grafikSembolu(etkinSym: String?, secili: String?, ilk: String?) -> String? { etkinSym ?? secili ?? ilk }

    /// Kendiliğinden kartın sembolü: oyuncunun seçimi; yoksa ilk sembol (etkin kart bunu değiştirmez).
    static func acmaSembolu(secili: String?, ilk: String?) -> String? { secili ?? ilk }

    // X211 (564 canlı gözlem b): DELTA · SHARE ölçü satırı SABİT hane — pilot P18-T095 her fark yüzdesini `pcS(dX*100,0)`
    // ile yazar (:778 · :790 · :811 · :826 · :833); eski `0...1` aynı rolde «−13%» ile «−10.6%»yı yan yana getiriyordu.
    static let farkHanesi = 0

    /// Fark payı (`dX`, 0…1 kesir) yüzde olarak, işaretli, sabit `farkHanesi` hanede: 0.106 → EN `+11%` · TR `+%11`.
    static func farkPayi(_ dX: Double, dil: SKParaDili) -> String {
        SKSayi.yuzde(dX * 100, dil: dil, hane: farkHanesi)
    }

    // X224 (KARAR 158 · pilot P18-T095 kare 2 `:115-134` · `:811`): oluşan pencerenin canlı ölçüsü (Server X223 `pencere`).

    /// Pencere ölçüsü bu pencerenin mi: sunucunun `pencere.W`si istemcinin bölüştürdüğü şimdiki pencere başına eşit (saat
    /// kurulmamışsa ya da pencere döndüyse eski ölçü «—»; pilot `liveWin` yalnız şimdiki pencere).
    static func pencereGecerli(_ W: Int?, simdiW: Int) -> Bool { W != nil && simdiW > 0 && W == simdiW }

    /// FİYAT · BİRİM (`pX`, ATR birimi): işaretli sabit 2 hane (pilot `sgn(pX,2)`; kilit ölçü kartıyla aynı kural); yoksa «—».
    static func fiyatBirimi(_ pX: Double?, dil: SKParaDili) -> String {
        guard let pX, pX.isFinite else { return "—" }
        return (pX > 0 ? "+" : "") + SKSayi.sayi(pX, hane: 2, dil: dil)
    }

    /// ALINAN / SATILAN (KARAR 158 a): adet kısa biçimi, hane çiftin büyüğünden (`SKSayi.kisaAdetCifti`) — kilit ölçü kartı ve
    /// «This window» aynı kuraldan.
    static func alinanSatilan(_ a: Double, _ s: Double, dil: SKParaDili) -> String {
        let c = SKSayi.kisaAdetCifti(a, s, dil: dil)
        return c.0 + " / " + c.1
    }

    /// Çipin 2. satırı (pilot `:811`): çağrısı açık coinde «CALL», yoksa oluşan pencerenin `dX`i, o da yoksa «—».
    enum CipAlti: Equatable { case cagri, fark(Double), yok }

    static func cipAlti(sembol: String, cagriSym: String?, dX: Double?) -> CipAlti {
        if let c = cagriSym, c == sembol { return .cagri }
        return dX.map { .fark($0) } ?? .yok
    }

    // X210 (KARAR 155 b ruhu: oyuncunun seçimi kendiliğinden silinmez · 564 canlı gözlem a): SIRADAKİ seçimi uygulama yeniden
    // açılınca da sefer sürdükçe korunur. Train'de sefer-yerel kayıt emsali yok → en dar hâli: TEK yuva yerel kayıt
    // `"<seferId>|<sembol>"`; aynı sefer kapanınca silinir; kayıt yoksa (ya da başka seferinse) bugünkü davranış (`nil`).

    /// Yerel kaydın (UserDefaults) anahtarı.
    static let secimAnahtari = "SKKalipAkis.siradakiSecim"

    /// Kaydın değeri: seçimin hangi sefere ait olduğu + sembol.
    static func secimKaydi(seferId: String, sembol: String) -> String { seferId + "|" + sembol }

    private static func ayir(_ kayit: String) -> (sefer: String, sembol: String)? {
        guard let i = kayit.lastIndex(of: "|") else { return nil }
        let (s, y) = (String(kayit[..<i]), String(kayit[kayit.index(after: i)...]))
        return s.isEmpty || y.isEmpty ? nil : (s, y)
    }

    /// Açılışta geri okunan seçim: yalnız AYNI sefer açıkken ve sembol dersin `SYMS`indense; yoksa `nil` (bugünkü davranış).
    static func kayitliSecim(_ kayit: String?, seferId: String, seferAcik: Bool, semboller: [String]) -> String? {
        guard seferAcik, let k = kayit.flatMap(ayir), k.sefer == seferId, semboller.contains(k.sembol) else { return nil }
        return k.sembol
    }

    /// Kayıt silinir mi: bu seferin kaydıysa ve sefer artık açık değilse; okunamayan kayıt da temizlenir. Başka seferin
    /// kaydına dokunulmaz (yeni seçim tek yuvayı zaten ezer).
    static func secimKaydiSilinir(_ kayit: String?, seferId: String, seferAcik: Bool) -> Bool {
        guard let kayit else { return false }
        guard let k = ayir(kayit) else { return true }
        return !seferAcik && k.sefer == seferId
    }
}
// P18-SAF:SON

/// X210: SIRADAKİ seçiminin tek yuva yerel kaydına (UserDefaults) TEK erişim yeri; kural `SKP18Kapi`. Ekran (`SKKalipAkis`) okur ve
/// yazar; sefer bitince oyuncu kalıbı değil karneyi gördüğünden silme hem ekranda hem `SKP18Karnesi`nde çağrılır.
enum SKP18SecimKaydi {
    static func oku(seferId: String, seferAcik: Bool, semboller: [String]) -> String? {
        SKP18Kapi.kayitliSecim(UserDefaults.standard.string(forKey: SKP18Kapi.secimAnahtari), seferId: seferId,
                               seferAcik: seferAcik, semboller: semboller)
    }

    static func yaz(seferId: String, sembol: String) {
        UserDefaults.standard.set(SKP18Kapi.secimKaydi(seferId: seferId, sembol: sembol), forKey: SKP18Kapi.secimAnahtari)
    }

    static func temizle(seferId: String, seferAcik: Bool) {
        let d = UserDefaults.standard
        if SKP18Kapi.secimKaydiSilinir(d.string(forKey: SKP18Kapi.secimAnahtari), seferId: seferId, seferAcik: seferAcik) {
            d.removeObject(forKey: SKP18Kapi.secimAnahtari)
        }
    }
}

enum SKP18Sunum {

    // MARK: Söz

    /// Pencere saati — cihazın yerel saati `HH:mm` (pilot «WINDOW 14:15»). 566 · KARAR 16: oyuncu kendi saatini görür;
    /// pencereler sunucuda UTC'ye çapalı kalır (W sunucunun), yalnız gösterim yereldir. Satır «UTC» yazmaz.
    static func saat(_ ms: Int, saatDilimi: TimeZone = .current) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = saatDilimi
        f.dateFormat = "HH:mm"
        return f.string(from: Date(timeIntervalSince1970: TimeInterval(ms) / 1000))
    }

    /// «WINDOW 14:15 · BTC».
    static func pencereSozu(W: Int, sym: String) -> String {
        AppLocale.t("sk.train.p18.pencere", saat(W)) + " · " + kisa(sym)
    }

    /// `BTCUSDT` → `BTC`.
    static func kisa(_ sym: String) -> String {
        let t = SKTerminalBeslemeSaati.temizle(sym)
        return t.hasSuffix("USDT") ? String(t.dropLast(4)) : t
    }

    /// Okumanın adı — yalnız sunucunun anahtarı; bilinmeyen okuma «—».
    static func okumaAdi(_ o: SKTrainAkisOkuma?) -> String {
        guard let a = o?.anahtar else { return "—" }
        return AppLocale.t(a, value: "—")
    }

    enum Rol: Equatable { case vurgu, amber, veri, zarar, soluk, metin, kazanc }

    static func renk(_ r: Rol) -> Color {
        switch r {
        case .vurgu: return .rdlVurgu
        case .amber: return .rdlAmber
        case .veri: return .rdlVeri
        case .zarar: return .rdlZarar
        case .soluk: return .rdlSoluk
        case .metin: return .rdlMetin
        case .kazanc: return .rdlKazanc
        }
    }

    /// Etkin kartın rozeti (ara hâl 5–7). #435: `cagriKapandi` (kartın tuş kapısı) → çağrı «AÇIK» denmez, soluk WAITING
    /// (Server `train:durum.bekliyor`; P03 / P16 kapalı çağrı rozetiyle aynı rol).
    static func rozetSozu(_ d: SKTrainAkisKartDurumu, cagriKapandi: Bool) -> (metin: String, rol: Rol, nokta: Bool)? {
        switch d {
        case .CAGRI where cagriKapandi: return (AppLocale.t("sk.train.durum.bekliyor", value: "WAITING"), .soluk, false)
        case .PENCERE: return (AppLocale.t("sk.train.p18.pencereSuruyor", value: "WINDOW RUNNING"), .soluk, true)
        case .KAYIT: return (AppLocale.t("sk.train.p15.kayitBekleniyor", value: "AWAITING RECORD"), .soluk, false)
        case .CAGRI: return (AppLocale.t("sk.train.p18.cagriAcik", value: "CALL OPEN"), .amber, true)
        case .KILITLI, .SECILMEDI, .VOID, .bilinmeyen: return nil
        }
    }

    /// Defter satırının sağ sözü ve rolü (pilot kare 4: VOID · KAYIT BEKLENİYOR · ÇAĞRI AÇIK · okuma + İSABET/ISKA ·
    /// SEÇİLMEDİ). Okuma ve isabet yalnız terminal kartta gelir.
    static func defterSozu(_ k: SKTrainAkisDefterSatiri, cagriKapandi: Bool) -> (metin: String, rol: Rol) {
        switch k.durum {
        case .CAGRI where cagriKapandi: return (AppLocale.t("sk.train.durum.bekliyor", value: "WAITING"), .soluk)  // #435 rozetle aynı
        case .PENCERE: return (AppLocale.t("sk.train.p18.pencereSuruyor", value: "WINDOW RUNNING"), .soluk)
        case .KAYIT: return (AppLocale.t("sk.train.p15.kayitBekleniyor", value: "AWAITING RECORD"), .soluk)
        case .CAGRI: return (AppLocale.t("sk.train.p18.cagriAcik", value: "CALL OPEN"), .amber)
        case .SECILMEDI: return (AppLocale.t("sk.train.p03.secilmedi", value: "NOT PICKED"), .soluk)
        // «VOID · NO DATA» yalnız nodata'nın sözü; offline VOID'e «veri yok» denmez (375 karesi) → çıplak VOID, neden dipnotta.
        case .VOID: return (k.voidNeden == .nodata ? AppLocale.t("sk.train.durum.void", value: "VOID · NO DATA")
                                                   : AppLocale.t("sk.train.p12.void", value: "VOID"), .soluk)
        case .bilinmeyen: return ("—", .soluk)
        case .KILITLI:
            let ad = okumaAdi(k.secim)
            guard let isabet = k.isabet else { return (ad, .metin) }
            let sonuc = isabet ? AppLocale.t("sk.train.p10.isabet", value: "HIT") : AppLocale.t("sk.train.p10.iska", value: "MISS")
            return (ad + " · " + sonuc, isabet ? .kazanc : .zarar)  // X102: okumanın sonucu `kazanc` (P10 emsali)
        }
    }

    /// VOID dipnotu (nedenine göre tek cümle; neden yoksa genel VOID satırı).
    static func voidDipnotu(_ n: SKTrainAkisVoidNedeni?) -> String {
        switch n {
        case .nodata?: return AppLocale.t("sk.train.p18.void.nodata",
                                          value: "VOID: the exchange record for its trades never came; the strip stays broken. No score.")
        case .offline?: return AppLocale.t("sk.train.p18.void.offline",
                                           value: "VOID: the live feed was down, so the call could not be timed. No score.")
        case .bilinmeyen?, nil: return AppLocale.t("sk.train.durum.void", value: "VOID · NO DATA")
        }
    }

    /// «Bands: flat < 0.3 units · no push < 10%» — ders sabitleri `P_FLAT` (aralık birimi) · `D_FLAT` (pay).
    static func bantSozu(pFlat: Double?, dFlat: Double?, dil: SKParaDili) -> String? {
        guard let pFlat, let dFlat else { return nil }
        return AppLocale.t("sk.train.p18.bant", SKSayi.sayi(pFlat, hane: 0...2, dil: dil), SKSayi.sayi(dFlat * 100, hane: 0...1, dil: dil))
    }

    /// Kilit sonrası ölçü satırları (sunucunun `ol`u).
    struct OlcuSatirlari: Equatable {
        let fiyat: String
        let fark: String
        let alinanSatilan: String
        let atr: String
    }

    static func olcuSatirlari(_ o: SKTrainAkisOlcu, dil: SKParaDili) -> OlcuSatirlari {
        OlcuSatirlari(fiyat: SKP18Kapi.fiyatBirimi(o.pX, dil: dil),
                      fark: SKP18Kapi.farkPayi(o.dX, dil: dil),
                      alinanSatilan: SKP18Kapi.alinanSatilan(o.alinan, o.satilan, dil: dil),
                      atr: SKSayi.fiyat(o.atr, dil: dil, hane: 2))
    }
}

// MARK: - Üçlü (X224 · pilot :118-124)

/// RANGE UNIT (veri) · PRICE · WINDOW VOL. (veri), büyük değer — P16 üçlüsünün görünümü (aynı rol, `SKP16Uclusu`): ATR sunucunun
/// (fiyat hanesiyle, `SKSayi.fark`), fiyat canlı tik (`SKSanalDolar.fiyat`), hacim oluşan pencerenin (`SKSayi.kisaAdet`); yoksa «—».
struct SKP18Uclusu: View {
    let atr: Double?
    let fiyat: Double?
    let hacim: Double?

    var body: some View {
        let dil = AppLocale.paraDili
        HStack(alignment: .top, spacing: normalizeWidth(6)) {
            kolon(AppLocale.t("sk.train.p16.aralikBirim", value: "RANGE UNIT"), atr.map { SKSayi.fark($0, referans: fiyat, dil: dil) }, .rdlVeri)
            kolon(AppLocale.t("sk.train.p15.fiyat", value: "PRICE"), fiyat.map { SKSanalDolar.fiyat($0, dil: dil) }, .rdlMetin)
            kolon(AppLocale.t("sk.train.p18.pencereHacmi", value: "WINDOW VOL."), hacim.map { SKSayi.kisaAdet($0, dil: dil) }, .rdlVeri)
        }
    }

    private func kolon(_ etiket: String, _ deger: String?, _ renk: Color) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            Text(verbatim: etiket)
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            Text(verbatim: deger ?? "—")
                .rdlYazi(.buyukDeger)
                .monospacedDigit()
                .foregroundStyle(deger == nil ? Color.rdlSoluk : renk)
                .skTekSatir()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Fark şeridi (S8 · pilot kare 2–3)

/// Birikimli fark: dakika başına bir nokta, pencere başında 0, delikte (`birikimli` nil) çizgi kırılır. `bant` = sunucunun
/// «itiş yok» bandı (kilitten önce gelir); `eksen` verilmezse noktaların kendi aralığı. Animasyon yok (Reduce Motion
/// gereksiz; her tazelemede yeniden çizilir).
struct SKP18FarkSeridi: View {
    let noktalar: [SKTrainAkisSeritNoktasi]
    var bant: (alt: Double, ust: Double)? = nil
    var eksen: ClosedRange<Int>? = nil
    /// Ders sabiti `WIN_MS`: pencere başında çizgi yeni parça açar (nöbetin ardışık pencereleri birbirine bağlanmaz).
    var winMs: Int? = nil
    /// Sağ üst söz: DOLUYOR (pencere sürüyor) · KESİK (delik var) · `nil`.
    var durum: String? = nil

    static let yukseklik: CGFloat = normalizeHeight(64)

    private var kesik: Bool { noktalar.contains { $0.birikimli == nil } }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(AppLocale.t("sk.train.p18.birikimliFark", value: "CUM. DELTA"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                Spacer(minLength: normalizeWidth(8))
                if let s = durum ?? (kesik ? AppLocale.t("sk.train.p18.kesik", value: "BREAK") : nil) {
                    Text(verbatim: s)
                        .rdlYazi(.etiket)
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                }
            }
            Canvas { ctx, boyut in
                cizim(ctx, boyut)
            }
            .frame(height: Self.yukseklik)
            .background(Color.rdlGirdi.opacity(0.5), in: RoundedRectangle(cornerRadius: normalize(6)))
            .accessibilityHidden(true)
        }
    }

    private func cizim(_ ctx: GraphicsContext, _ boyut: CGSize) {
        let degerler = noktalar.compactMap(\.birikimli) + [bant?.alt, bant?.ust].compactMap { $0 } + [0]
        let tavan = max(degerler.map(\.magnitude).max() ?? 0, .leastNonzeroMagnitude) * 1.1
        let ilk = eksen?.lowerBound ?? noktalar.map(\.dakikaMs).min() ?? 0
        let son = eksen?.upperBound ?? noktalar.map(\.dakikaMs).max() ?? ilk
        let pay = normalizeWidth(6)
        let genislik = max(1, boyut.width - 2 * pay)
        func x(_ ms: Int) -> CGFloat { pay + genislik * CGFloat(son > ilk ? Double(ms - ilk) / Double(son - ilk) : 0) }
        func y(_ v: Double) -> CGFloat { boyut.height / 2 - CGFloat(v / tavan) * (boyut.height / 2 - normalizeHeight(4)) }

        if let b = bant {
            let ust = y(max(b.alt, b.ust)), alt = y(min(b.alt, b.ust))
            ctx.fill(Path(CGRect(x: 0, y: ust, width: boyut.width, height: max(1, alt - ust))), with: .color(Color.rdlSoluk.opacity(0.12)))
        }
        var sifir = Path()
        sifir.move(to: CGPoint(x: 0, y: y(0)))
        sifir.addLine(to: CGPoint(x: boyut.width, y: y(0)))
        ctx.stroke(sifir, with: .color(Color.rdlCizgi), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))

        var yol = Path()
        var acik = false
        var oncekiMs: Int?
        for n in noktalar.sorted(by: { $0.dakikaMs < $1.dakikaMs }) {
            guard let v = n.birikimli else {
                acik = false
                oncekiMs = nil
                continue
            }
            let p = CGPoint(x: x(n.dakikaMs), y: y(v))
            // Pencere başı (birikimli 0'dan başlar) yeni parça açar; dakika atlaması da (delik) çizgiyi kırar.
            let pencereBasi = winMs.map { $0 > 0 && n.dakikaMs % $0 == 0 } ?? false
            if acik, let o = oncekiMs, n.dakikaMs - o <= 60_000, !pencereBasi {
                yol.addLine(to: p)
            } else {
                yol.move(to: p)
            }
            acik = true
            oncekiMs = n.dakikaMs
        }
        ctx.stroke(yol, with: .color(Color.rdlVurgu), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
    }
}
