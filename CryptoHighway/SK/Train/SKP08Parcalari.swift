//
//  SKP08Parcalari.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P08 (kalıp `tasfiye`) parçaları
//
//  P08-PLAN §2 · §3 I-P08a (Dalga 1) · pilot `P08-T004-tasfiye.html` kare 1–3.
//    · `SKTasfiyeGostergesi`  — çizgiye mesafe bandı (pilot `gauge`): 0 … `SCALE` ATR, `UYARI_ATR` ve `MINT_ATR`'de
//                               çentik; renk SUNUCUNUN `bant`ından (veri · amber · zarar — yeni renk rolü yok).
//    · `SKKaldiracKaydirici`  — 1 … 50, adım `KALDIRAC_ADIM` (pilot `input[type=range]`); sürüklerken `degisiyor`
//                               (önizleme, çağıran ≤ 4/sn seyreltir — §4 S4), bırakınca `birakildi` (tek karar).
//    · `SKP08PozisyonKutusu`  — YENİ POZİSYON: LONG/SHORT · TEMİNAT · KALDIRAÇ · BÜYÜKLÜK · LIQ önizleme · ÜCRET · OPEN.
//    · `SKP08PozisyonSatiri`  — açık pozisyon: K/Z · GİRİŞ · MARK · LIQ · TEMİNAT · ÜCRET · mesafe + gösterge · uyarı ·
//                               FONLAMA + geri sayım · kaldıraç kaydırıcısı · not satırı · CLOSE.
//  Hiçbir parça hesap yapmaz (KARAR 61 · T1): her sayı `gorunurDurum` ya da önizleme ucundan, istemci yalnız biçimler
//  ve yerleştirir. Saf çekirdek `SKP08Saf` (P08-SAF bloğu) `sk_p08_pozisyon_guard` D'de swiftc ile derlenir.
//

import SwiftUI
import UIKit

// P08-SAF:BAS
// ⚠ Bu blok (BAS…SON) YALNIZ Foundation + `SKHamJSON` + P08 modellerini kullanır: `sk_p08_pozisyon_guard` kesip
// swiftc ile derler ve fikstürle koşar.
enum SKP08Saf {
    /// §4 S4: kaydırıcı sürüklenirken kaldıraç önizlemesi en çok 4/sn.
    static let kaydiriciOnizlemeSn: Double = 0.25
    /// §3 ders 5: pozisyon açıkken (ekranda + önde) `GET /sefer` ritmi.
    static let pozisyonTazelemeSn: Double = 1
    /// Server `MUM_GECIKME_MS` (5 sn, kaynak izi kayıt): saat başı 409'dan sonra OPEN'ın beklediği süre (sessiz donma yok).
    static let saatOturmaSn: Double = 5

    /// Pilot `gauge`: dolu oran = sunucunun ATR cinsinden mesafesi ÷ ölçek, [%2, %100]; yoksa boş. Çizim yerleşimidir
    /// (sayı ekrana yazılmaz, ATR hesaplanmaz — mesafe ve ölçek sunucunun).
    static func gostergeOrani(_ mesafe: Double?, olcek: Double) -> Double {
        guard let mesafe, mesafe.isFinite, olcek > 0 else { return 0 }
        return Swift.max(0.02, Swift.min(1, mesafe / olcek))
    }

    /// Çentik yeri (pilot `100/SCALE` · `300/SCALE`); ölçek içinde değilse çizilmez.
    static func centikOrani(_ esik: Double, olcek: Double) -> Double? {
        guard esik.isFinite, olcek > 0, esik > 0, esik < olcek else { return nil }
        return esik / olcek
    }

    /// Dokunuş oranı → adımlı kaldıraç (min … max). Bozuk aralıkta `nil`.
    static func kaldiracDegeri(oran: Double, min: Int, max: Int, adim: Int) -> Int? {
        guard oran.isFinite, min <= max, adim > 0 else { return nil }
        let o = Swift.max(0, Swift.min(1, oran))
        let n = Int((o * Double(max - min) / Double(adim)).rounded())
        // Adım aralığı bölmüyorsa yuvarlama max'ı aşabilir → son TAM adımda durur (adım dışı değer gitmez).
        return min + Swift.min(n, (max - min) / adim) * adim
    }

    /// Kaldıraç → kaydırıcı oranı [0, 1].
    static func kaldiracOrani(_ l: Int, min: Int, max: Int) -> Double {
        guard max > min else { return 0 }
        return Swift.max(0, Swift.min(1, Double(l - min) / Double(max - min)))
    }

    /// Sürükleme kaydırıcıya ancak YATAY BASKINSA düşer; dikey (ve eşit) hareket sayfa kaydırmasına kalır.
    static func yatayBaskin(dx: Double, dy: Double) -> Bool {
        guard dx.isFinite, dy.isFinite else { return false }
        return abs(dx) > abs(dy)
    }

    /// VoiceOver artır/azalt: bir adım, aralıkta kalır.
    static func adimla(_ l: Int, yon: Int, min: Int, max: Int, adim: Int) -> Int {
        Swift.max(min, Swift.min(max, l + yon * adim))
    }

    /// `TEMINATLAR` ("50,100,250") → artan liste; biri sayı değilse `nil` (uydurma yok).
    static func teminatlar(_ s: String) -> [Int]? {
        let l = s.split(separator: ",").map { Int($0.trimmingCharacters(in: .whitespaces)) }
        guard !l.isEmpty, l.allSatisfy({ ($0 ?? 0) > 0 }) else { return nil }
        return l.compactMap { $0 }.sorted()
    }

    /// Önizleme ŞİMDİKİ seçimin mi (bayat satır gösterilmez).
    static func eslesir(_ o: SKTrainTasfiyeOnizlemesi.Acilis, yon: SKTrainTasfiyeYonu, kaldirac: Int, teminat: Int) -> Bool {
        o.secim.yon == yon && o.secim.kaldirac == kaldirac && o.secim.teminat == Double(teminat)
    }

    /// OPEN neden bekliyor (KARAR 97 sırası: önizleme → canlı → RED → saat başı → bakiye). `nil` = açık.
    enum AcilisBeklemesi: Equatable {
        case onizlemeYok
        case cevrimdisi
        /// Mark şimdiden seçimin çizgisinin ötesinde (sunucunun `red`i) → açılmaz.
        case reddedildi
        case saatOturuyor
        case yetersiz
    }

