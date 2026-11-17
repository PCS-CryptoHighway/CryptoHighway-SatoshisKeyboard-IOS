//
//  SKKabuk.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu (M1-B2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Üst çubuk + ray satırını bir dünyanın KÖK EKRANINA takan modifier.
//
//  ═══ NEDEN `safeAreaInset`, NEDEN KÖKÜN ÜSTÜNDE DEĞİL ═════════════════════
//  İki aday vardı (tasarım notu §3.3):
//   (A) çubuk TabView'ın DIŞINDA, tek örnek. Tek abonelik, ama her sekmenin
//       kendi `NavigationStack`i olduğu için çubuk İTİLEN ekranların da
//       üstünde kalırdı.
//   (B) çubuk dünyanın KÖK ekranına takılır. Beş örnek, ama native TabView
//       hiç bozulmaz (kaydırma davranışı aşağıda: CAM + KAYAN CHROME) ve derinlik
//       ekranı kendi başlığını taşır — bugünkü CH'nin davranışı (`HeaderView`
//       `ActivityView`in içindedir, kökün üstünde değil).
//  (B) seçildi.
//
//  ⚠ BİLİNEN FARK (M0 taslağıyla): taslak tek sayfalık bir uygulamadır ve
//    orada ray HER ZAMAN görünür. Burada ray dünyanın KÖKÜNDE durur; bir çip
//    bir CH ekranını ittiğinde o ekran kendi başlığıyla gelir ve ray görünmez.
//    Bu, 64 CH ekranı kendi başlıklarını taşıdığı sürece DOĞRU olan davranış;
//    ekranlar M1-E'de SK grameri̇ne göçünce yeniden bakılacak. Fark burada
//    YAZILI, çünkü karne karesinde görünecek.
//
//  ═══ CAM CHROME — İÇERİKLE KAYAR (hüküm 37 · Reader 2026-09-25 düzeltmesi) ═══
//  Plan §0.3 "Üst chrome": üst çubuk + ray CAMDIR (`.ultraThinMaterial` +
//  `rdlCam` = M0 `.chrome`: zemin %62 + bulanıklık). Davranış Reader'ın
//  Instagram ekran kaydından ölçüldü (2026-09-25, 12 sn, 0,1 sn adımla):
//   · üst çubuk sabit bir chrome DEĞİL, içeriğin başıdır: kaydırınca içerikle
//     birlikte yukarı kayar, tepeye dönünce içerikle birlikte geri gelir;
//     solma, gizlenme animasyonu, "yukarı kaydırınca geri gelme" YOK
//     (ilk hâl M0 `.chrome.hide` gibi gizliyordu — Reader: "bir şey yok
//     olmuyor", düzeltildi);
//   · durum çubuğu şeridi (saat) SABİTTİR ve içerik onun altından geçer;
//     cam DEĞİL, yarı saydam gradyan (`SKSaatSeridi` — Reader TF 2005 kusur 2).
//  Neden `safeAreaInset` + kayma, içeriğin içine koymak değil: dünya kökleri
//  paylaşılan CH ekranları (`CryptoView`, `Signal`, `LFAPlayView`); onların
//  `ScrollView`ine girmek Classic'in dosyasına girmektir. Çubuk ofseti
//  içerikle 1:1 izler (kendi boyuna kadar), yani gözle içeriğin başı olmakla
//  aynı şeydir; M1-E ekranları göçürünce gerçekten içeriğe taşınır.
//  Build 214 dersi: kaydırma ofseti KÖKE girmez. Okuma `onScrollGeometryChange`
//  (iOS 18); ham ofset `NavigatorKuculmesi`ye yazılır (yayınsız; alt kapsülün
//  oranı yalnız eşik geçilince yayınlanır), üst çubuğun kayması o DÜNYANIN
//  `SKUstKayma.icin(dunya)` örneğine — onu YALNIZ o dünyanın `SKUstKaymaEfekti`
//  yaprağı gözler ve yayın çubuğun boyuna kadar (0…`SKUstKayma.tavan`) sürer,
//  ötesinde değer sabit kalır, yayın durur. Beş dünya beş değer (A1).
//  iOS 17.6'da okuma yok ⇒ çubuk sabit, cam yine cam (KAYIP YOK).
//

import SwiftUI

extension NavigatorKuculmesi {
    /// SK kabuğunun TEK küçülme durumu — alt kapsül okur (`SKAltNavigator`).
    static let skKabuk = NavigatorKuculmesi()
}

