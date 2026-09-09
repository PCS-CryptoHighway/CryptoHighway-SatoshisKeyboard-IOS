//
//  SquareButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//
//  ═══ MÜHÜR (2026-09-08) — GEÇİŞLİ ÖLÜ · kalem PK-compliance-13 ═══
//
//  KUSUR NEYDİ: bu bileşenin TEK çağıranı `AppleAndGoogleSquare` ve o dosya
//  2026-08-22'de MÜHÜRLENDİ (dış çağrısı sıfır). Yani `SquareButton` de o
//  günden beri GEÇİŞLİ ÖLÜDÜR: hiçbir oyuncu onu görmüyor.
//  `tools/numbers/auth_saglayici_esitlik_guard.py` bunu her koşuda ADIYLA
//  raporluyordu — "⚠ BORÇ SquareButton (2026-08-22, PK-compliance-13) — henüz
//  mühürsüz" — yani kusur ÖLÇÜLÜYORDU ama işaretlenmemişti.
//
//  NİYE MÜHÜR, NİYE SİLME: kardeşiyle AYNI gerekçe
//  ([[feedback_transform_dont_delete]]). Korunan şey render yolu değil KARAR:
//  44×44 kare sağlayıcı düğmesinin ölçüleri ve dokunma hedefi burada yazılı.
//  Kare düzen bir gün geri istenirse yeniden ölçülmez.
//
//  ⚠ DİRİLİŞ ŞARTI: bu bileşen canlanmadan ÖNCE `AppleAndGoogleSquare`ın
//  mühründeki EŞİTLİK kaydı (GEREK-0014 · Guideline 4.8) yeniden okunmalı —
//  Apple ile Google AYNI bileşenden ve AYNI modifier zinciriyle doğmalı.
//  Bugünkü canlı kapı `SignInWithCircleButton`tır ve eşitliği ORADA ölçülür.
//
//  ⚠ BU MÜHÜR SESSİZCE ÇÜRÜYEMEZ: nöbet "geçişli ölü / mühürlü / borç"
//  sayılarını her koşuda yeniden sayar. Bir gün bu dosyaya CANLI bir çağrı
//  doğarsa sayım değişir ve kapı konuşur ([[feedback_vakum_basari]]).
//

import SwiftUI

struct SquareButton: View {
    var iconName: String
    var action: () -> Void = {}
  
    var body: some View {
        Button {
            action()
        } label: {
            ZStack{
                RoundedRectangle(cornerRadius: normalize(14))
                    .foregroundStyle(.colorTextDark)
                    .frame(width: normalizeWidth(44), height: normalizeHeight(44))
                
                Image(iconName)
                    .resizable()
                    .frame(width: normalizeWidth(25), height: normalizeWidth(25))
            }
        }
        .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

    }
}
