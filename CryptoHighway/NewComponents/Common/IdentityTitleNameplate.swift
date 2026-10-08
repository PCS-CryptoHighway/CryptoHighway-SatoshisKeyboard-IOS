//
//  IdentityTitleNameplate.swift
//  CryptoHighway
//
//  Earned Nameplate — kazanılmış unvanın (STILL HAND / STORMBORN / UNBROKEN)
//  gömülü 8pt chip'ten çıkıp adının YANINDA her ekranda taşınan bir NAMEPLATE
//  olur. Herkesin gördüğü unvan = ustalığın en okunur maliyetli-sinyali ("yolu
//  bitiren azınlıktanım"). Kuşanmamışsa hiç render edilmez. brandGold YALNIZ
//  beşi de KAZANILMIŞ 5/5 (`IdentitySet.isProven`, Server `unvanHesapla.earned`)
//  — Gold'la alınan 5/5 ve eksik set doktrin accent'inde kalır.
//  Tamamen statik, leaf-izole, tap-zone'a temassız (RDL kimlik-noktası kuralı).
//

import SwiftUI

struct IdentityTitleNameplate: View {
    /// Beşi de kazanılmış mı (`isProven(in:)`) — true ise unvan brandGold.
    var earned: Bool = false
    /// Unvan punto'su (bağlama göre; idle plaka daha büyük, header daha küçük).
    var size: CGFloat = 11
    /// Kenar hairline'ları göster (banner hissi); dar chip'lerde kapatılabilir.
    var showRules: Bool = true

    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }

    // 🔴 5/5 KÖPRÜSÜ (2026-08-24) — `earned`ın VM'siz yolu.
    // Bu bileşenin görünmesi gereken üst-bar yüzeylerinde `userVM` YOK
    // (ölçüldü: `HeaderView` kendi env'inde taşımıyor, `TopNavigatorBar` hiç).
    // Köprü olmadan oralara `earned: false` ile konurdu ⇒ aynı unvan bir
    // ekranda altın, diğerinde accent. Gerekçe: `refreshSetCompleteBridge`.
    // Tur 14 (2026-10-08): köprü SAHİPLİK bayrağını okuyordu → Gold'la alınan
    // 5/5'te plaka altın, Dōjō şeridi aksan. Artık KANIT bayrağı.
    @AppStorage(IdentitySet.setProvenKey) private var koprKanit: Bool = false
    @AppStorage(IdentitySet.setCompleteForKey) private var koprHat: String = ""

    /// Açıkça geçilen `earned` KAZANIR (VM'i olan çağrı yerleri onu geçer);
    /// geçilmemişse köprü devreye girer. Köprü yalnız bayrak GÜNCEL doktrin
    /// için hesaplanmışsa güvenilir — eşleşme yoksa accent'e düşer, yani
    /// bayat veri altın veremez.
    private var earnedResolved: Bool {
        earned || (!wornRaw.isEmpty && koprHat == wornRaw && koprKanit)
    }

    var body: some View {
        if let worn {
            let color = earnedResolved ? Color.brandGold : worn.accent
            HStack(spacing: normalizeWidth(4)) {
                if showRules {
                    Rectangle()
                        .fill(color)
                        .frame(width: normalize(10), height: 1)
                }
                Text(worn.title)
                    .font(.system(size: normalize(size), weight: .black, design: .monospaced))
                    .foregroundStyle(color)
                    // 🔴 `normalize()` EKLENDİ (2026-08-24). Ölçüm: bu satır
                    // dosyadaki TEK ölçek-dışı sayıydı — `spacing`, iki
                    // `Rectangle`, `font` ve `shadow` hepsi `normalize()`den
                    // geçiyor, harf aralığı geçmiyordu. Sonuç sessizdi ve
                    // ters yöndeydi: SE'de glif küçülür ama aralık SABİT
                    // kalır ⇒ plaka EN DAR ekranda ORANSAL OLARAK GENİŞLER.
                    // Yani bütçenin en sıkı olduğu yerde en çok yer kaplıyordu.
                    .tracking(normalize(3))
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
