//
//  SKP18Karnesi.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P18 «Delta reading» karnesi (I-P18b ← Server S-P18-2 · e55c7669)
//
//  ═══ NE (pilot kare 5) ═════════════════════════════════════════════════════
//  `SeferDto.karne` / `araKarne` = `{tur, ders, puan}` (P17 emsali). Tur bölümü: HIT RATE (isabet / sayılan) · LAZY PICK
//  (tembel okuma + isabeti) · ROUND WON (`kazandi`, yalnız sunucu yazınca) · okumaların (H/A/D/B: n · isabet) ↔ piyasa
//  okumaları · SEÇİLMEDİ · VOID dipnotları (nodata · offline) · SURESI_DOLDU rozeti + sunucunun süre satırı. Ders
//  karnesi bugün yalnız cümlesiyle görünür (başlık sözü katalogda yok). Cümle `SKKarne`de (tur cümlesi, yoksa ders cümlesi).
//
//  ═══ HESAP YOK (§3.11 · KARAR 61) ═════════════════════════════════════════
//  Her sayı sunucunun (`SKTrainAkisKarnesi`); istemci yalnız biçimler. Oran yazılmaz: «isabet / sayılan» iki sayıdır.
//

import SwiftUI

struct SKP18Karnesi: View {
    let karne: [String: SKHamJSON]
    let seferAcik: Bool
    /// X210: sefer bitince oyuncu kalıbı değil bu karneyi görür → SIRADAKİ seçim kaydı burada da silinir.
    var seferId: String? = nil