    static func acilisBeklemesi(_ o: SKTrainTasfiyeOnizlemesi.Acilis?, saatOturuyor: Bool) -> AcilisBeklemesi? {
        guard let o else { return .onizlemeYok }
        if o.canli == nil || o.tasfiyeFiyati == nil || o.mesafe == nil { return .cevrimdisi }
        if o.red == true { return .reddedildi }
        if saatOturuyor { return .saatOturuyor }
        if o.bakiyeYeter != true { return .yetersiz }
        return nil
    }

    /// Açık pozisyonun ara hâli (§3 ders 4). Tasfiye funding'den önce gelir (borsa kapatıyor).
    enum AraHal: Equatable {
        case tasfiyeEdiliyor
        case fundingBekliyor
    }

    static func araHal(_ g: SKTrainTasfiyeGorunurDurumu, simdiMs: Double) -> AraHal? {
        if g.tasfiyeBekliyor == true { return .tasfiyeEdiliyor }
        if simdiMs.isFinite, simdiMs >= g.funding.sonrakiMs { return .fundingBekliyor }
        return nil
    }

    /// Kaydırıcının not satırı: önizleme yalnız şimdiki taslağınsa söz söyler (pilot `S.note`).
    enum KaldiracNotu: Equatable {
        case kisildi(Int)
        case reddedildi
    }

    static func kaldiracNotu(_ o: SKTrainTasfiyeOnizlemesi.Kaldirac?, taslak: Int?) -> KaldiracNotu? {
        guard let o, let taslak, o.istenen == taslak else { return nil }
        if o.red == true { return .reddedildi }
        if o.kisildi { return .kisildi(o.kaldirac) }
        return nil
    }

    /// Bırakınca karar gider mi: değer değişti ve o değerin önizlemesi RED demiyor (RED'de pozisyon değişmez).
    static func kaldiracGonderilir(_ o: SKTrainTasfiyeOnizlemesi.Kaldirac?, hedef: Int, simdiki: Int) -> Bool {
        guard hedef != simdiki else { return false }
        if let o, o.istenen == hedef, o.red == true { return false }
        return true
    }

    /// `POST /sefer/:id/tur` gövdesi = Server `P08IstemciAcisSemasi` `{yon, kaldirac, teminat}` (katı).
    static func acilisGovdesi(yon: SKTrainTasfiyeYonu, kaldirac: Int, teminat: Int) -> [String: SKHamJSON] {
        ["yon": .metin(yon.rawValue), "kaldirac": .sayi(Double(kaldirac)), "teminat": .sayi(Double(teminat))]
    }

    /// `POST /tur/:id/karar` = Server `P08IstemciKararSemasi` (katı, `islem` ayrımlı).
    static func kaldiracGovdesi(_ l: Int) -> [String: SKHamJSON] {
        ["islem": .metin("kaldirac"), "kaldirac": .sayi(Double(l))]
    }

    static var kapatGovdesi: [String: SKHamJSON] { ["islem": .metin("kapat")] }

    /// Üst canlı rozeti (`SKKalipCanliDurumu`). KARAR 97 Ek 1 · X252: rozet EKRANDAKİ sayının hâlini söyler, başka bir
    /// akışı değil. P08 WS spot fiyatı kullanmaz; Terminal'in spot akışı bu ekrandaki hiçbir sayıyı beslemez → dönüş hiçbir
    /// hâlde `nil` değil (eskiden pozisyon yokken `nil` → rozet spot BTC'yi okuyup duran fiyatın üstünde «CANLI» diyordu, S13).
    ///   · Pozisyon açıkken: sunucunun 1 sn tazelenen perp alanları → canlı / çevrimdışı. `GET /sefer` düştüyse 1 sn ritmi
    ///     durur, satır sönükleşir (`pozisyonSatiri` aynı kapı) → rozet de çevrimdışı (son değer canlı diye okunmaz).
    ///   · Pozisyon yokken şeritteki «SON» = şimdiki seçimle eşleşen açılış önizlemesinin anlık görüntüsü (İniş d1 D1:
    ///     yalnız seçim değişince okunur, soluk). Sayı ekrandaysa «SON İŞLEM» (`.sonIslem`, nabız yok) · önizleme geldi
    ///     ama perp canlı yok, okunamadı ya da istenemez → çevrimdışı · henüz gelmedi → bağlanıyor.
    static func canli(pozisyon g: SKTrainTasfiyeGorunurDurumu?, okumaDustu: Bool, eslesen: SKTrainTasfiyeOnizlemesi.Acilis?,
                      onizlemeOkunamadi: Bool, istenebilir: Bool) -> SKBeslemeDurumu {
        if let g { return g.canliVar && !okumaDustu ? .canli : .cevrimdisi }
        if eslesen?.canli != nil { return .sonIslem }
        if eslesen != nil || onizlemeOkunamadi || !istenebilir { return .cevrimdisi }
        return .baglaniyor
    }
}
// P08-SAF:SON

// MARK: - Sunum (biçim; SwiftUI dışı yardımcılar)

enum SKP08Sunum {
    /// Pilot `pctS` (CK.yuzde): işaretsiz yüzde, 2 hane, eksi ASCII — EN `1.60%` · TR `%1,60` (K6 Y3: tek biçimleyici).
    static func yuzde(_ p: Double, dil: SKParaDili) -> String {
        SKSayi.bps(p * 100, dil: dil, hane: 2...2)
    }

    /// Pilot `atrS`: ≥ 100 tam sayı, altı 1 hane + « ATR».
    static func atr(_ a: Double?, dil: SKParaDili) -> String {
        guard let a, a.isFinite else { return "—" }
        return String(format: AppLocale.t("sk.train.p08.atrBirim", value: "%@ ATR"),
                      SKSayi.sayi(a, hane: a.magnitude >= 100 ? 0 : 1, dil: dil))
    }

    /// Fiyat (pilot `px` = 2 hane); tasfiye çizgisi 0 ise «NONE» (1x LONG tasfiye olmaz).
    static func cizgi(_ f: Double?, dil: SKParaDili) -> String {
        guard let f else { return "—" }
        return f > 0 ? SKSayi.fiyat(f, dil: dil, hane: 2) : AppLocale.t("sk.train.p08.yok", value: "NONE")
    }

    /// Ücret tutarı (sunucunun P1X'i, eksi işaretli). Pilot `feeOfM`un «· % of margin» oranı S-P08'de yok →
    /// istemci bölmez (T1), yalnız tutar.
    static func ucret(p1x: Int, dil: SKParaDili) -> String {
        SKSanalDolar.metin(-SKTrainPara.dolar(p1x), dil: dil)
    }

