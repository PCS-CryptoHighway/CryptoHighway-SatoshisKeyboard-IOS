import SwiftUI

struct CoinStatsCard: View {
    /// X346: yüzdeler `Double?` — `nil` = bilinmiyor (sunucu vermedi / istek düştü) → «—» soluk; 0 diye yeşil basılmaz.
    let change5m: Double?
    let change1h: Double?
    let change6h: Double?
    let change24h: Double?
    /// X351: hacim · net hacim · alış oranı · işlem adedi de `nil` = bilinmiyor → «—» soluk (kaynaksız `0` / `0.5` yok).
    let vol5m: Double?
    let netVol: Double?
    let buyRatio: Double?   // 0.0 – 1.0
    let travers24h: Int?
    /// Onay 291 kalem 2 — «24sa» «—»su GEÇİCİ mi (coin bağlamı: değer okunacak). Eşya bağlamında kaynak yok (kalıcı):
    /// `false`, etiket yok (denetim tur 13 § 7). Çağıran bilir.
    var degisim24Bekleniyor: Bool = false
    /// Onay 292 Kalem 2 — kalıcı «—» VoiceOver'da `ZeroLaw.unknown` («BİLİNMİYOR» / «UNKNOWN»; alan adı ayrı öğe olarak hemen
    /// önce okunur). 1 sa · 24 sa değişimi yalnız değer okunmayacaksa kalıcı: çağıranın `degisim24Bekleniyor: false`ı (eşya
    /// bağlamı, `statsVM` yüklenmez). 5 dk · 6 sa değişimi, 5 dk hacim, net hacim, işlem adedi her bağlamda kaynaksız
    /// (`CoinStatsViewModel` X346 · X351).
    private var degisimKaynaksiz: Bool { !degisim24Bekleniyor }

    private var sellRatio: Double? { buyRatio.map { 1.0 - $0 } }

