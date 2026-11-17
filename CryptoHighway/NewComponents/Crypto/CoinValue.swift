//
//  CoinValue.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 13.03.2026.
//

// 🔴 UYGULAMA İÇİ DİL SEÇİMİ BU EKRANA ULAŞMIYORDU (2026-09-13).
//
// `AppLocale.t` seçilen dile göre AYRI bundle açar; `Text("literal")` ise
// `Bundle.main` üzerinden CİHAZIN dilini okur. Telefonu İngilizce, oyunu
// Türkçe seçmiş oyuncu burada yarım Türkçe görüyordu — ve çeviriler tabloda
// ZATEN VARDI. Eksik olan çeviri değil, ona giden YOLDU.
//
// ⚠ Anahtarlar DEĞİŞMEDİ (cümle-anahtar borcu C4'ün konusu, ayrı kalem);
//   yalnız çözümleme `AppLocale.t`ye alındı.
import SwiftUI

struct CoinValue: View {
    let price: Double
    /// X353: `nil` = bilinmiyor → «—» soluk (X368: yüzde de yalnız «—», birimsiz — Piyasa başlığı `CoinAction` ile aynı). Bilinen tam 0 bir SAYIDIR (işaretsiz, eksi olmayan yönün renginde:
    /// arama satırı ve Piyasa başlığıyla tek davranış). Eskiden `0` hem «değişmedi» hem «bilinmiyor»du.
    let change: Double?
    let changePct: Double?
    let high24: Double
    let low24: Double
    let vol24: Double
    /// Onay 291 kalem 2 — bilinmeyen yüzde GEÇİCİ mi (değer okunacak: coin bağlamı). `CoinValue` iki hâli kendisi ayıramaz
    /// (ikisinde de `nil`); çağıran verir. Eşya bağlamının «—»su kaynaksız (kalıcı): `false`, etiket yok.
    var yuzdeBekleniyor: Bool = false
    /// Onay 292 Kalem 2 — bilinmeyen yüzde KALICI mı (eşya bağlamı, X375: 24 saatte işlem yok). Kalıcı «—» «24 saatlik
    /// değişim BİLİNMİYOR» diye okunur; tutarın kaynaksız «—»su (eşya bağlamında hep) sesli okunmaz (Onay 291 NOT-10 · NOT-7).
    var yuzdeKalici: Bool = false
    /// SK: fiyat akışının durumu — rozet çifti `● LIVE · VIRTUAL $` (canlı dil
    /// KARAR; notu §2.2). `nil` = Classic: bugünkü tek çip (metni E-0'da
    /// "VIRTUAL $" oldu).
    var besleme: SKBeslemeDurumu? = nil

    /// X259 — gösterilen 24 saat aralığı: CoinGecko uçları canlı tikle birleşik (min/max), uydurma yok.
    private var aralik24: SK24SaatAraligi.Goruntu { SK24SaatAraligi.goster(dusuk: low24, yuksek: high24, canli: price) }
    /// X346 + X353: «—» (bilinmiyor = `nil`) yön rengi almaz. X381 · Onay 292 Kalem 1: işaret VE renk ekranda basılan
    /// (yuvarlanmış) değerden, tutar ve yüzde her biri kendi metninden (`skYonRengi`); sıfır görünen değer işaretsiz +
    /// nötr (bilinen tam 0 da, yuvarlanınca 0 da: eskiden ikisi de yeşil, minik artı «+$0.00»).
    private var tutarGovdesi: String? { change.map { SKSayi.fark($0, referans: price, dil: AppLocale.paraDili) } }
    private var tutarYonu: Int { tutarGovdesi.map(skGovdeYonu) ?? 0 }
    private var tutarMetni: String { tutarGovdesi.map { (tutarYonu > 0 ? "+" : "") + $0 } ?? "—" }
    private var tutarRengi: Color { skYonRengi(tutarYonu, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH) }
    private var yuzdeRengi: Color { skYonRengi(SKSayi.yuzdeYonu(changePct ?? .nan), kar: Color.rdlKazancCH, zarar: Color.rdlZararCH) }   // nil → .nan → 0 (soluk)

    // Live Pulse — her fiyat tick'inde yön rengiyle atan canlı nabız (yeşil↑ /
    // kırmızı↓). Piyasa "nefes alır"; canlı market verisi göstergesi (SIMULATED
    // çerçevesi trading'e ait, korunur). Tick-driven → repeatForever YOK.
    @State private var tickFlash: CGFloat = 0
    @State private var tickUp: Bool = true
    @State private var lastTickPrice: Double = 0
    private var tickColor: Color { tickUp ? Color.rdlKazancCH : Color.rdlZararCH }

