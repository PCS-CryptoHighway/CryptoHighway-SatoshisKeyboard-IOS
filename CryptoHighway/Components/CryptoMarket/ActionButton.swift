import SwiftUI

struct ActionButton: View {
    var shortAction: () -> Void = {}
    var action: () -> Void = {}
    var longAction: () -> Void = {}
    /// X358 tur 13 delta § 3 — yalnız yön tuşlarının (Short · Long) kapısı: emir fiyatı bekleniyor. Ortadaki Aksiyon
    /// (Harvest) fiyat istemez, açık kalır. Nedeni çağıranın satırında («BAĞLANIYOR…», `MarketBottomControls`).
    var yonKapali: Bool = false
    /// X401 (33. denetim Ş2): yön tuşları SOLUK — tutar serbest bakiyeyi aşıyor (`SKEmirTusuGorunumu`). Yalnız görünüm:
    /// tuş KAPANMAZ (basış emri yollar, sunucunun 409 `BARBELL_RISK_EXCEEDED` reddi ekranın hata yolunda). Ortadaki
    /// Aksiyon (Harvest) tutar okumaz, parlak kalır. Kural emir sayfasıyla aynı (`LongShortSheet`, %50).
    var yonSoluk: Bool = false
    /// X401 · 33-delta ŞD3: teminat kutusu yazılı ama okunamıyor (belirsiz `1,500` ya da geçersiz) → yön tuşları KAPALI
    /// (istek çıkmaz, SK Terminal `.sayiOkunamadi` emsali), söz Onay 296 `sk.terminal.hata.sayi`. Aksiyon açık.
    var yonSayiOkunamaz: Bool = false

    var body: some View {
        VStack(spacing: 0) {
        ZStack {
            HStack(spacing: 0) {
                Color.rdlZararCH
                
                LinearGradient(
                    colors: [Color.rdlZararCH, Color.rdlKazancCH],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                
                Color.rdlKazancCH
            }
            
            HStack(spacing: 0) {
                // 🔴 PARA YOLUNDAKİ ÜÇLÜ SESSİZDİ (2026-09-08, indeks:12.1).
                // `MarketBottomControls`ün çağırdığı bu bileşen Short/Action/
                // Long tuşlarını taşıyor — yani oyuncunun POZİSYON AÇTIĞI yer —
                // ve üçünde de ne haptik ne görsel basılma vardı. Üç-duyu
                // yasasının iki sütunu birden boştu.
                Button {
                    hapticFeedback()
                    shortAction()
                } label: {
                    // FIX (audit LOW): anlamsız 'R' → shortAction'a uygun 'Short' (compliance LONG/SHORT).
                    Text("Short")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .disabled(yonKapali)
                .disabled(yonSayiOkunamaz)
                
                Button {
                    //Action Button
                    hapticFeedback()
                    action()
                } label: {
                    Text("Action")
                        .frame(maxWidth: .infinity)
                }
                
                Button {
                    hapticFeedback()
                    longAction()
                } label: {
                    // FIX (audit LOW): anlamsız 'A' → longAction'a uygun 'Long' (compliance LONG/SHORT).
                    Text("Long")
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .disabled(yonKapali)
                .disabled(yonSayiOkunamaz)
            }
            // Görsel basılma üçüne birden: `.buttonStyle` KAPSAYICIYA
            // uygulandığında SwiftUI environment üzerinden içerideki tüm
            // butonlara miras kalır — üç ayrı satır yerine tek doğru yer.
            .buttonStyle(ScaleButtonStyle())
            .font(.inter(normalize(14), weight: .semibold))
            .foregroundStyle(Color.rdlZemin)
            .padding(.vertical, normalizeHeight(6))
            .padding(.horizontal, normalizeWidth(8))
            
        }
        // X401 Ş2: yan üçte birler (Short · Long) %50 soluk; zemin rengiyle örtü (opaklık 0,5 ile aynı görünüm), orta açık.
        .overlay {
            if yonSoluk {
                LinearGradient(
                    stops: [
                        .init(color: Color.rdlZemin.opacity(0.5), location: 0),
                        .init(color: Color.rdlZemin.opacity(0.5), location: 1.0 / 3),
                        .init(color: Color.rdlZemin.opacity(0), location: 1.0 / 3 + 0.04),
                        .init(color: Color.rdlZemin.opacity(0), location: 2.0 / 3 - 0.04),
                        .init(color: Color.rdlZemin.opacity(0.5), location: 2.0 / 3),
                        .init(color: Color.rdlZemin.opacity(0.5), location: 1),
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .allowsHitTesting(false)
            }
        }
        .frame(height: normalizeHeight(36))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .padding(.horizontal, normalizeWidth(16))

        // X358 tur 13 § 4 + delta — kapalı yön tuşları nedenini söyler (var olan «istek yolda» sözü, yeni söz yok).
        if yonKapali {
            SKYuzeyDurumu(metin: AppLocale.t("sk.m3.durum.soruluyor", value: "CONNECTING…"))
                .padding(.top, normalizeHeight(8))
        } else if yonSayiOkunamaz {
            SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.hata.sayi"))   // Onay 296 Ş2 sözü (SK Terminal ile aynı)
                .padding(.top, normalizeHeight(8))
        }
        }
    }
}

#Preview {
    ActionButton()
}