    private var k: SKTrainAkisKarnesi? { SKTrainAkisKarnesi(.nesne(karne)) }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(AppLocale.t("sk.train.p18.karne.baslik", value: "Delta round"))
                    .rdlYazi(.kartBasligi)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Spacer(minLength: 0)
                if k?.tur.rozet == "SURESI_DOLDU" {
                    SKRozet(metin: AppLocale.t("sk.train.durum.suresiDoldu", value: "EXPIRED"), renk: .rdlSoluk)
                }
            }
            if let k {
                // Ders bölümünün başlık sözü Server kataloğunda yok (yeni TR satırı TR Onay ister) → ders karnesi bugün
                // yalnız cümlesiyle (`SKKarne`, tur cümlesi yoksa) görünür; iki «HIT RATE» satırı yan yana konmaz.
                turBolumu(k.tur)
            } else {
                // Şekil tutmadı: uydurma sayı yok, tek soluk satır.
                Text(verbatim: "—").rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
            }
        }
        .task(id: "\(seferId ?? "")|\(seferAcik)") {
            if let seferId { SKP18SecimKaydi.temizle(seferId: seferId, seferAcik: seferAcik) }
        }
    }

    // MARK: - Tur

    @ViewBuilder
    private func turBolumu(_ t: SKTrainAkisKarnesi.Tur) -> some View {
        let dil = AppLocale.paraDili
        if t.sayilan == 0 && seferAcik {
            satirMetni(AppLocale.t("sk.train.p18.karne.bos", value: "No round finished yet. Rewards come after 6 called windows."))
        }
        if seferAcik {
            satirMetni(AppLocale.t("sk.train.p18.karne.sayilan", SKSayi.sayi(Double(t.sayilan), hane: 0, dil: dil)))
        }
        cekirdek(sayilan: t.sayilan, isabet: t.isabet, tembel: t.tembel, kazandi: t.kazandi, secim: t.secim, piyasa: t.piyasa,
                 secilmedi: t.secilmedi, void: t.void)
        if let s = t.sureSatiri?.metin([:]) {
            satirMetni(s)
        }
    }

    // MARK: - Ortak çekirdek

    @ViewBuilder
    private func cekirdek(sayilan: Int, isabet: Int, tembel: SKTrainAkisKarnesi.Tembel?, kazandi: Bool?,
                          secim: SKTrainAkisKarnesi.Secim, piyasa: SKTrainAkisKarnesi.OkumaSayisi,
                          secilmedi: Int, void: SKTrainAkisKarnesi.VoidSatiri) -> some View {
        let dil = AppLocale.paraDili
        SKP18Satir(etiket: AppLocale.t("sk.train.p18.isabetOrani", value: "HIT RATE"),
                   deger: SKP18KarneSunum.isabet(isabet, sayilan, dil: dil))
        SKP18Satir(etiket: AppLocale.t("sk.train.p16.karne.tembelSecim", value: "LAZY PICK"),
                   deger: SKP18KarneSunum.tembel(tembel, dil: dil))
        if let kazandi {
            SKP18Satir(etiket: AppLocale.t("sk.train.p10.karne.kazandi", value: "ROUND WON"),
                       deger: kazandi ? AppLocale.t("sk.train.p10.karne.evet", value: "YES · beat the lazy pick")
                                      : AppLocale.t("sk.train.p10.karne.hayir", value: "NO · not above the lazy pick"),
                       rol: kazandi ? .kazanc : .soluk)
        }
        etiket(AppLocale.t("sk.train.p18.defter.okuma", value: "Your reads"))
        ForEach(SKTrainAkisOkuma.allCases, id: \.self) { o in
            let s = SKP18KarneSunum.secimSatiri(secim, o)
            SKP18Satir(etiket: SKP18Sunum.okumaAdi(o), deger: SKP18KarneSunum.secimSozu(s, dil: dil), rol: s.n > 0 ? .metin : .soluk)
        }
        etiket(AppLocale.t("sk.train.p18.defter.piyasa", value: "Market readings"))
        ForEach(SKTrainAkisOkuma.allCases, id: \.self) { o in
            let n = SKP18KarneSunum.piyasaSayisi(piyasa, o)
            SKP18Satir(etiket: SKP18Sunum.okumaAdi(o), deger: SKSayi.sayi(Double(n), hane: 0, dil: dil), rol: n > 0 ? .metin : .soluk)
        }
        SKP18Satir(etiket: AppLocale.t("sk.train.p03.secilmedi", value: "NOT PICKED"),
                   deger: SKSayi.sayi(Double(secilmedi), hane: 0, dil: dil), rol: .soluk)
        SKP18Satir(etiket: AppLocale.t("sk.train.p12.void", value: "VOID"),
                   deger: SKSayi.sayi(Double(void.n), hane: 0, dil: dil), rol: .soluk)
        if void.nodata > 0 { satirMetni(SKP18Sunum.voidDipnotu(.nodata)) }
        if void.offline > 0 { satirMetni(SKP18Sunum.voidDipnotu(.offline)) }
    }

    private func etiket(_ s: String) -> some View {
        Text(verbatim: s)
            .rdlYazi(.etiket)
            .foregroundStyle(Color.rdlSoluk)
            .skTekSatir()
            .padding(.top, normalizeHeight(4))
    }

    private func satirMetni(_ s: String) -> some View {
        Text(verbatim: s)
            .rdlYazi(.satirMetni)
            .foregroundStyle(Color.rdlSoluk)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Karne satırı: etiket solda, değer sağda.
private struct SKP18Satir: View {
    let etiket: String
    let deger: String
    var rol: SKP18Sunum.Rol = .metin

    var body: some View {
        SKKotasyonSatiri(etiket: etiket, deger: deger, degerRengi: SKP18Sunum.renk(rol)) { EmptyView() }
    }
}

/// Saf biçim katmanı (sayı türetmez).
enum SKP18KarneSunum {
    /// «isabet / sayılan» (iki sunucu sayısı; oran yazılmaz).
    static func isabet(_ isabet: Int, _ sayilan: Int, dil: SKParaDili) -> String {
        SKSayi.sayi(Double(isabet), hane: 0, dil: dil) + " / " + SKSayi.sayi(Double(sayilan), hane: 0, dil: dil)
    }

    /// Tembel okuma + onun isabeti; yoksa «—».
    static func tembel(_ t: SKTrainAkisKarnesi.Tembel?, dil: SKParaDili) -> String {
        guard let t else { return "—" }
        return SKP18Sunum.okumaAdi(t.okuma) + " · " + SKSayi.sayi(Double(t.isabet), hane: 0, dil: dil)
    }

    static func secimSatiri(_ s: SKTrainAkisKarnesi.Secim, _ o: SKTrainAkisOkuma) -> SKTrainAkisKarnesi.SecimSatiri {
        switch o {
        case .H: return s.H
        case .A: return s.A
        case .D: return s.D
        case .B, .bilinmeyen: return s.B
        }
    }

    static func piyasaSayisi(_ p: SKTrainAkisKarnesi.OkumaSayisi, _ o: SKTrainAkisOkuma) -> Int {
        switch o {
        case .H: return p.H
        case .A: return p.A
        case .D: return p.D
        case .B, .bilinmeyen: return p.B
        }
    }

    /// «n · isabet HIT» — iki sunucu sayısı.
    static func secimSozu(_ s: SKTrainAkisKarnesi.SecimSatiri, dil: SKParaDili) -> String {
        SKSayi.sayi(Double(s.n), hane: 0, dil: dil) + " · " + SKSayi.sayi(Double(s.isabet), hane: 0, dil: dil) + " "
            + AppLocale.t("sk.train.p10.isabet", value: "HIT")
    }
}