    private var yuzdeMetni: String { changePct.map { SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "—" }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                // ÜST SATIR — nokta (canlı nabız) + dolar işareti + SIMULATED
                // (kullanıcı: nokta ve $ olduğu yerde kalsın, rakamlar alt satırda).
                HStack(alignment: .center, spacing: normalizeWidth(6)) {
                    // Canlı nabız — tick geldikçe yön rengiyle atar.
                    Circle()
                        .fill(tickColor)
                        .frame(width: normalize(6), height: normalize(6))
                        .opacity(0.32 + 0.68 * tickFlash)
                        // X256: ışıltı sabit gölge + opaklık (`SKTikIsiltisi`); renkli gölge her kareyi yeniden çizdiriyordu.
                        .skTikIsiltisi(tickColor, guc: 0.7, yaricap: normalize(4), flash: tickFlash)

                    Text("$")
                        .font(.inter(normalize(32), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)
                        .skTikIsiltisi(tickColor, guc: 0.38, yaricap: normalize(6), flash: tickFlash)

                    // Apple 3.1.5(a) — her simüle fiyat yüzeyi açıkça işaretli.
                    // 🔴 AÇIKÇA İŞARETLİ OLMAK OKUNABİLİR OLMAKTIR (2026-09-15 · 21.237)
                    //    Türetildi (zemin kareden + `colorTextDark`=#FFFFFF):
                    //    kapsül dolgusu (%10 beyaz) zemini AÇIYOR, yani rozetin
                    //    kendi kabı kontrastını DÜŞÜRÜYOR → α=0.45'te 3.42:1,
                    //    8pt metin için gereken 4.5'in altında.
                    //    ⚠ Karede 2.53:1 ölçülmüştü; 8pt'de hiçbir piksel tam
                    //      güce ulaşmadığı için KARE ÖLÇÜMÜ küçük metinde
                    //      gerçeğinden sönük çıkar. Karar TÜRETMEYE göre verildi.
                    if let besleme {
                        // SK: canlılık + sanal $ (rozet rolü, 18 px — `SKCanliRozeti`).
                        SKCanliRozeti(durum: besleme)
                        SKSanalDolarRozeti()
                    } else {
                        Text(AppLocale.t("sim.badge"))
                            // X390: mühür bir ROZETtir (plan § 0.3 rol kuralı 700 · 10 px; emsal `TerminalValueCard` · `SelectPairSheet`).
                            .rdlYazi(.rozet)
                            .foregroundStyle(Color.rdlSoluk)
                            .padding(.horizontal, normalizeWidth(4))
                            .padding(.vertical, normalizeHeight(2))
                            .background(
                                Capsule().fill(Color.rdlGirdi)
                            )
                            .skTekSatir()
                    }

                    // KAYNAK İZİ — fiyatın kaynağı (Binance kamu verisi). Aynı
                    // kartın grafiğindeki filigranın "FROM LIVE MARKET DATA"
                    // iddiası bu kayda dayanır. Sahne yoksa (Classic) çizilmez.
                    SKIzKodu("FKEZ4MKK")
                }
                .onChange(of: price) { old, new in
                    guard new != old, old != 0 else { lastTickPrice = new; return }
                    tickUp = new >= lastTickPrice
                    lastTickPrice = new
                    tickFlash = 1
                    withAnimation(RDLMotion.honest(RDLMotion.arrive)) { tickFlash = 0 }
                }
                .onAppear { lastTickPrice = price }

                // ALT SATIR — rakamlar (kullanıcı: bir alt satırda dursun). $ üstte.
                Text(priceDigits(price))
                    .font(.inter(normalize(32), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.3), value: price)
                    .skKendiKatmani()   // X256: yuvarlanan rakam kendi katmanında (kart her karede yeniden çizilmez)
                    // Tick glow — fiyat her güncellemede yön renginde hafifçe ışır (X256: `SKTikIsiltisi`).
                    .skTikIsiltisi(tickColor, guc: 0.38, yaricap: normalize(6), flash: tickFlash)

                HStack {
                    // Authenticity D1 (yasa 2,1) — sıfır hali '—' (yüzdeye dolar
                    // işareti basan '$-' bitti).
                    Text(tutarMetni)
                        .font(.inter(normalize(13), weight: .regular))
                        .foregroundStyle(tutarRengi)
                        .contentTransition(.numericText())
                        .animation(.easeInOut(duration: 0.3), value: change)
                        .skKendiKatmani()   // X256: yuvarlanan rakam kendi katmanında (kart her karede yeniden çizilmez)
                        // Onay 291 NOT-10: tutar ve yüzde birlikte bilinmezken tek öğe, tek etiket (yüzdenin etiketi söyler).
                        // Onay 292 Kalem 2 (NOT-7): kalıcı bağlamda tutarın kaynaksız «—»su yüzde biliniyorken de okunmaz.
                        .accessibilityHidden(change == nil && (yuzdeKalici || (changePct == nil && yuzdeBekleniyor)))

                    Text(yuzdeMetni)   // X368: bilinmeyen yüzde «—» (eskiden «—%»; TR'de % önde olduğundan «—%» iki dilde de yanlıştı)
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(yuzdeRengi)
                        .padding(.vertical, normalizeHeight(2))
                        .padding(.horizontal, normalizeWidth(4))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .foregroundStyle(yuzdeRengi.opacity(0.1))
                        )
                        .contentTransition(.numericText())
                        .animation(.easeInOut(duration: 0.3), value: changePct)
                        .skKendiKatmani()   // X256: yuvarlanan rakam kendi katmanında (kart her karede yeniden çizilmez)
                        .sk24SaatSesi(yuzdeMetni, bekleniyor: changePct == nil && yuzdeBekleniyor, kalici: yuzdeKalici)   // Onay 291 kalem 2 · Onay 292 kalem 2
                }
            }

