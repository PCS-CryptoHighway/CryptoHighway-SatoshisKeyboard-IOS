//
//  SKUstBar.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu (M1-B2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Üst çubuk (plan §0.3 terminolojisi): çekmece · avatar · GUIDE · $ · gold ·
//  H2O · streak · sohbet · zil. Ölçüler M0 taslağından okundu
//  (`M0/build/parts/chrome.js` SEMBOL `topbar`): yükseklik 48 · yatay 10 ·
//  aralık 8, sağ şerit 4 aralıkla ve YATAY KAYDIRILABİLİR.
//
//  ═══ ÜÇ PARÇA, ÜÇÜ DE BİR SEBEPLE AYRI ════════════════════════════════════
//   1. `SKUstBarOzeti` — çubuğun gösterdiği HER ŞEY, `Equatable` bir değer.
//   2. `SKUstBarDeposu` — o değeri tutan DAR yayıncı. Yalnız değer GERÇEKTEN
//      değişince yayar.
//   3. `SKUstBarKoprusu` — `authVM`/`userVM`/`signalVM`i okuyan ViewModifier.
//
//  NEDEN BU AYRIM: beş dünya aynı anda canlıdır (TabView bütün sekme
//  yığınlarını ayakta tutar), yani üst çubuk BEŞ KEZ monteli olacak. Üç
//  ViewModel'e beş abonelik açmak 120 Hz bütçesinde ödenecek bir bedeldir ve
//  bu depoda o bedelin faturası zaten kesilmişti (build 214: kökteki dört
//  gözlem, tap başına yeniden değerlendirme). Köprü TEK yerde okur, depo
//  yalnız DEĞİŞİNCE yayar, beş çubuk ucuz bir değeri gözler.
//
//  Köprü emsali aynı depodan: `CoachmarkBridge` / `OmegatsuTransparencyModifier`
//  — *"nesneyi MODIFIER tutar, kök tutmaz; yayın gelince yalnız modifier
//  gövdesi yeniden değerlendirilir, `content` opak kalır"*.
//
//  ═══ SAHTE SAYI YOK ═══════════════════════════════════════════════════════
//  Bakiye okunamıyorsa `-` yazar (`HeaderView`in bugünkü kuralı: `?? "-"`),
//  seri kırıksa sayı değil `DAY ONE` (`ZeroLaw`). H2O'nun BUGÜN KAYNAĞI YOK —
//  oyunun H2O'su M2'de IAP ile doğuyor — ve bu yüzden tire gösterir; sıfır
//  göstermek "ölçtüm, sıfırdı" demek olurdu.
//

import SwiftUI

// MARK: - Özet

struct SKUstBarOzeti: Equatable {
    var avatarUrl: String = ""
    /// Sanal $ — h.34: 100 P1X = 1 $, P1X adı görünmez; terminalle AYNI biçim
    /// (`SKSanalDolar.metin`, E2E 09-28 C3: çubuk "3,000" ↔ form $30 karışıklığı).
    /// Okunamıyorsa `-`.
    var para: String = "-"
    var gold: String = "-"
    /// H2O — kaynak Server `GET /sk/wallet` `balances.h2oCenti` (M2 §4.5;
    /// `SKPaketServisi.ortak.bakiye`, yeni istek yok). Okunamadıysa `nil` ve
    /// çip HİÇ ÇİZİLMEZ (M1-E · E-2, notu §9 D7: "—" basmak "ölçtüm, boştu"
    /// demekti); sunucu 0 dediyse "0" basılır (`ustbar_h2o_guard`).
    var h2o: String? = nil
    /// Gösterilecek seri; 0 ise `DAY ONE` basılır (kırık seri sayı göstermez).
    /// `nil` = sunucudan henüz OKUNMADI (dil-rol K10: ilerleme yalnız Signal
    /// ziyaretinde çekiliyordu; çip önce "DAY ONE" sonra "🔥 1" diyordu —
    /// bilinmeyen seriye "sıfır" demek uydurmadır). Okunmamış seri yalnız alev.
    var seri: Int? = nil
    var okunmamis: Int = 0
    /// Canlılık (A8'de `HeaderView`den taşındı, eksiltme yok): soket bağlı mı
    /// ve kaç kişi çevrimiçi. `HeaderView`in üç dürüst hâli aynen —
    /// bağlı+sayı → "N ONLINE" · bağlı+0 → "LINKING" · kopuk → "RECONNECTING".
    var bagli: Bool = false
    var cevrimici: Int = 0
    /// X67 — oturum başka cihaza devredildi (kopukluğun nedeni; `SKDevirSeridi` dokunuşla devralır).
    var devredildi: Bool = false
}

// MARK: - Dar yayıncı

@MainActor
final class SKUstBarDeposu: ObservableObject {
    static let ortak = SKUstBarDeposu()
    @Published private(set) var ozet = SKUstBarOzeti()
    /// Kaç kez YAYIN yapıldı. Ölçüm alanı: "dar yayıncı gerçekten dar mı"
    /// sorusunun cevabı bir iddia değil bir sayı olsun (perf raporu okur).
    private(set) var yayinSayaci: UInt64 = 0
    /// Açılış tazelemesinin son anı — çubuk BELİRİRKEN $ ve gold okunur
    /// (orkestra denetimi 12, 2026-09-26: çubuk "- · - gold" açılıyor, uyanıştan
    /// 25 gold ile çıkan oyuncu "- gold" görüyordu). Beş dünyanın çubuğu ve
    /// sekme geçişleri aynı isteği yağdırmasın diye aralık mandalı.
    private var sonAcilisTazelemesi: Date?
    static let acilisTazelemeAraligi: TimeInterval = 30

