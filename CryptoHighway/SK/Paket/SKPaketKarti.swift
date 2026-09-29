//
//  SKPaketKarti.swift
//  CryptoHighway · Satoshi's Keyboard · M2 PACKS (I3-b)
//
//  Tek paketin kartı — prototip `screens/Packs.tsx` `PackCard` ölçüleriyle:
//  kart p-4 · ad `font-forge text-xl` → `.kartBasligi` · blurb 12 px soluk ·
//  para seçici 3 sütun → **2 sütun** (KEYS yok, §9 D8) · ücret satırı 10 px ·
//  ODDS kutusu · OPEN düğmesi (tam genişlik, 2 px vurgu çerçeve).
//
//  ═══ DOPAMİN SINIRI (§9 D4) ═══════════════════════════════════════════════
//  Tek eylem OPEN'dır ve onay ister (kök ekranın `confirmationDialog`u).
//  "Bir daha aç", art arda açma, indirimli ikinci paket YOK; prototipin
//  "OPEN GIFT PACK" düğmesi sunucuda karşılığı olmadığı için çizilmez
//  (S2-c hediye paketi yazmıyor — yapılmamış şey görünmez).
//

import SwiftUI

struct SKPaketKarti: View {
    let paket: SKPaketDTO
    @Binding var para: SKPaketParasi
    /// Bu paketin son hatası (409 bakiye) — kartın altında tek satır.
    let hata: SKPaketHatasi?
    let ac: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: normalize(12)) {
            HStack(alignment: .top, spacing: normalize(12)) {
                VStack(alignment: .leading, spacing: normalize(2)) {
                    Text(verbatim: paket.name)
                        .rdlYazi(.kartBasligi)
                        .skTekSatir()
                        .foregroundStyle(Color.rdlMetin)
                    Text(verbatim: paket.blurb)
                        .rdlYazi(.satirMetni)
                        .skTekSatir()
                        .foregroundStyle(Color.rdlSoluk)
                }
                Spacer(minLength: 0)
                SKBilgiDugmesi(kimlik: "packs.currency")
                    .frame(height: RDLOlcu.bilgiCapi)
            }

            paraSecici

            if let fiyat = paket.price.deger(para) {
                HStack(spacing: normalize(6)) {
                    Text(ucretSatiri(fiyat))
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .skTekSatir()
                        .foregroundStyle(Color.rdlSoluk)
                    SKBilgiDugmesi(kimlik: "packs.buyback")
                        .frame(height: RDLOlcu.bilgiCapi)
                }
            }

            SKOranTablosu(oranlar: paket.odds)

            acDugmesi

            if let hata {
                Text(verbatim: hata.metin)
                    .rdlYazi(.satirMetni)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlZarar)
            }
        }
        .padding(RDLOlcu.kartIcBosluk)
        .cardStyle()
    }

    private var paraSecici: some View {
        HStack(spacing: normalize(6)) {
            ForEach(paket.paralar, id: \.self) { p in
                let secili = p == para
                Button {
                    hapticFeedback(style: .light)
                    para = p
                } label: {
                    Text(verbatim: paket.price.deger(p).map { p.metin($0) } ?? "")
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .skTekSatir()
                        .foregroundStyle(secili ? Color.rdlVurgu : Color.rdlSoluk)
                        .frame(maxWidth: .infinity)
                        .frame(height: normalize(44))
                        .background {
                            RoundedRectangle(cornerRadius: RDLOlcu.cipKosesi)
                                .fill(Color.brandCyan.opacity(0.10))
                                .opacity(secili ? 1 : 0)
                        }
                        .overlay {
                            RoundedRectangle(cornerRadius: RDLOlcu.cipKosesi)
                                .stroke(secili ? Color.rdlVurgu : Color.rdlCizgi, lineWidth: 1)
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(secili ? .isSelected : [])
            }
        }
    }

    private var acDugmesi: some View {
        Button {
            hapticFeedback(style: .medium)
            ac()
        } label: {
            Text(acMetni)
                .rdlYazi(.dugme)
                .monospacedDigit()
                .skTekSatir()
                .foregroundStyle(Color.rdlVurgu)
                .rdlTusIcBoslugu(.dugme)
                .frame(maxWidth: .infinity)
                .frame(height: normalize(44))
                .background {
                    RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi)
                        .fill(Color.brandCyan.opacity(0.10))
                }
                .overlay {
                    RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi)
                        .stroke(Color.rdlVurgu, lineWidth: 2)
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var acMetni: String {
        let ac = AppLocale.t("sk.paket.ac", value: "OPEN")
        guard let fiyat = paket.price.deger(para) else { return ac }
        return "\(ac) · \(para.metin(fiyat))"
    }

    /// Prototip satırı: "+ chain fee 1 gold · sell-back at opening 102 gold".
    /// Geri alım tutarı sunucunun `buyback` alanından; yoksa oran metni.
    private func ucretSatiri(_: Int) -> String {
        var geri = AppLocale.t("sk.paket.geriAlimSatiri", value: "sell-back 85% at opening")
        if let tutar = paket.buyback?.deger(para) {
            geri = AppLocale.t("sk.paket.geriAlimTutari", value: "sell-back at opening") + " " + para.metin(tutar)
        }
        guard let ucret = paket.chainFee?.deger(para) else { return geri }
        return AppLocale.t("sk.paket.zincirUcreti", value: "+ chain fee") + " \(para.metin(ucret)) · " + geri
    }
}
