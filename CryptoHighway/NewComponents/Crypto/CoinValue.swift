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
    private var tutarGovdesi: String? { change.map { change in SKSayi.fark(change, referans: price, dil: AppLocale.paraDili) } }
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

    // FIYAT-KARTI-DIZILIM:BAS
    /// X417 (TF 2017 son tarama 3 ✗2, `son-tarama-bb93d7ef/tr/w3-AX1-pro.png`): AX1'de fiyat sütunu ile 24 saat tablosu
    /// yan yana yarışıyordu — büyük fiyat iki satıra bölündü («63.979,» / «54»), 24sa değerleri bölündü («$65.455,0» /
    /// «0»), sıkışan üst satırda CANLI / SANAL hapları iz koduyla üst üste bindi. Onay 292 kalem 5 kalıbı «sığmazsa alt
    /// alta» (emsal `SKEmirKutuDuzeni` · `Probabilities` 1.g A): tetik ÖLÇÜMDÜR, boy adı değil — fiyatın ve 24 saat
    /// tablosunun DOĞAL enleri (gizli, kısıtsız kopya) + sütun aralığı kartın enine sığmıyorsa tablo fiyatın ALTINA iner
    /// (aynı sıra, sağa yaslı; eksiltme yok). Kart eni iki dizilimde aynıdır (ölçü dizilime bağlı değil, salınım yok).
    static let sutunAraligi: CGFloat = 8
    static func altAlta(fiyat: CGFloat, tablo: CGFloat, kart: CGFloat) -> Bool {
        guard fiyat > 0, tablo > 0, kart > 0 else { return false }
        return fiyat + sutunAraligi + tablo > kart
    }
    /// 40. denetim Ş1: ölçü kopyası CANLI değeri ölçmez — her rakam «0», ayraçlar aynen (aynı hane, aynı ayraç) ve
    /// fiyatta `.monospacedDigit()`. Dizge yalnız hane / ayraç sayısı değişince değişir: tick'te ölçü değişmez (ek gövde
    /// geçişi yok) ve eşik çevresinde dizilim tick'le gidip gelmez.
    static func olcuDizgesi(_ s: String) -> String { String(s.map { $0.isNumber ? "0" : $0 }) }
    // FIYAT-KARTI-DIZILIM:SON
    /// Büyük fiyatın yazısı — çizim ve ölçü kopyası aynı (tek site).
    private static var fiyatYazisi: Font { .inter(normalize(32), weight: .bold) }
    /// 24 saat değişim tutarının yazısı — çizim ve ölçü kopyası aynı (tek site, X420).
    private static var tutarYazisi: Font { .inter(normalize(13), weight: .regular) }
    /// X420: tutarın temsilî (eş genişlikli «0») doğal eni; 0 = henüz ölçülmedi (çerçeve bugünkü gibi).
    @State private var tutarDogal: CGFloat = 0
    @State private var fiyatDogal: CGFloat = 0
    @State private var tabloDogal: CGFloat = 0
    @State private var kartEni: CGFloat = 0
    private var altAltaDizilim: Bool { Self.altAlta(fiyat: fiyatDogal, tablo: tabloDogal, kart: kartEni) }

    var body: some View {
        Group {
            if altAltaDizilim {
                VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    fiyatSutunu(merdivenli: true)
                    istatistikSutunu
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
            } else {
                // Bugünkü dizilim aynen (L'de piksel aynı).
                HStack {
                    fiyatSutunu(merdivenli: false)
                    Spacer()
                    istatistikSutunu
                }
            }
        }
        .frame(maxWidth: .infinity)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { kartEni = $0 }
        .onChange(of: price) { old, new in
            guard new != old, old != 0 else { lastTickPrice = new; return }
            tickUp = new >= lastTickPrice
            lastTickPrice = new
            tickFlash = 1
            withAnimation(RDLMotion.honest(RDLMotion.arrive)) { tickFlash = 0 }
        }
        .onAppear { lastTickPrice = price }
    }

    /// Üst satırın öğeleri — canlı nabız + dolar işareti (kullanıcı: nokta ve $ olduğu yerde kalsın, rakamlar alt satırda).
    @ViewBuilder
    private var nabizVeDolar: some View {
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
    }

    /// Üst satırın rozetleri + kaynak izi — merdivenin iki basamağı da AYNI sırayı çizer (X414 `grafikRozetleri` emsali).
    @ViewBuilder
    private var rozetlerVeIz: some View {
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
                            .rdlYazi(.rozet)   // X390: mühür bir ROZETtir (plan § 0.3 rol kuralı 700 · 10 px; emsal `TerminalValueCard`)
                            .foregroundStyle(Color.rdlSoluk)
                            .padding(.horizontal, normalizeWidth(4))
                            .padding(.vertical, normalizeHeight(2))
                            .background(
                                Capsule().fill(Color.rdlGirdi)
                            )
                            .skSatirSarar(dogalEn: true)
                    }

                    // KAYNAK İZİ — fiyatın kaynağı (Binance kamu verisi). Aynı
                    // kartın grafiğindeki filigranın "FROM LIVE MARKET DATA"
                    // iddiası bu kayda dayanır. Sahne yoksa (Classic) çizilmez.
                    SKIzKodu("FKEZ4MKK")
    }

    /// Fiyat sütunu. `merdivenli` (yalnız alt alta dizilimde, sütun tam genişlik): üst satır X414 emsaliyle
    /// (`SKTerminalKoku` Fun başlığı) `SKSigmaMerdiveni` — ortak oranla 1 → 0,76; tabanda da sığmazsa nabız + $ kendi
    /// satırında, rozetler ve iz kodu altında aynı sırayla (hap koda binmez). Yan yana dizilimde satır bugünkü gibi.
    private func fiyatSutunu(merdivenli: Bool) -> some View {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                // ÜST SATIR — nokta (canlı nabız) + dolar işareti + SIMULATED
                // (kullanıcı: nokta ve $ olduğu yerde kalsın, rakamlar alt satırda).
                if merdivenli {
                    SKSigmaMerdiveni {
                        HStack(alignment: .center, spacing: normalizeWidth(6)) {
                            nabizVeDolar
                            rozetlerVeIz
                        }
                    } tasarsa: {
                        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                            HStack(alignment: .center, spacing: normalizeWidth(6)) { nabizVeDolar }
                            HStack(alignment: .center, spacing: normalizeWidth(6)) { rozetlerVeIz }
                        }
                    }
                } else {
                    HStack(alignment: .center, spacing: normalizeWidth(6)) {
                        nabizVeDolar
                        rozetlerVeIz
                    }
                }

                // ALT SATIR — rakamlar (kullanıcı: bir alt satırda dursun). $ üstte.
                // X417: sayı kırılmaz, küçülür (tek satır sözleşmesi; `SKYuzeyDegeri` notu).
                Text(priceDigits(price))
                    .font(Self.fiyatYazisi)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.3), value: price)
                    .skKendiKatmani()   // X256: yuvarlanan rakam kendi katmanında (kart her karede yeniden çizilmez)
                    // Tick glow — fiyat her güncellemede yön renginde hafifçe ışır (X256: `SKTikIsiltisi`).
                    .skTikIsiltisi(tickColor, guc: 0.38, yaricap: normalize(6), flash: tickFlash)
                    // X417 ölçü kopyası: fiyatın doğal eni (kısıtsız, çizilmez; dizilim kararı). Canlı değer değil, temsilî
                    // dizge (`olcuDizgesi`, eş genişlikli rakam): tick'te yeniden ölçülmez.
                    .background {
                        Text(Self.olcuDizgesi(priceDigits(price)))
                            .font(Self.fiyatYazisi)
                            .monospacedDigit()
                            .fixedSize()
                            .hidden()
                            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { fiyatDogal = $0 }
                    }

                HStack {
                    // Authenticity D1 (yasa 2,1) — sıfır hali '—' (yüzdeye dolar
                    // işareti basan '$-' bitti).
                    Text(tutarMetni)
                        .font(Self.tutarYazisi)
                        .foregroundStyle(tutarRengi)
                        .contentTransition(.numericText())
                        .animation(.easeInOut(duration: 0.3), value: change)
                        // X420 (TF 2017 tarama 4 ✗Y2, `son-tarama-bbadec94/tr/w2-AX1-item-terminal.png`: «-$1.072,69»un son
                        // hanesi kesik): tutarın eni rakama göre değişiyor (orantılı rakam: «1» dar), tick'te çerçeve 0,3 sn
                        // boyunca eski enden yeniye yürüyor ve kendi katmanı (`drawingGroup`) o sürede yeni rakamı eski ende
                        // kırpıyordu. Katman artık TEMSİLÎ enle kurulur (ölçü kopyası aşağıda: her rakam «0», eş genişlik —
                        // gerçek tutar bundan geniş olamaz): tick'te en değişmez, kırpma ve yüzde hapının sağa sola oynaması biter.
                        .frame(minWidth: tutarDogal > 0 ? tutarDogal : nil, alignment: .leading)
                        .skKendiKatmani()   // X256: yuvarlanan rakam kendi katmanında (kart her karede yeniden çizilmez)
                        // X420 ölçü kopyası (X417 kalıbı): canlı değer değil temsilî dizge — yalnız hane / ayraç sayısı
                        // değişince yeniden ölçülür, tick'te `onGeometryChange` tetiklenmez.
                        .background(alignment: .leading) {
                            Text(Self.olcuDizgesi(tutarMetni))
                                .font(Self.tutarYazisi)
                                .monospacedDigit()
                                .fixedSize()
                                .hidden()
                                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { tutarDogal = $0 }
                        }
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
    }

    // KAYNAK İZİ — 24 saatlik hacim / en yüksek / en düşük CoinGecko
    // kaydından; kod bloğun başında, değerlerin satırını genişletmez.
    private var istatistikSutunu: some View {
            VStack(alignment: .trailing, spacing: normalizeHeight(4)) {
                SKIzKodu("FKY52M35")
                istatistikTablosu(olcu: false)
                    // X417 ölçü kopyası: tablonun doğal eni (iz kodu girmez: kopyası balon kaydı açmasın). Değerler temsilî
                    // dizge (`olcuDizgesi`): uçlar canlı fiyatla oynasa da ölçü yalnız hane / ayraç sayısıyla değişir.
                    .background {
                        istatistikTablosu(olcu: true)
                            .fixedSize()
                            .hidden()
                            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { tabloDogal = $0 }
                    }
            }
    }

    /// Tablo değeri: çizimde aynen, ölçü kopyasında temsilî dizge (40. denetim Ş1).
    private func tabloDegeri(_ metin: String, olcu: Bool) -> String { olcu ? Self.olcuDizgesi(metin) : metin }

    /// `olcu`: ölçü kopyası — değerler `olcuDizgesi`nden (çizilmez); çizim `olcu: false` (bugünkü yazı aynen).
    private func istatistikTablosu(olcu: Bool) -> some View {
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
                        Text(tabloDegeri(formatVol(vol24), olcu: olcu))
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(Color.rdlMetin)
                        // X259: 24 saatlik uçlar canlı fiyatı dışarıda bırakamaz (`SK24SaatAraligi`).
                        Text(tabloDegeri(formatPrice(aralik24.yuksek), olcu: olcu))
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(Color.rdlMetin)
                        Text(tabloDegeri(formatPrice(aralik24.dusuk), olcu: olcu))
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(Color.rdlMetin)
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
