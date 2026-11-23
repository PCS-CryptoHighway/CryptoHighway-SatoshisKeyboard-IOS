//
//  SKRaySatiri.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu (M1-B2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Ray satırı (plan §0.3): *"solda pil (radiogroup), yanında pilin ⓘ'si, ince
//  ayraç, sonra o pil tarafının çipleri. Pil rayı değiştirir."*
//
//  Ölçüler M0 taslağından (`M0/build/parts/rails.js` SEMBOL `modePill` ve
//  `rail pill`): satır üstten çizgili, yatay 12 · dikey 4, öğe arası 2;
//  pil çerçeveli, seçenek yatay 8 · dikey 2; ⓘ 16 çap; ayraç 1×16.
//  Punto ve aralık §0.3'ün ROL tablosundan gelir (`RDLYaziRolu`), taslaktan
//  değil — iki kaynak çeliştiğinde rol tablosu KARARDIR.
//
//  ═══ ÇEKMECE ANAHTARI ═════════════════════════════════════════════════════
//  Çekmeceyi açan kapanış `Environment`tadır. Bu, `MainTabView`in bugünkü
//  `\.openSidebar` deseninin aynısıdır: bir kapanış GÖZLEM DEĞİLDİR, yani
//  kök hiçbir şeye abone olmaz.
//

import SwiftUI

// MARK: - Çekmece anahtarı (Environment)

private struct SKCekmeceAcKey: EnvironmentKey {
    static let defaultValue: () -> Void = {}
}

extension EnvironmentValues {
    var skCekmeceAc: () -> Void {
        get { self[SKCekmeceAcKey.self] }
        set { self[SKCekmeceAcKey.self] = newValue }
    }
}

// MARK: - Tekrar basış sayacı (Environment)

/// Bulunduğun dünyanın tuşuna KAÇ KEZ tekrar basıldı (Reader KARARI
/// 2026-09-23: tekrar basış = tepeye çık + yenile). Değer kökte doğar
/// (`SKKokKabuk`), her dünyanın KENDİ sayacı yalnız o dünyanın yığınına
/// iner; dinleyen yüzey değişimde tepeye kayar ve verisini zorla tazeler.
///
/// ⚠ NİYE `Environment` VE NİYE `Int`: dinleyenlerin biri bir CH ekranıdır
///   (`Signal`) ve Classic'te de yaşar. Classic bu değeri HİÇ yazmaz ⇒
///   varsayılan 0 hiç değişmez ⇒ Classic'te `onChange` hiç koşmaz, davranış
///   birebir aynı. Sayaç deseni Classic'in kendi deseni
///   (`proScrollToTopCounter`); yalnız yeri router değil, çünkü router'a bir
///   yayıncı eklemek Classic kökünü de her basışta yeniden değerlendirirdi.
private struct SKTekrarBasisKey: EnvironmentKey {
    static let defaultValue: Int = 0
}

extension EnvironmentValues {
    var skTekrarBasis: Int {
        get { self[SKTekrarBasisKey.self] }
        set { self[SKTekrarBasisKey.self] = newValue }
    }
}

// MARK: - "Tepeye" kanalı (Environment)

/// Dünya GİRİŞİNDE ve dünya değişiminden hemen sonraki çift dokunuşta artar
/// (sk-gezinme 2026-09-26, A4 · A5; Reader TF 2006: *"sayfa en üstten
/// başlamıyor"*). `skTekrarBasis`ten AYRI kanal: dinleyen kök YALNIZ gerçek
/// tepeye kayar — yenileme yok, haptik yok, animasyon yok. Aynı `Int` + `Environment`
/// deseni ve aynı sebep: dinleyenler paylaşılan CH ekranları (`CryptoView`,
/// `Signal`); Classic bu değeri hiç yazmaz ⇒ orada `onChange` hiç koşmaz.
private struct SKTepeyeKey: EnvironmentKey {
    static let defaultValue: Int = 0
}