    private init() {}

    /// Çubuk belirdi: bu belirme $ + gold okusun mu (aralık dolduysa evet).
    func acilistaTazelenir(simdi: Date = Date()) -> Bool {
        if let son = sonAcilisTazelemesi, simdi.timeIntervalSince(son) < Self.acilisTazelemeAraligi { return false }
        sonAcilisTazelemesi = simdi
        return true
    }

    func yaz(_ yeni: SKUstBarOzeti) {
        guard yeni != ozet else { return }
        ozet = yeni
        yayinSayaci &+= 1
    }
}

// MARK: - Köprü

struct SKUstBarKoprusu: ViewModifier {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var authVM: AuthViewModel
    @EnvironmentObject private var signalVM: SignalViewModel
    /// Canlılık noktası için (A8). Dördüncü yayıncı; özet `Equatable`,
    /// yalnız değer değişince yayınlanır.
    @EnvironmentObject private var realTimeVM: RealTimeViewModel
    /// Tekrar basış sayacı (Reader KARARI 2026-09-23) — köprü artık KÖKTE tek
    /// yerde takılı (DENETIM-M1B #47), beş dünyanın sayacının toplamını alır:
    /// her basış tek tazeleme. Eski hâl beş çubuğa beş köprü takıyordu.
    let tekrarBasis: Int

    func body(content: Content) -> some View {
        // Bu gövde üç yayıncının her yayınında yeniden DEĞERLENDİRİLİR; ama
        // `content` opaktır, yani altındaki ağaç ellenmez. Maliyet birkaç
        // dize biçimlemesidir.
        let p = signalVM.signalProgress
        let ozet = SKUstBarOzeti(
            avatarUrl: authVM.user?.avatarUrl ?? "",
            para: userVM.wallet.flatMap { Double($0.p1xBalance) }.map { SKSanalDolar.metin($0 / 100, dil: AppLocale.paraDili) } ?? "-",
            gold: userVM.goldMetni,
            h2o: SKPaketServisi.ortak.bakiye?.h2oCenti.map { SKPaketParasi.h2oSayi($0, dil: AppLocale.paraDili) },
            seri: p.map { DurustSeri.gosterilecek(sayac: $0.currentStreak, sonAktifISO: $0.lastActiveDate) },
            okunmamis: userVM.unreadNotificationCount,
            bagli: realTimeVM.isSocketConnected,
            cevrimici: realTimeVM.onlineCount,
            devredildi: realTimeVM.oturumDevredildi
        )
        return content
            .onAppear {
                SKUstBarDeposu.ortak.yaz(ozet)
                // Açılışta (ve uyanış çıkışında: kök yeniden kurulur, çubuk yeniden
                // belirir) $ ve gold OKUNUR — çubuk "-" ile açılmaz (orkestra 12).
                // Gold tek satırlık uçtan (`itemCode=GOLD`), envanter sayfası değil.
                if SKUstBarDeposu.ortak.acilistaTazelenir() {
                    userVM.getUserWallet(forceRefresh: true)
                    userVM.fetchGoldItem(forceRefresh: true)
                    // X300 · B62: zil (ve çekmecenin BİLDİRİMLER işareti, aynı köprü) açılışta OKUNUR — eskiden yalnız
                    // bildirim ekranı / tost / tekrar basış okuyordu: taze açılışta rozet hiç yoktu (`tr/59b`).
                    userVM.getUnreadNotificationCount()
                    // dil-rol K10: seri de açılışta okunur — tek biçim baştan.
                    signalVM.fetchSignalProgress()
                    // H2O: paket ekranının `/sk/wallet` okuması (tek istemci).
                    Task { await SKPaketServisi.ortak.cuzdaniYukle() }
                }
            }
            .onChange(of: ozet) { _, yeni in SKUstBarDeposu.ortak.yaz(yeni) }
            // Tekrar basış = YENİLE: çubuğun gösterdiği sayılar zorla
            // tazelenir ($ · streak · zil). Her dünyanın çubuğu yalnız KENDİ
            // sayacını görür, yani bir basış tek bir tazeleme doğurur.
            // ⚠ gold burada ZORLANMAZ: `fetchGoldItem` önbellekteki envanteri
            //   okur; açılış tazelemesi (yukarıda) tek satırlık ucu zorlar.
            .onChange(of: tekrarBasis) { _, _ in
                userVM.getUserWallet(forceRefresh: true)
                userVM.getUnreadNotificationCount()
                signalVM.fetchSignalProgress()
                Task { await SKPaketServisi.ortak.cuzdaniYukle() }
                #if DEBUG
                print("[skTekrarBasis] ustBar: cüzdan+zil+seri+H2O tazelendi sayac=\(tekrarBasis)")
                #endif
            }
    }
}

// MARK: - Çubuk

struct SKUstBar: View {
    /// Hangi dünyanın çubuğu — sohbet düğmesinin kapısı buradan okunur.
    let dunya: SKDunya

    /// Çubuğun boyu tek yerde (X124-i): ray satırı SE'deki taşmayı buradan hesaplar.
    @MainActor static var cubukBoyu: CGFloat { normalize(48) }

