//
//  SKP12Parcalari.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P12 «Loss mirror / Kayıp aynası» kare 2–3 (I-P12a) · kalıp `tp-sl-tur`
//
//  ═══ NE (P12-PLAN §2 kare 2–3 · §2.1 · I-P12a kabulü) ═══════════════════════════════════════════════════════════════
//  Pilot P12-T067 kare 2 (TP/SL kartı + START + ŞİMDİ KAPAT / TUT + «Sonraki canlı işlemden kapanıyor…») ve kare 3 (tur
//  bileti + CANLI SONUÇ + «Son tur, sonrası»). `SKKalipTpSlTur` `.p12` kipi bu parçaları dizer; 375 pt ölçümü
//  (`SKP12aGenislikParcalari`) AYNI bileşenleri fikstürle çizer.
//    · `SKP12OnizlemeSatirlari` — tur öncesi: ZARAR DURDUR · 1 ATR · KÂR AL · 2R · SL'DEKİ RİSK · NET · ÜCRET · %0,1 · ATR 14.
//      Değerler önizlemenin `plan`ından (fiyat seviyesi; pilotun «−$d / +$2d» MESAFESİ sunucuda yok → istemci çıkarmaz, KARAR
//      61), yoksa «—».
//    · `SKP12Bileti` — açık tur: GİRİŞ · LONG · KÂR AL · 2R · ZARAR DURDUR · BÜYÜKLÜK · TUTMA (sunucunun `girisMs`inden,
//      saniyede bir; P01 tuşu emsali) + CANLI SONUÇ · NET (sunucunun `canli.acik.netP1x`i) + yol (AÇIK / KAPANIYOR) + not.
//    · `SKP12KararCifti` — ŞİMDİ KAPAT / TUT: AYNI bileşen (`SKAksiyonTusu`), aynı boy, aynı rol, aynı kilit (pilot D5-b);
//      TUT'un eylemi çağıranda boş (istek yok, durum yok) — yalnız basış haptiği (§3 ders 14). VoiceOver etiketleri P12
//      katalog anahtarından (`sk.train.p12.kapat.a11y` · `.tut.a11y`).
//    · `SKP12SonTurKarti` — «Son tur, sonrası»: karnenin `sonTur`u (son elle kapanan tur) → izleniyor · vardı · okunamadı ·
//      henüz yok.
//
//  ═══ HESAP YOK (§3.12 · KARAR 61 · `sk_train_guard` T1) ═══════════════════════════════════════════════════════════
//  Sayıların hepsi sunucunun (plan, K/Z, ATR, `sonra`). Gösterim istisnaları (P12 karnesi açık satırı emsali): TUTMA =
//  cihaz saati − sunucunun `girisMs`i; «sonra» süresi = sunucunun `sonraMs`i − turun `sonuc.t1`i (iki sunucu anı, ms → sn);
//  ÜCRET yüzdesi = ders sabiti `FEE` × 100 (birim çevrimi).
//
//  ═══ SAF KATMAN ═══════════════════════════════════════════════════════════════════════════════════════════════════
//  `P12A-SAF:BAS … P12A-SAF:SON` yalnız Foundation (nöbet `sk_p12_elle_guard` keser ve swiftc ile koşar).
//

import SwiftUI

// P12A-SAF:BAS
/// P12 kare 2–3'ün hâl tablosu — girdi sunucunun alanları, çıktı hâl. Görünüm sözü kendisi seçer.
enum SKP12Sunum {
    /// Açık turun hâli (ara hâller 3 · 4 · 5 · 6). Pilot `draw()` sırası: veri yok / kopuş önce, istek sonra.
    enum AcikHal: String, Equatable {
        /// Ara hâl 4: canlı fiyat taze, istek yok → ŞİMDİ KAPAT / TUT açık.
        case acik
        /// Ara hâl 6: `kapatIstegiMs` dolu, dolum bekleniyor.
        case kapaniyor
        /// Ara hâl 5: sunucunun canlısı yok ama istemcinin beslemesi canlı (kaçan işlemler kayıttan okunuyor).
        case kayitOkunuyor
        /// Ara hâl 3: veri yok (OFFLINE) ya da sunucu az önce 409 MARKET_OFFLINE dedi.
        case cevrimdisi
    }

