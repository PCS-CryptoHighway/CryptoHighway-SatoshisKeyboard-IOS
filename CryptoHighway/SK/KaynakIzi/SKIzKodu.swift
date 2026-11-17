//
//  SKIzKodu.swift
//  CryptoHighway · Satoshi's Keyboard · KAYNAK İZİ yüzeyi (DERSLER KARAR 13)
//
//  ═══ İKİ DOKUNUŞ (tasarım notu `icerik/kaynak-izi/TASARIM-NOTU.md` §2) ═════
//  0 → 1  kısa balon: kaydın `balon.kisa` cümlesi + "TAP AGAIN: SOURCE TRACE"
//  1 → 2  balon YERİNDE büyür: durum rozeti · kaynak · belge (uygulama içi
//         tarayıcı) · erişim tarihi · kayıtlı ölçüm · canlı yeniden ölçüm ·
//         gerçek karşılık · UYUŞMUYOR ise oyundaki ve gerçekteki iki sayı · kod
//  2 → 0  üçüncü dokunuş ya da balon dışına dokunuş kapatır.
//  Aynı anda TEK balon açıktır (`SKIzBalonu.ortak`).
//
//  ═══ SÖZ TUTULUR (DERSLER KARAR 16, 2026-09-25) ══════════════════════════
//  SM: yalnız arkasında durulabilecek söz yazılır, tek tutulmayan söz güveni
//  kırar (`/Users/Shared/Masters/strategic-marketing/Live-Captions&Screens/
//  Strategic Marketing/5 - Advanced Persuasion/Writing for Influence/Create
//  "Effects" In the Mind Of Your Reader/LIVE BEGINNER CALL #13 - ESTABLISH
//  TRUST AND AUTHORITY/00-ALTYAZI-en-BOLUMLU.txt`). "TAP AGAIN: SOURCE TRACE"
//  yalnız kayıt ELDEYKEN yazılır; kayıt yoksa (OFFLINE) dürüst satır: iz
//  bağlantı gelince açılır — ve ikinci dokunuş kaydı yeniden ister.
//  SM: değerli ama gizli kalan şey fark edilmez (`…/Live Call Recordings
//  /POWER UP CALLS/POWER UP CALL ARCHIVE/POWER UP #602 - Today we kill a
//  fear/02-ALTYAZI.md` 1980–2010 sn). 2. kademe, kodu taşıyan ⓘ sayfalarını
//  (HOW IT WORKS) dokunulur satır olarak verir: değerden ⓘ'ye, ⓘ'nin
//  SOURCE TRACE bölümüne oyuncunun kendi dokunuşuyla varılır. Sayfalar
//  pakettedir, ağ istemez ⇒ OFFLINE'da da açılır.
//
//  ═══ ROL (plan §0.3 rol kuralları) ═══════════════════════════════════════
//  Kod ETİKET rolüdür (400 · 10 · 0,22 em · büyük harf · soluk); yeni rol
//  doğmaz. Balon KART yüzeyidir (köşe 8 · iç boşluk 12 · çizgi), sheet değil:
//  ⓘ sheet'i "nasıl çalışır"ı anlatır, balon yalnız "bu sayı nereden".
//
//  ═══ NİYE KATMAN, NİYE `.overlay` DEĞİL ═══════════════════════════════════
//  Kod çoğu yerde kırpılan bir kartın içindedir (`cardStyle`, `clipShape`).
//  Kodun kendi `.overlay`i o kartın sınırında kesilirdi. Balon bu yüzden
//  SAHNENİN katmanında çizilir: SK kökünde `ZStack`in son kardeşi (ⓘ
//  sayfasının da üstü), bir sheet'in içinde o sheet'in kendi katmanı. Kod
//  yalnız kendi çerçevesini bildirir — ASENKRON (`onGeometryChange`), çünkü
//  senkron tercih okuması (`overlayPreferenceValue`) gerçek cihazda
//  AttributeGraph döngüsü doğurmuştu (`SKBilgiSayfasi` başlığı).
//
//  ═══ SAHNE YOKSA KOD YOK ═════════════════════════════════════════════════
//  Kod yalnız bir sahnenin içinde çizilir; sahneyi SK kökü kurar. Classic
//  (lite, Reader KARARI 2026-09-25) aynı CH ekranlarını paylaşır ama sahne
//  kurmaz ⇒ Classic'te kod görünmez, Classic'e yeni öğe girmez.
//

import SwiftUI
import SafariServices

// MARK: - Sahne

private struct SKIzSahnesiKey: EnvironmentKey {
    static let defaultValue: String? = nil
}

private struct SKIzSayfasiKey: EnvironmentKey {
    static let defaultValue: String? = nil
}

private struct SKIzKomsuPayiKey: EnvironmentKey {
    static let defaultValue: AralikKomsuPayi? = nil
}