    @EnvironmentObject private var router: MainFlowRouter
    @ObservedObject private var depo = SKUstBarDeposu.ortak
    /// X412 · 37. denetim KARAR (d): zil rozeti glifinin işaretidir, boyu GLİFİNE bağlıdır (Avatar · PulseMark ·
    /// X289 emsali). Glif (16 pt) metin boyuyla büyümediği sürece rozet de L tasarım boyunda kalır — AX1'de «9+»
    /// kapsülü zil glifini örtüyor, sohbet glifine değiyordu (`TF-2017-kanit/x412-son-tarama-b/sonra-tr-2-fun-AX1-canli.png`).
    /// Oran rolün DIŞINDAN `skYaziOlcegi` ile verilir (punto + harf aralığı birlikte); metin boyu canlı değişince
    /// yeniden hesaplanır.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    // ZIL-ROZET-ORANI:BAS
    /// Glifin ölçeği (sabit 1) ÷ rozet rolünün o anki ölçeği: `tasarim` = rolün tasarım puntosu, `olcekli` = metin
    /// boyuyla ölçeklenmiş hâli. L'de 1. Ölçü yoksa 1.
    static func zilRozetOrani(tasarim: CGFloat, olcekli: CGFloat) -> CGFloat {
        guard tasarim > 0, olcekli > 0 else { return 1 }
        return tasarim / olcekli
    }
    // ZIL-ROZET-ORANI:SON
    private var rozetGlifOrani: CGFloat {
        let p = normalize(RDLYaziRolu.rozet.punto)
        return Self.zilRozetOrani(tasarim: p, olcekli: Font.sinirliOlcek(p, RDLYaziRolu.rozet.stil))
    }
    // BUYUK-YAZI-BASAMAKLARI:BAS
    /// X420 denetim 2 (#259, 11-19; tabanda da var, kare `x420-ax1/sart2/once-tr-AX1-ust-cubuk`): AX1'de veri şeridi
    /// merdivenin tabanında (0,76) da sığmıyor, kayan dala düşüyordu — «5.089 gol…» sağ solmanın altında kesik, «İLK GÜN»
    /// ekran dışında. Çubuk sabit chrome (48 pt, glifler 16 pt, metin boyuyla büyümez; zil rozeti emsali KARAR d): büyük
    /// yazıda şerit, kaymadan ÖNCE tabanın altındaki üç basamağı daha dener. En alt basamak = L'deki taban (`taban × oran`;
    /// `oran` = rolün tasarım puntosu ÷ ölçekli puntosu, `zilRozetOrani`): yazı L'deki sözleşme tabanından küçük çizilmez,
    /// sığan EN BÜYÜK basamak seçilir. L'de (`oran` ≥ 1) basamak yok → bugünkü davranış aynen (dört basamak, sonra kayar).
    static func buyukYaziBasamaklari(taban: CGFloat, oran: CGFloat) -> [CGFloat] {
        guard taban > 0, oran.isFinite, oran > 0, oran < 1 else { return [] }
        return [taban * (2 + oran) / 3, taban * (1 + 2 * oran) / 3, taban * oran]
    }
    // BUYUK-YAZI-BASAMAKLARI:SON
    @ObservedObject private var durum = SKKabukDurumu.ortak
    @Environment(\.skCekmeceAc) private var cekmeceAc

    /// Ranked sessizdir (M0 taslağı: `chrome.js` SEMBOL `topbar` →
    /// `const chat = S.screen!=='ranked-terminal'`). Sohbet yalnız Ranked
    /// terminalinde susar; öteki dünyalarda durur.
    private var sohbetVarMi: Bool {
        !(dunya == .terminal && durum.mod == .ranked)
    }

