//
//  SKKesimKayitlari.swift
//  CryptoHighway · Satoshi's Keyboard · çekmece › BOARDS — kesim kayıtları kartı (tur 19)
//
//  ═══ ANATOMİ (M0 `SKC.frag.profile` CUTOFF REWARDS · web `Profile.tsx`) ══
//  Başlık CUTOFF REWARDS ⓘ craft.cutoff · üç toplam KEYS EARNED · H2O
//  EARNED · GOLD EARNED · BEST FINISH (`#sıra · kulvar`, yoksa "no cutoff
//  yet") · son 6 kayıt: kesim günü · satır. iOS'ta SK profil yüzeyi yok;
//  kart BOARDS kökünde kulvar tablosunun altında durur.
//
//  ═══ HER ŞEY GERÇEK ═══════════════════════════════════════════════════════
//  Sayılar yalnız `GET /sk/cutoff/history`ten (`SKKesimKayitlariServisi`);
//  servis kökte yaşar, tablo aynı cevaptan WINNER RECORDS satırını okur.
//

import SwiftUI

struct SKKesimKayitlari: View {
    let hal: SKKesimKayitHali

    var body: some View {
        SKYuzeyKarti(baslik: "CUTOFF REWARDS", dilAnahtari: "sk.kesimKayit.baslik", bilgi: "craft.cutoff") {
            VStack(alignment: .leading, spacing: normalize(8)) {
                if case .kayitlar(let kayitlar) = hal {
                    govde(kayitlar)
                } else if let metin = hal.metin {
                    SKYuzeyDurumu(metin: metin)
                }
            }
        }
    }

    @ViewBuilder
    private func govde(_ kayitlar: [SKKesimKaydiDTO]) -> some View {
        let dil = AppLocale.paraDili
        let ozet = SKKesimOzeti(kayitlar)
        HStack(alignment: .top, spacing: normalize(8)) {
            toplam(AppLocale.t("sk.kesimKayit.keys", value: "KEYS EARNED"),
                   SKKeysBicim.metin(ozet.keyUnits, dil: dil))
            toplam(AppLocale.t("sk.kesimKayit.h2o", value: "H2O EARNED"),
                   AppLocale.t("sk.kesimKayit.h2oDeger", SKSayi.sayi(ozet.h2o, hane: 2, dil: dil)))
            toplam(AppLocale.t("sk.kesimKayit.gold", value: "GOLD EARNED"),
                   AppLocale.t("sk.kesimKayit.goldDeger", SKSayi.sayi(Double(ozet.gold), hane: 0, dil: dil)))
        }
        toplam(AppLocale.t("sk.kesimKayit.enIyi", value: "BEST FINISH"),
               ozet.enIyi.flatMap { s in s.rank.map { "#" + SKSayi.sayi(Double($0), hane: 0, dil: dil) + " · " + SKKesimMetni.kulvar(s) } }
                   ?? AppLocale.t("sk.kesimKayit.yok", value: "no cutoff yet"))
        if !kayitlar.isEmpty {
            Divider().overlay(Color.rdlCizgi)
            VStack(spacing: normalize(4)) {
                ForEach(kayitlar.prefix(6)) { k in
                    HStack(alignment: .firstTextBaseline, spacing: normalize(8)) {
                        Text(verbatim: SKKesimMetni.gun(k.cutoffAt))
                            .rdlYazi(.satirMetni).monospacedDigit()
                            .foregroundStyle(Color.rdlSoluk)
                            .fixedSize()
                        Spacer(minLength: 0)
                        Text(verbatim: SKKesimMetni.satir(k, dil: dil))
                            .rdlYazi(.satirMetni).monospacedDigit()
                            .foregroundStyle(Color.rdlMetin)
                            .multilineTextAlignment(.trailing)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private func toplam(_ etiket: String, _ deger: String) -> some View {
        VStack(alignment: .leading, spacing: normalize(2)) {
            Text(verbatim: etiket)
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            Text(verbatim: deger)
                .rdlYazi(.satirMetni).monospacedDigit()
                .foregroundStyle(Color.rdlVurgu)
                .skTekSatir()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