extension EnvironmentValues {
    /// Kodun balonunu çizecek katmanın adı. `nil` = sahne yok ⇒ kod çizilmez.
    var skIzSahnesi: String? {
        get { self[SKIzSahnesiKey.self] }
        set { self[SKIzSahnesiKey.self] = newValue }
    }

    /// Kod bir ⓘ sayfasının SOURCE TRACE bölümündeyse o sayfanın kimliği:
    /// balon "HOW IT WORKS" satırında açık sayfanın kendisini yeniden önermez.
    var skIzSayfasi: String? {
        get { self[SKIzSayfasiKey.self] }
        set { self[SKIzSayfasiKey.self] = newValue }
    }

    /// X414 · K163 (b): altındaki iz kodlarının dokunma hücresinin taşabileceği komşu boşluğu. `nil` = simetrik
    /// `SKIzKodu.dikeyTasma` (bugünkü hâl).
    var skIzKomsuPayi: AralikKomsuPayi? {
        get { self[SKIzKomsuPayiKey.self] }
        set { self[SKIzKomsuPayiKey.self] = newValue }
    }
}

extension View {
    /// Bir sheet'in İÇİNDE kendi balon katmanını kurar — yalnız üstünde bir
    /// sahne varsa (yani SK kabuğunda açıldıysa). Classic'te dokunulmaz.
    func skIzAltSahnesi(_ ad: String) -> some View {
        modifier(SKIzAltSahnesi(ad: ad))
    }
}

private struct SKIzAltSahnesi: ViewModifier {
    let ad: String
    @Environment(\.skIzSahnesi) private var ust

    func body(content: Content) -> some View {
        if ust == nil {
            content
        } else {
            content
                .environment(\.skIzSahnesi, ad)
                .overlay { SKIzBalonKatmani(sahne: ad) }
        }
    }
}

// MARK: - Açık balon (tek)

@MainActor
final class SKIzBalonu: ObservableObject {

    static let ortak = SKIzBalonu()

    /// SK kökünün sahnesi. ⓘ sayfası YALNIZ bu sahnenin üstünde açılabilir
    /// (sayfa kökün `ZStack` kardeşidir); bir sheet'in alt sahnesinde sayfa
    /// sheet'in ARKASINDA kalırdı — orada "HOW IT WORKS" satırı çizilmez.
    static let kokSahnesi = "kok"

    struct Acik: Equatable {
        let kod: String
        /// Dokunulan kodun kimliği — aynı kod ekranda iki kez durabilir.
        let yer: UUID
        let sahne: String
        /// Kod bir ⓘ sayfasının içindeyse o sayfa (`skIzSayfasi`).
        let sayfa: String?
        var adim: Int
    }

    @Published private(set) var acik: Acik?
    /// Açık kodun çerçevesi (global). Ayrı yayıncıda: kaydırma sırasında
    /// değişir ve yalnız katman onu dinler — kodlar yeniden çizilmez.
    let cerceve = SKIzCercevesi()

    private init() {}

    #if DEBUG
    /// `-sk_iz_sure` ölçümü: dokunuşun anı; balon kartı ilk göründüğünde
    /// farkı basar (`SKIzBalonKarti`). Ürün yolunda yok, RELEASE'te derlenmez.
    var dokunusAni: CFAbsoluteTime = 0
    #endif

    /// Bir koda dokunuş. Aynı koda: 1 → 2 → kapalı. Başka koda: onun 1'i.
    func dokun(kod: String, yer: UUID, sahne: String, sayfa: String?, cerceve yeni: CGRect,
               tasma: (CGFloat, CGFloat) = (SKIzKodu.dikeyTasma, SKIzKodu.dikeyTasma)) {
        #if DEBUG
        dokunusAni = CFAbsoluteTimeGetCurrent()
        #endif
        cerceve.rect = yeni
        cerceve.tasma = tasma
        if var a = acik, a.yer == yer {
            if a.adim == 1 {
                a.adim = 2
                acik = a
                // OFFLINE satırının sözü: bağlantı geldiyse ikinci dokunuş
                // izi getirir. Kayıt zaten eldeyse bu çağrı hiçbir şey yapmaz.
                SKKaynakIziDeposu.ortak.yukle()
            } else {
                kapat()
            }
            return
        }
        if let eski = acik { SKKaynakIziDeposu.ortak.canliUnut(eski.kod) }
        acik = Acik(kod: kod, yer: yer, sahne: sahne, sayfa: sayfa, adim: 1)
        SKKaynakIziDeposu.ortak.yukle()
    }

    /// Açık kodun kendisine yeniden dokunuş (katmandan gelir).
    func yinele() {
        guard let a = acik else { return }
        dokun(kod: a.kod, yer: a.yer, sahne: a.sahne, sayfa: a.sayfa, cerceve: cerceve.rect, tasma: cerceve.tasma)
    }

