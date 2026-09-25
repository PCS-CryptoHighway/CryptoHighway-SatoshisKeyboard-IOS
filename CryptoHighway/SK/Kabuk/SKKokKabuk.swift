//
//  SKKokKabuk.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu (M1-B2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  SK kabuğunun KÖKÜ: beş dünyalı native TabView + çekmece kardeşi.
//
//  ═══ NEDEN `MainTabView`İN İÇİNDE BİR DAL DEĞİL ═══════════════════════════
//  `MainTabView`in gövdesi Xcode 27'nin tip denetleyicisi pes ettiği için
//  `let` duraklarına bölünmüş durumda (o dosyanın kendi başlığı, hüküm
//  21.259). İki sekme + ikinci bir çekmece kardeşi + bir kabuk dalı o
//  bütçeyi ikinci kez zorlardı ve hata EKLENEN SATIRDA çıkmazdı.
//
//  Ama asıl sebep bütçe değil: kabul ölçütü *"Pro temasında Classic kabuk
//  DEĞİŞMEMİŞ"* diyor. Ayrı kök, o cümleyi bir ümit olmaktan çıkarıp
//  `git diff --stat`e çevirir — **`MainTabView.swift` 0 satır.** Classic'i
//  ölçen dört nöbet (`kok_gozlem_guard` · `root_purity_guard` ·
//  `sayfa_kenari` · `kok_kabuk_normalize_guard`) dünkü şeyi ölçmeye
//  devam eder.
//
//  ⚠ TÖRENLER (2026-09-22, denetim #21): B2'de bu kökte ortak tören/overlay
//    host'ları YOKTU ("bir sıra" diye yazılmıştı). B4 anahtarı canlandırınca
//    o sıra bir eksiltmeye dönüştü. Artık `SKKokKatmani` (ayrı dosya) Classic
//    kökünün host'larını, disclaimer'ını ve kök yan etkilerini BU köke takar;
//    ikizlik `sk_kok_katmani_guard`la kilitli.
//
//  ═══ KÖK NEYİ GÖZLER ══════════════════════════════════════════════════════
//   · `router` — beş yığının binding'i, Pro'nun coin'i ve (#42) dışarıdan
//     yazılan `selectedBottomTab` — CH ekranları "Pro'ya geç" derken bunu
//     yazar; kök onu dünyaya çevirir (Classic de gözler: `MainTabView:904`).
//   · `durum`  — YALNIZ `mod`, çünkü SOL TUŞUN ADI modun adıdır (§0.3).
//     Bu gözlem kasıtlı ve ölçülü: pil dokunuşu saniyede en fazla bir kez
//     olan, oyuncunun BİLEREK yaptığı bir harekettir. Build 214'ün dersi
//     yüksek frekanslı yayınlarla ilgiliydi (kaydırma karesi, fiyat tiki);
//     ray satırı ve üst çubuk o yüzden kendi dar yayıncılarını okur, kök
//     onları GÖRMEZ.
//

import SwiftUI

struct SKKokKabuk: View {
    @EnvironmentObject private var router: MainFlowRouter
    @ObservedObject private var durum = SKKabukDurumu.ortak

    @State private var dunya: SKDunya = SKKokKabuk.acilisDunyasi
    @State private var cekmeceAcik = false
    /// ⓘ sayfasının tek durumu. Çekmecenin `Bool`uyla aynı cinsten: kökte
    /// TEK bir `@State`, açılış bir `Environment` kapanışı, sayfanın kendisi
    /// `ZStack`in kardeşi. Sebep `SKBilgiSayfasi`nin başlığında yazılı.
    @State private var bilgiIstegi: SKBilgiIstegi?
    /// Her dünyanın tekrar basış sayacı (Reader KARARI 2026-09-23). Yalnız
    /// oyuncunun BİLEREK yaptığı dokunuşla artar — build 214'ün yüksek
    /// frekans dersine girmez.
    @State private var tekrarBasis: [SKDunya: Int] = [:]
    /// Her dünyanın son GEÇEN tekrar basışı — fren için (Reader 2026-09-24).
    @State private var sonTekrarBasis: [SKDunya: Date] = [:]
    /// Kuşanılan doktrin — sekme tintinin kimlik dalı. Classic kökü de AYNI
    /// anahtarı `@AppStorage` ile okur (kök @AppStorage-yalnız kuralı: yeni
    /// `ObservableObject` aboneliği yok; değer oyuncu kuşanınca değişir).
    @AppStorage("identityAmbienceLine") private var wornAmbienceRaw: String = ""

