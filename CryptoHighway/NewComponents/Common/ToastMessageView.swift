//
//  ToastMessageView.swift
//  CryptoHighway
//
//  Refined toast — minimalist (Apple/Stripe/Linear language):
//   • Hairline 0.5pt border instead of 1pt
//   • Capsule (32pt corner) — pill geometry, less "card-on-screen"
//   • Compact icon (16pt, regular weight) — no big bold ornament
//   • Monospaced numerics (digits don't shift)
//   • Multi-layer subtle shadow — depth without visual noise
//   • Background blur via .thinMaterial — content peeks through
//

import SwiftUI

struct ToastMessageView: View {
    /// X411 — balon metninin satır sınırı (başlık ve mesaj ayrı ayrı). Bugünkü en uzun söz iki satır.
    static let balonSatirSiniri = 4
    /// X411 — balonun köşesi: tek satırlık balonun yüksekliğinin yarısı (kapsülle aynı görünüm), sarılınca köşe büyümez.
    static let balonKosesi: CGFloat = 22

    let title: String
    let message: String
    var icon: String = "info.circle"
    var accentColor: Color = Color.rdlVurgu

    // Kuşanılan doktrin = ince kimlik imzası; kuşanma yoksa NÖTR (strip yok,
    // sıfır ek iz). Kanonik okuma deseni (IdentityTitleNameplate emsali).
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }

    /// X415 (TF 2017 tarama 2 ✗B): balonun üç parçası (glif · başlık · mesaj) oyuncunun metin boyuyla AYNI oranda büyür —
    /// hepsinin çapası `.body` (emsal `KanitTip`: Inter + mono aynı `.body` çapası). Mono / glif puntosu `Font.sinirliOlcek`ten
    /// gelir; gövde bu ortamı OKUDUĞU için boy uygulama açıkken değişince balon yeniden çizilir (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip

    var body: some View {
        HStack(spacing: normalizeWidth(8)) {
            // Compact icon — 16pt regular, sits inline
            Image(systemName: icon)
                .font(.glifOlcekli(normalize(16), relativeTo: .body, weight: .regular))
                .foregroundStyle(accentColor)
                .frame(width: Font.sinirliOlcek(normalize(20), .body), height: Font.sinirliOlcek(normalize(20), .body))

            // X411 (TF 2017 son tarama ✗4): metin tek satıra kilitliydi (`lineLimit(1)` + 0.85 küçültme) — «Limit Fiyat»
            // kilit balonu «Limit, satış tara…» diye kesiliyordu (`son-tarama-85860e80/tr/w3-limit-fiyat-dokunus.png`).
            // Balonun sözü TAM okunur: başlık ve mesaj sarar (`balonSatirSiniri`), küçültme yok — her balonun mesajı
            // aynı puntoda (rol kuralı). Zemin sarılınca kapsül değil, aynı köşeli hap (tek satırda kapsülle aynı).
            VStack(alignment: .leading, spacing: 0) {
                // X415 ✗B: başlık `.inter` (Font.custom → .body ile kendiliğinden büyür) iken mesaj sabit `.system(size:)`
                // idi → AX1'de başlık büyüdü, açıklama L boyunda kaldı. Kök: iki satır iki ayrı ölçek yolu. Tek çapa: `.body`.
                Text(title)
                    .font(.interOlcekli(normalize(13), relativeTo: .body, weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                    .lineLimit(Self.balonSatirSiniri)
                    .fixedSize(horizontal: false, vertical: true)

                Text(message)
                    .font(.monoOlcekli(normalize(11), relativeTo: .body, weight: .medium))
                    .foregroundStyle(Color.rdlSoluk)
                    .lineLimit(Self.balonSatirSiniri)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, normalizeWidth(12))
        .padding(.vertical, normalizeHeight(8))
        .background(
            RoundedRectangle(cornerRadius: normalize(Self.balonKosesi), style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(Self.balonKosesi), style: .continuous)
                        .fill(Color.rdlDerinlik.opacity(0.45))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(Self.balonKosesi), style: .continuous)
                        .strokeBorder(accentColor.opacity(0.20), lineWidth: 0.5)
                )
                .shadow(color: accentColor.opacity(0.10), radius: 16, y: 4)
                .shadow(color: Color.rdlGolge(0.30), radius: 8, y: 2)
        )
        // Kuşanılan doktrin imzası: ince sol accent şeridi (statik, inset hairline).
        // İçerik layout'unu kaydırmaz, semantik accentColor'ı (hata rengi vb.) ezmez.
        // worn == nil ise render YOK → NÖTR, ek iz sıfır.
        .overlay(alignment: .leading) {
            if let worn {
                Capsule(style: .continuous)
                    .fill(worn.accent.opacity(0.5))
                    .frame(width: normalize(2.5))
                    .padding(.vertical, normalizeHeight(6))
                    .padding(.leading, normalizeWidth(4))
                    .allowsHitTesting(false)
            }
        }
        .padding(.horizontal, normalizeWidth(20))
        .padding(.top, normalizeHeight(6))
    }
}

#Preview {
    ZStack {
        LinearGradient(
            colors: [Color.rdlDerinlik, Color.rdlZemin],
            startPoint: .top,
            endPoint: .bottom
        ).ignoresSafeArea()

        VStack(spacing: 8) {
            ToastMessageView(
                title: "Drop Multiplier Locked",
                message: "15.0Kx stacked  •  streak 3x",
                icon: "scope",
                accentColor: Color.brandCyan
            )
            ToastMessageView(
                title: "Daily Streak Bonus",
                message: "+$10 claimed",
                icon: "sparkle",
                accentColor: Color.brandCyan
            )
            ToastMessageView(
                title: AppLocale.t("lfa.action.rejected.title"),
                message: "Not enough Virtual $ for Onegetsu",
                icon: "exclamationmark.triangle",
                accentColor: Color.rdlZararCH
            )
            Spacer()
        }
    }
}