extension EnvironmentValues {
    var skTepeye: Int {
        get { self[SKTepeyeKey.self] }
        set { self[SKTepeyeKey.self] = newValue }
    }
}

// MARK: - SK kökü bayrağı (Environment)

/// "Bu ekran SK kabuğunda bir DÜNYA KÖKÜDÜR." Yalnız `SKDunyaKoku` yazar;
/// `MainTabView` hiç yazmaz (nöbet N4: grep 0). Paylaşılan CH ekranları
/// (`CryptoView`, `LFAPlayView`) bu bayrak açıkken KENDİ `HeaderView`ını
/// çizmez — SK üst çubuğu aynı bilgiyi taşır, ikinci bir üst çubuk
/// doğmaz (A8: Pro'da iki, Dōjō'da üç üst çubuk vardı; GOLD ve DAY ONE iki
/// kez yazıyordu; Classic başlığının tam genişlik düğmesi SK'de ölüydü).
/// İtilen ekranlara İNMEZ: onlar kendi başlıklarını taşır (bayrak kökün
/// gövdesinde, `navigationDestination`ın içinde değil).
private struct SKKabukIcindeKey: EnvironmentKey {
    static let defaultValue: Bool = false
}

extension EnvironmentValues {
    var skKabukIcinde: Bool {
        get { self[SKKabukIcindeKey.self] }
        set { self[SKKabukIcindeKey.self] = newValue }
    }
}

// MARK: - Ray satırı

struct SKRaySatiri: View {
    /// ═══ X97 #2 · RAY DOKUNMA ALANI ═══════════════════════════════════════
    /// ═══ X124-i (X114-Ö1 KARARI) · GÖRÜNEN SATIR 37, ÖLÇEKSİZ ═══════════════
    /// M0'da ray satırı 36 + 1 px çizgi = 37. Eskiden satır yazı ve `normalize`li
    /// dolgudan doğuyordu (402'de 28, SE'de 23). Artık boy tek adlı sabitten
    /// (`RDLOlcu.rayYuksekligi`) gelir ve bu dosyada dikey ölçek YOK (`sk_ray_37_guard`).
    /// Hedef 44 (X97) aynı kalır: ama `ScrollView` kendi
    /// sınırının dışında dokunuş almaz, yani şekil tek başına yetmez (⓵ notu).
    /// Kap, satırın ALTINA `hedefTasmasi` kadar uzar, dış negatif pay yerleşimi
    /// aynı tutar: ray ve altındaki içerik bir piksel oynamaz.
    /// Yukarı değil aşağı: üstte çubuğun kendi 44'ü var (`SKCamCubuk` çubuğu üste alır).
    /// Çubuk SE'de 44'ten kısadır ve o pay kadar raya taşar: `cubukTasmasi` hedefe eklenir.
    @MainActor private static var satirBoyu: CGFloat { RDLOlcu.rayYuksekligi }
    @MainActor private static var cubukTasmasi: CGFloat { max(0, (RDLOlcu.dokunmaTabani - SKUstBar.cubukBoyu) / 2) }
    @MainActor private static var hedefBoyu: CGFloat { RDLOlcu.dokunmaTabani + cubukTasmasi }
    @MainActor private static var hedefTasmasi: CGFloat { max(0, hedefBoyu - satirBoyu) }
    /// Satır ortasındaki öğenin alanı, satırın tepesinden başlasın diye aşağı kayar.
    @MainActor private static var hedefSekli: SKDokunmaSekli {
        SKDokunmaSekli(boy: hedefBoyu, kayma: hedefTasmasi / 2)
    }

    let dunya: SKDunya
    /// Ekranda duran çipin adı — kök ekranındaysak rayın ilk çipi.
    let etkinCip: String?

    @EnvironmentObject private var router: MainFlowRouter
    @ObservedObject private var durum = SKKabukDurumu.ortak
    /// Sunucu kapıları (I4-K2) — yayın yalnız kapalı küme değişince.
    @ObservedObject private var kapilar = SKKapiDurumu.ortak

