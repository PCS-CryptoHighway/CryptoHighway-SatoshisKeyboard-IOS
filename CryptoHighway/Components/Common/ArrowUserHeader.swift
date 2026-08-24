//
//  ArrowUserHeader.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.10.2025.
//

import SwiftUI


//  ═══ MÜHÜR (2026-08-25) — ÇAĞRISIZ · dokunuş cırcırı ölçümünden ═══
//
//  KUSUR NEYDİ: `ArrowUserHeader` tipinin depoda DIŞ ÇAĞRISI SIFIR — yalnız kendi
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

struct ArrowUserHeader: View {
    @EnvironmentObject private var router: MainFlowRouter
    var title: String
    var imageName:String = "human_1"
    var action: () -> Void = {}
    var body: some View {
        HStack{
            // his:[YOK] — tip ÇAĞRISIZ (yukarıdaki mühür): bu dokunuş hiç yaşanmıyor.
            Button {
                //MARK: Router pop
                router.pop()
            } label: {
                Image("ArrowLeft")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                    .foregroundStyle(.colorTextDark)
            }
            
            Text(LocalizedStringKey(title))
                .font(.dmSans(normalize(22), weight: .bold))
                .foregroundStyle(.colorTextDark)
            
            Spacer()
            
            // his:[YOK] — tip ÇAĞRISIZ (yukarıdaki mühür): bu dokunuş hiç yaşanmıyor.
            Button {
                //MARK: User Circle Gear
                action()
            } label: {
                Image(imageName)
                    .resizable()
                    .frame(width: normalizeWidth(24), height: normalizeWidth(24))
            }
            
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.bottom, normalizeHeight(12))
        .overlay(alignment: .bottom){
            Rectangle()
                .frame(height: normalizeHeight(1))
                .foregroundStyle(.colorSurfaceDark)
        }
        .padding(.top, normalizeHeight(12))
    }
}

#Preview {
    ArrowUserHeader(title: "Intervals", imageName: "human_1")
}