    var body: some View {
        // ═══ ANATOMİ = M0 `chrome.js` topbar (sk-ustbar-sigma, 2026-10-08) ═══
        // M0: `px-2.5` (10) · `gap-2` (8) · ≡ · avatar 24 · şerit `gap-1` (4) ·
        // ikon tuşları `h-4 w-4 px-1` (16 + 4 + 4 = 24). Eski hâl dört ikon
        // tuşunu 44 pt'lik HEDEF kutusuyla SATIRA koyuyordu: 4 × 44 = 176 pt
        // yer, M0'da aynı dört tuş 13 + 24 + 24 + 24 = 85 pt. Şerit 402 pt'te
        // 213 pt'e düşüyor, H2O gelince seri çipinin sayısı sağ solmanın
        // altında kalıyordu (kare `karne/ustbar-h2o-entegre/01-…-tr.png`).
        // Şimdi hedef 44 kalır (HIG, `hedef_alani_guard`), AYAK İZİ M0'ınki
        // (`skAyakIzi`): dokunma alanı komşu boşluğa taşar, çizim taşmaz.
        // Şerit 393 tabanında 248 pt; ölçüm `ustbar_sigma_guard` (S3 bütçe).
        HStack(spacing: 0) {
            Button {
                hapticFeedback()
                cekmeceAc()
            } label: {
                Image(systemName: "line.3.horizontal")
                    .resizable()
                    .scaledToFit()
                    .frame(width: normalize(16), height: normalize(16))
                    .foregroundStyle(Color.rdlSoluk)
                    // 🔴 44pt — HIG'in en eski sayısı, `hedef_alani_guard`ın
                    //   ölçtüğü şey. Glif 16 kalır, DOKUNULABİLİR alan 44
                    //   olur ve ÖLÇEKSİZDİR (X97 #2: `normalize(44)` 402'de
                    //   40,3, SE'de daha az; taban olmaktan çıkıyordu).
                    .frame(width: RDLOlcu.dokunmaTabani, height: RDLOlcu.dokunmaTabani)
                    .contentShape(Rectangle())
                    .skAyakIzi(20)   // M0 ≡: glif + px-0.5
            }
            .accessibilityLabel(AppLocale.t("sk.bar.menu", value: "Menu"))

            Spacer().frame(width: normalizeWidth(8))

            Button {
                hapticFeedback()
                router.pushProfile(context: .terminal)
            } label: {
                Avatar(imageName: depo.ozet.avatarUrl, frame: normalize(24))
                    .frame(width: RDLOlcu.dokunmaTabani, height: RDLOlcu.dokunmaTabani)
                    .contentShape(Rectangle())
                    .skAyakIzi(24)   // M0 avatar h-6 w-6
            }
            .buttonStyle(.plain)
            .accessibilityLabel(AppLocale.t("sk.bar.me", value: "Me"))

            // Canlılık noktası M0'da YOK (A8'de `HeaderView`den taşındı, eksiltme
            // yok); M0'ın avatar→şerit 8'lik boşluğunun İÇİNDE durur: 4 · nokta · 4.
            Spacer().frame(width: normalizeWidth(4))

            canlilikNoktasi

            Spacer(minLength: normalizeWidth(4))

            // ŞERİT ÖNCE SIĞMAYI DENER, SONRA KAYAR (`SKSigmaMerdiveni`):
            // tek satır sözleşmesi (0,76'ya kadar TEK oranla ölçek) bir
            // `ScrollView`in içinde hiç çalışmıyordu — kayan kabın öneri
            // genişliği sonsuzdur. Merdiven önce 1,0 · 0,92 · 0,84 · 0,76'da
            // ölçer; taban da sığmazsa M0'ın kendi davranışı: kayan şerit.
            // `.layoutPriority(1)`: `Spacer` kardeşiyle kalan genişlik
            // BÖLÜNMESİN, merdiven tam genişliğe göre ölçsün.
            SKSigmaMerdiveni {
                veriSeridi
            } tasarsa: {
              // X420 denetim 2: büyük yazıda kaymadan önce L tabanına dek üç basamak daha (`buyukYaziBasamaklari`).
              SKBuyukYaziMerdiveni(basamaklar: Self.buyukYaziBasamaklari(taban: SKMetinSozlesmesi.asgariOlcek, oran: rozetGlifOrani)) {
                veriSeridi
              } tasarsa: {
                ScrollView(.horizontal, showsIndicators: false) {
                    veriSeridi
                }
                // ŞERİT TAŞAR VE KAYAR — taslak da öyle (`overflow-x-auto`), ve
                // taslağın kaydırma kabı BAŞTAN başlar (scrollLeft 0): REHBER hep
                // görünür, taşan uç sağda. Eski çapa `.trailing`di ve bakiye gelince
                // REHBER soldan kırpılıyordu (orkestra denetimi 12, ölçüldü:
                // "EHBER"); şimdi çapa baştan, silinme SAĞDA "devamı var" der.
                // Bu dal yalnız sözleşme tabanında da sığmayan şerit için (ör. 7
                // haneli $ + 3 haneli seri, `ustbar_sigma_guard` S3 ölçer).
                .defaultScrollAnchor(.leading)
                .mask(
                    LinearGradient(
                        stops: [.init(color: .black, location: 0),
                                .init(color: .black, location: 0.92),
                                .init(color: .clear, location: 1)],
                        startPoint: .leading, endPoint: .trailing
                    )
                )
              }
            }
            .layoutPriority(1)

            // Eylem tuşları sabit: sohbet (Ranked terminalinde susar) + zil.
            // M0'da ikisi de şeridin içinde (`gap-1`); burada şeritin DIŞINDA
            // sabit (orkestra 12: baştan çapalı şeritte zil sağ solmanın
            // altında kalıyordu). Aralık M0'ınki: 4.
            if sohbetVarMi {
                Spacer().frame(width: normalizeWidth(4))
                simgeDugmesi("bubble.left", etiket: "sk.bar.chat",
                             eylem: { router.pushWorldChat() })
            }
            Spacer().frame(width: normalizeWidth(4))
            zilDugmesi
        }
        // Dış pay = RAY SATIRININ 12'si (M0 `px-2.5` = 10 ritim alfabesinde
        // yok, `kap_dili_guard` K4; 12 T5 ızgarasında ve ray ile hizalı — eski
        // not "iki satır 2pt farkla hizalı" diyordu, şimdi 0). Eski hâlde pay
        // YOKTU çünkü 44'lük kutular glifi zaten 14 pt içeride tutuyordu.
        .padding(.leading, normalizeWidth(12))
        .padding(.trailing, normalizeWidth(12))
        .frame(height: Self.cubukBoyu)
        // Köprü BURADA DEĞİL (#47): `SKKokKabuk.body` tek yerde takar.
    }