/// Üst çubuğun içerikle kayması — DÜNYA BAŞINA bir örnek.
///
/// 🔴 BEŞ ÇUBUK, BEŞ DEĞER (sk-gezinme, 2026-09-26 · Reader TF 2006 kusur 1,
///   `DENETIM-GEZINME-2026-09-26.md` A1): ilk hâl TEK bir `skKabuk` örneğiydi
///   ve beş dünyanın çubuğu aynı sayıyı okuyordu. Pro'da derin kaydırıp
///   Signal'e geçince Signal'in içeriği tepedeyken çubuğu Pro'nun ofsetiyle
///   ekran dışında kalıyor, yerinde 48 pt'lik boş koyu bant duruyordu
///   (`karne/gezinme/once-3-signal-ikinci-gecis.png`). Kaydırması olmayan
///   köklerde (bekleyen dünya, Dōjō) değer HİÇ düzelmiyordu. Şimdi her dünya
///   kendi ofsetini taşır: okuyucu ve efekt `dunya`sını bilir, görünmeyen
///   dört çubuk ötekinin kaydırma yayınını almaz.
@MainActor
final class SKUstKayma: ObservableObject {
    /// Dünya başına örnek — kabuk boyunca yaşar (beş küçük nesne).
    private static var dunyalar: [SKDunya: SKUstKayma] = [:]
    static func icin(_ dunya: SKDunya) -> SKUstKayma {
        if let k = dunyalar[dunya] { return k }
        let k = SKUstKayma()
        dunyalar[dunya] = k
        return k
    }
    /// Çubuğun kayabileceği en çok — çubuktan uzun her şey "tam gitti"dir;
    /// ötesi yayınlanmaz (üst çubuk + ray bugün ≈ 90 pt).
    static let tavan: CGFloat = 240
    /// "Tepede" sayılan pay — `NavigatorKuculmesi`nin tepe kuralıyla aynı
    /// (24 pt): bu kadar kayma çubuğu gizlemez, Pro'nun ikinci kademesi
    /// (coin döngüsü) bu payın içinde "tepedeyiz" der.
    static let tepePayi: CGFloat = 24
    @Published private(set) var ofset: CGFloat = 0
    var tepede: Bool { ofset <= Self.tepePayi }
    func yaz(_ ham: CGFloat) {
        let yeni = min(max(0, ham), Self.tavan)
        if yeni != ofset { ofset = yeni }
    }
}

struct SKKabuk: ViewModifier {
    let dunya: SKDunya
    let etkinCip: String?
    /// Çubuk + ray İÇERİĞİN İLK ÇOCUĞU olarak ekranın kendisince çizilir
    /// (M1-E · E-2, gezinme #9 kalıcı çözüm): Pro'nun yapışkan sekme şeridi
    /// `safeAreaInset` payının altına değil, çubuk gidince saatin altına
    /// yapışır. Kök `SKCamCubuk`u içerikte çizer (`skCubukIcerikte`), kabuk
    /// yalnız saat şeridini bindirir. Ötekilerde çubuk yine inset'tir.
    var cubukIcerikte = false

    func body(content: Content) -> some View {
        content
            .environment(\.skCubukIcerikte, cubukIcerikte)
            .environment(\.skEtkinCip, etkinCip)
            .modifier(SKKaydirmaOkuyucu(dunya: dunya))
            .modifier(SKUstCamYuvasi(dunya: dunya, etkinCip: etkinCip, icerikte: cubukIcerikte))
            // X258: kapsülün payı içeriğe BURADAN verilir (`SKAltPay` başlığı).
            .modifier(SKAltPay())
            // Alt kapsül BURADA DEĞİL (M1-E · E-2, gezinme "push/pop tek
            // kapsül"): kök ve itilen ekran birer kapsül taşıyınca geçiş
            // karesinde iki canlı cam vardı. Kapsül artık dünyanın
            // `NavigationStack`ine takılı (`SKDunyaSekmesi`), yığındaki her
            // ekran aynı inset'i alır — tek örnek, tek bulanıklık.
            // Sistem gezinme çubuğu SK kökünde ÇİZİLMEZ — beş dünya birden.
            // Önce bunu yalnız `HeaderView` (Pro, Dōjō) yapıyordu; SK'de
            // HeaderView artık kökte çizilmediği için (`skKabukIcinde`) ve
            // Signal/bekleyen dünyalarda hiç olmadığı için burada (A10).
            .toolbar(.hidden, for: .navigationBar)
    }
}

