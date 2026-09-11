//
//  FriendsDetailItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 21.10.2025.
//

import SwiftUI

struct FriendsDetailItem: View {
    var username: String
    var avatarUrl: String = ""
    var deleteAction: () -> Void = {}
    /// HEDİYE (M3, 2026-08-27) — VARSAYILANI `nil` ve bu KASITLI: eylem
    /// verilmeyen çağrı yerleri (ör. istek satırları) hiçbir şey çizmez,
    /// yani mevcut kullanımlar bit-birebir aynı kalır.
    var giftAction: (() -> Void)? = nil
    /// TAKAS (M3) — hediyeyle aynı sözleşme: verilmezse hiçbir şey çizilmez.
    var barterAction: (() -> Void)? = nil
    /// MESAJ (M2c, 2026-08-27) — Reader'ın listesindeki *"mesajlaşma"* kalemi.
    /// Hediye/takasla AYNI sözleşme: verilmezse hiçbir şey çizilmez, yani
    /// mevcut çağrı yerleri bit-birebir aynı kalır.
    var messageAction: (() -> Void)? = nil
    /// VİTRİN (THE WITNESS, F21.6, 2026-09-10) — avatar+ad alanı bir KAPI olur:
    /// dokunuş o arkadaşın vitrinini açar. Aynı sözleşme: verilmezse alan düz
    /// kalır (istek satırları birebir aynı). Yeni CTA metni YOK — satır zaten
    /// dört düğme taşıyor; beşincisi gürültü olurdu. Hedef alanı avatarın
    /// 48pt'iyle ≥44pt; `Button` → VoiceOver "düğme" der.
    var showcaseAction: (() -> Void)? = nil

    /// Avatar + ad — kapı verilsin verilmesin AYNI gövde (ikiz ekran).
    private var kimlik: some View {
        HStack(spacing: normalizeWidth(8)) {
            // Gerçek avatar (herkes 'human_1' değil) + RDL kart.
            Avatar(imageName: avatarUrl, frame: normalizeWidth(48))

            Text(LocalizedStringKey("@\(username)"))
                .font(.inter(normalize(16), weight: .medium))
                .foregroundStyle(.colorTextDark)
        }
    }

    var body: some View {
        HStack(spacing: normalizeWidth(8)) {
            if let showcaseAction {
                Button {
                    hapticFeedback()
                    showcaseAction()
                } label: {
                    kimlik
                }
                .buttonStyle(.plain)
                .accessibilityHint(AppLocale.t("witness.a11y.hint"))
            } else {
                kimlik
            }
            Spacer()

            if let giftAction {
                Button {
                    hapticFeedback()
                    giftAction()
                } label: {
                    Text(AppLocale.t("friends.gift.cta"))
                        .font(.inter(normalize(10), weight: .semibold))
                        .tracking(1.0)
                        .foregroundStyle(.colorPrimary2)
                        .padding(.horizontal, normalizeWidth(10))
                        .padding(.vertical, normalizeHeight(6))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalizeWidth(6))
                                .stroke(Color.colorPrimary2.opacity(0.45), lineWidth: 1)
                        )
                }
                .padding(.trailing, normalizeWidth(4))
            }

            if let messageAction {
                Button {
                    hapticFeedback()
                    messageAction()
                } label: {
                    Text(AppLocale.t("friends.message.cta"))
                        .font(.inter(normalize(10), weight: .semibold))
                        .tracking(1.0)
                        .foregroundStyle(.colorPrimary2)
                        .padding(.horizontal, normalizeWidth(10))
                        .padding(.vertical, normalizeHeight(6))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalizeWidth(6))
                                .stroke(Color.colorPrimary2.opacity(0.45), lineWidth: 1)
                        )
                }
                .buttonStyle(LFAPressStyle())
                .padding(.trailing, normalizeWidth(4))
            }

            if let barterAction {
                Button {
                    hapticFeedback()
                    barterAction()
                } label: {
                    Text(AppLocale.t("friends.barter.cta"))
                        .font(.inter(normalize(10), weight: .semibold))
                        .tracking(1.0)
                        .foregroundStyle(.colorPrimary2)
                        .padding(.horizontal, normalizeWidth(10))
                        .padding(.vertical, normalizeHeight(6))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalizeWidth(6))
                                .stroke(Color.colorPrimary2.opacity(0.45), lineWidth: 1)
                        )
                }
                .buttonStyle(LFAPressStyle())
                .padding(.trailing, normalizeWidth(4))
            }

            Button {
                // 12.0 · ARKADAŞ SİLME — geri alınamaz.
                hapticFeedback(style: .medium)
                //Delete Friend
                deleteAction()
            } label: {
                Image("XThin")
                    .resizable()
                    .renderingMode(.template)
                    .frame(
                        width: normalizeWidth(20),
                        height: normalizeWidth(20)
                    )
                    .foregroundStyle(.colorTextMutedDark)
            }

        }
        .padding(.horizontal, normalizeWidth(8))
        .padding(.vertical, normalizeHeight(4))
        .background(Color.colorBlack.opacity(0.2))
        .clipShape(RoundedRectangle(cornerRadius: normalize(16)))
        .padding(.horizontal, normalizeWidth(16))
    }
}

struct FriendsRequestDetailItem: View {
    var username: String
    var avatarUrl: String = ""
    var acceptAction: () -> Void = {}
    var rejectAction: () -> Void = {}
    var body: some View {
        HStack(spacing: normalizeWidth(8)) {
            Avatar(imageName: avatarUrl, frame: normalizeWidth(48))

            Text(LocalizedStringKey("@\(username)"))
                .font(.inter(normalize(16), weight: .medium))
                .foregroundStyle(.colorTextDark)
            Spacer()

            Button {
                hapticFeedback(style: .medium)   // 12.0 · İSTEK REDDİ
                //Reject Action
                rejectAction()
            } label: {
                Image("rejectButton")
            }

            Button {
                hapticFeedback(style: .medium)   // 12.0 · İSTEK KABULÜ
                //Accept Action
                acceptAction()
            } label: {
                Image("acceptButton")
            }



        }
        .padding(.horizontal, normalizeWidth(8))
        .padding(.vertical, normalizeHeight(4))
        .background(Color.colorBlack.opacity(0.2))
        .clipShape(RoundedRectangle(cornerRadius: normalize(16)))
        .padding(.horizontal, normalizeWidth(16))
    }
}

#Preview {
    FriendsRequestDetailItem(username: "mahmutozkan")
}
