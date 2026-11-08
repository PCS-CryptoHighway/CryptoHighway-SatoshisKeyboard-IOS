//
//  RDLInfoButton.swift
//  CryptoHighway
//
//  ANLATIM KATMANI Adım 0 (build 232) — TEK ⓘ reçetesi.
//
//  Gövde CoachmarkReplayButton'dan AYNEN çıkarıldı (dairesiz, 15pt light,
//  opacity 0.45, 30pt tap alanı): oyundaki her yeni bilgi kapısı bu reçeteyi
//  kullanır, ikinci bir ⓘ dili doğmaz. Emsal sanılan `subHeaderIcon` ÖLÜ
//  koddu ve daire çizerek canlı desenle ÇELİŞİYORDU — reçete bu.
//
//  Glif parametreli: ⓘ (info.circle) = "turu yeniden göster",
//  📖 (text.book.closed) = "el kitabı" — iki anlam TEK görsel gramerde
//  ayrışır (iki özdeş ⓘ yan yana = tam da kapattığımız belirsizlik).
//

import SwiftUI

struct RDLInfoButton: View {
    var systemName: String = "info.circle"
    /// X60-547d · simgenin 44×44 kutu içindeki yeri. Varsayılan orta; üst şeritte `.trailing` —
    /// simge kenar payına oturur, kutu (dokunma alanı) ekran içinde tam kalır.
    var ikonHizasi: Alignment = .center
    let accessibility: String
    let action: () -> Void

    var body: some View {
        Button {
            hapticFeedback()
            action()
        } label: {
            // RDL minimal: arka plan/daire YOK; header'ın muted metnine yakın
            // soluk + ince ikon. Tap alanı 30pt (ikon küçük ama dokunulabilir).
            Image(systemName: systemName)
                .font(.system(size: normalize(14), weight: .light))
                .foregroundStyle(Color.rdlSoluk)
                // X60 (550 bulgusu) · dokunma alanı 30 pt idi (44 altı); simge aynı punto, kutu 44.
                .padding(.trailing, ikonHizasi == .trailing ? normalizeWidth(4) : 0)
                .frame(width: 44, height: 44, alignment: ikonHizasi)
                .contentShape(Rectangle())
        }
        .buttonStyle(LFAPressStyle())
        .accessibilityLabel(accessibility)
    }
}
