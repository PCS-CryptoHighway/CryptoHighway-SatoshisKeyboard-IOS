//
//  SKOdulDuvari.swift
//  CryptoHighway · KARAR 53 (d/e) ödül duvarı — tek bileşen
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Sunucu bir ödülün bu hesapta toplanamayacağını ÖNCEDEN söylüyor
//  (`rewardEligible == false` · sezon düğümünde `linkRequired`). O yerde
//  reddedilecek "Topla" çizilmez; bunun yerine bu satır çizilir: oyun sürer,
//  toplamak için Apple ya da Google.
//
//  ⚠ METİN ELLE YAZILMAZ: KARAR 36/53'ün tek metni Server i18n aynasındaki
//    `sk.terminal.hata.hesapBagla` (EN + TR). Aynı rol her yüzeyde aynı
//    satırı basar (günlük dönüş · günlük meydan okuma · görev · sezon).
//
//  Dokunuş bağlama sayfasını açar; huni sayımı tek noktada
//  (`MainTabView` › `.presentAccountLink` alıcısı), burada sayılmaz.
//

import SwiftUI

struct SKOdulDuvari: View {
    /// Huni kaynağı (`.presentAccountLink` nesnesi): "daily_return" · "daily_challenge" · "quests" · "season".
    let kaynak: String

    var body: some View {
        Button {
            hapticFeedback()
            NotificationCenter.default.post(name: .presentAccountLink, object: kaynak)
        } label: {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "person.crop.circle.badge.exclamationmark")
                    .font(.body.weight(.bold))
                Text(AppLocale.t("sk.terminal.hata.hesapBagla"))
                    .rdlYazi(.satir)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
            }
            .foregroundStyle(Color.brandAmber)
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(12))
            .contentShape(Rectangle())
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .strokeBorder(Color.brandAmber.opacity(0.6), lineWidth: 1)
            )
        }
        .buttonStyle(ScaleButtonStyle())
        .accessibilityIdentifier("sk.odulDuvari.\(kaynak)")
    }
}
