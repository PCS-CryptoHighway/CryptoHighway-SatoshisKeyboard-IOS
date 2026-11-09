//
//  SKP17Parcalari.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P17 «Accept or reject / Kabul ve ret» parçaları (I-P17a · P17-PLAN §2 kare 2–3)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  P17 oyun ekranının saf katmanı (pilot `P17-T110` :96-125 kare 2 · :536-600 render · :602-651 kare 3):
//   · PANEL KİPİ — ÇEVRİMDIŞI · kayıt bekleniyor · taslak kartı (KABUL · RET · YENİDEN) · kilit nedeni (HAZIR_DEGIL ·
//     TUR_DOLU · MAXZ) · boş tur ipucu («n OF 3 SLOTS FREE»).
//   · BÖLGE LİSTESİ — açıklar önce (n sırası), sonra sonuçlananlar (son önce), en çok 3; durum hücresi (uzaklık ·
//     PUANLANIYOR n/K · sonuç rozeti).
//   · ODAK — puanlanan › son sonuçlanan › en yakın bekleyen (pilot `focusZone` :608-612).
//   · OKUMA SATIRLARI — OKUMAN · FİTİL PAYI · GÖVDE KAPANIŞI 1SA · 4SA · 5 GÜNDE ZİYARET (pilot `readDl` :614-620).
//   · DURUM SÖZÜ VE ROLÜ — held DÖNDÜ (`p17.durum.held`, veri) · broken GEÇTİ (`p17.durum.broken`, zarar); öteki beşi P04'ün
//     anahtarı ve rolü (aynı ham değer, aynı rol; plan §4 S7). DOĞRU/YANLIŞ ayrı rozet (`p09.dogru` · `p09.yanlis`).
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · T1) ════════════════════════════════════
//  Bant y0–y1, taraf, ATR, kilit ölçüleri (fitil · gövde · ziyaret), uzaklık, kenardan geri hareket, dönme eşiği, geçme
//  kapanışı, puanlanan kapanış, doğru/yanlış, sayaçlar, kilit nedeni, taslağın kıstırılmış aralığı ve ret nedeni — HEPSİ
//  sunucunun (`gorunurDurum` · `GET /sefer/:id/onizleme`). Tek birim çevirisi: fitil payı 0–1 → % (`fitil`, P10
//  `isabetOrani` emsali). MUM n/K yalnız çizim kıstırması (pilot `min(closes6+1,K)`, P16 M7 emsali) — ölçü değil.
//  Orkestra N1: «ATR(14)» başlığı `gorunurDurum.atr`; o null ise önizlemenin `atr`ı (`atrBaslik`); istemci ATR hesaplamaz.
//  Kural saf katmanda (`SKP17Sunum`, Foundation; `P17-SAF:BAS…SON`): nöbet `sk_p17_kabul_ret_guard` bu bloğu kesip
//  swiftc'de Server'ın kendi şemasından geçmiş fikstürle sınar.
//
//  ═══ SES ══════════════════════════════════════════════════════════════════
//  KABUL · RET karar tuşudur: basış oynatıcıda `action`·`.light`, kabul edilen kilit `tradeOpen`·`.medium` bir kez
//  (`SKDersOynatici.turAc`, P04 kilidiyle aynı rol). YENİDEN yerel, istek ve ses yok. Bileşen haptiği kapalı (tek profil).
//

import SwiftUI

// P17-SAF:BAS

enum SKP17Sunum {
    /// Sunucunun kilit ölçüsü (`SKTrainKabulRetOlcu` aynası): fitil 0–1 ya da `nil` («—»).
    struct Olcu: Equatable {
        let fitil: Double?
        let govde1: Int
        let govde4: Int
        let ziyaret: Int
    }

