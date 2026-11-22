//
//  SKOrsDefteri.swift
//  CryptoHighway · Satoshi's Keyboard · Quantum Reforge klavye motoru (M2 · I3-a)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  REFORGE LOG (prototip `ForgeLog.tsx`): son vuruşlar — eşya · adım · şans ·
//  atış · bedel · sonuç. Satırlar sunucunun `SkForgeLog` kayıtlarıdır
//  (`GET /sk/forge/log`); her satırın atışı FAIRNESS kartında yerelde
//  yeniden hesaplanır. Yerel tahmin satırı yok: vuruş sunucudan dönmeden
//  deftere yazılmaz.
//
//  Başarısızlık "item intact" der — prototipin kuralı: eşya yanmaz, malzeme
//  ve bedel harcanır.
//

import SwiftUI

struct SKOrsDefteri: View {
    let servis: SKOrsServisi
    /// Kart kısa kalır: son sekiz vuruş (prototip `slice(0, 8)`).
    static let gorunen = 8

    var body: some View {
        SKOrsKart(baslik: AppLocale.t("sk.ors.defter.baslik", value: "REFORGE LOG"), bilgi: "forge.dice") {
            VStack(alignment: .leading, spacing: normalize(6)) {
                if servis.defter.isEmpty {
                    emptyState
                } else {
                    ForEach(servis.defter.prefix(Self.gorunen)) { s in satir(s) }
                }
            }
        }
    }

    @Environment(\.skBilgiAc) private var bilgiAc

    /// Boş hâl: glif · başlık · sebep · kapı (ⓘ `forge.dice` — kaydın nasıl dolduğu).
    private var emptyState: some View {
        HStack(alignment: .top, spacing: normalize(12)) {
            Image(systemName: "hammer")
                .font(.body.weight(.semibold))
                .foregroundStyle(Color.rdlSoluk)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: normalize(4)) {
                Text(verbatim: AppLocale.t("sk.ors.defter.bosbaslik", value: "No strikes yet"))
                    .rdlYazi(.satirMetni).skTekSatir()
                    .foregroundStyle(Color.rdlMetin)
                Text(verbatim: AppLocale.t("sk.ors.defter.bos", value: "Every strike lands here with its odds, roll and cost."))
                    .rdlYazi(.etiket).skTekSatir()
                    .foregroundStyle(Color.rdlSoluk)
                Button {
                    SFXManager.shared.haptic(.light)
                    bilgiAc(SKBilgiIstegi(kimlik: "forge.dice", canli: []))
                } label: {
                    Text(verbatim: AppLocale.t("sk.ors.defter.boskapi", value: "How the log is checked"))
                        .rdlYazi(.dugme).skTekSatir()
                        .foregroundStyle(Color.rdlVurgu)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func satir(_ s: SKOrsDefterSatiriDTO) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: normalize(8)) {
            VStack(alignment: .leading, spacing: normalize(2)) {
                Text(verbatim: adim(s))
                    .rdlYazi(.satirMetni).skTekSatir().monospacedDigit()
                    .foregroundStyle(Color.rdlMetin)
                Text(verbatim: "\(SKOrsOnizlemeHesabi.yuzde(s.chanceBps, dil: AppLocale.paraDili)) · #\(s.roll.nonce) · \(s.roll.bps) · \(SKSayi.sayi(Double(s.cost.gold), hane: 0...2, dil: AppLocale.paraDili)) \(AppLocale.t("sk.ors.tarif.gold"))")
                    .rdlYazi(.etiket).skTekSatir().monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
            }
            Spacer(minLength: normalize(8))
            Text(verbatim: s.success ? AppLocale.t("sk.ors.defter.oldu", value: "reforged")
                                     : AppLocale.t("sk.ors.defter.saglam", value: "item intact"))
                .rdlYazi(.rozet).skSatirSarar(dogalEn: true)
                .foregroundStyle(s.success ? Color.rdlVeri : Color.rdlSoluk)
        }
        .padding(.vertical, normalize(4))
        .overlay(alignment: .top) { Rectangle().fill(Color.rdlCizgi.opacity(0.6)).frame(height: 1) }
    }

    private func adim(_ s: SKOrsDefterSatiriDTO) -> String {
        let kim = s.master ? AppLocale.t("sk.ors.defter.master", value: "Master")
                           : AppLocale.t("sk.ors.defter.klavye", value: "Keyboard")
        let govde = s.donusum
            ? "\(SKOrsMetin.kademeAdi(s.fromTier)) → \(SKOrsMetin.kademeAdi(s.toTier))"
            : "\(SKOrsMetin.kademeAdi(s.fromTier)) +\(s.fromPlus) → +\(s.toPlus)"
        let boost = s.boost ? " · " + AppLocale.t("sk.ors.defter.boost", value: "boost") : ""
        return "\(kim) · \(govde)\(boost)"
    }
}