    /// Veri şeridi — merdivenin her basamağında ve kayan dalda AYNI içerik.
    private var veriSeridi: some View {
        HStack(spacing: normalizeWidth(4)) {
            rehberCipi
            // Para çipleri TEK bileşenden (`SKParaCipi`, G8 "8 biçim → 1").
            // `para` zaten "$…" biçiminde gelir (`SKSanalDolar.metin`).
            cuzdanCipi(SKParaCipi(deger: depo.ozet.para, birim: .yok, renk: .rdlVurgu))
            cuzdanCipi(SKParaCipi(deger: depo.ozet.gold, birim: .gold, renk: .rdlMetin))
            // X97 #17: okunmamış H2O'da düğme de yok. Boş etiketli düğme ağaçta 0×0
            // etiketsiz öğe (VoiceOver gürültüsü) ve HStack'te fazladan 4 pt aralıktı.
            if depo.ozet.h2o != nil {
                cuzdanCipi(SKParaCipi(deger: depo.ozet.h2o, birim: .h2o, renk: .rdlVeri))
            }
            seriDugmesi
            // Sohbet ve zil ŞERİTTE DEĞİL: eylem tuşları sağda sabit durur
            // (yukarıda); şeritte yalnız veri çipleri kayar (orkestra 12:
            // baştan çapalı şeritte zil sağ solmanın altında kalıyordu).
            // Tur tekrar düğmesi BURADA DEĞİL: `HeaderView`den önce
            // buraya taşınmıştı, 30 pt'lik ⓘ 402 pt'te GUIDE çipini
            // silinmenin altına itti (tek satır sözleşmesi). Orkestra
            // 2026-09-26: çekmeceye (`SKCekmece` "REPLAY TOUR" satırı) —
            // plan §0.3 "rayda olmayan her şey çekmecede". Eksiltme yok.
        }
        .padding(.vertical, normalize(4))
    }
    // ── Parçalar ─────────────────────────────────────────────────────────

    /// Canlılık noktası — `HeaderView.zincirSatiri(nokta: true)` dalının
    /// aynısı (A8'de taşındı; üst çubukta KALIR, orkestra 2026-09-26):
    /// 5 pt daire, bağlıyken cyan, kopukken amber;
    /// sesi üç dürüst hâli okur. Kelime yok: bar zaten dolu, nokta ve renk
    /// "dünya açık" demeye yeter (HeaderView'in kendi R0 MUTE reçetesi).
    private var canlilikNoktasi: some View {
        let o = depo.ozet
        let ses = o.bagli
            ? (o.cevrimici > 0
                ? String(format: AppLocale.t("activity.live.online"), o.cevrimici)
                : AppLocale.t("activity.live.linking"))
            : (o.devredildi ? AppLocale.t("activity.live.elsewhere") : AppLocale.t("activity.live.reconnecting"))   // X67 — nokta düğme değil: «dokun» yalnız SKDevirSeridi
        return Circle()
            .fill(o.bagli ? Color.brandCyan : Color.brandAmber)
            .frame(width: normalize(5), height: normalize(5))
            .accessibilityLabel(ses)
    }

    /// Tek çip, hep aynı yerde (web AppBar): sunucu denemesi koşarken deneme
    /// saati `TRIAL m:ss · <kademe>` (son 30 sn `TRIAL ENDS` + nabız; 5 dakikadan
    /// uzakken saat dakika çözünürlüklü, X347 `SKDenemeKurali.sayacMetni`), öteki her
    /// hâlde bugünkü GUIDE. Kaynak yalnız `GET /sk/path › trial`; null / 404 /
    /// OFFLINE → GUIDE (Blok 267 · T3). Saat oyun saatidir (sunucu farkı).
    private var rehberCipi: some View {
        Button {
            hapticFeedback()
            router.pushTutorials()
        } label: {
            Group {
                if let trial = SKIlerlemeServisi.ortak.yol.veri?.trial {
                    // Saat yalnız sunucu bir deneme cevapladıyken koşar. Kadans tek
                    // kaynaktan (`CountdownCadence`): son 5 dk saniyelik, öncesi 10 sn;
                    // metin o kadansın çözünürlüğünü basar (X347: 10 sn'lik tikte saniye yok).
                    // Bitiş anı cihaz eksenine sunucu farkıyla çevrilir.
                    SKSayacTakvimi(.countdown(deadline: denemeBitisi(trial))) { _ in
                        denemeCipi(trial)
                    }
                } else {
                    rehberYazisi
                }
            }
            .contentShape(SKDokunmaSekli())
        }
        .buttonStyle(.plain)
        .fixedSize()
        // Açılışta bir okuma (yoklama yok): sonraki okumalar dürtü `trial`,
        // sunucunun adlı anı (tek zamanlayıcı) ve Streak sayfası.
        .task { await SKIlerlemeServisi.ortak.yenile() }
    }

    private func denemeBitisi(_ trial: SKDenemeDurumuDTO) -> Date? {
        let simdi = SKDenemeKurali.oyunSimdiMs(cihazEpochMs: SKOyunSaati.ortak.kaynak.cihazEpochMs,
                                               sunucuFarkiMs: SKOyunSaati.ortak.saat.sunucuFarkiMs)
        return SKDenemeKurali.gorunum(trial, simdiMs: simdi).bitisMs.map {
            Date(timeIntervalSince1970: Double($0 - (SKOyunSaati.ortak.saat.sunucuFarkiMs ?? 0)) / 1000)
        }
    }