    /// ⚠ GÖRÜNÜM `body`DEN ÖNCE KURULUR. İlk denemede çağrı `onAppear`daydı
    ///   ve çubuk AÇIK GRİ kaldı: `UITabBar.appearance()` bir PROXY'dir,
    ///   yalnız o noktadan SONRA doğan çubukları boyar — `onAppear` çubuk
    ///   çoktan doğduktan sonra koşar. Ölçüldü (karne karesi), tahmin değil.
    init() { Self.sekmeCubuguGorunumu() }

    var body: some View {
        ZStack {
            TabView(selection: secim) {
                ForEach(SKDunya.allCases) { d in
                    SKDunyaSekmesi(dunya: d, tekrar: tekrarBasis[d, default: 0])
                        .tabItem {
                            Label(AppLocale.t(d.dilAnahtari(mod: durum.mod),
                                              value: d.etiket(mod: durum.mod)),
                                  systemImage: d.ikon(mod: durum.mod))
                        }
                        .tag(d)
                }
            }
            // iOS 26'nın kendi yüzen sekme çubuğu — M0 taslağının
            // `.tabbar.five` kapsülü (yuvarlak, bulanık, alttan 20) tam olarak
            // BU şeklin taklidiydi. İkinci bir çubuk yazılmaz.
            // ⚠ SİSTEM ÇUBUĞU GİZLİ, KAPSÜL SK'NİN (2026-09-25, Reader'ın
            //   Instagram kaydıyla): `.onScrollDown` sola küçülür, sistem
            //   çubuğu ölçeklenemez; `SKAltNavigator` aynı yerde aynı boyda
            //   çizilir (`SKAltKapsul`, içeriğin inset'i) ve kaydırınca %85'e
            //   KÜÇÜLÜR, kaybolmaz. Her dünyanın yığını `.toolbar(.hidden,
            //   for: .tabBar)` taşır (aşağıda). Classic native çubuğu korur.
            .tint(tabRengi)
            // Kapsülün dünyası ve dokunuşu — `SKAltNavigator` içerikte
            // (`SKAltKapsul`), kökten Environment ile okur.
            .environment(\.skSeciliDunya, dunya)
            .environment(\.skSekmeSec, { secim.wrappedValue = $0 })
            .environment(\.skCekmeceAc, { cekmeceAcik = true })
            .environment(\.skBilgiAc, { bilgiIstegi = $0 })

            SKCekmece(acik: $cekmeceAcik)
            SKBilgiSayfasi(istek: $bilgiIstegi)
            // KAYNAK İZİ balon katmanı — ⓘ sayfasının da ÜSTÜNDE (sayfadaki
            // kodların balonu sayfanın önünde açılır). Yaprak: kendi
            // yayıncısını kendisi gözler, kökün gövdesine reaktif kaynak girmez.
            SKIzBalonKatmani(sahne: SKIzBalonu.kokSahnesi)
                // 2. kademenin "HOW IT WORKS" satırı ⓘ sayfasını buradan açar
                // (değerden ⓘ'ye; DERSLER KARAR 16). Aynı durum, aynı kapanış.
                .environment(\.skBilgiAc, { bilgiIstegi = $0 })
        }
        // Sahne: bu kökün altındaki her `SKIzKodu` çizilir. Classic bu değeri
        // hiç yazmaz ⇒ paylaşılan CH ekranlarında Classic'te kod görünmez.
        .environment(\.skIzSahnesi, SKIzBalonu.kokSahnesi)
        // 🔴 RENK ŞEMASI (2026-09-25, ölçüldü): bu kök şema bildirmiyordu;
        //   simülatör `light` iken iOS 26 cam sekme çubuğu AÇIK GRİ, üst
        //   camın malzemesi açık çiziliyordu. Classic `.preferredColorScheme`
        //   ile `.dark` bildirir (`MainTabView` SEMBOL `selectedColorScheme`).
        //   SK'de şema TEMANIN zeminini izler (`SKTema.renkSemasi`). Tema
        //   değişimi bugün yeniden açılışla tam olur (`TemaYonetici` başlığı),
        //   o yüzden statik okuma; kökte yeni reaktif kaynak yok.
        .preferredColorScheme(TemaYonetici.ortak.tema.renkSemasi)
        // M1-B4 · kare argümanı (DEBUG-only) — Classic çekmecesiyle AYNI
        // kapı, çünkü iki çekmecenin karesi aynı koşuda alınmalı; iki ayrı
        // alet iki ayrı kareyi kıyaslanamaz kılardı. Gerekçe `SKKareProbu`da.
        .skKareProbu(cekmece: $cekmeceAcik)
        // #21 · #44 — Classic kökünün törenleri, disclaimer'ı, yan etkileri.
        .skKokKatmani(cekmeceAcik: $cekmeceAcik)
        // #42 — dışarıdan yazılan sekme (deep link, "Pro'ya geç" düğmeleri,
        // ActivityView kartları) GÖRÜNEN dünyayı değiştirir; yoksa push'lar
        // görünmeyen yığına giderdi. Kökün kendi yazdığı değer aynı dünyaya
        // döner, yani döngü yok.
        .onChange(of: router.selectedBottomTab) { _, yeni in disaridanSekme(yeni) }
        // #45 · #46 — fiyat sürücüsü ve ambiyans görünen dünyayı izler.
        .onChange(of: dunya) { _, _ in dunyaYanEtkileri() }
        .onChange(of: durum.pilDegeri(.train, proCoin: "")) { _, _ in dunyaYanEtkileri() }
        .onDisappear {
            // Kök sökülürken (kabuk değişimi) Pro sürücüsü açık kalmasın.
            PriceTickService.shared.setProTabVisible(false)
        }
        .onAppear {
            router.activeTab = dunya.yigin
            router.selectedBottomTab = dunya.yigin
            dunyaYanEtkileri()
            // 🔴 ÖLÇÜM ALETİ İKİNCİ KABUKTA DA OLMAK ZORUNDA. HUD ayrı bir
            //   `UIWindow`da yaşar ve `FPSCounterWindow.sync()` ile doğar;
            //   çağrı Classic'te `MainTabView:1324`te. SK kökü çağırmasaydı
            //   yeni kabuğun kare hızı ÖLÇÜLEMEZDİ — ve ölçülemeyen bir
            //   kabuk "sorun yok" ile "bakamadım"ı aynı şekle sokardı.
            //   Statik çağrı; reaktif bağ değil (build 214 kuralı korunur).
            //   Sayaç varsayılan KAPALI: oyuncuya hiçbir şey görünmez.
            FPSCounterWindow.sync()
            FrameRatePump.senkronize()
            // KAYNAK İZİ kaydı kabuk açılırken BİR KEZ istenir (Reader TF 2005
            // kusur 4: ilk balon "CONNECTING…" bekliyordu — kayıt ilk dokunuşta
            // isteniyordu). Tek GET, bellekte; OFFLINE ise balon yine dener.
            SKKaynakIziDeposu.ortak.yukle()
            Self.kareArgumaniyla(&bilgiIstegi, dunya: dunya,
                                 pilDegeri: durum.pilDegeri(dunya, proCoin: router.proSelectedCoin))
            Self.yolArgumaniyla(router)
            Self.tekrarBasisArgumaniyla(secim, dunya: dunya)
        }
    }