    /// Sunucunun bölgesi (`SKTrainKabulRetGorunurDurumu.Bolge` aynası; ham durum kodu `BOLGE_DURUMLARI`).
    struct Bolge: Equatable {
        let id: String
        let n: Int
        /// `S` destek · `R` direnç.
        let side: String
        /// wait · eval · held · broken · flat · expired · void.
        let st: String
        /// KABUL · RET; bilinmeyen okuma `nil` (söz yok, «—»).
        let okuma: String?
        let y0: Double
        let y1: Double
        let ol: Olcu
        let lockT: Double
        let lockP: Double
        let touchT: Double?
        let touchP: Double?
        let resT: Double?
        let closes: Int?
        let bestAtr: Double?
        let uzaklikAtr: Double?
        let uzaklikFiyat: Double?
        let tutmaEsigi: Double
        let kirilmaKapanisi: Double
        let puanMumu: Int
        let dogru: Bool?
    }

    enum Rol: String, Equatable { case soluk, amber, veri, metin, zarar, kazanc }

    // MARK: Durum (Server `BOLGE_DURUMLARI`; pilot `isAct` · `isTested`)

    static func aktif(_ st: String) -> Bool { st == "wait" || st == "eval" }
    static func sinanmis(_ st: String) -> Bool { st == "held" || st == "broken" || st == "flat" }

    /// Durum sözü — (anahtar, EN varsayılanı). held · broken P17'nin (DÖNDÜ · GEÇTİ); öteki beşi P04'ün aynı rol sözü.
    static func durumAnahtari(_ st: String) -> (String, String) {
        switch st {
        case "wait": return ("sk.train.durum.bekliyor", "WAITING")
        case "eval": return ("sk.train.p04.durum.eval", "SCORING")
        case "held": return ("sk.train.p17.durum.held", "TURNED")
        case "broken": return ("sk.train.p17.durum.broken", "THROUGH")
        case "flat": return ("sk.train.p04.durum.flat", "NO REACTION")
        case "expired": return ("sk.train.p04.durum.expired", "NOT TESTED")
        default: return ("sk.train.p04.durum.void", "VOID · NO DATA")
        }
    }

    /// Durumun rolü = P04 tablosu (`SKTrainBolgeDurumu.rol`, 536-i): bekleyen/tepkisiz/sınanmadı/VOID soluk · puanlanan
    /// amber · DÖNDÜ veri · GEÇTİ zarar (plan §4 S7: renk piyasayı söyler, ✓/✗ okumayı).
    static func durumRolu(_ st: String) -> Rol {
        switch st {
        case "eval": return .amber
        case "held": return .veri
        case "broken": return .zarar
        default: return .soluk
        }
    }

    /// DOĞRU / YANLIŞ rozeti — yalnız sunucu `dogru` yazdıysa (P09 ortak sözü).
    static func dogruAnahtari(_ dogru: Bool?) -> (String, String)? {
        guard let d = dogru else { return nil }
        return d ? ("sk.train.p09.dogru", "RIGHT") : ("sk.train.p09.yanlis", "WRONG")
    }

    /// X102 · plan §4 S7: okumanın sonucu `kazanc` (P09/P10/P16 karnesiyle aynı rol), piyasanın sonucu (DÖNDÜ) `veri`.
    static func dogruRolu(_ dogru: Bool) -> Rol { dogru ? .kazanc : .zarar }

    /// Tostun kuyruğu (pilot `toast` :597-598 · d2 Q5): sunucunun `dogru`sundan; `nil`de kuyruk yok.
    static func kuyrukAnahtari(_ dogru: Bool?) -> (String, String)? {
        guard let d = dogru else { return nil }
        return d ? ("sk.train.p17.olay.dogru", "Your read was right.") : ("sk.train.p17.olay.yanlis", "Your read was wrong.")
    }

    /// Okumanın sözü (`p17.okuma.<kod>`); bilinmeyen «—».
    static func okumaAnahtari(_ okuma: String?) -> (String, String)? {
        switch okuma {
        case "KABUL": return ("sk.train.p17.okuma.KABUL", "ACCEPTED")
        case "RET": return ("sk.train.p17.okuma.RET", "REJECTED")
        default: return nil
        }
    }

    // MARK: Biçim

