//
//  SKUyanisAkisi.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (M1-C1)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Uyanışın vuruşunu yazan TEK yer. Çizelge (`SKVurus`, `SKUyanisZamanlari`)
//  çekirdekte ve nöbetlidir (`sk_anatomi` A1–A3); bu nesne onu ZAMANA ve
//  OYUNCUYA bağlar.
//
//  ═══ İKİ TÜR GEÇİŞ (not §4) ═══════════════════════════════════════════════
//  · Zamanlayıcı geçişi prototipin `advanceIf(from, to)` anlamındadır:
//    *"hâlâ o vuruştaysan ilerle"*. Oyuncu araya girdiyse (ör. intro'da tuşa
//    bastı) geç kalan zamanlayıcı hiçbir şey yazmaz.
//  · Oyuncu geçişi bir olay fonksiyonudur (`tusaBasildi`).
//
//  ═══ KÖK DİSİPLİNİ (not §5) ═══════════════════════════════════════════════
//  Bu nesne kökte `let` durur; onu yalnız YAPRAKLAR gözler. Kök gövdesi
//  vuruş değişince yeniden değerlendirilmez.
//
//  ⚠ NEDEN `@Observable`, `ObservableObject` DEĞİL (ölçüldü 2026-09-24):
//    ilk yazım `ObservableObject` + `@Published` idi ve yaprak
//    `@ObservedObject` ile gözlüyordu. `objectWillChange` YAYINLANDI (sink
//    ile görüldü) ama yaprağın gövdesi BİR KEZ BİLE yeniden değerlendirilmedi
//    (gövdeye konan iz iki ilk çizimden sonra sustu; iOS 27 simülatör,
//    `-skBeat intro`). Sebep ÖLÇÜLEMEDİ. `@Observable`a geçince aynı akış
//    ilk denemede çizildi. Ayrıca doğru olan da bu: yaprak yalnız OKUDUĞU
//    alana abonedir, kök hiçbirini okumaz.
//
//  ═══ BU ADIMDA ════════════════════════════════════════════════════════════
//  intro → prompt (T_PROMPT) · intro/prompt → waking (tuş) · waking → awake
//  (WAKE_MS) · awake → strike-offer (AI_DELAY + n·42 + OFFER_AFTER_AI; n =
//  AI satırının o dildeki harf sayısı). Strike ve sonrası sonraki adımlarda.
//
//  ═══ STRIKE (M1-C4d) ══════════════════════════════════════════════════════
//  strike-offer → (tuş) strike-live: TRANSFORM_MS (A3) boyunca klavye
//  Paragon'a döner, sonra SUNUCU pozisyonu açar (`SKStrikeServisi`); canlı
//  işaret saniyede bir yoklanır (`SKStrikeYoklama`; son uyanış bitişe hizalı);
//  süre dolunca sunucu kapatır ve sonuç döner
//  → strike-result → (RESULT_TO_BOARD_MS, alan varsa) leaderboard. Ekonomi
//  sayısı istemcide YOK. Hata = dürüst geri dönüş (fiyat yok, ağ yok): teklif
//  ekranı sebebini tek satırla söyler; sonuç uydurulmaz.
//  ⚠ leaderboard → connect zamanlayıcısı BAĞLI DEĞİL: connect sahnesi henüz
//    yazılmadı; boş bir vuruşa düşmek yerine tablo durur (DURUM.md › C4d).
//

import CoreGraphics
import FirebaseAuth
import Foundation
import Observation

@MainActor
@Observable
final class SKUyanisAkisi {

    private(set) var vurus: SKVurus
    /// Klavyeyi uyandıran tuşun kodu (prototipin `origin`i) — uyanma dalgası
    /// oradan yayılır.
    private(set) var koken: String?
    /// intro saatinin başladığı an. `nil` = saat henüz başlamadı (disclaimer
    /// kabul edilmeden intro başlamaz — not §1).
    private(set) var introBaslangic: Date?
    /// `awake`e girilen an — AI satırının harf saati buradan akar.
    private(set) var uyanikBaslangic: Date?
    /// Uyanma dalgasının başladığı an (oyuncunun tuşu). `-skBeat` ile doğrudan
    /// `awake`e atlanırsa `nil` kalır ve klavye dalgasız, uyanık çizilir.
    private(set) var uyanmaBaslangic: Date?
    /// Klavye görünür mü — prototipin `keyboardVisible`i:
    /// `introComplete || elapsed >= T_LINE1_END`.
    private(set) var klavyeGorunur = false

    /// AI satırının harf aralığı (ms). Kaynak: `Landing.tsx`
    /// `setInterval(…, 42)` — adlandırılmış bir sabit değil, satır içi sayı;
    /// bu yüzden `SKUyanisZamanlari`nda (A3) değil burada.
    // `nonisolated`: sabit bir sayı; `SKUyanisSatirlari.aiHarfi` (izolasyonsuz)
    // okur — ana aktöre bağlı kalınca Swift 6 uyarısı veriyordu (denetim D).
    nonisolated static let aiHarfMs = 42
    /// Klavyenin belirmesi (ms). Kaynak: `Landing.tsx` klavye kabı
    /// `transition-[opacity,max-width] duration-[1400ms]`. ⚠ Adlı sabit
    /// olduğu için `hareket_dili_guard` H2 (literal süre alfabesi) onu
    /// SAYMAZ — bu bilerek ve yazılı: süre uydurulmadı, prototipten geldi.
    static let klavyeBelirmeMs = 1_400
    /// AI satırında kaç harfte bir tık (`Landing.tsx` `count % 3`).
    static let aiTikAdimi = 3

