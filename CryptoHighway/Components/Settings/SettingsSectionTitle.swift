//
//  SettingsSectionTitle.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI

struct SettingsSectionTitle: View {
    var title: String
    // Ryu Etkisi — kuşanılan doktrin accent'i başlıkta hairline present eder
    // (WR hesap paneli kimlikle çerçevelenir). nil = nötr (mevcut davranış).
    var accent: Color? = nil
    var body: some View {
        HStack{
            if let accent {
                RoundedRectangle(cornerRadius: 2)
                    .fill(accent.opacity(0.55))
                    .frame(width: 2, height: normalize(10))
                    .padding(.trailing, normalizeWidth(2))
            }
            // 🔴 AYARLAR BAŞKA BİR UYGULAMADAN GELMİŞ GİBİ DURUYORDU
            // (2026-09-14, G10 · ekranlar arası süreklilik).
            //
            // Kare kanıtı: `karne/probe/settings.png` bölüm başlıklarını
            // cümle düzeninde, 12pt regular, %60 soluk basıyordu
            // ("General" · "Feedback" · "Visuals") — yani iOS Ayarlar
            // dili. Oyunun geri kalanı AYNI ROLÜ bambaşka basıyor:
            // "COLLECTION" · "LINE DEPTH" · "YOUR FOOTINGS" · "EARN HXP" —
            // büyük harf, mono, harf aralıklı bir EYEBROW.
            //
            // Aynı rol iki dilde konuşamaz. Ayarlar oyunun diline çekildi.
            //
            // ⚠ ÇEVİRİ BOZULMADI: büyük harfe `.textCase(.uppercase)` ile
            //   geçiliyor — SwiftUI bunu YERELE DUYARLI yapar, yani TR'de
            //   "i" → "İ" doğru çıkar. Dizeyi `.uppercased()` ile elle
            //   çevirmek Türkçe'de noktasız I üretirdi.
            // ⚠ Çeviri ZATEN VARDI ve ölçüldü: altı başlığın altısı da
            //   tr.lproj'da karşılığını taşıyor. "Ham İngilizce" şüphem
            //   ölçümle çürüdü; kusur dilde değil STİLDEYDİ.
            Text(LocalizedStringKey(title))
                .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .black))
                .textCase(.uppercase)
                .tracking(1.2)
                .foregroundStyle(.colorTextDark.opacity(0.55))
            Spacer()
        }
    }
}