/// Üst camın yuvası: inset (varsayılan) ya da içerikte (yalnız saat şeridi).
///
/// `content` TEK kez çizilir; dal yalnız bindirme/inset kapanışının içindedir
/// (Blok 381 · DERSLER KARAR 119 O1). Eski hâl `if icerikte { content… } else
/// { content… }` idi: Pro'da çipe dokununca `icerikte` `true → false` döner,
/// `content` öteki dala geçer ve SwiftUI onu YENİ kimlik sayardı — ActivityView
/// iki kez kuruluyor, her `.task` iki kez koşuyordu (iOS 371 karnesi R1: doğum
/// 2, `fetchEquippedItems` 4). Boş kapanış: `overlay` boş görünüm çizmez,
/// `safeAreaInset` 0 pt pay verir — iki hâlin yerleşimi eskisiyle aynı.
/// Nöbet: `tools/perf/kabuk_kimlik_guard.py`.
private struct SKUstCamYuvasi: ViewModifier {
    let dunya: SKDunya
    let etkinCip: String?
    let icerikte: Bool

    func body(content: Content) -> some View {
        #if DEBUG || SK_K4_ABLATION
        // Blok 371 · Ö7-e ÖLÇÜM (`-sk_k4 kimlik`): her değerlendirmede `icerikte`.
        // Anahtar yoksa kayıt yok. Release'te derlenmez.
        let _ = SKK4Kimlik.ortak.ustcam(dunya, icerikte)
        #endif
        content
            .overlay(alignment: .top) {
                if icerikte { SKSaatSeridi() }
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                if !icerikte { SKUstCam(dunya: dunya, etkinCip: etkinCip) }
            }
    }
}

/// İTİLEN ekranın SK chrome'u (M1-E · E-2 — A8 bayrağının itilen ekranlara
/// yayılımı; mimari notu §3.1–§3.2, gezinme #8 kalıcı çözüm).
///
/// Kural: CH ekranı SK'de = GÖVDE. Ekranın kendi `HeaderView`ı SK'de hiç
/// çizilmez (`skKabukIcinde` bayrağı; `HeaderView.body` onu okur), üst chrome
/// SK'nin: aynı cam üst çubuk + ray, kendi kaymasıyla. M0 taslağında
/// çekmeceden açılan ekran da üst çubuk + rayla durur (`chrome.js` her
/// ekranda `topbar()` çizer, seçili çip yoksa ray çipsiz) — burası onun
/// iOS'taki karşılığı. Rayın bir çipine dokunmak köke döner ve çipi dünya
/// içinde açar (`SKRaySatiri.cipGit`).
///
/// ⚠ KAYMA DÜNYANIN DEĞİL, BU EKRANIN (A1'in devamı): itilen ekranın
///   kaydırması dünyanın `SKUstKayma.icin(dunya)` değerine yazılsaydı geri
///   dönünce kökün çubuğu itilen ekranın ofsetiyle ekran dışında kalırdı.
///   Her itilen ekran kendi `SKUstKayma` örneğini taşır, popta gider.
struct SKItilenKabuk: ViewModifier {
    let dunya: SKDunya
    /// X265 · çubuk İÇERİKTE (kökteki `SKKabuk.cubukIcerikte`in itilen ekrandaki
    /// karşılığı, gezinme #9 emsali): yapışkan LFA kartı taşıyan ekranda çubuk
    /// inset olsaydı içerikle kayıp gidince yerinde ≈90 pt boş bant kalıyordu
    /// (kart kaydırma kabının üstünde sabit, kap yukarı genişleyemez —
    /// `X258-kare/sonra/en-pro-streak-orta.png`). Ekran çubuğu kaydırma kabının
    /// ilk çocuğu olarak çizer (`LFAYapiskanIcerik`), kart sabitlenen başlık
    /// olur ve çubuk gidince saat şeridinin altına yapışır; kabuk yalnız saat
    /// şeridini bindirir. Hangi ekran: `MainFlowRouter.Screen.skCubukIcerikte`.
    var cubukIcerikte = false
    /// KARAR 161 (g) · X289 (B58): ÇİPTEN itilen ekran çipini taşır — ders
    /// oynatıcısında LESSONS, yollar sayfasında PATHS seçili (M0
    /// `ch-sk-m0.html:1852` `'train-lessons': {chip: 'LESSONS'}`: ders kartı
    /// LESSONS ekranının parçası; `M0/build/parts/chrome.js:22` `railHtml`
    /// ekranın `chip`ini vurgular). Tek tablo: `Screen.skItilenCipi`.
    /// Çekmeceden itilen ekranın rayı çipsiz kalır (`nil`, X265 kuralı).
    /// Çipe basış değişmedi (`SKRaySatiri.cipGit`: köke döner, çipi açar).
    var etkinCip: String? = nil
    @StateObject private var kayma = SKUstKayma()
    /// X400 · çubuk SABİT (`Screen.skUstCubukSabit`; yönlendirme `.environment(\.skUstCubukSabit, …)` ile yazar).
    @Environment(\.skUstCubukSabit) private var ustCubukSabit

