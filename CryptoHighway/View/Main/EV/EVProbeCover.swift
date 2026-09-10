//
//  EVProbeCover.swift
//  CryptoHighway
//
//  MÜHÜR 2026-08-29 — A.1'in KANIT KAPAĞI. EV'i `fullScreenCover` içinde
//  gösteren DEBUG yüzeyi; yalnız `MainTabView`'ın probe kapısından doğar.
//
//  NEDEN AYRI DOSYA (kapak gövdesi MainTabView'da satır-içi DEĞİL):
//    · §4.10.D.1 (ODA satırı) "çıkış her zaman görünür" der. `fullScreenCover`
//      parmakla KAPANMAZ — çıkış tuşu yoksa oyuncu içeride KİLİTLENİR. Nöbet
//      bunu kırmızıya çevirdi ve HAKLIYDI: ilk hâlde hiçbir kapanış eylemi yoktu.
//    · Cover nöbeti kapak içeriğini ADIYLA çözer; satır-içi `ZStack` View
//      indeksinde yoktur, denetlenemez. Adlandırılmış kapak = denetlenebilir kapak.
//    · Buton merdiveni nöbeti: `MainTabView` bugüne dek stilsiz buton TAŞIMIYOR.
//      Kapağın tuşunu oraya koymak o dosyayı "yeni stilsiz buton dosyası" yapardı
//      — borç sessizce büyümesin diye tuş kendi evinde, kendi stiliyle yaşar.
//
//  BU TUŞ, A.2'NİN TEK TUŞU DEĞİLDİR. ESC kuralı (bas → EV, EV'deysen → VİTRİN,
//  basılı tut → DŌJŌ KİLİDİ) A.2'de her ekrana gelir. Bu yalnız kanıt kapağının
//  kendi kapısı; A.2 geldiğinde bu dosya sadeleşir ya da düşer.
//

import SwiftUI

struct EVProbeCover: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var showSidebar: Bool

    var body: some View {
        ZStack(alignment: .topTrailing) {
            EVView(showSidebar: $showSidebar)

            Button {
                // Üç duyu kuralı: göz (ölçek) · kulak (tap) · ten (hafif haptik).
                SFXManager.shared.playEnhanced(.tap, haptic: .light)
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.interOlcekli(normalize(13), relativeTo: .footnote, weight: .bold))
                    .foregroundStyle(Color.white.opacity(0.75))
                    .frame(width: normalize(34), height: normalize(34))
                    .background(Circle().fill(Color.deepNavy.opacity(0.65)))
            }
            .buttonStyle(ScaleButtonStyle())
            .padding(.trailing, normalize(16))
            .padding(.top, normalizeHeight(52))
            .accessibilityLabel(Text(LocalizedStringKey("a11y.ev.close")))
        }
    }
}
