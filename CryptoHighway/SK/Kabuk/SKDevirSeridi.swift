//
//  SKDevirSeridi.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu · X67 oturum devri şeridi
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Aynı hesap başka bir cihazda açılınca sunucu bu cihazın soketini `sessionReplaced`
//  ile kapatır; servis artık kendiliğinden yeniden BAĞLANMAZ (son açan cihaz kazanır,
//  `ws_tek_soket_x67_guard`). SK çubuğunda bağlantı yalnız 5 pt'lik bir noktadır —
//  oyuncu sessiz bir OFFLINE görmesin diye çubuğun altında tek satır çıkar:
//  «OPEN ON ANOTHER DEVICE — TAP TO PLAY HERE». Dokunuş `connect(devral: true)` çağırır.
//  Ön plana dönüş de devralır (servis `onPlanaGeldi`), şerit o an kendiliğinden gider.
//
//  Yokken 0 pt (emsal `SKSinyalSeridi`). Classic ikizi `TopNavigatorBar` / `HeaderView`
//  aynı anahtarlarla (`nav.offline.elsewhere` · `a11y.header.elsewhere`).
//

import SwiftUI

struct SKDevirSeridi: View {
    @ObservedObject private var depo = SKUstBarDeposu.ortak

    var body: some View {
        if depo.ozet.devredildi && !depo.ozet.bagli {
            Button {
                hapticFeedback()
                RealTimeCenter.shared.connect(devral: true)
            } label: {
                HStack(spacing: normalizeWidth(6)) {
                    Circle()
                        .fill(Color.rdlAmber)
                        .frame(width: normalize(5), height: normalize(5))
                    Text(AppLocale.t("nav.offline.elsewhere"))
                        .rdlYazi(.satir)
                        .foregroundStyle(Color.rdlAmber.opacity(0.85))
                        .skTekSatir()
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, normalizeWidth(12))
                .frame(minHeight: normalize(44))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(AppLocale.t("a11y.header.elsewhere"))
            .accessibilityAddTraits(.isButton)
        }
    }
}