    /// Pilot `zname`: taraf + seferdeki sıra («S1» · «R2») — sunucunun iki alanı yan yana.
    static func ad(side: String, n: Int) -> String { side + "\(n)" }

    /// «$97,150 – $97,421» (P04 bölge satırıyla aynı biçim).
    static func aralik(_ y0: Double, _ y1: Double, dil: SKParaDili) -> String {
        SKSanalDolar.fiyat(y0, dil: dil) + " – " + SKSanalDolar.fiyat(y1, dil: dil)
    }

    /// Fitil payı: sunucunun 0–1 oranı → % (TEK birim çevirisi; pilot `wickTxt` `CK.yuzde(wick*100,0)`); `nil` ya da
    /// aralık dışı «—».
    static func fitil(_ f: Double?, dil: SKParaDili) -> String {
        guard let f, f.isFinite, f >= 0, f <= 1 else { return "—" }
        return SKSayi.yuzdeIsaretsiz(f * 100, dil: dil, hane: 0)
    }

    /// GÖVDE KAPANIŞI «1sa · 4sa» (pilot `bodyC+' · '+bodyC4`).
    static func govde(_ g1: Int, _ g4: Int, dil: SKParaDili) -> String {
        SKSayi.sayi(Double(g1), hane: 0, dil: dil) + " · " + SKSayi.sayi(Double(g4), hane: 0, dil: dil)
    }

    static func ziyaret(_ n: Int, dil: SKParaDili) -> String { SKSayi.sayi(Double(n), hane: 0, dil: dil) }

    /// İLK DEĞMEYE UZAKLIK «2,01 ATR · $830» — sunucunun iki sayısı (pilot :629 `fmt(g/atr,2)+' ATR · $'+f0(g)`: fiyat farkı tam
    /// dolar); yoksa «—».
    static func uzaklik(atr: Double?, fiyat: Double?, dil: SKParaDili) -> String {
        guard let a = atr, let f = fiyat, a.isFinite, f.isFinite else { return "—" }
        return SKSayi.sayi(a, hane: 2, dil: dil) + " ATR · " + SKSayi.fiyat(f, dil: dil, hane: 0)
    }

    /// KENARDAN GERİ HAREKET «0,29 / 1,00 ATR» — sunucunun `bestAtr`ı, dersin `AWAY`i (P04 odak kartıyla aynı yazım).
    static func geriHareket(bestAtr: Double?, away: Double?, dil: SKParaDili) -> String {
        (bestAtr.map { SKSayi.sayi($0, hane: 2, dil: dil) } ?? "—") + " / " + (away.map { SKSayi.sayi($0, hane: 2, dil: dil) } ?? "—") + " ATR"
    }

    /// MUM n/K (pilot :571 · :634): puanlananda okunan mum `closes + 1`, sonuçlananda `closes`; K'de kıstırılır (çizim
    /// güvenliği, sunucu K'den fazla okumaz). Bekleyen/sınanmadı/VOID → `nil` (satır yok).
    static func mum(st: String, closes: Int?, k: Int) -> Int? {
        let tavan = max(k, 1)
        if st == "eval" { return min(max(closes ?? 0, 0) + 1, tavan) }
        if sinanmis(st) { return min(max(closes ?? 0, 0), tavan) }
        return nil
    }

    static func mumSozu(_ n: Int, _ k: Int, dil: SKParaDili) -> String {
        SKSayi.sayi(Double(n), hane: 0, dil: dil) + " / " + SKSayi.sayi(Double(k), hane: 0, dil: dil)
    }

    /// KİLİT / DEĞDİ satırı «10:00 · $98,250» (pilot `hm(z.lockT)+' · $'+f0(z.lockP)`); an ya da fiyat yoksa «—».
    static func anVeFiyat(ms: Double?, fiyat: Double?, saat: (Double) -> String, dil: SKParaDili) -> String {
        guard let ms, let f = fiyat else { return "—" }
        return saat(ms) + " · " + SKSanalDolar.fiyat(f, dil: dil)
    }