    func kapat() {
        if let a = acik { SKKaynakIziDeposu.ortak.canliUnut(a.kod) }
        acik = nil
    }
}

@MainActor
final class SKIzCercevesi: ObservableObject {
    @Published var rect: CGRect = .zero
    /// X414: açık kodun dokunma hücresinin görünen çerçeveden üst / alt taşması (katman ikinci dokunuşu bununla tanır).
    var tasma: (CGFloat, CGFloat) = (SKIzKodu.dikeyTasma, SKIzKodu.dikeyTasma)
}

// MARK: - Kod

/// İz kodu. Etiket rolü, dokunma alanı ≥ 44 pt (görünen metin küçük kalır).
struct SKIzKodu: View {
    let kod: String

    init(_ kod: String) { self.kod = kod }

    /// X414 · K163 (b): kodun ÇEVRESİNDEKİ boş alan (çağıran ortamla yazar, `skIzKomsuPayi`). `nil` = bugünkü simetrik
    /// taşma (`dikeyTasma` üstte ve altta). Verilirse hücre (≥ 44) yalnız bu boşluğa taşar; yetmeyen pay yerleşimi alta
    /// büyütür (`SKDokunmaHucresi`). Beyan şeridi (`TradingDisclaimerFooter`) bunu verir: kod şeridin tepesindedir ve
    /// üstteki komşunun (Piyasa'nın Kapat tuşları) dokunuşunu çalıyordu (son tarama 2 ✗A).
    @Environment(\.skIzKomsuPayi) private var komsuPayi

    @Environment(\.skIzSahnesi) private var sahne
    @Environment(\.skIzSayfasi) private var sayfa
    @ObservedObject private var balon = SKIzBalonu.ortak
    @State private var yer = UUID()
    /// Son ölçülen çerçeve. Kutu, `@State` değer değil: kaydırma sırasında
    /// her karede yazılır ve kodu yeniden çizdirmemelidir.
    @State private var kutu = SKIzKutu()

    /// Görünen metin 10 pt; dokunma alanı dikeyde bu kadar taşar (toplam ≥ 44).
    static let dikeyTasma: CGFloat = 16

    private var acikMi: Bool { balon.acik?.yer == yer }

    /// Görünen kodun ölçülen boyu (yalnız `komsuPayi` verilince kullanılır; 0 = henüz yok → taşma yok).
    @State private var kodBoyu: CGFloat = 0

    /// Hücrenin görünen kodun üstüne / altına taşması + yerleşimde kalan alt büyüme.
    private var tasma: SKDokunmaHucresi.Tasma {
        guard let komsuPayi else { return SKDokunmaHucresi.Tasma(ust: Self.dikeyTasma, alt: Self.dikeyTasma, buyume: 0) }
        return SKDokunmaHucresi.tasma(cizilen: kodBoyu, ustPay: komsuPayi.ust, altPay: komsuPayi.alt)
    }

    var body: some View {
        if let sahne {
            Button {
                hapticFeedback(style: .light)
                balon.dokun(kod: kod, yer: yer, sahne: sahne, sayfa: sayfa, cerceve: kutu.rect,
                            tasma: (tasma.ust, tasma.alt))
            } label: {
                // Etiket rolü, soluk — açıkken de (rol kuralı: aynı rol aynı
                // görünüm). Hangi kodun açık olduğunu balonun oku söyler.
                // Kod KESİLMEZ: sözleşmeden geçer ve kendi boyunu korur.
                Text(verbatim: kod)
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                    .fixedSize()
                    .frame(minWidth: normalize(44))
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { yeni in
                        if komsuPayi != nil, abs(yeni - kodBoyu) > 0.5 { kodBoyu = yeni }
                    }
                    // Dokunma alanı: görünür yüksekliği büyütmeden 44 pt'ye
                    // çıkar (taslağın `padding:14px … margin:-14px`i). X414:
                    // komşu payı verildiyse yalnız o boşluğa (K163 b).
                    .padding(.top, tasma.ust)
                    .padding(.bottom, tasma.alt + tasma.buyume)
                    .contentShape(Rectangle())
                    .padding(.top, -tasma.ust)
                    .padding(.bottom, -tasma.alt)
            }
            .buttonStyle(.plain)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { yeni in
                kutu.rect = yeni
                kutu.tasma = (tasma.ust, tasma.alt)
                if acikMi {
                    balon.cerceve.rect = yeni
                    balon.cerceve.tasma = (tasma.ust, tasma.alt)
                }
            }
            .onChange(of: kodBoyu) { kutu.tasma = (tasma.ust, tasma.alt) }
            .onDisappear { if acikMi { balon.kapat() } }
            .onAppear { Self.kareArgumaniyla(kod: kod, yer: yer, sahne: sahne, sayfa: sayfa, kutu: kutu) }
            .accessibilityLabel(String(format: AppLocale.t("sk.iz.a11y.kod", value: "Source trace %@"),
                                       kod.map(String.init).joined(separator: " ")))
            .accessibilityHint(AppLocale.t(balon.acik?.yer == yer && balon.acik?.adim == 1
                                           ? "sk.iz.a11y.ikinci" : "sk.iz.a11y.birinci",
                                           value: balon.acik?.yer == yer && balon.acik?.adim == 1
                                           ? "Shows where this comes from"
                                           : "Explains this value"))
        }
    }

