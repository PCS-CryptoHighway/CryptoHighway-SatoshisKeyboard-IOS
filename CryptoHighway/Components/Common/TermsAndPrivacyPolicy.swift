//
//  TermsAndPrivacyPolicy.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.09.2025.
//

import SwiftUI


//  ═══ MÜHÜR (2026-08-25) — ÇAĞRISIZ · dokunuş cırcırı ölçümünden ═══
//
//  KUSUR NEYDİ: `TermsAndPrivacyPolicy` tipinin depoda DIŞ ÇAĞRISI SIFIR — yalnız kendi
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

struct TermsAndPrivacyPolicy: View {
    var firstText: String = "By using CryptoHighway, you agree to the"
    var secondText: String = "Terms and Privacy Policy."
    
    // Kelimeleri dışarıdan alıyoruz
    var terms: String = "Terms"
    var and: String = " and "
    var privacyPolicy: String = "Privacy Policy"
    
    // Action'lar
    var termsAction: () -> Void = { }
    var privacyAction: () -> Void = { }
    
    var body: some View {
        VStack(spacing: 4) { 
            // 1. Satır: "By using CryptoHighway..."
            Text(LocalizedStringKey(firstText))
                .font(.inter(12, weight: .regular))
                .foregroundStyle(Color.rdlMetin)
            
            // 2. Satır: Linklerin olduğu kısım
            HStack(spacing: 0) {
                
                // TERMS BUTONU
                Text(LocalizedStringKey(terms))
                    .font(.inter(12, weight: .bold))
                    .foregroundStyle(Color.rdlKazancCH)
                    // his:[YOK] — tip ÇAĞRISIZ (yukarıdaki mühür): bu dokunuş hiç yaşanmıyor.
                    .onTapGesture {
                        termsAction()
                    }
                    .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                
                // " and "
                Text(LocalizedStringKey(and))
                    .font(.inter(12, weight: .regular))
                    .foregroundStyle(Color.rdlMetin)
                
                // PRIVACY POLICY BUTONU
                Text(LocalizedStringKey(privacyPolicy))
                    .font(.inter(12, weight: .bold))
                    .foregroundStyle(Color.rdlKazancCH)
                    // his:[YOK] — tip ÇAĞRISIZ (yukarıdaki mühür): bu dokunuş hiç yaşanmıyor.
                    .onTapGesture {
                        privacyAction()
                    }
                    .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
            }
        }
        .padding(.top, normalizeHeight(40))
    }
}

#Preview {
    TermsAndPrivacyPolicy(
        termsAction: { },
        privacyAction: { }
    )
}
