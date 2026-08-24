//
//  SecondaryTextButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI


//  ═══ MÜHÜR (2026-08-25) — ÇAĞRISIZ · dokunuş cırcırı ölçümünden ═══
//
//  KUSUR NEYDİ: `SecondaryTextButton` tipinin depoda DIŞ ÇAĞRISI SIFIR — yalnız kendi
//  dosyasında ve `#Preview`ında geçiyor. Hiçbir ekran onu mount etmiyor.
//
//  NASIL BULUNDU: `dokunus_hissi_guard` cırcırı 167'de takılmıştı. Bölge
//  ölçümü `Components/Common`u en yüksek kaldıraçlı yer gösterdi (23 hissiz
//  tetik) — ama kaldıraç sorgusu tersini söyledi: 18 bileşenin DOKUZU
//  çağrısızdı ve o dokuz **13 hissiz tetik** taşıyordu.
//  ⇒ Cırcırın bir kısmı borç değil, ULAŞILAMAYAN KODDU
//    ([[feedback-ham-sayi-yaniltir]]: N'i önce SINIFLANDIR).
//
//  NEDEN HİS EKLENMEDİ: çağrısız bir bileşenin dokunuşu HİÇ YAŞANMIYOR.
//  Ona his eklemek cırcırı düşürür ama oyuncuya hiçbir şey vermez —
//  ölçümü memnun eden, gerçeği değiştirmeyen bir iş olurdu.
//
//  NEDEN SİLİNMEDİ: [[feedback-transform-dont-delete]]. Korunan şey render
//  yolu değil, buradaki KARAR kaydı.
//
//  🔓 GERİ AÇILIRSA ÖN KOŞUL: bir ekran bu tipi mount ettiği ANDA
//  `his:[YOK]` muafiyetleri geçersizdir — dokunuş artık yaşanır ve his
//  gerekir. `olu_bilesen_muafiyeti_guard` tam bunu çiviler: mühürlü tip
//  çağrılır hâle gelirse KIRMIZI.

struct SecondaryTextButton: View {
    var text: String
    var action: () -> Void = {}
    var body: some View {
        // his:[YOK] — tip ÇAĞRISIZ (yukarıdaki mühür): bu dokunuş hiç yaşanmıyor.
        Button {
            //MARK: Buy Action
            action()
        } label: {
            Text(text)
                .foregroundStyle(.colorBackgroundDark)
                .font(.dmSans(normalize(16), weight: .bold))
                .lineLimit(1)
                .frame(width: normalizeWidth(90))
                .padding(.horizontal, normalizeWidth(10))
                .padding(.vertical, normalizeHeight(7))
                .background(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .foregroundStyle(.colorPrimary2)
                )
        }
    }
}

