//
//  SKP08Karnesi.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P08 son kapanış (kare 5) + karne (kalıp `tasfiye`)
//
//  ═══ NE (P08-PLAN §2 kare 5 · §3 I-P08b) ════════════════════════════════════
//  Kapanan pozisyonun kartı, pilot P08-T004 `resultHTML(o, deep)` (:267-289) sırasıyla:
//    · başlık `LAST CLOSE` + süre (sunucunun `sureMs`i; cümledeki `sure` değeriyle aynı biçim `SKM3Bicim.gecen`)
//    · rozet LIQUIDATED (zarar) / CLOSED (soluk) + `LONG 50x · $100.00`
//    · tasfiye dökümü (LKQGRXRH): PRICE LOSS · EXIT FEE · 0.1% · MAINTENANCE LEFT · = MARGIN · OPEN FEE · 0.1%
//    · BREAK-EVEN MOVE ($ · % · ATR) · ATR AT OPEN · 1H
//  Pilotun büyük NET'i ile oyuncu kapanışının GROSS · FEE satırları genel tur bölümündedir (`SKTurSonucu`: GROSS
//  RESULT · FEE · FUNDING · NET RESULT, aynı `sonuc`) — ikinci kez yazılmaz (P01 NET emsali); tasfiyede GROSS RESULT,
//  PRICE LOSS'un aynı sayısı olduğu için orada gizlenir. Pilotun «Closed by the exchange at …» alt satırı öğretmen
//  cümlesinin ilk satırıdır (`tasfiyeCumleleri` `borsaKapatti`/`senKapattin`) — kartta tekrar yok. Cümle `SKKarne` ›
//  `SKOgretmenCumlesi` (karnenin `cumle`si = son kapanan pozisyonun, açık pozisyonda null). Karne bölümü: POSITIONS ·
//  sefer IFLAS ise «Campaign over» (P02 rolü). ERKEN OKUDUN rozeti çizilmez (§4 S5, sunucuda `rozetId` yok).
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · `sk_train_guard` T1) ════════════════════
//  Her sayı kapanışın `sonuc`undan (Server `kalip/tasfiye.ts › kapanisAdimi`): brüt · ücretler · kalan bakım · teminat
//  defterin cent'i (P1X), başa baş ve ATR sunucunun $'ı. Ücret ve kayıplar pilot gibi eksi yazılır: işaret METNE eklenir
//  (sayı çevrilmez, P06 `eksi` emsali). Oran ders sabiti `FEE` → baz puan. Alan yoksa «—».
//
//  ═══ SAF KATMAN ═════════════════════════════════════════════════════════════
//  `P08-SAF:BAS … P08-SAF:SON` yalnız Foundation: `sk_p08_karne_guard` bloğu keser, swiftc'de probe ile derler ve
//  Server S-P08 kalıbının kendi uçtan uca çıktısıyla (gerçek USDⓈ-M mark mumları) pilot kuralına karşı EN + TR sınar.
//

import SwiftUI

// P08-SAF:BAS
/// P08 son kapanışın ve karnenin sunumu — girdi sunucunun `sonuc`u / karnesi, çıktı hazır dize + rol.
enum SKP08KarneSunum {
    enum Rol: String, Equatable {
        case metin, soluk, veri, zarar
    }

    struct Satir: Equatable {
        let etiket: String
        let deger: String
        let rol: Rol
        /// Değerin sonuna ` · ` ile eklenen VERİ rolündeki parça (Z1: pilot :285 BAŞA BAŞ `<span class="veri">0.41 ATR</span>`).
        var ek: String? = nil
    }

    struct Kapanis: Equatable {
        /// `LAST CLOSE`.
        let baslik: String
        /// `15:35:59` (sunucunun `sureMs`i); alan yoksa «—».
        let sure: String
        /// LIQUIDATED / CLOSED + rolü.
        let rozet: String
        let rozetRolu: Rol
        /// `LONG 50x · $100.00`.
        let ozet: String
        let satirlar: [Satir]
    }

    /// Sözlük: uygulamada `AppLocale.t`, sınavda `Localizable.strings`.
    struct Sozluk {
        let dil: SKParaDili
        let t: (_ anahtar: String, _ varsayilan: String) -> String
    }