    /// 🔴 KARE ARGÜMANI — DEBUG-ONLY, VE NİYE VAR.
    ///
    /// ⓘ sayfasının karesi bir DOKUNUŞ gerektirir; `xcrun simctl`in dokunma
    /// yeteneği yok ve bu Mac'in `xcode-select`i CommandLineTools'u gösteriyor
    /// (proje `CLAUDE.md` §9: **değiştirilmez**), yani yerel simülatör sürücüsü
    /// de kapalı. Açılışta sayfayı kurmak, kareyi ölçülebilir kılan tek yol.
    ///
    /// Emsal `-kabukProbe` (h.51, Reader onayı 2026-09-21): DEBUG-only,
    /// sahte veri yok, ağa yazma yok. Burada da öyle — argüman yalnız
    /// KATALOGDA GERÇEKTEN VAR OLAN bir kimliği açabilir; olmayan bir kimlik
    /// sessizce yutulur, uydurma sayfa doğmaz.
    ///
    /// ⚠ RELEASE'te bu kod DERLENMEZ. Kare aracı üründe bir kapı bırakmaz.
    private static func kareArgumaniyla(_ istek: inout SKBilgiIstegi?,
                                        dunya: SKDunya, pilDegeri: String) {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        guard let ix = a.firstIndex(of: "-sk_bilgi"), ix + 1 < a.count else { return }
        let kimlik = a[ix + 1]
        guard SKBilgiKatalog.sayfa(kimlik) != nil else { return }
        // Canlı değerler kare için YENİDEN ÜRETİLMEZ: ray satırının çağırdığı
        // üreticinin ta kendisi çağrılır. Karede görünen sayı, dokunuşla
        // görünecek sayının taklidi değil aynısıdır.
        let canli = kimlik == dunya.pil.bilgiKimligi
            ? SKRayBilgisi.canli(dunya: dunya, pilDegeri: pilDegeri)
            : []
        istek = SKBilgiIstegi(kimlik: kimlik, canli: canli)
        #endif
    }