    /// 🔴 KARE ARGÜMANI — `-sk_iz <KOD>:<1|2>`, DEBUG-ONLY (emsal `-sk_bilgi`,
    /// `-sk_tekrar_probe`). Simülatörde dokunuş izni yokken balonun 1. ve 2.
    /// kademesinin karesini ölçülebilir kılar.
    ///
    /// ⚠ AYRI BİR ÇİZİM YOLU YOK: argüman, dokunuşun çağırdığı
    ///   `SKIzBalonu.dokun`u AYNI kodla, aynı yer kimliği ve ölçülmüş
    ///   çerçeveyle 1 ya da 2 kez çağırır — oyuncunun dokunuşunun koştuğu
    ///   durum makinesinin ta kendisi. Kaydı da o çağrı yükler.
    /// ⚠ Süreç başına BİR KEZ, ekranda GÖRÜNEN ilk eşleşen kodda (aynı kod
    ///   Pro'da iki yerde durur: fiyat kartı ve sayfa sonundaki dip not). Bilinmeyen kod ya
    ///   da adım sessizce yutulur; uydurma balon doğmaz.
    /// ⚠ Gecikme: kod ekrana gelip çerçevesi ölçülsün diye (1,5 sn, `-sk_yol`
    ///   emsalinin ölçülmüş bekleyişi). RELEASE'te bu kod DERLENMEZ.
    private static var kareArgumaniKullanildi = false

    private static func kareArgumaniyla(kod: String, yer: UUID, sahne: String, sayfa: String?,
                                        kutu: SKIzKutu) {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        guard !kareArgumaniKullanildi,
              let ix = a.firstIndex(of: "-sk_iz"), ix + 1 < a.count else { return }
        let parca = a[ix + 1].split(separator: ":").map(String.init)
        guard parca.count == 2, parca[0] == kod,
              let adim = Int(parca[1]), (1...2).contains(adim) else { return }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            // Ekranın DIŞINDA doğan (tembel olmayan yığında aşağıda kalan)
            // aynı kod argümanı yutmasın: yalnız görünür çerçeve alır.
            guard !kareArgumaniKullanildi,
                  UIScreen.main.bounds.contains(CGPoint(x: kutu.rect.midX, y: kutu.rect.midY))
            else { return }
            kareArgumaniKullanildi = true
            for _ in 0..<adim {
                SKIzBalonu.ortak.dokun(kod: kod, yer: yer, sahne: sahne, sayfa: sayfa, cerceve: kutu.rect,
                                       tasma: kutu.tasma)
            }
        }
        #endif
    }

    /// Katmanın "koda mı dokunuldu" sorusunun alanı: görünen çerçeve +
    /// dikey taşma (koddaki dokunma alanının aynısı; X414: kodun kendi
    /// üst / alt taşması, varsayılan simetrik `dikeyTasma`).
    static func dokunmaAlani(_ r: CGRect, ust: CGFloat = dikeyTasma, alt: CGFloat = dikeyTasma) -> CGRect {
        CGRect(x: r.minX, y: r.minY - ust, width: r.width, height: r.height + ust + alt)
    }
}

final class SKIzKutu {
    var rect: CGRect = .zero
    /// X414: kodun son çiziminin üst / alt taşması (kare argümanı yolu dokunuşla aynı alanı yazsın).
    var tasma: (CGFloat, CGFloat) = (SKIzKodu.dikeyTasma, SKIzKodu.dikeyTasma)
}

// MARK: - Katman

/// Sahnenin balon katmanı. Balon açık değilse hiçbir dokunuşu tutmaz.
struct SKIzBalonKatmani: View {
    let sahne: String

    @ObservedObject private var balon = SKIzBalonu.ortak
    @ObservedObject private var cerceve = SKIzBalonu.ortak.cerceve
    @State private var balonBoyu: CGFloat = 0

    private static let kenar: CGFloat = 12
    private static let aralik: CGFloat = 6