    var body: some View {
        VStack(spacing: 0) {
            // MARK: Change row
            HStack(spacing: normalizeWidth(32)) {
                // X358 tur 13 delta § 7 (HÜKÜM C): TR aynı kartın onaylı kardeşleri gibi küçük harf, boşluksuz («24sa» ·
                // «5dk Hacim») → «5dk · 1sa · 6sa»; EN «5m · 1h · 6h» aynen. Eskiden anahtarsız literal (TR'de İngilizce).
                changeItem(label: AppLocale.t("coin.stats.change5m"), value: change5m, kalici: true)
                changeItem(label: AppLocale.t("coin.stats.change1h"), value: change1h, kalici: degisimKaynaksiz)
                changeItem(label: AppLocale.t("coin.stats.change6h"), value: change6h, kalici: true)
                // Onay 291 kalem 2: yalnız «24sa» geçici (değer okunacak) «bekleniyor» alır; Onay 292 Kalem 2: kaynaksız «—» «BİLİNMİYOR».
                changeItem(label: AppLocale.t("coin.stats.change24h"), value: change24h, bekleyenSes: degisim24Bekleniyor, kalici: degisimKaynaksiz)
            }

            // MARK: Vol row
            HStack {
                VStack(alignment: .leading) {
                    Text(AppLocale.t("coin.stats.vol5m"))
                        .font(.inter(normalize(12), weight: .semibold))
                        .foregroundStyle(Color.rdlSolukIkincil)
                    Text(vol5m.map(formatShort) ?? "—")
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(changeColor(vol5m))
                        .accessibilityLabel(vol5m.map(formatShort) ?? ZeroLaw.unknown)   // Onay 292 Kalem 2: kaynaksız «—»
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading) {
                    Text(AppLocale.t("coin.stats.netVol"))
                        .font(.inter(normalize(12), weight: .semibold))
                        .foregroundStyle(Color.rdlSolukIkincil)
                    Text(netVol.map(formatShort) ?? "—")
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(changeColor(netVol))
                        .accessibilityLabel(netVol.map(formatShort) ?? ZeroLaw.unknown)   // Onay 292 Kalem 2: kaynaksız «—»
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading) {
                    Text("")
                        .font(.inter(normalize(12), weight: .semibold))
                    ratioBar(ratio: buyRatio, isBuy: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.top, normalizeHeight(12))

            // MARK: Travers row
            HStack {
                VStack(alignment: .leading) {
                    Text(AppLocale.t("pro.stats.travers24h"))
                        .font(.inter(normalize(12), weight: .semibold))
                        .foregroundStyle(Color.rdlSolukIkincil)
                    Text(travers24h.map(formatCount) ?? "—")
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(travers24h == nil ? Color.rdlSoluk : Color.rdlMetin)
                        .accessibilityLabel(travers24h.map(formatCount) ?? ZeroLaw.unknown)   // Onay 292 Kalem 2: kaynaksız «—»
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                // Boş alan – Net Buyers kaldırıldı, hizalama bozulmasın
                Color.clear
                    .frame(maxWidth: .infinity)

                VStack(alignment: .leading) {
                    
                    ratioBar(ratio: sellRatio, isBuy: false)
                    
                    Text("")
                        .font(.inter(normalize(12), weight: .semibold))
                    
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.top, normalizeHeight(12))
        }
        .padding(.vertical, normalizeHeight(8))
        .padding(.horizontal, normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(Color.rdlMetin.opacity(0.05))
        )
    }

    // MARK: - Helpers

    @ViewBuilder
    private func changeItem(label: String, value: Double?, bekleyenSes: Bool = false, kalici: Bool = false) -> some View {
        // X381 · Onay 292 Kalem 1: renk basılan (2 haneye yuvarlanmış) yüzdenin yönünden; sıfır görünen «%0,00» nötr.
        let color: Color = skYonRengi(value.map { SKSayi.yuzdeYonu($0) } ?? 0, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)
        HStack(spacing: normalizeWidth(4)) {
            Text(label)
                .font(.inter(normalize(12), weight: .semibold))
                .foregroundStyle(Color.rdlSolukIkincil)
            // K6 (I-K6-9): EN `+1.20%` · TR `+%1,20`; sıfır işaretsiz.
            let metin = value.map { SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "—"
            Text(metin)
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(color)
                // Onay 291 kalem 2: bekleyen etiket yalnız «24sa» çağrısında (`bekleyenSes`); öteki alanlarda etiket = görünen bayt.
                // Onay 292 Kalem 2: kaynaksız (kalıcı) «—» → `ZeroLaw.unknown` (alan adı ayrı öğe, hemen önce okunur).
                .sk24SaatSesi(value == nil && kalici ? ZeroLaw.unknown : metin, bekleniyor: bekleyenSes && value == nil)
        }
    }

    @ViewBuilder
    private func ratioBar(ratio: Double?, isBuy: Bool) -> some View {
        // X351: oran bilinmiyorsa çubuk boş, etiket «—», hepsi soluk (yarı dolu yeşil / kırmızı «50.0%» uydurmaydı).
        let color: Color = ratio == nil ? Color.rdlSoluk : (isBuy ? Color.rdlKazancCH : Color.rdlZararCH)
        let filled = normalizeWidth(50) * CGFloat(ratio ?? 0)
        let label = (ratio.map { SKSayi.sayi($0 * 100, hane: 1, dil: AppLocale.paraDili) + "% " } ?? "— ") + (isBuy ? "Buy" : "Sell")

        HStack(spacing: normalizeWidth(4)) {
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: normalize(12))
                    .foregroundStyle(color.opacity(0.3))
                    .frame(width: normalizeWidth(50), height: normalizeHeight(4))
                RoundedRectangle(cornerRadius: normalize(12))
                    .foregroundStyle(color)
                    .frame(width: filled, height: normalizeHeight(4))
            }
            Text(label)
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(color)
                .lineLimit(1)
                .fixedSize()
        }
        .padding(.vertical, normalizeHeight(2))
        .padding(.horizontal, normalizeWidth(8))
        .background(
            RoundedRectangle(cornerRadius: normalize(24))
                .foregroundStyle(color.opacity(0.05))
        )
    }

    /// X381 · Onay 292 Kalem 1: renk basılan kısa tutarın yönünden (`formatShort` metni); sıfır görünen «$0» nötr.
    private func changeColor(_ value: Double?) -> Color {
        skYonRengi(value.map { skGovdeYonu(formatShort($0)) } ?? 0, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)
    }

    /// SAYI POLİTİKASI §7b.5 — HALF-UP İHLALİ FIX (piyasa verisi, R1).
    /// Eski gövde half-up'ı MUTLAK değer üzerinde uyguluyordu: net hacim
    /// −1.250 → "−$1.2K" (negatif akış olduğundan KÜÇÜK). Kanonik
    /// `formatToShortNumber` floor'u işaretli değer üzerinde uygular
    /// (−1.250 → "−1.3K"); "−" ile "$" sırası eskisiyle birebir korunur.
    private func formatShort(_ value: Double) -> String {
        let s = formatToShortNumber(value, dil: AppLocale.paraDili)
        return s.hasPrefix("-") ? "-$\(s.dropFirst())" : "$\(s)"
    }

    private func formatCount(_ value: Int) -> String {
        // SAYI POLİTİKASI §7b.5 — HALF-UP İHLALİ FIX (2026-08-20).
        // Yerel `String(format: "%.1fK")` HALF-UP yuvarlar: 1_999_999 → "2.0M".
        // "hiçbir yuvarlama oyuncunun LEHİNE olamaz" (TrueScale.swift başlığı) →
        // kanonik geçit floor'lar ve kademe atlamasını da klipler (999_999 → "999.9K",
        // yereldeki hâli "1000.0K" idi).
        // Kardeşi `formatShort` (para yolu) zaten bu geçitten geçiyordu;
        // 24s işlem ADEDİ olan bu yol geride kalmıştı.
        formatToShortNumber(value, dil: AppLocale.paraDili)
    }
}

#Preview {
    ZStack {
        DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))
        CoinStatsCard(
            change5m: 0.12,
            change1h: -0.45,
            change6h: 1.23,
            change24h: -2.10,
            vol5m: 12_400_000,
            netVol: -3_200_000,
            buyRatio: 0.508,
            travers24h: 295_000
        )
        .padding(.horizontal, 16)
    }
}