    /// 🔴 YOL ARGÜMANI — `-sk_yol <ad>`, M1-B5'in kare kapısı. DEBUG-ONLY.
    ///
    /// M1-B5'in karnesi *"Activity, YENİ kabuğun içinde"* der. Activity SK'de
    /// bir dünya kökü DEĞİLDİR (§0.3: beş dünya Fun/Ranked · Train · Keyboard ·
    /// Signal · Pro); çekmeceden itilen bir CH ekranıdır (`SKYol.activity`).
    /// İtmek bir DOKUNUŞ ister ve bu Mac'te simülatör sürücüsü kapalı
    /// (`xcode-select` CommandLineTools, proje `CLAUDE.md` §9 — değiştirilmez).
    /// Aynı duvara `-sk_bilgi` (B3) ve `-sk_cekmece` (B4) da çarptı; aynı
    /// çözüm alınıyor.
    ///
    /// ⚠ KAPI GERÇEK YOLU ÇAĞIRIR: `SKYol.yurut(_:)` — çekmece satırına
    ///   dokunulduğunda koşan kodun ta kendisi, taklidi değil. Ölçülen şey
    ///   dokunuşun çağıracağı koddur.
    ///
    /// ⚠ `SKYol(rawValue:)` bilinmeyen bir adı sessizce yutar: uydurma ekran
    ///   doğmaz, kare boş kalır ve ölçen kişi eksiği görür.
    ///
    /// ⚠ GECİKME ÖLÇÜLDÜ, SEÇİLMEDİ. İlk hâl `DispatchQueue.main.async` idi ve
    ///   İŞE YARAMADI: konsol *"itildi tab=main yol=[…activity]"* bastı, yani
    ///   yığın DOĞRU, ama ekran dünyanın kökünde kaldı — `NavigationStack`
    ///   kökün ilk kurulumunu bitirmeden gelen itişi yutuyor. Sayı bir tahmin
    ///   değil, iki koşunun farkıdır (async → kök · 1,5 sn → Activity).
    ///   Emsal: `-sk_kabuk_degis`in 5 sn'si (B4), aynı sınıf bekleyiş.
    ///
    /// ⚠ RELEASE'te bu kod DERLENMEZ.
    /// Kök kurulumunun bitmesini bekleyen süre — ölçümü yukarıda.
    private static let yolGecikmesi: TimeInterval = 1.5