    var body: some View {
        let benim = balon.acik.flatMap { $0.sahne == sahne ? $0 : nil }
        GeometryReader { g in
            if let acik = benim {
                let kok = g.frame(in: .global)
                let hedef = cerceve.rect.offsetBy(dx: -kok.minX, dy: -kok.minY)
                let (y, ustte) = konum(hedef, alan: g.size)
                ZStack(alignment: .topLeading) {
                    // Balon dışı: kapatır. Koda denk gelen dokunuş ise kodun
                    // kendi dokunuşudur (1 → 2 → kapalı) — katman kodun üstünde
                    // durduğu için o dokunuşu burada tanır.
                    // his:[YOK] — kapanış sessizdir (ⓘ sayfasının arka planı gibi).
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture(coordinateSpace: .global) { p in
                            if SKIzKodu.dokunmaAlani(cerceve.rect, ust: cerceve.tasma.0, alt: cerceve.tasma.1).contains(p) {
                                hapticFeedback(style: .light)
                                balon.yinele()
                            } else {
                                balon.kapat()
                            }
                        }
                        .accessibilityHidden(true)

                    SKIzBalonKarti(acik: acik,
                                   okX: hedef.midX - Self.kenar,
                                   okUstte: !ustte)
                        .frame(width: max(0, g.size.width - Self.kenar * 2))
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { yeni in
                            if abs(yeni - balonBoyu) > 0.5 { balonBoyu = yeni }
                        }
                        .offset(x: Self.kenar, y: y)
                        .transition(.opacity)
                }
            }
        }
        .allowsHitTesting(benim != nil)
        .animation(RDLMotion.honest(RDLMotion.panel), value: benim?.adim)
        .onDisappear { if balon.acik?.sahne == sahne { balon.kapat() } }
    }

    /// Balonun dikey yeri: kodun altı; sığmıyorsa üstü; ikisi de sığmıyorsa
    /// alana sıkıştırılır. `ustte` = balon kodun üstünde.
    private func konum(_ hedef: CGRect, alan: CGSize) -> (CGFloat, Bool) {
        let boy = balonBoyu
        let alt = hedef.maxY + Self.aralik
        if alt + boy <= alan.height - Self.kenar { return (alt, false) }
        let ust = hedef.minY - Self.aralik - boy
        if ust >= Self.kenar { return (ust, true) }
        return (max(Self.kenar, min(alt, alan.height - boy - Self.kenar)), false)
    }
}

// MARK: - Balon

private struct SKIzBalonKarti: View {
    let acik: SKIzBalonu.Acik
    let okX: CGFloat
    let okUstte: Bool

    @ObservedObject private var depo = SKKaynakIziDeposu.ortak
    @ObservedObject private var balon = SKIzBalonu.ortak
    @Environment(\.skBilgiAc) private var bilgiAc

    private var kayit: SKKaynakIziKaydi? { depo.kayit(acik.kod) }

    /// Bu kodu SOURCE TRACE bölümünde taşıyan ⓘ sayfaları — açık sayfanın
    /// kendisi hariç. Yalnız kök sahnesinde (sayfa orada açılır).
    private var nasilSayfalari: [String] {
        guard acik.sahne == SKIzBalonu.kokSahnesi else { return [] }
        return SKKaynakIziSayfalari.sayfalar(kod: acik.kod)
            .filter { $0 != acik.sayfa && SKBilgiKatalog.sayfa($0) != nil }
    }