    private var pilDegeri: String {
        durum.pilDegeri(dunya, proCoin: router.proSelectedCoin)
    }

    /// Bu dünyanın pili — Pro'da seçili coin'in piyasaları (M1-E · E-2).
    private var pilim: SKPil { dunya.pil(proCoin: durum.proCoin) }

    /// ═══ #482 · SEÇİLİ HAP DOKUNUŞLA AYNI KAREDE, İÇERİK ARDINDAN ═══════════
    /// TF 2017 tarama 13 (`TF-2017-kanit/son-tarama-13-2a4d4c9c/{tr,en}/w*-L-x474-hizli-dizi/`): hızlı
    /// FUN ↔ RANKED dizisinde ~4–5 sn HİÇBİR hap seçili görünmedi, dokunuşlar birikti. Ölçülen kök iki parça
    /// (`TF-2017-kanit/482-kare/`, `X482` geçici günlüğü + piksel sayımı):
    ///  1. Seçim durumu AĞIR güncellemenin İÇİNDEYDİ: dokunuş doğrudan `durum.sec` yazıyordu; aynı güncellemede
    ///     bütün terminal + kabuk gövdeleri koştu, ana iş parçacığı geçiş başına 2,3–3,2 sn (Debug, yük ~600)
    ///     durdu ve hap ancak duruş BİTİNCE çizildi. Duruş sürerken gelen dokunuşlar kuyrukta bekledi, her biri
    ///     sırayla bir duruş daha açtı (birikme).
    ///  2. Seçim ANİMASYONLU çiziliyordu: `.plain` düğme stili bırakışta etiketini örtük animasyonla geri getirir;
    ///     o işlemde değişen dolgu ve yazı rengi de onunla soldu-belirdi. Duruşlu ana iş parçacığında animasyon
    ///     kare alamadı: ilk karede yeni hap «basılı-soluk, seçilisiz», eskisi seçimsiz (iki hap da seçilisiz),
    ///     dolgu ~1 sn'de belirdi; hızlı dizide her dokunuş animasyonu yeniden başlattı.
    /// Çözüm: dokunuş yalnız HAFİF yerel seçimi yazar (bu satırın gövdesi, animasyonsuz) — hap o karede seçili
    /// çizilir; ağır `durum.sec` bir sonraki çalışma döngüsüne ertelenir (`hapErteleme`), önceki bekleyen
    /// uygulama İPTAL edilir: kuyrukta biriken dokunuşlardan yalnız SONUNCUSU uygulanır.
    @State private var hapSecimi: String?
    @State private var hapUygulama: Task<Void, Never>?
    /// Ağır uygulamadan önceki pay: ana döngü bir kez uyusun (hafif kare çizilsin) ve kuyrukta bekleyen
    /// dokunuşlar birleşsin. Bir kare değil, birkaç: dokunuş olayları duruştan sonra art arda boşalır.
    private static let hapErteleme: Duration = .milliseconds(80)

    /// Hapın ÇİZİLEN değeri: bekleyen dokunuş varsa o, yoksa kabuğun değeri.
    private var gorunenPil: String { hapSecimi ?? pilDegeri }