    func body(content: Content) -> some View {
        content
            .environment(\.skCubukIcerikte, cubukIcerikte)
            // Kökün seçili çipi yığına sızmasın: itilen ekranın çipi KENDİ
            // tablosundan (KARAR 161 g · X289), çekmeceden itilende `nil`.
            .environment(\.skEtkinCip, etkinCip)
            // EKRAN ZEMİNİ (X95): itilen ekranın arkası boştur; zeminsiz bir
            // CH ekranı (Day Ledger, Proving, Sefer…) pencerenin siyahını
            // gösteriyordu ve tema değişince tek o kalıyordu. Kendi zeminini
            // çizen ekran bunu örter; çizmeyen temanın zeminine oturur.
            // Yalnız SK kabuğu: Classic'in yığını bu modifier'ı giymez.
            .background(Color.rdlZemin.ignoresSafeArea())
            .environment(\.skKabukIcinde, true)
            .environment(\.skItilenEkran, true)
            .modifier(SKKaydirmaOkuyucu(dunya: dunya, kayma: kayma, ustKaymaYaz: !ustCubukSabit))
            // X265: `content` TEK kez çizilir; dal yalnız bindirme/inset kapanışında
            // (Blok 381 · `SKUstCamYuvasi` ile aynı kural, kimlik değişmez).
            .overlay(alignment: .top) {
                if cubukIcerikte { SKSaatSeridi() }
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                if !cubukIcerikte { SKItilenUstCam(dunya: dunya, kayma: kayma, etkinCip: etkinCip) }
            }
            // X258: itilen ekran da kapsülün payını kendi içeriğinde alır.
            .modifier(SKAltPay())
            // `HeaderView` SK'de çizilmediği için gezinme çubuğunu artık o
            // gizlemiyor; itilen ekranda gizleyen tek satır bu (N7'nin ikizi).
            .toolbar(.hidden, for: .navigationBar)
    }
}

/// Alt kapsül — yığının `safeAreaInset`i (dünya kökü + itilen ekranlar aynı
/// inset'i alır; `SKDunyaSekmesi` NavigationStack'e takar).
/// Neden içeriğin inset'i, kökün ZStack'inde değil: `SKAltNavigator.swift`
/// başlığı. Sistem çubuğu gizli (`SKDunyaSekmesi`), içerik payını bu inset
/// verir (61 + 8 − 12 = 57 pt; native 49).
///
/// ⚠ KLAVYE AÇIKKEN İNSETTEN ÇIKAR (orkestra 2026-09-29, `sk` e17133ed):
///   inset klavyenin güvenli alanına oturduğu için kapsül klavyenin ÜSTÜNDE
///   yüzüyor, TEMİNAT'ın altındaki formu örtüyordu. Kaydırmada küçülür,
///   gizlenmez (Y3) — bu kaydırma değil klavye durumu; klavye kapanınca
///   aynı yerde döner; açıkken yerinde "Tamam" çubuğu durur (sayı klavyesinde
///   Return yok). Okunan tek kaynak `SKKlavye.ortak.acik` (olayda değişir).
struct SKAltKapsul: ViewModifier {
    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if SKKlavye.ortak.acik {
                    // Kapsülün yerinde, klavyenin hemen üstünde "Tamam" (`SKSayiKlavyesi`).
                    SKKlavyeCubugu()
                } else {
                    SKAltNavigator()
                        .padding(.top, normalize(SKAltNavigator.insetUst))
                        .padding(.bottom, normalize(SKAltNavigator.altPay))
                }
            }
    }
}

/// Kapsülün içerikteki PAYI — görünmez, dokunuş almaz (X258).
///
/// 🔴 SAYFA SONU KAPSÜLÜN ALTINDA KALIYORDU (TF 2017 elle deneme, Reader
///   2026-11-14 «kusursuz üret»): `SKAltKapsul`ün `safeAreaInset`i
///   `NavigationStack`e takılı ve o pay yığının İÇİNDEKİ ekranların güvenli
///   alanına ULAŞMIYOR (ölçüldü: Terminal'de son kart güvenli alan dibinin
///   16 pt üstünde, yani yalnız sistemin 34 pt'si; Fun Chat'in metin alanı ve
///   SEND, Ayarlar'ın sürüm satırı, Signal'in son kartı kapsülün ardında).
///   Kaydırmayan, dibe oturan yüzey bunu elle telafi ediyordu (LFA rayı X97 #1:
///   `ortuPayi`) — her ekran kendi payını bilemez. Kapsül yerinde kalır
///   (yığında tek cam, geçişte tek bulanıklık); payı kök ve itilen ekranın
///   İÇERİĞİ alır. Yükseklik kapsülün örttüğü pay: `SKAltNavigator.ortuPayi`
///   (61 + 8 − 12 = 57 pt; kapsül üstüyle içerik arasında 8 pt nefes).
///   Kaydırırken içerik camın altından geçer (tasarım); sayfa sonunda son öğe
///   kapsülün tamamen üstünde durur.
struct SKAltPay: ViewModifier {
    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) {
                Color.clear
                    .frame(height: SKAltNavigator.ortuPayi)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
    }
}

