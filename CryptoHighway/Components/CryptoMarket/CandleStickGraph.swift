import Charts
import SwiftUI

// MARK: - Public Chart

struct PriceLineChart: View {
    let symbol: String
    let interval: String
    /// X321 · Y2 — çizim boyu çağıranın çerçevesine eşit olabilir (Piyasa: pencereye sığan boy). `nil` = 260 (ProView aynen).
    /// Sabit 260 Piyasa'nın 250'lik çerçevesinden taşıyordu; küçülen çerçevede eksen etiketleri sonraki içeriğin altında kalırdı.
    var yukseklik: CGFloat? = nil

    private var cizimBoyu: CGFloat { yukseklik ?? normalizeHeight(260) }

    @EnvironmentObject private var marketVM: MarketViewModel

    // Domain kontrolü
    @State private var domainStart: Date = Date().addingTimeInterval(-15)
    @State private var domainEnd: Date = Date()
    @State private var isLiveFollowing: Bool = true

    // Inspect (uzun basılı tut)
    @State private var isInspecting: Bool = false
    @State private var hoveredIndex: Int? = nil
    @State private var annotationAlignment: Alignment = .leading
    @State private var annPos: AnnotationPosition = .automatic

    // Pan / zoom state
    @State private var lastDragX: CGFloat = 0
    /// X420 Ş2: eksen sözünün (Swift Charts varsayılanı `.caption`) metin boyu ölçeği — L'de 1, AX1'de ≈ 1,67. Söz
    /// bununla seyrelir (`SKGrafikEksenIsaretleri.sozluler`): büyük yazıda söz «18:…» diye kısalmaz.
    @ScaledMetric(relativeTo: .caption) private var eksenYaziOlcegi: CGFloat = 1
    /// X420 denetim 2 şart 4: sözsüz işaretin çentik boyu (sözlü işaretinki sözün boyu kadar, Swift Charts varsayılanı).
    private static let sozsuzCentik: CGFloat = 4
    /// X420 denetim 2 (fiyat etiketi ↔ Y ekseni sözü): Y ekseni sözünün satır boyu (`.caption2`, L'de 13 pt; metin
    /// boyuyla büyür) ve güncel fiyat etiketinin dikey iç payı (2 + 2). Çizim alanının boyu ölçülür (≥ 1 pt değişimde).
    @ScaledMetric(relativeTo: .caption2) private var eksenSozBoyu: CGFloat = 13
    /// X420 denetim 4 (b): örtme kuralına sözün SATIR boyu değil MÜREKKEP boyu girer — `.caption2` rakamının boyu (L'de
    /// 11 pt punto → ≈ 8 pt) + üstte ve altta 1 pt nefes. Satır boyuyla kural, rakamı etikete değmeyen sözü de düşürüyordu
    /// (EN AX1 «62,850.00»: etiketin 27 pt üstünde, satır kutuları sınırda → basılmadı; TR'de 30 pt → basıldı).
    @ScaledMetric(relativeTo: .caption2) private var eksenSozMurekkebi: CGFloat = 10
    /// #401 · «her şey gerçek»: fiyat çizgisinin ve altındaki alanın eğrisi. `.monotone` (tekdüze kübik) iki komşu
    /// kapanışın arasında hiçbir zaman ikisinin dışına çıkmaz; eski Catmull-Rom eğrisi keskin dönüşte fiyatın hiç gitmediği
    /// yere sahte çukur / tepe çiziyordu (gerçek Binance BTCUSDT 1m 120 mumda 119 aralığın 44'ü taştı, 22 örnek mumların
    /// [en düşük, en yüksek] aralığının da dışında). Çizgi ve alan AYNI eğriyi kullanır; ikisi ayrışırsa alan çizgiden taşar.
    static let egri: InterpolationMethod = .monotone
    static let fiyatEtiketiDikeyPayi: CGFloat = 2
    static let fiyatEtiketiYatayPayi: CGFloat = 4
    /// X420 denetim 4 (a): etiketin ve Y sözünün ölçü kopyalarının eni (temsilî dizge; tick'te değişmez) ve grafiğin sağ
    /// kenarının pencere içindeki yeri. Üçünden Y ekseni bandının asgari eni çıkar (`SKGrafikEksenIsaretleri.etiketBantEni`).
    @State private var etiketEni: CGFloat = 0
    @State private var sozEni: CGFloat = 0
    @State private var grafikSagi: CGFloat = 0
    @State private var cizimAlaniBoyu: CGFloat = 0
    /// #402: çizim alanının eni — «LIVE» düğmesi Y ekseni bandının soluna oturur (bant = grafik eni − çizim alanı eni).
    @State private var cizimAlaniEni: CGFloat = 0
    /// #440 ikinci aşama: gövde / kuyruk dikişi ekran pikseline oturur → çizim alanının ekrandaki sol kenarı ve TAM eni
    /// (`cizimAlaniEni` ≥ 1 pt kapılıdır; dikiş için yetmez) ve ekranın piksel ölçeği.
    @State private var cizimAlaniSolu: CGFloat = 0
    @State private var cizimAlaniTamEni: CGFloat = 0
    /// Gövde katmanı (`GrafikGovdeKatmani`) eksen sözü taşımaz; çizim alanının grafiğin içindeki yerine, tam boyutunda oturur.
    @State private var cizimAlani: CGRect = .zero
    private static let grafikZemini: String = "sk.grafik.cizim"
    @Environment(\.displayScale) private var ekranOlcegi