    var body: some View {
        // X265 · SEÇİLİ ÇİP GÖRÜNÜR DOĞAR: içerikte çizilen çubuk (yapışkan LFA kartlı
        // çip sayfası) sayfayla birlikte YENİ doğar; ray kaydırması başa dönüyor, seçili
        // çip (Train › REHBERLER) ekran dışında kalıyordu (`X258-kare/x265-sonra/
        // tr-train-tutorials-ust`). İlk görünüşte seçili çipe EN AZ kaydırma (`anchor:
        // nil`): çip zaten görünüyorsa ray kımıldamaz, kök ilk çiple aynı yerde açılır.
        //
        // X321 · Y4 · MOD ANAHTARI SABİT, ÇİP KENARDAN PAYLI (`son-dogrulama-7629847f/tr/
        // 17a4`, `17b2`, `25-keyboard-ust`): pil + ⓘ + ayraç çiplerle AYNI kaydırma kabındaydı;
        // sağdaki çipe en az kaydırma pili sola itip yarım bırakıyordu (Keyboard'da hiç
        // görünmüyordu), çip de kabın kenarına yapışıp hapın köşesi kesik kalıyordu. Pil
        // bloğu kabın DIŞINDA sabit durur (her sayfada tam), kaydırma yalnız çiplerde;
        // çip payı kabın içerik kenar payıdır (`contentMargins`), en az kaydırma onu
        // gözetir. Dinlenmede yerleşim aynı: ayraç → ilk çip 4 + 2, son çip → kenar 12.
        HStack(spacing: 0) {
            HStack(spacing: normalizeWidth(2)) {
                pil
                bilgiDugmesi
                ayrac
            }
            .padding(.leading, normalizeWidth(12))
            .frame(height: Self.satirBoyu)
            .padding(.bottom, Self.hedefTasmasi)
            .padding(.bottom, -Self.hedefTasmasi)
            .fixedSize(horizontal: true, vertical: false)
            ScrollViewReader { ray in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: normalizeWidth(2)) {
                    ForEach(dunya.ray(pilDegeri)) { cip in
                        cipDugmesi(cip)
                            .id(cip.id)
                    }
                }
                .frame(height: Self.satirBoyu)
                .padding(.bottom, Self.hedefTasmasi)
            }
            .padding(.bottom, -Self.hedefTasmasi)
            .contentMargins(.leading, normalizeWidth(2), for: .scrollContent)
            .contentMargins(.trailing, normalizeWidth(12), for: .scrollContent)
        .onAppear {
            if let etkinCip { ray.scrollTo(etkinCip, anchor: nil) }
        }
        // X313 G1 · KÖK RAYI YAŞAR, ÇİPİ DEĞİŞİR: dünya kökünde ray aynı görünümdür;
        // çekmeceden (FUN › ETKİNLİKLER, TRAIN › TRUE MIND …) seçilen çip `onAppear`
        // koşmadan gelir ve kenarda kırpık / ekran dışında kalıyordu (`tur2/13`, `20c`,
        // `57`, `58`, `64`). Seçili çip her değişimde aynı en az kaydırmayla görünür.
        .onChange(of: etkinCip) { _, yeni in
            if let yeni { ray.scrollTo(yeni, anchor: nil) }
        }
            }
        }
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.rdlCizgi)
                .frame(height: 1)
        }
    }

    // ── Pil ──────────────────────────────────────────────────────────────

    private var pil: some View {
        HStack(spacing: 0) {
            ForEach(pilim.secenekler, id: \.anahtar) { secenek in
                let secili = secenek.anahtar == gorunenPil
                Button {
                    hapticFeedback(style: .light)
                    pilSec(secenek.anahtar)
                } label: {
                    Text(AppLocale.t(secenek.dilAnahtari, value: secenek.etiket))
                        .rdlYazi(.rozet)
                        .skSatirSarar(dogalEn: true)
                        .foregroundStyle(secili ? Color.inkOnAccent : Color.rdlSoluk)
                        .padding(.horizontal, normalizeWidth(8))
                        .padding(.vertical, 2)
                        // ⚠ MALZEME KANON ADIYLA YAZILIR. `Color.rdlVurgu`
                        //   tanımı gereği `brandCyan`dır; rol adıyla yazılan
                        //   bir DOLGU, `kap_zemini_guard`ın alfabesine aynı
                        //   rengin İKİNCİ yazımını sokar — ve bir sinonim bir
                        //   lehçedir. Ön plan rolle, dolgu kanonla konuşur.
                        .background {
                            if secili {
                                RoundedRectangle(cornerRadius: RDLOlcu.cipKosesi)
                                    .fill(Color.brandCyan)
                            }
                        }
                        .contentShape(Self.hedefSekli)
                        // #482: seçim (dolgu + yazı rengi) ANİMASYONSUZ değişir — `.plain` stilin bırakış
                        // animasyonu bu katmana inmez; basılı soluklaşma (stilin kendi geri bildirimi) aynen kalır.
                        .transaction { $0.animation = nil }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(secili ? [.isButton, .isSelected] : .isButton)
            }
        }
        .padding(RDLOlcu.seritKapPayi)
        // §0.3 rol tablosu: birincil düğme köşesi. Literal yerine ROL —
        // `kap_dili_guard`ın alfabesi yalnız elle yazılmış sayıları sayar,
        // ve bir köşe yarıçapı bu depoda bir karardır, bir tercih değil.
        .overlay(
            RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi)
                .stroke(Color.rdlCizgi, lineWidth: 1)
        )
        .fixedSize()
        .accessibilityElement(children: .contain)
        .accessibilityLabel(AppLocale.t("sk.rail.mode", value: "Mode"))
    }

    /// Pilin dokunuşu: rayı değiştirir ve o rayın KÖKÜNE gider (M0 taslağı,
    /// `rails.js` SEMBOL `pill click`: `open(chipTarget(railList()[0]))`).
    ///
    /// ⚠ PRO'NUN PİLİ BİR İSTİSNADIR VE SEBEBİ ÖLÇÜLDÜ. Pro'nun coin'inin tek
    ///   sahibi `CryptoView`dir (`selectedCoin` → `router.proSelectedCoin`);
    ///   ekran dışarıdan gelen bir coin'i OKUMUYOR, yalnız yazıyor. Doğrudan
    ///   seçim için `CryptoView`e bir girdi eklemek gerekirdi — o da Classic'in
    ///   ekranını değiştirmek demek, ve bu adımın kabulü *"Classic kabuk
    ///   değişmemiş"*. Bu yüzden Pro'nun pili bugün DÖNGÜYÜ GÖSTERİR ve bir
    ///   adım ilerletir — §0.3'ün kendi cümlesi de "döngü görünür" diyor.
    ///   Doğrudan seçim h.43 kararıyla birlikte M1-E'de.
    private func pilSec(_ anahtar: String) {
        // #482 · önce HAFİF seçim (bu gövde yalnız), animasyonsuz: hap dokunuşun karesinde seçili.
        var t = Transaction()
        t.disablesAnimations = true
        withTransaction(t) { hapSecimi = anahtar }
        // Ağır uygulama ertelenir; önceki bekleyen iptal — son dokunuş kazanır.
        hapUygulama?.cancel()
        hapUygulama = Task { @MainActor in
            try? await Task.sleep(for: Self.hapErteleme)
            guard !Task.isCancelled else { return }
            pilUygula(anahtar)
            // Kabuk artık aynı değeri söylüyor: yerel seçim aynı güncellemede düşer (hap kımıldamaz).
            hapSecimi = nil
            hapUygulama = nil
        }
    }

    /// Pilin AĞIR yarısı (eski `pilSec` gövdesi, aynen): kabuk durumu + rayın köküne gidiş.
    private func pilUygula(_ anahtar: String) {
        if dunya == .pro {
            // Piyasa pili (KARAR): coin döngüsü tekrar basışın; pil o coinin
            // piyasasını seçer (BTC · ETH/PAXG · SOL/KEY). Kök değişmez.
            durum.sec(.pro, anahtar)
            return
        }
        durum.sec(dunya, anahtar)
        if let ilk = dunya.ray(anahtar).first {
            cipGit(ilk)
        }
    }

    // ── ⓘ ────────────────────────────────────────────────────────────────

    /// ⓘ. Düğmenin kendisi `SKBilgiDugmesi`dir ve BURADA ÇİZİLMEZ: çizim,
    /// görünürlük (h.44) ve "sayfası yoksa çıkma" kuralı tek yerde yaşar.
    /// Bu satırın işi yalnız KİMLİĞİ ve CANLI DEĞERLERİ vermek.
    private var bilgiDugmesi: some View {
        SKBilgiDugmesi(kimlik: pilim.bilgiKimligi, canli: canliDegerler, dokunmaKaymasi: Self.hedefTasmasi / 2)
            .padding(.horizontal, normalizeWidth(4))
    }

    private var canliDegerler: [SKCanliDeger] {
        SKRayBilgisi.canli(dunya: dunya, pilDegeri: pilDegeri)
    }

    private var ayrac: some View {
        Rectangle()
            .fill(Color.rdlCizgi)
            .frame(width: 1, height: 16)
            .padding(.trailing, normalizeWidth(4))
    }

    // ── Çip ──────────────────────────────────────────────────────────────

    @ViewBuilder
    private func cipDugmesi(_ cip: SKCip) -> some View {
        let etkin = cip.ad == etkinCip
        let hazir = cip.hedef.hazirMi
        // Sunucu kapısı kapalı çip yerinde durur ve sönük çizilir (I4-K2 ·
        // 1.3 `FeatureGate`: 404 alan bir ekran açılmaz). SESSİZ DEĞİL:
        // dokununca NEDENİNİ söyler — Classic kilitli satırının emsali
        // (`MenuRowButton` `isLocked` → tost; `olu_tap_guard` R1).
        let kapali = kapilar.kapali(cip.hedef)
        Button {
            if kapali {
                kapaliSoyle(cip)
            } else {
                hapticFeedback(style: .light)
                cipGit(cip)
            }
        } label: {
            Text(AppLocale.t(cip.dilAnahtari, value: cip.ad))
                .rdlYazi(.satirMetni)
                .foregroundStyle(etkin ? Color.rdlVurgu : (kapali ? Color.rdlSolukIkincil : Color.rdlSoluk))
                .padding(.horizontal, normalizeWidth(8))
                .padding(.vertical, 4)
                .background {
                    if etkin {
                        RoundedRectangle(cornerRadius: RDLOlcu.cipKosesi)
                            .fill(Color.brandCyan.opacity(0.10))
                    }
                }
                .contentShape(Self.hedefSekli)
                // #482 aynı rol (ray seçim göstergesi): çipin seçimi de `.plain` bırakış animasyonuyla solmaz.
                .transaction { $0.animation = nil }
        }
        .buttonStyle(.plain)
        .disabled(!hazir)
        .fixedSize()
        .accessibilityAddTraits(etkin ? .isSelected : [])
        .accessibilityHint(hazir ? "" : cip.hedef.beklemeNotu)
        .accessibilityValue(kapali ? SKKabukMetin.t("kabuk.kapi.ipucu") : "")
    }

    /// Kapısı kapalı çipin cevabı — çipin adı + "şu an sunucuda kapalı".
    /// Kanal SK kökünün tost host'u (`SKBildirimTostuHost`, `.showInAppToast`).
    private func kapaliSoyle(_ cip: SKCip) {
        HapticManager.fire(.warning)
        NotificationCenter.default.post(
            name: .showInAppToast,
            object: nil,
            userInfo: [
                "title": AppLocale.t(cip.dilAnahtari, value: cip.ad),
                "message": SKKabukMetin.t("kabuk.kapi.ipucu"),
                "icon": "lock.fill",
            ]
        )
    }

    /// Çipin dokunuşu. ÜÇ varış (M3 · I4-A, orkestra KARARI 2026-09-28):
    ///  · `.kok`  — köke dön (yığın boşalır, açık çip düşer);
    ///  · `.yol` + `SKRayKoku.icindeAcilir` — çip DÜNYA İÇİNDE açılır: üst
    ///    çubuk + pil + ray yerinde kalır, çip seçili çizilir (M0 anatomisi,
    ///    `rails.js` çip tıklaması sayfayı yerinde değiştirir);
    ///  · `.yol` (öteki) — CH ekranı İTİLİR, kendi başlığıyla gelir (bugünkü
    ///    davranış; çekmece satırları da bu yoldan gider).
    private func cipGit(_ cip: SKCip) {
        // X367: açık çipe yeniden basış = aynı çağrı (çekmece satırıyla aynı yol, `SKKabukDurumu.raydaAc`); seçimden önce okunur.
        let acikti = durum.rayCipi[dunya] == cip.ad
        switch cip.hedef {
        case .kok:
            durum.cipSec(dunya, nil)
            router.popToRoot()
        case .yol(let yol):
            if SKRayKoku.icindeAcilir(yol) {
                durum.cipSec(dunya, cip.ad)
                SKRayKoku.secildi(yol, router: router)
                router.popToRoot()
                if acikti, let ekran = SKRayKoku.ekran(yol) { router.ayniCipCagrisi(ekran) }
            } else {
                yol.yurut(router)
            }
        case .henuzYok:
            break   // düğme zaten kapalı; buraya düşülmez
        }
    }
}