/// Bir kaydırma yayını: tepeye göre ofset + yayının DİKEY bir kaptan gelip
/// gelmediği. `onScrollGeometryChange` kökte durur ve altındaki HER
/// `ScrollView`dan yayın alır — Pro'da yatay şeritler de var (Süre/1D,
/// sekme şeridi, üst bar şeridi değil). Yatay bir kabın yayını `ofset`i 0'a
/// yazarsa çubuk geri gelir ve kademe kararı "tepede" der (orkestra
/// 2026-09-26: kaydırılmışken tek dokunuşta coin döndü). Ayrım saf:
/// içerik kaptan uzunsa dikey kaydırma vardır.
struct SKKaydirmaOlcusu: Equatable {
    let ofset: CGFloat
    let dikey: Bool

    /// Saf karar — `sk_chrome_guard` N8 ve mutasyon okur.
    static func dikeyMi(icerikBoyu: CGFloat, kapBoyu: CGFloat) -> Bool {
        icerikBoyu > kapBoyu + 0.5
    }
}

/// Dünya kökündeki DİKEY `ScrollView`in ofsetini iki kanala yazar.
/// Ofset tepeye göre ölçülür (`contentOffset.y + contentInsets.top` → tepede 0).
/// Alt kapsül TEK (görünen dünyanınki; dünya değişince sıfırlanır), üst
/// çubuk DÜNYA BAŞINA (`SKUstKayma.icin`). Yatay kapların yayını YUTULUR.
private struct SKKaydirmaOkuyucu: ViewModifier {
    let dunya: SKDunya
    /// İtilen ekranın KENDİ kanalı (`SKItilenKabuk`); `nil` = dünyanın kanalı.
    var kayma: SKUstKayma? = nil
    /// X400 — `false`: itilen ekranın üst çubuğu kaymaz (kanalına yazılmaz); kapsülün küçülmesi sürer.
    var ustKaymaYaz = true

    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content
                .onScrollPhaseChange { _, yeni in
                    NavigatorKuculmesi.skKabuk.faz(parmakta: yeni == .interacting)
                }
                .onScrollGeometryChange(for: SKKaydirmaOlcusu.self) { g in
                    SKKaydirmaOlcusu(
                        ofset: g.contentOffset.y + g.contentInsets.top,
                        dikey: SKKaydirmaOlcusu.dikeyMi(icerikBoyu: g.contentSize.height,
                                                        kapBoyu: g.containerSize.height))
                } action: { _, olcu in
                    guard olcu.dikey else {
                        Self.yatayProbu(dunya, ofset: olcu.ofset)
                        return
                    }
                    MainActor.assumeIsolated {
                        NavigatorKuculmesi.skKabuk.kaydirdi(olcu.ofset)
                        // İtilen ekran kendi kanalına, kök dünyanın kanalına (A1).
                        if let kayma { if ustKaymaYaz { kayma.yaz(olcu.ofset) }; return }
                        SKUstKayma.icin(dunya).yaz(olcu.ofset)
                    }
                }
        } else {
            content
        }
    }

    /// DEBUG-ONLY ölçüm: yatay bir kabın yayını yutulduğunda basar — kök
    /// nedenin kanıtı (yayın geliyorsa eski kod `ofset`i onunla eziyordu).
    private static func yatayProbu(_ d: SKDunya, ofset: CGFloat) {
        #if DEBUG
        print("[skKaydirma] dunya=\(d.rawValue) YATAY yayın yutuldu ofset=\(Int(ofset))")
        #endif
    }
}

/// Cam zemin: malzeme bulanıklığı + zeminin kimliği (`rdlCam`).
private struct SKCamZemin: View {
    var body: some View {
        Rectangle()
            .fill(.ultraThinMaterial)
            .overlay(Color.rdlCam)
    }
}

/// Üst çubuk + ray — camda, içerikle birlikte kayan yaprak.
///
/// 🔴 GÖVDE KAYDIRMA KARESİNDE KOŞMAZ (sk-akici, 2026-09-26 · Reader TF 2005
///   "donar gibi"): ilk hâl `kayma.ofset`i BU gövdede okuyordu, yani her
///   kaydırma karesinde çubuk + ray + iki cam yeniden kuruluyordu. Ofseti
///   yalnız `SKUstKaymaEfekti` gözler; `content` opaktır, bu gövde dünya ya
///   da çip değişince koşar. Simülatör Time Profiler'ında iki hâl arasında
///   ana iş parçacığı farkı ÖLÇÜLEMEDİ (Mac işlemcisi ikisini de %6-8'de
///   tutuyor); değişiklik build 214 kuralıdır (yüksek frekanslı yayın kökten
///   uzak, yaprakta) — cihaz yarısı HUD ile Reader'da (`DURUM.md`).
private struct SKUstCam: View {
    let dunya: SKDunya
    let etkinCip: String?

