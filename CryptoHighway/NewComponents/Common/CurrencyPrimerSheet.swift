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

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(alignment: .leading, spacing: normalizeHeight(14)) {
                HStack {
                    Text(LocalizedStringKey("currency.rule.title"))
                        .font(.dmSans(normalize(20), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: normalize(22)))
                            .foregroundStyle(.colorTextDark.opacity(0.5))
                    }
                }
                .padding(.top, normalizeHeight(18))

                PnlInfoCard(
                    title: "P1X",
                    value: NSLocalizedString("currency.p1x.value", comment: ""),
                    description: NSLocalizedString("currency.p1x.desc", comment: "")
                )

                PnlInfoCard(
                    title: "GOLD",
                    value: NSLocalizedString("currency.gold.value", comment: ""),
                    description: NSLocalizedString("currency.gold.desc", comment: "")
                )

                Spacer()
            }
            .padding(.horizontal, normalizeWidth(16))
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}