    @ViewBuilder
    private func denemeCipi(_ trial: SKDenemeDurumuDTO) -> some View {
        let simdi = SKDenemeKurali.oyunSimdiMs(cihazEpochMs: SKOyunSaati.ortak.kaynak.cihazEpochMs,
                                               sunucuFarkiMs: SKOyunSaati.ortak.saat.sunucuFarkiMs)
        if let d = SKDenemeKurali.cip(trial, simdiMs: simdi) {
            let baslik = Text(d.bitiyor ? AppLocale.t("sk.bar.trial.ends", value: "TRIAL ENDS")
                                        : AppLocale.t("sk.bar.trial", value: "TRIAL"))
            // Kademe adı İngilizce kalır (KARAR 57): yerelsiz büyür, rolün TR kasası «ANCİENT» yapmasın (emsal `SKOrsTarif.swift:193`).
            let kademe = Text(verbatim: SKOrsMetin.kademeAdi(d.tier).buyukHarf(.kod))
            // X347 · YUVA: çipin genişliği iki biçimin GENİŞ olanından (gizli ölçü metinleri): saatin `m:ss` hâli
            // («24:59») ve uzak biçim («24 DK» · «24M»; Onay 291 B, rozet rolünde büyük harf). Çip `.fixedSize()` taşır:
            // yuvasız uzun biçim çipi büyütüp üst şeridi merdivenin bir alt basamağına / kaymaya iterdi. Görünen metin
            // yuvanın üstüne çizilir ve şeridin kendi basamaklarıyla (`SKYuvaMetni`: punto + aralık birlikte) sığar.
            // Mono temada iki biçim eşit genişlikte; Inter temasında uzak biçim 0,9 pt geniş — yuva onu da kapsar,
            // metin ölçek 1'de kalır (kardeş çiplerle aynı boy), 5 dk eşiğinde çip oynamaz (Onay 291 NOT-4).
            SKYuvaMetni {
                ZStack {
                    (baslik + Text(verbatim: " " + SKDenemeKurali.sayacYuvasi(d.kalanMs) + " · ") + kademe)
                        .rdlYazi(.rozet)
                        .monospacedDigit()
                        .skSatirSarar(dogalEn: true)
                    (baslik + Text(verbatim: " " + SKDenemeKurali.sayacUzakYuvasi(d.kalanMs) + " · ") + kademe)
                        .rdlYazi(.rozet)
                        .monospacedDigit()
                        .skSatirSarar(dogalEn: true)
                }
            } icerik: {
                (baslik + Text(verbatim: " " + SKDenemeKurali.sayacMetni(d.kalanMs) + " · ") + kademe)
                    .rdlYazi(.rozet)
                    .monospacedDigit()   // X347b: rakamlar sabit genişlik — Inter'de m:ss saniyeden saniyeye oynamaz
                    .skSatirSarar(dogalEn: true)
            }
                .foregroundStyle(d.bitiyor ? Color.rdlKor : Color.rdlAmber)
                .opacity(d.bitiyor && (d.kalanMs / 1000) % 2 == 0 ? 0.55 : 1)
                .rdlTusIcBoslugu(.rozet, 4)
                .padding(.vertical, normalize(2))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
                        .stroke(d.bitiyor ? Color.rdlKor : Color.rdlAmber, lineWidth: 1)
                )
                .accessibilityLabel(AppLocale.t("sk.bar.trial.aria", value: "Your first 30 minutes"))
                // X347: VoiceOver kalan süreyi de söyler (etiket aynen; süre değer olarak, kısaltmasız).
                .accessibilityValue(SKDenemeKurali.sayacSesli(d.kalanMs))
        } else {
            rehberYazisi
        }
    }

    /// Bugünkü GUIDE (değişmedi; deneme yokken, bitince ve OFFLINE'da).
    private var rehberYazisi: some View {
        Text(AppLocale.t("sk.bar.guide", value: "GUIDE"))
            .rdlYazi(.rozet)
            .skSatirSarar(dogalEn: true)
            .foregroundStyle(Color.rdlSoluk)
            .rdlTusIcBoslugu(.rozet, 4)
            .padding(.vertical, normalize(2))
            .overlay(
                RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
                    .stroke(Color.rdlCizgi, lineWidth: 1)
            )
    }

    /// Cüzdana giden para çipi. Değer ve birim `SKParaCipi`de ayrı `Text`ler
    /// (`strings_doctor` C11: enterpolasyonlu ham nesir yok); `deger: nil`
    /// olan çip hiç çizilmez (H2O, D7).
    private func cuzdanCipi(_ cip: SKParaCipi) -> some View {
        Button {
            hapticFeedback()
            router.pushWallet()
        } label: { cip.contentShape(SKDokunmaSekli()) }
        .buttonStyle(.plain)
        .fixedSize()
    }

    private var seriDugmesi: some View {
        Button {
            hapticFeedback()
            // SK dünyasının 🔥'i SK Streak sayfasına gider (M0 `topbar`: SK'de
            // `streak`, Classic'te `ch-streak`); CH StreakHub Pro rayında kalır.
            SKYol.skStreak.yurut(router)
        } label: {
            HStack(spacing: normalizeWidth(4)) {
                // Alev bir HEDEF değil, satırın süsü: metnin içinde yaşar,
                // metinle birlikte ölçeklenir. Kendi frame'i olsaydı hem
                // sabit bir punto hem de 44pt'nin altında bir "tetik"
                // doğardı — ikisi de ölçülen borç.
                Text(Image(systemName: "flame.fill"))
                    .foregroundStyle(Color.brandRed)
                // ZERO LAW — kırık/başlamamış seri SAYI göstermez.
                // Seri > 0'da "Day" sözcüğü DÜŞER (M1-E · E-2, notu §9 D7):
                // alev + sayı yeter (🔥 12), şerit 402 pt'te taşıyordu;
                // sesli okuma `daysVoice` sözcüğü söyler (aşağıda).
                if let seri = depo.ozet.seri, seri > 0 {
                    Text(verbatim: TrueScale.exact(seri, dil: AppLocale.paraDili))
                        .monospacedDigit()
                        .foregroundStyle(Color.rdlMetin)
                } else if depo.ozet.seri == 0 {
                    // DİL — ZeroLaw durum sözü, seçili dilde (dil-rol 10-07, KARAR 58 b; 09-21 "[K]" notunun yerine):
                    //   `ZeroLaw` sözlüğü oyunun KENDİ mührüdür ve iki dilde
                    //   de aynı basılır (emsal: `HeaderView:138`,
                    //   `TopNavigatorBar:233`). Sayı yerine bir SÖZ koymak
                    //   Zero Law'ın kendisidir: "başlamamış bir seri 0 yazmaz".
                    Text(verbatim: ZeroLaw.dayOne).foregroundStyle(Color.rdlMetin)
                }
            }
            .rdlYazi(.satirMetni)
            .frame(height: RDLOlcu.dokunmaTabani)
            .contentShape(SKDokunmaSekli())
        }
        .buttonStyle(.plain)
        .fixedSize()
        .accessibilityLabel(depo.ozet.seri.map { ZeroLaw.daysVoice($0) } ?? AppLocale.t("sk.m3.durum.soruluyor"))
    }

    private var zilDugmesi: some View {
        Button {
            hapticFeedback()
            router.pushNotificationsScreen()
        } label: {
            Image(systemName: "bell.fill")
                .resizable()
                .scaledToFit()
                .frame(width: normalize(16), height: normalize(16))
                .foregroundStyle(Color.rdlSoluk)
                .padding(normalize(4))   // M0 glif kutusu 24 (B63 · `zilRozeti`)
                .overlay(alignment: .topTrailing) { zilRozeti }
                .frame(width: RDLOlcu.dokunmaTabani, height: RDLOlcu.dokunmaTabani)
                .contentShape(Rectangle())
                .skAyakIzi(24)   // M0 zil: h-4 w-4 px-1
        }
        .buttonStyle(.plain)
        .fixedSize()
        .accessibilityLabel(AppLocale.t("sk.bar.notifications", value: "Notifications"))
    }

    /// Zilin okunmamış rozeti — B63 · X289: M0'ın 24'lük GLİF kutusuna bağlı
    /// (`px-1 py-1` + `h-4 w-4`; rozet `-right-0.5 -top-0.5` = 2 pt dışarı).
    /// Eski hâl 44'lük dokunma kutusuna bağlıydı ve −5 kaydırılıyordu: rozetin
    /// tepesi 48'lik çubuğun ≈ 3 pt dışına, saat bandına taşıyordu. Şimdi
    /// tepesi çubuğun 10 pt içinde; 44 hedef ve «9+»/«99+» (X261) aynen.
    @ViewBuilder
    private var zilRozeti: some View {
        if depo.ozet.okunmamis > 0 {
            // X412 (TF 2017 son tarama ✗2): rozet 24'lük glif kutusunun OVERLAY'inde; overlay ona kutunun enini
            // önerir. AX1'de «9+» 24 pt'ye 0,76'da da sığmıyor, tek satır sözleşmesi «…» kesiyordu. Kapsül kendi
            // doğal eninde çizilir (`.fixedSize()`, rozet_eksen R1; yerleşimi değiştirmez, overlay yer kaplamaz).
            // Boyu glifine bağlı (KARAR d, `rozetGlifOrani`).
            Text(verbatim: RozetSayisi.metin(depo.ozet.okunmamis, tavan: RozetSayisi.bildirimTavani))
                .rdlYazi(.rozet)
                .environment(\.skYaziOlcegi, rozetGlifOrani)
                .skSatirSarar(dogalEn: true)
                .fixedSize()
                .monospacedDigit()
                .foregroundStyle(Color.inkOnAccent)
                .rdlTusIcBoslugu(.rozet, 4)
                .background(Capsule().fill(Color.brandRed))
                .offset(x: normalizeWidth(2), y: -normalize(2))
        }
    }

    private func simgeDugmesi(_ sembol: String, etiket: String,
                              eylem: @escaping () -> Void) -> some View {
        Button {
            hapticFeedback()
            eylem()
        } label: {
            Image(systemName: sembol)
                .resizable()
                .scaledToFit()
                .frame(width: normalize(16), height: normalize(16))
                .foregroundStyle(Color.rdlSoluk)
                .frame(width: RDLOlcu.dokunmaTabani, height: RDLOlcu.dokunmaTabani)
                .contentShape(Rectangle())
                .skAyakIzi(24)   // M0 sohbet: h-4 w-4 px-1
        }
        .buttonStyle(.plain)
        .fixedSize()
        .accessibilityLabel(AppLocale.t(etiket, value: "Chat"))
    }
}