    var body: some View {
        // -- Basit sabitler: type-check rahatlatır
        let items: [Candle] = marketVM.candles
        let closes: [Double] = items.map(\.close)
        let yMin: Double = (closes.min() ?? 0)
        let yMax: Double = (closes.max() ?? 1)
        let pad: Double = max((yMax - yMin) * 0.05, yMax * 0.0001)
        // K6-b (I-K6-9): eksende hane GRAFİK BAŞINA sabit — son kapanışın
        // `fiyatBasamagi`; etiket başına değişmez. Ayraç dilden, `$` yok (K6-a).
        let eksenHane: Int = SKSanalDolar.fiyatBasamagi(items.last?.close ?? 0)
        let dil: SKParaDili = AppLocale.paraDili

        // 🔴 YÖN RENGİ (2026-09-14, Reader talebi: "yükseliş/düşüş rengi ve dolgu").
        //
        // Eski hâlde çizgi de dolgu da TEK renkti (`colorTextDark`) ve fiyatın
        // yönü grafikten OKUNMUYORDU. Üstelik renk mantığı zaten vardı:
        // `LivePriceText.color(for:)` yönü renge çeviriyor — ama bu grafik onu
        // `forcedColor: .colorTextDark` ile EZİYORDU.
        //
        // ⚠ RENK İCAT EDİLMEDİ: kanon `Color.swift`te yazılı —
        //   brandGreen #10B981 (buy/long/profit) · brandRed #EF4444 (sell/short/loss).
        // ⚠ YÖN GÖRÜNEN PENCEREDEN TÜRER, tüm seriden değil: oyuncu neye
        //   bakıyorsa onun yönünü okur. Düz ise nötr kalır — uydurma yön yok.
        let gorunen: [Candle] = items.filter { $0.day >= domainStart && $0.day <= domainEnd }
        let yonSerisi: [Candle] = gorunen.count >= 2 ? gorunen : items
        let yonRenk: Color = {
            guard let ilk = yonSerisi.first?.close, let son = yonSerisi.last?.close,
                  ilk != son else { return Color.rdlMetin }
            return son > ilk ? .brandGreen : .brandRed
        }()

        // 🔴 VERİ HAREKETİ — `RDLMotion` tek kapısından geçer, yani oyuncunun
        //    "Varış hareketi" düğmesi ve sistemin "Hareketi Azalt" ayarı
        //    ikisi de BU grafiği de yönetir. Ayrı bir anahtar İCAT EDİLMEDİ.
        let veriHareketi: Animation? = RDLMotion.honest(RDLMotion.reveal)

        let latest: Date = items.last?.day ?? Date()
        let defaultWindow: TimeInterval = defaultWindowSeconds(for: interval)
        let initialStart: Date = latest.addingTimeInterval(-defaultWindow)

        // Önceden hesapla
        // X401 (G-A2): işaretler ve sözün çözünürlüğü GÖRÜNEN pencereden (`SKGrafikEksenIsaretleri`). Eskiden pencere eşit
        // altıya bölünüyor (`fixedTicks`), söz aralığın varsayılan penceresinden geliyordu (`labelFormat(for:)`): çimdikle
        // 2 dk'ya inen «Süre» ekseni 24 sn arayla dakika basıyordu → «10:13 · 10:13 · 10:14 · 10:14 · 10:15».
        let eksen: SKGrafikEksenIsaretleri.Sonuc = SKGrafikEksenIsaretleri.kur(bas: domainStart, son: domainEnd)
        let xLabelFormat: Date.FormatStyle = eksenBicimi(eksen.cozunurluk)
        let ticks: [Date] = eksen.anlar
        let sozluSirali: [Date] = SKGrafikEksenIsaretleri.sozluler(eksen.anlar, cozunurluk: eksen.cozunurluk, yaziOlcegi: Double(eksenYaziOlcegi))
        let sozlu: Set<Date> = Set(sozluSirali)
        let domain: ClosedRange<Date> = domainStart...domainEnd
        let yDomain: ClosedRange<Double> = (yMin - pad)...(yMax + pad)
        // X420 denetim 4 (a): bant yalnız etiket KIRPILACAKSA açılır — etiketin sözden taşan kısmı grafiğin sağındaki kenar
        // boşluğuna sığıyorsa (L) yer tutucu 0, çizim alanı daralmaz; sığmıyorsa (AX1) etiket kenar payıyla içeri alınır.
        let bantEni: CGFloat = CGFloat(SKGrafikEksenIsaretleri.etiketBantEni(etiket: Double(etiketEni), soz: Double(sozEni), grafikSagi: Double(grafikSagi),
                                                                             pencere: Double(Normalize.kullanilabilirGenislik)))
        // X420 denetim 4 (3): çizilen seri GÖRÜNEN pencereye kırpılır. Swift Charts çizim alanını kırpmaz; pencere yeni
        // mumla kayınca (ya da oyuncu kaydırınca / yakınlaştırınca) pencerenin dışında kalan eski mumlar çizim alanının
        // soluna, kenar boşluğuna çiziliyordu (iz: «Süre» 600 sn pencere, 30 sn'de bir kayma → her kaymada ≈ 12 pt daha).
        let cizilen: [Candle] = Self.pencereMumlari(items, bas: domainStart, son: domainEnd)
        // #440: çizilen seri ekran çözünürlüğüne seyreltilir (kova başına ilk · en düşük · en yüksek · son; canlı nokta hep
        // kalır). Ölçek (`yMin` / `yMax`), inceleme ve güncel fiyat işareti TAM veriden (`items`) okur; tik animasyonu aynen.
        let seyrek: [Candle] = Self.seyrekMumlar(cizilen, bas: domainStart, son: domainEnd, en: cizimAlaniEni)
        // #440 ikinci aşama (patlama): tik yalnız son noktayı oynatır; animasyonun her karesinde bütün seriyi yeniden kurmamak
        // için seri gövde (animasyonsuz ayrı `Chart`, `GrafikGovdeKatmani`) + kuyruk (bu `Chart`) diye bölünür
        // (`SKGrafikEksenIsaretleri.kuyrukBol`). Bölünemiyorsa (`nil`) hepsi burada çizilir; gövde katmanı yalnız ızgarayı taşır.
        let bolum: SKGrafikEksenIsaretleri.Kuyruk? = SKGrafikEksenIsaretleri.kuyrukBol(
            seyrek.map(\.openTime), bas: domainStart.timeIntervalSince1970, son: domainEnd.timeIntervalSince1970,
            alanSolu: Double(cizimAlaniSolu), alanEni: Double(cizimAlaniTamEni), olcek: Double(ekranOlcegi),
            kovaSuresi: SKGrafikEksenIsaretleri.seyreltKovaSuresi(bas: domainStart.timeIntervalSince1970, son: domainEnd.timeIntervalSince1970, en: Double(cizimAlaniEni)))
        let govde: [Candle] = bolum.map { Array(seyrek[..<$0.sabitSon]) } ?? []
        let kuyruk: [Candle] = bolum.map { Array(seyrek[$0.kuyrukBas...]) } ?? seyrek
        let pencereSuresi: TimeInterval = domainEnd.timeIntervalSince(domainStart)
        let maskeSolu: Date = domainStart.addingTimeInterval(-pencereSuresi)
        let maskeSagi: Date = domainEnd.addingTimeInterval(pencereSuresi)
        let govdeSonu: Date = bolum.map { Date(timeIntervalSince1970: $0.solSon) } ?? maskeSolu
        let kuyrukBasi: Date = bolum.map { Date(timeIntervalSince1970: $0.sagBas) } ?? maskeSolu
        let dolguUstu: Double = SKGrafikEksenIsaretleri.dolguUstu(enYuksek: seyrek.map(\.close).max() ?? yMax, alt: yDomain.lowerBound, ust: yDomain.upperBound)
        let sonNoktaGorunur: Bool = items.last.map { $0.day >= domainStart && $0.day <= domainEnd } ?? false

        return Group {
            // FIX (audit MEDIUM): 'items.count < 0' hiçbir zaman doğru olamaz → boş-durum
            // placeholder'ı asla gösterilmiyordu. Niyet boş veri durumu: items.isEmpty.
            if items.isEmpty {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.rdlKart)
                    .frame(
                        width: normalizeWidth(360),
                        height: cizimBoyu
                    )
            } else {
                Chart {
                    seriesContent(items: kuyruk, yMin: yMin, pad: pad, renk: yonRenk, dolguUstu: dolguUstu)
                        .mask { RectangleMark(xStart: .value("Time", kuyrukBasi), xEnd: .value("Time", maskeSagi)) }
                    if let lastItem = items.last {
                            currentPriceIndicator(symbol: symbol, item: lastItem, nokta: sonNoktaGorunur)
                        }
                    inspectContent(
                        items: items,
                        isInspecting: isInspecting,
                        hoveredIndex: hoveredIndex,
                        annotationAlignment: annotationAlignment,
                        xLabelFormat: xLabelFormat,
                        annPos: annPos
                    )
                }
                .chartXScale(domain: domain)
                .chartYScale(domain: yDomain)
                // 🔴 ANİMASYON AYRIMI (2026-09-14). Eski hâl
                // `.transaction { $0.animation = nil }` ile HER ŞEYİ
                // donduruyordu — ve bunun HAKLI bir yarısı vardı:
                // parmakla kaydırma/yakınlaştırma sırasında ölçek animasyonlu
                // olursa hareket parmağın ARDINDAN gelir ve gecikme gibi
                // okunur. Ama aynı satır veri değişimini de donduruyordu:
                // fiyat geldiğinde çizgi akmıyor, ZIPLIYORDU.
                //
                // ⇒ İki değişim AYRILDI:
                //     · etki alanı (pan/zoom)  → animasyon YOK, 1:1 parmak
                //     · veri (yeni kapanış)    → akar
                .animation(nil, value: domainStart)
                .animation(nil, value: domainEnd)
                .animation(veriHareketi, value: items.count)
                .animation(veriHareketi, value: items.last?.close)
                // 🔴 SIMULATED FİLİGRANI (2026-09-14, Apple 3.1.5(a)).
                //    Market ekranı diriltilince `simulated_kapsam_guard` bu
                //    yaprağı yakaladı: canlı fiyat çizen bir grafik, işlemin
                //    SİMÜLE olduğunu söylemeden gösterilemez. Kanonik yardımcı
                //    zaten vardı (`SimulatedChartWatermark`), grafik onu
                //    çağırmıyordu — ölü yüzeyken kimse görmüyordu.
                .simulatedChartWatermark()
                .chartXAxis {
                    AxisMarks(values: ticks) { v in
                        // #440 ikinci aşama: ızgara çizgisi gövde katmanında (`GrafikGovdeKatmani`) — serinin gövdesinin altında kalsın.
                        if let d: Date = v.as(Date.self), sozlu.contains(d) {
                            AxisTick().foregroundStyle(Color.rdlMetin)
                            // X420 Ş2 + denetim 2 şart 4: Swift Charts sözü komşu İŞARETE kadar olan ene sıkıştırıyor («19:…»),
                            // doğal eninde kırpıyor, sağ kenardan taşanı hiç basmıyordu. Buradaki söz yalnız YER TUTAR (eksen
                            // bandının boyu; eni 0 → taşamaz, düşmez); görünen söz `eksenSozleri`nde, doğal eninde.
                            AxisValueLabel { Text(verbatim: xLabelFormat.format(d)).fixedSize().hidden().frame(width: 0) }   // X360: hazır metin — `Text(_:format:)` biçimin yerelini ortamın (cihaz) yereliyle ezer
                        } else {
                            // Sözsüz işaretin çentiği kısa: komşu sözün (doğal eninde, bu işaretin altına uzanabilir) içinden geçmez.
                            AxisTick(length: Self.sozsuzCentik).foregroundStyle(Color.rdlMetin)
                        }
                    }
                }
                .chartYAxis {
                    AxisMarks(
                        position: .trailing,
                        values: .automatic
                    ) { v in
                        AxisTick().foregroundStyle(Color.rdlMetin)
                        // X420 denetim 2: güncel fiyat etiketinin hizasındaki söz basılmaz (etiket yarım örtüyordu).
                        // Denetim 4 (a): her söz, bandın asgari eni kadar bir YER TUTUCU da taşır (boyu 0). Eskiden bant yalnız
                        // sözün eni kadardı («62.850,00», ince); etiket («$62.803,08», kalın + `$` + 8 pt iç pay) ondan genişti ve
                        // grafiğin dışına, AX1'de ekranın sağ kenarının dışına taşıyordu. Yer tutucu örtülen sözde de durur; orada
                        // yazı hiç basılmaz (boyu 0 kalan söz komşusuyla çakışmaz).
                        if let val: Double = v.as(Double.self) {
                            let ortulu: Bool = SKGrafikEksenIsaretleri.fiyatEtiketiOrter(deger: val, fiyat: items.last?.close, aralik: yDomain.upperBound - yDomain.lowerBound,
                                                                                         cizimBoyu: Double(cizimAlaniBoyu), sozBoyu: Double(eksenSozMurekkebi),
                                                                                         etiketBoyu: Double(eksenSozBoyu + 2 * Self.fiyatEtiketiDikeyPayi))
                            AxisValueLabel {
                                ZStack(alignment: .leading) {
                                    Color.clear
                                        .frame(width: bantEni, height: 0)
                                        .accessibilityHidden(true)
                                    if !ortulu {
                                        Text(SKSayi.eksen(val, dil: dil, hane: eksenHane))
                                    }
                                }
                            }
                                .foregroundStyle(Color.rdlSoluk)
                                .font(.caption2)
                        }
                    }
                }
                .chartPlotStyle { alan in
                    alan.onGeometryChange(for: CGFloat.self) { $0.size.height } action: { h in
                        if abs(h - cizimAlaniBoyu) >= 1 { cizimAlaniBoyu = h }
                    }
                    .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { w in
                        if abs(w - cizimAlaniEni) >= 1 { cizimAlaniEni = w }
                    }
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { c in
                        if abs(c.minX - cizimAlaniSolu) >= 0.01 { cizimAlaniSolu = c.minX }
                        if abs(c.width - cizimAlaniTamEni) >= 0.01 { cizimAlaniTamEni = c.width }
                    }
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(Self.grafikZemini)) } action: { c in
                        if abs(c.minX - cizimAlani.minX) >= 0.01 || abs(c.minY - cizimAlani.minY) >= 0.01
                            || abs(c.width - cizimAlani.width) >= 0.01 || abs(c.height - cizimAlani.height) >= 0.01 { cizimAlani = c }
                    }
                }
                .chartBackground { proxy in
                    eksenSozleri(proxy: proxy, sozluler: sozluSirali, xLabelFormat: xLabelFormat)
                }
                .chartOverlay { proxy in
                    OverlayGestureView(
                        proxy: proxy,
                        isInspecting: $isInspecting,
                        hoveredIndex: $hoveredIndex,
                        annotationAlignment: $annotationAlignment,
                        domainStart: $domainStart,
                        domainEnd: $domainEnd,
                        isLiveFollowing: $isLiveFollowing,
                        lastDragX: $lastDragX,
                        items: items,
                        dataBounds: marketVM.candlesBounds,
                        interval: interval,
                        onAnnotationPositionChange: { pos in self.annPos = pos }
                    )
                }
                .overlay(alignment: .topTrailing) {
                    if !isLiveFollowing {
                        Button {
                            hapticFeedback()   // üç duyu: göz + parmak (Market dirilişi, 2026-09-14)
                            snapToLive(
                                latest: items.last?.day,
                                window: defaultWindow
                            )
                        } label: {
                            Text("LIVE")
                                .font(.caption).bold()
                                .padding(.horizontal, 8).padding(.vertical, 4)
                                .background(.ultraThinMaterial, in: Capsule())
                                .skTekSatir()
                        }
                        .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                        // #402: düğme en üst Y sözünü örtüyordu (AX1'de «62.» kalıyordu, L'de de) — Y ekseni bandının
                        // soluna, çizim alanının sağ üst köşesine oturur. Söz hiç örtülmez.
                        .padding(.top, 8)
                        .padding(.trailing, CGFloat(SKGrafikEksenIsaretleri.canliDugmeSagPayi(
                            grafikEni: Double(normalizeWidth(360)), cizimEni: Double(cizimAlaniEni))))
                    }
                }
                .frame(width: normalizeWidth(360), height: cizimBoyu)
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxX } action: { x in
                    if abs(x - grafikSagi) >= 0.5 { grafikSagi = x }
                }
                // #440 ikinci aşama: serinin gövdesi + ızgara çizgileri, bu grafiğin çizim alanının tam altında. `.equatable()`:
                // tikte girdileri aynı kalır → gövde hiç yeniden kurulmaz.
                .coordinateSpace(.named(Self.grafikZemini))
                .background(alignment: .topLeading) {
                    if cizimAlani.width >= 1, cizimAlani.height >= 1 {
                        GrafikGovdeKatmani(
                            govde: govde, mumSayisi: items.count,
                            domain: domain, yDomain: yDomain, yMin: yMin, pad: pad, renk: yonRenk, dolguUstu: dolguUstu,
                            maskeSolu: maskeSolu, govdeSonu: govdeSonu, veriHareketi: veriHareketi, ticks: ticks,
                            en: cizimAlani.width, boy: cizimAlani.height
                        )
                        .equatable()
                        .offset(x: cizimAlani.minX, y: cizimAlani.minY)
                    }
                }
                .background {
                    GrafikFiyatEtiketi(symbol: symbol, olcu: true)
                        .monospacedDigit()
                        .fixedSize()
                        .hidden()
                        .accessibilityHidden(true)
                        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { en in
                            if abs(en - etiketEni) >= 0.5 { etiketEni = en }
                        }
                }
                .background {
                    Text(CoinValue.olcuDizgesi(SKSayi.eksen(items.last?.close ?? 0, dil: dil, hane: eksenHane)))
                        .font(.caption2)
                        .monospacedDigit()
                        .fixedSize()
                        .hidden()
                        .accessibilityHidden(true)
                        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { en in
                            if abs(en - sozEni) >= 0.5 { sozEni = en }
                        }
                }
                .onChange(of: marketVM.candles.count) { _, _ in
                    guard isLiveFollowing, let last = items.last?.day else {
                        return
                    }
                    domainEnd = last
                    domainStart = last.addingTimeInterval(
                        -defaultWindowSeconds(for: interval)
                    )
                }
                .task(id: "\(symbol)|\(interval)") {
                    // reset
                    hoveredIndex = nil
                    isInspecting = false
                    isLiveFollowing = true

                    // X310 · G25 — mum çekmenin TEK sahibi `MarketChartSection`.
                    // Burada da `marketVM.start` vardı: `start` mumları boşaltır →
                    // bölüm çarka döner, bu grafik söküldü → cevap gelince grafik
                    // yeniden doğar → `.task` yine `start` → sonsuz döngü (sunucu
                    // günlüğü 23:08 · 23:18: saniyede ~20 `/market/chart`, sonra
                    // 429; ekranda hiç bitmeyen çark).

                    domainEnd = latest
                    domainStart = initialStart
                }
                //                .onDisappear { marketVM.stop() }
            }
        }
    }

    /// X420 denetim 2 şart 4 — saat ekseninin GÖRÜNEN sözleri (yer tutucu `chartXAxis`te). Her sözlü işaretin sözü doğal
    /// eninde, işaretin yanında; sağ kenardan taşacak söz sola çekilir (`SKGrafikEksenIsaretleri.sozSolu`): en yeni an
    /// hep sözlü. Dikeyde eksen bandının (çizim alanının altı) ortasında. Renk ve punto eksenin rolü (`.caption`).
    private func eksenSozleri(proxy: ChartProxy, sozluler: [Date], xLabelFormat: Date.FormatStyle) -> some View {
        GeometryReader { geo in
            if let cerceve = proxy.plotFrame {
                let alan: CGRect = geo[cerceve]
                let en: CGFloat = geo.size.width
                let boy: CGFloat = geo.size.height
                ZStack {
                    ForEach(sozluler, id: \.self) { d in
                        if let x: CGFloat = proxy.position(forX: d) {
                            Color.clear.overlay(alignment: .topLeading) {
                                Text(verbatim: xLabelFormat.format(d)).font(.caption)   // X360: hazır metin
                                    .foregroundStyle(Color.rdlMetin)
                                    .fixedSize()
                                    .alignmentGuide(.leading) { s in
                                        -CGFloat(SKGrafikEksenIsaretleri.sozSolu(isaret: Double(alan.minX + x), soz: Double(s.width), en: Double(en)))
                                    }
                                    .alignmentGuide(.top) { s in -(alan.maxY + max(0, (boy - alan.maxY - s.height) / 2)) }
                            }
                        }
                    }
                }
                .frame(width: en, height: boy)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
        }
    }

    /// X420 denetim 4 (3): mumları görünen pencereye kırpar (`SKGrafikEksenIsaretleri.pencereyeKirp`): içeridekiler aynen,
    /// pencereyi kesen parçanın kenardaki değeri aradeğerle. Kenar noktası yalnız çizim içindir (`openTime` = kenar).
    static func pencereMumlari(_ mumlar: [Candle], bas: Date, son: Date) -> [Candle] {
        let b = bas.timeIntervalSince1970, s = son.timeIntervalSince1970
        guard let ilk = mumlar.first, let sonMum = mumlar.last, ilk.openTime < b || sonMum.openTime > s else { return mumlar }
        return SKGrafikEksenIsaretleri.pencereyeKirp(mumlar.map { SKGrafikEksenIsaretleri.Nokta(x: $0.openTime, y: $0.close) }, bas: b, son: s).map {
            Candle(openTime: $0.x, open: $0.y, high: $0.y, low: $0.y, close: $0.y, volume: 0, quoteVolume: 0, closeTime: $0.x, takerBuyQuoteVolume: 0)
        }
    }

    /// #440: çizilen mumları ekran çözünürlüğüne seyreltir (`SKGrafikEksenIsaretleri.seyrelt`): x = `openTime`, y = kapanış,
    /// `en` = çizim alanının eni (pt; ölçülmeden önce 0 → hepsi aynen). Kalan her mum gerçek mumdur, kimliği (`openTime`) aynı.
    static func seyrekMumlar(_ mumlar: [Candle], bas: Date, son: Date, en: CGFloat) -> [Candle] {
        let kalan = SKGrafikEksenIsaretleri.seyrelt(mumlar.map { SKGrafikEksenIsaretleri.Nokta(x: $0.openTime, y: $0.close) },
                                                    bas: bas.timeIntervalSince1970, son: son.timeIntervalSince1970, en: Double(en))
        return kalan.count == mumlar.count ? mumlar : kalan.map { mumlar[$0] }
    }

    // Canlıya dön
    private func snapToLive(latest: Date?, window: TimeInterval) {
        guard let last = latest else { return }
        domainEnd = last
        domainStart = last.addingTimeInterval(-window)
        isLiveFollowing = true
    }
}