    private static func yolArgumaniyla(_ router: MainFlowRouter) {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        guard let ix = a.firstIndex(of: "-sk_yol"), ix + 1 < a.count,
              let yol = SKYol(rawValue: a[ix + 1]) else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + SKKokKabuk.yolGecikmesi) {
            yol.yurut(router)
        }
        #endif
    }

    /// 🔴 FREN ARGÜMANI — `-sk_tekrar_probe`, DEBUG-ONLY (Reader 2026-09-24).
    ///
    /// Frenin kanıtı 0,5 sn içinde İKİ dokunuş ister; simülatör aracının iki
    /// dokunuşu arası bundan uzun (ölçüldü: üç dokunuş üçü de geçti). Argüman
    /// sekme bağlamasının GERÇEK `set`ini çağırır — oyuncunun dokunuşunun
    /// koştuğu kodun ta kendisi: +2 sn'de 150 ms arayla üç basış (ilki geçer,
    /// ikisi frenlenir), +3,5 sn'de bir basış (geçer).
    /// ⚠ RELEASE'te bu kod DERLENMEZ.
    private static func tekrarBasisArgumaniyla(_ secim: Binding<SKDunya>, dunya: SKDunya) {
        #if DEBUG
        guard ProcessInfo.processInfo.arguments.contains("-sk_tekrar_probe") else { return }
        for gecikme in [2.0, 2.15, 2.3, 3.5] {
            DispatchQueue.main.asyncAfter(deadline: .now() + gecikme) {
                secim.wrappedValue = dunya
            }
        }
        #endif
    }

    /// 🔴 SEKME ÇUBUĞU GÖRÜNÜMÜ — VE ÖLÇÜLEN SINIRI.
    ///
    /// Classic çubuğunu `UITabBar.appearance()` üzerinden kuruyor
    /// (`MainTabView` SEMBOL `configureTabBarAppearance`); o metot `private`,
    /// yani çağırmanın tek yolu o dosyaya dokunmaktı. Burada aynı iş
    /// TEMADAN okunarak yapılır (`rdlZemin` %78 — M0 taslağının `.tabbar`
    /// kuralı: `color-mix(in srgb, var(--panel) 78%, transparent)`).
    ///
    /// ⚠ BU ÇAĞRININ iOS 27 SİMÜLATÖRÜNDE ÖLÇÜLEBİLİR BİR ETKİSİ YOK.
    ///   Karne karesi üç kez alındı: (1) çağrı `onAppear`da, (2) çağrı
    ///   `init`te, (3) Classic'in reçetesinin BİREBİR aynısıyla — üçü de
    ///   AYNI açık gri kapsülü verdi. Yani iOS 26+ yüzen cam çubuğu
    ///   `backgroundColor`u yok sayıyor; Classic'in karesinde çubuğun koyu
    ///   görünmesi ARKASINDAKİ İÇERİKTEN geliyor (cam onu kırıyor), bu
    ///   ayardan değil. SK kareleri bugün boş gövdelerle alındığı için
    ///   kıracak bir şey yok.
    /// ⚠ NE ÖLÇÜLEMEDİ: taban iOS 17.6 ve orada çubuk YÜZEN DEĞİL; bu ayar
    ///   oradaki çubuğu boyar. Elimizde 17.x runtime olmadığı için
    ///   doğrulanmadı ve "çalışıyor" DENMEDİ.
    /// ⇒ Çağrı DURUYOR (eski sürümlerin çubuğu için doğru şey), ama karneye
    ///   bakan kişi gri kapsülü bir kusur sanmasın diye sebebi burada yazılı.
    ///   Gerçek gövdeler M1-D'de gelince cam onları kıracak.
    private static func sekmeCubuguGorunumu() {
        let g = UITabBarAppearance()
        g.configureWithTransparentBackground()
        g.backgroundColor = UIColor(Color.rdlZemin).withAlphaComponent(0.78)
        g.shadowColor = UIColor(Color.rdlCizgi)
        UITabBar.appearance().standardAppearance = g
        UITabBar.appearance().scrollEdgeAppearance = g
        UITabBar.appearance().unselectedItemTintColor = UIColor(Color.rdlSoluk)
    }

    // ── Dışarıdan sekme (#42) ────────────────────────────────────────────

    /// `BottomTab` → dünya: `SKDunya.yigin`in tersi. Classic anlamı korunur:
    /// `.streak` = "LFA dōjō'suna git" ⇒ Train dünyası VE pili DŌJŌ (Lessons
    /// pilinde Train'in kökü LFAPlayView değildir; oyuncu dojo isteyip boş
    /// bir dünyaya düşerdi).
    private func disaridanSekme(_ tab: BottomTab) {
        guard let hedef = SKDunya.allCases.first(where: { $0.yigin == tab }) else { return }
        if hedef == .train, tab != dunya.yigin, durum.pilDegeri(.train, proCoin: "") != "dojo" {
            durum.sec(.train, "dojo")
        }
        if hedef != dunya { dunya = hedef }
        if router.activeTab != tab { router.activeTab = tab }
    }

    // ── Dünya yan etkileri (#45 · #46) ───────────────────────────────────

    /// Classic `MainTabView:833-837` (fiyat sürücüsü) ve `:918-920`
    /// (ambiyans) karşılığı. Ambiyans GÖRÜNEN CH ekranını izler: Pro kökü
    /// `CryptoView` (.pro), Train·DŌJŌ kökü `LFAPlayView` (.lfa); öteki
    /// dünyaların kökü bugün CH ekranı değil ⇒ `.menu`. SK'nin kendi ses
    /// politikası M1-C'de (SKSesSentezi) gelir; o gün bu eşleme değişir.
    private func dunyaYanEtkileri() {
        // Yeni dünyaya gizli çubuklarla düşülmez (üst cam + alt navigatör).
        NavigatorKuculmesi.skKabuk.sifirla()
        PriceTickService.shared.setProTabVisible(dunya == .pro)
        AmbienceManager.shared.transition(to: Self.ambiyans(dunya, trainPili: durum.pilDegeri(.train, proCoin: "")))
    }

    static func ambiyans(_ d: SKDunya, trainPili: String) -> AmbienceTrack {
        switch d {
        case .pro:                              return .pro
        case .train where trainPili == "dojo":  return .lfa
        default:                                return .menu
        }
    }

    // ── Açılış dünyası ───────────────────────────────────────────────────

    /// Uyanış "Open the terminal" ile Fun › Terminal'e iner (§0.3), yani
    /// kabuğun açılış dünyası `terminal`dir. Ölçüm argümanı (`-sk_dunya`)
    /// yalnız kare çekimi içindir.
    private static var acilisDunyasi: SKDunya {
        let a = ProcessInfo.processInfo.arguments
        if let ix = a.firstIndex(of: "-sk_dunya"), ix + 1 < a.count,
           let d = SKDunya(rawValue: a[ix + 1]) {
            return d
        }
        return .terminal
    }

    // ── Sekme seçimi ve kendi tuşu ───────────────────────────────────────

    private var secim: Binding<SKDunya> {
        Binding(
            get: { dunya },
            set: { yeni in
                guard yeni != dunya else { kendiTusu(yeni); return }
                // Yön-ölçekli geçiş: içeri `.medium`, dışarı `.light`
                // (Classic'in `zincirSirasi` haptiği, aynı doktrin §2.7).
                let sira = SKDunya.allCases
                let e = sira.firstIndex(of: dunya) ?? 0
                let y = sira.firstIndex(of: yeni) ?? 0
                hapticFeedback(style: y > e ? .medium : .light)
                dunya = yeni
                router.activeTab = yeni.yigin
                router.selectedBottomTab = yeni.yigin
            }
        )
    }

    /// Bulunduğun dünyanın tuşu (plan §0.3 · Reader KARARI 2026-09-23).
    ///
    /// 🔴 BU TUŞ ÇEKMECE AÇMAZ. Reader, telefonda 2.0 (2001): *"alt
    ///   navigatörün HİÇBİR tuşu çekmeceyi açmaz."* Çekmece üst çubuktan
    ///   açılır (`skCekmeceAc` → `SKUstBar`). Bu fonksiyonda `cekmeceAcik`
    ///   geçerse `sk_kabuk_sozlesme_guard` Y4 kırmızı yanar.
    ///
    /// BİRİNCİ KADEME — itilmiş ekran varsa köke dönülür (h.50, değişmedi).
    ///
    /// İKİNCİ KADEME — kökteyken:
    ///   · Pro: tepeye + coin döngüsü BTC→ETH→SOL. Classic'in birebir aynısı
    ///     (`MainTabView` ikisini birlikte gönderir); coin değişimi grafiği
    ///     yeniden çeker, yani Pro'nun yenilemesi budur.
    ///   · Öteki dört dünya: o dünyanın sayacı artar (`skTekrarBasis`).
    ///     Dinleyenler: üst çubuk ($ zorla · zil · streak tazelenir; gold
    ///     ZORLANMAZ — gerekçe `SKUstBarKoprusu`nda)
    ///     ve kaydırılabilir kök (bugün `Signal`: tepeye kayar + `refreshView`).
    ///     Kaydırması ve verisi olmayan kök (bekleyen dünya, LFA oyun
    ///     ekranı) için "tepe" zaten tepedir; o kökte yenilenen şey üst
    ///     çubuktur.
    private func kendiTusu(_ d: SKDunya) {
        if !router.activePathFor(d.yigin).isEmpty {
            router.popToRoot()
            return
        }
        switch d.kendiTusu {
        case .coinDongusu:
            router.proScrollToTopCounter += 1
            router.proCoinCycleCounter += 1
        case .tepeYenile:
            let simdi = Date()
            guard Self.frenGecer(simdi: simdi, son: sonTekrarBasis[d]) else {
                Self.tekrarBasisProbu(d, sayac: tekrarBasis[d, default: 0], frenlendi: true)
                return
            }
            sonTekrarBasis[d] = simdi
            hapticFeedback()
            tekrarBasis[d, default: 0] += 1
        }
        Self.tekrarBasisProbu(d, sayac: tekrarBasis[d, default: 0], frenlendi: false)
    }

    /// 🔴 FREN (Reader 2026-09-24): aynı dünyanın tuşuna `tekrarBasisFreni`
    /// saniye içinde gelen ikinci basış YUTULUR — sayaç artmaz, haptik
    /// çalmaz, istek doğmaz. Parmak takılınca istek yağmuru olmasın diye.
    /// Yalnız `tepeYenile` dalında. Pro'nun coin döngüsü frenlenmez: Classic'in
    /// birebir aynısıdır ve Reader "Pro bugünkü hâliyle kalır" dedi (hızlı
    /// basış coin'i hızlı döndürür). Birinci kademe (popToRoot) da frenlenmez:
    /// köke dönüş istek doğurmaz.
    static let tekrarBasisFreni: TimeInterval = 0.5

    /// Saf karar — `sk_kabuk_sozlesme_guard` Y4f ve mutasyon sınavı okur.
    static func frenGecer(simdi: Date, son: Date?) -> Bool {
        guard let son else { return true }
        return simdi.timeIntervalSince(son) >= tekrarBasisFreni
    }

    /// DEBUG-ONLY ölçüm satırı: tekrar basışın simülatör kanıtı için —
    /// dünya, kademe ve o dünyanın sayacı. Çekmecenin açılmadığı konsolda
    /// değil KAREDE görülür (bu satır çekmece durumunu basmaz). Birinci
    /// kademede (popToRoot) basılmaz. Release'te DERLENMEZ.
    private static func tekrarBasisProbu(_ d: SKDunya, sayac: Int, frenlendi: Bool) {
        #if DEBUG
        print("[skTekrarBasis] dunya=\(d.rawValue) kademe=\(d.kendiTusu) sayac=\(sayac)"
              + (frenlendi ? " FRENLENDİ" : ""))
        #endif
    }

    /// Sekme tinti — Classic'in DİNAMİK tinti, SK rolleriyle; her dünya
    /// KENDİ rengini alır (Reader TF 2005 kusur 3: *"hepsi aynı renk olmuş"*).
    ///
    /// Classic `MainTabView` SEMBOL `currentTabTint`in iki VERİ dalı aynen
    /// (veri rengi kimliği yener):
    ///   · Pro → coin rengi (piyasanın kimliği, tema rolü değil — iki kabukta aynı)
    ///   · Fun/Ranked (Terminal yığını) → aksiyon tuşunun rengi: BUY = SK'nin
    ///     long/yukarı rolü `rdlVeri` (h.47), SELL = `rdlZarar`.
    /// Classic'in üçüncü dalı ("öteki tab'lar → kuşanılan doktrin, yoksa
    /// tek marka rengi") SK'de ÜÇ dünyayı aynı renge boyuyordu — kusurun
    /// kaynağı buydu. SK'de o üç dünya rol tablosundan kendi rengini alır
    /// (roller `Color.swift` `rdl*` belgesinden, yeni renk icat edilmedi):
    ///   · Train    → `rdlAmber`   (altın: kazanılan ders, TP)
    ///   · Keyboard → `rdlMenekse` (kimlik rolü: klavye oyuncunun kimliğidir);
    ///                kuşanılan doktrin varsa onun aksanı — Chrome Dalga 6
    ///                kazanımı yalnız kimliğin evinde kalır
    ///   · Signal   → `rdlVurgu`   (LIVE rolü: sinyal canlıdır)
    /// Beş seçili kare yan yana: `karne/akici/` (DURUM). Classic 0 satır.
    private var tabRengi: Color {
        Self.tabRengi(dunya, proCoin: router.proSelectedCoin,
                      buy: router.terminalIsBuyMode, worn: wornAmbienceRaw)
    }

    /// Saf karar — kök (`.tint`, içeriğin vurgusu) ve `SKAltNavigator`
    /// (kapsülün seçili tuşu) aynı fonksiyonu okur; iki yerde iki renk olmaz.
    static func tabRengi(_ dunya: SKDunya, proCoin: String, buy: Bool, worn: String) -> Color {
        switch dunya {
        case .pro:
            switch proCoin {
            case "BTC": return .coinBTC
            case "ETH": return .coinETH
            case "SOL": return .coinSOL
            default:    return .rdlVurgu
            }
        case .terminal:
            return buy ? .rdlVeri : .rdlZarar
        case .train:
            return .rdlAmber
        case .keyboard:
            return IdentitySet(rawValue: worn)?.accent ?? .rdlMenekse
        case .signal:
            return .rdlVurgu
        }
    }
}

