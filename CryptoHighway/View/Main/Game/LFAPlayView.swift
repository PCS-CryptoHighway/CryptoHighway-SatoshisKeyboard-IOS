//
//  LFAPlayView.swift
//  CryptoHighway
//

import SwiftUI

struct LFAPlayView: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    /// SK kökü bayrağı (A8) — Classic'te hep `false`.
    @Environment(\.skKabukIcinde) private var skKabukIcinde
    /// X97 #1: çekmeceden itilen LFA da SK kapsülünün altında durur.
    @Environment(\.skItilenEkran) private var skItilenEkran
    /// X60-548 — Reduce Motion: YOL ALAN hareketler (kayma, ölçek atımı, yay)
    /// bu ekranda susar; opaklık/renk cevabı kalır (HIG ayrımı, RDLMotion.honest).
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// X60-548 — hero karesinin ekran merkezi (pt). Amblem halkaları bu merkezde
    /// döner: halka · ışık halesi · sayı TEK merkez (cihaz boyundan bağımsız).
    @State private var heroMerkezY: CGFloat? = nil
    /// X60-E (C16) — lentonun alt çizgisi (ekran koordinatı); K28 ustası buradan asılır.
    @State private var lentoAltY: CGFloat? = nil
    /// X107 — oda tuvalinin çerçevesi (usta bunun üstüne çizilir) ve `gameArea`nın tepesi (global).
    @State private var odaCercevesi: CGRect? = nil
    @State private var gameUstY: CGFloat? = nil
    @State private var comboUstY: CGFloat? = nil
    @EnvironmentObject var lfaStore: LFAStore
    @EnvironmentObject var lfaVM: LFAViewModel
    @EnvironmentObject var userVM: UserViewModel
    /// Streak günü — Ultimate locked toast'unda combo×streak multiplier hesabı için.
    @EnvironmentObject var signalVM: SignalViewModel
    /// Bağlamsal tutorial — ilk LFA girişinde coachmark turu tetikler.
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel
    @EnvironmentObject var coachmark: TutorialCoordinator


    /// X333 (TF 2017 öncesi) — Train sekmesinin (pil DÖJÖ) süreçteki İLK açılışı tek turda kuruluyordu:
    /// Instruments Microhang 2 / 2, 274–301 ms (`TF-2017-kanit/son-dogrulama-79c36e7e/RAPOR-HIZ.md`). Ablation
    /// (`TF-2017-kanit/x333-hiz/OLCUM.md`): Train dünyasının ilk kuruluşu ≈ 135 ms + sahnenin ağacı ≈ 140 ms aynı
    /// turdaydı. Sahne KADEMELİ kurulur (X256 `CryptoView` emsali; atlama `SKBosta`: ana thread GERÇEKTEN boşa düşer):
    ///   0 nötr odanın taban rengi · 1 sahnenin tamamı (`sahne`: yaşayan oda + dokunma yüzeyi + lento + hero + ray).
    /// Varış sıralaması (önce ışık · sonra sen · sonra araçların), nefesler, tören ve ölçüm `sahne`nin KENDİ
    /// `.onAppear`ında: sahne kurulunca aynen koşar — dokunma yüzeyi, vuruş yolu ve mekanik aynı. Sayaç bir kez
    /// ilerler, geri dönmez (sekmeye dönüşte sahne doğrudan kurulur).
    /// 🔒 Nöbet: tools/numbers/x333_lfa_acilis_guard.py.
    @State private var kademe = 0
    @State private var kademeBasladi = false
    private static let sonKademe = 1
    /// Bir kademe aç, kare ekrana gidip ana thread boşa düşünce sıradakini aç.
    private func kademeIlerlet() {
        guard kademe < Self.sonKademe else { return }
        SKBosta.calistir {
            kademe += 1
            kademeIlerlet()
        }
    }

    @State private var pumpScale: CGFloat = 1.0
    @State private var pumpWorkItem: DispatchWorkItem? = nil
    @State private var showTutorial = false
    // V26 (2026-08-17) — `showHarvestSheet` + `tycoonVM` + `.sheet(PassiveHarvestSheet)`
    // SÖKÜLDÜ. Kanıt: bayrak hiçbir yerde `true` yapılmıyordu (repo taraması),
    // yani sheet AÇILMASI İMKÂNSIZDI. Pasif hasadın gerçek evi `LFALaserView`
    // (kendi `harvestCard`ı + kendi TycoonViewModel'i + `claimPassiveHarvest()`)
    // ve o ekran ÜÇ yerden erişilebilir (`pushLFALaser`). `PassiveHarvestSheet.swift`
    // SİLİNMEDİ, tarihli mühürle korundu — korunan şey render yolu değil BİLGİ.
    // omegatsu result + item drop artık global — LFAOmegatsuResultHost MainTabView'da

    // Plan §29.2 — first-time only chain hints. Each shown for 2 s the
    // first time the corresponding window opens, then never again.
    // ADIM-6 [33] — tek-atış bool'lar gösterim SAYACINA çevrildi: her
    // kapsül en çok 3 kez (ilk açılışta kalıcı yanıp sönmüyordu — bir kez
    // kaçıran bir daha görmüyordu). Salt gösterim; eşik/animasyon aynen.
    @AppStorage("lfaUltimateHintCount") private var ultimateHintCount: Int = 0
    @AppStorage("lfaOmegatsuHintCount") private var omegatsuHintCount: Int = 0

    // K2 İLK İZ (Adım 2) — ömürde-bir isimlendirme kapsülleri (APS + tier).
    // 120Hz KURALI: tap-frekans yolunda @AppStorage OKUNMAZ/YAZILMAZ; kalıcı
    // bayrak onAppear'da @State'e tohumlanır, closure'lar İLK atıştan sonra
    // guard'la ANINDA düşer → sonraki tap'lerde sıfır state mutasyonu,
    // sıfır body re-eval. Yeni observer YOK — mevcut onChange(rawCombo) ve
    // handleComboTierChange (zaten tier-geçiş-gated) üstünde yaşarlar.
    @AppStorage("lfaApsNamedOnce") private var apsNamedStored: Bool = false
    @AppStorage("lfaTierNamedOnce") private var tierNamedStored: Bool = false
    @State private var apsNamed: Bool = true      // onAppear gerçek değeri tohumlar
    @State private var tierNamed: Bool = true
    @State private var showApsNaming: Bool = false
    @State private var showTierNaming: Bool = false
    @State private var showUltimateHint: Bool = false
    @State private var showOmegatsuHint: Bool = false

    // Plan §55 — Window-gated pulse animasyonu LFAButton (Activity LFACore
    // §46) ile aynı dil. Idle'da @State mutate olmaz → body re-eval YOK,
    // iPhone Air 120fps korumalı. canUltimate / canOmegatsu open olunca
    // pulse start, close olunca scale 1.0 ease-out.
    @State private var ultimatePulse: CGFloat = 1.0
    @State private var omegatsuPulse: CGFloat = 1.0

    // 2026-05-07 — iPhone glass sheen sweep: window açılışında bir kez geçen
    // ışık şeridi (Liquid Glass "wakes up"). One-shot 1.0s easeInOut.
    @State private var ultimateSheen: CGFloat = -1.0
    @State private var omegatsuSheen: CGFloat = -1.0
    // Living Numeral — GODLIKE+ tier-geçişinde hero combo sayısı üstünde bir kez
    // süpüren metalik foil sheen (dövülmüş-metal "an"). One-shot, -1→1, sonra snap.
    @State private var numeralSheen: CGFloat = -1.0

    // 2026-05-07 — Main-navigator dilinde selected indicator slide.
    // Window state'ine göre 3 slot arası kayar (canUltimate=left, idle=center,
    // canOmegatsu=right). Native iOS tab bar selected indicator pattern'i.
    private enum LFAActionSlot: Hashable { case left, center, right }
    private var activeActionSlot: LFAActionSlot {
        if lfaStore.canOmegatsu { return .right }
        if lfaStore.canUltimate { return .left }
        return .center
    }

    // 2026-05-04 — User: "minimalist olarak görsellerini, animasyonlarını,
    // kımıldayacak her şeyi dünyanın en güzel yeri yap." Hedef: gerçek zihin
    // eğitimi deneyimi — Apple Mindfulness restraint + Omegatsu-grade HUD
    // reactivity. Focus chamber 4 katmandan oluşur: deep navy gradient →
    // breathing center glow → phase-reactive laser ring → 4 corner brackets.
    // Her şey opacity-only Core Animation → main thread 0ms, GPU compositor.
    /// Idle iken laser ring opacity'si nefes alır gibi 0.18 ↔ 0.32 dolaşır.
    /// Center radial accent glow yavaşça nefes alır (0.10 ↔ 0.22).
    @State private var glowBreath: Double = 0.10
    /// Combo == 0 iken alt başlık ("TAP TO START") nefes ile davet eder.
    @State private var idleSubtitleBreath: Double = 0.45
    /// Her tap'te aura sıcak-çekirdeği parlar — chamber "acknowledge" tap vuruşu.
    @State private var chamberFlash: Double = 0.0
    /// Tier-geçişi ŞOK HALKASI — merkez aura'dan tek-atış impuls (per-tap DEĞİL,
    /// coarse/milestone). 0→1 expand+fade; repeatForever yok, onDisappear snap.
    @State private var tierRing: Double = 0.0

    // 2026-05-04 — Mind Coach. User vision (TME): "odaklanmak sürekli olarak
    // aynı şeyi tekrar tekrar sormaktır / sorma mücadelesi içerir / rahat
    // etmek isteyen kaybetmeye programlanır." Chamber'ın içinden konuşan iç
    // ses: oyuncuyu rahat bırakmaz, tekrar sor, tekrar lock in. Idle/active/
    // hard intensity'lerde dönen prompt havuzu; chain window'larda + chain
    // consume'da explicit trigger. Plain typography (no chrome) — Apple
    // Mindfulness restraint × HUD discipline.
    @State private var coachText: String = ""
    @State private var coachIntensity: CoachIntensity = .soft
    @State private var coachVisible: Bool = false
    @State private var coachLastShown: Date = .distantPast
    /// PK-dil-17 · tek kişilik EŞİK kuyruğu — slot doluyken gelen eşik
    /// cümlesi düşmez, sırasını bekler. Bkz. `showCoachPrompt`.
    @State private var coachPending: CoachPending? = nil
    // coachTapCounter → tapScratch.coachTapCounter (W8/BLOK A ref-box):
    // yalnız handler içinde okunup yazılıyordu; @State yazımı her tap'te
    // body'yi boşa geçersiz kılıyordu.
    @State private var coachLastComboPositive: Bool = false

    // W8 (BLOK A / Timer hoist) — iki Timer publisher'ı body'den struct
    // property'ye alındı: inline Timer.publish(...).autoconnect() her body
    // re-eval'inde YENİ publisher kuruyordu (sıcak yolda gereksiz abone
    // değişimi). Property olarak view kimliği başına bir kez kurulur;
    // davranış (tick aralığı, main/common) birebir aynı.
    // X419 (#183): property de YETMEZ — struct üst görünümle yeniden kurulur, yayıncı
    // da onunla yeniden doğar. Yayıncı görünüm ömrünce `@State`te tutulur.
    @State private var coachTimer = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()
    @State private var apsTimer = Timer.publish(every: 0.2, on: .main, in: .common).autoconnect()

    // ── V19 GİRİŞ KADANSI (2026-08-17) — üç TEK-ATIŞ bayrağı.
    //
    // `ItemStageView.enter()` tek-atış bir VARIŞ kuruyor (lit → heroIn → bandIn
    // → actionsIn); LFA Play'de hiçbir şey yoktu: tüm ekran AYNI frame'de
    // beliriyordu. Yani sahne, oyuncu ODAYA GİRMEDEN önce zaten kurulmuş
    // oluyordu.
    //
    // 🔴 KRİTİK KISIT (spec R5 — "EN PAHALI OLASI HATA"): `MultiTouchTapView`
    // ZStack'te AYRI bir kardeştir (`:440`) ve kadansa DAHİL EDİLMEZ — 0.
    // frame'den itibaren canlı kalır. Varış hiçbir tap'i yemez. Ölçüldü:
    // tap yüzeyi VStack'in dışında, `gameArea` zaten `.allowsHitTesting(false)`.
    // Ayrıca `actionButtons` opacity-0 iken de hit-test'e AÇIK kalır (SwiftUI
    // davranışı) — yani güvenli tarafa düşüyor: girdi KAYBOLMUYOR.
    @State private var floorLit = false
    @State private var heroSettled = false
    @State private var railIn = false

    fileprivate enum CoachIntensity { case soft, medium, hard }

    /// PK-dil-17 · kuyruğa alınan EŞİK cümlesi (tek kişilik).
    fileprivate struct CoachPending {
        let text: String
        let intensity: CoachIntensity
        let holdSec: Double
    }

    /// Pencere AÇIK ya da faz KOŞUYOR — OMEG künyesinin doğru olduğu iki hâl.
    /// Ayrı bir özellik olması bilinçli: koşul üç yerde okunuyor (anahtar, arg,
    /// tint) ve üçünün ayrışması tam olarak bu turda düzeltilen hatanın sınıfı.
    private var fazGercegi: Bool { lfaStore.canOmegatsu || lfaStore.isOmegatsuActive }

    /// Idle prompts (combo == 0): davet, sakin sorgu.
    /// İ-01 — KALICI ALT-ETİKET (2026-08-12).
    ///
    /// Butonlar `TAP` / `ULTI` / `ONE` diyordu: bunlar MEKANİĞİN adı değil,
    /// KISALTMASI. Oyuncu neyin saldırı, neyin combo yakma, neyin patron
    /// çağırma olduğunu ancak 5 adımlık bir turdan öğreniyordu — ve tur
    /// atlanınca hiç öğrenmiyordu (K5'in de ön koşulu: adlar ekranda kalıcı
    /// olunca turun dört adımı gereksizleşir).
    ///
    /// Etiket STATİKTİR: yeni gesture yok, tap-frekansına bağlı hiçbir şey
    /// yok ([[feedback-lfa-tapzone-gesture]] — iki revert geçmişi).
    /// 56pt yükseklik bütçesi KORUNUR: ikon 22 + 2 + ad 9 + 1 + etiket 7 = 41pt.
    ///
    /// Sayılar KODDAN: `lfa.service.ts:23` ONEGETSU_P1X_COST = 1_000_000 ·
    /// `lfa.config.ts:3` OMEGATSU_PHASE_MS = 3700 (ikisi de bu turda okundu).
    @ViewBuilder
    /// V15 (2026-08-17) — SAYI TAŞIYAN alt-etiketler için format-arg'lı kardeş.
    /// Gerekçe: "1M P1X" ve "BOSS · 3.7s" dizeleri sayıyı .strings dosyasının
    /// İÇİNE gömüyordu (EN+TR ayrı ayrı, dört yer) ve otorite sunucudaydı.
    /// Sayı artık `LFACost`tan gelir; dize yalnız KADRAJI taşır ("%@ P1X").
    private func actionSubLabel(_ key: String, arg: String, active: Bool, tint: Color) -> some View {
        actionSubLabelBody(String(format: AppLocale.t(key), arg), active: active, tint: tint)
    }

    private func actionSubLabel(_ key: String, active: Bool, tint: Color) -> some View {
        actionSubLabelBody(AppLocale.t(key), active: active, tint: tint)
    }

    /// X60-548b — ÖLÇÜLDÜ (SE karesi, 11-08): alt yazı 7 pt tasarımdı → SE'de
    /// `normalize` ile ~5,3 pt, `minimumScaleFactor 0.7` ile ~3,7 pt'ye
    /// iniyordu; pasif kontrast ULTI 2,13:1 · ONE 1,65:1 (eşik 4,5:1).
    /// Şimdi RDL `rozet` rolünün ölçüsü (10 pt · bold · 0,15 em). Kasası
    /// UYGULANMAZ: "BOSS · 3.7s" saniyeyi küçük harfle söyler, rol kasası
    /// onu "3.7S" yapardı. Renk `lfaDugmeYazisi` (pasif hâl de okunur).
    private func actionSubLabelBody(_ metin: String, active: Bool, tint: Color) -> some View {
        let rol = RDLYaziRolu.rozet
        // #513 denetim (denetci-3 RET): alt yazı ölçüsü başlıktan BAĞIMSIZ — resmi CH'de hap alt yazısı yok, Classic başlığın
        // 9'a inmesi alt yazıyı küçültmez. İki kabukta aynı: `rozet` × 9/11 (L ≈ 8,2 pt).
        return Text(verbatim: metin)
            // #447: ray ölçeği (`rayOlcegi`) — rayın yazısı metin boyuyla `rayTavani`na kadar büyür, hap M0 kapsülü kalır.
            // #456: M0 `.lfab small` — alt yazı başlıktan KÜÇÜK (11 → 9 px, aralık 2 → 1,5) ve ikincil (opacity .8).
            // Ad `eylem` (Classic 9 = resmi CH · SK 10, #513); alt yazı `rozet` × 9/11 (iki kabukta L ≈ 8,2 pt). AX1'de ray ölçeği ikisini birlikte büyütür.
            .font(.rdlAile(rol.aile, normalize(rol.punto) * Self.rayAltYaziOrani * Self.rayOlcegi, relativeTo: rol.stil, weight: rol.agirlik))
            .tracking(rol.araliki * Self.rayAltYaziOrani * Self.rayOlcegi)
            .foregroundStyle(lfaDugmeYazisi(tint, active: active))
            .opacity(Self.rayAltYaziOpakligi)
            // #443/#447: alt yazı kesilmez; sığmazsa sözcük arasından EN ÇOK iki satıra iner (ortalı), küçülmez.
            // Hap yüksekliği SABİT ve hesaplıdır (`rayHapBoyu`): esnek çerçeve yok (#447 ışık taşması).
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .fixedSize(horizontal: false, vertical: true)
            // X60-E (C13) — ALT YAZI İÇ BOŞLUĞU (rol: ray alt yazısı): TR «KOMBOYU YAK» hapın iki
            // kenarına değiyordu (iç boşluk 0). Üç hapın alt yazısı aynı nefesi alır;
            // metin değişmedi, kutu düzeldi (`rayHapGenislik`).
            .padding(.horizontal, normalizeWidth(Self.rayAltYaziIcBosluk))
            .allowsHitTesting(false)
    }

    // X60-E (C12/C13) — RAY ÖLÇÜLERİ TEK KAYNAK. Hap 80→94: en uzun alt yazı (TR
    // «KOMBOYU YAK», 75 pt ) + 2×8 iç boşluk sığar. Ray plakası aynı genişlikte
    // kalır: aralık 16→8, plaka kenar payı 24→16 (3×94+2×8+2×16 = 330 ≈ eski 320).
    static let rayHapGenislik: CGFloat = 94
    static let rayHapAraligi: CGFloat = 8
    static let rayPlakaKenari: CGFloat = 16
    static let rayAltYaziIcBosluk: CGFloat = 8
    /// #456 — M0 hap anatomisi: alt yazı / ad = 9 / 11 (`.lfab` 11 px, `.lfab small` 9 px), ikincil opaklık .8.
    static let rayAltYaziOrani: CGFloat = 9.0 / 11.0
    // LFA-RAY-BASLIK:BAS
    /// #513 — Classic hap başlığı (TAP · ULTI · ONE/OMEG) punto = resmi CH 1.3 (`LFAPlayView.swift:643,688,765`
    /// `.font(.system(size: normalize(9), weight: .black, design: .monospaced))`, tracking 1,5). SK kabuğu `eylem` 10'da kalır.
    static let rayBaslikPuntosuClassic: CGFloat = 9
    /// Bu yüzeyin hap başlığı puntosu: Classic 9 · SK kabuğu (kök ya da itilen) `eylem` rolünün kendisi.
    private var rayBaslikPuntosu: CGFloat {
        (skKabukIcinde || skItilenEkran) ? RDLYaziRolu.eylem.punto : Self.rayBaslikPuntosuClassic
    }
    // LFA-RAY-BASLIK:SON
    static let rayAltYaziOpakligi: Double = 0.8
    /// #456 denetim: basılı hap SOLMAZ (yalnız küçülür) — `LFAPressStyle`ın 0,82 soluklaşması alt yazıyı 3,8–4,4:1'e
    /// düşürüyordu (DOKUN / ONE basılı). Basış hissi ölçek + animasyonla kalır.
    static let rayBasiliOpaklik: Double = 1.0
    /// Üç ray ikonunun ortak kutusu (TAP görselinin özgün 26×26 ölçüsü).
    static let rayIkonKutusu: CGFloat = 26
    /// Hapın L boyu (M0 `.lfab` kapsülü; bugünkü 56).
    static let rayHapYuksekligi: CGFloat = 56

    // LFA-RAY-OLCEGI:BAS
    /// #447 (TF 2017 son tarama 8 cbad2db5): #443'ün esnek hap çerçevesi (`minHeight` + `maxHeight: .infinity` + rayda
    /// `fixedSize`) AX1'de hapları ≈ 96 × 96 daireye çevirdi (M0 `.lfab` yatay kapsül, `border-radius: 999px`) ve LFA
    /// oturumunda ULTI'nin seçim ışığı komşu hapa taştı. Ray artık SABİT geometri: yazı metin boyuyla yalnız `rayTavani`na
    /// (XL) kadar büyür; alt yazı en çok iki satır; hap yüksekliği o ölçekten HESAPLANIR. Üç hap aynı sabit boy.
    static let rayTavani: UIContentSizeCategory = .extraLarge

    /// Rayın yazı çarpanı: tavanlı ölçek / uygulamanın ölçeği (≤ 1). L ve altında 1 (görünüm aynı).
    static func rayOlcegi(kategori: UIContentSizeCategory) -> CGFloat {
        let m = UIFontMetrics(forTextStyle: .caption2)
        let tavanli = m.scaledValue(for: 100, compatibleWith: UITraitCollection(preferredContentSizeCategory: min(kategori, rayTavani)))
        let uygulama = m.scaledValue(for: 100, compatibleWith: UITraitCollection(
            preferredContentSizeCategory: min(kategori, SKMetinSozlesmesi.enBuyukMetinBoyu)))
        guard uygulama > 0 else { return 1 }
        return min(1, tavanli / uygulama)
    }

    /// Hap yüksekliği: L'de 56; tavana kadar büyüyen yazıda ikon + ad + iki satır alt yazı (satır yüksekliği yazının
    /// kendi ölçüsünden) — hiçbir zaman genişlikten büyük değil (kapsül kalır).
    static func rayHapBoyu(kategori: UIContentSizeCategory) -> CGFloat {
        let m = UIFontMetrics(forTextStyle: .caption2)
        let buyume = m.scaledValue(for: 1000, compatibleWith: UITraitCollection(preferredContentSizeCategory: min(kategori, rayTavani))) / 1000
        let lBuyume = m.scaledValue(for: 1000, compatibleWith: UITraitCollection(preferredContentSizeCategory: .large)) / 1000
        let oran = lBuyume > 0 ? buyume / lBuyume : 1
        guard oran > 1.001 else { return rayHapYuksekligi }
        // Büyüyen boyda ikon adın yanında (`rayUstDuzen`): ad satırı + en çok iki alt yazı satırı + nefes.
        let satir = 10 * oran * 1.2
        let boy = max(rayIkonKutusu, satir) + 2 + satir * 2 + 6
        return min(max(rayHapYuksekligi, boy), rayHapGenislik * 0.8)
    }

    /// Metin L'nin üstündeyse true: ikon + ad yan yana (dikey yer alt yazının iki satırına kalır).
    static func rayBuyudu(kategori: UIContentSizeCategory) -> Bool {
        let m = UIFontMetrics(forTextStyle: .caption2)
        let tavanli = m.scaledValue(for: 1000, compatibleWith: UITraitCollection(preferredContentSizeCategory: min(kategori, rayTavani)))
        let l = m.scaledValue(for: 1000, compatibleWith: UITraitCollection(preferredContentSizeCategory: .large))
        return tavanli > l * 1.001
    }

    /// İkon + adın düzeni: L ve altında alt alta (M0 `.lfab`), büyüyen boyda yan yana.
    static var rayUstDuzen: AnyLayout {
        rayBuyudu(kategori: UIApplication.shared.preferredContentSizeCategory)
            ? AnyLayout(HStackLayout(spacing: normalizeWidth(4)))
            : AnyLayout(VStackLayout(spacing: normalizeHeight(2)))
    }
    static var rayOlcegi: CGFloat { rayOlcegi(kategori: UIApplication.shared.preferredContentSizeCategory) }
    static var rayHapBoyu: CGFloat { rayHapBoyu(kategori: UIApplication.shared.preferredContentSizeCategory) }
    // LFA-RAY-OLCEGI:SON

    // LFA-RAY-SECIM:BAS
    /// #447 denetim (alfa): hapın renkli gölgesi komşu hapa uzanmaz — yarıçap hap aralığının yarısından küçük, dikey kayma 0.
    static let rayGolgeYaricapi: CGFloat = 3
    /// Seçili yuvanın sırası (sol ULTI 0 · orta TAP 1 · sağ ONE/OMEG 2).
    private var raySecimSirasi: CGFloat {
        switch activeActionSlot { case .left: return 0; case .center: return 1; case .right: return 2 }
    }
    /// Yuvanın kendi seçim rengi (sol ULTI amber · orta TAP cyan · sağ ONE/OMEG mor).
    private func raySecimRengi(_ yuva: Int) -> Color {
        switch yuva {
        case 0: return Color.brandAmber.opacity(0.30)
        case 1: return Color.brandCyan.opacity(0.30)
        default: return Color.brandPurple.opacity(0.32)
        }
    }
    /// #456 (TF 2017 son tarama 9 b6dfcdc5): #447'nin TEK kayan gösterge kapsülü rayın arka katmanındaydı. Çekirdeğe her
    /// dokunuş ULTI penceresini açar (`LFAStore.openUltimateWindow`, 1,9 sn); pencere açılınca gösterge TAP → ULTI, 1,9 sn
    /// sonra kapanınca ULTI → TAP kayar. Kayarken amber kapsül iki hapın arasından geçip DOKUN SALDIR'ın üstüne biniyordu
    /// (tarama 9'un üç karesi: dokunuştan ≈ 1–2 sn sonra = pencerenin kapanış kayması). Ayrıca katman basılı hapın
    /// `LFAPressStyle` ölçeğini almıyordu (hap küçülür, gösterge tam boy).
    /// Şimdi her hap KENDİ zeminini çizer (cam + gösterge), zemin hapın kapsülüne KIRPILIR ve hapın etiketinin içindedir:
    /// gösterge yine yuvadan yuvaya KAYAR (yer `(sıra − yuva) × (w + g)`, yay animasyonu), ama her hap kayan göstergeyi
    /// yalnız kendi kapsülünde ve kendi renginde gösterir — ışık hiçbir anda komşu hapa çizilmez; basılınca zemin hapla
    /// aynı ölçek ve aynı animasyonla küçülür.
    private func rayHapZemini(_ yuva: Int) -> some View {
        let w = normalizeWidth(Self.rayHapGenislik)
        let h = normalizeWidth(Self.rayHapBoyu)
        let g = normalizeWidth(Self.rayHapAraligi)
        return ZStack {
            Capsule().fill(.ultraThinMaterial)
            Capsule().fill(raySecimRengi(yuva))
                .frame(width: w, height: h)
                // #457 denetim (alfa): uzaklık bir yuvaya sınırlı — ULTI ↔ ONE/OMEG (iki yuva) sıçramasında varış göstergesi
                // komşu yuva kadar yakından (w + g) kayarak girer; «hiç gösterge yok» anı ≈ 111 ms → komşu geçişi kadar.
                .offset(x: min(max(raySecimSirasi - CGFloat(yuva), -1), 1) * (w + g))
                .animation(RDLMotion.honest(.spring(response: 0.42, dampingFraction: 0.78)), value: activeActionSlot)
                // LFA-RAY-GECIS (#457, denetci-3 ara kare d3b-…-c-1845ms): ULTI kapanınca hapın yazısı pasif renge ANINDA
                // geçer (`.animation(nil, value: canUltimate)`), ama giden göstergesi 0,42 sn yazının altında kalıyordu →
                // pasif amber alt yazı yarı saydam amberin üstünde 3,6:1 (ONE/OMEG penceresi kapanırken aynı kök).
                // Gösterge yalnız SEÇİLİ yuvanın hapında görünür; görünürlük yazı rengiyle AYNI karede, animasyonsuz değişir
                // (aynı transaction). Kayma korunur: gösterge varış hapına yay ile kayarak girer. Son durumlar aynı.
                .opacity(raySecimSirasi == CGFloat(yuva) ? 1 : 0)
                .animation(nil, value: activeActionSlot)
        }
        .frame(width: w, height: h)
        .clipShape(Capsule())
        .allowsHitTesting(false)
    }
    // LFA-RAY-ULTI-MUREKKEP:BAS
    /// #456 denetim (denetci-3 RET, alfa kararı a): ULTI penceresi açıkken (1,9 sn) hapın zemini açık altın camdı
    /// (amber %30 gösterge + cam + parıltı süpürmesi) ve üstündeki BEYAZ ad / alt yazı 2,2–2,8:1 kalıyordu; zemin
    /// pikselleri koyu altından (L ≈ 0,08) kreme (L ≈ 0,47) uzandığı için tek bir mürekkep her noktada ≥ 4,5 olamıyordu.
    /// M0'ın altın yüzey dili (`background: var(--amber); color: #412402` — altın DOLGU üstü KOYU mürekkep): ULTI açıkken
    /// hap OPAK amber dolgu alır (renk aynı `brandAmber`, yalnız %30 cam yerine tam dolgu) ve yazı + ikon koyu mürekkebe
    /// geçer (`inkOnGold` #020E14). Dolgu ve mürekkep AYNI koşula (`canUltimate`) bağlı ve ANİMASYONSUZ geçer: ara karede
    /// koyu yazı koyu camın üstünde kalmaz. Açık temalarda amber koyuysa (Simple/Focus `4A4A4A`) mürekkep `rdlVurguUstu` (FFFFFF).
    static func goreliParlaklik(hex: String) -> Double {
        let s = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        guard s.count == 6, let v = UInt32(s, radix: 16) else { return 0 }
        func lin(_ c: UInt32) -> Double { let x = Double(c) / 255; return x <= 0.04045 ? x / 12.92 : pow((x + 0.055) / 1.055, 2.4) }
        return 0.2126 * lin(v >> 16 & 0xFF) + 0.7152 * lin(v >> 8 & 0xFF) + 0.0722 * lin(v & 0xFF)
    }
    /// İki hex'in doğrusal karışımı (oran 0 → a, 1 → b), "RRGGBB".
    static func karisim(_ a: String, _ b: String, _ oran: Double) -> String {
        func kanal(_ s: String, _ k: Int) -> Double {
            let h = s.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
            guard h.count == 6, let v = UInt32(h, radix: 16) else { return 0 }
            return Double(v >> UInt32(16 - 8 * k) & 0xFF)
        }
        return (0..<3).map { String(format: "%02X", Int((kanal(a, $0) * (1 - oran) + kanal(b, $0) * oran).rounded())) }.joined()
    }
    /// AÇIK HAP (zincir penceresi açık: ULTI `canUltimate`, ONE/OMEG `canOmegatsu`): opak dolgu + mürekkep, ad ve alt
    /// yazı her noktada ≥ 4,5:1. Dolgu kimlik rengidir; parlaklığı L ≥ 0,30 ise olduğu gibi kalır ve mürekkep koyu
    /// `inkOnGold` (Pro amber F59E0B L 0,45 → 9,2:1). Koyuysa (L ≤ 0,12; Simple/Focus 4A4A4A / 3A3A3A) mürekkep tema rolü
    /// `rdlVurguUstu`. Arada kalan renk (Pro menekşe 8B5CF6, L 0,18: beyaz 4,6 · koyu 4,2 — parıltı süpürmesiyle ikisi de
    /// düşer) temanın metin rengine doğru açılır (M0 `--violet` #A78BFA, Pro 8B5CF6'dan açık) ta ki L ≥ 0,30 olana dek;
    /// mürekkep koyu. Parıltı (plusLighter) zemini yalnız AÇAR → koyu mürekkebin oranı yalnız yükselir.
    static func acikHap(_ hex: String) -> (dolgu: Color, murekkep: Color) {
        let l = goreliParlaklik(hex: hex)
        if l >= 0.30 { return (Color(hex: hex), Color.inkOnGold) }
        let metin = TemaYonetici.palet.metin
        if l <= 0.12 || goreliParlaklik(hex: metin) <= l { return (Color(hex: hex), Color.rdlVurguUstu) }
        var oran = 0.0
        while oran < 1, goreliParlaklik(hex: karisim(hex, metin, oran)) < 0.30 { oran += 0.05 }
        return (Color(hex: karisim(hex, metin, min(oran, 1))), Color.inkOnGold)
    }
    static var ultiAcik: (dolgu: Color, murekkep: Color) { acikHap(Color.brandAmberHex) }
    static var oneAcik: (dolgu: Color, murekkep: Color) { acikHap(Color.brandPurpleHex) }
    // LFA-RAY-ULTI-MUREKKEP:SON
    // LFA-RAY-SECIM:SON

    /// X60-548b — LFA ray düğmelerinin yazı rengi (ad + alt yazı, TEK kural).
    /// Pasif hâl kimlik rengini taşır ama okunur: renk METİN rolüne %45 karışır
    /// (koyu temada beyaza, açık temada mürekkebe — sabit `.white` açık temada
    /// kaybolurdu, `kor_beyaz_guard`). Ölçüm 18 Pro: ≥ 6,4:1. Pasiflik ikonun sönüklüğü ve kapsülün
    /// dolgusuzluğuyla söylenir, yazının okunmazlığıyla değil.
    /// #514 (x514 kare): pasif yazının karıştığı uç `rdlRayMurekkebi` — V'de metin #FFB000 olduğundan pasif ONE menekşesi
    /// amberle bulanıyordu (#C9A0FF + #FFB000), alt yazı kalıcı 4,41–4,54:1. Uç koyu temalarda beyaz (M0 seçili hap
    /// mürekkebi), Pro ve açık temalarda `rdlMetin` (bugünkü piksel). V ONE alt yazı 4,42 → 5,97 (model = kare ±0,02).
    private func lfaDugmeYazisi(_ tint: Color, active: Bool) -> Color {
        active ? tint.opacity(0.95) : tint.mixCompat(with: Color.rdlRayMurekkebi, by: 0.45)
    }

    /// 2026-05-05 — User thesis (quitter gratitude) entegre: gerçek zihin
    /// eğitimi felsefesi → "bırakma, sor; bırakanlara teşekkür et, ama
    /// onlardan değilsin." Apple tone-safe (gratitude + self-direction).
    ///
    /// ══ K4 HÜKMÜ (2026-08-12) — KOÇ HAVUZU EN-KANONİKTİR ══════════════
    /// Koç USTANIN SESİDİR; `MantraVault.swift:42-48`in mühürlü kararıyla
    /// aynı sınıftır ("kazanılmış mantralar BİLEREK çevrilmez") ve doktrinin
    /// kanonik formu İngilizcedir ("It is going to hurt more.").
    ///
    /// Asıl kırık çeviri eksikliği DEĞİL, KARIŞIKLIKTI: havuzlarda 11 Türkçe
    /// dize vardı ve ÇOĞUNUN AYNI HAVUZDA İNGİLİZCE İKİZİ BULUNUYORDU
    /// ("RAHAT = KAYBETMEK." ↔ "COMFORT = LOSS."). Rastgele seçim yüzünden
    /// her oyuncu — dil ayarından BAĞIMSIZ olarak — oyunun kalbinde karışık
    /// dil görüyordu. Bu, `13-esikler`in "tutarsızlık metin çalışırken güveni
    /// aşağı çeker" kuralının canlı ihlali ve `TermsOfUseSheet:7-9` emsaline
    /// göre bir App Review risk sınıfıydı.
    ///
    /// Yapılan iş çeviri değil TEKİLLEŞTİRME oldu:
    ///   • ikizi olan 8 TR dize SİLİNDİ (havuz küçüldü, kalitesi arttı)
    ///   • ikizsiz 2 dize EN yazıldı ("BENİ DİNLE."→"LISTEN TO ME.",
    ///     "BIRAKMAYANLAR KAZANIR."→"THOSE WHO STAY, WIN.")
    ///   • tek karışık-dilli dize düzeldi ("rahat? loss."→"comfort? loss.")
    /// Bu dizeler [K] sınıfıdır: `Localizable.strings`e GİRMEZ.
    // i18n:[K] — koç havuzu, ustanın sesi EN-kanonik (K4 hükmü; Onay 288 G10 F3).
    private let coachIdlePrompts: [String] = [
        "ask. how?",
        "lock in.",
        "back in. how?",
        "where?",
        "i do not quit.",
        "different. ask.",
    ]

    /// Active prompts (combo > 0, periodik): tekrar sor, devam et.
    // i18n:[K] — koç havuzu, ustanın sesi EN-kanonik (K4 hükmü; Onay 288 G10 F3).
    private let coachActivePrompts: [String] = [
        "keep asking.",
        "again. how?",
        "ask once more.",
        "+ + +",
        "don't stop. ask.",
        "they quit. you don't.",
        "thank them. keep asking.",
        "different. ask again.",
    ]

    /// Hard prompts (random ~%18): rahat reddi, doktrin, quitter thesis.
    ///
    /// ══ V27 (2026-08-22) — HAVUZ DOKTRİN CÜMLESİDİR, KURAL KİTABI DEĞİL ═══
    /// KUSUR: bu havuz USTANIN SESİDİR (yukarıdaki K4 hükmü) ama iki elemanı
    /// doktrin cümlesi değil KURAL/EMİR biçimindeydi.
    ///
    /// NASIL GÖRÜNÜYORDU: tek tüketici `coachHardPrompts.randomElement()`
    /// (`coachTick`) — havuz rastgele okunuyor, hiçbir mekanik indekse
    /// bakmıyor. Yani oyuncu AYNI cümleyi iki ayrı çerçevede görüyordu:
    ///
    ///   • `RULE 1: IT WILL HURT MORE.` — kural-kitabı alıntısı ve eleman
    ///     0'ın (`IT WILL HURT MORE.`) İKİZİ. Aynı cümle bir kez çıplak
    ///     doktrin, bir kez "uyulacak madde" olarak çıkıyordu. Önek gitti,
    ///     CÜMLE KALDI → içerik kaybı SIFIR, çerçeve karışıklığı bitti.
    ///   • `LISTEN TO ME.` — saf dikkat emri; hiçbir mekanizmayı
    ///     isimlendirmiyor, oyuncuya bir dahaki sefere ne arayacağını
    ///     öğretmiyor. Kardeş havuz `coachOmegatsuPrompts` V10'da
    ///     (2026-08-17) tam bu sınıftan çıkarılmıştı (referans/24 §3.3:
    ///     "talimat ürünü anlatır, mekanizmayı anlatmaz"). İkiz ekran
    ///     kuralı: kardeşte kapatılan kusur burada yaşayamaz.
    ///
    /// NEDEN YERİNE YENİSİ YAZILMADI: ustanın sesine uydurma cümle eklemek
    /// zayıf-satır riskidir; ve bu sembolün KENDİ emsali küçültmedir — K4
    /// (2026-08-12) ikizi olan 8 dizeyi SİLMİŞ, "havuz küçüldü, kalitesi
    /// arttı" diye kaydetmişti. Havuz 13 → 11; kalan 11 doktrin cümlesi
    /// "şimdi dikkat et" işini zaten taşıyor.
    ///
    /// ⚠ LFA MEKANİĞİ DONUK: değişen yalnız COPY havuzudur. Tap zone /
    /// combo / drop / tören zamanlaması SIFIR etkilenir (tüketici rastgele).
    /// 🔒 Nöbet: `tools/numbers/koc_dili_guard.py` — bu satırların geri
    /// gelmesi kırmızı yanar. Nöbet YORUMLARI SÖKER: bu blok ve yukarıdaki
    /// K4 tarihçesi yasaklı literalleri ANLATIYOR, ihlal etmiyor.
    // i18n:[K] — koç havuzu, ustanın sesi EN-kanonik (K4 hükmü; Onay 288 G10 F3).
    private let coachHardPrompts: [String] = [
        "IT WILL HURT MORE.",
        "COMFORT = LOSS.",
        "YOU HAVE TO LOCK IN AGAIN.",
        "ASK. HOW?",
        "DO NOT QUIT.",
        "I AM DIFFERENT.",
        "QUITTERS BUILT YOUR PATH.",
        "THANK THEM. ASK AGAIN.",
        "THOSE WHO STAY, WIN.",
        "THEY QUIT. YOU ASK.",
        "SAY THANK YOU. KEEP GOING.",
    ]

    /// canUltimate açıldığı an — burn imperative.
    private let coachUltimatePrompts: [String] = [
        "LOCK IN. HOW?",
        "BURN. ASK AGAIN.",
        "AGAIN. NOW.",
        "BURN. DO NOT QUIT.",
        "ONE MORE. ASK.",
    ]

    /// canOmegatsu açıldığı an — chain demand.
    /// V10 (2026-08-17) — havuz TALİMAT veriyordu ("ASK. NOW.", "CHAIN. ASK.").
    /// referans/24 §3.3: talimat ürünü anlatır, mekanizmayı anlatmaz. Bu satırlar
    /// artık AÇILAN ŞEYİ isimlendiriyor — oyuncu neyin açıldığını öğrenirse
    /// bir dahaki sefere kendisi arar. "+ + +" KORUNUR (onaylı işaret).
    /// 🚫 OMEG pill'ine geri sayım halkası ASLA eklenmez (spec yasağı).
    private let coachOmegatsuPrompts: [String] = [
        "+ + +",
        "it is open.",
        "the window.",
        "the window. ask.",
    ]

    /// canOmegatsu false'a düştü — chain consume veya miss.
    private let coachOmegatsuConsumedPrompts: [String] = [
        "Chain completed. so how about you?",
        "hey. you. ?",
        "again. how?",
        "comfort? loss.",
        "they quit here. did you?",
        "thank them. ask once more.",
        "different. one more chain.",
    ]

    /// 2026-05-05 — Live APS HUD. User feedback: "limit hissediyorum, gerçek
    /// performans yansımıyor." 1s sliding window; her tap (Normal/Dash/Ultimate/
    /// Onegetsu/Omegatsu) timestamp push eder. 5Hz refresh → liveAPS canlı sayar.
    /// Memory stable: trim-on-insert + trim-on-tick.
    ///
    /// W8/BLOK A (2026-08-15) — REF-BOX: apsTaps + coachTapCounter hiçbir
    /// view tarafından OKUNMAZ (ekrana giden tek değer liveAPS). @State'te
    /// tutulmaları her tap'te (30 APS'e kadar) TAM body invalidation
    /// üretiyordu — sıcak yolun en pahalı boşa yazımı. Sınıf kutusu SwiftUI
    /// gözleminin DIŞINDADIR: yazım bedava; liveAPS 0.2s tick'te değiştiyse
    /// yazılır (mevcut no-op guard aynen). Mekanik/semantik birebir aynı.
    @State private var tapScratch = LFATapScratch()
    @State private var liveAPS: Int = 0
    /// The Reader öğretisi — Omegatsu boss fazında bir kez parlar:
    /// "sayarsan limitini aşamazsın; saymayı bırak, saldır." Ayrık olay
    /// (faz başlangıcı) → tap-frequency animasyon yasağına girmez.
    @State private var showReaderMantra: Bool = false

    /// Görsel tur 3 (2026-08-10) — milestone/achievement kutlaması
    /// (AchievementCelebrationHost, MainTabView; backdrop yarı saydam) açıkken
    /// ambient metin katmanları (dojo mantrası + Reader koçluğu + score balonu)
    /// fade-out edilir: mantra metni overlay copy'sinin/glif kartının içinden
    /// geçiyor, TR "PUAN" çipi tamamı-EN overlay'in içinde okunuyordu. Overlay
    /// kapanınca geri gelir. SALT GÖRSEL KATMAN: ayrık overlay olayıyla sürülür
    /// (tap-frekans animasyon yasağına girmez), gesture/mekanik dokunuşu YOK.
    @State private var celebrationDimsAmbient: Bool = false

    // B8 — Dojo session ritüeli (Bushidō sahipleri; oturum başına bir kez).
    @State private var showDojoRitual: Bool = false
    @State private var dojoMantraText: String = ""
    private static var dojoRitualShownThisSession = false

    /// Dōjō karşılamasını sunar — ENGELLİYSE BAYRAĞA DOKUNMADAN erteler.
    ///
    /// DENETİM BULGUSU (2026-08-05, K2 kapısı açılınca doğdu): yepyeni oyuncu
    /// doğrudan LFA sekmesine iniyor ve Welcome Carousel ile ilk-açılış
    /// disclaimer'ı t≈0'da ekranı kaplıyor. Ritüel tek atışlık 1.2s gecikmeyle
    /// bunların ALTINDA ateşleniyordu: metin görünmüyor, ses carousel'in kendi
    /// sesinin üstüne biniyor ve oturumluk tek-atım bayrağı YANIYORDU. Yani
    /// K2'nin tam hedef kitlesi karşılamayı ilk oturumda hiç göremiyordu —
    /// karar tam da o kohort için alınmıştı. Kod tabanında bu zaten
    /// isimlendirilmiş bir hata sınıfı (CelebrationExclusion: "görünmez
    /// sunulup tek-atım bayrağını yakma").
    ///
    /// Çözüm: engel varken YENİDEN DENE, bayrağı yalnız GERÇEKTEN sunarken yak.
    /// Deneme sayısı sınırlı — engel hiç kalkmazsa sessizce vazgeçilir, çünkü
    /// karşılama bir borç değil bir jesttir; oyuncuyu kovalamaz.
    private func scheduleDojoRitual(attempt: Int, startedAt: Date = Date()) {
        // İ-02 (2026-08-14) — tavan SAYI değil SÜRE: 8 deneme ≈ 9 sn'ydi ve
        // ilk oturumun engel zinciri (disclaimer + carousel + coachmark)
        // çoğu zaman daha uzun sürüyor — jest tam hedef kitlesine yetişemeden
        // vazgeçiyordu. Bütçe ≈60 sn; engel sürerse yine sessizce vazgeçilir
        // (karşılama borç değil jesttir; oyuncu kovalanmaz).
        guard Date().timeIntervalSince(startedAt) < 60,
              !Self.dojoRitualShownThisSession else { return }

        DispatchQueue.main.asyncAfter(deadline: .now() + (attempt == 0 ? 1.2 : 1.0)) {
            guard !Self.dojoRitualShownThisSession else { return }

            // Sunulamaz durumdayız: bayrağa DOKUNMA, sonra tekrar bak.
            let blocked = lfaStore.omegatsuResult != nil
                || CelebrationExclusion.coachmarkActive
                || CelebrationExclusion.welcomeCarouselBlocking
                || disclaimerVM.showFirstLaunchModal
            if blocked {
                scheduleDojoRitual(attempt: attempt + 1, startedAt: startedAt)
                return
            }

            Self.dojoRitualShownThisSession = true
            // İ-12 — törenin görülme oranı İLK KEZ ölçülüyor (hedef >%80).
            FunnelTelemetry.shared.emit(.ceremonyShown, props: ["k": "dojo"])
            presentDojoRitual()
        }
    }

    private func presentDojoRitual() {
        // Köprü (MLBB Dalga 3) — ara sıra (~%22) LFA→CryptoMarket TRANSFER
        // satırı: dojo güvenli, dışarısı bedelli ("it will hurt more"). Bu,
        // Dalga 2 likidasyon ders satırının ("the dōjō was for this") giriş-
        // tarafı eşidir → duygusal kas-hafızası döngüsü. MantraVault
        // küratörlü KALIR (pool'a eklenmez); yalnız override.
        // K2 — bu satırlar artık YENİ oyuncuya da görünüyor, bu yüzden
        // sabit İngilizce metinden EN+TR anahtarlarına geçtiler.
        if Double.random(in: 0...1) < 0.22 {
            dojoMantraText = [
                AppLocale.t("lfa.dojo.bridge.1"),
                AppLocale.t("lfa.dojo.bridge.2"),
                AppLocale.t("lfa.dojo.bridge.3"),
            ].randomElement() ?? MantraVault.baseMantra
        } else {
            dojoMantraText = MantraVault.pool().randomElement() ?? MantraVault.baseMantra
        }
        // P8 — ritüel SESİ kuşanılan doktrinin davulunda (TETSU sahibi örs,
        // tempest fırtına).
        // K2 — fallback artık BUSHIDO taiko DEĞİL nötr mantra vuruşu:
        // kuşanmamış oyuncuya kazanılmamış bir hattın davulu çalınmaz.
        let ritualSting = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.sting ?? ActionSound.mantra
        SFXManager.shared.playEnhanced(ritualSting, haptic: .medium)
        // SAHNE GİRİŞ TÖRENİ — dünya (FocusChamberEnvironment) sting ile
        // AYNI anda IGNITE olur: "arena eğilir." Görsel + ses + title tek an.
        NotificationCenter.default.post(name: .doctrineArenaIgnite, object: nil)
        withAnimation(RDLMotion.honest(.spring(response: 0.32, dampingFraction: 0.75))) {
            showDojoRitual = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
            withAnimation(RDLMotion.honest(RDLMotion.arrive)) {
                showDojoRitual = false
            }
        }
    }

    /// 2026-05-05 — Omegatsu phase progress (3.7s). isOmegatsuTriggered=true
    /// gelince Date() set, isOmegatsuActive=false olunca clear. TimelineView
    /// ile soldan boşalan hairline strip.
    @State private var omegatsuStartedAt: Date? = nil

    /// 2026-05-05 — Diablo 3-style combo display. Tier crossings'te brief
    /// scale pop (1.0 → 1.18 → 1.0) trigger eder. Threshold geçişi büyük
    /// dopamin kaynağı; kullanıcı milestone hissi alır.
    @State private var comboTierPulse: CGFloat = 1.0
    @State private var lastComboTier: ComboTier = .idle

    /// Combo delta feedback artık merkez $+5 pop'una (DamageBurstEmitter →
    /// .realizePop) gider — eski floating combat text pool kaldırıldı.
    @State private var lastComboValue: Int = 0

    // 2026-07-24 — Sensei Memory. Usta bir ÖNCEKİ zirveyi hatırlar (oturumlar
    // arası HAFIZA). runningPeak = bu oturumun en yüksek combo'su (gerçek veri;
    // salt in-memory, per-tap disk yazımı YOK — onDisappear'da lfaPeakCombo'ya
    // flush). senseiRememberedPeak = session başında snapshot'lanan persisted
    // rekor, oturum boyu SABİT → 'last time' referansı. surpassRitualShown =
    // rekoru bu oturumda İLK KEZ geçince tetiklenen ritüel için tek-atış kilit.
    @State private var runningPeak: Int = 0
    @State private var senseiRememberedPeak: Int = 0
    @State private var surpassRitualShown: Bool = false
    // 20.30 (2026-09-05) — BU OTURUMUN zirvesi, rekorla TOHUMLANMAZ. `runningPeak`
    // Sensei Memory için rekorla başlar; telemetriye o gidince "peak" oturum
    // değil tüm-zaman rekoruydu (77/77 install'da hiç düşmüyordu, ≥1e8 rekorlu
    // cihazlarda 99999999'a donuyordu). Salt telemetri sayacı — mekanik/rekor/
    // ritüel bit-for-bit aynı; `lfaPeakCombo` yazıcısı eklenmedi.
    @State private var sessionPeak: Int = 0

    private let haptic = UIImpactFeedbackGenerator(style: .medium)
    private let heavyHaptic = UIImpactFeedbackGenerator(style: .heavy)

    /// LFA Omegatsu phase server-config sabit (lfa.config.ts OMEGATSU_PHASE_MS = 3700).
    private let omegatsuPhaseSeconds: Double = 3.7

    var body: some View {
        ZStack {
            if kademe >= 1 {   // X333 kademe 1 — sahnenin tamamı
                sahne
            } else {
                // X333 kademe 0 — nötr odanın taban rengi (`CryptoView` X256 ile aynı taban).
                Color.rdlDerinlik
                    .ignoresSafeArea()
            }   // X333 kademe 1
        }
        // Taban karesinde de: yatay sekme kaydırması kapalı, sistem gezinme çubuğu gizli (`sahne` ile aynı).
        .preference(key: DisableTabSwipeKey.self, value: true)
        .toolbar(.hidden, for: .navigationBar)
        // X333 — HAZIR SİNYALİ (yönlendiricinin perde sözleşmesi, `MainFlowRouter.triggerNavLoading`): itilen öteki
        // ekranlar bunu `.pageTitle` ile verir (`PageTitleModifier`); bu sayfa başlığı elle yazdığı için vermiyordu →
        // sayfa İTİLDİĞİNDE 120 ms'lik süre doluyor, yükleme perdesi kurulmuş sahneyi örtüyordu (kayıt:
        // `TF-2017-kanit/x333-hiz/OLCUM.md` § 8). Sinyal KÖKTE (taban karesiyle aynı turda): `sahne`nin
        // `.onAppear`ı bir tur sonra koşar, ilk tur 120 ms'yi aşarsa perde bir kare yanıp sönerdi.
        .onAppear { router.dismissNavLoading() }
        // X333 — kademeli kuruluş bir kez başlar (sekmeye her dönüşte değil).
        .onAppear { if !kademeBasladi { kademeBasladi = true; kademeIlerlet() } }
    }

    /// Sahnenin tamamı ve bütün yaşam döngüsü (X333: gövdeden buraya, AYNEN).
    private var sahne: some View {
        ZStack {
            // LFA KALBİ görsel şölen (Ryu-skin): kuşandığın doktrin TÜM oyun
            // ortamını dramatik bir dünyaya çevirir (Still Dōjō / Storm / Forge).
            // Tap zone'un ALTINDA, hit-test kapalı, ambient — mekaniğe sıfır temas.
            // Kuşanılmamışsa nötr colorTabBar (mevcut görünüm).
            FocusChamberEnvironment(
                worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""),
                phase: lfaPhase,
                // Boss-Phase Time Dilation — GERÇEK 3.7s do-or-die penceresi
                // (isOmegatsuActive), "hazır bekleme"den (canOmegatsu) ayrı:
                // true iken dünya dilate olur (tünel vignette + halka çekimi + doygunluk).
                bossActive: lfaStore.isOmegatsuActive,
                // Anticipation (pre-fire "tutulan nefes"): Omegatsu bir tap uzakta
                // (canOmegatsu) AMA boss fazına GİRMEDEN önce (!isOmegatsuActive) —
                // bossActive'in DURING dilasyonundan ÖNCEki eksik BEFORE beat'i. Dünya
                // nefesini tutar (glow dimler + kadraj sıkışır); ateşlenince ya da
                // pencere kapanınca snap bırakır. COARSE pencere bayrağı (tap-frekansı
                // DEĞİL), LFA mekaniğine temassız.
                anticipating: lfaStore.canOmegatsu && !lfaStore.isOmegatsuActive,
                // V19 — varışın İLK beat'i ("önce ışık"). Düz Bool, reaktif
                // kaynak DEĞİL. Sıra struct'taki bildirim sırasına uyar
                // (derleyici bunu yakaladı: 'anticipating must precede floorLit').
                floorLit: floorLit,
                // TAP-DRIVEN — her tap/swipe: logo ring 2&3 yön çevirir + tap-hızıyla
                // İÇİNE girer (video animasyonu). Tetik .chwWarpPulse (triggerPump'ta
                // post; chamberFlash "dünya cevabı" emsali); tap-zone'a temassız.
                driveEnabled: true,
                // Kuşanmasız oyuncu düz colorTabBar DEĞİL nötr yaşayan oda görür
                // (motifsiz marka-cyan chamber) — dünya ilk saniyeden canlı.
                neutralWorld: true,
                // K28 · THE READER — zihin eğitimi SEANSININ ustası: koşu fazı
                // yükseldikçe usta yaklaşır. Zemin katmanında, hit-test kapalı,
                // a11y'de gizli — LFA mekaniğine SIFIR temas (tap zone dokunulmaz).
                readerPresence: true,
                // X60-548 — amblem hero karesinin merkezinde (V24 arka-duvar
                // yüksekliği SE'de ve Pro Max'te sayıdan farklı yere düşüyordu).
                emblemMerkezY: heroMerkezY,
                // X60-E (C16 · KARAR 16): resmi CH ve M0'da lentonun altı temiz bir
                // alan, lento katı bir sınır. Usta silinmez (eksiltme yok); kapüşon
                // tepesi lento çizgisinin 12 pt altından başlar — faz yaklaşmasındaki
                // en büyük kalkış (-10 pt) da lentoya değmez.
                readerUstY: lentoAltY.map { $0 + normalizeHeight(12) }
            )
            .ignoresSafeArea()
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { odaCercevesi = $0 }

            // 2026-06-11 — Tap zone full-screen. Multi-touch tap+swipe ekranın
            // tamamına yayılır; üzerine binen Button'lar (HeaderView, action
            // buttons) ZStack ordering + UIKit responder chain'i sebebiyle
            // kendi hit-region'larını korur. Kart görseli (gameArea) ve score
            // bubble `.allowsHitTesting(false)` — tap'i yutmasınlar. Yeni
            // gesture EKLENMEDİ; mevcut MultiTouchTapView'in frame'i büyüdü.
            MultiTouchTapView(
                maxTouches: 4,
                swipeThresholdPt: 30,
                onTap: {
                    lfaStore.sendNormal()
                    SFXManager.shared.playAttackThrottled(.lfaHit)
                    if SFXManager.shared.hapticEnabled { haptic.impactOccurred() }
                    triggerPump()
                    recordTap()
                },
                onSwipe: {
                    lfaStore.sendDash()
                    SFXManager.shared.playAttackThrottled(.lfaDash)
                    if SFXManager.shared.hapticEnabled { heavyHaptic.impactOccurred() }
                    triggerPump()
                    recordTap()
                }
            )
            .ignoresSafeArea()

            // B8 — Dojo session ritüeli: Bushidō sahibi oyuncuya seans başında
            // TEK taiko vuruşu + kazanılmış mantra (2.4s). Hit-test KAPALI,
            // omegatsu exclusion'a tabi, oturum başına bir kez, repeatForever yok.
            if showDojoRitual && lfaStore.omegatsuResult == nil {
                // P8 — ritüel kuşanılan doktrinin RENGİNDE (bushido altın /
                // tempest cyan / tetsu turuncu); eskiden TETSU sahibi de altın
                // alıyordu. Statik, hit-test kapalı — gameplay/tap zone dışı.
                let wornSet = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")
                // K2 — fallback artık BUSHIDO altını (D9A441) DEĞİL nötr marka
                // rengi: kuşanmamış oyuncuya kazanılmamış bir hattın rengi
                // giydirilmez. Unvan satırı zaten koşullu, kimliksizde çıkmaz.
                let ritualAccent: Color = wornSet?.accent ?? Color.brandCyan
                VStack(spacing: normalizeHeight(6)) {
                    Text(AppLocale.t("lfa.dojo.ritualTitle"))
                        .foregroundStyle(ritualAccent.opacity(0.9))
                        .rdlYazi(.bolum)
                    // TANINMA ANI — kuşandığın kazanılmış unvan (STILL HAND /
                    // STORMBORN / UNBROKEN); dünya seni adınla selamlar.
                    if let wornSet {
                        Text(wornSet.title)
                            .font(.monoOlcekli(normalize(32), relativeTo: .largeTitle, weight: .black))
                            .foregroundStyle(ritualAccent)
                            .tracking(3)
                            .shadow(color: ritualAccent.opacity(0.55), radius: normalize(14))
                            .padding(.top, normalizeHeight(2))
                    }
                    Text(dojoMantraText)
                        .font(.monoOlcekli(normalize(14), relativeTo: .headline, weight: .bold))
                        .foregroundStyle(Color.ensoKagit)
                        .tracking(1)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, normalizeWidth(24))
                        .padding(.top, normalizeHeight(2))
                }
                .allowsHitTesting(false)
                // Görsel tur 3 (2026-08-10) — kutlama overlay'i açıkken sön.
                .opacity(celebrationDimsAmbient ? 0 : 1)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                .offset(y: -normalizeHeight(150))
                .transition(reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 1.08)))
                .zIndex(49)
            }

            // The Reader mantra — boss fazı koçluğu. Hit-test KAPALI (tap zone'u
            // asla yutmaz); omegatsuResult açıkken gizli (overlay exclusion kuralı).
            if showReaderMantra && lfaStore.omegatsuResult == nil {
                VStack(spacing: normalizeHeight(4)) {
                    Text(AppLocale.t("lfa.mantra.line1"))
                        .font(.system(size: normalize(24), weight: .black, design: .monospaced))
                        .foregroundStyle(Color.rdlMetin)
                        .tracking(3)
                    Text(AppLocale.t("lfa.mantra.line2"))
                        .font(.system(size: normalize(32), weight: .black, design: .monospaced))
                        .foregroundStyle(Color.brandPurple)
                        .tracking(3)
                }
                .allowsHitTesting(false)
                // Görsel tur 3 (2026-08-10) — kutlama overlay'i açıkken sön.
                .opacity(celebrationDimsAmbient ? 0 : 1)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                .offset(y: -normalizeHeight(120))
                .transition(reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 1.15)))
                .zIndex(50)
            }

            VStack(spacing: 0) {
                // Top-Navigator (Button hit-region'ları default true; tap zone'a düşmez)
                // SK kabuğunda kök ekran KENDİ üst çubuğunu çizmez (A8, sk-gezinme
                // 2026-09-26): Dōjō'da üç üst çubuk vardı. `SKUstBar` aynı bilgiyi
                // + canlılık noktasını + tur tekrar düğmesini taşır. İtilen
                // LFAPlayView (çekmece › LFA) bayrağı almaz, başlığıyla gelir.
                if !skKabukIcinde {
                    // X60-548c — ⓘ artık HeaderView'in KENDİ yuvasında (547 B1):
                    // bindirme bandı daraltmıyor, ⓘ seri diliminin/chevron'un
                    // üstüne biniyordu. Pro/Terminal/Streak/Forge ile aynı yol.
                    HeaderView(showsCounts: false, avatarUrl: authVM.user?.avatarUrl ?? "", replay: .lfaPlay)
                        // ↑ R0 MUTE: LFA zinciri bir PERFORMANS penceresidir (P1).
                        // Online rakamı burada bir karar üretmez, yalnız göz kırpar.
                }

                // Sticky LFA mode select header.
                // K1 (Adım 1) — EL KİTABI KAPISI: showTutorial (:24) tanımlı ve
                // sheet bağlıydı (:463) ama HİÇBİR yer true yapmıyordu — oyunun
                // en dolu anlatımı kalp ekranından AÇILAMIYORDU (3 dokunuş + 2
                // sheet derindeki ikinci kapı — LFAMode.information — açık
                // kalır: bir el kitabı, iki kapı). Glif AYRIŞIR: header'daki
                // ⓘ = "turu tekrar göster" (uzamsal), 📖 = "el kitabı"
                // (sayılar, pencereler, merdiven) — iki özdeş ⓘ 40pt arayla
                // dururken hangisinin ne olduğu bilinemezdi. Overlay deseni
                // :412-415 ile birebir; chamber DIŞI, gesture eklenmez.
                LFAModeStickyHeader(currentMode: .core, chrome: .lintel)
                    // X60-E (C16) — usta bu çizgiden asılır (ölçü; çizime dokunmaz).
                    .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { lentoAltY = $0 }
                    .overlay(alignment: .trailing) {
                        RDLInfoButton(
                            systemName: "text.book.closed",
                            accessibility: AppLocale.t("lfa.manual.a11y")
                        ) { showTutorial = true }
                        .padding(.trailing, normalizeWidth(24))
                    }

                // X60-548b (G3) — ARTAN YÜKSEKLİK İKİYE BÖLÜNÜR. Hero karesi
                // üste yapışıktı; 18 Pro'da hero ile ray arasında ~200 pt boş
                // bant kalıyordu (kare: X60-548-kare/once/L-tr-sabit.png).
                // Bu boşluk hero'nun ÜSTÜNE ve ALTINA eşit dağılır: hero dikey
                // olarak lento ile ray arasının ortasında durur. SE'de artan
                // yer ~0 → yerleşim değişmez. Amblem hero merkezini ölçtüğü
                // için halkalar kendiliğinden birlikte iner.
                Spacer(minLength: 0)

                // Kart görseli — chamber bg + combo display. Hit-test off;
                // boş alanlar altındaki MultiTouchTapView'e tap'i geçirir.
                gameArea
                    // V19 — İKİNCİ beat: "sen". `gameArea` ZATEN hit-test kapalı,
                    // yani bu salt görsel; tap yüzeyi etkilenmez.
                    .opacity(heroSettled ? 1 : 0)
                    .offset(y: heroSettled || reduceMotion ? 0 : normalizeHeight(10))
                    .allowsHitTesting(false)
                    .aspectRatio(1, contentMode: .fit)
                    // X60-548 — amblem merkezi buradan ölçülür (offset ölçüye
                    // girmez: varış kaymasında halkalar zıplamaz).
                    .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).midY } action: { heroMerkezY = $0 }
                    // Ayarlardan "Ambient World" kapalıysa volumetrik aura render edilmez.
                    // V23(a) (2026-08-17) — DIŞ KAPI KALDIRILDI. Eskiden AURANIN
                    // TAMAMI `ambientOn`a bağlıydı: ayar kapatılınca sayının KENDİ
                    // IŞIK KAYNAĞI yok oluyor, 72pt hero DÜZ METNE düşüyor ve
                    // oyuncunun kendi dokunuşunun görsel cevabı (L3 tap flash)
                    // SÖNÜYORDU. Oysa panel "Ambient World" (İDLE HAREKET) diyor,
                    // "ışıksız oda" DEMİYOR — kapı sözünden fazlasını alıyordu.
                    // Ayrım artık auranın İÇİNDE: statik çekirdek + tap flash her
                    // zaman; yalnız NEFES TERİMİ ve L1 skirt ambient'e bağlı.
                    .background { focusChamberAura }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(4))
                    .coachmarkAnchor("lfa.game")

                // Score balonu — kart altında, hit-test off.
                // Görsel tur 3 (2026-08-10) — kutlama overlay'i açıkken sön:
                // TR "PUAN" (Text("SCORE") lokalizasyonu) çipi tamamı-EN
                // milestone overlay'inin gövdesinde okunuyordu. Etiket HXP
                // YAPILMAZ — bu değer LFA skorudur, Highway Pass HXP'si değil;
                // yanlış birim basmak dürüstlük ihlali olur.
                scoreBubble
                    .allowsHitTesting(false)
                    .opacity(celebrationDimsAmbient ? 0 : 1)
                    // X60-548b — balonun yeri SIFIRDA da ayrılır: hero artık
                    // dikey ortalı, balon ilk puanla doğunca hero ve halkalar
                    // ZIPLAMAZ (yer ayrılmasa ortalama yarı yüksekliği kaydırırdı).
                    .frame(minHeight: normalizeHeight(36))
                    .padding(.top, normalizeHeight(8))

                Spacer(minLength: 0)

                // Action buttons — kart dışında, alt kısımda. Button hit-region korunur.
                actionButtons
                    // V19 — ÜÇÜNCÜ beat: "araçların". Butonlar opacity-0 iken de
                    // hit-test'e AÇIK kalır → varış bir dokunuşu YEMEZ.
                    .opacity(railIn ? 1 : 0)
                    .offset(y: railIn || reduceMotion ? 0 : normalizeHeight(10))
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(8))
                    // X97 #1 (X76 defter A): SK'nin yüzen kapsülü rayın altını örtüyordu (ray dibi 803,6 ↔
                    // kapsül üstü 795, «BURN COMBO» alt yazısı kesik). Classic aynen (native çubuk).
                    // X258: SK'de kapsülün payını kabuk verir (`SKAltPay` = `ortuPayi`); burada ikinci kez eklenmez.
                    .padding(.bottom, (skKabukIcinde || skItilenEkran) ? 0 : normalizeHeight(40))
            }

            // Slash FX overlay
            LFASlashOverlay()
                .allowsHitTesting(false)

            // Omegatsu result overlay + ItemDropPopup global — LFAOmegatsuResultHost MainTabView'da
        }
        // 2026-06-11 — Parent MainTabView'in yatay tab swipe gesture'ını kapat.
        // Tap zone full-screen olduğu için yanlışlıkla yatay swipe → tab değişimi
        // oyuncuyu yoldan çıkartıyordu. PreferenceKey upward flow → MainTabView
        // root onPreferenceChange ile guard ekledi.
        .preference(key: DisableTabSwipeKey.self, value: true)
        // Görsel tur 3 (2026-08-10) — kutlama overlay'i aktifken ambient metin
        // katmanları söner, kapanınca geri gelir. Ayrık overlay olayı (sunum/
        // kapanış) — tap-frekans animasyon yasağına girmez; gesture eklenmedi.
        // ═══ 20.40 · DÜŞEN VURUŞ SÖYLENİR ═══════════════════════════
        //
        // 🔴 KUSUR: bağlantı kopukken atılan vuruşlar kuyrukta birikir; 25 s'yi
        // aşanlar sunucunun bayatlık kapısını geçemeyeceği için ELENİR. Düşüş
        // meşru olabilir — ama Release'de tek iz `qd` sayacıydı ve o sayaç
        // yalnız TELEMETRİYE gidiyordu. Oyuncu "acaba saydı mı?" diye kalıyordu.
        // Kaybın kendisi değil, kaybın GİZLİ olması kusurdur (F20'nin tanımı).
        //
        // ⚠ TON: bu bir kutlama DEĞİL, bir BEYAN. `.loss` tonu, `.silent` ses
        // (kayıp anına ses eklemek onu olay yapar), `.subtle` büyüklük.
        // Suçlama yok, aciliyet yok, "tekrar dene" yok — yalnız OLAN ŞEY.
        .onReceive(RealTimeCenter.shared.lfaOutboxDrops) { dusen in
            NotificationCenter.default.post(
                name: .realizePop,
                object: RealizePayload(
                    heroText: AppLocale.plural("lfa.outbox.dropped", dusen),
                    magnitude: .subtle,
                    tone: .loss,
                    accent: Color.rdlSolukAcik,
                    sound: .silent
                )
            )
        }
        .onReceive(NotificationCenter.default.publisher(for: .achievementCelebrationBegan)) { _ in
            withAnimation(RDLMotion.honest(RDLMotion.reveal)) { celebrationDimsAmbient = true }
        }
        .onReceive(NotificationCenter.default.publisher(for: .achievementCelebrationEnded)) { _ in
            withAnimation(RDLMotion.honest(RDLMotion.settle)) { celebrationDimsAmbient = false }
        }
        // Custom HeaderView üstte kendi chrome'unu çiziyor — system nav bar gizlenir.
        // Bu olmazsa push'lanan LFAPlayView'ın üstünde NavigationStack'in default back chevron'u
        // + transparent toolbar kalıyor ve StreakHubView'a dönünce "black screen with chevron"
        // buglı görüntüsü ortaya çıkıyor.
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showTutorial) {
            // K1 — dosyadaki diğer sheet'lerle aynı sunum dili (detent +
            // sürükleme göstergesi + doktrin atmosferi); çıplak sheet kalmaz.
            LFATutorialView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationBackground { DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")) }
        }
        .onAppear {
            haptic.prepare()
            heavyHaptic.prepare()
            // SAHNE VARIŞI — "bir yere geldim" bir SIRALAMADIR: önce ışık,
            // sonra sen, sonra araçların. Aynı anda gelirse hiçbiri gelmemiş
            // olur. Üçü de TEK ATIŞ (repeatForever YOK).
            withAnimation(RDLMotion.honest(RDLMotion.settle)) { floorLit = true }
            withAnimation(RDLMotion.honest(.spring(response: 0.45, dampingFraction: 0.85))?.delay(0.12)) { heroSettled = true }
            withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.28)) { railIn = true }
            // K2 — kalıcı isimlendirme bayrakları @State'e bir kez tohumlanır
            // (tap yolunda AppStorage okuması yasak).
            apsNamed = apsNamedStored
            tierNamed = tierNamedStored

            // ÖLÇÜM (2026-08-06) — oyunun KALBİ bugüne dek sıfır olay
            // yayınlıyordu: taksonomi `lfa_session_start/end`'i ilan ediyor,
            // kodda tek çağrı yoktu. Tek imperatif satır; yeni gesture YOK,
            // tap-frekansına bağlı state YOK, sayı/oran/formül/eşik/süre
            // DONUK. LFA-FREEZE korunur: olay yayınlamak mekaniği değiştirmez.
            FunnelTelemetry.shared.lfaSessionStart()

            // B8 — Dojo ritüeli: seans başında TEK vuruş + mantra
            // ("davul günde bir kez vurulur").
            //
            // K2 (2026-08-05, The Reader kararı) — kimlik hattı sahipliği ARTIK
            // ŞART DEĞİL. Neden: kazanılmışlık kapıdan İSİM törenine taşındı —
            // kapı bedava, isim kazanılıyor. Eski `guard ownsIdentityLine` ile
            // yeni oyuncu dōjō'ya girdiğinde oda onu hiç selamlamıyordu
            // ("özel değilim" okuması). Kazanılmışlık farkı KORUNUR: unvan
            // satırı yalnız kuşananda çıkar, renk ve sting nötrdür, dünya daha
            // düşük genlikte eğilir (FocusChamberEnvironment.igniteInvestiture).
            if !Self.dojoRitualShownThisSession {
                scheduleDojoRitual(attempt: 0)
            }
            // resetGame() KALDIRILDI — LFA 7/24 aktif, combo sunucuda kalıcı.
            // Sayfa açıldığında combo sıfırlanmamalı.

            // 2026-05-05 — D3 burst spawn baseline. Sayfa açılışında mevcut
            // combo değerini lastComboValue'a kayıt et ki ilk state_update'te
            // false-positive massive burst tetiklenmesin.
            lastComboValue = Int(lfaStore.rawCombo) ?? 0
            lastComboTier = ComboTier.forCombo(lastComboValue)

            // Sensei Memory — persisted zirve rekorunu bu oturumun SABİT
            // hafızasına al (gerçek veri: kaydedilmiş en yüksek combo). runningPeak
            // mevcut combo ile rekorun max'ından başlar → rekor asla düşmez.
            // surpassRitualShown: zaten rekorun ÜSTÜNDE girildiyse (combo persist
            // etti) bu oturumda 'geçmedin' → ritüeli bastır (anlatı-bütünlüğü).
            senseiRememberedPeak = UserDefaults.standard.integer(forKey: "lfaPeakCombo")
            runningPeak = max(lastComboValue, senseiRememberedPeak)
            sessionPeak = lastComboValue  // 20.30 — oturum zirvesi girişteki combodan başlar, rekordan değil
            surpassRitualShown = lastComboValue > senseiRememberedPeak

            if lfaStore.items.isEmpty {
                lfaVM.getLfaItems {
                    lfaStore.setItems(lfaVM.items)
                }
            }
            // Plan §59 — Page title sol-üst Top-Navigator'un yukarısında.
            router.pageTitle = "LFA Play"

            // Focus chamber breaths — opacity-only, GPU compositor, main
            // thread cost ≈ 0. iPhone Air 120Hz ProMotion bütçesinde.
            // PERF: chamberBreath ÖLÜ repeatForever kaldırıldı (hiçbir view okumuyordu
            // — silinen chamberBorderOpacity kullanıyordu). glowBreath aura'da yaşar.
            // DALGA 4 — ambient kapıları: EffectsSettings.ambientOn kapalı /
            // ReduceMotion / LowPower iken idle nefes HİÇ BAŞLAMAZ (baseline
            // statik değerde kalır — görsel dinlenme hâli; oyun mekaniğine
            // ve tap zone'a SIFIR temas). Açıkken davranış birebir eski.
            if AmbientGate.legacyLoopAllowed {
                withAnimation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true)) {
                    glowBreath = 0.22
                }
                withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) {
                    idleSubtitleBreath = 0.85
                }
            }

            // Coach welcome — sayfa açılır açılmaz davet.
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                showCoachPrompt("ask. how?", intensity: .medium, holdSec: 3.0)
            }

            // Bağlamsal tutorial — ilk LFA girişinde coachmark turu.
            // Gate: first-launch disclaimer kapalı + omegatsu modal yok.
            if !disclaimerVM.showFirstLaunchModal && lfaStore.omegatsuResult == nil {
                coachmark.startIfNeeded(.lfaPlay)
            }
        }
        // LFA varsayılan tab ise disclaimer modal'ı arkasında açılır; modal
        // kapanınca (onAppear gate'i o an false'tu) turu yeniden dene.
        .onChange(of: disclaimerVM.showFirstLaunchModal) { _, showing in
            if !showing && lfaStore.omegatsuResult == nil {
                coachmark.startIfNeeded(.lfaPlay)
            }
        }
        .onDisappear {
            // RDL §animation lifecycle (2026-05-10) — Performance bütçesi
            // koruma: 3 `repeatForever` breath animation view kaybolduğunda
            // baseline'a snap (no-animation transaction). Yoksa SwiftUI loop
            // state'i view ağacında survive ediyor, hızlı tab geçişlerinde
            // ghost loop'lar birikip 120Hz ProMotion bütçesini düşürüyor.
            // Sensei Memory flush — bu oturumun zirvesi kalıcı rekoru geçtiyse
            // yaz (birikim). Salt çıkışta; per-tap disk yazımı yok.
            if runningPeak > UserDefaults.standard.integer(forKey: "lfaPeakCombo") {
                UserDefaults.standard.set(runningPeak, forKey: "lfaPeakCombo")
            }
            // Oturum ÖZETİ — TEK olay, toplu props (süre / tap / zirve).
            // Tap başına olay YASAK (120 Hz / 8.33 ms bütçesi): sayaç zaten
            // bellekte tutuluyor, burada yalnız okunuyor. Yan etkisiz.
            // 20.30 — oturum zirvesi (`sessionPeak`) ve rekor (`runningPeak`) AYRI;
            // zarf v2 kırpma yerine sınıflar (ComboTier).
            FunnelTelemetry.shared.lfaSessionEnd(sessionPeak: sessionPeak, record: runningPeak)
            var snap = Transaction()
            snap.disablesAnimations = true
            withTransaction(snap) {
                glowBreath = 0.10
                idleSubtitleBreath = 0.45
                tierRing = 0
                comboTierPulse = 1.0
                // V19 ZORUNLU CLEANUP — hızlı tab geçişinde YARIM KADANS
                // kalmasın (S15: LFA ↔ Activity 10 kez geçiş → ghost yok).
                floorLit = false
                heroSettled = false
                railIn = false
            }
        }
        .onReceive(coachTimer) { _ in
            // Coach tick — idle/active rotasyon + %18 hard. Chain window
            // event'leri onChange handler'larında explicit fire.
            coachTick()

            // Active → idle düşüşü (combo loss): "where?" tipi soru.
            let nowPositive = lfaStore.rawCombo != "0"
            if coachLastComboPositive && !nowPositive {
                // V9 (2026-08-17) — combo ERİDİĞİ an bir KAYIP anıdır. "where?"
                // suçlar (.hard); doktrinin cevabı davet eder. Yumuşak ton +
                // daha uzun tutuş: acı zaten var, ses onu artırmaz.
                showCoachPrompt("again. how?", intensity: .soft, holdSec: 3.0)
            }
            coachLastComboPositive = nowPositive
        }
        // Plan §29.2 — surface the chain windows with a one-time label
        // the very first time each opens. Disappears after 2 s and never
        // returns once flagged.
        // 2026-05-05 — APS HUD 5Hz refresh. Sliding 1s window decay'i için
        // periyodik tick gerek; recordTap insert anında trim yapar ama tap
        // dururken liveAPS'i 0'a indirecek event olmaz → bu Timer onu yapar.
        .onReceive(apsTimer) { _ in
            refreshAPS()
        }
        // 2026-05-05 — Omegatsu phase progress strip start time. Server
        // isOmegatsuTriggered=true gönderince start; isOmegatsuActive=false
        // dönünce clear (3.7s sonra).
        .onChange(of: lfaStore.isOmegatsuTriggered) { _, triggered in
            if triggered { omegatsuStartedAt = Date() }
        }
        .onChange(of: lfaStore.isOmegatsuActive) { _, active in
            if !active { omegatsuStartedAt = nil }
            // The Reader mantra — boss fazı açılışında bir kez (2.2s).
            if active {
                SFXManager.shared.playEnhanced(ActionSound.mantra)
                withAnimation(RDLMotion.honest(.spring(response: 0.28, dampingFraction: 0.7))) {
                    showReaderMantra = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                    withAnimation(RDLMotion.honest(RDLMotion.arrive)) {
                        showReaderMantra = false
                    }
                }
            }
        }
        // 2026-05-05 — D3-style combo tier crossing + Floating Combat Text spawn.
        // Her rawCombo değişiminde delta hesaplanır; delta > 0 ise burst spawn.
        // Tier crossing pulse'u ayrıca tetiklenir (milestone celebration).
        .onChange(of: lfaStore.rawCombo) { _, newValue in
            let v = Int(newValue) ?? 0
            let delta = v - lastComboValue
            lastComboValue = v
            let didBanner = handleComboTierChange(newTier: ComboTier.forCombo(v))
            // Tier bannerı postlandıysa o frame'in tap-pop'unu ATLA — ikisi aynı
            // tek-slot RealizePopHost'a aynı runloop'ta yazılınca coalesce olup
            // banner hiç render olmuyordu (denetim: medium). Banner o anın kutlaması.
            if delta > 0 && !didBanner { spawnDamageBurst(amount: delta) }
            // Sensei Memory — oturum zirvesi birikimi (salt in-memory).
            if v > runningPeak { runningPeak = v }
            // 20.30 — telemetri oturum zirvesi; üstteki satırla aynı sınıf TEK Int
            // karşılaştırması (sıcak yol: her combo değişimi). Disk/olay yok.
            if v > sessionPeak { sessionPeak = v }
            // K2 İLK İZ (APS) — oyuncu sayacı İLK KEZ gerçekten yaşarken
            // (APS ≥ 3) tek kapsül: "SANİYEDEKİ VURUŞ". Guard ilk atıştan
            // sonra kalıcı düşer — tap-frekansında sıfır ek maliyet.
            if !apsNamed, liveAPS >= 3 {
                apsNamed = true
                apsNamedStored = true
                withAnimation(.easeIn(duration: 0.2)) { showApsNaming = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    withAnimation(RDLMotion.honest(RDLMotion.reveal)) { showApsNaming = false }
                }
            }
            // Ritüel — bir önceki oturumun rekorunu İLK KEZ geçince tek-atış
            // (anlatı anı). coachVisible boşsa fire; doluysa sonraki tap'te.
            if !surpassRitualShown, !coachVisible,
               senseiRememberedPeak >= 100, v > senseiRememberedPeak {
                surpassRitualShown = true
                fireSurpassRitual(newPeak: v)
            }
        }
        .onChange(of: lfaStore.canUltimate) { _, can in
            // 2026-05-07 — Sustained `repeatForever` pulse Plan §58 + Liquid
            // Glass dilinde kaldırıldı. Yerine iPhone glass sheen sweep —
            // sol dışından sağ dışına bir kez geçen ışık şeridi (one-shot).
            withAnimation(RDLMotion.honest(RDLMotion.reveal)) {
                ultimatePulse = 1.0
            }
            if can {
                ultimateSheen = -1.0
                withAnimation(RDLMotion.honest(.easeInOut(duration: 1.0))?.delay(0.1)) {
                    ultimateSheen = 1.0
                }
                // İ-06 — kapsül dönemi (ilk 3 açılış) bitmeden koç sussun:
                // ilk canUltimate'ta isimlendirme kapsülü + koç prompt'u
                // üst üste konuşuyordu (iki ses tek an). Kapsül işini
                // bitirince (count>=3) koç devralır.
                if ultimateHintCount >= 3 {
                    let p = coachUltimatePrompts.randomElement() ?? "LOCK IN. HOW?"
                    showCoachPrompt(p, intensity: .hard, holdSec: 3.0, esikAni: true)
                }
            } else {
                ultimateSheen = -1.0
            }
            // Plan §29.2 first-time hint
            guard can, ultimateHintCount < 3 else { return }
            withAnimation(.easeIn(duration: 0.2)) { showUltimateHint = true }
            ultimateHintCount += 1
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation(RDLMotion.honest(RDLMotion.reveal)) { showUltimateHint = false }
            }
        }
        .onChange(of: lfaStore.canOmegatsu) { old, can in
            // 2026-05-07 — Sustained pulse kaldırıldı; yerine sheen sweep.
            withAnimation(RDLMotion.honest(RDLMotion.reveal)) {
                omegatsuPulse = 1.0
            }
            if can {
                omegatsuSheen = -1.0
                withAnimation(RDLMotion.honest(.easeInOut(duration: 1.0))?.delay(0.1)) {
                    omegatsuSheen = 1.0
                }
                let p = coachOmegatsuPrompts.randomElement() ?? "+ + +"
                showCoachPrompt(p, intensity: .hard, holdSec: 3.0, esikAni: true)
            } else {
                omegatsuSheen = -1.0
                // Coach: omegatsu window kapandı (consume veya miss) —
                // "Chain completed. so how about you?" tipi sorgu.
                if old {
                    let p = coachOmegatsuConsumedPrompts.randomElement()
                        ?? "Chain completed. so how about you?"
                    showCoachPrompt(p, intensity: .hard, holdSec: 3.4, esikAni: true)
                }
            }
            // Plan §29.2 first-time hint
            guard can, omegatsuHintCount < 3 else { return }
            withAnimation(.easeIn(duration: 0.2)) { showOmegatsuHint = true }
            omegatsuHintCount += 1
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation(RDLMotion.honest(RDLMotion.reveal)) { showOmegatsuHint = false }
            }
        }
        // Ultimate consumed → consumed_combo backend'de lock'lanır.
        // Toast yerine dedicated DropMultiplierLockedOverlayHost (MainTabView'da global mount).
        // Banner: stacked multiplier + Primal/Ancient/Paragon tier preview rates.
        // (lastP1xEarned consumption host tarafında yapılır — burada onChange artık yok.)
        // omegatsu result listener global (LFAOmegatsuResultHost MainTabView'da)
    }

    // MARK: - Game Area

    private var gameArea: some View {
        VStack(spacing: 0) {
            Spacer()

            comboDisplay
                // X107 — koç satırının tavanı: sayı bloğunun tepesi (ölçek/pompa ölçüye girmez).
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { comboUstY = $0 }
                .scaleEffect(pumpScale)
                .animation(RDLMotion.honest(.spring(response: 0.18, dampingFraction: 0.45)), value: pumpScale)
                // D3 tier-geçiş pop'u — handleComboTierChange'in animasyonladığı
                // comboTierPulse İLK KEZ bir view'a bağlandı (ölü @State idi →
                // 10/100/1K eşik pop'u HİÇ render olmuyordu). Bilerek pumpScale
                // .animation modifier'ının DIŞINDA: yalnız explicit withAnimation
                // transaction'ları sürer. Transform-only GPU; tier-geçişi kapılı
                // (per-tap DEĞİL) → tap-frekans yasağına uygun.
                .scaleEffect(comboTierPulse)

            Spacer()
        }
        // Mind Coach voice — chamber'dan konuşan iç ses. Üst kısımda,
        // combo'nun üstünde belirir, fade in/out. Idle/active/hard
        // intensity → typography + color.
        // X60-E (C15 · KARAR 16, M0 `.mantra{position:absolute;top}`): fısıltı
        // BİNDİRMEDİR — eskiden VStack'te 48 pt yer kaplayıp sayıyı hale
        // merkezinden aşağı itiyordu. Metin (K4) aynen.
        // X107: sabit 20 pt kısa ekranda satırı ustanın kapüşonuna ve ışık
        // konisine bindiriyordu (402'de kenarına, SE'de içine). Yer artık
        // ustanın kendi ölçüsünden (`ReaderFigure.koniSonuY`): koninin bittiği
        // yerin 4 pt altı (fazın o anki ölçeğiyle — usta yaklaşınca satır da iner), ama
        // satırın kutusu sayının tepesini geçmez: kısa ekranda (SE) koni ile sayı arası ~30 pt.
        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { gameUstY = $0 }
        .overlay(alignment: .top) {
            coachPrompt
                .padding(.top, coachUstPay)
                .animation(RDLMotion.honest(RDLMotion.panel), value: lfaPhase)
        }
        .overlay(alignment: .top) { omegatsuPhaseStrip }
        .overlay(alignment: .topTrailing) {
            // K2 İLK İZ (APS) — kapsül sayacın hemen altında belirir (aynı
            // köşe, aynı hiza); gameArea zaten hit-test kapalı, kapsül de.
            VStack(alignment: .trailing, spacing: normalizeHeight(4)) {
                apsReadout
                if showApsNaming {
                    namingCapsule(AppLocale.t("lfa.name.aps"))
                        .padding(.trailing, normalizeWidth(20))
                        .transition(.opacity)
                }
            }
        }
    }

    // MARK: - Live APS HUD (maximinimalist)

    /// Hairline mono HUD: "[12] APS" — chamber'ın sağ üst köşesinde. Idle'da
    /// fade (opacity 0.25), aktif tap'lerde full color. Anlık feedback proof:
    /// "tap kayıp" perception'ı kapanır.
    ///
    /// ZERO LAW KAPSAMI DIŞINDA (2026-08-12 — plan bunu 72pt combo sıfırıyla
    /// AYNI sınıfa koyuyordu, değil). ZeroLaw KAZANILMIŞ İŞARETİN sıfır hâlini
    /// hedefler (rozet, rekor, başarım sayacı): orada "0" bir yokluk damgasıdır.
    /// Bu ise CANLI BİR GÖSTERGEDİR — hız göstergesinin 0 göstermesi dürüsttür;
    /// sayıyı silmek göstergeyi bozuk gibi gösterirdi. Idle hâli zaten
    /// opacity 0.25 ile söyleniyor. Denetim bunu yeniden açarsa: REJECTED.
    private var apsReadout: some View {
        // X60-E (C14) — sayı + birim TEK TABAN ÇİZGİSİNDE (gösterge sayı+birim rolü):
        // ortadan hizalı iken 7 pt «APS» 16 pt rakamın tabanının altına sarkıyordu.
        HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(4)) {
            Text("\(liveAPS)")
                .font(.monoOlcekli(normalize(16), relativeTo: .footnote, weight: .black))
                .foregroundStyle(apsAccent)
                .contentTransition(.numericText())
            Text(AppLocale.t("etiket.aps"))
                .foregroundStyle(Color.brandMuted)
                .rdlYazi(.satir)
        }
        .opacity(liveAPS == 0 ? 0.25 : 1.0)
        .animation(.easeInOut(duration: 0.3), value: liveAPS == 0)
        .padding(.top, normalizeHeight(12))
        .padding(.trailing, normalizeWidth(20))
        .allowsHitTesting(false)
    }

    /// APS rengi tier-aligned: idle slate → cyan (1-15) → amber (16-25) → red (26+).
    private var apsAccent: Color {
        switch liveAPS {
        case 0:        return Color.brandMuted
        case 1..<16:   return Color.brandCyan
        case 16..<26:  return Color.brandAmberBright
        default:       return Color.brandRed
        }
    }

    // MARK: - Omegatsu Phase Progress Strip

    /// 1.5pt cyan→purple hairline, 3.7s phase boyunca soldan boşalır. TimelineView
    /// 60Hz refresh → 120Hz cihazda smooth. Idle'da schedule PAUSED — omegatsu
    /// pasifken (oturumun çoğu) tick durur, boş 60Hz body-eval sızıntısı biter.
    private var omegatsuPhaseStrip: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !lfaStore.isOmegatsuActive)) { ctx in
            if let start = omegatsuStartedAt, lfaStore.isOmegatsuActive {
                let elapsed = ctx.date.timeIntervalSince(start)
                let progress = max(0.0, min(1.0, 1.0 - elapsed / omegatsuPhaseSeconds))
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color.brandCyan, Color.brandPurple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: 1.5)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .scaleEffect(x: progress, y: 1, anchor: .leading)
                    .padding(.horizontal, normalizeWidth(12))
                    .padding(.top, normalizeHeight(2))
                    .allowsHitTesting(false)
            } else {
                Color.clear.frame(height: 1.5)
            }
        }
    }

    // MARK: - Score Bubble (kart dışında, kartın altında)
    //
    // 2026-05-04 — Eski konumu gameArea içindeydi (kart alt kısmında, Spacer
    // sonrası). User talebi: "tıklama alanının altında" — ayrı element olarak
    // kart dışına çıkarıldı, görsel hiyerarşide gameplay'den bağımsız readout.
    @ViewBuilder
    private var scoreBubble: some View {
        if lfaStore.rawScore != "0" {
            HStack(spacing: normalizeWidth(8)) {
                Text("SCORE")
                    .foregroundStyle(Color.brandMuted)
                    .rdlYazi(.satir)
                Text(lfaStore.displayScore)
                    .font(.monoOlcekli(normalize(14), relativeTo: .headline, weight: .black))
                    // V13 (2026-08-17) — SKOR KAZANILMIŞ KİMLİĞİN DİLİNDE konuşur:
                    // `brandCyan` → `wornAccent`. Kuşanmamış oyuncuda `wornAccent`
                    // ZATEN `.brandCyan`e düşüyor (`:1030`), yani doğrulanmış
                    // hesapların %92'si için değişiklik PİKSEL-FARKSIZ; fark yalnız
                    // kuşanmış oyuncuda doğar ve orada bir ÖDÜLDÜR (kimlik merdiveni
                    // B0→B1, §4.10.D.2).
                    // ⚠ `apsAccent` (:947) ISI SEMANTİĞİDİR ve DOKUNULMADI — o renk
                    // kimliği değil EFORU söyler; ikisini birleştirmek iki ayrı
                    // gerçeği tek renge indirirdi.
                    .foregroundStyle(wornAccent)
                    .contentTransition(.numericText())
            }
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(8))
            .background(
                // 2026-07-19 görsel denetim — düz dolgu kapsül aynı ekrandaki
                // glass aksiyon butonlarıyla ayrışıyordu ("eski dilden kalma"
                // pürüzü). Liquid Glass diline hizalandı.
                Capsule()
                    .fill(.ultraThinMaterial)
                    .overlay(Capsule().fill((TemaYonetici.ortak.etkinTema == .pro ? Color.bgDeepEnd : Color.rdlGirdi).opacity(0.35)))
                    .overlay(
                        Capsule()
                            // V13 — kapsül kenarı da aynı kimliği taşır (tek dil).
                            .strokeBorder(wornAccent.accentBorder(), lineWidth: 0.5)
                    )
            )
        }
    }

    // MARK: - Combo Display

    /// Plan §48 — Threshold-based color + glow scaling. Combo arttıkça text
    /// rengi cyan → amber → red (tier-aligned: laser → focus heat → primal),
    /// shadow radius linear scale (0 → 16). Body re-eval'de ternary ucuz;
    /// shadow GPU compositor pass, main thread maliyet 0. iPhone Air 120fps.
    /// $+5 realize pop'unun kâr rengiyle aynı kaynak — kuşanılan doktrin accent'i
    /// (yoksa marka cyan). Kalıcı combo sayısı + tier label bu rengi paylaşır.
    private var wornAccent: Color {
        IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.accent ?? .brandCyan
    }

    /// 5/5 SET TAMAM MI — `IdentityTitleNameplate.earned:` girdisi.
    ///
    /// 🔴 2026-08-24'te ölçülerek bulundu: `IdentityTitleNameplate`in kendi
    /// dosya başlığı *"brandGold YALNIZ 5/5 set-complete (kazanılmış statü
    /// rengi kanonu)"* diyor ve gövdesi bunu doğru uyguluyor
    /// (`earned ? .brandGold : worn.accent`) — ama `earned:` **hiçbir çağrıda
    /// geçilmiyordu**. Varsayılan `false` ⇒ altın yolu hiç çalışmadı.
    /// Dosyanın kendi vaadi kodda karşılıksızdı; kusur "yazılmış ama
    /// bağlanmamış" ailesindendir (KATMAN 0.5.A ağırlık 2 — iddia doğruluğu).
    ///
    /// Kanonik helper yeniden kullanılıyor (yeni mantık YAZILMADI):
    /// `IdentitySet.isComplete(in:)` — `codes.allSatisfy { owned.contains($0) }`.
    /// `userVM` bu view'da ZATEN enjekte; yeni gözlemci doğmaz.
    ///
    /// Tur 14 (2026-10-08): altın SAHİPLİKTEN değil KANITTAN —
    /// `isProven(in:)` (beşi de kazanılmış; Server `unvanHesapla.earned`).
    private var wornSetComplete: Bool {
        IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?
            .isProven(in: userVM.userItems) ?? false
    }

    private var comboDisplay: some View {
        let comboValue = Int(lfaStore.rawCombo) ?? 0
        // ══ ZERO LAW — OYUNUN EN BÜYÜK SIFIRI BURADAYDI (2026-08-12) ═════
        //
        // Bu 72pt sayaç `rawCombo`yu KOŞULSUZ basıyordu ve varsayılan "0"dır
        // (`LFAStore.swift:21`). Yeni oyuncunun İLK indiği ekran
        // (`MainTabView:702-707` — ilk oturum Terminal'e değil buraya iner)
        // onu odanın tam ortasında, hale içinde, dev bir SIFIRLA karşılıyordu.
        // Ekran görüntüsüyle doğrulandı: karne/lfa/i01-pro.png merkezi.
        //
        // `ZeroLaw.swift:5-12` bu damgayı oyunun her yerinden söktü ve
        // `StreakHubView:298-303` kendi yorumunda "oyundaki EN BÜYÜK sıfır
        // buradaydı" diyor — oysa gerçek en büyüğü buradaydı ve dokunulmamıştı.
        //
        // Sayı SİLİNMEZ, sıfırken YAZILMAZ: boş dize satır yüksekliğini
        // korur (monospace line box) → ilk dokunuşta 0→1 geçişinde layout
        // ZIPLAMAZ. Altındaki idle kompozisyonu ("ÇALIŞMAYA BAŞLA" +
        // nameplate + nefes alan tier etiketi) zaten konuşuyor; sıfır onun
        // üstüne bir yokluk damgası koyuyordu.
        // ══ R1 SHORT REGISTER (2026-08-21, §7b.3) ═══════════════════════
        //
        // Hero sayaç HAM `rawCombo` basıyordu. Register yasası: bir yüzey
        // "tasarımcının zevkinin değil, PERFORMANS PENCERESİNİN" fonksiyonudur.
        // Combo bir EFOR sayacıdır ve performans (P1: LFA zinciri) SÜRERKEN
        // görünür → R1 SHORT. Bakiye ise bir KARAR sayısıdır → R2 LEDGER,
        // asla kısaltılmaz (dün `fact_balance` nöbetiyle çivilendi). İki kural
        // birbirinin tersi DEĞİL; ikisi de aynı yasadan türüyor.
        //
        // ⚠ DÜRÜST ÖLÇÜM: bugün görsel fark ÜRETMEZ. Prod'da `bestScore`
        // max **187**, medyan **23** — `formatToShortNumber` 1000'in altını
        // olduğu gibi basar. Kazanç iki yerde: (a) combo dört haneyi geçtiğinde
        // 72pt monospace hero TAŞMAZ, (b) ekran okuyucu TAM değeri okur.
        //
        // ⚠ HİÇBİR ŞEY GİZLENMİYOR — rakam BASILMIYOR: `.accessibilityValue`
        // tam değeri taşır (§7b.3'ün kendi cümlesi).
        //
        // ⚠ `liveAPS` BU DEĞİŞİKLİĞİN DIŞINDA: `apsReadout` kendi REJECTED
        // mührünü taşıyor ("canlı bir göstergedir; sayıyı silmek göstergeyi
        // bozuk gibi gösterirdi"). Mühür kazanır — [[feedback-protected-lfacard-pop]].
        let numeralText = comboValue == 0 ? "" : formatToShortNumber(comboValue, dil: AppLocale.paraDili)
        let tier = ComboTier.forCombo(comboValue)
        // Living Numeral — hero sayısı + sheen mask'ı aynı fontu paylaşır (birebir
        // hizalı foil süpürme). Weight .black → $+5 realize pop hero'suyla birebir.
        let numeralFont = Font.system(size: normalize(80), weight: .black, design: .monospaced)

        // ══ X60-E (C15) · HALE MERKEZİ (KARAR 16 · M0 `.rings .core`) ════════
        // M0 taslağında «◇ BEGIN THE WORK ◇» halkaların TAM merkezindeki çekirdekte
        // durur (`ch-sk-m0.html` `.rings{align-items:center}` + `.core`); fısıltı
        // `.mantra` üstte BİNDİRMEDİR, akışı itmez. Burada iki itici vardı: koç satırı
        // (gameArea'da artık bindirme) ve sıfırda boş duran 86 pt sayı kutusunun
        // ALTINA dizilen etiket — yazı 402 pt'de 68, SE'de 53 pt aşağıdaydı.
        // Yeni dizilim: YERLEŞİMİ YALNIZ SAYI KUTUSU belirler (hale merkezinde);
        // boşta etiket kutunun ORTASINA, oyunda kutunun ALTINA bindirilir. Sayı
        // kutusu iki hâlde de aynı yerde durur → 0→1 anında hero ZIPLAMAZ (ZERO LAW
        // yer ayırma sözü korunur); etiketin yer değişimi zaten kademe solmasıyla
        // (`.id(tier)` + transition) olur. Hiçbir öğe silinmedi.
        let tierSatiri = comboTierSatiri(tier, comboValue: comboValue)
        return VStack(spacing: normalizeHeight(6)) {
            // Kanonik $+5 dili — kalıcı combo sayacı: worn accent + .black monospace
            // + accent glow (cap'li) + 4-dir pixel outline (legibility). Combo
            // delta'sı merkez $+5 pop'unda (DamageBurstEmitter → .realizePop).
            ZStack {
                // Kanonik $+5 dili — kalıcı combo sayısı: DÜZ worn doktrin accent
                // + .black monospace + accent glow (tier gökkuşağı kaldırıldı —
                // "oyundaki her şey tek dil"). Delta feedback merkez $+5 pop'unda.
                Text(numeralText)
                    .font(numeralFont)
                    .foregroundStyle(wornAccent)
                    .lineLimit(1)
                    .minimumScaleFactor(0.35)
                    .allowsTightening(true)
                    .contentTransition(.numericText())
                    // R1'in şartı: kısaltılan her yüzey TAM değeri taşır.
                    // Sıfırda etiket de susar — boş dize okunmaz.
                    .accessibilityValue(comboValue == 0 ? "" : TrueScale.exact(comboValue, dil: AppLocale.paraDili))
                    // GODLIKE+ tier-geçiş metalik foil sheen — sayı şeklinde mask'lı,
                    // bir kez süpürür (tek atış, plusLighter, repeatForever YOK).
                    .overlay {
                        if numeralSheen > -0.95 {
                            LinearGradient(
                                colors: [.clear, .white.opacity(0.75), .clear],
                                startPoint: UnitPoint(x: numeralSheen - 0.35, y: 0),
                                endPoint: UnitPoint(x: numeralSheen + 0.35, y: 1)
                            )
                            .blendMode(.plusLighter)
                            .mask {
                                Text(numeralText)
                                    .font(numeralFont)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.35)
                                    .allowsTightening(true)
                            }
                            .allowsHitTesting(false)
                        }
                    }
                    // $+5 accent glow — worn doktrin renginde yumuşak halo. Radius
                    // tier ile büyür (intensity ladder) ama per-tap blur maliyeti
                    // için ≤8 cap'li (eski radius-14 perf dersi korundu). Glow
                    // ALTTA; 4-dir pixel outline (blur YOK) legibility için ÜSTTE.
                    // Ayarlardan kapatılabilir (glow) + kalite intensity çarpanı.
                    .shadow(color: wornAccent.opacity(0.6),
                            radius: EffectsSettings.glowOn ? normalize(min(tier.glowRadius, 8)) * CGFloat(EffectsSettings.intensity) : 0)
                    .shadow(color: .black, radius: 0, x: 1, y: 0)
                    .shadow(color: .black, radius: 0, x: -1, y: 0)
                    .shadow(color: .black, radius: 0, x: 0, y: 1)
                    .shadow(color: .black, radius: 0, x: 0, y: -1)
                    .padding(.horizontal, normalizeWidth(20))
            }
            // YÜKSEKLİK REZERVE EDİLİR — sıfırda sayı yazılmıyor ama YERİ
            // duruyor. Aksi hâlde ilk dokunuşta (0→1) sayı doğar, altındaki
            // nameplate kaybolur ve kompozisyon ~58pt aşağı ZIPLAR — hem de
            // oyunun en önemli anında. Boş bant, yanlış bir sıfırdan iyidir.
            // 72pt monospace satır kutusu ≈ 86pt.
            .frame(maxWidth: .infinity, minHeight: normalize(86))
            .animation(.easeInOut(duration: 0.3), value: tier)
            // X60-E (C15) — BOŞTA: etiket sayı kutusunun (= hale) merkezinde.
            .overlay {
                if comboValue == 0 {
                    tierSatiri
                        // Earned Nameplate — combo 0 DURAN PLAKA: dönen usta taptan önce kendi
                        // kazanılmış unvanını dōjō'sunda oyulmuş görür ("adım burada"). Self-hides
                        // kuşanmamışsa. Statik, hit-test kapalı — tap zone'a temassız.
                        // Sıra aynen: plaka etiketin ÜSTÜNDE (bindirme; merkezi etiket tutar).
                        .overlay(alignment: .top) {
                            IdentityTitleNameplate(earned: wornSetComplete, size: 12)
                                .opacity(min(1.0, idleSubtitleBreath + 0.15))
                                .alignmentGuide(.top) { $0[.bottom] + normalizeHeight(8) }
                                .transition(.opacity)
                        }
                }
            }
            // X60-E (C15) — OYUNDA: etiket + ilk-iz kapsülü sayı kutusunun ALTINDA
            // (eski VStack aralığı 6 pt); yerleşime girmez, hero yerinde kalır.
            .overlay(alignment: .bottom) {
                if comboValue != 0 {
                    VStack(spacing: normalizeHeight(6)) {
                        tierSatiri
                        // K2 L1 — İLK İZ (tier): ilk idle→spark geçişinde TEK KEZ,
                        // sistemin adı + derinliği (etiket zaten "SPARK" diyor; kapsül
                        // ismi tekrarlamaz, SİSTEMİ isimlendirir). 2sn, hit-test kapalı.
                        if showTierNaming {
                            namingCapsule(AppLocale.t("lfa.name.tier"))
                                .transition(.opacity)
                        }
                    }
                    .alignmentGuide(.bottom) { $0[.top] - normalizeHeight(6) }
                }
            }
            // Boşta ↔ oyunda yer değişimi kademe solmasıyla aynı süre (yol almaz: yalnız opaklık).
            .animation(RDLMotion.honest(RDLMotion.settle, travel: false), value: comboValue == 0)
        }
    }

    /// X60-E (C15) — kademe etiketi satırı; `comboDisplay`ın iki yerleşiminde (boşta
    /// merkez, oyunda alt) aynı tek gövde. İçerik ve davranış önceki satırın birebiri.
    @ViewBuilder
    private func comboTierSatiri(_ tier: ComboTier, comboValue: Int) -> some View {
            // Dynamic tier label — D3 "MASSIVE CRITICAL HIT" pattern.
            // Renk worn accent ($+5 tek dil); tier bilgisi label METNİNDE (MASSIVE…).
            // K2 L2 — KALICI basamak çipi: "◇ SPARK ◇ 1/10". Merdivenin
            // varlığı ve oyuncunun yeri her karede görünür; tamamen statik,
            // türetilmiş, sıfır yeni state. Idle'da rung boş → çip yok.
            HStack(spacing: normalizeWidth(4)) {
                Text(tier.label)
                    .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                    .foregroundStyle(wornAccent.opacity(comboValue == 0 ? idleSubtitleBreath : 0.85))
                    .tracking(tier.tracking)
                    // 🔴 KARNE BULGUSU (2026-08-17, sim karesi karne/zerolaw/):
                    // idle etiketi ekranda "◇ BEGIN THE WOR…" diye KESİLİYORDU.
                    // Sebep: 20 karakter + per-tier `tracking`, ve bu satırda ne
                    // `lineLimit` ne `minimumScaleFactor` vardı — hiçbir grep bunu
                    // bulamazdı, yalnız EKRAN GÖRÜNTÜSÜ gösterdi.
                    // Çözüm KISALTMA DEĞİL SIĞDIRMA: V4 bu etiketi daha UZUN bir
                    // ifadeye ("TAKE THE POSITION") çevirmek istiyor ve TR karşılığı
                    // da uzun; dizeyi budamak borcu ertelemek olurdu.
                    // Emsal aynı dosyada: `actionSubLabelBody` (0.7).
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                if !tier.rung.isEmpty {
                    Text(tier.rung)
                        .font(.system(size: normalize(7), weight: .black, design: .monospaced))
                        .foregroundStyle(wornAccent.opacity(0.30))
                        .tracking(1)
                }
            }
            // X97 #13: «COMBO» etiketi merkez halede kayboluyordu; aynı okunurluk zemini.
            .background { okunurlukHalesi(yaricap: 90) }
            // X60-548 — `.contentTransition(.opacity)` KALDIRILDI → `.identity`.
            // Kare kanıtı (X60-548-kare): varışta etiket bir an daralmış
            // önerimle «ÇALIŞMAYA BAŞLA…» diye kesik çiziliyor, sonra tam
            // genişliğe geçiyordu; içerik geçişi bu ikisini ~0,8 sn ÜST ÜSTE
            // soldurdu → iki farklı aralıklı yazı (çift görüntü). Kademe
            // değişiminin solması zaten `.id` + `.transition` ile yapılıyor;
            // yerleşim değişimi artık tek karede oturur, hayalet kalmaz.
            .contentTransition(.identity)
            .id(tier.rawValue)   // force fade on tier change
            .transition(reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 1.05)))
            .animation(.easeInOut(duration: 0.3), value: tier)
            // (K2 L1 ilk-iz kapsülü `comboDisplay`ın oyun bindirmesine taşındı — X60-E.)
    }

    // MARK: - Action Buttons
    // Layout: [Ultimate (left)] [Normal (center)] [Onegetsu/Omegatsu (right)]

    private var actionButtons: some View {
        HStack(spacing: normalizeWidth(Self.rayHapAraligi)) {
            ultimateButton
            normalButton
            rightButton
        }
        // #447: rayın adları da ray ölçeğiyle (`skYaziOlcegi` → `rdlYazi` puntoyu ve aralığı çarpar); hap sabit boy.
        .environment(\.skYaziOlcegi, Self.rayOlcegi)
        .padding(.horizontal, normalizeWidth(Self.rayPlakaKenari))
        // ── V20 (2026-08-17) RAY PLAKASI ─────────────────────────────────────
        // Üç `.ultraThinMaterial` kapsül BOŞLUKTA ASILIYDI. `TierFrameView`in
        // `.display` sahneleme dili tam bunu çözüyor ve LFA'ya hiç uğramamıştı:
        // (1) oturma gölgesi — "relic havada asılı değil, sahnede DURUR",
        // (2) dövülmüş-metal bevel stroke.
        // Silah rafı duvara monteli olur; rafı monte edince aletler "UI"
        // olmaktan çıkıp EKİPMAN olur.
        //
        // 🔴 R6 RİSKİ VE KARŞILIĞI — TAP-ZONE KURALININ İKİ REVERT GEÇMİŞİ VAR
        // ([[feedback-lfa-tapzone-gesture]]). Plaka `.background` İÇİNDE ve
        // `.allowsHitTesting(false)`: üç Button'un kendi hit-region'ları ve
        // ALTINDAKİ full-screen `MultiTouchTapView` birebir korunur. Yeni
        // gesture YOK, mevcut hiçbir gesture'a temas YOK.
        //
        // PERF: tek statik `blur(14)` (küçük ellips, animasyonsuz) → GPU'da bir
        // kez kompoze edilir, per-frame maliyeti yok. Sıfır @State.
        .background {
            ZStack {
                RoundedRectangle(cornerRadius: normalize(32), style: .continuous)
                    .fill(Color.rdlCukur(0.22))
                RoundedRectangle(cornerRadius: normalize(32), style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(0.35), .clear, Color.rdlGolge(0.45)],
                            startPoint: .top, endPoint: .bottom
                        ),
                        lineWidth: 1
                    )
            }
            .background(alignment: .bottom) {
                Ellipse().fill(Color.rdlGolge(0.45))
                    .frame(height: normalize(18))
                    .blur(radius: normalize(14))
                    .offset(y: normalizeHeight(18))
            }
            .allowsHitTesting(false)
        }
        // 2026-05-07 — Main-navigator selected indicator slide. Slot
        // değişimi spring smooth (Apple Music tab bar dili).
        .animation(RDLMotion.honest(.spring(response: 0.42, dampingFraction: 0.78)), value: activeActionSlot)
    }

    // MARK: - Normal Button (center) — tap = Normal
    // Plan §47 — shadow radius 14→8 (idle GPU yükü minimize), LFAPressStyle
    // tactile cevap. Center button her zaman aktif olduğundan shadow kalır
    // ama daha hafif. iPhone Air 120fps korumalı.

    private var normalButton: some View {
        let isActive = activeActionSlot == .center
        return Button {
            lfaStore.sendNormal()
            // V12 (2026-08-17) — AYNI EYLEM, AYNI DUYU. Ekran tap'i (`:464-470`)
            // ses+haptik veriyordu, TAP butonu YALNIZ haptik: aynı `sendNormal()`
            // iki farklı yüzeyden farklı hissediliyordu. `playAttackThrottled`
            // ZATEN throttled (tap-frekans yasağı korunur — yeni mekanizma yok,
            // ekranın kullandığı yol birebir).
            SFXManager.shared.playAttackThrottled(.lfaHit)
            SFXManager.shared.haptic(.medium)
            triggerPump()
            recordTap()
        } label: {
            VStack(spacing: normalizeHeight(2)) {
                // #447: metin büyüyünce ikon adın SOLUNA geçer (`rayUstDuzen`) — hap M0 kapsülü (94 × 56) kalır.
                Self.rayUstDuzen {
                Image("cryptohighway2")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(Self.rayIkonKutusu), height: normalizeWidth(Self.rayIkonKutusu))
                    .foregroundStyle(isActive ? Color.rdlRayMurekkebi : Color.rdlMetin.opacity(0.55))
                Text(AppLocale.t("etiket.tap"))
                    .foregroundStyle(isActive ? Color.rdlRayMurekkebi.opacity(0.95) : lfaDugmeYazisi(Color.rdlMetin, active: false))
                    // X60-548b — ray düğmesi ADI = `eylem` rolü (black; #513 Classic 9 pt = resmi CH, SK 10),
                    // alt yazının (rozet 10 pt bold) altında kalmaz; üçü aynı.
                    .rdlYazi(.eylem, punto: rayBaslikPuntosu)
                }
                // #457 (x457 Y5): alt yazı tema metninde — sabit `.white` Simple/Focus açık camında ≈ 1:1 kalıyordu; Pro aynı (FFFFFF).
                // #514 (x514 kare): SEÇİLİYKEN ikon + ad + alt yazı `rdlRayMurekkebi` (göstergenin üstü; V 3,02 → 5,03). Pasif aynı.
                actionSubLabel("lfa.action.tap.sub", active: isActive, tint: isActive ? Color.rdlRayMurekkebi : Color.rdlMetin)
            }
            .frame(width: normalizeWidth(Self.rayHapGenislik), height: normalizeWidth(Self.rayHapBoyu))
            .background(
                ZStack {
                    // #456: cam zemin ve seçim göstergesi `rayHapZemini` (hapın kapsülüne kırpılı, aşağıda).
                    if isActive {
                        Capsule().stroke(Color.brandCyan.opacity(0.55), lineWidth: 0.6)
                    } else {
                        Capsule().stroke(Color.rdlMetin.opacity(0.10), lineWidth: 0.5)
                    }
                }
            )
            // #456: cam zemin + kırpılı seçim göstergesi hapın KENDİ etiketinde (basılınca hapla birlikte küçülür).
            .background { rayHapZemini(1) }
            .shadow(color: isActive ? Color.brandCyan.opacity(0.28) : .clear, radius: normalizeWidth(Self.rayGolgeYaricapi), y: 0)
        }
        .buttonStyle(LFAPressStyle(basiliOpaklik: Self.rayBasiliOpaklik))
    }

    // MARK: - Ultimate Button (left) — combo'yu burn, P1X yield
    // Refined: gradient fill when active, hairline border, decisive SFX on tap.

    private var ultimateButton: some View {
        Button {
            SFXManager.shared.play(.combo, haptic: .heavy)
            lfaStore.sendUltimate()
            recordTap()
        } label: {
            // 2026-05-07 — Bottom tab bar layout + main-navigator selected
            // indicator slide. canUltimate açıldığında matchedGeometry ile
            // capsule fill sol pill'e kayar; SF Symbol .bounce on activate.
            VStack(spacing: normalizeHeight(2)) {
                // #447: metin büyüyünce ikon adın SOLUNA geçer (`rayUstDuzen`) — hap M0 kapsülü (94 × 56) kalır.
                Self.rayUstDuzen {
                Image(systemName: "bolt.trianglebadge.exclamationmark.fill")
                    .font(.system(size: normalize(20), weight: .semibold))
                    // X60-E (C12) — ORTAK İKON KUTUSU: üç ray düğmesinin ikonu aynı sabit karede
                    // (TAP görseli 26×26); glif yüksekliği farkı adları kaydırmaz.
                    .frame(width: normalizeWidth(Self.rayIkonKutusu), height: normalizeWidth(Self.rayIkonKutusu))
                    .foregroundStyle(
                        lfaStore.canUltimate ? Self.ultiAcik.murekkep : Color.brandAmber.opacity(0.4)
                    )
                    .symbolEffect(.bounce, value: lfaStore.canUltimate)
                // X60-548b — ROL KURALI: üç düğmenin adı aynı rol (`eylem`).
                Text(AppLocale.t("etiket.ulti"))
                    .foregroundStyle(
                        lfaStore.canUltimate ? Self.ultiAcik.murekkep : lfaDugmeYazisi(Color.brandAmber, active: false)
                    )
                    .rdlYazi(.eylem, punto: rayBaslikPuntosu)
                }
                actionSubLabel("lfa.action.ulti.sub",
                               active: lfaStore.canUltimate,
                               tint: lfaStore.canUltimate ? Self.ultiAcik.murekkep : Color.brandAmber)
            }
            .frame(width: normalizeWidth(Self.rayHapGenislik), height: normalizeWidth(Self.rayHapBoyu))
            .background(
                ZStack {
                    // #456: cam zemin ve seçim göstergesi `rayHapZemini` (hapın kapsülüne kırpılı, aşağıda).
                    // #456 denetim: ULTI açıkken OPAK amber dolgu (M0 altın yüzey) — koyu mürekkep `ultiAcikMurekkebi` bunun üstünde.
                    if lfaStore.canUltimate {
                        Capsule().fill(Self.ultiAcik.dolgu)
                    }
                    if activeActionSlot == .left {
                        Capsule().stroke(Color.brandAmber.opacity(0.50), lineWidth: 0.6)

                        // iPhone glass sheen sweep — Capsule mask'lı.
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [.clear, .white.opacity(0.55), .clear],
                                    startPoint: UnitPoint(x: ultimateSheen - 0.3, y: 0),
                                    endPoint: UnitPoint(x: ultimateSheen + 0.3, y: 1)
                                )
                            )
                            .blendMode(.plusLighter)
                            .allowsHitTesting(false)
                    } else {
                        Capsule().fill(Color.brandAmber.opacity(0.06))
                        Capsule().stroke(Color.brandAmber.opacity(0.14), lineWidth: 0.5)
                    }
                }
            )
            // #456: cam zemin + kırpılı seçim göstergesi hapın KENDİ etiketinde (basılınca hapla birlikte küçülür).
            // #456 denetim: dolgu + mürekkep `canUltimate` ile ANİMASYONSUZ (ara karede koyu yazı koyu camda kalmaz).
            .animation(nil, value: lfaStore.canUltimate)
            .background { rayHapZemini(0) }
            .shadow(color: lfaStore.canUltimate ? Color.brandAmber.opacity(0.30) : .clear, radius: normalizeWidth(Self.rayGolgeYaricapi), y: 0)
        }
        .buttonStyle(LFAPressStyle(basiliOpaklik: Self.rayBasiliOpaklik))
        .disabled(!lfaStore.canUltimate)
        .overlay(alignment: .top) {
            chainHintLabel(text: AppLocale.t("lfa.hint.ultiNow"), color: Color.brandAmber, visible: showUltimateHint)
        }
        .animation(.easeInOut(duration: 0.25), value: lfaStore.canUltimate)
    }

    // MARK: - Right Button — Onegetsu normally, Omegatsu after Ultimate
    // Refined: Omegatsu = boss spawn → success SFX (big moment); Onegetsu = combo SFX.

    private var rightButton: some View {
        Button {
            // 2026-05-05 — Spec audit fix: Omegatsu phase'de bu buton no-op.
            // Spec NOTE: "Omegatsu'da 3.7 saniye boyunca sadece Normal veya
            // Dash ile action alınabilir." Onegetsu yasak. OnegetsuOverlay
            // normalde tap'leri yakalar; race anında bu kalkan defansif.
            // Phase'de Onegetsu fire eder + 1M P1X çekerdi → P1X kayıp bug.
            if lfaStore.isOmegatsuActive { return }

            if lfaStore.canOmegatsu {
                SFXManager.shared.play(.success, haptic: .successPop)
                lfaStore.sendOmegatsu()
            } else {
                SFXManager.shared.play(.combo, haptic: .heavy)
                lfaStore.sendOnegetsu()
            }
            recordTap()
        } label: {
            // 2026-05-07 — Bottom tab bar layout + main-navigator selected
            // indicator slide. canOmegatsu açıldığında matchedGeometry ile
            // capsule fill sağ pill'e kayar; SF Symbol .bounce on activate.
            VStack(spacing: normalizeHeight(2)) {
                // #447: metin büyüyünce ikon adın SOLUNA geçer (`rayUstDuzen`) — hap M0 kapsülü (94 × 56) kalır.
                Self.rayUstDuzen {
                Image(systemName: lfaStore.canOmegatsu ? "scope" : "circle.dashed")
                    .font(.system(size: normalize(20), weight: .semibold))
                    // X60-E (C12) — ORTAK İKON KUTUSU: üç ray düğmesinin ikonu aynı sabit karede
                    // (TAP görseli 26×26); glif yüksekliği farkı adları kaydırmaz.
                    .frame(width: normalizeWidth(Self.rayIkonKutusu), height: normalizeWidth(Self.rayIkonKutusu))
                    .foregroundStyle(
                        lfaStore.canOmegatsu ? Self.oneAcik.murekkep : Color.brandPurple.opacity(0.45)
                    )
                    .symbolEffect(.bounce, value: lfaStore.canOmegatsu)
                // X60-548b — ROL KURALI: üç düğmenin adı aynı rol (`eylem`).
                Text(lfaStore.canOmegatsu ? "OMEG" : "ONE")
                    .foregroundStyle(
                        lfaStore.canOmegatsu ? Self.oneAcik.murekkep : lfaDugmeYazisi(Color.brandPurple, active: false)
                    )
                    .rdlYazi(.eylem, punto: rayBaslikPuntosu)
                    .contentTransition(.identity)
                // İki hâl, iki GERÇEK: kapalıyken BEDELİ, açıkken PENCEREYİ söyler.
                // V15 (2026-08-17): eski yorum "sayılar sunucu config'inden" diyordu
                // ama YANLIŞTI — sayılar .strings içine gömülüydü (EN+TR, dört yer).
                // Artık gerçekten tek kaynaktan: `LFACost` (sunucu aynası + sunucu
                // tarafında değeri çivileyen test).
                // V15 KÜNYE KOŞULU (2026-08-17) — koşul YALNIZ `canOmegatsu`ya
                // bakıyordu ve `sendOmegatsu()` fazı tetiklerken onu ANINDA false
                // yapıyor (`LFAStore.swift:259`). Sonuç: 3,7 saniyelik BOSS FAZI
                // boyunca alt-etiket FİYATA geri dönüyordu. Fazın gerçeği fiyat
                // değil FAZIN KENDİSİDİR. `fazGercegi` iki hâli birleştirir.
                //
                // ⚠ Yalnız hangi ETİKETİN gösterildiği değişti — combo/drop/tier
                // mekaniğine dokunulmadı (LFA MEKANİKLERİ DONUK).
                }
                actionSubLabel(
                    fazGercegi ? "lfa.action.omeg.sub" : "lfa.action.one.sub",
                    arg: fazGercegi
                        ? LFACost.omegatsuPhaseSecondsText
                        : LFACost.onegetsuP1XShort,
                    active: fazGercegi,
                    // #456 denetim: OMEG penceresi açıkken (opak dolgu) koyu mürekkep; boss fazında (dolgu yok, koyu cam) beyaz.
                    tint: lfaStore.canOmegatsu ? Self.oneAcik.murekkep : (fazGercegi ? Color.rdlMetin : Color.brandPurple)
                )
            }
            .frame(width: normalizeWidth(Self.rayHapGenislik), height: normalizeWidth(Self.rayHapBoyu))
            .background(
                ZStack {
                    // #456: cam zemin ve seçim göstergesi `rayHapZemini` (hapın kapsülüne kırpılı, aşağıda).
                    // #456 denetim: OMEG açıkken OPAK dolgu (`oneAcik`) — mürekkep bunun üstünde ≥ 4,5:1.
                    if lfaStore.canOmegatsu {
                        Capsule().fill(Self.oneAcik.dolgu)
                    }
                    if activeActionSlot == .right {
                        Capsule().stroke(Color.brandPurple.opacity(0.55), lineWidth: 0.6)

                        // iPhone glass sheen sweep
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [.clear, .white.opacity(0.55), .clear],
                                    startPoint: UnitPoint(x: omegatsuSheen - 0.3, y: 0),
                                    endPoint: UnitPoint(x: omegatsuSheen + 0.3, y: 1)
                                )
                            )
                            .blendMode(.plusLighter)
                            .allowsHitTesting(false)
                    } else {
                        Capsule().fill(Color.brandPurple.opacity(0.08))
                        Capsule().stroke(Color.brandPurple.accentBorder(), lineWidth: 0.5)
                    }
                }
            )
            // #456: cam zemin + kırpılı seçim göstergesi hapın KENDİ etiketinde (basılınca hapla birlikte küçülür).
            .animation(nil, value: lfaStore.canOmegatsu)
            .background { rayHapZemini(2) }
            .shadow(color: lfaStore.canOmegatsu ? Color.brandPurple.opacity(0.32) : .clear, radius: normalizeWidth(Self.rayGolgeYaricapi), y: 0)
        }
        .buttonStyle(LFAPressStyle(basiliOpaklik: Self.rayBasiliOpaklik))
        .disabled(lfaStore.isOmegatsuActive)
        .overlay(alignment: .top) {
            chainHintLabel(text: AppLocale.t("lfa.hint.omegNow"), color: Color.brandPurple, visible: showOmegatsuHint)
        }
        .animation(.easeInOut(duration: 0.25), value: lfaStore.canOmegatsu)
    }

    // Plan §29.2 — first-time chain hint capsule label (Ultimate / Omegatsu).
    @ViewBuilder
    private func chainHintLabel(text: String, color: Color, visible: Bool) -> some View {
        if visible {
            Text(text)
                .font(.inter(normalize(10), weight: .black))
                .foregroundStyle(Color.rdlVurguUstu)
                .skHarfAraligi(1)
                .padding(.horizontal, normalizeWidth(8))
                .padding(.vertical, normalizeHeight(4))
                .background(
                    Capsule()
                        .fill(color)
                        .shadow(color: color.opacity(0.5), radius: 6, y: 2)
                )
                .offset(y: -normalizeHeight(28))
                .transition(reduceMotion ? .opacity : .opacity.combined(with: .move(edge: .bottom)))
                .allowsHitTesting(false)
                .skTekSatir()
        }
    }

    /// K2 L1 primitifi — İSİMLENDİRME KAPSÜLÜ: chainHintLabel'ın alçak-voltaj
    /// kardeşi. chainHintLabel bir EMİRDİR (dolu aksan kapsülü, koyu mürekkep);
    /// isimlendirme emir değil ETİKETTİR — PnlInfoCard eyebrow grameri (8pt
    /// black mono, tracking 1.5) mikro ölçekte. Daima hit-test kapalı.
    private func namingCapsule(_ text: String) -> some View {
        Text(text)
            .rdlYazi(.satir)
            .foregroundStyle(wornAccent.opacity(0.9))
            .padding(.horizontal, normalizeWidth(8))
            .padding(.vertical, normalizeHeight(2))
            .background(
                Capsule()
                    .fill(Color.rdlDerinlik.opacity(0.88))
                    .overlay(Capsule().strokeBorder(wornAccent.opacity(0.35), lineWidth: 0.5))
            )
            .allowsHitTesting(false)
            .skTekSatir()
    }

    // MARK: - Pump Animation

    // NOT (Adım 0, C2 keşfi): buradaki eski `subHeaderIcon` yardımcısı ÖLÜ
    // koddu (repo genelinde tek referansı kendi tanımıydı) ve dolu daire
    // çizerek canlı ⓘ reçetesiyle (RDLInfoButton — dairesiz, 15pt light,
    // opacity 0.45) ÇELİŞİYORDU. İki ölü yol bırakmamak için kaldırıldı;
    // yeni bilgi kapıları RDLInfoButton kullanır.

    // SAYI POLİTİKASI §7b.7(a) — ÖLÜ KOD SİLİNDİ (2026-08-03).
    // `computeLiveComboMul` ve `formatBigMul` yalnızca TANIM olarak vardı;
    // repo genelinde tek bir çağrı yoktu. `formatBigMul` ayrıca half-up
    // kısaltma yapan bir kopyaydı — denetim yüzeyini boşuna büyütüyordu.
    // LFA mekaniği ETKİLENMEZ: hiçbir çağrı noktası yoktu.

    private func triggerPump() {
        // 2026-05-05 — Faz 1.1: high-APS freeze fix. Eski guard
        // (`if pumpScale != 1.12`) 8+ APS'te bounce'u kilitliyordu — pumpScale
        // zaten 1.12'deyse yeni tap @State'i tetiklemiyor, scale 1.0'a ulaşana
        // kadar görsel feedback donuyordu. Guard kaldırıldı: her tap kendi
        // bounce cycle'ını alır. willSet emisyonu rapid burst'te biraz daha
        // costly ama 120Hz'de fark hissedilmiyor; user-perceptible "fast tap
        // tepki vermiyor" sorunu temizleniyor.
        // Sayı pump'ı ORİJİNAL sadeliğinde (kullanıcı: "rakamlara yoğunlaşma" —
        // odak tap LAZERLERİNDE). Modest bounce; şok halkası/agresif flare kaldırıldı.
        // TAP-DRIVEN warp — chamber logosu ring 2&3 yön çevirir + içine girer.
        NotificationCenter.default.post(name: .chwWarpPulse, object: nil)

        pumpWorkItem?.cancel()
        pumpScale = 1.0    // önce reset (animation transition garanti)
        // X60-548 — her dokunuşta hero 1,12'ye zıplar: YOL ALAN hareket.
        // Reduce Motion'da ölçek atımı yok; dokunuşun cevabı hale parlaması
        // (chamberFlash, yalnız opaklık) olarak aynen kalır.
        if !reduceMotion {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) {
                pumpScale = 1.12
            }
        }
        let workItem = DispatchWorkItem {
            pumpScale = 1.0
        }
        pumpWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.13, execute: workItem)

        // Merkez halesi her tap'te hafif atar (dünya cevabı — sayı değil).
        // GPU compositor, main thread ≈ 0.
        withAnimation(.easeOut(duration: 0.16)) {
            chamberFlash = 1.0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            withAnimation(RDLMotion.honest(RDLMotion.arrive)) {
                chamberFlash = 0.0
            }
        }

        // Coach: her ~28 tap'te aktif combo sırasında "keep asking" hatırlatması.
        tapScratch.coachTapCounter += 1
        if tapScratch.coachTapCounter % 28 == 0 && lfaStore.rawCombo != "0" {
            let p = coachActivePrompts.randomElement() ?? "keep asking."
            showCoachPrompt(p, intensity: .medium)
        }
    }

    // MARK: - Focus Chamber Background
    //
    // Omegatsu'dan ilham alan multi-layer chamber. Apple Mindfulness restraint.
    // 3 katman (2026-05-08 — HUD corner brackets kaldırıldı, "iPhone gibi
    // minimalist" user direktifi):
    //   1. Deep navy linear gradient — meditation chamber depth.
    //   2. Center radial accent glow — opacity nefes alır (2.6s easeInOut).
    //   3. Phase-reactive ambient ring — idle nefes, active locked,
    //      canUltimate→amber, canOmegatsu→purple (Omegatsu animasyonuna
    //      DOKUNMAZ, sadece chamber'ın ona reaksiyonu).

    /// Chamber accent rengi — chain window state'ine göre.
    private var chamberAccent: Color {
        if lfaStore.canOmegatsu { return Color.brandPurple }  // purple — flow
        if lfaStore.canUltimate { return Color.brandAmber }  // amber — heat
        return Color.brandCyan                              // cyan — calm
    }

    /// Focus Chamber dünyasının coşku fazı — COARSE (per-tap değil): canOmegatsu/
    /// isOmegatsuActive→peak, canUltimate→ısı, aktif combo→uyanık, aksi idle.
    /// chamberAccent ile aynı reaktif kaynak; dünyanın yükselişini sürer.
    private var lfaPhase: ChamberPhase {
        if lfaStore.isOmegatsuActive || lfaStore.canOmegatsu { return .omegatsu }
        if lfaStore.canUltimate { return .ultimate }
        if lfaStore.rawCombo != "0" { return .active }
        return .idle
    }

    private var focusChamberAura: some View {
        // 2026-07-23 — Amatör tek-clipli radial ("kare/kırık-köşe": aspectRatio(1)+
        // .background disk'i kareye hapsediyordu, endRadius > yarı-genişlik) →
        // PROFESYONEL VOLUMETRİK AURA: "sayı bir IŞIK KAYNAĞI". 3 additive konsantrik
        // radial (sıcak çekirdek + faz-renkli gövde + nefes eten etek) OVERSIZED 600²
        // canvas'ta → her radial kendi rect'ine değmeden .clear'a kapanır: kare/köşe
        // İMKANSIZ. Oyunun kendi 'light surge' DNA'sı (plusLighter accent radial —
        // world flash/investiture/ascension bloom). Hook'lar korundu: chamberFlash
        // (tap vuruşu → sıcak çekirdek), glowBreath (ambient nefes), chamberAccent
        // (faz rengi cyan/amber/purple). Emblem/sayıyı ÖRTMEZ — additive haleler.
        let accent = chamberAccent
        // V23(a) — NEFES TERİMİ ambient'e bağlı, IŞIĞIN KENDİSİ değil.
        // `glowBreath` sürücüsü zaten `AmbientGate.legacyLoopAllowed` ile
        // sarılı (N-02), yani kapalıyken statik başlangıç değerinde kalır;
        // burada terimi SIFIRLAMAK panelin sözünü birebir tutar: "idle
        // hareket" gider, oda ışıksız KALMAZ.
        let ambient = EffectsSettings.ambientOn
        let breath = ambient ? glowBreath : 0
        let flash = chamberFlash
        return ZStack {
            // L1 SKIRT — nefesle YAŞAYAN geniş gövde → bu bir ambient hareket,
            // ayar kapalıyken çizilmez (tek gerçek "idle hareket" katmanı).
            if ambient {
                RadialGradient(
                    colors: [accent.opacity(0.06 + breath * 0.55), accent.opacity(0.02), .clear],
                    center: .center, startRadius: 0, endRadius: normalize(240)
                )
            }
            // L2 MID BODY — faz-renkli kalp (cyan/amber/purple), plusLighter.
            // V23(a): TABAN GENLİĞİ (0.10) + flash HER ZAMAN render; `breath`
            // terimi ambient kapalıyken 0'a düşer. Sayı ışık kaynağı OLMAYA
            // devam eder.
            // BLUR KALDIRILDI (perf: blur GPU'da pahalı, kullanıcı "kasıyor" — radial
            // zaten yumuşak). endRadius biraz büyütüldü ki yumuşaklık korunsun.
            RadialGradient(
                colors: [accent.opacity(0.10 + breath + flash * 0.30), accent.opacity(0.04 + flash * 0.10), .clear],
                center: .center, startRadius: 0, endRadius: normalize(160) + flash * normalize(28)
            )
            .blendMode(.plusLighter)
            // L3 HOT CORE — beyaza patlayan ışık kaynağı (her tap blow-out). BLUR YOK.
            // V23(a): nefes terimi HİÇ YOK, tamamen TAP-SÜRÜCÜLÜ → ambient
            // ayarıyla ilgisi yok ve her zaman çizilir. Bu katman oyuncunun
            // kendi dokunuşuna DÜNYANIN CEVABIDIR; onu ambient'e bağlamak
            // "eylemin cevabını süs sayma" hatasıydı.
            RadialGradient(
                colors: [Color.white.opacity(0.10 + flash * 0.42), accent.opacity(0.14 + flash * 0.30), .clear],
                center: .center, startRadius: 0, endRadius: normalize(80) + flash * normalize(22)
            )
            .blendMode(.plusLighter)
            // L4 TIER-UP ŞOK HALKASI — tek-atış, YALNIZ tier-geçişi (per-tap DEĞİL). BLUR YOK.
            if tierRing > 0.001 {
                Circle()
                    .stroke(accent.opacity((1 - tierRing) * 0.5), lineWidth: normalize(2))
                    .scaleEffect(0.6 + tierRing * 0.9)
                    .frame(width: normalize(180), height: normalize(180))
                    .blendMode(.plusLighter)
            }
        }
        // OVERSIZED self-frame — .background artık glow'u gameArea karesine BAĞLAMAZ.
        // 500² (yarı-kenar 250) > en geniş canlı yarıçap L1 skirt 240 → 10pt marj:
        // kenar/köşe görünmez AMA ~100pt boş .clear bandı her frame additive-blend
        // EDİLMEZ (perf: fill-rate/overdraw ~⅓ düştü, görsel birebir aynı). <510 inme.
        .frame(width: normalize(500), height: normalize(500))
        .allowsHitTesting(false)
    }

    // MARK: - Mind Coach
    //
    // User vision (TME): "odaklanmak sürekli olarak aynı şeyi tekrar tekrar
    // sormaktır / sorma mücadelesi içerir / rahat etmek isteyen kaybetmeye
    // programlanır." Chamber içinden konuşan iç ses — oyuncuyu rahat
    // bırakmaz, sormaya, lock-in olmaya çağırır. Plain text typography
    // (no chrome) — Apple Mindfulness × HUD restraint.

    /// X97 #13 — okunurluk halesi. Eski hâl gradyanı YAZININ boyunda çizip 0,32 ile eziyordu: yumuşak
    /// bir zemin değil, yazının ortasından geçen ince koyu çizgi kalıyordu ve lamba konisi harflerin
    /// üstünde görünüyordu (X76 `oyun/o-lfa-1.png`). Hale artık kendi kutusunda, yerleşime girmez.
    /// Radyal tek katman (`sicak_yol_guard`: gölge değil).
    private func okunurlukHalesi(yaricap: CGFloat) -> some View {
        RadialGradient(
            colors: [Color.rdlDerinlik.opacity(0.85), Color.rdlDerinlik.opacity(0)],
            center: .center, startRadius: 0, endRadius: normalize(yaricap))
            .frame(width: normalize(yaricap * 2), height: normalize(yaricap * 2))
            .scaleEffect(x: 1, y: 0.32)
            .allowsHitTesting(false)
    }

    /// X107 — koç satırının `gameArea` tepesinden uzaklığı: ustanın ışık konisinin bittiği
    /// yerin 4 pt altı (fazın ölçeğiyle), en çok sayı bloğunun tepesine kadar. Usta ölçülmediyse
    /// eski 20 pt.
    private var coachUstPay: CGFloat {
        let taban = normalizeHeight(20)
        guard let lento = lentoAltY, let oda = odaCercevesi, let ust = gameUstY else { return taban }
        let koni = ReaderFigure.koniSonuY(ustY: lento + normalizeHeight(12) - oda.minY, ekran: oda.size,
                                          olcek: ReaderPresence.olcek(lfaPhase)) + oda.minY
        var pay = koni + normalizeHeight(4) - ust
        if let combo = comboUstY { pay = min(pay, combo - coachKutuBoyu - ust) }
        return max(0, pay)
    }
    /// Koç satırı kutusunun boyu (`coachPrompt` sabit yükseklik — fade titremesizdir).
    private var coachKutuBoyu: CGFloat { normalizeHeight(28) }

    private var coachPrompt: some View {
        // ZStack + fixed height → text fade in/out causes ZERO layout jitter.
        // Combo position altında sabit kalır; coach voice gelir geçer.
        ZStack {
            Color.clear
            if coachVisible && !coachText.isEmpty {
                Text(coachText)
                    .font(coachFont)
                    .foregroundStyle(coachColor)
                    .tracking(coachTracking)
                    .multilineTextAlignment(.center)
                    // X60-548b — OKUNURLUK HALESİ. SE'de hero karesi lentonun
                    // hemen altında başlar ve fısıltı K28 ustasının kapüşonunun
                    // ÜSTÜNE düşer (kare: X60-548-kare/b-sonra/SE-tr-rm0.png).
                    // Odanın kendi koyu tonunda yumuşak bir zemin yazıyı
                    // figürden ayırır; konum ve metin (K4) aynen kalır.
                    // `.shadow` DEĞİL: sıcak yolda her gölge ayrı offscreen
                    // geçiştir (`sicak_yol_guard`); radyal katman tek geçiş.
                    .background { okunurlukHalesi(yaricap: 130) }
                    .shadow(
                        color: coachColor.opacity(coachIntensity == .hard ? 0.55 : 0.0),
                        radius: coachIntensity == .hard ? 8 : 0
                    )
                    .padding(.horizontal, normalizeWidth(20))
                    .transition(reduceMotion ? .opacity : .opacity.combined(with: .offset(y: -6)))
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: coachKutuBoyu)
    }

    private var coachFont: Font {
        // X60-548b — ÖLÇÜLDÜ: fısıltının kontrastı yeterli (soft 5,60:1, 18 Pro)
        // ama SE'de `normalize` ile soft 8,4 pt'ye iniyordu. Üç kademe birer
        // punto yukarı: SE'de 9,1 / 9,9 / 10,6 pt; kademe farkı aynen korunur.
        // Metin K4 gereği EN-kanoniktir (çevrilmez) — değişen yalnız ölçü.
        switch coachIntensity {
        case .soft:   return .system(size: normalize(12), weight: .bold, design: .monospaced)
        case .medium: return .system(size: normalize(13), weight: .black, design: .monospaced)
        case .hard:   return .system(size: normalize(14), weight: .black, design: .monospaced)
        }
    }

    private var coachColor: Color {
        switch coachIntensity {
        case .soft:   return Color.brandMuted          // muted slate — invitation
        case .medium: return Color.brandCyan          // cyan — keep asking
        // V27 (2026-08-22) — yorum SARKIYORDU: "rule 1" havuzdan çıkarılan
        // `RULE 1: …` elemanına atıfdı; eleman gidince bu satır bir sonraki
        // okuyucuya "havuzda kural maddesi olmalı" diye fısıldardı. Rengin
        // gerekçesi kural DEĞİL doktrindir ([[feedback_satir_referansi_curur]]).
        case .hard:   return Color.brandAmber          // amber — doktrin
        }
    }

    private var coachTracking: CGFloat {
        switch coachIntensity {
        case .soft:   return 2.0
        case .medium: return 2.5
        case .hard:   return 1.5
        }
    }

    /// Coach prompt'u görünür kılar; cooldown içerirken görmezden gelir.
    /// Sensei Memory ritüeli — oyuncu bir önceki oturumun rekorunu geçtiği an
    /// bir kez (anlatı kapanışı). Eski + yeni somut rakamı birlikte anar; usta
    /// bu 'yeni mark'ı hatırlar. Salt COPY — showCoachPrompt zaten var olan coach
    /// metin sistemi; tap-zone/mekaniğe/tap-frekansa SIFIR dokunuş (LFA-freeze).
    private func fireSurpassRitual(newPeak: Int) {
        let peakStr = formattedQuantity(newPeak, dil: AppLocale.paraDili)
        let prevStr = formattedQuantity(senseiRememberedPeak, dil: AppLocale.paraDili)
        let title = IdentitySet(
            rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.title
        let line: String
        if let title {
            // i18n:[K] — DŌJŌ KOÇUNUN SESİ, K4 HÜKMÜYLE EN-KANONİK (2026-08-17).
            // Plan ADIM 5'te karar verilmiş: "(a) HAVUZ EN-KANONİK… koç
            // USTANIN SESİDİR, `MantraVault.swift:42-48`'in mühürlü kararıyla
            // AYNI SINIF." Bu satırı çevirmek verilmiş bir kararı tersine
            // çevirmek olur. C13 cırcırı onu nesir sayıyordu; muafiyet BEDAVA
            // DEĞİL — gerekçe burada, tarihli ve denetlenebilir.
            line = "\(peakStr). You passed \(prevStr), \(title). The master keeps this one."
        } else {
            line = "\(peakStr). A new mark. Past \(prevStr)."
        }
        showCoachPrompt(line, intensity: .hard, holdSec: 3.6, esikAni: true)
    }

    /// ═══ PK-dil-17 · EŞİK ANI SESSİZCE DÜŞMEZ ═══════════════════════════
    ///
    /// 🔴 ÖLÇÜLEN KUSUR (2026-09-09): koçun TEK bir slotu var ve bu fonksiyon
    /// `guard !coachVisible else { return }` ile doluyken gelen HER cümleyi
    /// SESSİZCE düşürüyordu. Düşenler eşit değildi:
    ///
    ///   • ORTAM cümlesi — `coachTick`in saniyede bir dönen %18'lik zarı.
    ///     İçerik doktrin ("IT WILL HURT MORE."), hiçbir mekanizmaya bağlı
    ///     değil, her an tekrar gelebilir. Düşmesi bedava.
    ///   • EŞİK cümlesi — `canUltimate` · `canOmegatsu` · omegatsu penceresi
    ///     kapanışı · rekor geçme ritüeli. Bunlar oyuncunun O ANDA yaptığı
    ///     şeye bağlı, TEK ATIŞLIK anlardır ve bir daha gelmezler.
    ///
    /// Yani zar bir saniye önce tuttuysa, oyuncunun omegatsu penceresini
    /// açtığı an SESSİZ kalıyordu: oyunun en anlamlı anı, rastgele bir
    /// ortam cümlesine yenik düşüyordu. Kaybın kendisi görünmez —
    /// düşen bir cümlenin izi yoktur.
    ///
    /// ⚠ ÇÖZÜM ÖNCELEME DEĞİL KUYRUKTUR. Görünen cümleyi ortasından kesmek
    /// (preemption) o anı da bozar ve LFA yüzeyinde iki revert geçmişi olan
    /// tam da bu sınıf değişikliktir. Eşik cümlesi tek kişilik bir kuyruğa
    /// yazılır ve görünen cümle işini bitirir bitirmez konuşur — gecikme
    /// ≤ hold süresi, kayıp SIFIR. Emsal bu dosyada zaten var: rekor
    /// ritüeli "coachVisible boşsa fire; doluysa sonraki tap'te" diyor.
    ///
    /// ⚠ LFA MEKANİĞİ DONUK: değişen yalnız bir metnin ZAMANLAMASIDIR.
    /// Tap zone · combo · drop · tier · tören SIFIR etkilenir; hiçbir yeni
    /// jest, hiçbir yeni animasyon yok. 🔒 tools/numbers/esik_sesi_guard.py
    private func showCoachPrompt(
        _ text: String,
        intensity: CoachIntensity,
        holdSec: Double = 2.6,
        esikAni: Bool = false
    ) {
        guard !coachVisible else {
            // Eşik anı kuyruğa yazılır (en yenisi kazanır — eski eşik zaten
            // geçmiştir); ortam cümlesi bugünkü gibi düşer.
            if esikAni { coachPending = CoachPending(text: text, intensity: intensity, holdSec: holdSec) }
            return
        }
        coachText = text
        coachIntensity = intensity
        coachLastShown = Date()
        withAnimation(.easeIn(duration: 0.3)) {
            coachVisible = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + holdSec) {
            withAnimation(RDLMotion.honest(RDLMotion.arrive)) {
                coachVisible = false
            }
            // Kuyruktaki eşik cümlesi, kaybolma animasyonu bitince konuşur.
            if let bekleyen = coachPending {
                coachPending = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    showCoachPrompt(bekleyen.text,
                                    intensity: bekleyen.intensity,
                                    holdSec: bekleyen.holdSec)
                }
            }
        }
    }

    // MARK: - APS Tracking

    /// Her tap girişinde (Normal/Dash/Ultimate/Onegetsu/Omegatsu) çağrılır.
    /// Sliding 1s window; insert-time trim memory'i sabit tutar.
    private func recordTap() {
        let now = Date()
        let cutoff = now.addingTimeInterval(-1.0)
        tapScratch.apsTaps.removeAll { $0 < cutoff }
        tapScratch.apsTaps.append(now)
    }

    /// 5Hz refresh — Timer.publish her 0.2s liveAPS'i günceller. No-op write
    /// guard ile @State willChange spam'i kesilir (idle'da 0 kalır).
    ///
    /// 2026-05-05 — Faz 3.3: AttributeGraph cycle isolation. Eski versiyon
    /// `apsTaps.removeAll` her tick'te @State mutate ediyordu → body re-eval
    /// → Timer.publish.autoconnect() yeni publisher → onReceive resubscribe
    /// → cycle warning. Şimdi refresh sadece OKUR (lazy filter), liveAPS
    /// değiştiyse yazar. apsTaps trim sadece insert anında (recordTap) yapılır.
    private func refreshAPS() {
        let cutoff = Date().addingTimeInterval(-1.0)
        let count = tapScratch.apsTaps.lazy.filter { $0 > cutoff }.count
        if count != liveAPS { liveAPS = count }
    }

    /// Periodic tick (1s). Cooldown 4.5s, %18 hard prompt chance, idle/active
    /// state'e göre rotasyon. Chain window event'leri ayrı onChange handler.
    private func coachTick() {
        guard !coachVisible else { return }
        guard Date().timeIntervalSince(coachLastShown) >= 4.5 else { return }

        if Double.random(in: 0...1) < 0.18 {
            let p = coachHardPrompts.randomElement() ?? "ASK. HOW?"
            showCoachPrompt(p, intensity: .hard, holdSec: 2.8)
            return
        }

        // SENSEI SPEAKS — kuşanılan doktrinin ustası oyuncuyu KAZANILMIŞ UNVANIYLA
        // tanır (Ryu bağı: "usta seni tanıyor, adını biliyor"). Yalnız kuşanılıyken,
        // active combo'da, seyrek (~%14). Salt COPY/görsel — coach zaten var olan
        // metin sistemi; tap-zone/mekaniğe/tap-frekansa SIFIR dokunuş (LFA-freeze).
        if lfaStore.rawCombo != "0",
           let worn = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""),
           Double.random(in: 0...1) < 0.14 {
            // Jenerik doktrin değil, oyuncunun GERÇEK anına atıf. İki canlı veri,
            // ikisi de salt OKUNUR (LFA mekaniğine sıfır dokunuş):
            //  • Şu anki combo tier — lfaStore.localCombo → ComboTier.label. Yalnız
            //    .high (>=100) ve üzeri eklenir; spark/combo jeneriktir, atıf değil.
            //  • Son chain streak günü — persisted lfaLastChainStreak (LFAOmegatsu-
            //    ResultHost yazar). 0 ise satır ÜRETİLMEZ → uydurma sayı yok.
            var senseiLines: [String] = [
                "\(worn.title). The path is yours.",
                worn.doctrineLine,
                "Again, \(worn.title). Always again.",
                "The master sees you, \(worn.title).",
            ]
            let tier = ComboTier.forCombo(lfaStore.localCombo)
            if tier.rawValue >= ComboTier.high.rawValue {
                let tierName = tier.label.trimmingCharacters(in: CharacterSet(charactersIn: "◇✦ "))
                senseiLines.append("Again, \(worn.title) — the chain reached \(tierName).")
                senseiLines.append("\(tierName). The master saw that, \(worn.title).")
            }
            let streakDay = UserDefaults.standard.integer(forKey: "lfaLastChainStreak")
            if streakDay > 0 {
                senseiLines.append(AppLocale.plural("lfa.sensei.daysOnWatch", "\(streakDay)", streakDay, worn.title))
                senseiLines.append("Day \(streakDay), \(worn.title). The master remembers.")
            }
            // Usta önceki zirveyi hatırlar — SOMUT rakama atıf (session-başı
            // snapshot senseiRememberedPeak, gerçek persisted rekor). Yalnız
            // rekor anlamlı (>=100) ve HENÜZ geçilmemişken → 'surpass it' bayat
            // olmaz. Geçilince ritüel bloğu devralır.
            if senseiRememberedPeak >= 100, lfaStore.localCombo <= senseiRememberedPeak {
                let peakStr = formattedQuantity(senseiRememberedPeak, dil: AppLocale.paraDili)
                // i18n:[K] — koç havuzu, K4 hükmü (yukarıdaki mühürle aynı gerekçe).
                senseiLines.append("Last time the chain reached \(peakStr). Surpass it, \(worn.title).")
                senseiLines.append("The master remembers \(peakStr), \(worn.title). Go past it.")
            }
            let p = senseiLines.randomElement() ?? worn.doctrineLine
            showCoachPrompt(p, intensity: .hard, holdSec: 3.2)
            return
        }

        let isIdle = lfaStore.rawCombo == "0"
        if isIdle {
            let p = coachIdlePrompts.randomElement() ?? "ask. how?"
            showCoachPrompt(p, intensity: .soft)
        } else {
            let p = coachActivePrompts.randomElement() ?? "keep asking."
            showCoachPrompt(p, intensity: .medium)
        }
    }

    // MARK: - Combo Tier Crossing Pulse

    /// 2026-05-05 — Diablo 3-style tier crossing pulse. Combo bir threshold
    /// geçince (örn. 999 → 1000), comboTierPulse 1.0 → 1.18 → 1.0 spring
    /// animasyonuyla pop yapar. iOS 120Hz GPU compositor pass; main thread 0.
    /// Body içinde onChange handler bu fonksiyonu çağırır.
    /// Dönüş: MASSIVE+ tier bannerı (.realizePop) postlandıysa true → çağıran o
    /// frame'in tap-pop'unu (spawnDamageBurst) ATLAR. Yoksa banner + tap-pop AYNI
    /// tek-slot RealizePopHost'a aynı runloop'ta yazılıp SwiftUI tarafından coalesce
    /// edilir ve banner HİÇ render olmazdı (announcer'ın bel kemiği görseli).
    @discardableResult
    fileprivate func handleComboTierChange(newTier: ComboTier) -> Bool {
        guard newTier != lastComboTier else { return false }
        let oldTier = lastComboTier
        lastComboTier = newTier
        var didPostBanner = false
        // K2 İLK İZ (tier) — ilk idle→spark geçişinde TEK KEZ: "COMBO
        // KADEMESİ · 10 BASAMAK". Bu fonksiyon zaten tier-geçiş-gated (asla
        // per-tap); guard ilk atıştan sonra kalıcı düşer.
        if !tierNamed, oldTier == .idle, newTier == .spark {
            tierNamed = true
            tierNamedStored = true
            withAnimation(.easeIn(duration: 0.2)) { showTierNaming = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation(RDLMotion.honest(RDLMotion.reveal)) { showTierNaming = false }
            }
        }
        // Rapid spring pop — milestone celebration
        // X60-548 — ölçek pop'u ve şok halkası YOL ALIR: Reduce Motion'da
        // susar; kademe geçişini etiketin kendisi (opaklıkla) söyler.
        if !reduceMotion {
            withAnimation(.spring(response: 0.18, dampingFraction: 0.4)) {
                comboTierPulse = 1.18
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                withAnimation(.spring(response: 0.32, dampingFraction: 0.7)) {
                    comboTierPulse = 1.0
                }
            }
        }
        // Tier-UP ŞOK HALKASI — merkez aura'dan tek-atış impuls (tier-geçişi gated,
        // per-tap DEĞİL → tap-frekans yasağına uygun). expand 0.6→1.5 + fade.
        if newTier.rawValue > oldTier.rawValue, !reduceMotion {
            var snap = Transaction(); snap.disablesAnimations = true
            withTransaction(snap) { tierRing = 0 }
            withAnimation(.easeOut(duration: 0.55)) { tierRing = 1 }
        }
        // Living Numeral — GODLIKE+ 'a YUKARI geçişte metalik foil sheen bir kez
        // süpürür (sayının "dövüldü" anı). Tek atış; bittiğinde snap ile kapanır.
        if newTier.rawValue > oldTier.rawValue && newTier.rawValue >= ComboTier.godlike.rawValue && !reduceMotion {
            numeralSheen = -1.0
            withAnimation(.easeOut(duration: 0.7)) { numeralSheen = 1.0 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
                var t = Transaction(); t.disablesAnimations = true
                withTransaction(t) { numeralSheen = -1.0 }
            }
        }
        // İLAN KATMANI (announcer ladder) — build 207'de GLOBAL TierAnnouncerWatcher'a
        // DEVREDİLDİ (MainTabView leaf): Activity/InstantComboView yüzeyi de kapsansın
        // (lfaPeakCombo dersiyle aynı sınıf — tek-yüzeyli çıktı, çok-yüzeyli oyunda
        // eksik kalıyordu). ÇİFT-POST YASAK → burada yalnız view-local görseller
        // (pulse/ring/sheen) kaldı; ses merdiveni + MASSIVE+ banner watcher'da.
        _ = didPostBanner  // (imza geriye-uyumu; watcher devrinden sonra hep false)
        return didPostBanner
    }

    // MARK: - D3 Floating Combat Text Spawn

    /// Dalga 3 — spawn/pool/lifetime tek kaynağa (DamageBurstEmitter) indi;
    /// Activity kartıyla aynı reçete (pool 10 / 1.05s), drift kapandı.
    fileprivate func spawnDamageBurst(amount: Int) {
        DamageBurstEmitter.spawn(amount: amount)
    }
}

