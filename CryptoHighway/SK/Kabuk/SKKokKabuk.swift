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
    /// Kökün OKUDUĞU tek alan Train pili (`altPil[.train]` → ambiyans); sol
    /// tuşun adı (mod) artık kökte okunmaz (sk-gezinme: `.tabItem` gitti).
    /// ⚠ Ama `@ObservedObject` NESNENİN TAMAMINI gözler (DENETIM-M1B #53):
    ///   `mod` ya da herhangi bir `altPil` değişimi kökü yeniden değerlendirir.
    ///   Kabul gerekçesi: ikisi de oyuncunun bilerek yaptığı düşük frekanslı
    ///   dokunuşla değişir (pil/mod seçimi), sıcak yolda yayın yok.
    /// #476 (ölçüldü, Release): o kabul FUN ↔ RANKED geçişinde tutmadı — kök her `mod` yazımında yeniden koşup ortam
    ///   kapanışlarını yeniden kuruyor, bütün ağaçta o anahtarları okuyan görünümler (geçiş başına 22 `SKBilgiDugmesi`)
    ///   yeniden değerlendiriliyordu. Kök artık yalnız okuduğu DİLİMİ gözler (`SKKabukDilimi.kok`: dünya isteği +
    ///   Train pili); `durum` gözlemsiz erişimdir, değerler aynı tek kaynaktan okunur. Train pili dilimin KENDİ
    ///   alanından okunur (`dilim.trainPili`): gözlenen bağın kökte okunan bir property'si vardır (`kok_gozlem_guard`).
    @ObservedObject private var dilim = SKKabukDilimi.kok
    private var durum: SKKabukDurumu { .ortak }

    @State private var dunya: SKDunya = SKKokKabuk.acilisDunyasi
    @State private var cekmeceAcik = false
    /// ⓘ sayfasının tek durumu. Çekmecenin `Bool`uyla aynı cinsten: kökte
    /// TEK bir `@State`, açılış bir `Environment` kapanışı, sayfanın kendisi
    /// törenler katmanının üstündeki overlay (Blok 463; `.sheet` değil, sebep
    /// `SKBilgiSayfasi`nin başlığında yazılı).
    @State private var bilgiIstegi: SKBilgiIstegi?
    /// Her dünyanın tekrar basış sayacı (Reader KARARI 2026-09-23). Yalnız
    /// oyuncunun BİLEREK yaptığı dokunuşla artar — build 214'ün yüksek
    /// frekans dersine girmez.
    @State private var tekrarBasis: [SKDunya: Int] = [:]
    /// Her dünyanın son GEÇEN tekrar basışı — fren için (Reader 2026-09-24).
    @State private var sonTekrarBasis: [SKDunya: Date] = [:]
    /// Her dünyanın "TEPEYE" kanalı (sk-gezinme 2026-09-26, A4 · Reader TF
    /// 2006 kusur 1: *"sayfa en üstten başlamıyor"*). `tekrarBasis`ten AYRI:
    /// yenileme yok, haptik yok, animasyon yok. Dünya GİRİŞİNDE ve dünya
    /// değişiminden hemen sonraki çift dokunuşta artar; kaydırılabilir
    /// kökler (`CryptoView`, `Signal`) dinler ve gerçek tepeye kayar.
    @State private var tepeye: [SKDunya: Int] = [:]
    /// Son dünya DEĞİŞİMİ — çift dokunuş penceresi için (A5): hedef sekmeye
    /// 0,4 sn içinde gelen ikinci dokunuş "kendi tuşu" sayılmaz.
    @State private var sonDunyaDegisimi: Date?
    /// Kuşanılan doktrin — sekme tintinin kimlik dalı. Classic kökü de AYNI
    /// anahtarı `@AppStorage` ile okur (kök @AppStorage-yalnız kuralı: yeni
    /// `ObservableObject` aboneliği yok; değer oyuncu kuşanınca değişir).
    @AppStorage("identityAmbienceLine") private var wornAmbienceRaw: String = ""

    /// ⚠ `UITabBar.appearance()` BURADAN SÖKÜLDÜ (sk-gezinme 2026-09-26, B2):
    ///   sistem çubuğu SK'de her dünyada gizli (`.toolbar(.hidden, for:
    ///   .tabBar)`, aşağıda), kapsül SK'nin (`SKAltNavigator`). Proxy'yi
    ///   boyamak hiçbir pikseli değiştirmiyordu (iOS 27 karesinde üç kez
    ///   ölçülmüştü) ama Classic'le PAYLAŞILAN global bir ayarı eziyordu.
    ///   iOS 17.6 dalı: çubuk orada da gizli — boyanacak çubuk yok.
    ///   Classic kendi görünümünü kendi kökünde kurar (`MainTabView`
    ///   SEMBOL `configureTabBarAppearance`), dokunulmadı.
    ///   `.tabItem` de gitti: gizli çubuğun etiketi hiç çizilmiyordu;
    ///   `tag` seçim için kalır (nöbet Y4e sayaç, `-sk_tekrar_probe`).

    var body: some View {
        ZStack {
            TabView(selection: secim) {
                ForEach(SKDunya.allCases) { d in
                    SKDunyaSekmesi(dunya: d,
                                   tekrar: tekrarBasis[d, default: 0],
                                   tepe: tepeye[d, default: 0])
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
            // ⓘ açıcısı burada DEĞİL: törenleri de kapsasın diye aşağıda,
            // `.skKokKatmani`nin dışında takılır (Blok 463).
            // Üst çubuk köprüsü TEK yerde (DENETIM-M1B #47, M1-E · E-2): beş
            // dünyanın çubuğu + itilen ekranların çubukları aynı depoyu okur;
            // ViewModel'leri okuyan köprü kökte bir kez takılır. Tekrar basış
            // sayacı beş dünyanın toplamı — her basış tek tazeleme doğurur.
            .modifier(SKUstBarKoprusu(tekrarBasis: tekrarBasis.values.reduce(0, +)))

            SKCekmece(acik: $cekmeceAcik)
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
        #if DEBUG
        // Blok 463 · ⓘ bağ probu (`-sk_bilgi_bag <kimlik>`): törenlerin hizasında
        // bir ⓘ + gerçek DojoReturn adaylığı. Gerekçe `SKBilgiBagProbu`da.
        .overlay { SKBilgiBagProbu() }
        #endif
        // ⓘ BAĞI TÖRENLERİN DE ÜSTÜNDE (Blok 463, IOS-OVERLAY-TI3D-PLAN Dilim 0):
        // açıcı `.skKokKatmani`den SONRA takılır, yani katmanın her host'u
        // (DojoReturn, Omegatsu, Welcome…) gerçek açıcıyı okur; önceden yalnız
        // TabView'a bağlıydı ve törendeki ⓘ no-op'tu (sim'de ölçüldü). Sayfa ve
        // iz balonu ondan da sonra bir overlay: tören açıkken sayfa törenin
        // ÜSTÜNDE çizilir. Sayfa açıcının dışında kalır (eskisi gibi kardeş).
        // `traumaShake` katmanın içinde: sayfa da tören gibi sarsılmaz.
        .environment(\.skBilgiAc, { bilgiIstegi = $0 })
        .overlay {
            ZStack {
                SKBilgiSayfasi(istek: $bilgiIstegi)
                // KAYNAK İZİ balon katmanı — ⓘ sayfasının da ÜSTÜNDE (sayfadaki
                // kodların balonu sayfanın önünde açılır). Yaprak: kendi
                // yayıncısını kendisi gözler, kökün gövdesine reaktif kaynak girmez.
                SKIzBalonKatmani(sahne: SKIzBalonu.kokSahnesi)
                    // 2. kademenin "HOW IT WORKS" satırı ⓘ sayfasını buradan açar
                    // (değerden ⓘ'ye; DERSLER KARAR 16). Aynı durum, aynı kapanış.
                    .environment(\.skBilgiAc, { bilgiIstegi = $0 })
            }
            // Sayfadaki `SKIzKodu`lar çizilsin — iç ZStack'teki sahnenin aynısı.
            .environment(\.skIzSahnesi, SKIzBalonu.kokSahnesi)
        }
        // #42 — dışarıdan yazılan sekme (deep link, "Pro'ya geç" düğmeleri,
        // ActivityView kartları) GÖRÜNEN dünyayı değiştirir; yoksa push'lar
        // görünmeyen yığına giderdi. Kökün kendi yazdığı değer aynı dünyaya
        // döner, yani döngü yok.
        .onChange(of: router.selectedBottomTab) { _, yeni in disaridanSekme(yeni) }
        // SK kanalından dünya isteği (router SK dalı → Signal dünyası, M1-E · E-2).
        .onChange(of: durum.dunyaIstegi) { _, d in
            guard let d else { return }
            secim.wrappedValue = d
            durum.dunyaIstegiAlindi()
            // dil-rol K8: çekmece satırı kendi dünyasında açılır — sekme şimdi değişti.
            durum.bekleyenAcilisiKos()
        }
        #if DEBUG
        // K4 375 pt ölçümü (yalnız `-sk_p10_375`, `SKP10GenislikOlcumu`; I-P11b `-sk_p11_375`, `SKP11GenislikOlcumu`) · tuş vitrini (`-sk_tus_vitrini`): kökün üstüne tek ölçüm yüzeyi; ağ/yazım yok.
        .overlay { if SKP10GenislikOlcumu.acik { SKP10GenislikOlcumu() } else if SKP11GenislikOlcumu.acik { SKP11GenislikOlcumu() } else if SKTusVitrini.acik { SKTusVitrini() } }
        // X232 Pro liste satırı vitrini (yalnız `-sk_pro_liste_vitrini`, `SKProListeVitrini`): ölü yüzeyin satırı gerçek veriyle.
        .overlay { if SKProListeVitrini.acik { SKProListeVitrini() } }
        #endif
        // #45 · #46 — fiyat sürücüsü ve ambiyans görünen dünyayı izler.
        .onChange(of: dunya) { _, _ in dunyaYanEtkileri() }
        // Train pili (Dōjō ↔ Lessons) ambiyansı değiştirir. PROPERTY okunur
        // (`altPil`), metot değil: kökün `durum`u gözlemesinin tek sebebi bu
        // satırdır (`kok_gozlem_guard`; `.tabItem` etiketi sk-gezinme'de
        // gittiğinden `durum.mod` artık burada okunmaz — sol tuşun adını
        // `SKAltNavigator` kendi okur).
        .onChange(of: dilim.trainPili) { _, _ in dunyaYanEtkileri() }
        .onDisappear {
            // Kök sökülürken (kabuk değişimi) Pro sürücüsü açık kalmasın.
            PriceTickService.shared.setProTabVisible(false)
        }
        .onAppear {
            #if DEBUG || SK_K4_ABLATION
            SKK4Kimlik.ortak.kokGorundu()   // Blok 371 Ö7-e ölçüm (`kimlik`): kök VC değişimi; varsayılan kapalı
            #endif
            // ⓘ kataloğu ARKA PLANDA (DENETIM-M1B #49): ilk SK karesi 36 JSON'u
            // ana iş parçacığında çözmesin. Açılışta SK ise `SKKabukSecimi.init`
            // zaten başlattı (boş döner); bu çağrı Classic'ten SK'ye dönüş için.
            // ⓘ ayağı katalogdan bağımsız sabittir, glif hazır olunca içine doğar.
            SKBilgiKatalog.onyukle()
            router.activeTab = dunya.yigin
            router.selectedBottomTab = dunya.yigin
            dunyaYanEtkileri()
            Self.perfEkranYaz(dunya)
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
            Self.yolArgumaniyla(router, dunya: dunya)
            Self.uiProbeArgumaniyla(router)
            Self.tekrarBasisArgumaniyla(secim, dunya: dunya)
            Self.ciftDokunusArgumaniyla(secim, acilis: dunya)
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

    private static func yolArgumaniyla(_ router: MainFlowRouter, dunya: SKDunya) {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        guard let ix = a.firstIndex(of: "-sk_yol"), ix + 1 < a.count,
              let yol = SKYol(rawValue: a[ix + 1]) else { return }
        // M3 · I4-A: yol, açık dünyanın rayında DÜNYA İÇİNDE açılan bir çipse
        // kare de o yoldan çekilir — `SKRaySatiri.cipGit`in çağırdığı seçimin
        // ta kendisi (itme yok, gecikme gerekmez). Öteki yollar itilir.
        let durum = SKKabukDurumu.ortak
        let pil = durum.pilDegeri(dunya, proCoin: router.proSelectedCoin)
        if let cip = SKRayKoku.cip(yol, dunya: dunya, pilDegeri: pil) {
            durum.cipSec(dunya, cip.ad)
            SKRayKoku.secildi(yol, router: router)
            return
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + SKKokKabuk.yolGecikmesi) {
            yol.yurut(router)
        }
        #endif
    }

    /// 🔴 `-uiProbe` SK KABUĞUNDA SESSİZDİ (Blok 262 ölçümü). Classic'in probe
    /// switch'i `MainTabView`dadır ve SK'de o kök hiç kurulmaz: `-uiProbe
    /// dayledger` Fun › Terminal'de kalıyor, kare "PROBE OK" adıyla TERMINAL'i
    /// gösteriyordu ve hiçbir satır uyarmıyordu. Burada rota adı `SKYol`a
    /// çevrilir ve `-sk_yol` ile AYNI yoldan (`SKYol.yurut`, 1,5 sn) itilir;
    /// karşılığı olmayan ad bağırır. `leverage` Market'i itip kaldıraç
    /// etkileşiminin kayıtlı eylemini çağırır (Classic ile aynı).
    /// ⚠ RELEASE'te DERLENMEZ.
    #if DEBUG
    static let uiProbeYollari: [String: SKYol] = [
        "dayledger": .dayLedger, "sefer": .sefer, "market": .market, "leverage": .market,
    ]
    #endif

    private static func uiProbeArgumaniyla(_ router: MainFlowRouter) {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        guard let ix = a.firstIndex(of: "-uiProbe"), ix + 1 < a.count else { return }
        let ad = a[ix + 1]
        guard let yol = uiProbeYollari[ad] ?? SKYol(rawValue: ad) else {
            print("[uiProbe:" + ad + "] 🔴 SK KABUĞUNDA BU ROTA YOK — hiçbir gezinme yapılmadı; "
                  + "çekilen kare BU YÜZEYİN kanıtı DEĞİLDİR (`-sk_yol <SKYol>` ya da Classic).")
            return
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + SKKokKabuk.yolGecikmesi) {
            yol.yurut(router)
            print("[uiProbe:" + ad + "] SK itildi yol=" + yol.rawValue
                  + " activeTab=" + String(describing: router.activeTab)
                  + " main=" + String(router.mainPath.count))
            if ad == "leverage" {
                ProbeActions.sonraCalistir("market.leverage.interaction", gecikme: 4.0, iz: ad)
            }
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

    /// 🔴 ÇİFT DOKUNUŞ ARGÜMANI — `-sk_cift_probe <dunya>`, DEBUG-ONLY
    /// (sk-gezinme 2026-09-26, A5). Kanıt 0,4 sn içinde İKİ dokunuş ister;
    /// simülatör aracının iki dokunuşu arası bundan uzun (ölçüldü, `-sk_tekrar_probe`
    /// emsali). Argüman sekme bağlamasının GERÇEK `set`ini çağırır:
    ///   +2,0 hedef dünyaya İLK geçiş (dünya ilk kez kurulur) · +3,5 açılış
    ///   dünyasına dönüş · +5,0 hedefe ikinci geçiş (dünya artık kurulu) ·
    ///   +5,2 aynı dünyaya basış (pencere içi: yalnız tepeye, coin/yenileme
    ///   YOK) · +7,0 aynı dünyaya basış (pencere dışı: gerçek kendi tuşu).
    /// ⚠ ÖLÇÜLDÜ (Debug, iOS 27 sim): +2,0/+2,2 çifti ilk denemede pencereyi
    ///   KAÇIRDI — hedef dünyanın İLK kuruluşu ana iş parçacığını 0,49 sn
    ///   tuttu, ikinci basış ancak ondan sonra işlendi (`degisimdenBeri`
    ///   satırı). Pencere Classic'in 0,4 sn'si; ilk kuruluş başına bir kez.
    /// ⚠ RELEASE'te DERLENMEZ.
    private static func ciftDokunusArgumaniyla(_ secim: Binding<SKDunya>, acilis: SKDunya) {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        guard let ix = a.firstIndex(of: "-sk_cift_probe"), ix + 1 < a.count,
              let hedef = SKDunya(rawValue: a[ix + 1]) else { return }
        for (gecikme, d) in [(2.0, hedef), (3.5, acilis), (5.0, hedef), (5.2, hedef), (7.0, hedef)] {
            DispatchQueue.main.asyncAfter(deadline: .now() + gecikme) {
                secim.wrappedValue = d
            }
        }
        #endif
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
        // Yeni dünyaya gizli kapsülle düşülmez. Üst cam dünya başına
        // (`SKUstKayma.icin`) ve dünya girişi tepeye kaydırır (`tepeye`).
        NavigatorKuculmesi.skKabuk.sifirla()
        PriceTickService.shared.setProTabVisible(dunya == .pro)
        AmbienceManager.shared.transition(to: Self.ambiyans(dunya, trainPili: durum.pilDegeri(.train, proCoin: "")))
    }

    static func ambiyans(_ d: SKDunya, trainPili: String) -> AmbienceTrack {
        switch d {
        case .pro:                              return .pro
        case .train where trainPili == "dojo":  return .lfa
        // Train·Lessons kökü (`SKTrainKoku`, TI-1): `amb_menu` — K-5, yeni yatak icat edilmez.
        case .train:                            return .menu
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

    /// `perf.ekran` — FPS/hitch örneklerinin damgası (DENETIM-M1B #56).
    /// SK'de hiç yazılmıyordu: örnekler Classic sekmesinin adıyla (`tab.…`)
    /// damgalanıyordu. Statik yazım, yalnız kök görününce ve dünya DEĞİŞİNCE
    /// (oyuncu dokunuşu); reaktif bağ yok, sıcak yolda yazım yok (build 214).
    /// İtilen ekran adını `MainFlowRouter` yazmaya devam eder.
    static func perfEkranYaz(_ d: SKDunya) {
        UserDefaults.standard.set(String(("sk." + d.rawValue).prefix(24)), forKey: "perf.ekran")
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
                Self.perfEkranYaz(yeni)
                // Yeni dünya TEPEDEN başlar (A4) ve çift dokunuş penceresi
                // açılır (A5). Kaydırma değeri dünya başına (`SKUstKayma`),
                // yayın gerekmez: o dünyanın çubuğu kendi değerini okur.
                tepeye[yeni, default: 0] += 1
                sonDunyaDegisimi = Date()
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
    /// BİRİNCİ KADEME — itilmiş ekran varsa köke dönülür (h.50, değişmedi);
    /// dünya İÇİNDE açık ray çipi varsa o da köke döner (I4-K2, M0 `tabPress`).
    ///
    /// İKİNCİ KADEME — kökteyken:
    ///   · HER dünya İKİ AŞAMALI (A7 · orkestra 2026-09-26): tepede değilse
    ///     YALNIZ gerçek tepeye (`tepeye` kanalı; Pro'da `sayfaTepesi`);
    ///     tepedeyse Pro'da coin döngüsü BTC→ETH→SOL, ötekilerde sayaç
    ///     (yenile). Classic tek basışta ikisini birlikte gönderir
    ///     (`MainTabView`, dokunulmadı); coin değişimi grafiği yeniden
    ///     çeker, yani Pro'nun yenilemesi budur.
    ///   · Dünya değişiminden 0,4 sn içinde gelen ikinci dokunuş (A5):
    ///     yalnız tepeye + chrome; hiçbir dalda yenileme/coin yok.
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
        // Dünya İÇİNDE açık çip de birinci kademedir (I4-K2 · M0 `tabPress`:
        // kök dışındaki ekrandan köke). Pro'da coin döngüsü kökteyken.
        if durum.acikCipiKapat(d) {
            NavigatorKuculmesi.skKabuk.sifirla()
            return
        }
        // Her dalda: alt kapsül tam boya (A6 — chrome geri gelir). Üst çubuk
        // dünya başına ve içeriğin başıdır: tepeye kayınca kendisi gelir.
        NavigatorKuculmesi.skKabuk.sifirla()
        let simdi = Date()
        Self.ciftProbu(d, simdi: simdi, degisim: sonDunyaDegisimi)
        // ÇİFT DOKUNUŞ (A5): dünya değişiminden 0,4 sn içinde gelen ikinci
        // dokunuş "kendi tuşu" DEĞİLDİR — yalnız tepeye + chrome. Coin
        // döngüsü, yenileme, haptik yok.
        if Self.ciftDokunus(simdi: simdi, degisim: sonDunyaDegisimi) {
            tepeye[d, default: 0] += 1
            Self.tekrarBasisProbu(d, kademe: "ciftDokunusTepeye",
                                  sayac: tekrarBasis[d, default: 0], frenlendi: false)
            return
        }
        // İKİ AŞAMA, HER DÜNYADA (A7 + orkestra 2026-09-26 hükmü; Reader:
        // "tekrar tıklayınca yukarı alma, YUKARIDAYKEN refresh atma"):
        // tepede değilse YALNIZ tepeye (yenileme yok, fren yok, haptik yok);
        // tepedeyse ikinci kademe (Pro: coin döngüsü BTC→ETH→SOL · ötekiler:
        // sayaç → üst çubuk + kök yenilenir, 0,5 sn fren). Tepe bilgisi o
        // dünyanın kendi kayma değeri (A1); kaydırması olmayan kökte 0.
        if Self.tusKademesi(ofset: SKUstKayma.icin(d).ofset) == .tepeye {
            tepeye[d, default: 0] += 1
            if d.kendiTusu == .coinDongusu { router.proScrollToTopCounter += 1 }
            Self.tekrarBasisProbu(d, kademe: "tepeye",
                                  sayac: tekrarBasis[d, default: 0], frenlendi: false)
            return
        }
        switch d.kendiTusu {
        case .coinDongusu:
            router.proScrollToTopCounter += 1
            router.proCoinCycleCounter += 1
        case .tepeYenile:
            guard Self.frenGecer(simdi: simdi, son: sonTekrarBasis[d]) else {
                Self.tekrarBasisProbu(d, kademe: "tepeYenile",
                                      sayac: tekrarBasis[d, default: 0], frenlendi: true)
                return
            }
            sonTekrarBasis[d] = simdi
            hapticFeedback()
            tekrarBasis[d, default: 0] += 1
        }
        Self.tekrarBasisProbu(d, kademe: "\(d.kendiTusu)",
                              sayac: tekrarBasis[d, default: 0], frenlendi: false)
    }

    /// 🔴 ÇİFT DOKUNUŞ PENCERESİ (A5, sk-gezinme 2026-09-26): Classic'in
    /// `MainTabView` 0,4 sn'lik `isDoubleTap` penceresiyle aynı sayı. Başka
    /// bir sekmeye hızla iki kez dokunan oyuncu Pro'da coin değiştirmez,
    /// Signal'de yenileme doğurmaz — yalnız tepeye gelir.
    static let ciftDokunusPenceresi: TimeInterval = 0.4

    /// Saf karar — `sk_kabuk_sozlesme_guard` Y4g ve mutasyon sınavı okur.
    static func ciftDokunus(simdi: Date, degisim: Date?) -> Bool {
        guard let degisim else { return false }
        return simdi.timeIntervalSince(degisim) < ciftDokunusPenceresi
    }

    /// Kendi tuşunun kademesi (A7, her dünya): tepede değilse yalnız kaydır.
    enum SKTusKademesi { case tepeye, ikinciKademe }

    /// Saf karar — `sk_kabuk_sozlesme_guard` Y4g ve mutasyon sınavı okur.
    static func tusKademesi(ofset: CGFloat) -> SKTusKademesi {
        ofset > SKUstKayma.tepePayi ? .tepeye : .ikinciKademe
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
    /// DEBUG-ONLY: dünya değişiminden bu basışa kadar geçen süre — çift
    /// dokunuş penceresinin kanıtı (`-sk_cift_probe`). Release'te DERLENMEZ.
    private static func ciftProbu(_ d: SKDunya, simdi: Date, degisim: Date?) {
        #if DEBUG
        guard let degisim else { return }
        print("[skTekrarBasis] dunya=\(d.rawValue) degisimdenBeri=\(String(format: "%.3f", simdi.timeIntervalSince(degisim))) sn")
        #endif
    }

    private static func tekrarBasisProbu(_ d: SKDunya, kademe: String, sayac: Int, frenlendi: Bool) {
        #if DEBUG
        print("[skTekrarBasis] dunya=\(d.rawValue) kademe=\(kademe) sayac=\(sayac)"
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
    /// Bu dünyanın "tepeye" kanalı (A4): dünya girişi + çift dokunuş.
    let tepe: Int

    @EnvironmentObject private var router: MainFlowRouter
    /// #476: sekme yalnız KENDİ dünyasının dilimini gözler (pil değeri · açık çip · çip açılışı). Nesnenin tamamı
    /// gözlenirken `mod` yazımı beş dünyanın `NavigationStack` gövdesini birden koşturuyordu (ölçüldü: geçiş başına 5).
    @ObservedObject private var dilim: SKKabukDilimi
    private var durum: SKKabukDurumu { .ortak }

    init(dunya: SKDunya, tekrar: Int, tepe: Int) {
        self.dunya = dunya
        self.tekrar = tekrar
        self.tepe = tepe
        _dilim = ObservedObject(wrappedValue: SKKabukDilimi.dunya(dunya))
    }

    private var pilDegeri: String {
        durum.pilDegeri(dunya, proCoin: router.proSelectedCoin)
    }

    var body: some View {
        NavigationStack(path: yol) {
            // Kökte ya dünyanın kendi kökü ya da dünya İÇİNDE açılan ray çipi
            // (M3 · I4-A `SKRayKoku`); ray seçili çipi gösterir.
            SKRayKoku.icerik(dunya: dunya, pilDegeri: pilDegeri, cip: durum.rayCipi[dunya])
                // X331 denetim: çekmeceden aynı çip yeniden seçilince sayfa tepeden yeniden kurulur.
                .id(durum.cipAcilisi[dunya, default: 0])
                .skRotaHedefleri(router: router, dunya: dunya)
                .enableFullSwipeBack()
                // Pro'nun kendi kökü (`CryptoView`) çubuğu içeriğinde çizer (#9);
                // X265: yapışkan LFA kartlı sayfa açan çip de (`SKRayKoku.cubukIcerikte`).
                // Öteki çipler ve dünyalar inset'te.
                .skKabugu(dunya, etkinCip: durum.rayCipi[dunya] ?? dunya.ray(pilDegeri).first?.ad,
                          cubukIcerikte: (dunya == .pro && durum.rayCipi[.pro] == nil)
                              || SKRayKoku.cubukIcerikte(dunya: dunya, pilDegeri: pilDegeri,
                                                         cip: durum.rayCipi[dunya]))
        }
        // Alt kapsül YIĞININ inset'i — kök ve itilen ekranlar aynı payı alır,
        // geçiş karesinde tek cam (M1-E · E-2; gezinme "push/pop tek kapsül").
        .modifier(SKAltKapsul())
        .environment(\.skTekrarBasis, tekrar)
        .environment(\.skTepeye, tepe)
        // #443 rol kuralı: Train yığınındaki (kök + itilen ekranlar) her kotasyon etiketi AX1'de «…» yerine sarar.
        .environment(\.skKotasyonEtiketiSarar, dunya == .train)
        // Sistem sekme çubuğu SK'de çizilmez — kapsül `SKAltKapsul`
        // (içeriğin inset'i). Classic'in `.toolbar(.visible…)`i orada.
        .toolbar(.hidden, for: .tabBar)
        // Bir ekran itilince ya da köke dönülünce çubuklar tam boya döner:
        // kaydırma kaynağı yalnız dünyanın kökünde, itilen ekranda gizli
        // kalan bir navigatör geri çağrılamazdı.
        .onChange(of: yol.wrappedValue.count) { _, _ in NavigatorKuculmesi.skKabuk.sifirla() }
        // X319 · Y3 (TF 2017 son doğrulama): dünya İÇİNDE çip değişince kökte YENİ sayfa açılır ve
        // tepeden başlar (plan §0.3 Chrome: çubuk + ray içeriğin başıdır). Kayma dünya başına
        // (`SKUstKayma.icin`) ve yalnız DİKEY kaydırma yazar; kaydırılmış sayfadan kaymayan bir
        // sayfaya (EVENTS, MASTERCLASS) geçilince eski ofset kalıyor, çubuk + ray + şerit hiç
        // dönmüyordu. Çip değişimi o dünyanın kaymasını ve kapsülü tepeye döndürür.
        .onChange(of: durum.rayCipi[dunya]) { _, _ in
            SKUstKayma.icin(dunya).yaz(0)
            NavigatorKuculmesi.skKabuk.sifirla()
        }
        // X331 denetim: aynı çip çekmeceden yeniden seçildi (`rayCipi` değişmedi) — aynı sıfırlama.
        .onChange(of: durum.cipAcilisi[dunya]) { _, _ in
            SKUstKayma.icin(dunya).yaz(0)
            NavigatorKuculmesi.skKabuk.sifirla()
        }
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

// MARK: - ⓘ bağ probu (DEBUG)

#if DEBUG
/// 🔴 ⓘ BAĞ PROBU — `-sk_bilgi_bag <kimlik>`, iOS Blok 463. DEBUG-ONLY.
///
/// Törenler katmanının (`.skKokKatmani`) HİZASINDA durur: buradaki
/// `skBilgiAc`, bir tören host'unun içindeki ⓘ'nin okuyacağı açıcının
/// aynısıdır. Akış: 6 sn'de gerçek DojoReturn adaylığı (likidasyon sonrası
/// yayınla aynı bildirim; kart yerel kuşanma ve zaman verisini okur, uydurma
/// sayı yok), 9 sn'de ⓘ isteği o açıcıdan gider. Bağ kopuksa açıcı no-op'tur
/// ve sayfa açılmaz; bağlıysa sayfa kartın ÜSTÜNDE açılır. Görünür ⓘ de
/// çizilir (sağ üst) — elle dokunuş aynı yoldan gider.
///
/// ⚠ Katalogda olmayan kimlik sessizce yutulur (emsal `-sk_bilgi`); argüman
///   yoksa hiçbir şey çizilmez. RELEASE'te bu kod DERLENMEZ.
private struct SKBilgiBagProbu: View {
    @Environment(\.skBilgiAc) private var bilgiAc

    private let kimlik: String? = {
        let a = ProcessInfo.processInfo.arguments
        guard let ix = a.firstIndex(of: "-sk_bilgi_bag"), ix + 1 < a.count else { return nil }
        return a[ix + 1]
    }()

    var body: some View {
        if let kimlik {
            SKBilgiDugmesi(kimlik: kimlik)
                .padding(.top, 64)
                .padding(.trailing, 20)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .task {
                    try? await Task.sleep(nanoseconds: 6_000_000_000)
                    NotificationCenter.default.post(name: .dojoReturnCandidate, object: false)
                    try? await Task.sleep(nanoseconds: 3_000_000_000)
                    let katalogda = SKBilgiKatalog.sayfa(kimlik) != nil
                    NSLog("[bilgi-bag] istek %@ katalog=%@", kimlik, katalogda ? "VAR" : "YOK")
                    bilgiAc(SKBilgiIstegi(kimlik: kimlik, canli: []))
                }
        }
    }
}
#endif