// MARK: - Bir dünya sekmesi

/// Her dünya AYRI bir `struct`tır ve sebebi ölçüye dayanır: beş sekmenin
/// `NavigationStack` + `tabItem` + `tag` zinciri tek gövdeye yazılsaydı
/// kökün tip denetleme bütçesi Xcode 27'de ikinci kez zorlanırdı. Burada
/// kökün gövdesinde tek satır kalıyor.
private struct SKDunyaSekmesi: View {
    let dunya: SKDunya
    /// Bu dünyanın tekrar basış sayacı — yığının TAMAMINA iner (kök ekran +
    /// kabuğun üst çubuğu). Öteki dünyaların sayacı buraya gelmez.
    let tekrar: Int

    @EnvironmentObject private var router: MainFlowRouter
    @ObservedObject private var durum = SKKabukDurumu.ortak

    private var pilDegeri: String {
        durum.pilDegeri(dunya, proCoin: router.proSelectedCoin)
    }

    var body: some View {
        NavigationStack(path: yol) {
            SKDunyaKoku(dunya: dunya, pilDegeri: pilDegeri)
                .skRotaHedefleri(router: router)
                .enableFullSwipeBack()
                .skKabugu(dunya, etkinCip: dunya.ray(pilDegeri).first?.ad)
        }
        .environment(\.skTekrarBasis, tekrar)
        // Sistem sekme çubuğu SK'de çizilmez — kapsül `SKAltKapsul`
        // (içeriğin inset'i). Classic'in `.toolbar(.visible…)`i orada.
        .toolbar(.hidden, for: .tabBar)
        // Bir ekran itilince ya da köke dönülünce çubuklar tam boya döner:
        // kaydırma kaynağı yalnız dünyanın kökünde, itilen ekranda gizli
        // kalan bir navigatör geri çağrılamazdı.
        .onChange(of: yol.wrappedValue.count) { _, _ in NavigatorKuculmesi.skKabuk.sifirla() }
    }

    private var yol: Binding<[MainFlowRouter.Screen]> {
        switch dunya.yigin {
        case .main:     return $router.mainPath
        case .streak:   return $router.streakPath
        case .lfa:      return $router.lfaPath
        case .activity: return $router.activityPath
        case .pro:      return $router.proPath
        }
    }
}
