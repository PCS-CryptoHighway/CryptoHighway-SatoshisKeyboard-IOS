//
//  CustomButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import SwiftUI

// ═══════════════════════════════════════════════════════════════════════════
// BUTON MERDİVENİ — bası GÖRÜNÜR oldu (2026-08-22, envanter [PK-gorsel-07])
// ═══════════════════════════════════════════════════════════════════════════
//
// ── KUSUR NEYDİ ───────────────────────────────────────────────────────────
// `CustomButton` giriş zincirinin BİRİNCİL CTA'sıdır: 29 çağrı / 26 dosya,
// bunların 18'i `View/Auth/` altında (SignIn · CreateAccount · CreatePassword ·
// CreateUsername · CreateName · StartView · AvatarSelection · VerifyEmail ·
// ForgotPassword · ForgotPasswordVerify · ResetPassword · ResetPasswordSuccess ·
// GuestEntryView · LinkAccountSheet · AuthOptions). Gövdesinde `hapticFeedback()`
// VARDI ama `.buttonStyle(` YOKTU — yani parmak titreşimi hissediyor, GÖZ
// hiçbir şey görmüyordu. Basılı hâl ile bırakılmış hâl PİKSEL OLARAK AYNIYDI.
// Üç duyunun ikisi (görme) sessizce eksikti; ses zaten call-site'ın işi.
//
// `CustomBorderButton`da üç duyunun İKİSİ birden eksikti: ne `.buttonStyle(`
// ne `hapticFeedback()`.
//
// ── NEDEN BU ÇÖZÜM: YENİ STİL İCAT EDİLMEDİ ───────────────────────────────
// RDL merdiveni zaten diskte duruyordu, benimseme eksikti:
//   • `LFAPressStyle`    (Components/Common/LFAPressStyle.swift) → BİRİNCİL,
//     scale 0.92 + opacity 0.82, easeOut 0.08s / spring 0.22-0.7.
//   • `ScaleButtonStyle` (Utils/ScaleButtonStyle.swift)          → İKİNCİL,
//     scale 0.95, easeInOut 0.10s, opacity YOK.
// Merdiven korunur: birincil 0.92 < ikincil 0.95, yani birincil DAHA ÇOK
// sıkışır. Parmak hiyerarşiyi hisseder.
//
// ── NEDEN `PrimaryCTAStyle` DEĞİL (planın 1. adımı burada ÖLÇÜMLE DÜZELDİ) ──
// Kalem "mevcut `PrimaryCTAStyle`ı uygula" diyordu; ölçüm bunu REDDETTİ.
// `PrimaryCTAStyle` kendi başlığında SERT SINIR taşıyor:
//     "LFA tap zone'ları … ve CryptoMarket/Pro tab bu stili KULLANMAZ."
// Ama `CustomButton` TAM OLARAK oralarda yaşıyor: `View/Main/Pro/CoinDetailView`
// (Trade CTA) ve `View/Main/Terminal/CryptoView` (barbell uyarısı + "Yes,
// Realize All"). Bu dosyaya `PrimaryCTAStyle` koymak, sheen'i tek hamlede Pro
// sekmesine taşırdı — yani belgeli bir sınırı DELERDİ. Merdivenin birincil
// basamağı `LFAPressStyle`dır; sheen para/karar CTA'sına (Store · Forge ·
// Merchant) ait kalır.
//
// ── 120Hz ───────────────────────────────────────────────────────────────────
// İki stil de yalnız GPU modifier'ı (`scaleEffect`/`opacity`), `repeatForever`
// yok, timer yok → main thread maliyeti 0; iPhone Air 8,33ms bütçesi bozulmaz.
//
// ⚠ Bu sözleşme `tools/numbers/buton_merdiveni_guard.py` ile ÇİVİLİDİR.
// ═══════════════════════════════════════════════════════════════════════════