    /// `canliVar` = sunucunun `gorunurDurum.canli`sı · `beslemeCanli` = istemcinin `SKTerminalBesleme.durum`u canlı (P11 d2
    /// Koşul 2) · `offlineCevap` = son ŞİMDİ KAPAT'a 409 MARKET_OFFLINE geldi ve yeni canlı fiyat henüz gelmedi.
    static func acikHal(kapatIstegiMs: Int?, canliVar: Bool, beslemeCanli: Bool, offlineCevap: Bool) -> AcikHal {
        if offlineCevap { return .cevrimdisi }
        if !canliVar { return beslemeCanli ? .kayitOkunuyor : .cevrimdisi }
        return kapatIstegiMs == nil ? .acik : .kapaniyor
    }

    /// ŞİMDİ KAPAT ve TUT'un TEK kilidi (pilot `canHand`: açık tur · istek yok · dolum yok · canlı; tuş meşgulken kapalı —
    /// tek dokunuşa tek istek). İki tuş bu değeri birlikte alır.
    static func ciftAcik(acikTur: Bool, hal: AcikHal, mesgul: Bool) -> Bool {
        acikTur && hal == .acik && !mesgul
    }

    /// Karar cevabı → kartın hata satırı. 409 ROUND_CLOSED dolumdan sonra gelen dokunuştur: hata DEĞİL, yenileme sinyali
    /// (oynatıcı seferi zaten yeniden okur; HAND sonucu çizilir — d1 K10). 409 MARKET_OFFLINE satır değil ara hâl 3'tür.
    enum KararCevabi: Equatable {
        case kabul
        case yenile
        case cevrimdisi
        case hata
    }

    static func kararCevabi(turKapali: Bool, fiyatYok: Bool, hataVar: Bool) -> KararCevabi {
        if !hataVar { return .kabul }
        if turKapali { return .yenile }
        if fiyatYok { return .cevrimdisi }
        return .hata
    }

    /// «Son tur, sonrası» (pilot `son3`): karnenin `sonTur`u (yalnız HAND) + turun kapanış anı `t1Ms` (süre için).
    enum SonTur: Equatable {
        case yok
        case izleniyor(i: Int, cikis: Double, tp: Double, sl: Double)
        case vardi(i: Int, cikis: Double, seviye: String, sureSn: Int?)
        case okunamadi(i: Int)
    }

    static func sonTur(i: Double?, res: String?, cikis: Double?, tp: Double?, sl: Double?, sonra: String?, sonraMs: Double?,
                       t1Ms: Double?) -> SonTur {
        guard res == "HAND", let i, i.isFinite, i >= 1 else { return .yok }
        let n = Int(i)
        switch sonra {
        case nil:
            guard let cikis, let tp, let sl else { return .yok }
            return .izleniyor(i: n, cikis: cikis, tp: tp, sl: sl)
        case "VOID"?:
            return .okunamadi(i: n)
        case "TP"?, "SL"?:
            guard let cikis else { return .yok }
            return .vardi(i: n, cikis: cikis, seviye: sonra!, sureSn: sonraSuresi(sonraMs: sonraMs, t1Ms: t1Ms))
        default:
            // Tanınmayan değer (KARAR 149): uydurma söz yok.
            return .yok
        }
    }

    /// İki sunucu anının farkı (ms → sn, aşağı yuvarlanır); biri yoksa ya da ters sıradaysa `nil` («—»).
    static func sonraSuresi(sonraMs: Double?, t1Ms: Double?) -> Int? {
        guard let a = sonraMs, let b = t1Ms, a.isFinite, b.isFinite, a >= b else { return nil }
        return Int(((a - b) / 1000).rounded(.down))
    }
}
// P12A-SAF:SON

// MARK: - Görünümler

/// Ortak biçim (birim çevirisi; hesap yok).
enum SKP12Bicim {
    static func fiyat(_ f: Double?) -> String { f.map { SKSanalDolar.fiyat($0, dil: AppLocale.paraDili) } ?? "—" }
    static func pnl(_ sent: Int) -> String { SKSanalDolar.pnl(Double(sent) / 100, dil: AppLocale.paraDili) }
    /// Ücret, kayıp yönünde (pilot `sg(-fee)`): EN «-$0.49».
    static func ucret(_ sent: Int) -> String { SKSanalDolar.pnl(-Double(sent) / 100, dil: AppLocale.paraDili) }
    static func sira(_ n: Int) -> String { SKSayi.sayi(Double(n), hane: 0, dil: AppLocale.paraDili) }
    /// TUTMA: sunucunun giriş anından geçen (sn; saf katman ms farkını aşağı çevirir — P01 tuşu kuralı).
    static func tutma(girisMs: Double, simdiMs: Double) -> String {
        SKM3Bicim.gecen(TimeInterval(SKP01Sunum.gecenSaniye(girisMs: girisMs, simdiMs: simdiMs)))
    }
    /// Kapanış yolu sözü (pilot `WAY`): TP · SL · HAND/ELLE; tanınmayan «—».
    static func yol(_ res: String?) -> String {
        switch res {
        case "TP": return "TP"
        case "SL": return "SL"
        case "HAND": return AppLocale.t("sk.train.p12.elle", value: "HAND")
        default: return "—"
        }
    }
    /// «sonra» süresi (sn, `SKP12Sunum.sonraSuresi`); yoksa «—».
    static func sonraSuresi(_ sn: Int?) -> String { sn.map { SKM3Bicim.gecen(TimeInterval($0)) } ?? "—" }
}