// MARK: - ComboTier (D3-style ladder)

/// Diablo 3 damage display'inden ilham alan tier ladder. Combo büyüdükçe
/// renk/glow/scale ölçeği yükselir; her tier'ın kendi label'ı var (idle →
/// COMBO → MASSIVE → LEGENDARY → PRIMAL → MYTHIC → GODLIKE → TRANSCENDENT
/// → ABSOLUTE). Each tier crossing scale pulse trigger eder (handleComboTierChange).
// Denetim fix (HIGH, build 207) — fileprivate→internal: tier ANNOUNCER artık
// global TierAnnouncerWatcher'da yaşıyor (Activity/InstantComboView yüzeyi de
// kapsansın); enum tanımı burada kalır, yalnız erişim düzeyi genişledi.
enum ComboTier: Int, Equatable, CaseIterable {
    case idle           // 0
    case spark          // 1-9
    case combo          // 10-99
    case high           // 100-999
    case massive        // 1K-9.9K
    case legendary      // 10K-99.9K
    case primal         // 100K-999.9K
    case mythic         // 1M-9.9M
    case godlike        // 10M-99.9M
    case transcendent   // 100M-999.9M
    case absolute       // 1B+

    static func forCombo(_ value: Int) -> ComboTier {
        switch value {
        case ..<1:           return .idle
        case 1..<10:         return .spark
        case 10..<100:       return .combo
        case 100..<1_000:    return .high
        case 1_000..<10_000: return .massive
        case 10_000..<100_000:    return .legendary
        case 100_000..<1_000_000: return .primal
        case 1_000_000..<10_000_000:   return .mythic
        case 10_000_000..<100_000_000: return .godlike
        case 100_000_000..<1_000_000_000: return .transcendent
        default:             return .absolute
        }
    }