    var body: some View {
        SKCamCubuk(dunya: dunya, etkinCip: etkinCip)
        .modifier(SKUstKaymaEfekti(dunya: dunya))
        // Saat şeridi — kayan çubuğun ÜSTÜNDE, sabit; içerik ve çubuk saatin
        // altından geçer.
        .overlay(alignment: .top) { SKSaatSeridi() }
    }
}

/// İtilen ekranın camı: aynı çubuk + ray, kayma bu ekranın kanalından
/// (`SKItilenKabuk`). Ray çipi ekranın tablosundan (KARAR 161 g ·
/// `Screen.skItilenCipi`); çekmeceden açılan ekranın çipi yok (`nil`).
private struct SKItilenUstCam: View {
    let dunya: SKDunya
    let kayma: SKUstKayma
    let etkinCip: String?

    var body: some View {
        SKCamCubuk(dunya: dunya, etkinCip: etkinCip)
            .modifier(SKUstKaymaEfekti(kayma: kayma))
            .overlay(alignment: .top) { SKSaatSeridi() }
    }
}

/// Üst çubuk + ray, camda — kök ve itilen ekranın ortak parçası; çubuğu
/// içeriğinde taşıyan kök (`skCubukIcerikte`, Pro) bunu ilk çocuk olarak çizer.
struct SKCamCubuk: View {
    let dunya: SKDunya
    let etkinCip: String?

    var body: some View {
        VStack(spacing: 0) {
            // X97 #2: çubuğun 44'lük hedefi rayın kabının altında kalmasın.
            SKUstBar(dunya: dunya).zIndex(1)
            SKRaySatiri(dunya: dunya, etkinCip: etkinCip)
            // R3 I8 · KARAR 144: P02 bekleyen sinyal şeridi (teklif yokken 0 pt; gerekçe `SKSinyalSeridi` başlığı).
            SKSinyalSeridi()
            // X67 — oturum başka cihazdayken tek satır «dokun, burada oyna» (yokken 0 pt).
            SKDevirSeridi()
        }
        .background(SKCamZemin())
    }
}

/// Ofsetin TEK abonesi. İçerikle 1:1; yerleşim değişmez (`visualEffect`).
///
/// 🔴 KAYMA TAVANI = ÇUBUK + SAAT ŞERİDİ (Reader TF 2005 kusur 2'nin ikinci
///   yarısı, karede ölçüldü `karne/akici/kare/ust-serit-once-sonra.png`):
///   ilk hâl kaymayı çubuğun KENDİ boyunda kesiyordu, yani tam kaydırınca
///   çubuk saatin altına PARK EDİYOR, camı orada koyu bir şerit olarak
///   kalıyordu. Instagram'da başlık saatin altından geçip ekranı terk eder;
///   tavan artık çubuk boyu + üst güvenli alan: çubuk tamamen çıkar, saatin
///   altından İÇERİK geçer.
/// ⚠ DOKUNUŞ: `visualEffect` yalnız çizimi kaydırır, dokunma alanı yerleşim
///   karesinde kalır. Çubuk yerinden ayrıldığı an dokunuş kapanır; yoksa
///   görünmez çubuk altındaki içeriğin dokunuşunu yutardı (ilk hâlde 240 pt'e
///   kadar açıktı — kusur).
private struct SKUstKaymaEfekti: ViewModifier {
    /// Bu çubuğun KENDİ dünyasının kayması (A1: beş çubuk beş değer).
    @ObservedObject private var kayma: SKUstKayma

    init(dunya: SKDunya) {
        _kayma = ObservedObject(wrappedValue: SKUstKayma.icin(dunya))
    }

    /// İtilen ekranın kendi kanalı (`SKItilenKabuk`).
    init(kayma: SKUstKayma) {
        _kayma = ObservedObject(wrappedValue: kayma)
    }

    func body(content: Content) -> some View {
        let o = kayma.ofset
        content
            .visualEffect { v, g in
                v.offset(y: -min(o, g.size.height + g.safeAreaInsets.top))
            }
            .allowsHitTesting(o <= 0.5)
    }
}