/// Kare 2 · tur öncesi TP/SL kartının satırları (`plan` yoksa «—»; OFFLINE / ATR yok satırı çağıranda).
struct SKP12OnizlemeSatirlari: View {
    let onizleme: SKTrainP12OnizlemeDTO?
    /// Ders sabitleri `FEE` (0.001) ve `ATRN` (14) — yalnız etiket.
    let fee: Double?
    let atrN: Double?

    var body: some View {
        let p = onizleme?.plan
        let dil = AppLocale.paraDili
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p12.stopAtr", value: "STOP · 1 ATR"), deger: SKP12Bicim.fiyat(p?.sl),
                             degerRengi: p == nil ? .rdlSoluk : SKTrainRolSunum.renk(.sl))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p12.karAl", value: "TAKE PROFIT · 2R"), deger: SKP12Bicim.fiyat(p?.tp),
                             degerRengi: p == nil ? .rdlSoluk : SKTrainRolSunum.renk(.tp))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p12.riskSl", value: "RISK AT SL · NET"),
                             deger: p.map { SKP12Bicim.pnl($0.stopNetP1x) } ?? "—",
                             degerRengi: p.map { SKTrainPara.renk($0.stopNetP1x) } ?? .rdlSoluk)
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p12.ucretYuzde",
                                                 fee.map { SKSayi.bps($0 * 10_000, dil: dil, hane: 0...1) } ?? "—"),
                             deger: p.map { "TP " + SKP12Bicim.ucret($0.ucretTpP1x) + " · SL " + SKP12Bicim.ucret($0.ucretSlP1x) } ?? "—",
                             degerRengi: p == nil ? .rdlSoluk : .rdlZarar)
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p02.kural.atr", atrN.map { SKSayi.sayi($0, hane: 0, dil: dil) } ?? "—"),
                             deger: onizleme?.atr.map { SKSayi.fark($0.deger, referans: onizleme?.canli?.fiyat ?? p?.giris, dil: dil) } ?? "—",
                             degerRengi: onizleme?.atr == nil ? .rdlSoluk : .rdlMetin)
        }
    }
}

/// Kare 3 · açık turun bileti + CANLI SONUÇ (bilet donar; TUTMA saniyede bir).
struct SKP12Bileti: View {
    let gorunur: SKTrainTpSlGorunurDurumu?
    let dolum: SKTrainDolumDTO?
    let hal: SKP12Sunum.AcikHal
    /// 375 ölçümü tek kare çizer: sabit an (ms). `nil` = cihaz saati.
    var sabitSimdiMs: Double? = nil