    /// Bant → rol rengi (P08-PLAN §2: üç mevcut rol); bant yoksa soluk.
    static func renk(_ b: SKTrainTasfiyeBandi?) -> Color {
        switch b {
        case .veri: return .rdlVeri
        case .amber: return .rdlAmber
        case .zarar: return .rdlZarar
        case nil: return .rdlSoluk
        }
    }

    static func kaldirac(_ l: Int, dil: SKParaDili) -> String {
        SKSayi.kaldirac(Double(l), dil: dil, hane: 0)
    }

    /// Pilot `sideRoz` · KARAR 58 (c): LONG · SHORT iki dilde aynı terim — terminalin katalog anahtarı (iniş d1 Z4: bir rol
    /// bir anahtar, literal yok).
    static func yon(_ y: SKTrainTasfiyeYonu) -> String {
        switch y {
        case .long: return AppLocale.t("sk.terminal.long", value: "LONG")
        case .short: return AppLocale.t("sk.terminal.short", value: "SHORT")
        }
    }

    // MARK: ⓘ ikinci katman (I-P08c · pilot `sheetHTML` :296-318)
    // P08-IKINCI-KATMAN:BAS — `sk_p08_pozisyon_guard` T11: yalnız yerleştirme + biçim (T2 bu bloğu T11'e bırakır)

    /// Dersin ⓘ sayfası (`SKDersOynatici.bilgiKimligi("P08")` ile aynı kimlik; katalog `train.ders.p08`).
    static let bilgiKimligi = "train.ders.p08"

    /// İniş d1 K-A: iki anahtar `train` grubunda, Server'da doğar (`train:p08.simdiAcarsan` · `train:p08.seninki`,
    /// Onay 213) ve aynadan gelir. Katalogda yoksa (`AppLocale.t` anahtarın kendisini döner) KAPI kapalı: başlık ve
    /// satır çizilmez — EN varsayılanı TR ekranına basılmaz.
    static func katalogda(_ anahtar: String) -> String? {
        let v = AppLocale.t(anahtar)
        return v == anahtar || v.isEmpty ? nil : v
    }

    /// Pilot «IF YOU OPEN NOW» başlığı (`o.preview`): YENİ POZİSYON kutusunun ⓘ'si; anahtar aynada yoksa `nil`.
    static var simdiAcarsan: SKCanliBaslik? {
        katalogda("sk.train.p08.simdiAcarsan").map { SKCanliBaslik(anahtar: "sk.train.p08.simdiAcarsan", ingilizce: $0) }
    }

    /// Kutunun ⓘ satırları — yalnız ŞİMDİKİ seçimle eşleşen önizlemeden (çağıran `eslesir` süzer); canlı yoksa boş
    /// (bölüm çizilmez, uydurma yok). KARAR 61: her sayı sunucunun alanı; pilotun `fo/M` oranı · kapanış ücreti ·
    /// «1/L - m» sonucu · tasfiye dökümü S-P08 önizlemesinde yok → satır YOK (istemci bölmez).
    static func ikinciKatman(acilis o: SKTrainTasfiyeOnizlemesi.Acilis, mmr: Double?, fee: Double,
                             ucretEtiketi: String, dil: SKParaDili) -> [SKCanliDeger] {
        guard o.canli != nil, let f = o.tasfiyeFiyati, simdiAcarsan != nil else { return [] }
        var s = [teminatSatiri(SKSanalDolar.metin(o.secim.teminat, dil: dil)),
                 buyuklukSatiri(o.buyuklukP1x, kaldirac: o.secim.kaldirac, dil: dil),
                 liqSatiri(f, dil: dil)]
        if let m = o.mesafe { s.append(mesafeSatiri(m, dil: dil)) }
        if let fo = o.acilisUcretiP1x {
            s.append(SKCanliDeger(etiket: AppLocale.t("sk.train.p08.karne.acilisUcreti", value: "OPEN FEE"),
                                  deger: ucret(p1x: fo, dil: dil)))
        }
        // İniş d1 Z1: pilot `sheetHTML` :309-312 sırası — önce SENİNKİ, sonra ücret formülü.
        if let g = o.giris, let y = liqFormulu(yon: o.secim.yon, giris: g, kaldirac: o.secim.kaldirac, mmr: mmr,
                                                 liq: f, dil: dil) { s.append(y) }
        if let fo = o.acilisUcretiP1x {
            s.append(SKCanliDeger(etiket: ucretEtiketi, deger: ucretFormulu(buyuklukP1x: o.buyuklukP1x, fee: fee,
                                                                             ucretP1x: fo, dil: dil)))
        }
        return s
    }

    /// Pozisyon başlığının ⓘ satırları (pilot `posHead` :258 → `sheetHTML`, `o.preview` yok → «LIVE VALUES»).
    /// Ücret satırı sunucunun `ucretP1x`i (açılış + şu fiyatla kapanış) — pozisyon satırıyla aynı. İniş d1 Z3 (KARAR 97):
    /// canlı yokken bölüm hiç yok — «LIVE VALUES» başlığı OFFLINE'da yalan olurdu; ders sayfası yine açılır.
    static func ikinciKatman(pozisyon g: SKTrainTasfiyeGorunurDurumu, canliVar: Bool, mmr: Double?,
                             ucretEtiketi: String, dil: SKParaDili) -> [SKCanliDeger] {
        guard canliVar else { return [] }
        var s = [teminatSatiri(SKSanalDolar.metin(SKTrainPara.dolar(g.teminatP1x), dil: dil)),
                 buyuklukSatiri(g.buyuklukP1x, kaldirac: g.kaldirac, dil: dil),
                 liqSatiri(g.tasfiyeFiyati, dil: dil)]
        if let m = g.mesafe { s.append(mesafeSatiri(m, dil: dil)) }
        if let u = g.ucretP1x { s.append(SKCanliDeger(etiket: ucretEtiketi, deger: ucret(p1x: u, dil: dil))) }
        if let y = liqFormulu(yon: g.yon, giris: g.giris, kaldirac: g.kaldirac, mmr: mmr, liq: g.tasfiyeFiyati,
                              dil: dil) { s.append(y) }
        return s
    }

    private static func teminatSatiri(_ d: String) -> SKCanliDeger {
        SKCanliDeger(etiket: AppLocale.t("sk.train.p08.teminat", value: "MARGIN"), deger: d)
    }

    private static func buyuklukSatiri(_ p1x: Int, kaldirac l: Int, dil: SKParaDili) -> SKCanliDeger {
        SKCanliDeger(etiket: AppLocale.t("sk.train.p08.buyukluk", value: "SIZE"),
                     deger: SKSanalDolar.metin(SKTrainPara.dolar(p1x), dil: dil) + " · " + kaldirac(l, dil: dil))
    }