    // MARK: Strike durumu (sunucudan; istemci yalnız çizer)

    /// Sunucunun açılış cevabı; `nil` = henüz açılmadı ("TRANSFORMING").
    private(set) var strikeAcilisi: SKStrikeAcilisiDTO?
    /// Son canlı işaret (`GET …/strike/:id`, OPEN).
    private(set) var strikeCanli: SKStrikeCanliDTO?
    /// Yerel bitiş saati: sunucunun `remainingMs`i + okuma anı (saat farkı
    /// taşınmaz; halka ve saniye buradan akar).
    private(set) var strikeBitis: Date?
    /// Sonuç (strike-result ve leaderboard).
    private(set) var strikeSonucu: SKStrikeSonucuDTO?
    /// Dürüst durum satırı: teklife neden dönüldü ya da kapanış neden olmadı.
    private(set) var strikeNotu: SKStrikeHatasi?
    /// Art arda lehte tik sayısı (prototip `combo`); 3'ten itibaren görünür.
    private(set) var kombo = 0
    /// Kapanış isteği yolda (CLOSE NOW ikinci kez basılmaz).
    private(set) var kapaniyor = false
    /// Bu süreçte sonuçlanan strike sayısı (klavye Paragon'da kalır).
    private(set) var strikeSayisi = 0
    // MARK: Cüzdan ve kimlik (M1-C5c)

    /// Bağlama neden olmadı — kart ve sheet tek satırla söyler.
    private(set) var cuzdanNotu: SKCuzdanHatasi?
    /// Apple/Google penceresi ya da sunucu yazımı yolda (kimlik bekleniyor).
    private(set) var kimlikBekleniyor = false
    /// identity vuruşuna girilen an — glitch ve SK·AI saati buradan akar.
    private(set) var kimlikBaslangic: Date?
    /// Sonuç kartındaki "+N gold" rozetinin küresel çerçevesi (uçan gold kalkışı).
    /// GÖZLENİR (`@ObservationIgnored` değil): uçuş yaprağı çerçeve gelince
    /// yeniden değerlendirilsin — ilk gold (0→N) tesadüfi çizime bağlı kalmasın
    /// (orkestra denetimi 10). Yerleşimde bir kez yazılır, her karede değil.
    var goldRozetCercevesi: CGRect = .zero

    // MARK: Arcade (M1-C5d) — tur, giriş ve uzlaşma SUNUCUDAN

    private(set) var arcadeTur: SKArcadeTurDTO?
    private(set) var arcadeGiris: SKArcadeDurumDTO?
    private(set) var arcadeGirisId: String?
    private(set) var arcadeNotu: SKArcadeHatasi?
    /// Tek satırlık bilgi ("tur sensiz kilitlendi") — yeni tur gelince silinir.
    private(set) var arcadeBilgi: String?
    private(set) var arcadeMiktar: Double = 0
    /// Kilitliyken canlı fiyat izi (prototip `points`, son 240).
    private(set) var arcadeFiyatIzi: [Double] = []
    /// Yerel kilit/kapanış anları (sunucu saatinden fark taşınmaz; sunucunun kalan süresi okunur).
    private(set) var arcadeKilitAni: Date?
    private(set) var arcadeKapanisAni: Date?
    /// YALNIZ DEBUG probe: atlanan vuruşun neden gösterilemediği (M0 `jumpToBeat` notu).
    private(set) var probeNotu: String?
    @ObservationIgnored private var arcadeGorevi: Task<Void, Never>?
    @ObservationIgnored private var arcadeSonNabiz = -1

    /// SK·AI satırının cümlesi — `awake`e girerken beslemenin o anki hâline göre
    /// BİR KEZ seçilir (canlı · çevrimdışı · bağlanıyor); tık ve teklif süresi bu
    /// cümlenin harf sayısından. Yazım sırasında besleme değişse cümle ATLAMAZ
    /// (orkestra denetimi 8, 2026-09-26).
    private(set) var aiCumleAnahtari = "uyanis.ai"
    /// Klavye ısısı (prototip `setHeat(pnlPct / 0.8)`): kârda parlar, zararda söner.
    private(set) var klavyeIsisi: Double = 0
    /// Klavye nabzı (prototip `pulse()`): strike başlarken bütün klavye flaşlar.
    private(set) var klavyeNabzi: Date?
    /// Dış tuş flaşı (arcade ↑/↓ — prototip `flash('ArrowRight'|'ArrowLeft')`).
    private(set) var klavyeFlasi: SKKlavyeDisFlas?
    /// Klavyenin küresel çerçevesi — parçacıklar oradan doğar.
    @ObservationIgnored var klavyeCercevesi: CGRect = .zero
    @ObservationIgnored private var strikeGorevi: Task<Void, Never>?
    @ObservationIgnored private var sonFiyat: Double?
    @ObservationIgnored private var sonTik: Date = .distantPast
    @ObservationIgnored private var sonNabizSaniye = -1