    /// «x ATR yükseklik» sayısı (önizlemenin `wAtr`ı, pilot `CK.fmt(j.wAtr,2)`).
    static func yukseklik(_ wAtr: Double, dil: SKParaDili) -> String { SKSayi.sayi(wAtr, hane: 2, dil: dil) }

    /// Orkestra N1: «ATR(14)» başlığı `gorunurDurum.atr`; o null ise önizlemenin `atr`ı; ikisi de yoksa `nil` («—»).
    static func atrBaslik(gorunurAtr: Double?, onizlemeAtr: Double?) -> Double? {
        gorunurAtr ?? onizlemeAtr
    }

    // MARK: Liste ve odak (pilot `listZones` :575-579 · `focusZone` :608-612)

    /// Açıklar `n` sırasıyla önce, sonra sonuçlananlar (son sonuçlanan üstte); en çok 3.
    static func liste(_ bolgeler: [Bolge]) -> [Bolge] {
        let acik = bolgeler.filter { aktif($0.st) }.sorted { $0.n < $1.n }
        let biten = bolgeler.filter { !aktif($0.st) }.sorted { ($0.resT ?? 0) > ($1.resT ?? 0) }
        return Array((acik + biten).prefix(3))
    }

    /// Puanlanan (en son değen) › son sonuçlanan (sınanmış) › bekleyende sunucunun ATR uzaklığı en küçük olan.
    static func odak(_ bolgeler: [Bolge]) -> Bolge? {
        if let e = bolgeler.filter({ $0.st == "eval" }).max(by: { ($0.touchT ?? 0) < ($1.touchT ?? 0) }) { return e }
        if let d = bolgeler.filter({ sinanmis($0.st) }).max(by: { ($0.resT ?? 0) < ($1.resT ?? 0) }) { return d }
        return bolgeler.filter { $0.st == "wait" && $0.uzaklikAtr != nil }
            .min { ($0.uzaklikAtr ?? .infinity) < ($1.uzaklikAtr ?? .infinity) }
    }

    // MARK: Bant (pilot `plot` zones; P04 `SKBolgeSunum.bantlar` ile aynı kural ve opaklık)

    enum BantRolu: String, Equatable { case destek, direnc, soluk, taslak }

    struct Bant: Equatable {
        let id: String
        let ust: Double
        let alt: Double
        let rol: BantRolu
        let dolgu: Double
    }

    /// P04 `SKBolgeSunum.dolguIzlenen` · `dolguBiten` · `dolguTaslak` ile aynı (nöbet eşitliği sınar).
    static let dolguIzlenen = 0.16
    static let dolguBiten = 0.10
    static let dolguTaslak = 0.22

    /// İzlenen bölge tarafının rengiyle .16; sonuçlanmış/void bölge soluk .10 yalnız sonucu grafiğin penceresindeyse.
    static func bantlar(_ bolgeler: [Bolge], pencereBasMs: Double?) -> [Bant] {
        bolgeler.compactMap { z in
            let ust = max(z.y0, z.y1), alt = min(z.y0, z.y1)
            if aktif(z.st) {
                return Bant(id: z.id, ust: ust, alt: alt, rol: z.side == "S" ? .destek : .direnc, dolgu: dolguIzlenen)
            }
            guard let bas = pencereBasMs, let r = z.resT, r >= bas else { return nil }
            return Bant(id: z.id, ust: ust, alt: alt, rol: .soluk, dolgu: dolguBiten)
        }
    }

    /// Sunucunun kıstırılmış taslağı (önizleme `taslak`) amber bant (pilot `st:'draft'`).
    static func taslakBandi(y0: Double, y1: Double) -> Bant {
        Bant(id: "taslak", ust: max(y0, y1), alt: min(y0, y1), rol: .taslak, dolgu: dolguTaslak)
    }

    // MARK: Panel kipi (pilot `renderPanel` :554-566)