    var label: String {
        switch self {
        // K6 (2026-08-05, The Reader kararı) — idle etiketi sabit
        // İngilizceydi ve hiç çevrilmemişti. Ayrıca doktrinde duruş
        // ÇABALI bir hâldir ("çabasız bir bekleyiş yok"); boş duran
        // oyuncuya duruş iddiası taşıyan bir kelime verilmez. Etiket
        // çabayı ÇAĞIRIR, duruş iddiasında bulunmaz.
        case .idle:         return AppLocale.t("lfa.tier.idle")
        case .spark:        return "◇  SPARK  ◇"
        case .combo:        return "◇  COMBO  ◇"
        // i18n:[K] — TÖREN DAMGASI (LFA DONUK; `Combo` kanonik).
            case .high:         return "◇  HIGH COMBO  ◇"
        case .massive:      return "◇  MASSIVE  ◇"
        case .legendary:    return "◇  LEGENDARY  ◇"
        case .primal:       return "◇  PRIMAL  ◇"
        case .mythic:       return "◇  MYTHIC  ◇"
        case .godlike:      return "◇  GODLIKE  ◇"
        case .transcendent: return "✦  TRANSCENDENT  ✦"
        case .absolute:     return "✦  ABSOLUTE  ✦"
        }
    }

    /// K2 (Adım 2) — MERDİVENDEKİ BASAMAK: "1/10". Oyuncu on basamağı
    /// kimse anlatmadan GEOMETRİDEN öğrenir (SPARK 1/10 → merdiven var,
    /// ben en altındayım). SAF GÖSTERİM — hiçbir eşik/oran yeniden
    /// yazılmıyor, rawValue zaten sıra. Idle sessiz: ZeroLaw, sıfır glifi
    /// basılmaz.
    var rung: String { self == .idle ? "" : "\(rawValue)/10" }

