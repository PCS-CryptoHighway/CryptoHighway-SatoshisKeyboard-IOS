//
//  CurrencyPrimerSheet.swift
//  CryptoHighway
//
//  K4 (Adım 4, build 232) — İKİ PARA. TEK KURAL.
//
//  Oyunun para dilinin tek-dokunuş primer'ı. Başlık, Welcome Carousel'ın
//  A paneliyle AYNI cümledir ("TWO CURRENCIES. ONE RULE.") — chrome ile
//  carousel tek şey söyler; carousel'ı atlamak artık hiçbir bilgiye mal
//  olmaz. İçerik 2× PnlInfoCard (mevcut kalıp, sıfır yeni görsel dil).
//
//  Kapılar: ScoreHeading kural satırı (4 ekran) — ileride Wallet hero /
//  PurchaseView Gold sekmesi / ProfileItem wallet bölümü aynı sheet'i açar.
//
//  P1X kanonu: kuyruk daima "earned in play." (inceleme kararı — 4 varyant
//  tek forma indirildi).
//

import SwiftUI

struct CurrencyPrimerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var router: MainFlowRouter

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                HStack {
                    Text(LocalizedStringKey("currency.rule.title"))
                        .font(.inter(normalize(20), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)
                    Spacer()
                    // his:[YOK] — sheet kapatma (xmark). Kapanış animasyonunun kendisi geri bildirimdir; ek his gürültü olur.
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: normalize(20)))
                            .foregroundStyle(Color.rdlSoluk)
                    }
                }
                .padding(.top, normalizeHeight(16))

                // dalga-8 (h.34): P1X adı görünmez — kart adı sanal $ (R1).
                PnlInfoCard(
                    title: AppLocale.t("currency.p1x.name"),
                    value: AppLocale.t("currency.p1x.value"),
                    description: AppLocale.t("currency.p1x.desc")
                )

                PnlInfoCard(
                    title: AppLocale.t("currency.gold.name"),
                    value: AppLocale.t("currency.gold.value"),
                    description: AppLocale.t("currency.gold.desc")
                )

                // E-04 (2026-08-13) — BİRİNCİL ÇIKIŞ KAPISI.
                //
                // Sheet'in tek çıkışı `xmark`ti: oyuncu iki paranın kuralını
                // öğrenip HİÇBİR YERE gidemiyordu. Alert sözleşmesinin aynı
                // kuralı burada da geçerli — her ekran en az bir İLERLETEN
                // aksiyon taşır; yalnız "kapat" taşıyan ekran bir çıkmazdır.
                //
                // İKİ KAPI, İKİSİ DE DÜRÜST ve kartların söylediğiyle birebir:
                // Gold satın alınabilir → mağaza. P1X yalnız kazanılır →
                // LFA. Buradaki simetri, üstteki iki kartın metnini EYLEME
                // çevirir; yeni bir vaat üretmez.
                HStack(spacing: normalizeWidth(8)) {
                    Button {
                        // Para yüzeyine giden yol — his ŞART (dismiss DEĞİL, CTA).
                        hapticFeedback()
                        dismiss()
                        router.pushLFA()
                    } label: {
                        Text(AppLocale.t("currency.primer.cta.p1x"))
                            .font(.inter(normalize(12), weight: .black))
                            .foregroundStyle(Color.rdlMetin)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, normalizeHeight(12))
                            .background(
                                Capsule().stroke(Color.colorTextDark.opacity(0.25), lineWidth: 1)
                            )
                            .skTekSatir()
                    }
                    .buttonStyle(LFAPressStyle())

                    Button {
                        hapticFeedback()
                        dismiss()
                        router.pushPurchase(tab: .gold)
                    } label: {
                        Text(AppLocale.t("currency.primer.cta.gold"))
                            .font(.inter(normalize(12), weight: .black))
                            .foregroundStyle(Color.rdlVurguUstu)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, normalizeHeight(12))
                            .background(Capsule().fill(Color.brandCyan))
                            .skTekSatir()
                    }
                    .buttonStyle(LFAPressStyle())
                }
                .padding(.top, normalizeHeight(4))

                Spacer()
            }
            .padding(.horizontal, normalizeWidth(16))
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}