    /// Kapanan pozisyonun kartı; `kapanis` alanı yoksa `nil`. `ucretOrani` dersin `FEE` sabiti (0.001 → «0.1%»).
    static func kapanis(_ s: [String: SKHamJSON], ucretOrani: Double?, soz: Sozluk) -> Kapanis? {
        guard let tur = metin(s["kapanis"]), tur == "tasfiye" || tur == "oyuncu" else { return nil }
        let dil = soz.dil
        let tasfiye = tur == "tasfiye"
        let oran = ucretOrani.map { SKSayi.bps($0 * 10_000, dil: dil) }
        func ucretli(_ p1x: Int?) -> String {
            guard let p1x else { return "—" }
            return eksi(p1x, dil) + (oran.map { " · " + $0 } ?? "")
        }
        var satirlar: [Satir] = []
        if tasfiye {
            // LKQGRXRH: fiyat kaybı + çıkış ücreti + kalan bakım = teminat; açılış ücreti bakiyeden (pilot :279-283).
            satirlar += [
                Satir(etiket: soz.t("sk.train.p08.karne.fiyatKaybi", "PRICE LOSS"),
                      deger: p1x(s["brutP1x"]).map { SKSanalDolar.metin(SKTrainPara.dolar($0), dil: dil) } ?? "—",
                      rol: kayipRolu(p1x(s["brutP1x"]))),
                Satir(etiket: soz.t("sk.train.p08.karne.cikisUcreti", "EXIT FEE"), deger: ucretli(p1x(s["cikisUcretiP1x"])),
                      rol: kayipRolu(p1x(s["cikisUcretiP1x"]))),
                Satir(etiket: soz.t("sk.train.p08.karne.kalanBakim", "MAINTENANCE LEFT"),
                      deger: p1x(s["kalanBakimP1x"]).map { eksi($0, dil) } ?? "—", rol: kayipRolu(p1x(s["kalanBakimP1x"]))),
                Satir(etiket: soz.t("sk.train.p08.karne.teminat", "= MARGIN"),
                      deger: p1x(s["teminatP1x"]).map { eksi($0, dil) } ?? "—", rol: kayipRolu(p1x(s["teminatP1x"]))),
                Satir(etiket: soz.t("sk.train.p08.karne.acilisUcreti", "OPEN FEE"), deger: ucretli(p1x(s["acilisUcretiP1x"])),
                      rol: kayipRolu(p1x(s["acilisUcretiP1x"]))),
            ]
        }
        let yon = metin(s["yon"])
        let bb = nesne(s["basaBas"])
        let basaBas: String
        var basaBasAtr: String?
        if let h = sayi(bb["hareket"]), let y = sayi(bb["yuzde"]), let yon {
            // Pilot :285 `(long ? '+' : '-') + '$' + fmt(d, 2) · pctS(p)` metin + ` · <span veri>CK.fmt(atr, 2) ATR</span>` veri (Z1).
            basaBas = (yon == "long" ? "+" : "-") + SKSayi.fiyat(h, dil: dil, hane: 2) + " · " + yuzde(y, 2, dil)
            basaBasAtr = sayi(bb["atr"]).map { SKSayi.sayi($0, hane: 2, dil: dil) + " ATR" }
        } else {
            basaBas = "—"
        }
        satirlar.append(Satir(etiket: soz.t("sk.train.ikiplan.basaBasHareketi", "BREAK-EVEN MOVE"), deger: basaBas, rol: .metin, ek: basaBasAtr))
        let atr = nesne(s["atr"])
        let aralik = metin(atr["aralik"]).map { SKTrainZaman.aralik($0, dil: dil) } ?? "—"
        satirlar.append(Satir(etiket: String(format: soz.t("sk.train.p08.karne.acilistaAtr", "ATR AT OPEN · %@"), aralik),
                              deger: sayi(atr["acilis"]).map { SKSayi.fiyat($0, dil: dil, hane: 2) } ?? "—", rol: .veri))
        let kaldirac = sayi(s["kaldirac"]).map { SKSayi.kaldirac($0, dil: dil, hane: 0) } ?? "—"
        let teminat = p1x(s["teminatP1x"]).map { SKSanalDolar.metin(SKTrainPara.dolar($0), dil: dil) } ?? "—"
        return Kapanis(
            baslik: soz.t("sk.train.p05.sonKapanis", "LAST CLOSE"),
            sure: sayi(s["sureMs"]).map { SKM3Bicim.gecen($0 / 1000) } ?? "—",
            // KARAR 57 (orkestra 2026-11-02): TR terim «likide» ailesi — Terminal pozisyon rozetiyle tek söz (LIQUIDATED / LİKİDE EDİLDİ).
            rozet: tasfiye ? soz.t("sk.m3.piyasa.pozisyon.likide", "LIQUIDATED") : soz.t("sk.m3.piyasa.pozisyon.kapandi", "CLOSED"),
            rozetRolu: tasfiye ? .zarar : .soluk,
            ozet: (yon.map { $0 == "long" ? soz.t("sk.terminal.long", "LONG") : soz.t("sk.terminal.short", "SHORT") } ?? "—")
                + " " + kaldirac + " · " + teminat,
            satirlar: satirlar)
    }

    /// Karne bölümü: POSITIONS (sunucunun `pozisyon`u) · sefer IFLAS ise «Campaign over» (P02 iflas rolü).
    static func karne(_ k: [String: SKHamJSON], soz: Sozluk) -> [Satir] {
        var out: [Satir] = []
        if let n = sayi(k["pozisyon"]) {
            out.append(Satir(etiket: soz.t("sk.train.p08.karne.pozisyon", "POSITIONS"),
                             deger: SKSayi.sayi(n, hane: 0, dil: soz.dil), rol: .metin))
        }
        if metin(k["seferSonu"]) == "IFLAS" {
            out.append(Satir(etiket: soz.t("sk.train.p02.seferBitti", "Campaign over"), deger: "", rol: .zarar))
        }
        return out
    }