    private static func liqSatiri(_ f: Double, dil: SKParaDili) -> SKCanliDeger {
        SKCanliDeger(etiket: AppLocale.t("sk.train.p08.liq", value: "LIQ"), deger: cizgi(f, dil: dil))
    }

    private static func mesafeSatiri(_ m: SKTrainTasfiyeMesafesi, dil: SKParaDili) -> SKCanliDeger {
        SKCanliDeger(etiket: AppLocale.t("sk.train.p08.tasfiyeye", value: "TO LIQUIDATION"),
                     deger: [yuzde(m.yuzde, dil: dil), m.atr.map { atr($0, dil: dil) }].compactMap { $0 }.joined(separator: " · "))
    }

    /// Pilot «HESABI GÖSTER» ücret satırı `N × 0.001 = fo`: üç sayı da sunucudan (N · FEE sabiti · açılış ücreti).
    static func ucretFormulu(buyuklukP1x: Int, fee: Double, ucretP1x: Int, dil: SKParaDili) -> String {
        "\(SKSanalDolar.metin(SKTrainPara.dolar(buyuklukP1x), dil: dil)) × \(oran(fee, dil: dil)) = "
            + SKSanalDolar.metin(SKTrainPara.dolar(ucretP1x), dil: dil)
    }

    /// Pilot «SENİNKİ» satırı: `E × (1 - 1/L) ÷ (1 - m) = LIQ` (SHORT: `+`). Değerler yerine konur, istemci çarpmaz:
    /// E · L · LIQ sunucunun, m `MMR` ders sabiti. 1x LONG (çizgi yok) ya da `MMR` okunamadıysa satır yok.
    static func liqFormulu(yon: SKTrainTasfiyeYonu, giris: Double, kaldirac l: Int, mmr: Double?, liq: Double,
                           dil: SKParaDili) -> SKCanliDeger? {
        guard let mmr, liq > 0, let etiket = katalogda("sk.train.p08.seninki") else { return nil }
        let i = yon == .long ? "-" : "+"
        let d = "\(SKSayi.fiyat(giris, dil: dil, hane: 2)) × (1 \(i) 1/\(l)) ÷ (1 \(i) \(oran(mmr, dil: dil))) = "
            + SKSayi.fiyat(liq, dil: dil, hane: 2)
        // İniş d1 Z4: ~45 karakter; rol emsali `canliSatir` tek satır sözleşmesi (`skTekSatir`, 0,76'ya dek) — sığma karede.
        return SKCanliDeger(etiket: etiket, deger: d)
    }

    /// Ders sabiti oranı (0.004 → «0.4%»): biçim, hesap değil — `ucretEtiketi`yle aynı yol (bps).
    private static func oran(_ o: Double, dil: SKParaDili) -> String {
        SKSayi.bps(o * 10_000, dil: dil)
    }
    // P08-IKINCI-KATMAN:SON
}

// MARK: - Gösterge

/// Pilot `gauge` (P08-T004:27-32): sol uç = tasfiye çizgisi, sağ uç = `SCALE` ATR ve ötesi; çentik 1 ve 3.
// MÜHÜR 2026-11-02 — SKTasfiyeGostergesi: I-P08a pilot kare 1–3 göstergesi, tek çağıran SKP08PozisyonSatiri
struct SKTasfiyeGostergesi: View {
    let mesafeAtr: Double?
    let bant: SKTrainTasfiyeBandi?
    let olcek: Double
    let centikler: [Double]

    var body: some View {
        let dil = AppLocale.paraDili
        VStack(spacing: normalizeHeight(4)) {
            GeometryReader { geo in
                let w = geo.size.width
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.rdlCizgi)
                    Capsule().fill(SKP08Sunum.renk(bant))
                        .frame(width: w * SKP08Saf.gostergeOrani(mesafeAtr, olcek: olcek))
                    ForEach(centikler, id: \.self) { c in
                        if let o = SKP08Saf.centikOrani(c, olcek: olcek) {
                            Rectangle().fill(Color.rdlZemin).frame(width: 1.5).offset(x: w * o)
                        }
                    }
                }
            }
            .frame(height: normalizeHeight(6))
            GeometryReader { geo in
                let w = geo.size.width
                ZStack(alignment: .topLeading) {
                    Text(verbatim: AppLocale.t("sk.train.p08.liq", value: "LIQ"))
                        .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    ForEach(centikler, id: \.self) { c in
                        if let o = SKP08Saf.centikOrani(c, olcek: olcek) {
                            Text(verbatim: SKSayi.sayi(c, hane: 0...1, dil: dil))
                                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                                .fixedSize()
                                .position(x: w * o, y: normalizeHeight(6))
                        }
                    }
                    Text(verbatim: String(format: AppLocale.t("sk.train.p08.olcekUcu", value: "%@+ ATR"),
                                          SKSayi.sayi(olcek, hane: 0...1, dil: dil)))
                        .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
            }
            .frame(height: normalizeHeight(12))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: AppLocale.t("sk.train.p08.tasfiyeye", value: "TO LIQUIDATION")))
        .accessibilityValue(Text(verbatim: SKP08Sunum.atr(mesafeAtr, dil: dil)))
    }
}

// MARK: - Kaldıraç kaydırıcısı

/// Pilot `input[type=range] min=1 max=50 step=1` (P08-T004:319, :330). Durumsuz: gösterilen değer çağıranın
/// (sürüklerken taslak, yoksa sunucunun kaldıracı). Dokunuş ve sürükleme `SKYatayHareketYakalayici`dan (UIKit): pan
/// YALNIZ YATAY BASKINSA başlar, dikey çekiş ScrollView'ındır (P10 KUYRUK K1 · K4 elle test). Dokunuş = konum → adımlı
/// değer, tek karar. VoiceOver yolu artır/azalt (her adım bir karar). Kilitliyken görünür biçimde kilitli (opaklık .55).
// MÜHÜR 2026-11-02 — SKKaldiracKaydirici: I-P08a pilot kare 1–2 kaydırıcısı, çağıranlar SKP08PozisyonKutusu · SKP08PozisyonSatiri
struct SKKaldiracKaydirici: View {
    let deger: Int
    let min: Int
    let max: Int
    let adim: Int
    var acik = true
    /// P10 KUYRUK K19: VoiceOver adı ve değeri ÇAĞIRANDAN (P08 «LEVERAGE · 25x», P10 «YOUR GUESS · +0.40» / «—»);
    /// bileşen kendi sözünü söylemez — P10 tahmin sürgüsü «LEVERAGE, 0x» okunuyordu.
    let erisimEtiketi: String
    let erisimDegeri: String
    let degisiyor: (Int) -> Void
    let birakildi: (Int) -> Void