// MARK: - Bakiye şeridi (çubuk ve çekmece aynı şeyi iki kez yazmasın)

struct SKBakiyeSeridi: View {
    let ozet: SKUstBarOzeti

    /// Aynı rol, aynı merdiven (sk-ustbar-sigma): çekmece 300 pt, şerit
    /// avatar + paydan sonra ~228 pt — `$10.038,00 · 40.000 gold · 385,56 H2O`
    /// 12 pt'te sığmaz ve `skTekSatir` her `Text`i AYRI oranda küçültürdü.
    /// Tabanda da sığmazsa aynı satır sözleşmenin kendi davranışıyla kalır.
    var body: some View {
        SKSigmaMerdiveni { satir } tasarsa: { satir }
    }

    private var satir: some View {
        HStack(spacing: normalizeWidth(4)) {
            SKParaCipi(deger: ozet.para, birim: .yok)
            Text(verbatim: "·")
            SKParaCipi(deger: ozet.gold, birim: .gold)
            // Okunamayan H2O yok (D7) — ayraç da onunla gelir.
            if ozet.h2o != nil {
                Text(verbatim: "·")
                SKParaCipi(deger: ozet.h2o, birim: .h2o)
            }
        }
        .rdlYazi(.satirMetni)
    }
}

// MARK: - Ayak izi (44 pt hedef, M0 kutusu)