    // MARK: Zamanlayıcı (`SKUyanisZamanlayici`: tek uyku, tekdüze saat — orkestra denetimi 2)
    //
    // Her vuruşun "N ms sonra şu" işleri oraya yazılır; ⓘ açıkken saat durur,
    // kapanınca açık kalınan süre bitiş anlarına eklenir; vuruş değişince eski
    // vuruşun işleri düşer. Ölçümü ve gerekçesi o dosyanın başlığında.
    @ObservationIgnored private let zamanlayici = SKUyanisZamanlayici()
    /// ⓘ açıkken ERTELENEN sonuç gösterimi (strike ya da arcade): veri hazır
    /// tutulur, sahne geçişi + ses + parçacık + gold uçuşu ⓘ kapanınca oynar.
    @ObservationIgnored private var bekleyenGosterim: (@MainActor (SKUyanisAkisi) -> Void)?
    @ObservationIgnored private let bitis: (SKUyanisVaris) -> Void
    /// Bir ⓘ sayfası açık mı (kök yazar). Açıkken vuruş zamanlayıcıları DURUR,
    /// kapanınca kaldıkları yerden sürer — sonuç ekranı dersin kendisidir
    /// (KARAR 10; orkestra denetimi 2026-09-26: ücret ⓘ açıkken sonuç ve
    /// leaderboard sheet arkasında geçiyordu). Sunucu saatleri (strike, arcade)
    /// durmaz: pozisyon sunucuda sürer, yalnız SAHNE bekler.
    private(set) var bilgiAcik = false

    /// Kök ⓘ sayfasının açılış/kapanışını bildirir (kök alan OKUMAZ, yalnız çağırır).
    /// Açılış: saat görevi iptal, an kaydedilir. Kapanış: açık kalınan süre her
    /// bitiş anına eklenir, saat yeniden kurulur, ertelenmiş sonuç varsa O AN oynar.
    func bilgiDurumu(acik: Bool) {
        guard acik != bilgiAcik else { return }
        bilgiAcik = acik
        if acik {
            zamanlayici.duraklat()
            SKUyanisGunluk.yaz("[skUyanis] ⓘ açıldı — vuruş saati durdu (\(zamanlayici.bekleyenSayisi) iş bekliyor)")
        } else {
            let gecen = zamanlayici.surdur()
            SKUyanisGunluk.yaz("[skUyanis] ⓘ kapandı — \(gecen) eklendi, saat sürüyor")
            if let g = bekleyenGosterim {
                bekleyenGosterim = nil
                g(self)
            }
        }
    }
    /// h.46a'nın girdisi: oyuncu kabuk sorusunu uyanış BAŞLAMADAN önce
    /// cevaplamış mıydı (`SKUyanisKaydi.basla()`). Bitişte seçim buna göre
    /// korunur ya da SK › Fun › Terminal'e inilir.
    @ObservationIgnored private let basladigindaYanitliydi: Bool

    init(baslangic: SKVurus = .intro, basladigindaYanitliydi: Bool, bitis: @escaping (SKUyanisVaris) -> Void) {
        self.vurus = baslangic
        self.basladigindaYanitliydi = basladigindaYanitliydi
        self.bitis = bitis
    }

    /// intro'yu geçmiş mi (prototipin `introComplete`i).
    var introTamam: Bool { vurus.sira >= SKVurus.prompt.sira }
    /// Klavye uyandı mı (prototipin `lit`i).
    var uyandi: Bool { vurus.sira >= SKVurus.waking.sira }

    // MARK: - Saat

    /// Disclaimer kapalı: saat başlar. Bir kez; ikinci çağrı no-op.
    /// Başlangıç vuruşunun zamanlayıcısı (varsa) burada kurulur — `-skBeat`
    /// bir vuruşa atladığında prototipin `jumpToBeat`ı gibi o vuruşun kendi
    /// zamanlayıcısı koşar.
    func saatiBaslat() {
        guard introBaslangic == nil else { return }
        introBaslangic = Date()
        SKSesCalar.ortak.hazirla()   // kit ilk dokunuştan önce hazır olsun (M1-C4)
        Task { await SKStrikeServisi.ortak.yukle() }
        Task { await SKCuzdanServisi.ortak.yukle() }
        Task { await SKArcadeServisi.ortak.yukle() }
        SKUyanisGoldDeposu.ortak.yukle()
        // `-skBeat` strike'ın içine atlarsa açık strike yok: sonuç uydurulmaz,
        // teklife dönülür (M0 `jumpToBeat`: "This beat needs live market data").
        if vurus.sira > SKVurus.strikeOffer.sira, vurus.sira <= SKVurus.leaderboard.sira {
            vurus = .strikeOffer
        }
        // Aynı kural arcade için: kilitli/sonuç vuruşuna girişsiz atlanamaz;
        // tur çağrısına dönülür ve (DEBUG) neden yazılır (M0 `jumpToBeat` notu).
        if vurus == .arcadeLocked || vurus == .arcadeResult, arcadeGirisId == nil {
            #if DEBUG
            probeNotu = "-skBeat " + vurus.rawValue + ": this beat needs a live arcade round (server)"
            #endif
            vurus = .arcadeCall
        }
        if introTamam { klavyeGorunur = true }
        SKUyanisGunluk.yaz("[skUyanis] saat başladı vurus=\(vurus.rawValue)")
        vurusaGirildi(vurus)
    }

    // MARK: - Oyuncu olayları