/// Grafiğin güncel fiyat etiketi — TEK tanım: çizim (`olcu: false`, canlı fiyat) ve Y ekseni bandının yer tutucusu
/// (`olcu: true`: temsilî dizge, her rakam «0», çağıran eş genişlikli basar; yalnız hane / ayraç sayısı değişince
/// değişir, tick'te bant oynamaz). İkisi aynı punto ve aynı iç paydan → bandın eni etiketin eninden küçük olamaz (X420 denetim 4 a).
struct GrafikFiyatEtiketi: View {
    let symbol: String
    let olcu: Bool

    var body: some View {
        LivePriceText(
            symbol: symbol,
            font: .caption2.bold(),
            forcedColor: Color.rdlMetin,
            olcu: olcu
        )
        .padding(.horizontal, PriceLineChart.fiyatEtiketiYatayPayi)
        .padding(.vertical, PriceLineChart.fiyatEtiketiDikeyPayi)
        .background(
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.rdlGirdi)
        )
    }
}

// --- ChartContent helper'ları: (View değil!) ---

@ChartContentBuilder
private func currentPriceIndicator(
    symbol: String,
    item: Candle,
    /// Son nokta görünen pencerenin içinde mi (dışındaysa çizim alanının dışına çizilirdi).
    nokta: Bool
) -> some ChartContent {
    // 1. Yatay Kesikli Çizgi
    RuleMark(y: .value("Current Price", item.close))
        .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 3]))
        .foregroundStyle(Color.rdlSoluk)
        
        .annotation(position: .trailing, alignment: .leading) {
            GrafikFiyatEtiketi(symbol: symbol, olcu: false)
        }

    if nokta {
        PointMark(
            x: .value("Time", item.day),
            y: .value("Close", item.close)
        )
        .symbolSize(8)
        .foregroundStyle(Color.rdlMetin.opacity(0.5 ))
    }
}