    var body: some View {
        // Kaydırma YOK, bilerek: balon en çok ~12 satırdır ve ekranın
        // yarısını geçmez; iç içe dikey kap (`gomulu_kaydirma_guard` G2)
        // bir sheet'in kaydırmasıyla jest çatışması doğururdu.
        icerik
            .padding(RDLOlcu.kartIcBosluk)
            .frame(maxWidth: .infinity, alignment: .leading)
            // Balon içeriğin ÜSTÜNDE yüzer: altı opak olmalı. Zemin ⓘ
            // panelinin zemini (`rdlZemin`), kabuk KANONİK kart kabuğu —
            // yeni bir kart malzemesi (lehçe) doğmaz (`kap_zemini_guard`).
            .background(Color.rdlZemin, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
            .cardStyle(cornerRadius: RDLOlcu.kartKosesi)
            .overlay(alignment: okUstte ? .topLeading : .bottomLeading) { ok }
        .accessibilityElement(children: .contain)
        .accessibilityAction(.escape) { balon.kapat() }
        .task(id: "\(acik.kod)|\(acik.adim)|\(depo.durum == .hazir)") { canliyiBaslat() }
        .onAppear { sureProbu("kart") }
        .onChange(of: depo.durum) { _, yeni in if yeni == .hazir { sureProbu("kayit") } }
    }

    /// DEBUG-ONLY ölçüm satırı (`-sk_iz_sure`): dokunuştan (a) kartın ilk
    /// görünüşüne, (b) kaydın gelişine geçen ms. Reader TF 2005 kusur 4
    /// ("kaynak izi yavaş") bununla ölçülür; RELEASE'te derlenmez.
    private func sureProbu(_ asama: String) {
        #if DEBUG
        guard ProcessInfo.processInfo.arguments.contains("-sk_iz_sure"), balon.dokunusAni > 0 else { return }
        let ms = (CFAbsoluteTimeGetCurrent() - balon.dokunusAni) * 1000
        print(String(format: "[skIzSure] kod=%@ adim=%d %@=%.0f ms durum=%@", acik.kod, acik.adim, asama, ms, "\(depo.durum)"))
        #endif
    }

    /// Kodu gösteren küçük ok — balonun hangi koda ait olduğunu söyler.
    private var ok: some View {
        Rectangle()
            .fill(Color.rdlZemin)
            .frame(width: normalize(10), height: normalize(10))
            .overlay(Rectangle().stroke(Color.rdlCizgi, lineWidth: 1))
            .rotationEffect(.degrees(45))
            .offset(x: max(RDLOlcu.kartKosesi, okX - normalize(5)),
                    y: okUstte ? -normalize(5) : normalize(5))
            .accessibilityHidden(true)
    }

    private func canliyiBaslat() {
        guard acik.adim == 2, let k = kayit, k.canli, depo.canli[k.kod] == nil else { return }
        depo.canliOlc(k.kod)
    }

    // ── İçerik ──────────────────────────────────────────────────────────

    @ViewBuilder
    private var icerik: some View {
        VStack(alignment: .leading, spacing: normalize(8)) {
            switch depo.durum {
            case .bos, .yukleniyor:
                durumCumlesi(AppLocale.t("sk.iz.baglaniyor", value: "CONNECTING…"), renk: .rdlSoluk)
            case .offline:
                // Dürüst satır: iz ELDE DEĞİL; bağlantı gelince açılır
                // (ikinci dokunuş kaydı yeniden ister — `SKIzBalonu.dokun`).
                durumCumlesi(AppLocale.t("sk.iz.offlineIpucu",
                                         value: "OFFLINE · SOURCE TRACE WHEN CONNECTED"),
                             renk: .rdlAmber)
            case .kapali:
                durumCumlesi(SKM3KokDurumu.kapali.metin, renk: .rdlSoluk)
            case .hazir:
                if let k = kayit {
                    // `verbatim:` — kayıttan gelen iki dilli metin; `.strings`
                    // kanalından geçmez, dili `SKIzIkiDil.yerel` seçer.
                    Text(verbatim: k.balon.kisa.yerel)
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlMetin)
                        .fixedSize(horizontal: false, vertical: true)
                    if acik.adim == 2 { ayrinti(k) }
                } else {
                    durumCumlesi(AppLocale.t("sk.iz.kayittaYok", value: "NOT IN THE REGISTER"),
                                 renk: .rdlZarar)
                }
            }
            if acik.adim == 1 {
                // Söz yalnız tutulabilirken: kayıt elde VE kod kayıtta.
                if depo.durum == .hazir, kayit != nil {
                    Text(AppLocale.t("sk.iz.ipucu", value: "TAP AGAIN: SOURCE TRACE"))
                        .rdlYazi(.etiket)
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                }
            } else {
                // Değerden ⓘ'ye: sayfalar pakettedir, kayıt durumundan
                // bağımsız (OFFLINE'da da açılır).
                // Etiket üstte, başlıklar altında AKAR (kodların ⓘ'deki akışı
                // gibi): her başlık ≥ 44 pt dokunma alanı taşır, alt alta
                // dizilseydi dört sayfa balonu 176 pt uzatırdı (karede ölçüldü).
                let sayfalar = nasilSayfalari
                if !sayfalar.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(AppLocale.t("sk.bilgi.nasil", value: "HOW IT WORKS"))
                            .rdlYazi(.etiket)
                            .foregroundStyle(Color.rdlSoluk)
                            .skTekSatir()
                        SKAkisDuzeni(aralik: normalizeWidth(16), satirAraligi: 0) {
                            ForEach(sayfalar, id: \.self) { bilgiDugmesi($0) }
                        }
                    }
                }
                satir(AppLocale.t("sk.iz.etiket.kod", value: "TRACE CODE")) {
                    Text(verbatim: acik.kod)
                        .rdlYazi(.etiket)
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                        .fixedSize()
                        .textSelection(.enabled)
                }
            }
        }
    }

    private func durumCumlesi(_ metin: String, renk: Color) -> some View {
        SKRozet(metin: metin, renk: renk, bicim: .ciplak)
    }

    @ViewBuilder
    private func ayrinti(_ k: SKKaynakIziKaydi) -> some View {
        satir(AppLocale.t("sk.iz.etiket.durum", value: "STATUS")) { rozet(k) }

        if k.durumTuru == .uyusmuyor, k.balon.oyunda != nil || k.balon.gercekte != nil {
            // Orkestra kararı 1: UYUŞMUYOR iki sayıyı da gösterir — saklanmaz.
            Text(verbatim: [k.balon.oyunda?.yerel, k.balon.gercekte?.yerel]
                    .compactMap { $0 }.joined(separator: " · "))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlZarar)
                .fixedSize(horizontal: false, vertical: true)
        }

        satir(AppLocale.t("sk.iz.etiket.kaynak", value: "SOURCE")) {
            deger(k.balon.kaynak.yerel)
        }

        if let b = k.belge {
            satir(AppLocale.t("sk.iz.etiket.belge", value: "DOCUMENT")) { belgeDugmesi(b.url) }
            if let t = b.erisim_tarihi {
                satir(AppLocale.t("sk.iz.etiket.erisim", value: "ACCESSED")) { deger(t) }
            }
        }

        if let o = k.olcum {
            satir(AppLocale.t("sk.iz.etiket.olcum", value: "MEASURED")) {
                deger("\(o.saat_utc) UTC · \(o.sonuc.yerel)")
            }
        }

        if k.canli {
            satir(AppLocale.t("sk.iz.etiket.canli", value: "LIVE")) { canliDegeri(k) }
        }

        if let g = k.gercek_karsilik {
            satir(AppLocale.t("sk.iz.etiket.gercekte", value: "REAL WORLD")) {
                VStack(alignment: .trailing, spacing: normalize(2)) {
                    deger(g.metin.yerel)
                    if let u = g.url { belgeDugmesi(u) }
                    if let t = g.erisim_tarihi { deger(t, renk: .rdlSoluk) }
                }
            }
        }
    }

    @ViewBuilder
    private func canliDegeri(_ k: SKKaynakIziKaydi) -> some View {
        switch depo.canli[k.kod] {
        case .none, .some(.olculuyor):
            deger(AppLocale.t("sk.iz.baglaniyor", value: "CONNECTING…"), renk: .rdlSoluk)
        case .some(.sonuc(let y)):
            VStack(alignment: .trailing, spacing: normalize(2)) {
                deger(y.sonuc.yerel, renk: .rdlVeri)
                deger("\(y.saat_utc) UTC · " + (y.kayitla_ayni
                      ? AppLocale.t("sk.iz.kayitlaAyni", value: "same as the record")
                      : AppLocale.t("sk.iz.kayittanFarkli", value: "differs from the record")),
                      renk: .rdlSoluk)
            }
        case .some(.offline), .some(.kapali):
            VStack(alignment: .trailing, spacing: normalize(2)) {
                if case .some(.kapali) = depo.canli[k.kod] {
                    deger(SKM3KokDurumu.kapali.metin, renk: .rdlSoluk)
                } else {
                    deger(AppLocale.t("sk.iz.offline", value: "OFFLINE"), renk: .rdlAmber)
                }
                if let o = k.olcum {
                    deger(String(format: AppLocale.t("sk.iz.sonOlcum", value: "last measured %@ UTC"),
                                 o.saat_utc) + " · \(o.sonuc.yerel)", renk: .rdlSoluk)
                }
            }
        }
    }

    // ── Parçalar ────────────────────────────────────────────────────────

    /// Etiket solda (tek satır), değer sağda (sarılır — balon bir açıklama
    /// kartıdır, taslağın `dd{white-space:normal}`ı).
    private func satir<D: View>(_ etiket: String, @ViewBuilder _ icerik: () -> D) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
            Text(etiket)
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
                .fixedSize()
            Spacer(minLength: normalizeWidth(8))
            icerik()
        }
    }

    private func deger(_ metin: String, renk: Color = .rdlMetin) -> some View {
        Text(metin)
            .rdlYazi(.satirMetni)
            .foregroundStyle(renk)
            .multilineTextAlignment(.trailing)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func rozet(_ k: SKKaynakIziKaydi) -> some View {
        let (anahtar, varsayilan, renk) = Self.rozetBilgisi(k.durumTuru)
        // Rozet rolünün tek geometrisi (M1-E, #10).
        return SKRozet(metin: k.durumTuru == nil ? k.durum : AppLocale.t(anahtar, value: varsayilan),
                       renk: renk, bicim: .cerceve)
    }

    static func rozetBilgisi(_ d: SKIzDurumu?) -> (String, String, Color) {
        switch d {
        case .dogrulandi: return ("sk.iz.durum.dogrulandi", "VERIFIED", .rdlVeri)
        case .readerKarari: return ("sk.iz.durum.kural", "GAME RULE", .rdlKazanc)
        case .uyusmuyor: return ("sk.iz.durum.uyusmuyor", "MISMATCH", .rdlZarar)
        case .dogrulanamadi, .none: return ("sk.iz.durum.dogrulanamadi", "UNVERIFIED", .rdlAmber)
        }
    }

    /// ⓘ sayfasının başlığı; dokununca balon kapanır, sayfa açılır (SOURCE
    /// TRACE bölümü sayfanın sonunda). Belge bağıyla aynı rol: satır metni,
    /// vurgu rengi, ≥ 44 pt.
    private func bilgiDugmesi(_ kimlik: String) -> some View {
        Button {
            hapticFeedback(style: .light)
            balon.kapat()
            bilgiAc(SKBilgiIstegi(kimlik: kimlik, canli: []))
        } label: {
            Text(verbatim: "ⓘ " + (SKBilgiKatalog.sayfa(kimlik)?.baslik ?? kimlik))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlVurgu)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: normalize(44))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(AppLocale.t("sk.iz.a11y.bilgi", value: "Opens the explanation page"))
    }

    /// Belge adresi: alan adı + yol. Dokununca UYGULAMA İÇİ tarayıcı
    /// (orkestra kararı 3, SFSafariViewController). Yalnız https açılır.
    @ViewBuilder
    private func belgeDugmesi(_ ham: String) -> some View {
        if let url = URL(string: ham), url.scheme == "https", let host = url.host {
            Button {
                hapticFeedback(style: .light)
                SKIzBelgeAcici.ac(url)
            } label: {
                Text(verbatim: host + url.path)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlVurgu)
                    .multilineTextAlignment(.trailing)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: normalize(44))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(AppLocale.t("sk.iz.a11y.belge", value: "Opens the document in the app"))
        } else {
            deger(ham, renk: .rdlSoluk)
        }
    }
}