    /// Bir tuşa basıldı (ekran klavyesi ya da donanım klavyesi).
    /// `nokta`: tuşun KÜRESEL merkezi — uyanışın kıvılcım ve közü oradan
    /// doğar (prototip `Landing.tsx` `wake`: `emitAt(el, 'spark', 28, 1.1)` +
    /// `emitAt(el, 'ember', 40, 1.2)`). VoiceOver eyleminde konum yok ⇒ yok.
    func tusaBasildi(_ kod: String, nokta: CGPoint? = nil) {
        // Prototipte ses vuruş denetiminden ÖNCE çalar: her basış tıklar.
        SKSesCalar.ortak.cal(.click)
        SKSesCalar.ortak.cal(.thock, kazanc: 0.7)
        guard introBaslangic != nil else { return }
        guard vurus == .intro || vurus == .prompt else { return }
        koken = kod
        gec(.waking)
        if let nokta {
            let havuz = SKParcacikHavuzu.ortak
            havuz.yay(.spark, nokta: nokta, sayi: Self.uyanisKivilcimi.sayi, guc: Self.uyanisKivilcimi.guc)
            havuz.yay(.ember, nokta: nokta, sayi: Self.uyanisKozu.sayi, guc: Self.uyanisKozu.guc)
        }
    }

    /// Uyanış patlaması (`Landing.tsx` `wake`) — sayı ve güç prototipten.
    static let uyanisKivilcimi = (sayi: 28, guc: 1.1)
    static let uyanisKozu = (sayi: 40, guc: 1.2)