// MARK: - Hedefin hâli

extension SKCipHedefi {
    var hazirMi: Bool {
        if case .henuzYok = self { return false }
        return true
    }

    /// Kapalı çipin erişilebilirlik ipucu. Kilometre taşı BASILMAZ
    /// (denetim #20 · #7): önceki hâl İngilizce ipucuna "· içerik hattı"
    /// sızdırıyordu. Yük yalnız kodda yaşar; oyuncu dürüst cümleyi duyar.
    var beklemeNotu: String {
        if case .henuzYok = self {
            return AppLocale.t("sk.rail.pending", value: "Not open yet")
        }
        return ""
    }
}

// MARK: - Ray ⓘ'sinin canlı değerleri

/// Pil ⓘ'sinin "LIVE VALUES" bölümü. Görünümden AYRI durur ve sebebi şu:
/// aynı sayıları kare argümanı da üretir (`SKKokKabuk.kareArgumaniyla`).
/// İki yerde iki hesap olsaydı karede görünen değerler ekranda görünenlerin
/// TAKLİDİ olurdu — ve bir karenin işi taklit değil, kanıt.
///
/// ⚠ ÜÇ SAYININ ÜÇÜ DE ÖLÇÜMDÜR. Hiçbiri metne yazılmadı: yazılsaydı
///   bir sonraki çip eklendiğinde sayfa sessizce yalan söylerdi.
enum SKRayBilgisi {
    static func canli(dunya: SKDunya, pilDegeri: String) -> [SKCanliDeger] {
        let cipler = dunya.ray(pilDegeri)
        let acik = cipler.filter { $0.hedef.hazirMi }.count
        // Pro'da pil piyasanın coin'ine göre (M1-E · E-2).
        let proCoin = dunya == .pro ? (SKDunya.proCoin(piyasa: pilDegeri) ?? pilDegeri) : ""
        let secenekler = dunya.pil(proCoin: proCoin).secenekler
        let etiket = secenekler.first { $0.anahtar == pilDegeri }?.etiket ?? pilDegeri

        var liste = [
            SKCanliDeger(etiket: AppLocale.t("sk.bilgi.canli.secili", value: "SELECTED"),
                         deger: etiket),
            SKCanliDeger(etiket: AppLocale.t("sk.bilgi.canli.durak", value: "STOPS ON THIS RAIL"),
                         deger: "\(cipler.count)"),
            SKCanliDeger(etiket: AppLocale.t("sk.bilgi.canli.acik", value: "ALREADY BUILT"),
                         deger: "\(acik)"),
        ]

        // Pro'nun pili döngüyü BİR ADIM ilerletir (sebebi `pilSec`te yazılı);
        // sayfa da o yüzden "şimdi hangisi" değil "basarsan hangisi" der.
        if dunya == .pro {
            // Tekrar basış COIN'i döndürür (Y4d): sıradaki coin, piyasa değil.
            let coinler = SKDunya.proPiyasalari.map(\.coin)
            let ix = coinler.firstIndex(of: proCoin) ?? 0
            liste.append(SKCanliDeger(
                etiket: AppLocale.t("sk.bilgi.canli.sonraki", value: "NEXT ON PRESS"),
                deger: coinler[(ix + 1) % coinler.count]))
        }
        return liste
    }
}