// ═══════════════════════════════════════════════════════════════════════════
// DEVRE DIŞI HÂL — TEK KANON (15.2 · D-10, 2026-09-10)
// ═══════════════════════════════════════════════════════════════════════════
// KUSUR: bileşen `isEnabled`i OKUMUYORDU; devre dışı görünüm 22 çağrı yerinin
// KENDİ icadıydı ve beş lehçe doğmuştu: `.brand.opacity(0.1)` zemin üstüne
// koyu mürekkep (`brandTunes950`) + ayrıca `.opacity(0.5)` (AvatarSelection —
// 37-avatar.png'de "içi boş gri bar", etiket OKUNMUYOR) · sistem `.gray` (6)
// · bütün butona `.opacity(0.6)` (7) · `.colorTextDark.opacity(0.2)` (1) ·
// hiçbir görsel fark YOK (3 — devre dışıyken etkin görünüyordu).
// KANON: devre dışı = zemin `colorSurfaceDark` (#2E2E2E — buton VAR) + etiket
// `colorTextDark.opacity(0.6)` (≈#A2A2A2, kontrast ≈5:1 — etiket OKUNUR ama
// açıkça sönük). Çağrı yeri yalnız `.disabled(...)` der; renk/opaklık icat
// etmez. Nöbet: `tools/numbers/devre_disi_cta_guard.py`.
struct CustomButton: View {
    var title: String = "Button"
    var bgColor: Color = .colorSurfaceDark
    var textColor: Color = .colorTextDark
    var cornerRadius: CGFloat = 12
    var action: () -> Void = {}
    @Environment(\.isEnabled) private var isEnabled
    var body: some View {
        Button {
            hapticFeedback()
            action()
        } label: {

            Text(LocalizedStringKey(title))
                .font(.inter(normalize(16), weight: .semibold))
                .foregroundStyle(isEnabled ? textColor : Color.colorTextDark.opacity(0.6))
                .padding(.vertical, normalizeHeight(16))
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: normalize(cornerRadius))
                        .foregroundStyle(isEnabled ? bgColor : Color.colorSurfaceDark)
                )
        }
        // RDL merdiveni — BİRİNCİL basamak. Eksik olan buydu: haptik vardı,
        // görsel bası yoktu. (Sheen'li `PrimaryCTAStyle` DEĞİL — üstteki
        // gerekçeye bak: bu bileşen Pro/CryptoMarket yüzeyine de iniyor.)
        .buttonStyle(LFAPressStyle())
    }
}

/// RDL merdiveninin İKİNCİL basamağı — çerçeveli (outline) buton.
///
/// ⚠ ÖLÇÜM, 2026-08-22: bu bileşenin bu depoda **çağrı yeri YOK** — tek
/// görünüşü aşağıdaki `#Preview`. Silinmedi ([[feedback_transform_dont_delete]]):
/// merdivenin ikincil basamağı olarak DOĞRU hâlde mühürlenir, böylece ilk
/// call-site doğduğu gün üç duyuyu eksiksiz taşır. Bugünkü hâli üç duyunun
/// İKİSİNİ birden kaçırıyordu (ne bası, ne haptik).
struct CustomBorderButton: View {
    var title: String = "Button"
    var bgColor: Color = .colorSurfaceDark
    var textColor: Color = .colorTextDark
    var height: CGFloat = 10
    var width: CGFloat = 10
    var action: () -> Void = {}
    var body: some View {
        Button {
            // Dokunma da merdivende: birincil `.light` (varsayılan) iken
            // ikincil `.soft` — daha yumuşak. Emsal: FightBoutView'daki
            // `hapticFeedback(style: .soft)`. Yeni his İCAT EDİLMEDİ.
            hapticFeedback(style: .soft)
            action()
        } label: {
            ZStack {

                Text(LocalizedStringKey(title))
                    .font(.inter(16, weight: .bold))
                    .foregroundStyle(textColor)
                    .padding(.vertical, normalizeHeight(height))
                    .padding(.horizontal, normalizeWidth(width))
                    .background {
                        RoundedRectangle(cornerRadius: normalize(20))
                            .stroke(bgColor, lineWidth: 1)
                            .foregroundStyle(.clear)
                    }
            }
        }
        // RDL merdiveni — İKİNCİL basamak: scale 0.95 (birincilin 0.92'sinden
        // ZAYIF), opacity yok. Hiyerarşi parmakta ölçülebilir kalır.
        .buttonStyle(ScaleButtonStyle())
    }

}

#Preview {
    ZStack {
        Color.colorTabBar
            .ignoresSafeArea()
        VStack {
            CustomButton()
            CustomBorderButton()
        }
    }
}