    enum Panel: Equatable {
        /// ÇEVRİMDIŞI — kilitli bölgeler puanını korur (pilot :556).
        case cevrimdisi
        /// Kaçan aralık işlem kaydından dolduruluyor (ara hâl 9; `gorunurDurum.kayitBekleniyor`).
        case kayit
        /// Taslak kartı: KABUL · RET · YENİDEN.
        case taslak
        /// Önizleme henüz gelmedi (pilot `connecting` :544 «Canlı veriye bağlanıyor…»; ara hâl 1).
        case yukleniyor
        /// Kilit kapalı — HAZIR_DEGIL · TUR_DOLU · MAXZ (önizlemenin `neden`i; OFFLINE yukarıda).
        case kilit(neden: String)
        /// Çizim ipucu + «n OF 3 SLOTS FREE»; `serbest` sunucunun (yoksa «—»).
        case bos(serbest: Int?)
    }

    /// Öncelik: ÇEVRİMDIŞI (okuma düştü · grafik OFFLINE · önizleme OFFLINE) › kayıt bekleniyor › taslak › önizleme yok
    /// (yükleniyor) › kilit nedeni › boş. `onizlemeNeden` ham kilit nedeni (`KABUL_RET_KILIT_NEDENLERI`); bilinmeyen neden de
    /// kilittir (uydurma söz yok).
    static func panel(okumaDustu: Bool, grafikCevrimdisi: Bool, onizlemeVar: Bool, onizlemeNeden: String?, kayitBekleniyor: Bool,
                      taslakVar: Bool, serbest: Int?) -> Panel {
        if okumaDustu || grafikCevrimdisi || onizlemeNeden == "OFFLINE" { return .cevrimdisi }
        if kayitBekleniyor { return .kayit }
        if taslakVar { return .taslak }
        if !onizlemeVar { return .yukleniyor }
        if let n = onizlemeNeden { return .kilit(neden: n) }
        return .bos(serbest: serbest)
    }

    /// Kilit nedeninin sözü: MAXZ · TUR_DOLU kilidin 400 sebebiyle AYNI söz (`p17.ret.*`), HAZIR_DEGIL · OFFLINE `p17.kilit.*`.
    static func kilitAnahtari(_ neden: String) -> String? {
        switch neden {
        case "MAXZ": return "sk.train.p17.ret.MAXZ"
        case "TUR_DOLU": return "sk.train.p17.ret.TUR_DOLU"
        case "HAZIR_DEGIL": return "sk.train.p17.kilit.HAZIR_DEGIL"
        case "OFFLINE": return "sk.train.p17.kilit.OFFLINE"
        default: return nil
        }
    }

    /// Taslağın ret nedeni (`KABUL_RET_RET_NEDENLERI`) → `p17.ret.<kod>`; bilinmeyen neden `nil` (genel 400 satırı, KARAR 149).
    static func retAnahtari(_ ret: String) -> String? {
        ["MAXZ", "FIYATI_KAPSIYOR", "FIYATA_YAKIN", "TUR_DOLU", "ZIYARET_YOK"].contains(ret) ? "sk.train.p17.ret." + ret : nil
    }

    /// Üç tuşun sırası (pilot :562 · 535-a T): KABUL · RET · YENİDEN alt alta.
    static let tusSirasi = ["KABUL", "RET", "YENIDEN"]

    /// KABUL / RET açık ⇔ Server `kilitAcik` ∧ taslağın `ret`i yok (Server kuralı; tanınmayan ret de kapatır) ∧ istek
    /// sürmüyor ∧ çevrimdışı değil. YENİDEN her zaman açık (yerel).
    static func tusAcik(kilitAcik: Bool, ret: String?, mesgul: Bool, cevrimdisi: Bool) -> Bool {
        kilitAcik && ret == nil && !mesgul && !cevrimdisi
    }

    /// Çizim kilitli mi: çevrimdışı · önizleme «kilit kapalı» dedi · önizleme yok (ATR ve kapı bilinmiyor, pilot `ready`) ·
    /// grafik çizim aralığında değil (çizim yalnız dersin `IV` grafiğinde; 4SA bakış içindir).
    static func cizimKilitli(cevrimdisi: Bool, kilitAcik: Bool?, cizimAraligi: Bool) -> Bool {
        cevrimdisi || kilitAcik != true || !cizimAraligi
    }