/// Durum çubuğu şeridi — SABİT ve MALZEMESİZ.
///
/// 🔴 Reader TF 2005 kusur 2: *"kaydırınca üstte içeriksiz koyu bir şerit
///   bekliyor."* İlk hâl şeridi ikinci bir `.ultraThinMaterial` + `rdlCam`
///   katmanı olarak çiziyordu; çubuk altından geçince saatin altında boş,
///   koyu bir blok kalıyordu. Reader'ın Instagram kaydında ölçülen şey
///   (`IOS/DURUM.md` tablo, "İçerik ↔ saat şeridi") *yarı saydam koyu
///   GRADYAN*dır — bulanıklık değil. İlk hâl zemin %55 → 0 gradyanıydı
///   (X258'e dek); cihazda her karede yeniden örneklenen ikinci bir arka
///   plan bulanıklığı yine yoktur. Oran rolün parçasıdır
///   (`metin_kademesi_guard` ilkesi): `SKSaatSeridi.dolu`.
///
/// 🔴 X258 (TF 2017 elle deneme, Reader 2026-11-14 «kusursuz üret»): %55'lik
///   gradyan saatin ve çentiğin altında içeriği gösteriyordu — kaydırınca
///   LONG/SHORT yazısı saat satırının altında yarım okunuyor, yeşil düğme
///   durum çubuğunda leke bırakıyordu. Şerit hâlâ malzemesiz bir gradyan
///   (bulanıklık yok, ikinci örnekleme yok) ve yalnız durum çubuğunun
///   yüksekliğinde; ama saat bandını temanın ZEMİNİYLE örter (`dolu` oranına
///   dek tam), yalnız alt kenarda erir: içerik saatin altında görünmez, şerit
///   içeriksiz bir blok olarak da durmaz (saat oradadır).
private struct SKSaatSeridi: View {
    /// Zeminin tam örttüğü pay (şerit boyunun oranı) — saat + çentik altı.
    static let dolu: Double = 0.8

    var body: some View {
        Color.clear
            .frame(height: 0)
            .background {
                LinearGradient(stops: [.init(color: Color.rdlZemin, location: 0),
                                       .init(color: Color.rdlZemin, location: Self.dolu),
                                       .init(color: Color.rdlZemin.opacity(0), location: 1)],
                               startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea(edges: .top)
            }
            .allowsHitTesting(false)
    }
}

private struct SKCubukIcerikteKey: EnvironmentKey { static let defaultValue = false }
private struct SKItilenEkranKey: EnvironmentKey { static let defaultValue = false }
private struct SKEtkinCipKey: EnvironmentKey { static let defaultValue: String? = nil }
private struct SKUstCubukSabitKey: EnvironmentKey { static let defaultValue = false }

extension EnvironmentValues {
    /// Kök çubuğu içeriğinde çizer (`SKKabuk.cubukIcerikte`; Pro, #9).
    var skCubukIcerikte: Bool {
        get { self[SKCubukIcerikteKey.self] }
        set { self[SKCubukIcerikteKey.self] = newValue }
    }
    /// Görünüm SK'de İTİLEN bir ekran (`SKItilenKabuk`) — kök değil.
    var skItilenEkran: Bool {
        get { self[SKItilenEkranKey.self] }
        set { self[SKItilenEkranKey.self] = newValue }
    }
    /// X265 · içerikte çizilen çubuğun SEÇİLİ ÇİPİ: dünya kökünde rayın seçili çipi
    /// (`SKKabuk.etkinCip`), itilen ekranda ekranın çipi (`Screen.skItilenCipi`,
    /// KARAR 161 g) — çekmeceden açılanınki `nil`.
    var skEtkinCip: String? {
        get { self[SKEtkinCipKey.self] }
        set { self[SKEtkinCipKey.self] = newValue }
    }
    /// X400 · itilen ekranın üst çubuğu içerikle KAYMAZ (`Screen.skUstCubukSabit`, `SKItilenKabuk` okur).
    var skUstCubukSabit: Bool {
        get { self[SKUstCubukSabitKey.self] }
        set { self[SKUstCubukSabitKey.self] = newValue }
    }
}

extension View {
    /// SK kabuğunu bu görünüme takar. Yalnız DÜNYA KÖKLERİNDE çağrılır.
    func skKabugu(_ dunya: SKDunya, etkinCip: String?, cubukIcerikte: Bool = false) -> some View {
        modifier(SKKabuk(dunya: dunya, etkinCip: etkinCip, cubukIcerikte: cubukIcerikte))
    }