    @State private var son: Int?

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let o = SKP08Saf.kaldiracOrani(deger, min: min, max: max)
            ZStack(alignment: .leading) {
                Capsule().fill(Color.rdlCizgi).frame(height: normalizeHeight(4))
                Capsule().fill(Color.rdlVurgu).frame(width: w * o, height: normalizeHeight(4))
                Circle().fill(Color.rdlVurgu)
                    .frame(width: normalize(20), height: normalize(20))
                    .offset(x: w * o - normalize(10))
            }
            .frame(maxHeight: .infinity)
            .overlay(SKYatayHareketYakalayici(
                surukle: { x, w in
                    guard w > 0, let l = SKP08Saf.kaldiracDegeri(oran: Double(x / w), min: min, max: max, adim: adim),
                          l != son else { return }
                    son = l
                    SFXManager.shared.haptic(.light)
                    degisiyor(l)
                },
                birak: {
                    if let l = son { birakildi(l) }
                    son = nil
                },
                dokun: { x, w in
                    guard w > 0, let l = SKP08Saf.kaldiracDegeri(oran: Double(x / w), min: min, max: max, adim: adim) else { return }
                    SFXManager.shared.haptic(.light)
                    degisiyor(l)
                    birakildi(l)
                }))
        }
        .frame(height: 44)
        .allowsHitTesting(acik)
        .opacity(acik ? 1 : SKSegmentSecici<Int>.kilitliOpaklik)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: erisimEtiketi))
        .accessibilityValue(Text(verbatim: erisimDegeri))
        .accessibilityAdjustableAction { yon in
            guard acik else { return }
            let l = SKP08Saf.adimla(deger, yon: yon == .increment ? 1 : -1, min: min, max: max, adim: adim)
            guard l != deger else { return }
            degisiyor(l)
            birakildi(l)
        }
    }
}

/// P10 KUYRUK K4 elle test (2026-11-06, SK-545): SwiftUI `DragGesture` — `simultaneousGesture` olsa bile — sürgünün
/// üstünden dikey çekişte sayfayı KAYDIRMIYORDU (aynı çekiş 60 pt alttaki satırdan −319 pt, sürgüden 0 pt). Yatay hareket
/// UIKit'te yakalanır: `gestureRecognizerShouldBegin` yalnız YATAY BASKINSA evet der → dikey çekişte pan hiç başlamaz ve
/// dokunuş ScrollView'ın pan'ına kalır. Dokunuş aynı görünümde `UITapGestureRecognizer` (anında tek karar).
private struct SKYatayHareketYakalayici: UIViewRepresentable {
    let surukle: (CGFloat, CGFloat) -> Void
    let birak: () -> Void
    let dokun: (CGFloat, CGFloat) -> Void

    func makeCoordinator() -> Koordinator { Koordinator() }