extension View {
    /// 44 pt'lik dokunma hedefini KORUR, satırda M0'ın ikon kutusu kadar yer
    /// tutar (sk-ustbar-sigma, 2026-10-08). Negatif yatay pay: yerleşim
    /// `genislik` pt önerir, görünüm ve `contentShape` 44'te kalır — dokunma
    /// alanı komşu BOŞLUĞA taşar (çizim taşmaz; komşu tuşla örtüşen dilimde
    /// `HStack`in sonraki çocuğu üsttedir). `hedef_alani_guard` için zincirde
    /// `.frame(44, 44)` durur; `ustbar_sigma_guard` S1 dört tuşta bunu arar.
    /// X97 #2: hedef ÖLÇEKSİZ 44, ayak izi M0'ın ölçekli kutusu; pay ikisinin farkı.
    func skAyakIzi(_ genislik: CGFloat) -> some View {
        padding(.horizontal, -(RDLOlcu.dokunmaTabani - normalize(genislik)) / 2)
    }
}

// MARK: - Dokunma şekli (görünen boy değişmez)

/// X97 #2 — dokunma tabanı (`RDLOlcu.dokunmaTabani`) bir ŞEKİLDİR, yerleşim çerçevesi değil:
/// görünen boy ve satır ritmi oynamaz, çevresindeki boşluk dokunulur olur. `SKBilgiDugmesi`
/// emsali. Boy ve en asgaridir; öğe zaten büyükse kendi kutusu kalır. `kayma`: alanın dikey kayması (pt).
struct SKDokunmaSekli: Shape {
    var boy: CGFloat = RDLOlcu.dokunmaTabani
    var kayma: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let en = max(rect.width, RDLOlcu.dokunmaTabani)
        let dikey = max(rect.height, boy)
        return Path(CGRect(x: rect.midX - en / 2, y: rect.midY - dikey / 2 + kayma, width: en, height: dikey))
    }
}


// MARK: - Büyük yazı merdiveni (X420)

/// `SKSigmaMerdiveni`nin `tasarsa` dalında durur: şerit sözleşme tabanında da sığmadıysa ve yazı büyükse
/// (`basamaklar` üç değer; `SKUstBar.buyukYaziBasamaklari`) tabanın altındaki basamakları sırayla dener, sığmazsa
/// `tasarsa` (kayan şerit). Basamak yoksa (L) tek aday `tasarsa`. Eksiltme yok: hiçbir çip gizlenmez.
private struct SKBuyukYaziMerdiveni<Icerik: View, Tasma: View>: View {
    let basamaklar: [CGFloat]
    @ViewBuilder let icerik: () -> Icerik
    @ViewBuilder let tasarsa: () -> Tasma

    var body: some View {
        // `tasarsa()` TEK yerde (kimlik: basamaklar gelip gidince kayan şerit yeniden kurulmaz, `kabuk_kimlik_guard` Y1).
        ViewThatFits(in: .horizontal) {
            if basamaklar.count == 3 {
                icerik().environment(\.skYaziOlcegi, basamaklar[0])
                icerik().environment(\.skYaziOlcegi, basamaklar[1])
                icerik().environment(\.skYaziOlcegi, basamaklar[2])
            }
            tasarsa()
        }
    }
}

// MARK: - Yuvaya sığan metin (X347)

/// Sabit genişlikli bir yuva (gizli ölçü metni `yuva`) ve üstüne çizilen metin (`icerik`): şeridin basamaklarını
/// (`SKMetinSozlesmesi.seritBasamaklari`, 1 → 0,76) atadan gelen ölçeğe GÖRE dener — `rdlYazi` puntoyu ve harf aralığını
/// birlikte küçültür (`minimumScaleFactor` aralığı küçültmez; tek başına yetmez). Hiçbiri sığmazsa taban basamak çizilir
/// ve içeriğin tek satır sözleşmesi gerisini taşır. `SKSigmaMerdiveni`nin yuva içi karşılığı (o, ölçeği mutlak kurar).
private struct SKYuvaMetni<Yuva: View, Icerik: View>: View {
    @Environment(\.skYaziOlcegi) private var olcek
    @ViewBuilder let yuva: () -> Yuva
    @ViewBuilder let icerik: () -> Icerik

    var body: some View {
        let b = SKMetinSozlesmesi.seritBasamaklari
        yuva()
            .hidden()
            .overlay {
                ViewThatFits(in: .horizontal) {
                    icerik().environment(\.skYaziOlcegi, olcek * b[0])
                    icerik().environment(\.skYaziOlcegi, olcek * b[1])
                    icerik().environment(\.skYaziOlcegi, olcek * b[2])
                    icerik().environment(\.skYaziOlcegi, olcek * b[3])
                    icerik().environment(\.skYaziOlcegi, olcek * b[3])
                }
            }
    }
}