    var body: some View {
        let g = gorunur
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(verbatim: AppLocale.t("sk.train.p12.bilet", value: "Round ticket"))
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p12.girisLong", value: "ENTRY · LONG"), deger: SKP12Bicim.fiyat(g?.giris),
                             degerRengi: SKTrainRolSunum.renk(.giris))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p12.karAl", value: "TAKE PROFIT · 2R"), deger: SKP12Bicim.fiyat(g?.tp),
                             degerRengi: SKTrainRolSunum.renk(.tp))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p12.zararDurdur", value: "STOP LOSS"), deger: SKP12Bicim.fiyat(g?.sl),
                             degerRengi: SKTrainRolSunum.renk(.sl))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p12.buyukluk", value: "SIZE"), deger: dolum?.adetMetni ?? "—")
            tutmaSatiri(g?.girisMs)
            if let d = dolum {
                // X313 G27 (aynı rol): dolum ücreti DEĞER sütununda (X261 S18 `SKUcretSatiri`).
                SKKotasyonSatiri(etiket: SKUcretSatiri.etiket(), deger: SKUcretSatiri.deger(d.ucretP1x), degerRengi: SKUcretSatiri.renk(d.ucretP1x))
            }
            HStack(spacing: normalizeWidth(8)) {
                Text(verbatim: AppLocale.t("sk.train.p12.canliSonuc", value: "LIVE RESULT · NET"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                Spacer(minLength: normalizeWidth(8))
                Text(verbatim: hal == .kapaniyor ? AppLocale.t("sk.train.p12.yol.kapaniyor", value: "CLOSING")
                                                 : AppLocale.t("sk.train.p12.yol.acik", value: "OPEN"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
            let net = hal == .acik || hal == .kapaniyor ? g?.canli?.acik?.netP1x : nil
            Text(verbatim: net.map(SKP12Bicim.pnl) ?? "—")
                .rdlYazi(.buyukDeger)
                .monospacedDigit()
                .foregroundStyle(net.map { SKTrainPara.renk($0) } ?? .rdlSoluk)
                .skTekSatir()
            SKYuzeyDurumu(metin: Self.not(hal), renk: hal == .kapaniyor ? .rdlVurgu : .rdlSoluk)
        }
    }

    /// Notun sözü (pilot `t3not`): karar · kapanıyor · kayıttan okunuyor · veri yok.
    static func not(_ h: SKP12Sunum.AcikHal) -> String {
        switch h {
        case .acik: return AppLocale.t("sk.train.p12.kararNotu", value: "Close now or hold. Both are your call; the ledger only records the time.")
        case .kapaniyor: return AppLocale.t("sk.train.p12.kapaniyor", value: "Closing at the next live trade…")
        case .kayitOkunuyor: return AppLocale.t("sk.train.p12.kayitOkunuyor", value: "Missed trades are being read from the record.")
        case .cevrimdisi: return AppLocale.t("sk.train.p12.turBekler", value: "No data. The round waits; missed trades are read when data returns.")
        }
    }

    @ViewBuilder
    private func tutmaSatiri(_ girisMs: Double?) -> some View {
        let etiket = AppLocale.t("sk.train.p12.tutma", value: "HELD")
        if let girisMs, let an = sabitSimdiMs {
            SKKotasyonSatiri(etiket: etiket, deger: SKP12Bicim.tutma(girisMs: girisMs, simdiMs: an))
        } else if let girisMs {
            SKSayacTakvimi(CountdownSchedule(deadline: nil, saniyelik: true)) { an in
                SKKotasyonSatiri(etiket: etiket, deger: SKP12Bicim.tutma(girisMs: girisMs, simdiMs: an.date.timeIntervalSince1970 * 1000))
            }
        } else {
            SKKotasyonSatiri(etiket: etiket, deger: "—")
        }
    }
}

/// Kare 3 · son KAPANAN turun bileti (pilot `tk = S.last`, tur yokken): sunucunun `sonuc`u (entry · tp · sl · `sureS` · çıkış ·
/// brüt · ücret) + turun `netP1x`i + giriş dolumunun adedi. Rozet: HAND → «ELLE KAPANDI» (`p12.elleKapandi`); TP/SL → seviye
/// adı (pilotun «TP HIT» sözü Server kataloğunda yok — iOS'ta söz doğmaz, A4). Yol TP · SL · ELLE; not `p12.kapandi`.
struct SKP12KapananBilet: View {
    let sonuc: [String: SKHamJSON]
    let netP1x: Int
    let dolum: SKTrainDolumDTO?

    var body: some View {
        let res = sonuc["res"]?.metinDegeri
        let sureS = sonuc["sureS"]?.sayi
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(verbatim: AppLocale.t("sk.train.p12.bilet", value: "Round ticket"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                Spacer(minLength: normalizeWidth(8))
                SKRozet(metin: res == "HAND" ? AppLocale.t("sk.train.p12.elleKapandi", value: "HAND CLOSE") : SKP12Bicim.yol(res),
                        renk: SKTrainPara.renk(netP1x))
            }
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p12.girisLong", value: "ENTRY · LONG"), deger: SKP12Bicim.fiyat(sonuc["entry"]?.sayi),
                             degerRengi: SKTrainRolSunum.renk(.giris))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p12.karAl", value: "TAKE PROFIT · 2R"), deger: SKP12Bicim.fiyat(sonuc["tp"]?.sayi),
                             degerRengi: SKTrainRolSunum.renk(.tp))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p12.zararDurdur", value: "STOP LOSS"), deger: SKP12Bicim.fiyat(sonuc["sl"]?.sayi),
                             degerRengi: SKTrainRolSunum.renk(.sl))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p12.buyukluk", value: "SIZE"), deger: dolum?.adetMetni ?? "—")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p12.tutma", value: "HELD"), deger: sureS.map(SKM3Bicim.gecen) ?? "—")
            HStack(spacing: normalizeWidth(8)) {
                Text(verbatim: AppLocale.t("sk.train.p12.canliSonuc", value: "LIVE RESULT · NET"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                Spacer(minLength: normalizeWidth(8))
                Text(verbatim: SKP12Bicim.yol(res))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
            Text(verbatim: SKP12Bicim.pnl(netP1x))
                .rdlYazi(.buyukDeger)
                .monospacedDigit()
                .foregroundStyle(SKTrainPara.renk(netP1x))
                .skTekSatir()
            SKYuzeyDurumu(metin: AppLocale.t("sk.train.p12.kapandi", SKP12Bicim.fiyat(sonuc["cikis"]?.sayi),
                                             sonuc["brutP1x"]?.sayi.map { SKP12Bicim.pnl(Int($0)) } ?? "—",
                                             sonuc["ucretP1x"]?.sayi.map { SKP12Bicim.ucret(Int($0)) } ?? "—"))
        }
    }
}