    /// K2 L3 — el kitabındaki Combo Merdiveni tablosunun aralık sütunu.
    /// forCombo'nun eşiklerinin GÖSTERİM kopyası; kaynak forCombo'dur,
    /// buradaki metin yalnız insan-okur biçim. (Mekanik sayı üretmez.)
    var range: String {
        switch self {
        case .idle:         return "—"
        case .spark:        return "1–9"
        case .combo:        return "10–99"
        case .high:         return "100–999"
        case .massive:      return "1K–9.9K"
        case .legendary:    return "10K–99.9K"
        case .primal:       return "100K–999.9K"
        case .mythic:       return "1M–9.9M"
        case .godlike:      return "10M–99.9M"
        case .transcendent: return "100M–999.9M"
        case .absolute:     return "1B+"
        }
    }

    /// Tier'ın signature glow color — text shadow'u + label fill bu rengi alır.
    var glow: Color {
        switch self {
        case .idle:         return Color.brandMuted      // slate
        case .spark:        return Color.brandMuted      // slate (light pulse)
        case .combo:        return Color.brandCyan      // cyan (warming)
        case .high:         return Color.brandAmberBright      // amber (heat)
        case .massive:      return Color.tierAncient      // orange (fury)
        case .legendary:    return Color.brandRed      // red (intense)
        case .primal:       return Color.comboPrimal      // magenta (legendary)
        case .mythic:       return Color.tierPro      // violet (mythic)
        case .godlike:      return Color.brandPurple      // deep purple
        case .transcendent: return Color.comboTranscendent      // gold shimmer
        case .absolute:     return Color.rdlMetin      // pure white (transcend)
        }
    }

