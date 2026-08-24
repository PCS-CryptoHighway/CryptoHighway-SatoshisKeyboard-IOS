//
//  CustomSheetView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.09.2025.
//

import SwiftUI


//  ═══ MÜHÜR (2026-08-25) — ÇAĞRISIZ · dokunuş cırcırı ölçümünden ═══
//
//  KUSUR NEYDİ: `CustomSheetView` tipinin depoda DIŞ ÇAĞRISI SIFIR — yalnız kendi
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

struct CustomSheetView: View {

    var imageName: String = ""
    var firstText: String = ""
    var secondText: String = ""
    var imageHeight: CGFloat
    var imageWidth: CGFloat
        var action: () -> Void
    
    var body: some View {
        ZStack {
            Color.colorSurfaceDark
                .ignoresSafeArea()
            VStack{
                HStack{
                    Spacer()
                    // his:[YOK] — tip ÇAĞRISIZ (yukarıdaki mühür): bu dokunuş hiç yaşanmıyor.
                    Button {
                        action()
                    } label: {
                        Image("XThin")
                            .resizable()
                            .renderingMode(.template)
                            .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                            .foregroundStyle(.colorTextDark)
                    }
                }
                .padding(.bottom, normalizeHeight(17))
                Image(imageName)
                    .resizable()
                    .frame(width: normalizeWidth(imageWidth), height: normalizeWidth(imageHeight))
                
                Text(LocalizedStringKey(firstText))
                    .font(.dmSans(normalize(20), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(40))
                
                Text(LocalizedStringKey(secondText))
                    .font(.dmSans(normalize(20), weight: .regular))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(40))
                    .multilineTextAlignment(.center)
                
            }
            .padding(.horizontal, normalizeWidth(16))
        }
        .presentationDetents([.height(normalizeHeight(510))])
    }
}

