//
//  SKPaketKarti.swift
//  CryptoHighway · Satoshi's Keyboard · M2 PACKS (I3-b)
//
//  Tek paketin kartı — prototip `screens/Packs.tsx` `PackCard` ölçüleriyle:
//  kart p-4 · ad `font-forge text-xl` → `.kartBasligi` · blurb 12 px soluk ·
//  para seçici: sunucu kataloğunun verdiği kadar sütun · ücret satırı 10 px ·
//  ODDS kutusu · OPEN düğmesi (tam genişlik, 2 px vurgu çerçeve) · hediye
//  paketi düğmesi (`border-data`, ⓘ `packs.gift`).
//
//  ═══ KEYS SÜTUNU (DERSLER KARAR 55) ═══════════════════════════════════════
//  Prototipin 3 sütunu; üçüncüsü (KEYS) yalnız katalog `keys` fiyatı verdiğinde
//  çizilir (sunucu yüklemi `keysKazanilir()`; bugün yanlış → 2 sütun). §9 D8'in
//  "M2'de çizilmez" hükmü bu yükleme bağlandı.
//
//  ═══ BASILMADAN KAPALI (KARAR 55 e · KARAR 53 d) ═════════════════════════
//  Bakiye BİLİNİYOR ve bedele (fiyat + zincir ücreti) yetmiyorsa OPEN
//  basılmadan kapalıdır; altında tek satır: bedel · bakiye · (KEYS'te) kaynak
//  satırı (`keysEarnable`'a göre iki hâl, KEYS harcayan her yüzeyde aynı).
//  Bakiye bilinmiyorsa düğme açık kalır — sunucu son sözü söyler (409).
//
//  ═══ DOPAMİN SINIRI (§9 D4) ═══════════════════════════════════════════════
//  Tek eylem OPEN'dır ve onay ister (kök ekranın onay alert'i). "Bir daha
//  aç", art arda açma, indirimli ikinci paket YOK. Hediye paketi (S2-k,
//  cüzdan başına bir kez, ücretsiz) yalnız sunucu `gift.available` dediğinde
//  çizilir ve aynı onaydan geçer; açıldıktan sonra düğme kalkar.
//

import SwiftUI

struct SKPaketKarti: View {
    let paket: SKPaketDTO
    @Binding var para: SKPaketParasi
    /// Seçili paradaki bilinen bakiye (sunucu birimi); `nil` = bilinmiyor.
    let bakiye: Int?
    /// KEYS kaynak satırının hâli (`/sk/wallet keysEarnable`).
    let keysKazanilir: Bool
    /// Bu paketin son hatası (409 bakiye) — kartın altında tek satır.
    let hata: SKPaketHatasi?
    let ac: () -> Void
    let hediyeAc: () -> Void

    /// Bakiye biliniyor ve bedele yetmiyor mu — OPEN basılmadan kapalı.
    private var yetmiyor: Bool {
        guard let b = bakiye, let gereken = paket.bedel(para) else { return false }
        return b < gereken
    }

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

            if yetmiyor {
                Text(yetmiyorSatiri)
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(Color.rdlSoluk)
            }

            if paket.hediyeAcilabilir { hediyeDugmesi }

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
                    Text(verbatim: paket.price.deger(p).map { p.metin($0, dil: AppLocale.paraDili) } ?? "")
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
        .disabled(yetmiyor)
        .opacity(yetmiyor ? 0.4 : 1)
    }

    /// Prototip `OPEN GIFT PACK` (`Packs.tsx:86-97`): `border-data` · ⓘ `packs.gift`.
    private var hediyeDugmesi: some View {
        HStack(spacing: normalize(6)) {
            Button {
                hapticFeedback(style: .medium)
                hediyeAc()
            } label: {
                Text(SKPaketMetin.t("paket.hediye.ac"))
                    .rdlYazi(.dugme)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlVeri)
                    .rdlTusIcBoslugu(.dugme)
                    .frame(maxWidth: .infinity)
                    .frame(height: normalize(44))
                    .overlay {
                        RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi)
                            .stroke(Color.rdlVeri, lineWidth: 2)
                    }
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            SKBilgiDugmesi(kimlik: "packs.gift")
                .frame(height: RDLOlcu.bilgiCapi)
        }
    }

    /// Tek satır: bedel · bakiye · (KEYS'te) kaynak — KARAR 55 (e).
    private var yetmiyorSatiri: String {
        var parca: [String] = []
        if let f = paket.price.deger(para) {
            var fiyat = AppLocale.t("sk.paket.onay.fiyat", value: "Price") + ": " + para.metin(f, dil: AppLocale.paraDili)
            if let u = paket.chainFee?.deger(para), u > 0 {
                fiyat += " + " + para.metin(u, dil: AppLocale.paraDili) + " " + AppLocale.t("sk.paket.onay.ucret", value: "chain fee")
            }
            parca.append(fiyat)
        }
        if let b = bakiye {
            parca.append(AppLocale.t("sk.paket.bakiye", value: "Balance") + ": " + para.metin(b, dil: AppLocale.paraDili))
        }
        if para == .keys { parca.append(SKPaketMetin.keysKaynak(kazanilir: keysKazanilir)) }
        return parca.joined(separator: " · ")
    }

    private var acMetni: String {
        let ac = AppLocale.t("sk.paket.ac", value: "OPEN")
        guard let fiyat = paket.price.deger(para) else { return ac }
        return "\(ac) · \(para.metin(fiyat, dil: AppLocale.paraDili))"
    }

    /// Prototip satırı: "+ chain fee 1 gold · sell-back at opening 102 gold".
    /// Geri alım tutarı sunucunun `buyback` alanından; yoksa oran metni.
    private func ucretSatiri(_: Int) -> String {
        var geri = AppLocale.t("sk.paket.geriAlimSatiri", value: "sell-back 85% at opening")
        if let tutar = paket.buyback?.deger(para) {
            geri = AppLocale.t("sk.paket.geriAlimTutari", value: "sell-back at opening") + " " + para.metin(tutar, dil: AppLocale.paraDili)
        }
        guard let ucret = paket.chainFee?.deger(para) else { return geri }
        return AppLocale.t("sk.paket.zincirUcreti", value: "+ chain fee") + " \(para.metin(ucret, dil: AppLocale.paraDili)) · " + geri
    }
}