    /// ⚠️ MÜHÜRLÜ ÜYE — ÇAĞRISIZ, VE BİLEREK ÖYLE (2026-08-24).
    ///
    /// LinearGradient fill — tier'ın "presence"ini text fill'inde de hissettirir.
    /// Idle ve düşük tier'larda flat color, yüksek tier'larda gradient.
    ///
    /// ÖLÇÜM: repo taraması → **tek isabet bu tanım satırı** (iki desen
    /// denendi: `fillGradient` ve `\.fillGradient`). Sıfır okuyucu.
    /// `ComboTier`in DİĞER üyeleri canlı (`label` · `glow` · `glowRadius` ·
    /// `rung` · `range`) — ölü olan yalnız bu.
    ///
    /// 🔴 NEDEN BAĞLANMAZ: bağı kesen `155eb50` (2026-07-24) bir unutma değil,
    /// KULLANICI DİREKTİFİ. Commit başlığı birebir:
    ///     "FAZ-3 LFA combo → tam $+5 dili (kullanıcı: 'her şey, istisna yok')"
    /// ve gövdesi: "tier gökkuşağı gradyanı KALDIRILDI → düz worn doktrin
    /// accent … tier bilgisi label METNİNDE". Glif bugün `wornAccent` taşır.
    /// Bağlamak, Reader'ın **iki kez** verdiği kararı ters çevirmektir
    /// (ilk ret: `72a5459`, 2026-05-05 — doğumundan 9 dakika sonra).
    ///
    /// 🔓 GERİ AÇILIRSA ÖN KOŞUL (tek satır değişikliği YETMEZ): "$+5 tek dil"
    /// kararının KENDİSİ Reader tarafından geri alınmalı. Aksi hâlde bu glif
    /// oyunun geri kalanıyla farklı bir dil konuşur.
    ///
    /// Silinmedi ([[feedback-transform-dont-delete]]): korunan şey render yolu
    /// değil, yukarıdaki ÖN KOŞUL — ve bunun kanıtı deponun kendi tarihidir:
    /// `cb78345` (2026-07-22) bu kodu tam da *"ZATEN YAZILMIŞ ama bağlanmamış"*
    /// olduğu için bedavaya diriltebilmişti. İki ay sonra yine gerekebilir.
    ///
    /// 🔬 KARDEŞ ÖLÇÜM — `numeralSheen` de fiilen erişilemez: eşiği
    /// `ComboTier.godlike.rawValue` = **10.000.000 combo**, prod'da gözlenen en
    /// yüksek skor **187** (bu dosyanın kendi "DÜRÜST ÖLÇÜM" yorumu, blame
    /// `06c8a8bc`). Ama `sheen` ÇAĞRILIYOR — yani ölü-kod grep'inde GÖRÜNMEZ.
    /// ⚠ Dürüst sınır: o yorum `bestScore`ten bahsediyor, eşik `rawCombo`ya
    /// bakıyor; **aynı büyüklük değil**. Mertebe farkı (10⁷ ↔ 10²) argümanı
    /// taşıyor ama kesin kanıt `rawCombo`nun prod dağılımıdır ve O VERİ YOK.
    /// Bu yüzden eşik DEĞİŞTİRİLMEDİ — ölçülmemiş bir şeye dokunmak, ölçmek
    /// değildir. Veri gelirse kalem yeniden açılır.
    var fillGradient: AnyShapeStyle {
        switch self {
        case .idle, .spark:
            return AnyShapeStyle(Color.comboSparkSlate)
        case .combo:
            return AnyShapeStyle(LinearGradient(
                colors: [Color.comboComboUst, Color.brandCyan],
                startPoint: .top, endPoint: .bottom))
        case .high:
            return AnyShapeStyle(LinearGradient(
                colors: [Color.comboHighUst, Color.brandAmber],
                startPoint: .top, endPoint: .bottom))
        case .massive:
            return AnyShapeStyle(LinearGradient(
                colors: [Color.comboMassiveUst, Color.comboMassiveAlt],
                startPoint: .top, endPoint: .bottom))
        case .legendary:
            return AnyShapeStyle(LinearGradient(
                colors: [Color.comboLegendaryUst, Color.comboLegendaryAlt],
                startPoint: .top, endPoint: .bottom))
        case .primal:
            return AnyShapeStyle(LinearGradient(
                colors: [Color.comboPrimalUst, Color.comboPrimalAlt],
                startPoint: .top, endPoint: .bottom))
        case .mythic:
            return AnyShapeStyle(LinearGradient(
                colors: [Color.comboMythicUst, Color.comboMythicAlt],
                startPoint: .top, endPoint: .bottom))
        case .godlike:
            return AnyShapeStyle(LinearGradient(
                colors: [Color.comboGodlikeUst, Color.comboGodlikeAlt],
                startPoint: .top, endPoint: .bottom))
        case .transcendent:
            // Gold shimmer — D3 set item kalitesi
            return AnyShapeStyle(LinearGradient(
                colors: [Color.comboTranscendentUst, Color.brandAmberBright, Color.comboTranscendentAlt],
                startPoint: .top, endPoint: .bottom))
        case .absolute:
            // Beyazdan altın'a — uppermost tier
            return AnyShapeStyle(LinearGradient(
                colors: [.white, Color.comboTranscendent, Color.brandAmber],
                startPoint: .top, endPoint: .bottom))
        }
    }