    /// Taslak tarafı sürüklerken (P04 `taslakTarafiY` kuralı, Server `bolgeYargisi` ile aynı): bant ortası canlı fiyatın
    /// y'sinin altındaysa (y aşağı büyür) DESTEK, değilse DİRENÇ. Fiyat y'si yoksa etiket yok.
    static func taslakTarafi(bas: Double, son: Double, canliY: Double?) -> String? {
        guard let p = canliY, p.isFinite, bas.isFinite, son.isFinite else { return nil }
        return (bas + son) / 2 > p ? "S" : "R"
    }
}

// P17-SAF:SON

extension SKP17Sunum {
    @MainActor
    static func renk(_ r: Rol) -> Color {
        switch r {
        case .soluk: return .rdlSoluk
        case .amber: return .rdlAmber
        case .veri: return .rdlVeri
        case .metin: return .rdlMetin
        case .zarar: return .rdlZarar
        case .kazanc: return .rdlKazanc
        }
    }

    /// DTO → saf bölge (alan alan, hesap yok).
    static func bolge(_ z: SKTrainKabulRetGorunurDurumu.Bolge) -> Bolge {
        Bolge(id: z.id, n: z.n, side: z.side.rawValue, st: z.st.rawValue,
              okuma: z.okuma == .bilinmeyen ? nil : z.okuma.rawValue, y0: z.y0, y1: z.y1,
              ol: Olcu(fitil: z.ol.fitil, govde1: z.ol.govde1, govde4: z.ol.govde4, ziyaret: z.ol.ziyaret),
              lockT: z.lockT, lockP: z.lockP, touchT: z.touchT, touchP: z.touchP, resT: z.resT, closes: z.closes,
              bestAtr: z.bestAtr, uzaklikAtr: z.uzaklik?.atr, uzaklikFiyat: z.uzaklik?.fiyat,
              tutmaEsigi: z.tutmaEsigi, kirilmaKapanisi: z.kirilmaKapanisi, puanMumu: z.puanMumu, dogru: z.dogru)
    }

    static func durumMetni(_ st: String) -> String {
        let (a, v) = durumAnahtari(st)
        return AppLocale.t(a, value: v)
    }

    static func okumaMetni(_ okuma: String?) -> String {
        guard let (a, v) = okumaAnahtari(okuma) else { return "—" }
        return AppLocale.t(a, value: v)
    }

    static func tarafMetni(_ side: String) -> String {
        side == "S" ? AppLocale.t("sk.train.p04.taraf.S", value: "SUPPORT") : AppLocale.t("sk.train.p04.taraf.R", value: "RESISTANCE")
    }

    @MainActor
    static func tarafRengi(_ side: String) -> Color { side == "S" ? .rdlVeri : .rdlZarar }

    @MainActor
    static func bantHex(_ r: BantRolu) -> String {
        switch r {
        case .destek: return SKTemaHex.veri
        case .direnc: return SKTemaHex.zarar
        case .soluk: return SKTemaHex.soluk
        case .taslak: return SKTemaHex.amber
        }
    }
}

// MARK: - Okuma satırları (pilot `readDl` :614-620)

/// OKUMAN · FİTİL PAYI · GÖVDE KAPANIŞI 1SA · 4SA · 5 GÜNDE ZİYARET — sunucunun kilit ölçüleri (D7 a: yalnız kilitten sonra);
/// bölge yoksa dört satır «—». Etiket rolü P04 534-c satırlarıyla aynı (`SKKotasyonSatiri`).
struct SKP17OkumaSatirlari: View {
    let bolge: SKP17Sunum.Bolge?