    /// 🔴 İKİ SATIRLIK BİR İKİZ, VE SEBEBİ YAZILI.
    ///
    /// `MainTabView.swift`teki `withRouterDestinations` **`fileprivate`**.
    /// Onu kullanmanın tek yolu o dosyaya dokunmaktı — ve bu adımın kabulü
    /// *"Classic kabuk değişmemiş"*, yani `MainTabView.swift` diff'i SIFIR
    /// satır. İki satırı burada tekrar yazmak, o dosyanın erişim seviyesini
    /// gevşetmekten ucuz.
    ///
    /// ⚠ İKİZ OLAN ŞEY BAĞLAMA, HEDEF DEĞİL: her iki taraf da
    ///   `MainFlowRouter.destinationView(for:)`i çağırır. Ekran tablosu TEK
    ///   yerdedir; bir ekran eklenince iki kabukta da doğar.
    func skRotaHedefleri(router: MainFlowRouter, dunya: SKDunya) -> some View {
        navigationDestination(for: MainFlowRouter.Screen.self) { ekran in
            router.destinationView(for: ekran)
                // İtilen ekran SK chrome'unu giyer: A8 bayrağı + cam üst
                // çubuk + ray (M1-E · E-2). Kapsül yığının inset'i, burada değil.
                .modifier(SKItilenKabuk(dunya: dunya, cubukIcerikte: ekran.skCubukIcerikte,
                                        etkinCip: ekran.skItilenCipi))
                // X400 — modifier'ın DIŞINDA yazılır ki kabuk okusun (`SKItilenKabuk.ustCubukSabit`).
                .environment(\.skUstCubukSabit, ekran.skUstCubukSabit)
        }
    }
}

extension MainFlowRouter.Screen {
    /// X265 · SK'de çubuğu İÇERİKTE çizen itilen ekranlar: yapışkan
    /// `LFAModeStickyHeader` taşıyan kaydırmalı sayfalar (kart `LFAYapiskanIcerik`
    /// ile kaydırma kabının sabitlenen başlığıdır). Tek tablo; bir ekran buraya
    /// girip içeriğinde `LFAYapiskanIcerik` çizmezse çubuğu hiç görünmez —
    /// `x265_yapiskan_cubuk_guard` ikisini birlikte ölçer.
    var skCubukIcerikte: Bool {
        switch self {
        case .streakHub, .lfaCoreSettings, .lfaLaser, .tutorials: return true
        case .leaderBoard(let context): return context == .lfa
        default: return false
        }
    }

    /// X400 (TF 2017 son doğrulama 290c27f2 · G-A4) — SK'de üst çubuğu içerikle KAYMAYAN itilen ekranlar: kendi başlığı
    /// (`Header`) ve skoru KAYDIRMA KABININ DIŞINDA, sabit duran ekran. Çubuk inset'tir (`SKItilenUstCam`); kap çubuğun
    /// payına uzanamaz. Piyasa listesi kaydırılır olunca (X365) çubuk içerikle kayıp gidiyor, payı ≈ 85 pt boş koyu şerit
    /// olarak başlığın üstünde kalıyordu (`akis2a/tr/1-piyasa-iki-satir`). Çubuğun altındaki içerik başı (başlık + skor)
    /// sabitse çubuk da sabittir (X365 öncesi Piyasa'da liste kaymıyordu, çubuk hep yerindeydi; iOS 17.6'da da çubuk
    /// sabit: `SKKaydirmaOkuyucu`). Kapsülün küçülmesi sürer. Nöbet: `x400_piyasa_dokunus_guard` K.
    var skUstCubukSabit: Bool {
        switch self {
        case .market: return true
        default: return false
        }
    }

    /// KARAR 161 (g) · X289 (B58): ÇİPTEN itilen ekranın ray çipi — tek tablo.
    /// Ders oynatıcısı LESSONS çipinin kartından itilir (M0: ders kartı LESSONS
    /// ekranının parçası, `'train-lessons': {chip: 'LESSONS'}`); yollar sayfası
    /// PATHS, ustalık çıpasıyla MASTERCLASS (`SKYol.trainUstalik`, aynı ekran);
    /// Arena DÜELLO / ROYALE PVP çipinin sayfasındaki sekmeden itilir (M0
    /// `'arena'`, `'royale'`: `chip: 'PVP'`). Adlar rayın `SKCip.ad`ı; ray o
    /// pilde bu çipi taşımıyorsa vurgu yoktur. Başkası `nil`: çekmeceden
    /// itilen ekranın rayı çipsiz (X265). Nöbet: `x289_kabuk_guard` C ·
    /// `x265_yapiskan_cubuk_guard` C6.
    var skItilenCipi: String? {
        switch self {
        case .skTrainDers: return "LESSONS"
        case .skTrainYollar(let cipa) where cipa == SKYollar.ustalikCipasi: return "MASTERCLASS"
        case .skTrainYollar: return "PATHS"
        case .skArenaDuelKoku, .skArenaRoyaleKoku: return "PVP"
        default: return nil
        }
    }
}