            Spacer()

            // KAYNAK İZİ — 24 saatlik hacim / en yüksek / en düşük CoinGecko
            // kaydından; kod bloğun başında, değerlerin satırını genişletmez.
            VStack(alignment: .trailing, spacing: normalizeHeight(4)) {
                SKIzKodu("FKY52M35")
                HStack {
                    VStack(alignment: .leading) {
                        Text(AppLocale.t("24h Vol"))
                            .font(.inter(normalize(11), weight: .regular))
                            .foregroundStyle(Color.rdlSolukIkincil)
                        Text(AppLocale.t("24h High"))
                            .font(.inter(normalize(11), weight: .regular))
                            .foregroundStyle(Color.rdlSolukIkincil)
                        Text(AppLocale.t("24h Low"))
                            .font(.inter(normalize(11), weight: .regular))
                            .foregroundStyle(Color.rdlSolukIkincil)
                    }
                    .padding(.trailing, normalizeWidth(8))

                    VStack(alignment: .trailing) {
                        Text(formatVol(vol24))
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(Color.rdlMetin)
                        // X259: 24 saatlik uçlar canlı fiyatı dışarıda bırakamaz (`SK24SaatAraligi`).
                        Text(formatPrice(aralik24.yuksek))
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(Color.rdlMetin)
                        Text(formatPrice(aralik24.dusuk))
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(Color.rdlMetin)
                    }
                }
            }
        }
    }

    /// Fiyatın YALNIZ rakam kısmı ($ olmadan) — alt satırda gösterilir ($ üstte).
    private func priceDigits(_ value: Double) -> String {
        formatPrice(value).replacingOccurrences(of: "$", with: "")
    }

    // Authenticity D1 (yasa 2,1) — virgül-hack kaldırıldı ('90,18' aynı ekrandaki
    // ProCoinCard/LongShortSheet'in nokta lehçesiyle çelişiyordu); fiyat biçimi
    // ortak formattedPrice (SymbolFormatting) helper'ına bağlandı. Sıfır hali '—'.
    private func formatPrice(_ value: Double) -> String {
        guard value != 0 else { return "—" }
        return "$\(formattedPrice(value, dil: AppLocale.paraDili))"
    }

    /// SAYI POLİTİKASI §7b.5 + §7b.6 — HALF-UP İHLALİ FIX.
    /// 24s hacim bir KARAR sayısı değildir (fiyat/kotasyon değil), bu yüzden R1
    /// kısaltması KALIR; ama `String(format: "$%.0fM", …)` HALF-UP yuvarlıyordu
    /// (1.499.999 → "$1M", 1.500.000 → "$2M": %33 sapma). Kanonik
    /// `formatToShortNumber` floor uygular ve tek geçittir.
    private func formatVol(_ value: Double) -> String {
        guard value != 0 else { return "—" }
        return "$\(formatToShortNumber(value, dil: AppLocale.paraDili))"
    }
}

#Preview {
    ZStack {
        Color.rdlZemin.ignoresSafeArea()
        CoinValue(price: 90.18, change: 2.18, changePct: 2.53, high24: 90.27, low24: 82.35, vol24: 237_000_000)
            .padding(.horizontal, 16)
    }
}