    /// Glow shadow radius — tier yükseldikçe halo büyür.
    var glowRadius: CGFloat {
        switch self {
        case .idle:         return 0
        case .spark:        return 2
        case .combo:        return 6
        case .high:         return 10
        case .massive:      return 14
        case .legendary:    return 18
        case .primal:       return 22
        case .mythic:       return 26
        case .godlike:      return 30
        case .transcendent: return 34
        case .absolute:     return 40
        }
    }

    /// Static base scale — yüksek tier'lar slightly büyük gösterilir.
    var scale: CGFloat {
        switch self {
        case .idle, .spark, .combo, .high: return 1.0
        case .massive:      return 1.02
        case .legendary:    return 1.04
        case .primal:       return 1.06
        case .mythic:       return 1.08
        case .godlike:      return 1.10
        case .transcendent: return 1.12
        case .absolute:     return 1.15
        }
    }

    /// Label tracking (letter-spacing) — yüksek tier'larda daha geniş, premium.
    var tracking: CGFloat {
        switch self {
        case .idle, .spark, .combo: return 3
        case .high, .massive:       return 3.5
        case .legendary, .primal:   return 4
        case .mythic, .godlike:     return 4.5
        case .transcendent, .absolute: return 5
        }
    }
}

#Preview {
    LFAPlayView()
        .environmentObject(MainFlowRouter())
        .environmentObject(AuthViewModel())
        .environmentObject(LFAStore())
        .environmentObject(LFAViewModel())
        .environmentObject(UserViewModel())
        .environmentObject(SignalViewModel())
        .environmentObject(DisclaimerViewModel())
        .environmentObject(TutorialCoordinator())
}

/// W8/BLOK A — LFA tap sıcak yolunun gözlemsiz karalama defteri.
/// SwiftUI bu kutunun mutasyonlarını GÖRMEZ (bilinçli): içeriği hiçbir
/// view okumaz; ekrana giden tek türev liveAPS'tir ve o ayrı @State'tir.
/// Buraya view'ın okuduğu bir alan TAŞINMAZ — taşınırsa ekran donuk kalır.
final class LFATapScratch {
    var coachTapCounter: Int = 0
    var apsTaps: [Date] = []
}