    func makeUIView(context: Context) -> UIView {
        let v = UIView()
        v.backgroundColor = .clear
        v.isAccessibilityElement = false
        let pan = UIPanGestureRecognizer(target: context.coordinator, action: #selector(Koordinator.pan(_:)))
        pan.delegate = context.coordinator
        v.addGestureRecognizer(pan)
        v.addGestureRecognizer(UITapGestureRecognizer(target: context.coordinator, action: #selector(Koordinator.tap(_:))))
        context.coordinator.ust = self
        return v
    }

    func updateUIView(_ v: UIView, context: Context) { context.coordinator.ust = self }

    final class Koordinator: NSObject, UIGestureRecognizerDelegate {
        var ust: SKYatayHareketYakalayici?

        @objc func pan(_ g: UIPanGestureRecognizer) {
            guard let v = g.view, let ust else { return }
            switch g.state {
            case .began, .changed: ust.surukle(g.location(in: v).x, v.bounds.width)
            case .ended, .cancelled, .failed: ust.birak()
            default: break
            }
        }

        @objc func tap(_ g: UITapGestureRecognizer) {
            guard let v = g.view, let ust, g.state == .ended else { return }
            ust.dokun(g.location(in: v).x, v.bounds.width)
        }

        /// Pan yalnız yatay baskınsa başlar; dikeyde başlamaz → hareket sayfanın.
        func gestureRecognizerShouldBegin(_ g: UIGestureRecognizer) -> Bool {
            guard let p = g as? UIPanGestureRecognizer else { return true }
            let t = p.translation(in: p.view)
            let h = t == .zero ? p.velocity(in: p.view) : t
            return SKP08Saf.yatayBaskin(dx: Double(h.x), dy: Double(h.y))
        }
    }
}

// MARK: - Satır yardımcıları

private struct SKP08Hucre: View {
    let etiket: String
    let deger: String
    var renk: Color = .rdlMetin

    var body: some View {
        HStack {
            Text(verbatim: etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Spacer(minLength: normalizeWidth(8))
            Text(verbatim: deger).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(renk).skTekSatir()
        }
    }
}

// MARK: - Kare 1 · YENİ POZİSYON kutusu

/// Pilot `liveOrder` (P08-T004:327-335). Seçenekler yalnız ders sabitlerinden (çağıranın `SKTasfiyeKurulumu`su);
/// BÜYÜKLÜK · LIQ · ÜCRET satırları önizleme ucundan, eşleşmiyorsa «—». OPEN kapısı `SKP08Saf.acilisBeklemesi`.
// MÜHÜR 2026-11-02 — SKP08PozisyonKutusu: I-P08a pilot kare 1, tek çağıran SKKalipTasfiye
struct SKP08PozisyonKutusu: View {
    /// `SYM` tabanı (BTCUSDT → BTC), ders sabitinden.
    let taban: String
    let teminatlar: [Int]
    let kaldiracAraligi: (min: Int, max: Int, adim: Int)
    let ucretEtiketi: String
    let yon: SKTrainTasfiyeYonu
    let kaldirac: Int
    let teminat: Int
    let onizleme: SKTrainTasfiyeOnizlemesi.Acilis?
    let bekleme: SKP08Saf.AcilisBeklemesi?
    let mesgul: Bool
    /// 554 · rol 5: kutunun tek satırları TUŞUN ÜSTÜNDE — önizleme okunamadı (soluk) · OPEN'ın cevabı (renk hata sınıfından).
    var onizlemeNotu: String? = nil
    var karar: (metin: String, renk: Color)? = nil
    /// I-P08c: ⓘ ikinci katmanı «IF YOU OPEN NOW» (`SKP08Sunum.ikinciKatman(acilis:)`; eşleşen önizleme yoksa boş).
    var bilgiCanli: [SKCanliDeger] = []
    let yonSec: (SKTrainTasfiyeYonu) -> Void
    let teminatSec: (Int) -> Void
    let kaldiracDegisiyor: (Int) -> Void
    let kaldiracBirakildi: (Int) -> Void
    let ac: () -> Void

    var body: some View {
        let dil = AppLocale.paraDili
        let o = onizleme
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack {
                Text(verbatim: AppLocale.t("sk.train.p08.yeniPozisyon", value: "NEW POSITION"))
                    .rdlYazi(.kartBasligi).foregroundStyle(Color.rdlMetin).skTekSatir()
                // Pilot `liveOrder` ⓘ başlığın hemen ardında.
                SKBilgiDugmesi(kimlik: SKP08Sunum.bilgiKimligi, canli: bilgiCanli,
                               canliBasligi: bilgiCanli.isEmpty ? nil : SKP08Sunum.simdiAcarsan)
                Spacer(minLength: 0)
                Text(verbatim: AppLocale.t("sk.train.p08.izole", value: "ISOLATED"))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            }
            SKSegmentSecici(ogeler: SKTrainTasfiyeYonu.allCases.map { .init(deger: $0, ad: SKP08Sunum.yon($0)) },
                            secili: yon, acik: !mesgul) { yonSec($0) }
            HStack(spacing: normalizeWidth(8)) {
                Text(verbatim: AppLocale.t("sk.train.p08.teminat", value: "MARGIN"))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                SKSegmentSecici(ogeler: teminatlar.map { .init(deger: $0, ad: SKSanalDolar.metin(Double($0), dil: dil)) },
                                secili: teminat, acik: !mesgul) { teminatSec($0) }
            }
            HStack {
                Text(verbatim: AppLocale.t("sk.train.p08.kaldirac", value: "LEVERAGE"))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: 0)
                Text(verbatim: SKP08Sunum.kaldirac(kaldirac, dil: dil))
                    .rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
            }
            SKKaldiracKaydirici(deger: kaldirac, min: kaldiracAraligi.min, max: kaldiracAraligi.max, adim: kaldiracAraligi.adim,
                                acik: !mesgul, erisimEtiketi: AppLocale.t("sk.train.p08.kaldirac", value: "LEVERAGE"),
                                erisimDegeri: SKP08Sunum.kaldirac(kaldirac, dil: AppLocale.paraDili),
                                degisiyor: kaldiracDegisiyor, birakildi: kaldiracBirakildi)
            SKP08Hucre(etiket: AppLocale.t("sk.train.p08.buyukluk", value: "SIZE"),
                       deger: o.map { b in
                           [SKSanalDolar.metin(SKTrainPara.dolar(b.buyuklukP1x), dil: dil),
                            b.adet.map { [SKSayi.sayi($0, hane: 4, dil: dil), taban].joined(separator: " ") } ?? "—"].joined(separator: " · ")
                       } ?? "—")
            SKP08Hucre(etiket: AppLocale.t("sk.train.p08.liq", value: "LIQ"),
                       deger: o.flatMap { b in
                           b.mesafe.map { m in
                               [SKP08Sunum.cizgi(b.tasfiyeFiyati, dil: dil), SKP08Sunum.yuzde(m.yuzde, dil: dil),
                                SKP08Sunum.atr(m.atr, dil: dil)].joined(separator: " · ")
                           }
                       } ?? "—")
            SKP08Hucre(etiket: ucretEtiketi,
                       deger: o?.acilisUcretiP1x.map { SKP08Sunum.ucret(p1x: $0, dil: dil) } ?? "—",
                       renk: .rdlZarar)
            if let onizlemeNotu {
                SKYuzeyDurumu(metin: onizlemeNotu, renk: .rdlSoluk)
            }
            if let karar {
                SKYuzeyDurumu(metin: karar.metin, renk: karar.renk)
            }
            SKPiyasaBirincilTus(metin: String(format: AppLocale.t("sk.train.p08.ac", value: "OPEN %1$@ %2$@"),
                                              SKP08Sunum.yon(yon), SKP08Sunum.kaldirac(kaldirac, dil: dil)),
                                acik: bekleme == nil && !mesgul,
                                sebep: Self.sebep(bekleme),
                                yukleniyor: mesgul, bas: ac)
        }
        .padding(normalize(12))
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
    }

    /// Kilit sebebi tek satır (KARAR 97); önizleme gelmeden yalnız sönük tuş (sebep yok).
    static func sebep(_ b: SKP08Saf.AcilisBeklemesi?) -> String? {
        switch b {
        case .cevrimdisi: return AppLocale.t("sk.train.p08.cevrimdisi", value: "OFFLINE: no live price, OPEN waits.")
        case .reddedildi: return AppLocale.t("sk.train.tasfiye.red", value: "That leverage would liquidate you now.")
        case .saatOturuyor: return AppLocale.t("sk.train.tasfiye.saatOturuyor", value: "The hourly candle is settling. Opening in a few seconds.")
        case .yetersiz: return AppLocale.t("sk.train.p08.yetersiz", value: "NOT ENOUGH VIRTUAL $")
        case .onizlemeYok, nil: return nil
        }
    }
}

// MARK: - Kare 1–3 · açık pozisyon satırı

/// Pilot `livePos` + `posCard` (P08-T004:262-264, :336-343). Her sayı `gorunurDurum`dan; canlı alanlar yoksa «—» ve
/// «Price feed offline. Distance paused.» (KARAR 97). Ara hâller (§3 ders 4): tasfiye bekliyor → «LIQUIDATING…»,
/// kaydırıcı + CLOSE kilitli; funding anı geçti → bekleme satırı.
// MÜHÜR 2026-11-02 — SKP08PozisyonSatiri: I-P08a pilot kare 1–3, tek çağıran SKKalipTasfiye
struct SKP08PozisyonSatiri: View {
    /// `SYM` sabiti (ham `BTCUSDT`); ekranda kısa ad `BTC 25x` (X153 · `SKDefterSunum.kisaAd`).
    let sembol: String
    let g: SKTrainTasfiyeGorunurDurumu
    let ucretEtiketi: String
    let kaldiracAraligi: (min: Int, max: Int, adim: Int)
    /// Sürüklerken kaldıraç önizlemesinin yeni çizgisi (şimdiki taslağınsa); `nil` = sunucunun çizgisi.
    let onizlemeCizgi: Double?
    /// Sunucu canlı alanları verdi ve son okuma başarılı.
    let canliVar: Bool
    let kaldiracTaslak: Int?
    let not: SKP08Saf.KaldiracNotu?
    let mesgul: Bool
    /// 554 · rol 5: CLOSE / kaldıraç kararının cevabı TUŞUN ÜSTÜNDE (kartın altına düşen satır sekme çubuğunun
    /// arkasında kalıyordu — pencere 09:09 409 OFFLINE).
    var karar: (metin: String, renk: Color)? = nil
    /// I-P08c: pozisyon başlığının ⓘ satırları (`SKP08Sunum.ikinciKatman(pozisyon:)`).
    var bilgiCanli: [SKCanliDeger] = []
    let kaldiracDegisiyor: (Int) -> Void
    let kaldiracBirakildi: (Int) -> Void
    let kapat: () -> Void
    /// X347b: funding anı tetiği (arka plandaki iki anlık takvim artırır; kart o anda yeniden çizilir).
    @State private var fundingTiki = 0

    var body: some View {
        let dil = AppLocale.paraDili
        let m = canliVar ? g.mesafe : nil
        let renk = canliVar ? SKP08Sunum.renk(g.bant) : Color.rdlSoluk
        // X347 (554 K1'in devamı): kartın zamana bağlı TEK çizimi ara hâldir (funding anı geçti → «bekleniyor»); o an için
        // iki anlık takvim yeter. Sayaç metni kendi yaprağında (`fundingSatiri`, funding anına sayan `CountdownSchedule`):
        // eskiden bütün kart (kaydırıcı, mesafe, tuşlar) sayaç takviminin kapanışındaydı, son 5 dakikada saniyede bir kurulurdu.
        // X347b: kart takvimsiz; funding anında yalnız arka plandaki boş tetik yaprağı uyanır (`fundingTiki`) ve kartı
        // yeniden çizdirir. Kimlik yalnız o yaprakta (yeni funding anında anlar yeniden kurulur): kaldıraç sürgüsünün
        // durumu ve sürüklemesi kimliğin kapsamı dışında, funding anında sıfırlanmaz.
        let _ = fundingTiki
        let simdiMs = SKTrainZaman.simdi(Date()).timeIntervalSince1970 * 1_000
        let ara = SKP08Saf.araHal(g, simdiMs: simdiMs)
        let kilitli = mesgul || ara == .tasfiyeEdiliyor
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                SKRozet(metin: SKP08Sunum.yon(g.yon), renk: g.yon == .long ? .rdlVeri : .rdlZarar)
                Text(verbatim: [SKDefterSunum.kisaAd(sembol), SKP08Sunum.kaldirac(g.kaldirac, dil: dil)].joined(separator: " "))
                    .rdlYazi(.kartBasligi).foregroundStyle(Color.rdlMetin).skTekSatir()
                Text(verbatim: AppLocale.t("sk.train.p08.izole", value: "ISOLATED"))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                // Pilot `posHead` :258 — ⓘ İZOLE'nin ardında, K/Z'den önce.
                SKBilgiDugmesi(kimlik: SKP08Sunum.bilgiKimligi, canli: bilgiCanli)
                Spacer(minLength: 0)
                let kz = canliVar ? g.kzNetP1x.map(SKTrainPara.dolar) : nil
                Text(verbatim: kz.map { SKSanalDolar.pnl($0, dil: dil) } ?? "—")
                    .rdlYazi(.buyukDeger).monospacedDigit()
                    .foregroundStyle(kz.map { skParaYonRengi($0) } ?? Color.rdlSoluk).skTekSatir()
            }
            HStack(alignment: .top, spacing: normalizeWidth(12)) {
                VStack(spacing: normalizeHeight(4)) {
                    SKP08Hucre(etiket: AppLocale.t("sk.m3.piyasa.grafik.giris", value: "ENTRY"),
                               deger: SKSayi.fiyat(g.giris, dil: dil, hane: 2))
                    SKP08Hucre(etiket: AppLocale.t("sk.train.p08.mark", value: "MARK PRICE"),
                               deger: canliVar ? g.markFiyat.map { SKSayi.fiyat($0, dil: dil, hane: 2) } ?? "—" : "—",
                               renk: canliVar ? .rdlVeri : .rdlSoluk)
                }
                VStack(spacing: normalizeHeight(4)) {
                    SKP08Hucre(etiket: AppLocale.t("sk.train.p08.liq", value: "LIQ"),
                               deger: SKP08Sunum.cizgi(onizlemeCizgi ?? g.tasfiyeFiyati, dil: dil),
                               renk: onizlemeCizgi == nil ? .rdlZarar : .rdlAmber)
                    SKP08Hucre(etiket: AppLocale.t("sk.train.p08.teminat", value: "MARGIN"),
                               deger: SKSanalDolar.metin(SKTrainPara.dolar(g.teminatP1x), dil: dil))
                }
            }
            SKP08Hucre(etiket: ucretEtiketi,
                       deger: canliVar ? g.ucretP1x.map { SKP08Sunum.ucret(p1x: $0, dil: dil) } ?? "—" : "—",
                       renk: .rdlZarar)
            HStack(alignment: .firstTextBaseline) {
                Text(verbatim: AppLocale.t("sk.train.p08.tasfiyeye", value: "TO LIQUIDATION"))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: 0)
                Text(verbatim: m.map { SKP08Sunum.yuzde($0.yuzde, dil: dil) } ?? "—")
                    .rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(renk).skTekSatir()
                Text(verbatim: m.map { SKP08Sunum.atr($0.atr, dil: dil) } ?? "")
                    .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(renk).skTekSatir()
            }
            SKTasfiyeGostergesi(mesafeAtr: m?.atr, bant: canliVar ? g.bant : nil, olcek: g.olcekAtr,
                                centikler: [g.esikAtr.uyari, g.esikAtr.veri])
            durumSatiri(ara: ara)
            fundingSatiri(ara: ara, dil: dil)
            HStack {
                Text(verbatim: AppLocale.t("sk.train.p08.kaldirac", value: "LEVERAGE"))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: 0)
                Text(verbatim: SKP08Sunum.kaldirac(kaldiracTaslak ?? g.kaldirac, dil: dil))
                    .rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
            }
            SKKaldiracKaydirici(deger: kaldiracTaslak ?? g.kaldirac, min: kaldiracAraligi.min, max: kaldiracAraligi.max,
                                adim: kaldiracAraligi.adim, acik: !kilitli && canliVar,
                                erisimEtiketi: AppLocale.t("sk.train.p08.kaldirac", value: "LEVERAGE"),
                                erisimDegeri: SKP08Sunum.kaldirac(kaldiracTaslak ?? g.kaldirac, dil: AppLocale.paraDili),
                                degisiyor: kaldiracDegisiyor, birakildi: kaldiracBirakildi)
            notSatiri
            if let karar {
                SKYuzeyDurumu(metin: karar.metin, renk: karar.renk)
            }
            SKPiyasaIkincilTus(metin: ara == .tasfiyeEdiliyor
                                   ? AppLocale.t("sk.train.tasfiye.tasfiyeEdiliyor", value: "LIQUIDATING…")
                                   : AppLocale.t("sk.train.p08.kapat", value: "CLOSE POSITION"),
                               renk: .rdlMetin, acik: !kilitli && canliVar,
                               // İniş d1 Z3: canlı yoksa CLOSE kaydırıcıyla aynı kuralla kilitli + sebep (sunucu da 409 der).
                               sebep: canliVar || ara == .tasfiyeEdiliyor ? nil
                                   : AppLocale.t("sk.train.p08.akisYok", value: "Price feed offline. Distance paused."),
                               yukleniyor: mesgul, bas: kapat)
        }
        .background {
            TimelineView(.explicit(Self.fundingAnlari(g.funding.sonrakiMs))) { an in
                Color.clear.onChange(of: an.date) { _, _ in fundingTiki &+= 1 }
            }
            .id(g.funding.sonrakiMs)   // X347b: anlar kurulumda sabit — yeni funding anında iki anlık takvim yeniden kurulur
        }
        .padding(normalize(12))
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
        .overlay(RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
            .stroke(canliVar && g.uyari == true ? Color.rdlZarar : Color.clear, lineWidth: 1))
    }

    /// Tek satır öncelik: tasfiye ediliyor → fiyat akışı yok → < 1 ATR uyarısı (sunucunun `uyari`sı).
    @ViewBuilder
    private func durumSatiri(ara: SKP08Saf.AraHal?) -> some View {
        if ara == .tasfiyeEdiliyor {
            SKYuzeyDurumu(metin: AppLocale.t("sk.train.p08.tasfiyeEdiliyorSatir",
                                             value: "Mark price crossed your line. The exchange is closing it."), renk: .rdlZarar)
        } else if !canliVar {
            SKYuzeyDurumu(metin: AppLocale.t("sk.train.p08.akisYok", value: "Price feed offline. Distance paused."), renk: .rdlAmber)
        } else if g.uyari == true {
            SKYuzeyDurumu(metin: AppLocale.t("sk.train.tasfiye.uyari", value: "Liquidation is under one hourly range away."),
                          renk: .rdlZarar)
        }
    }

    /// Kartın yeniden kurulacağı anlar (cihaz ekseninde): sunucunun funding anı ve bir saniye sonrası (ara hâl `>=` ile
    /// döner; ikinci an kayan nokta payı). Sunucu farkı düşülür — takvim cihaz saatiyle çalışır.
    private static func fundingAnlari(_ sonrakiMs: Double) -> [Date] {
        let simdi = Date()
        let an = Date(timeIntervalSince1970: sonrakiMs / 1_000).addingTimeInterval(-SKTrainZaman.simdi(simdi).timeIntervalSince(simdi))
        return [an, an.addingTimeInterval(1)]
    }

    /// FONLAMA net + sıradaki an (sunucu saati); an geçtiyse kayıt beklenir (sessiz donma yok).
    @ViewBuilder
    private func fundingSatiri(ara: SKP08Saf.AraHal?, dil: SKParaDili) -> some View {
        let net = SKTrainPara.dolar(g.funding.netP1x)
        HStack {
            Text(verbatim: AppLocale.t("sk.train.etiket.funding", value: "FUNDING"))
                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Spacer(minLength: normalizeWidth(8))
            if ara == .fundingBekliyor {
                Text(verbatim: AppLocale.t("sk.train.tasfiye.fundingBekliyor", value: "Funding record is pending."))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlAmber).skTekSatir()
            } else {
                // X347: sayaç kadansın çözünürlüğünde, tek kapıdan (`SKM3Bicim.geriSayim`): uzakken «7 sa 3 dk», son 5
                // dakikada saniye. 5 dk – 1 sa bandında «59:50» onar onar atlıyordu (takvim 10 sn). Kendi yaprağında.
                SKSayacTakvimi(CountdownSchedule(deadline: Date(timeIntervalSince1970: g.funding.sonrakiMs / 1_000))) { an in
                let simdiMs: Double = SKTrainZaman.simdi(an.date).timeIntervalSince1970 * 1_000   // sayaç da SUNUCU saatinde
                Text(verbatim: String(format: AppLocale.t("sk.train.p08.fundingSonraki", value: "%1$@ · next in %2$@"),
                                      SKSanalDolar.pnl(net, dil: dil), SKM3Bicim.geriSayim((g.funding.sonrakiMs - simdiMs) / 1_000)))
                    .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(skParaYonRengi(net)).skTekSatir()
                    .accessibilityLabel(String(format: AppLocale.t("sk.train.p08.fundingSonraki", value: "%1$@ · next in %2$@"),
                                               SKSanalDolar.pnl(net, dil: dil),
                                               SKM3Bicim.geriSayimSesli((g.funding.sonrakiMs - simdiMs) / 1_000)))
                }
            }
        }
    }

    @ViewBuilder
    private var notSatiri: some View {
        switch not {
        case .reddedildi:
            SKYuzeyDurumu(metin: AppLocale.t("sk.train.tasfiye.red", value: "That leverage would liquidate you now."), renk: .rdlAmber)
        case .kisildi(let l):
            // Sunucu metni + gerçek L' (plan «kısıldı + gerçek L' satırı»; sayı sunucunun `kaldirac`ı).
            SKYuzeyDurumu(metin: [AppLocale.t("sk.train.tasfiye.kisildi", value: "Not enough VIRTUAL $ to go lower."),
                                  SKP08Sunum.kaldirac(l, dil: AppLocale.paraDili)].joined(separator: " · "), renk: .rdlAmber)
        case nil:
            SKYuzeyDurumu(metin: AppLocale.t("sk.train.p08.boyutSabit", value: "Size stays. Margin moves in or out."))
        }
    }
}