    var body: some View {
        let dil = AppLocale.paraDili
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p17.okuman", value: "YOUR CALL"),
                             deger: bolge.map { SKP17Sunum.okumaMetni($0.okuma) } ?? "—")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p17.fitilPayi", value: "WICK SHARE"),
                             deger: bolge.map { SKP17Sunum.fitil($0.ol.fitil, dil: dil) } ?? "—")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p17.govdeKapanisi", value: "BODY CLOSES 1H · 4H"),
                             deger: bolge.map { SKP17Sunum.govde($0.ol.govde1, $0.ol.govde4, dil: dil) } ?? "—")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p17.ziyaret", value: "VISITS IN 5 DAYS"),
                             deger: bolge.map { SKP17Sunum.ziyaret($0.ol.ziyaret, dil: dil) } ?? "—")
        }
    }
}

// MARK: - Değme satırları (pilot `renderF3` rows :625-636)

/// Odak bölgenin değme bloğu: bekleyende İLK DEĞMEYE UZAKLIK + ölçek + KİLİT · DÖNME EŞİĞİ · GEÇME KAPANIŞI; değmiş/sonuçlananda
/// KENARDAN GERİ HAREKET (+ DOĞRU/YANLIŞ) + ölçek + DEĞDİ · MUM n/K · DÖNME EŞİĞİ · GEÇME KAPANIŞI. Sayılar sunucunun; ölçek
/// oranları P04 `SKBolgeSunum.yakinlik` / `uzaklasma` (ders sabitleri FAR · AWAY).
struct SKP17DegmeSatirlari: View {
    let bolge: SKP17Sunum.Bolge
    let far: Double?
    let away: Double?

    var body: some View {
        let dil = AppLocale.paraDili
        let z = bolge
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            if z.st == "wait" {
                Text(AppLocale.t("sk.train.p04.uzaklik", value: "DISTANCE TO FIRST TOUCH"))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Text(verbatim: SKP17Sunum.uzaklik(atr: z.uzaklikAtr, fiyat: z.uzaklikFiyat, dil: dil))
                    .rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(Color.rdlVeri).skTekSatir()
                SKOlcekCubugu(oran: SKBolgeSunum.yakinlik(uzaklikAtr: z.uzaklikAtr, far: far), rol: .veri, boyut: .buyuk)
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p17.kilitAni"),
                                 deger: SKP17Sunum.anVeFiyat(ms: z.lockT, fiyat: z.lockP, saat: SKP09Sunum.saat, dil: dil))
            } else {
                HStack(spacing: normalizeWidth(8)) {
                    Text(AppLocale.t("sk.train.p17.geriHareket", value: "MOVE BACK FROM THE EDGE"))
                        .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    Spacer(minLength: normalizeWidth(8))
                    if let d = z.dogru, let (a, v) = SKP17Sunum.dogruAnahtari(d) {
                        SKRozet(metin: AppLocale.t(a, value: v), renk: SKP17Sunum.renk(SKP17Sunum.dogruRolu(d)))
                    }
                }
                Text(verbatim: SKP17Sunum.geriHareket(bestAtr: z.bestAtr, away: away, dil: dil))
                    .rdlYazi(.buyukDeger).monospacedDigit()
                    .foregroundStyle(z.st == "held" ? Color.rdlVeri : Color.rdlAmber).skTekSatir()
                SKOlcekCubugu(oran: SKBolgeSunum.uzaklasma(bestAtr: z.bestAtr, away: away),
                              rol: z.st == "held" ? .veri : .amber, boyut: .buyuk)
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p04.degdi", value: "TOUCHED"),
                                 deger: SKP17Sunum.anVeFiyat(ms: z.touchT, fiyat: z.touchP, saat: SKP09Sunum.saat, dil: dil))
                if let n = SKP17Sunum.mum(st: z.st, closes: z.closes, k: z.puanMumu) {
                    SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p16.tablo.mum", value: "CANDLE"),
                                     deger: SKP17Sunum.mumSozu(n, z.puanMumu, dil: dil))
                }
            }
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p17.donmeEsigi", value: "TURNS AT"),
                             deger: SKSanalDolar.fiyat(z.tutmaEsigi, dil: dil))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p17.gecmeKapanisi", value: "THROUGH IF A CLOSE PASSES"),
                             deger: SKSanalDolar.fiyat(z.kirilmaKapanisi, dil: dil))
        }
    }
}