/// ŞİMDİ KAPAT / TUT — AYNI bileşen iki kez: etiket, VoiceOver ve eylem dışında her parametre ortak (`ortak`), kilit tek değer.
struct SKP12KararCifti: View {
    let acik: Bool
    let kapat: () -> Void
    let tut: () -> Void

    var body: some View {
        HStack(spacing: normalizeWidth(8)) {
            ortak(etiket: AppLocale.t("sk.train.p12.kapat", value: "CLOSE NOW"),
                  vo: AppLocale.t("sk.train.p12.kapat.a11y", value: "Close now. Fills at the first live trade after your tap."),
                  eylem: kapat)
            ortak(etiket: AppLocale.t("sk.train.p12.tut", value: "HOLD"),
                  vo: AppLocale.t("sk.train.p12.tut.a11y", value: "Hold. The first trade at TP or SL closes the round."),
                  eylem: tut)
        }
    }

    /// İki tuşun TEK görünümü (pilot D5-b: aynı sınıf, aynı boy, aynı rol); basış haptiği çağıranda (iki tuşta aynı `karar`).
    private func ortak(etiket: String, vo: String, eylem: @escaping () -> Void) -> some View {
        SKAksiyonTusu(etiket: etiket, renk: .rdlVeri, bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44), acik: acik,
                      basisHaptigi: false, basildi: eylem)
            .accessibilityLabel(Text(verbatim: vo))
    }
}

/// «Son tur, sonrası» (pilot kare 3 `son3`): başlık + tek satır.
struct SKP12SonTurKarti: View {
    let son: SKP12Sunum.SonTur

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(verbatim: AppLocale.t("sk.train.p12.sonTur", value: "Last round, afterwards"))
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            Text(verbatim: Self.metin(son))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Self.renk(son))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    static func metin(_ s: SKP12Sunum.SonTur) -> String {
        switch s {
        case .yok:
            return AppLocale.t("sk.train.p12.elleYok", value: "No hand close yet.")
        case .izleniyor(let i, let cikis, let tp, let sl):
            return AppLocale.t("sk.train.p12.izleniyor", SKP12Bicim.sira(i), SKP12Bicim.fiyat(cikis), SKP12Bicim.fiyat(tp), SKP12Bicim.fiyat(sl))
        case .vardi(let i, let cikis, let seviye, let sure):
            return AppLocale.t("sk.train.p12.sonraVardi", SKP12Bicim.sira(i), SKP12Bicim.fiyat(cikis), seviye,
                               SKP12Bicim.sonraSuresi(sure))
        case .okunamadi(let i):
            return AppLocale.t("sk.train.p12.sonraOkunamadi", SKP12Bicim.sira(i))
        }
    }

    /// Pilot sınıfları: henüz yok soluk · izleniyor veri · TP amber (Train'in tek seviye tablosu) · SL zarar · okunamadı vurgu.
    static func renk(_ s: SKP12Sunum.SonTur) -> Color {
        switch s {
        case .yok: return .rdlSoluk
        case .izleniyor: return .rdlVeri
        // Train'in tek seviye tablosu (TP amber · SL zarar); tanınmayan soluk.
        case .vardi(_, _, let seviye, _): return SKTrainRolSunum.Seviye(rawValue: seviye.lowercased()).map(SKTrainRolSunum.renk) ?? .rdlSoluk
        case .okunamadi: return .rdlVurgu
        }
    }
}
