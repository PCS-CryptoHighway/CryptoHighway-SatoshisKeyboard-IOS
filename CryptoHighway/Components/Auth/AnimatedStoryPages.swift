//
//  AnimatedStoryPages.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.09.2025.
//
//  ═══ MÜHÜR (2026-08-11) — ÇAĞRISIZ ═══
//
//  Repo taraması: bu tipin tek referansı kendi tanımı ve kendi `#Preview`ı.
//  Hiçbir ekran onu mount etmiyor. Keşif belgesi `giris-zinciri-scout.md`
//  bunu "ölü dosya" diye işaretlemişti — doğru tespit.
//
//  SİLİNMİYOR ([[feedback-transform-dont-delete]]): korunan şey render yolu
//  değil BİLGİ. Onboarding'in hikâye-sayfası anlatımı bir gün geri
//  istenirse, zamanlama/geçiş kararları burada yazılı duruyor; sıfırdan
//  yeniden keşfetmek pahalıdır.
//
//  Yeniden kullanılacaksa: mevcut `Onboarding.swift` beş panelli akışın
//  sahibi; bu dosya ona ALTERNATİF bir sunum, EK bir adım değil.
//  Derlemeye maliyeti tek dosyalık; çalışma zamanına SIFIR (mount edilmiyor).

import SwiftUI

struct AnimatedStoryPages: View {
    @Binding var storyStep: Int
    var body: some View {
        
        VStack {
            HStack {
                if storyStep >= 1 {
                    Image("story1")
                        .resizable()
                        .frame(width: normalizeWidth(175), height: normalizeHeight(160))
                        .transition(.opacity)
                }
                if storyStep >= 2 {
                    Image("story2")
                        .resizable()
                        .frame(width: normalizeWidth(175), height: normalizeHeight(160))
                        .transition(.opacity)
                }
            }
            
            if storyStep >= 3 {
                Image("story3")
                    .resizable()
                    .frame(height: normalizeHeight(160))
                    .transition(.opacity)
            }
            
            if storyStep >= 4 {
                Image("story4")
                    .resizable()
                    .frame(height: normalizeHeight(290))
                    .transition(.opacity)
            }
        }
        .padding(.top, normalizeHeight(20))
        .animation(.easeInOut, value: storyStep)
        .task {
            if storyStep == 0 {
                for i in 1...4 {
                    try? await Task.sleep(nanoseconds: 800_000_000)
                    withAnimation {
                        storyStep = i
                    }
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var storyStep = 0
    AnimatedStoryPages(storyStep: $storyStep)
}