    /// X198 · döküm satırının rolü BASILAN değerden (rol kuralı, `SKKarne.renk` / `skParaYonRengi` emsali): değer yok
    /// («—») ya da sente sıfır («$0.00») → soluk; öteki → zarar. Ham `p1x`in işaretine/varlığına bakılmaz.
    static func kayipRolu(_ p1x: Int?) -> Rol {
        guard let p1x, SKSanalDolar.yon(SKTrainPara.dolar(p1x)) != 0 else { return .soluk }
        return .zarar
    }

    /// Pilot `usd(-x)`: kayıp/ücret eksi işaretli (KARAR 52 d, ASCII `-` `$`dan önce); sıfır işaretsiz. İşaret metne eklenir.
    static func eksi(_ p1x: Int, _ dil: SKParaDili) -> String {
        let usd = SKTrainPara.dolar(p1x)
        let m = SKSanalDolar.metin(usd, dil: dil)
        return SKSanalDolar.yon(usd) == 0 ? m : "-" + m
    }

    /// Pilot `pctS` (`CK.yuzde(p, 2)`): işaretsiz yüzde, EN `0.20%` · TR `%0,20`.
    static func yuzde(_ p: Double, _ hane: Int, _ dil: SKParaDili) -> String {
        SKSayi.yuzdeIsaretsiz(p, dil: dil, hane: hane)
    }

    private static func nesne(_ v: SKHamJSON?) -> [String: SKHamJSON] {
        if case .nesne(let o)? = v { return o }
        return [:]
    }

    private static func metin(_ v: SKHamJSON?) -> String? {
        if case .metin(let s)? = v { return s }
        return nil
    }

    private static func sayi(_ v: SKHamJSON?) -> Double? {
        guard case .sayi(let n)? = v, n.isFinite else { return nil }
        return n
    }

    private static func p1x(_ v: SKHamJSON?) -> Int? {
        guard let n = sayi(v), n == n.rounded() else { return nil }
        return Int(exactly: n)
    }
}
// P08-SAF:SON

// MARK: - Görünüm

/// Kapanan P08 pozisyonunun kartı (pilot kare 5). Satırlar saf katmandan; burada yalnız çizim.
struct SKP08SonKapanis: View {
    let tur: SKTrainTurDTO
    let ucretOrani: Double?

    var body: some View {
        if let s = tur.sonuc, let k = SKP08KarneSunum.kapanis(s, ucretOrani: ucretOrani, soz: .uygulama) {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                    Text(verbatim: k.baslik).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    Spacer(minLength: 0)
                    Text(verbatim: k.sure).rdlYazi(.etiket).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                }
                HStack(spacing: normalizeWidth(6)) {
                    SKRozet(metin: k.rozet, renk: Self.renk(k.rozetRolu))
                    Text(verbatim: k.ozet).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
                    Spacer(minLength: 0)
                }
                ForEach(Array(k.satirlar.enumerated()), id: \.offset) { _, s in
                    if let ek = s.ek {
                        // Z1: değer rolünde metin + ` · ` + veri rolünde parça (pilot BAŞA BAŞ «0.41 ATR»), tek satır.
                        HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                            Text(verbatim: s.etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                            Spacer(minLength: 0)
                            (Text(verbatim: s.deger + " · ").foregroundColor(Self.renk(s.rol))
                             + Text(verbatim: ek).foregroundColor(Self.renk(.veri)))
                                .rdlYazi(.satirMetni).monospacedDigit().skTekSatir()
                        }
                    } else {
                        SKKarneSatiri(etiket: s.etiket, deger: s.deger, renk: Self.renk(s.rol))
                    }
                }
            }
        }
    }

    /// Rol → renk (tek tablo; P06/P07 karnesiyle aynı roller).
    static func renk(_ r: SKP08KarneSunum.Rol) -> Color {
        switch r {
        case .metin: return .rdlMetin
        case .soluk: return .rdlSoluk
        case .veri: return .rdlVeri
        case .zarar: return .rdlZarar
        }
    }
}

/// P08 karne bölümü (`SKKalipKarnesi` › `case "P08"`).
struct SKP08Karnesi: View {
    let karne: [String: SKHamJSON]

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            ForEach(Array(SKP08KarneSunum.karne(karne, soz: .uygulama).enumerated()), id: \.offset) { _, s in
                if s.deger.isEmpty {
                    // IFLAS: P02 «Campaign over» rozeti (zarar), değer yok.
                    SKRozet(metin: s.etiket, renk: SKP08SonKapanis.renk(s.rol))
                } else {
                    SKKarneSatiri(etiket: s.etiket, deger: s.deger, renk: SKP08SonKapanis.renk(s.rol))
                }
            }
        }
    }
}

extension SKP08KarneSunum.Sozluk {
    /// Uygulama dili (`AppLocale`).
    static var uygulama: Self {
        .init(dil: AppLocale.paraDili, t: { AppLocale.t($0, value: $1) })
    }
}