    /// Strike tuşu (LONG/SHORT) — prototipin `pick` + `beginStrike`i. Servis
    /// yoksa tuş kapalı çizilir ve bu fonksiyon hiçbir şey yazmaz.
    func strikeSec(_ taraf: SKStrikeTarafi) {
        guard vurus == .strikeOffer, SKStrikeServisi.ortak.acik == true, strikeGorevi == nil else { return }
        SKSesCalar.ortak.cal(.click)
        SKSesCalar.ortak.cal(.thock, kazanc: 0.8)
        strikeAcilisi = nil
        strikeCanli = nil
        strikeBitis = nil
        strikeSonucu = nil
        strikeNotu = nil
        kombo = 0
        sonFiyat = nil
        sonNabizSaniye = -1
        gec(.strikeLive)
        klavyeNabzi = Date()
        SKSesCalar.ortak.cal(.clang, kazanc: 0.35, perde: 1.5)
        SKSesCalar.ortak.cal(.chime, kazanc: 0.5)
        yay(.spark, sayi: 40, guc: 1.3)
        strikeGorevi = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(SKUyanisZamanlari.donusumMs))
            await self?.strikeKos(taraf)
            self?.strikeGorevi = nil
        }
    }

    /// CLOSE NOW. Fiyat yoksa sunucu kapatmaz (409): strike açık kalır, süre
    /// dolunca sunucu kapatır — bunu kart tek satırla söyler.
    func strikeKapat() {
        guard vurus == .strikeLive, let id = strikeAcilisi?.strikeId, !kapaniyor else { return }
        kapaniyor = true
        SKSesCalar.ortak.cal(.click)
        Task { [weak self] in
            do {
                let s = try await SKStrikeServisi.ortak.kapat(id)
                self?.sonucaGec(s)
            } catch {
                self?.strikeNotu = SKStrikeHatasi.sinifla(error)
            }
            self?.kapaniyor = false
        }
    }

    // MARK: - Cüzdan (connect → identity)

    /// Sheet'teki Apple/Google kapısı. Kimlik penceresi sistemin; sonucu biz yazarız.
    func bagla(_ s: SKCuzdanSaglayici, kimlik: @escaping () async throws -> AuthCredential) {
        guard vurus == .connect, !kimlikBekleniyor else { return }
        kimlikBekleniyor = true
        cuzdanNotu = nil
        Task { [weak self] in
            do {
                _ = try await SKCuzdanBaglayici.bagla(s, kimlik: kimlik)
                guard let self, self.vurus == .connect else { return }
                SKSesCalar.ortak.cal(.chime, kazanc: 0.5)
                self.gec(.identity)
            } catch {
                self?.cuzdanNotu = (error as? SKCuzdanHatasi) ?? SKCuzdanHatasi.sinifla(error)
            }
            self?.kimlikBekleniyor = false
        }
    }

    /// "Not now": erteleme sunucuya en iyi çabayla; akış arcade'e geçer.
    func baglantiyiErtele() {
        guard vurus == .connect, !kimlikBekleniyor else { return }
        SKSesCalar.ortak.cal(.click)
        SKCuzdanServisi.ortak.ertele()
        gec(.arcadeCall)
    }

    // MARK: - Arcade

    func arcadeMiktarSec(_ m: Double) {
        guard vurus == .arcadeCall, arcadeGirisId == nil else { return }
        SKSesCalar.ortak.cal(.click, kazanc: 0.4)
        arcadeMiktar = m
    }

    /// UP/DOWN — prototip `pick`: kilitten önce, bir kez. Girişi sunucu yazar.
    func arcadeSec(_ taraf: SKArcadeTaraf) {
        guard vurus == .arcadeCall, let tur = arcadeTur, arcadeGirisId == nil, tur.live else { return }
        arcadeNotu = nil
        Task { [weak self] in
            guard let self else { return }
            do {
                let g = try await SKArcadeServisi.ortak.gir(tur: tur.id, taraf: taraf, miktar: self.arcadeMiktar)
                guard self.vurus == .arcadeCall else { return }
                self.arcadeGirisId = g.id
                SKSesCalar.ortak.cal(.click)
                SKSesCalar.ortak.cal(.thock, kazanc: 0.7)
                self.klavyeFlasi = SKKlavyeDisFlas(kod: taraf == .up ? "ArrowRight" : "ArrowLeft", an: Date())
                self.arcadeGiris = try? await SKArcadeServisi.ortak.durum(g.id)
            } catch {
                self.arcadeNotu = SKArcadeHatasi.sinifla(error)
            }
        }
    }

    /// Sonuç kartında "Next round": yeni tur, aynı akış.
    func sonrakiTur() {
        guard vurus == .arcadeResult else { return }
        SKSesCalar.ortak.cal(.click)
        arcadeSifirla()
        gec(.arcadeCall)
    }

    private func arcadeSifirla() {
        arcadeGorevi?.cancel()
        arcadeGorevi = nil
        arcadeTur = nil
        arcadeGiris = nil
        arcadeGirisId = nil
        arcadeNotu = nil
        arcadeBilgi = nil
        arcadeFiyatIzi = []
        arcadeKilitAni = nil
        arcadeKapanisAni = nil
        arcadeSonNabiz = -1
    }

    /// arcade-call yoklaması: tur + kendi girişin; kilit anında karar.
    private func arcadeCagriyiKos() async {
        let servis = SKArcadeServisi.ortak
        while !Task.isCancelled, vurus == .arcadeCall {
            if let t = try? await servis.tur() {
                if t.id != arcadeTur?.id {
                    arcadeBilgi = nil
                    if arcadeMiktar == 0 || !t.stakes.contains(arcadeMiktar) { arcadeMiktar = t.defaultStake }
                }
                arcadeTur = t
                if arcadeGirisId == nil, let id = t.myEntryId { arcadeGirisId = id }
                if let a = Self.iso(t.lockAt), let b = Self.iso(t.closeAt), let o = Self.iso(t.openAt) {
                    // Sunucu saati ≠ cihaz saati olabilir: kilit anı "şimdi + (lockAt − openAt) − geçen" yerine
                    // sunucunun ISO anları arasındaki FARK okunur; tur her yoklamada tazelenir.
                    let simdi = Date()
                    let kalanKilit = b.timeIntervalSince(a) > 0 ? a.timeIntervalSince(simdi) : 0
                    arcadeKilitAni = simdi.addingTimeInterval(max(0, kalanKilit))
                    arcadeKapanisAni = arcadeKilitAni?.addingTimeInterval(b.timeIntervalSince(a))
                    _ = o
                }
                if let id = arcadeGirisId, let d = try? await servis.durum(id) {
                    arcadeGiris = d
                    if d.kilitli || d.bitti {
                        // Girişin varken kilit: heartbeat + clang (prototip), locked vuruşu.
                        SKSesCalar.ortak.cal(.heartbeat, kazanc: 0.8)
                        SKSesCalar.ortak.cal(.clang, kazanc: 0.3, perde: 1.6)
                        gec(.arcadeLocked)
                        return
                    }
                } else if let kilit = arcadeKilitAni, Date() >= kilit, arcadeGirisId == nil {
                    // Kilit geçti, sen yoksun: dürüst satır, sunucu yeni turu verir.
                    arcadeBilgi = String(format: SKUyanisMetin.t("uyanis.arcade.sensiz"),
                                         SKArcadeBicim.saat(t.callLeadMs))
                }
            }
            try? await Task.sleep(for: .milliseconds(SKArcadeServisi.yoklamaMs))
        }
    }

    /// arcade-locked yoklaması: kilit fiyatı, canlı fiyat, son 5 sn nabız, uzlaşma.
    private func arcadeKilidiKos() async {
        let servis = SKArcadeServisi.ortak
        while !Task.isCancelled, vurus == .arcadeLocked, let id = arcadeGirisId {
            if let d = try? await servis.durum(id) {
                arcadeGiris = d
                arcadeKapanisAni = Date().addingTimeInterval(Double(d.remainingMs) / 1000)
                if d.live, let p = d.price {
                    arcadeFiyatIzi.append(p)
                    if arcadeFiyatIzi.count > Self.izTavani { arcadeFiyatIzi.removeFirst(arcadeFiyatIzi.count - Self.izTavani) }
                }
                let saniye = Int((Double(d.remainingMs) / 1000).rounded(.up))
                if saniye <= 5, saniye > 0, saniye != arcadeSonNabiz {
                    arcadeSonNabiz = saniye
                    SKSesCalar.ortak.cal(.heartbeat, kazanc: 0.5, perde: 1 + Double(5 - saniye) * 0.05)
                }
                if d.bitti {
                    arcadeSonucaGec(d)
                    return
                }
            }
            try? await Task.sleep(for: .milliseconds(SKArcadeServisi.yoklamaMs))
        }
    }

    /// Prototip `ArcadeResult` efektleri: ikramiye clang+chime+90 tuş+60 kıvılcım · kazanç chime+40 · kayıp hiss.
    private func arcadeSonucaGec(_ d: SKArcadeDurumDTO) {
        guard vurus == .arcadeLocked else { return }
        if bilgiAcik {
            // Sunucu uzlaştı; gösterim ⓘ kapanana dek bekler (strike ile aynı kural).
            SKUyanisGunluk.yaz("[skArcade] sunucu uzlaştı — sonuç ⓘ kapanana dek bekliyor")
            bekleyenGosterim = { $0.arcadeSonucaGec(d) }
            return
        }
        gec(.arcadeResult)
        switch (d.outcome, d.jackpot == true) {
        case ("win", true):
            SKSesCalar.ortak.cal(.clang, kazanc: 0.6)
            SKSesCalar.ortak.cal(.chime)
            yay(.keycap, sayi: 90, guc: 1.4)
            yay(.spark, sayi: 60, guc: 1.6)
        case ("win", false):
            SKSesCalar.ortak.cal(.chime, kazanc: 0.8)
            yay(.spark, sayi: 40, guc: 1.2)
        case ("loss", _):
            SKSesCalar.ortak.cal(.hiss, kazanc: 0.5)
        default:
            break
        }
        if d.outcome == "win" { SKUyanisGoldDeposu.ortak.yukle() }
    }

    /// Prototip `points.slice(-239)` + yeni nokta = 240.
    static let izTavani = 240

    /// Kayıptan sonra "Revenge?" / "Again?" — aynı uçla yeni strike (gold yok,
    /// sunucu yalnız ilk sonucu öder).
    func rovans() {
        guard vurus == .strikeResult || vurus == .leaderboard, strikeSonucu?.won != true else { return }
        SKSesCalar.ortak.cal(.click)
        SKSesCalar.ortak.cal(.thock, kazanc: 0.7)
        strikeSonucu = nil
        strikeNotu = nil
        gec(.strikeOffer)
    }

    // MARK: - Strike koşusu

    private func strikeKos(_ taraf: SKStrikeTarafi) async {
        guard vurus == .strikeLive else { return }
        let servis = SKStrikeServisi.ortak
        let acilis: SKStrikeAcilisiDTO
        do {
            acilis = try await servis.ac(taraf)
        } catch {
            // 571 (X133 deseni): `strikeGorevi` terminale geçişte iptal edilir — akış kapanırken teklif ekranına dönmez,
            // OFFLINE satırı yazmaz.
            if Task.isCancelled { return }
            strikeNotu = SKStrikeHatasi.sinifla(error)   // teklif ekranı bu satırı okur
            teklifeDon()
            return
        }
        guard vurus == .strikeLive else { return }
        strikeAcilisi = acilis
        if let a = Self.iso(acilis.openedAt), let b = Self.iso(acilis.endsAt) {
            strikeBitis = Date().addingTimeInterval(b.timeIntervalSince(a))
        }
        SKUyanisGunluk.yaz("[skStrike] açıldı \(acilis.side) giriş=\(acilis.entryPrice) boyut=\(acilis.size) bitiş=\(acilis.endsAt)")
        while !Task.isCancelled, vurus == .strikeLive {
            var kalanMs: Int?
            do {
                switch try await servis.durum(acilis.strikeId) {
                case .acik(let c): canliIsaret(c); kalanMs = c.remainingMs
                case .bitti(let s): sonucaGec(s); return
                }
            } catch {
                // Ağ koptu: strike sunucuda sürer ve süresinde kapanır. Kart
                // sayı uydurmaz — işaret OFFLINE görünür.
                if let c = strikeCanli {
                    strikeCanli = SKStrikeCanliDTO(strikeId: c.strikeId, side: c.side, endsAt: c.endsAt,
                                                   remainingMs: c.remainingMs, live: false,
                                                   price: nil, pnlNet: nil, pnlPct: nil)
                }
            }
            try? await Task.sleep(for: .milliseconds(SKStrikeYoklama.sonrakiBeklemeMs(kalanMs: kalanMs)))
        }
    }

    private func teklifeDon() {
        guard vurus == .strikeLive else { return }
        SKUyanisGunluk.yaz("[skStrike] teklife dönüş: \(String(describing: strikeNotu))")
        klavyeIsisi = 0
        gec(.strikeOffer)
    }

    /// Prototipin `StrikeLive` fiyat efekti: kombo, tık, dönüm noktası kıvılcımı, buhar, son 5 sn nabzı.
    private func canliIsaret(_ c: SKStrikeCanliDTO) {
        strikeCanli = c
        strikeBitis = Date().addingTimeInterval(Double(c.remainingMs) / 1000)
        let saniye = Int((Double(c.remainingMs) / 1000).rounded(.up))
        if saniye <= 5, saniye > 0, saniye != sonNabizSaniye {
            sonNabizSaniye = saniye
            SKSesCalar.ortak.cal(.heartbeat, kazanc: 0.6, perde: 1 + Double(5 - saniye) * 0.05)
        }
        guard c.live, let fiyat = c.price else { return }
        if let pct = c.pnlPct { klavyeIsisi = max(-1, min(1, pct / Self.isiBoleni)) }
        let onceki = sonFiyat
        sonFiyat = fiyat
        guard let onceki, onceki != fiyat else { return }
        let lehte = c.side == SKStrikeTarafi.long.rawValue ? fiyat > onceki : fiyat < onceki
        kombo = lehte ? kombo + 1 : 0
        if lehte, Self.komboDonumleri.contains(kombo) {
            yay(.spark, sayi: 12 + kombo, guc: 1)
            SKSesCalar.ortak.cal(.tick, kazanc: 0.3, perde: 1 + Double(kombo) / 20)
        }
        let an = Date()
        if an.timeIntervalSince(sonTik) * 1000 > Double(Self.canliTikAraligiMs) {
            sonTik = an
            SKSesCalar.ortak.cal(.tick, kazanc: 0.06, perde: lehte ? 1.15 : 0.85)
        }
        if let pct = c.pnlPct, pct < Self.buharEsigiPct, klavyeCercevesi.width > 0 {
            let r = klavyeCercevesi
            SKParcacikHavuzu.ortak.yay(.steam, nokta: CGPoint(x: r.minX + .random(in: 0...1) * r.width,
                                                             y: r.minY + r.height * 0.35), sayi: 1, guc: 1)
        }
    }

    private func sonucaGec(_ s: SKStrikeSonucuDTO) {
        guard vurus == .strikeLive else { return }
        if bilgiAcik {
            // Sunucu kapattı (saati durmadı); GÖSTERİM — sahne geçişi, ses,
            // parçacık, gold uçuşu — ⓘ kapanana dek bekler, veri hazır tutulur
            // (orkestra denetimi 2026-09-26: sonuç sheet arkasında oynuyordu).
            SKUyanisGunluk.yaz("[skStrike] sunucu kapattı (\(s.status)) — sonuç ⓘ kapanana dek bekliyor")
            bekleyenGosterim = { $0.sonucaGec(s) }
            return
        }
        SKUyanisGunluk.yaz("[skStrike] sonuç gösteriliyor (\(s.status), gold=\(s.gold))")
        strikeSonucu = s
        strikeNotu = nil
        if s.sonuclandi { strikeSayisi += 1 }
        gec(.strikeResult)
        // Prototip: `setTimeout(() => setHeat(0), 1_600)` — ısı sonuçtan sonra iner.
        sonra(ms: Self.isiSonumMs) { $0.klavyeIsisi = 0 }
        // Gold'u sunucu yazdı (aynı işlemde); bakiye yeniden OKUNUR, uçan gold farktan doğar.
        if s.gold > 0 { SKUyanisGoldDeposu.ortak.yukle() }
        if s.won == true {
            SKSesCalar.ortak.cal(.chime, kazanc: 0.8)
            yay(.keycap, sayi: 70, guc: 1.2)
            yay(.spark, sayi: 40, guc: 1.4)
        } else {
            SKSesCalar.ortak.cal(.hiss, kazanc: 0.7)
            yay(.steam, sayi: 26, guc: 1)
        }
    }

    /// Prototip `COMBO_MILESTONES`.
    static let komboDonumleri: Set<Int> = [3, 5, 8, 13, 21]
    /// Isı böleni (`StrikeStage.tsx`: `setHeat(m.pnlPct / 0.8)`): %0,8 PnL = tam ısı.
    static let isiBoleni = 0.8
    /// Sonuçtan sonra ısının inmesi (`StrikeStage.tsx`: `setHeat(0)` 1.600 ms).
    static let isiSonumMs = 1_600
    /// Canlı tık aralığı (`StrikeLive`: `t - lastTick.current > 220`).
    static let canliTikAraligiMs = 220
    /// Zararda buhar eşiği (`m.pnlPct < -0.15`, yüzde).
    static let buharEsigiPct = -0.15

    private func yay(_ tur: SKParcacikTuru, sayi: Int, guc: Double) {
        let r = klavyeCercevesi
        guard r.width > 0 else { return }
        SKParcacikHavuzu.ortak.yay(tur, nokta: CGPoint(x: r.midX, y: r.midY), sayi: sayi, guc: guc)
    }

    private static func iso(_ s: String) -> Date? {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f.date(from: s)
    }

    /// "Open the terminal" — uyanışın tek çıkışı.
    func terminaliAc() {
        // 571b: kapılı tutamaç (`strikeSec`: `strikeGorevi == nil`) iptalle birlikte `nil`e çekilir — görevin kendi
        // temizliğine bırakılmaz.
        strikeGorevi?.cancel()
        strikeGorevi = nil
        arcadeGorevi?.cancel()
        zamanlayicilariDusur()
        bekleyenGosterim = nil
        let varis = SKUyanisKaydi.tamamla(basladigindaYanitliydi: basladigindaYanitliydi)
        SKUyanisGunluk.yaz("[skUyanis] terminal açılıyor → \(varis)")
        bitis(varis)
    }

    // MARK: - Geçiş

    private func gec(_ yeni: SKVurus) {
        // Eski vuruşun zamanlayıcıları düşer: bayat bir iş sonraki vuruşa taşınmaz.
        zamanlayicilariDusur()
        vurus = yeni
        SKUyanisGunluk.yaz("[skUyanis] vurus=\(yeni.rawValue)")
        vurusaGirildi(yeni)
    }

    /// Her vuruşun giriş zamanlayıcısı (prototipte vuruşa bağlı `useEffect`ler).
    private func vurusaGirildi(_ v: SKVurus) {
        SKUyanisHesapKaydi.vurusYaz(v)
        switch v {
        case .intro:
            let kalan = SKUyanisZamanlari.istemMs - gecenMs
            sonra(ms: max(0, SKUyanisZamanlari.satir1BitisMs - gecenMs)) { $0.klavyeGorunur = true }
            sonra(ms: max(0, kalan)) { $0.ilerleEger(.intro, .prompt) }
        case .prompt:
            klavyeGorunur = true
        case .waking:
            klavyeGorunur = true
            uyanmaBaslangic = Date()
            SKSesCalar.ortak.cal(.wake, kazanc: 0.9, perde: 1)
            sonra(ms: SKUyanisZamanlari.uyanmaMs) { $0.ilerleEger(.waking, .awake) }
        case .awake:
            uyanikBaslangic = Date()
            SKSesCalar.ortak.cal(.heartbeat, kazanc: 0.8, perde: 1)
            aiCumleAnahtari = SKBeslemeDurumu.simdiki().aiCumleAnahtari
            let harf = SKUyanisMetin.t(aiCumleAnahtari).count
            // AI satırı konuşurken her üçüncü harfte hafif tık
            // (`Landing.tsx`: `if (count % 3 === 0) play('click', { gain: 0.12 })`).
            for n in stride(from: Self.aiTikAdimi, through: harf, by: Self.aiTikAdimi) {
                sonra(ms: SKUyanisZamanlari.aiGecikmesiMs + n * Self.aiHarfMs) { a in
                    guard a.vurus == .awake else { return }
                    SKSesCalar.ortak.cal(.click, kazanc: 0.12)
                }
            }
            sonra(ms: Self.teklifeKalanMs(harf: harf)) {
                $0.ilerleEger(.awake, .strikeOffer)
            }
        case .strikeResult:
            // Prototip: sonuçtan `RESULT_TO_BOARD_MS` sonra leaderboard vuruşu her
            // zaman; PANEL yalnız alan varsa çizilir (`show = field != null`).
            // Alan yoksa (VOID) vuruş yine akar — connect'e yol kapanmasın.
            sonra(ms: SKUyanisZamanlari.sonuctanTabloyaMs) { $0.ilerleEger(.strikeResult, .leaderboard) }
        case .leaderboard:
            if strikeSonucu?.field != nil { SKSesCalar.ortak.cal(.whoosh, kazanc: 0.6) }
            // Prototip: `wallet ? 'arcade-call' : 'connect'` — bağlıysa cüzdan sorulmaz.
            sonra(ms: SKUyanisZamanlari.tablodanBaglantiyaMs) { a in
                let d = SKCuzdanServisi.ortak.durum
                // #378: sunucunun soru hakkı (`connectPrompt.canAsk`) da bakılır.
                let sor = SKUyanisBaglantiKarari.sor(bagli: d?.connected == true, canAsk: d?.connectPrompt?.canAsk)
                a.ilerleEger(.leaderboard, sor ? .connect : .arcadeCall)
            }
        case .connect:
            // Tekrar izleyen bağlı oyuncu (`ConnectOffer` useEffect): doğrudan arcade.
            let d = SKCuzdanServisi.ortak.durum
            if !SKUyanisBaglantiKarari.sor(bagli: d?.connected == true, canAsk: d?.connectPrompt?.canAsk) { gec(.arcadeCall) }
        case .identity:
            kimlikBaslangic = Date()
            sonra(ms: SKUyanisZamanlari.kimlikMs) { $0.ilerleEger(.identity, .arcadeCall) }
        case .arcadeCall:
            arcadeGorevi?.cancel()
            // Servis kapalıysa (uç yok) yoklama yok: sahne dürüst kapalı kartı çizer.
            arcadeGorevi = Task { [weak self] in
                while SKArcadeServisi.ortak.acik == nil, !Task.isCancelled {
                    try? await Task.sleep(for: .milliseconds(SKArcadeServisi.yoklamaMs))
                }
                guard SKArcadeServisi.ortak.acik == true else { return }
                await self?.arcadeCagriyiKos()
            }
        case .arcadeLocked:
            arcadeGorevi?.cancel()
            arcadeGorevi = Task { [weak self] in await self?.arcadeKilidiKos() }
        default:
            break
        }
    }

    /// Prototipin `advanceIf`i: yalnız hâlâ `from`daysan `to`ya geç.
    private func ilerleEger(_ from: SKVurus, _ to: SKVurus) {
        guard vurus == from else { return }
        gec(to)
    }

    /// awake → strike-offer süresi: AI susar, sonra teklif gelir.
    static func teklifeKalanMs(harf: Int) -> Int {
        SKUyanisZamanlari.aiGecikmesiMs + harf * aiHarfMs + SKUyanisZamanlari.teklifAiSonrasiMs
    }

    /// intro saatinden bu yana geçen süre (ms); saat başlamadıysa 0.
    var gecenMs: Int {
        guard let b = introBaslangic else { return 0 }
        return Int(Date().timeIntervalSince(b) * 1000)
    }

    /// Bu vuruşta `ms` sonra `is` (`SKUyanisZamanlayici`; `self` zayıf — nesne
    /// giderse iş sessizce düşer).
    private func sonra(ms: Int, _ is: @escaping @MainActor (SKUyanisAkisi) -> Void) {
        zamanlayici.sonra(ms: ms) { [weak self] in
            guard let self else { return }
            `is`(self)
        }
    }

    /// Vuruş değişti ya da uyanış bitti: bekleyen işler ve saat düşer.
    private func zamanlayicilariDusur() {
        zamanlayici.dusur()
    }
}

