//
//  IdentityTitleNameplate.swift
//  CryptoHighway
//
//  Earned Nameplate — kazanılmış unvanın (STILL HAND / STORMBORN / UNBROKEN)
//  gömülü 8pt chip'ten çıkıp adının YANINDA her ekranda taşınan bir NAMEPLATE
//  olur. Herkesin gördüğü unvan = ustalığın en okunur maliyetli-sinyali ("yolu
//  bitiren azınlıktanım"). Kuşanmamışsa hiç render edilmez. brandGold YALNIZ
//  5/5 set-complete (kazanılmış statü rengi kanonu) — aksi halde doktrin accent.
//  Tamamen statik, leaf-izole, tap-zone'a temassız (RDL kimlik-noktası kuralı).
//

import SwiftUI

struct IdentityTitleNameplate: View {
    /// 5/5 set tamamlandı mı — true ise unvan brandGold (kazanılmış statü).
    var earned: Bool = false
    /// Unvan punto'su (bağlama göre; idle plaka daha büyük, header daha küçük).
    var size: CGFloat = 11
    /// Kenar hairline'ları göster (banner hissi); dar chip'lerde kapatılabilir.
    var showRules: Bool = true

    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }

    var body: some View {
        if let worn {
            let color = earned ? Color.brandGold : worn.accent
            HStack(spacing: normalizeWidth(5)) {
                if showRules {
                    Rectangle()
                        .fill(color)
                        .frame(width: normalize(10), height: 1)
                }
                Text(worn.title)
                    .font(.system(size: normalize(size), weight: .black, design: .monospaced))
                    .foregroundStyle(color)
                    .tracking(3)
                    .shadow(color: color.opacity(0.5), radius: normalize(6))
                if showRules {
                    Rectangle()
                        .fill(
                            LinearGradient(colors: [color.opacity(0.35), .clear], startPoint: .leading, endPoint: .trailing)
                        )
                        .frame(width: normalize(14), height: 1)
                }
            }
            .allowsHitTesting(false)
        }
    }
}
