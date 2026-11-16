//
//  SKBtcFallHubKarti.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · Classic GamesHub'ın MERGEFALL kartı (I5-e)
//
//  `GamesHubView`in MERGEFALL satırı (notu §2.4: "GamesHub kartı tıklanır
//  olur") bu bileşeni çağırır — çağrı satırı tek satır değişti
//  (`forgingCard(` → `SKBtcFallHubKarti(`), imza aynı.
//
//  Kapı (D3 · GamesHub'ın kendi kuralı *"açılmamış sistem yüzey olamaz"*):
//  modül bu hesap için açık GÖRÜLMEDİYSE kart bugünkü "IN FORGING" hâlinde
//  kalır (görünüm `forgingCard`ın birebir aynısı). Bir kez gerçek bir koşu
//  başladıysa (`SKBtcFallKayit.modulAcik`, sunucunun 201'i) kart CLASH/DŌJŌ
//  kartlarının grameriyle tıklanır olur ve BTC Fall'a iter; 404 görülünce
//  yeniden kapanır.
//

import SwiftUI

struct SKBtcFallHubKarti: View {
    let title: String
    let subtitle: String
    let icon: String
    @EnvironmentObject private var router: MainFlowRouter

    var body: some View {
        if SKBtcFallKayit.modulAcik {
            Button {
                hapticFeedback()
                router.pushSkBtcFall()
            } label: {
                VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    // Onay 288 G22 · NOT-11: üst satır (`btcfall.play.title`) kalktı —
                    // başlık artık aynı ad («BTC FALL»), açık hâlde ad iki kez basılmaz.
                    // Kardeş CLASH'in üst satırı tür sözü; BTC Fall için onaylı tür sözü yok.
                    Text(verbatim: title)
                        .rdlYazi(.sonucDegeri)
                        .foregroundStyle(Color.rdlMetin)
                        .skTekSatir()
                    Text(verbatim: subtitle)
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 4) {
                        Spacer()
                        Text(verbatim: SKBtcFallMetin.t("btcfall.hub.enter"))
                            .rdlYazi(.bolum)
                            .foregroundStyle(Color.brandCyan)
                            .skTekSatir()
                        Image(systemName: "chevron.right")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(Color.brandCyan)
                    }
                }
                .padding(normalizeWidth(12))
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: normalizeWidth(12)).fill(Color.rdlKart))
                .overlay(
                    RoundedRectangle(cornerRadius: normalizeWidth(12))
                        .stroke(Color.brandCyan.opacity(0.35), lineWidth: 1)
                )
            }
            .buttonStyle(LFAPressStyle())
        } else {
            dovuluyor
        }
    }

    /// `GamesHubView.forgingCard`ın dizilişi (o fonksiyon `private`); yazı rolden
    /// (`dinamik_tip_guard`: sabit punto mandalı büyümez).
    private var dovuluyor: some View {
        HStack(spacing: normalizeWidth(12)) {
            Image(systemName: icon)
                .font(.callout.weight(.medium))
                .foregroundStyle(Color.rdlSolukIkincil)
                .frame(width: normalize(36), height: normalize(36))
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: title)
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .skTekSatir()
                Text(verbatim: subtitle)
                    .rdlYazi(.bilgi)
                    .foregroundStyle(Color.rdlSolukIkincil)
            }
            Spacer()
            Text(AppLocale.t("games.hub.inForging"))
                .foregroundStyle(Color.rdlSolukIkincil)
                .rdlYazi(.satir)
        }
        .padding(normalize(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.rdlKart)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .strokeBorder(Color.rdlCizgi, lineWidth: 1)
                )
        )
    }
}