// MARK: - Günlük (yalnız DEBUG; konsol zaman damgaları orkestra kanıtı için)

enum SKUyanisGunluk {
    #if DEBUG
    private static let bicim: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss.SSS"
        return f
    }()
    #endif

    @inline(__always)
    static func yaz(_ satir: @autoclosure () -> String) {
        #if DEBUG
        print("[\(bicim.string(from: Date()))] " + satir())
        #endif
    }
}

// MARK: - Bağlantı sorusu kararı (#378)

/// Uyanışta bağlantı (connect) sahnesi açılır mı — saf. Sunucu sayar
/// (`connectPrompt {canAsk, asksLeft}`, bağlı hesapta hak 0), ne zaman sorulacağı
/// istemcinin: bağlıysa sorulmaz; sunucu «hak bitti» dediyse (`canAsk == false`)
/// sorulmaz; alan yoksa (eski Server, add-only) bugünkü davranış korunur — sorulur.
/// #95 h16 madde 5 — «trial bitişinde canAsk ise bir kez daha sor» (Server `DURUM.md:4694`) bugün kimseye
/// sorulamaz: KARAR 36'ya göre trial yalnız bağlı (Apple/Google kanıtlı) hesapta başlar ve bağlı hesapta `canAsk`
/// her zaman false. Bu yüzden ikinci soru noktası yazılmadı (eksiltme değil: kapsam ölçülüp kapandı).
enum SKUyanisBaglantiKarari {
    static func sor(bagli: Bool, canAsk: Bool?) -> Bool { !bagli && canAsk != false }
}