// MARK: - Uygulama içi tarayıcı

/// SFSafariViewController'ı en üstteki denetleyiciden sunar. `.sheet`
/// değil: kökün gövdesine reaktif modifier eklemez (`root_purity_guard`).
enum SKIzBelgeAcici {
    @MainActor
    static func ac(_ url: URL) {
        guard url.scheme == "https",
              let pencere = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first(where: { $0.activationState == .foregroundActive })?
                .keyWindow,
              var ust = pencere.rootViewController
        else { return }
        while let sunulan = ust.presentedViewController { ust = sunulan }
        ust.present(SFSafariViewController(url: url), animated: true)
    }
}

// MARK: - ⓘ sayfasının "SOURCE TRACE" bölümü

extension SKKaynakIziSayfalari {
    /// Ters yön: bu kodu SOURCE TRACE bölümünde taşıyan sayfalar, sıralı.
    /// (Üretilmiş tablo elle düzenlenmez; ters arama burada yaşar.)
    static func sayfalar(kod: String) -> [String] {
        tablo.filter { $0.value.contains(kod) }.map(\.key).sorted()
    }
}

/// Kodları satır satır dizer, sığmayanı alt satıra indirir. Kod KESİLMEZ.
struct SKIzAkisi: View {
    let kodlar: [String]