/// #440 ikinci aşama: gövde katmanı (`GrafikGovdeKatmani.swift`) da bu tanımı çağırır → dosya dışına açık.
@ChartContentBuilder
func seriesContent(
    items: [Candle],
    yMin: Double,
    pad: Double,
    /// Serinin YÖNÜ — çağıran türetir (görünen pencereden). Grafik rengi
    /// icat etmez, kanondan (`brandGreen`/`brandRed`) gelir; düzde nötr.
    renk: Color,
    /// #440 ikinci aşama: dolgunun başladığı yer, çizim alanının boyuna oranla (`SKGrafikEksenIsaretleri.dolguUstu`).
    dolguUstu: Double
) -> some ChartContent {
    ForEach(items, id: \.openTime) { item in
        LineMark(
            x: .value("Time", item.day),
            y: .value("Close", item.close)
        )
        .interpolationMethod(PriceLineChart.egri)
        .lineStyle(.init(lineWidth: 2))
        .foregroundStyle(renk)

        AreaMark(
            x: .value("Time", item.day),
            yStart: .value("Base", yMin - pad),
            yEnd: .value("Close", item.close)
        )
        .interpolationMethod(PriceLineChart.egri)
        .foregroundStyle(
            // #440 ikinci aşama: seri gövde + kuyruk diye iki `Chart`ta çizilir; dolgu parçanın kendi kutusuna değil çizim
            // alanına hizalanır ve serinin en yüksek kapanışından başlar → iki parça tek dolgu gibi birleşir (bölünmeden önceki ile aynı).
            LinearGradient(
                stops: [
                    .init(color: renk.opacity(0.22), location: dolguUstu),
                    .init(color: renk.opacity(0), location: 1),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .alignsMarkStylesWithPlotArea()
    }
}

@ChartContentBuilder
private func inspectContent(
    items: [Candle],
    isInspecting: Bool,
    hoveredIndex: Int?,
    annotationAlignment: Alignment,
    xLabelFormat: Date.FormatStyle,
    annPos: AnnotationPosition
) -> some ChartContent {
    if isInspecting, let i = hoveredIndex, i < items.count {
        let h = items[i]

        RuleMark(x: .value("Time", h.day))
            .lineStyle(.init(lineWidth: 1, dash: [2, 2]))
            .foregroundStyle(Color.rdlSoluk)

        PointMark(
            x: .value("Time", h.day),
            y: .value("Close", h.close)
        )
        .symbolSize(22)
        .foregroundStyle(Color.rdlAmberCH)
        .annotation(position: annPos, alignment: annotationAlignment) {
            VStack(alignment: .leading, spacing: 2) {
                // X360: uygulama dilinde (TR «16.11.2026» · EN «11/16/2026»); hazır metin, ortamın yereli ezmez.
                Text(verbatim: SKGrafikEksenBicimi.notTarihi(SKEksenJS.yerel(AppLocale.paraDili)).format(h.day))
                    .font(.caption).bold()
                Text(formattedPrice(h.close, dil: AppLocale.paraDili))  // close
                    .font(.caption)
                Text(
                    // K6 (I-K6-9): sayı cihaz bölgesinden değil uygulama dilinden;
                    // "Volume:" sabit EN etiketi yerine mevcut dizgi anahtarı.
                    String(format: AppLocale.t("market.vol"),
                           SKSayi.sayi(h.volume, hane: 0...2, dil: AppLocale.paraDili))
                )  // volume
                .font(.caption2).opacity(0.85)
            }
            .padding(6)
            .background(
                RoundedRectangle(cornerRadius: 6).foregroundStyle(
                    Color.rdlSolukIkincil
                )
            )
        }
    }
}

// MARK: - Overlay & Gestures (ayrı bir View, generics sade)

private struct OverlayGestureView: View {
    let proxy: ChartProxy

    @Binding var isInspecting: Bool
    @Binding var hoveredIndex: Int?
    @Binding var annotationAlignment: Alignment
    @Binding var domainStart: Date
    @Binding var domainEnd: Date
    @Binding var isLiveFollowing: Bool
    @Binding var lastDragX: CGFloat
    let items: [Candle]
    let dataBounds: ClosedRange<Date>?
    let interval: String

    var onAnnotationPositionChange: ((AnnotationPosition) -> Void)?

    var body: some View {
        GeometryReader { geo in
            let plot: CGRect = geo[proxy.plotFrame!]

            // X365 (TF 2017 doğrulama 5cedb065 Y1): dokunma katmanı UIKit tanıyıcılarıyla (`SKGrafikDokunmaKatmani`).
            // Eski `.gesture(DragGesture(minimumDistance: 0))` her sürüklemeyi yutuyordu: Piyasa'da grafik kaydırma
            // penceresinin çoğu, sayfa grafikten kaymıyordu → Pozisyonlar / Emirler satırları kıvrımın altında erişilmezdi
            // (Pro'nun grafiği aynı bileşen). Davranış aynı: yatay sürükleme kaydırır, 0,4 sn basılı tutma (< 15 pt)
            // inceler, iki parmak yakınlaştırır; DİKEY sürükleme artık sayfayı kaydırır.
            SKGrafikDokunmaKatmani(
                kaydir: { tx in kaydir(cevirX: tx, plot: plot) },
                incele: { konum in incele(konum, plot: plot) },
                yakinlastir: { scale in
                    guard !isInspecting else { return }
                    zoomDomain(
                        scale: scale,
                        anchor: plot.midX,
                        proxy: proxy,
                        plot: plot,
                        dataBounds: dataBounds
                    )
                },
                bitti: { suruklemeBitti() },
                yakinlastirmaBitti: {
                    isLiveFollowing = nearRightEdge(
                        latest: items.last?.day,
                        end: domainEnd
                    )
                }
            )
        }
    }

    // MARK: - Dokunuş (X365: eski DragGesture gövdesinin iki dalı, aynen)

    /// === INSPECT MODE ===
    private func incele(_ konum: CGPoint, plot: CGRect) {
        if !isInspecting {
            isInspecting = true
        }

        guard plot.contains(konum) else {
            hoveredIndex = nil
            return
        }

        if let date: Date = proxy.value(atX: konum.x),
           let idx = nearestIndex(to: date, in: items)
        {
            hoveredIndex = idx
            let xPos = proxy.position(forX: items[idx].day) ?? konum.x
            annotationAlignment = (xPos > plot.midX) ? .trailing : .leading

            if let yPos = proxy.position(forY: items[idx].close) {
                let isTopHalf = yPos < plot.midY
                onAnnotationPositionChange?(isTopHalf ? .bottom : .top)
            }
        }
    }

    /// === PAN MODE (yatay kaydırma) === `cevirX` sürüklemenin başından bu yana x çevirisi.
    private func kaydir(cevirX: CGFloat, plot: CGRect) {
        guard !isInspecting else { return }
        let width: CGFloat = max(plot.width, 1)
        let windowSec: TimeInterval = domainEnd.timeIntervalSince(domainStart)
        let secPerPoint: TimeInterval = windowSec / Double(width)
        let dx: CGFloat = (cevirX - lastDragX)
        lastDragX = cevirX
        shiftDomain(
            bySeconds: -Double(dx) * secPerPoint,
            dataBounds: dataBounds
        )
    }

    private func suruklemeBitti() {
        // Bitiş hâli saf (`SKGrafikDokunmaHali.bitir`, nöbet x365 T): inceleme kapanır, seçim / son çeviri sıfırlanır.
        var hal = SKGrafikDokunmaHali(inceleniyor: isInspecting, secili: hoveredIndex, sonDx: lastDragX)
        hal.bitir()
        hoveredIndex = hal.secili
        lastDragX = hal.sonDx
        isInspecting = hal.inceleniyor
        isLiveFollowing = nearRightEdge(
            latest: items.last?.day,
            end: domainEnd
        )
    }

    // MARK: - Domain helpers (burada local kopyaları var)

    private func shiftDomain(
        bySeconds delta: TimeInterval,
        dataBounds: ClosedRange<Date>?
    ) {
        var start = domainStart.addingTimeInterval(delta)
        var end = domainEnd.addingTimeInterval(delta)

        if let b = dataBounds {
            if start < b.lowerBound {
                let diff = b.lowerBound.timeIntervalSince(start)
                start.addTimeInterval(diff)
                end.addTimeInterval(diff)
            }
            if end > b.upperBound {
                let diff = end.timeIntervalSince(b.upperBound)
                start.addTimeInterval(-diff)
                end.addTimeInterval(-diff)
            }
        }
        domainStart = start
        domainEnd = end
        isLiveFollowing = false
    }

    private func zoomDomain(
        scale: CGFloat,
        anchor: CGFloat,
        proxy: ChartProxy,
        plot: CGRect,
        dataBounds: ClosedRange<Date>?
    ) {
        let window = domainEnd.timeIntervalSince(domainStart)
        let maxWindow: TimeInterval = defaultWindowSeconds(for: interval)
        let minWindow = maxWindow / 4.0
        var newWindow = window / scale
        newWindow = max(minWindow, min(newWindow, maxWindow))

        if newWindow == window {
            return  // Değişiklik yoksa veya sınıra takıldıysa çık
        }

        let anchorDate: Date = (proxy.value(atX: anchor) as Date?) ?? domainEnd
        let half = newWindow / 2
        var start = anchorDate.addingTimeInterval(-half)
        var end = anchorDate.addingTimeInterval(+half)

        if let b = dataBounds {
            if start < b.lowerBound {
                let diff = b.lowerBound.timeIntervalSince(start)
                start.addTimeInterval(diff)
                end.addTimeInterval(diff)
            }
            if end > b.upperBound {
                let diff = end.timeIntervalSince(b.upperBound)
                start.addTimeInterval(-diff)
                end.addTimeInterval(-diff)
            }
        }
        domainStart = start
        domainEnd = end
    }

    private func nearRightEdge(latest: Date?, end: Date) -> Bool {
        guard let last = latest else { return true }
        return abs(end.timeIntervalSince(last)) < 0.9
    }
}

// MARK: - Utilities

private func nearestIndex(to date: Date, in series: [Candle]) -> Int? {
    guard !series.isEmpty else { return nil }
    var lo = 0
    var hi = series.count
    while lo < hi {
        let mid = (lo + hi) >> 1
        if series[mid].day < date { lo = mid + 1 } else { hi = mid }
    }
    if lo == 0 { return 0 }
    if lo == series.count { return series.count - 1 }
    let a = series[lo - 1]
    let b = series[lo]
    return abs(a.day.timeIntervalSince(date))
        <= abs(b.day.timeIntervalSince(date)) ? (lo - 1) : lo
}

private func defaultWindowSeconds(for interval: String) -> TimeInterval {
    switch interval {
    case "1s": return 10 * 60                   // 10 dakika
    case "1m": return 2 * 60 * 60               // 2 saat
    case "1h": return 7 * 24 * 60 * 60          // 7 gün
    case "1D": return 24 * 60 * 60              // 1 gün
    case "7D": return 7 * 24 * 60 * 60          // 7 gün
    case "1M": return 30 * 24 * 60 * 60         // 30 gün
    case "3M": return 90 * 24 * 60 * 60         // 90 gün
    case "1Y": return 365 * 24 * 60 * 60        // 1 yıl
    case "ALL": return 5 * 365 * 24 * 60 * 60   // 5 yıl
    default: return 24 * 60 * 60
    }
}

private func priceNumberFormat(min: Double, max: Double)
    -> FloatingPointFormatStyle<Double>
{
    .number.precision(.fractionLength(priceFractionDigits(min: min, max: max)))
        .grouping(.never)
}

private func priceFractionDigits(min: Double, max: Double) -> Int {
    if max < 0.0001 { return 8 }
    if max < 0.01 { return 6 }
    if max < 1 { return 4 }
    return 2
}

/// X360 (denetim tur 11 § 5) — biçimler uygulama dilinde ve saat 24 saatlik; aynı rolün öteki ekseni `TradingChart`ın
/// kalıbı (LWC `hour12: false` + `SKEksenJS.yerel`). Eskiden yerelsizdi: 12 saatlik cihaz bölgesinde 21:34 «09:34» (AM / PM
/// yok), ay adı cihaz bölgesine göre. Biçimin kendisi saf dosyada (`SKGrafikEksenBicimi`; nöbet swiftc altında koşar).
extension Date.FormatStyle {
    fileprivate static var HHmm24: Date.FormatStyle {
        SKGrafikEksenBicimi.saat(SKEksenJS.yerel(AppLocale.paraDili))
    }
    fileprivate static var ddMMM: Date.FormatStyle {
        SKGrafikEksenBicimi.gunAy(SKEksenJS.yerel(AppLocale.paraDili))
    }
    fileprivate static var MMMYYYY: Date.FormatStyle {
        SKGrafikEksenBicimi.ayYil(SKEksenJS.yerel(AppLocale.paraDili))
    }
    fileprivate static var HHmmss24: Date.FormatStyle {
        SKGrafikEksenBicimi.saatSaniye(SKEksenJS.yerel(AppLocale.paraDili))
    }
    fileprivate static var ddMMMHHmm: Date.FormatStyle {
        SKGrafikEksenBicimi.gunAySaat(SKEksenJS.yerel(AppLocale.paraDili))
    }
}

/// X357 (TF 2017 doğrulama 0be0d890 · Y4) — eksen sözü PENCEREDEN türer (`defaultWindowSeconds`, işaretler de o
/// pencereye dağılır: `fixedTicks`). Eskiden ayrı bir aralık listesiydi ve pencere listesiyle ayrışmıştı: 7GÜN (7 gün)
/// · 3AY (90 gün) · Tümü (5 yıl) `default` saate düşüyor, eksen «21:34 · 07:10 · 16:46» yazıyordu (tarih yok); 1AY
/// (30 gün) altı işarette aynı «Kas 2026»yı yineliyordu. Pencere ≤ 1 gün → saat · ≤ 90 gün → gün + ay · üstü → ay + yıl.
/// X401 (G-A2): X357'nin kuralı yalnız VARSAYILAN pencereyi kapsıyordu; çimdik pencereyi dörtte bire indirince söz aynı
/// kalıyor, işaretler sıklaşıyordu (aynı dakika iki işarette). Söz artık işaret ADIMINDAN türer (`SKGrafikEksenIsaretleri`):
/// adımdan kaba olamaz → iki işaret aynı sözü basamaz. Varsayılan pencerelerde X357'nin biçimleri aynen çıkar
/// (10 dk · 2 sa · 1 gün → saat · 7 gün · 30 gün → gün + ay · 1 yıl · 5 yıl → ay + yıl); 90 gün ay adımına düşer → ay + yıl.
private func eksenBicimi(_ c: SKGrafikEksenIsaretleri.Cozunurluk) -> Date.FormatStyle {
    switch c {
    case .saniye: return .HHmmss24
    case .dakika: return .HHmm24
    case .gunSaat: return .ddMMMHHmm
    case .gun: return .ddMMM
    case .ay: return .MMMYYYY
    }
}

extension MarketViewModel {
    fileprivate var candlesBounds: ClosedRange<Date>? {
        guard let f = candles.first?.day, let l = candles.last?.day, f <= l
        else { return nil }
        return f...l
    }
}

// MARK: - Preview

#Preview {
    PriceLineChart(symbol: "BTCUSDT", interval: "1D")
        .environmentObject(MarketViewModel())
        .preferredColorScheme(.dark)
}