    var body: some View {
        SKAkisDuzeni(aralik: normalizeWidth(12), satirAraligi: normalize(4)) {
            ForEach(kodlar, id: \.self) { SKIzKodu($0) }
        }
    }
}

/// Akış düzeni: öğe sığmıyorsa alt satıra iner. Öğeye satır genişliği
/// ÖNERİLİR — kod (`fixedSize`) kendi boyunu korur, uzun bir sayfa başlığı
/// taşmak yerine sarılır. Paylaşılır: SK ajan çip satırı (`SKAkisSatiri`)
/// da bunu kullanır (M0 `flex-wrap`; 2026-10-08 HELP kesiği).
struct SKAkisDuzeni: Layout {
    let aralik: CGFloat
    let satirAraligi: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let genislik = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, satirBoyu: CGFloat = 0, enGenis: CGFloat = 0
        let oneri = ProposedViewSize(width: genislik.isFinite ? genislik : nil, height: nil)
        for s in subviews {
            let b = s.sizeThatFits(oneri)
            if x > 0, x + b.width > genislik {
                y += satirBoyu + satirAraligi
                x = 0
                satirBoyu = 0
            }
            x += b.width + aralik
            satirBoyu = max(satirBoyu, b.height)
            enGenis = max(enGenis, x - aralik)
        }
        return CGSize(width: proposal.width ?? enGenis, height: y + satirBoyu)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, satirBoyu: CGFloat = 0
        let oneri = ProposedViewSize(width: bounds.width, height: nil)
        for s in subviews {
            let b = s.sizeThatFits(oneri)
            if x > bounds.minX, x + b.width > bounds.maxX {
                y += satirBoyu + satirAraligi
                x = bounds.minX
                satirBoyu = 0
            }
            s.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(b))
            x += b.width + aralik
            satirBoyu = max(satirBoyu, b.height)
        }
    }
}
