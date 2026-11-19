//
//  KunyeUcBlok.swift
//  CryptoHighway
//
//  KÜNYE — ÜÇ BLOK (2026-09-10 · kunye-uc-blok · item-ailesi)
//
//  ═══ TEZ ═════════════════════════════════════════════════════════════════
//  Referansta bir eşyanın künyesi bir REKLAM değil bir SÖZLEŞMEDİR: ne
//  yaptığı, kilitli olanın şartı ve karşılığı aynı kartta, sayıyla yazılıdır.
//  Vaat edilen her satırın arkasında işleyen bir dal vardır; kilitli satır
//  silinmez, şartıyla gösterilir. Oyuncu harcamadan önce hesap yapar; karar
//  kumar olmaktan çıkar.
//
//  MANTRA (doktrin damgası, EN kanonik — ekrana basılmaz, sicilin dilidir):
//      A CARD IS A CONTRACT. EVERY LINE HAS A WORKING BRANCH BEHIND IT.
//
//  ═══ ÜÇ BLOK ═════════════════════════════════════════════════════════════
//  ① IN PLAY   — NE YAPAR. Metin elle yazılmaz, SUNUCU DALINDAN türer:
//                sekiz kod (`KunyeEtkiDali`) = sunucunun `ITEM_BLUEPRINTS`
//                anahtarları; her birinin CANLI bir uygulama satırı var
//                (kayıt: ContentPacks/kunye/kunye-icerik.json → kaynak.rol,
//                nöbet yorumsuz gövdede arar). Dalı olmayan 15 eşya stat
//                cümlesi BASMAZ — dürüst sessizlik: "CARRIES NO STAT".
//  ② THE LADDER — dört basamak SIRAYLA, kilitli olan da şartıyla; sıradaki
//                basamağın bedeli/tabanı/kurbanı/kapısı Quantum Reforge
//                ÖNİZLEMESİNDEN OKUNUR (GET /refinement/preview/:userItemId).
//                Sayı OKUNUR, üretilmez: istek düşerse tahmin YOK.
//  ③ IN HAND   — kaç kopya serbest, feda edilirse ne olur, hangi sette yeri var.
//
//  ═══ 🔴 KİMİN SAYISI — ÖLÇÜLDÜ ══════════════════════════════════════════
//  İstemcideki `ItemBlueprint.motoraBagli` "iOS motoru bu statı OKUYOR mu"yu
//  ölçer ve beşin üçünü bağlı sayar. Skoru iOS değil SUNUCU hesaplar
//  (lfa.socket → LFAService → lfa.redis); `applyItemEffect` sekiz kodun
//  sekizine de dal açıyor — ATACK (`appliedCombo += effects.comboDamageBonus`)
//  ve ULTIMATE (`effects.p1xBonusPercent > 0`) dahil. Künye oyuncuya
//  OYUNDA ne olduğunu söyler; bu yüzden sunucu dalını yankılar, istemci
//  aynasını değil. `kazanc_beyani_guard` Y3 istemci aynasını çiviler; bu
//  dosya o aynaya DOKUNMAZ (formül kaynağı beş taslakta `computeStat`).
//
//  ⚠ OMEGATSU_MASTER — motor ham seviyeyi uygular:
//    `lfa.service.ts: effects.mugetsuMultiplier = Math.max(…, level)` →
//    `lfa.redis.ts: BigInt(Math.max(1, omegatsuItemMul))` = ×max(1, level).
//    Eski taslak (1 + level) motordan +1 yüksekti ve künye kendi özel
//    dalıyla düzeltiyordu. Blok 315 (KARAR 109): taslak Server `minStats`
//    aynasıyla motora indi (taban 0 + minStat 1); künye artık beş taslak
//    gibi `computeStat` okur — tek kaynak (`omegatsu_gosterim_guard` O4).
//
//  ═══ KAZANILAN ≠ SATIN ALINAN ════════════════════════════════════════════
//  Üç blok NÖTRDÜR: `brandGold` bu dosyada SIFIR kez geçer. Kanıt altını
//  bandın KÖKEN hücresinde (`KokenHucresi`) yaşar ve o hücre yalnız
//  kazanılmış satırda doğar. Künye bir vitrin değil bir SİCİLDİR: içinde
//  `Button` yok, P1X harcatan hiçbir kapı yok (nöbet Y7).
//
//  ═══ HAREKET — ÖLÇÜM BORCU ══════════════════════════════════════════════
//  Bu dosyada animasyon YOKTUR ve bu bir karardır: taban FPS/hitch ölçümü
//  olmadan kare bütçesi verilemez, ölçülmemiş maliyet eklenmez. Bloklar
//  sahnenin kendi tek-atış bant girişiyle (`ItemStageView.bandIn`) gelir.
//  Reduce Motion hâli = sevk edilen hâl. Tasarlanan tek efekt (basamak
//  işaretinin `RDLMotion.reveal` ile bir kez oturması) PARK-OLCUM; ölçüm
//  indiğinde yalnız o eklenir ve nöbet Y9 bu borcu koruyor.
//
//  ═══ KANALSIZ İÇERİK YOK ═════════════════════════════════════════════════
//  Künye bir sicildir ama sicil de kanal söyler: blok ③'ün son satırı
//  (`kunye.hand.more`) daha fazla kopyanın NEREDEN geldiğini yazar ve
//  yalnız CANLI kanalları anar — `KokenKanali.ad` sözlüğüyle aynı adlar
//  (LFA DROP · LEADERBOARD), ikinci bir sözlük kurulmaz. Erken-kullanıcı
//  kapısı bu satıra YAZILMAZ: o kapı oyuncunun arkasında kalmıştır, tekrar
//  girilebilirmiş gibi konuşmak ölü vaat olurdu. Tier söylenmez (havuz
//  önce tier'i, sonra eşyayı çeker — `LockedRelicTile` sınırı).
//
//  ═══ DİNAMİK TİP ═════════════════════════════════════════════════════════
//  Bu dosyada sabit punto YOKTUR: her metin semantik stil taşır
//  (`.caption` / `.caption2`, monospaced) ve oyuncunun "Daha Büyük Metin"
//  ayarıyla ölçeklenir. Deponun 2.484'lük sabit-punto borcuna (dinamik_tip
//  mandalı) bu yüzey tek site eklemez; nöbet Y12 bunu sayar.
//
import SwiftUI
import Combine

// MARK: - Sunucu çapaları (ölçüm — tercih değil)

/// 🔴 SUNUCU-CAPA — bu sayılar sunucunun `export`larının AYNASIDIR; nöbet
/// `kunye_uc_blok_guard.py` Y3 her birini sunucu dosyasında sayıyla eşitler.
/// Değiştirmek isteyen önce sunucuyu değiştirmek zorundadır (ve LFA/Reforge
/// mekaniği DONUKTUR).
enum KunyeSunucuCapasi {
    /// SUNUCU-CAPA: refinement.service.ts `EQUAL_LEVEL_BONUS = 50`
    static let esitSeviyeBonusu = 50
    /// SUNUCU-CAPA: refinement.service.ts `BOOST_CHANCE_PER_SCROLL = 5`
    static let scrollBasinaSans = 5
    /// SUNUCU-CAPA: refinement.service.ts `MAX_BOOST_SCROLLS = 5`
    static let azamiScroll = 5
    /// SUNUCU-CAPA: deployment.service.ts `MAX_KEYBOARD_LEVEL = 11010`
    static let azamiKlavyeSeviyesi = 11010
    /// SUNUCU-CAPA: lfa.redis.ts `phaseBaseMul = 10n + …`
    static let fazTabani = 10
    /// SUNUCU-CAPA: lfa-leaderboard-reward.worker.ts `REWARD_TABLE` — rütbe
    /// dilimi → basamak (1 → Primal · 2-3 → Ancient · 4-10 → Paragon).
    /// Reforge yolu OLMAYAN eşyanın kilitli basamağı ŞARTINI buradan yazar:
    /// "AFTER +9" o eşya için oynanarak karşılanamaz bir şart olurdu (yalnız
    /// sekiz taslak dövülür); tahtanın dilimi ise deterministiktir ve o
    /// basamağa BİR parça indirir — hangi ad geleceği seçilmez, o yüzden
    /// cümle "a piece" der, "it" demez.
    static let rutbePrimal: (Int, Int) = (1, 1)
    static let rutbeAncient: (Int, Int) = (2, 3)
    static let rutbeParagon: (Int, Int) = (4, 10)
}

// MARK: - Blok ① · NE YAPAR — sunucu dalı kayıt defteri

/// Sunucuda CANLI etki dalı taşıyan sekiz kod. Küme sunucunun
/// `ITEM_BLUEPRINTS` anahtarlarıyla BİREBİR aynıdır (nöbet Y1 eşitler);
/// dokuzuncu bir kod ancak sunucuda dokuzuncu bir dal doğduğunda eklenir.
/// Her kodun sunucu dosyası + ROL deseni `kunye-icerik.json`da yazılıdır.
enum KunyeEtkiDali: String, CaseIterable {
    case atackMaster    = "ATACK_MASTER"
    case apsMaster      = "APS_MASTER"
    case omegatsuMaster = "OMEGATSU_MASTER"
    case fireMaster     = "FIRE_MASTER"
    case prismRefractor = "PRISM_REFRACTOR"
    case ultimateMaster = "ULTIMATE_MASTER"
    case keyboard       = "KEYBOARD"
    case refineMaster   = "REFINE_MASTER"

    static func coz(_ itemCode: String) -> KunyeEtkiDali? {
        KunyeEtkiDali(rawValue: itemCode)
    }

    /// Motorun UYGULADIĞI sayı. Beş taslakta `ItemBlueprint.computeStat`
    /// (tek formül kaynağı — `kazanc_beyani_guard` Y1 çivili; OMEGATSU
    /// taslağı Blok 315'ten beri motorun `max(1, level)`ı); kalan üçü
    /// sunucunun birebir kimlik formülü. Taslağı olmayan yerde `nil`:
    /// sessiz bir sıfır, olmayan bir gücü basmak olurdu.
    func sayi(level: Int) -> Int? {
        let lvl = max(0, level)
        switch self {
        case .atackMaster, .apsMaster, .omegatsuMaster, .fireMaster, .ultimateMaster:
            guard let taslak = ItemBlueprint.from(itemCode: rawValue) else { return nil }
            return Int(taslak.computeStat(level: lvl))
        case .prismRefractor:
            return lvl
        case .keyboard:
            return min(lvl, KunyeSunucuCapasi.azamiKlavyeSeviyesi) + 1
        case .refineMaster:
            return lvl
        }
    }

    /// NÖTR ELEMAN — bu seviyede motor HİÇBİR ŞEY eklemiyor (toplamsal 0,
    /// çarpımsal 1). Sıfırı bir stat gibi basmak ("cap at 0") olan bir
    /// yokluğu yanlış dilde söyler; ZeroLaw grameri dürüst eksikliktir. 0. gün
    /// kartlarının ilki (FIRE_MASTER +0) tam bu hâldir — pencere bir kez açılır.
    /// KEYBOARD ×1 · ULTIMATE %20 · REFINE +0 kapısı gerçek özelliklerdir, nötr değil.
    func notr(level: Int) -> Bool {
        guard let n = sayi(level: level) else { return false }
        switch self {
        case .atackMaster, .apsMaster, .fireMaster, .prismRefractor: return n == 0
        case .omegatsuMaster: return n == 1
        case .keyboard, .ultimateMaster, .refineMaster: return false
        }
    }

    /// KISA İŞARET — cümlenin bir yuvaya sığan hâli.
    ///
    /// 🔴 NEDEN DOĞDU (2026-09-14 · `karne/probe/equip-alt.png`):
    /// Ekipman slotu gücü `ItemBlueprint.statMetni`den okuyordu. O tablo
    /// **BEŞ** kod tanıyor; bu tablo (`KunyeEtkiDali`) sunucu aynası ve
    /// **SEKİZ** kod taşıyor. Sonuç: aynı eşya iki ekranda İKİ FARKLI
    /// cevap veriyordu —
    ///   · eşya sayfası  : "Omegatsu phase multiplier 10 + 15 = ×25."
    ///   · ekipman slotu : (sessiz)
    /// `PRISM_REFRACTOR` · `KEYBOARD` · `REFINE_MASTER` slotta HİÇ
    /// konuşmuyordu, üstelik `ULTIMATE_MASTER` eski tabloda "motora bağlı
    /// değil" diye işaretli olduğu için o da susuyordu.
    ///
    /// ⚠ Sessizliğin İKİ sebebi vardı ve ekranda AYNI görünüyorlardı:
    ///   ① "bu parçanın gücü yok"     (dürüst)
    ///   ② "bu parçayı tanımıyorum"   (kör)
    /// Oyuncu ikisini ayırt edemez.
    ///
    /// ⇒ TEK KAYNAK, İKİ SUNUM: sayı buradan (`sayi`), uzun cümle
    ///   `cumle`den, yuvaya sığan kısa işaret BURADAN. Yeni bir sayı
    ///   TÜRETİLMEZ — LFA mekaniği DONUK, bu yalnız bir okuma.
    ///
    /// ⚠ Nötr seviyede `nil`: ZeroLaw — sıfırı bir stat gibi basmak, olan
    ///   bir yokluğu yanlış dilde söylemektir. Slot susar, uzun cümle
    ///   eşya sayfasında "NOTHING YET AT THIS LEVEL" der.
    func kisaIsaret(level: Int) -> String? {
        guard let n = sayi(level: level), !notr(level: level) else { return nil }
        switch self {
        case .atackMaster:
            return "+" + KunyeSayi.tam(n)                       // +N combo
        case .apsMaster:
            return KunyeSayi.tam(n) + " APS"                    // N APS a second
        case .omegatsuMaster:
            return KunyeSayi.kat(n)                               // Nx (KARAR 62 c)
        case .fireMaster:
            return KunyeSayi.tam(n)                             // cap at N
        case .prismRefractor:
            return KunyeSayi.kat(KunyeSunucuCapasi.fazTabani + n)
        case .ultimateMaster:
            return KunyeSayi.yuzde(n)                             // EN +N% · TR +%N
        case .keyboard:
            return KunyeSayi.kat(n)                               // Nx kaldıraç (KARAR 62 b)
        case .refineMaster:
            return KunyeMerdiven.etiket(level)                    // basamak adı
        }
    }

    /// Cümle — anahtar `kunye.effect.<KOD>`, sayı motorun sayısı; nötr
    /// seviyede tek dürüst cümle (`kunye.effect.zero`), sayı basılmaz.
    func cumle(level: Int) -> String? {
        guard let n = sayi(level: level) else { return nil }
        if notr(level: level) { return KunyeMetin.t("kunye.effect.zero") }
        let anahtar = "kunye.effect." + rawValue
        switch self {
        case .prismRefractor:
            return KunyeMetin.tf(anahtar, KunyeSayi.tam(n), KunyeSayi.kat(KunyeSunucuCapasi.fazTabani + n))
        case .refineMaster:
            return KunyeMetin.tf(anahtar, KunyeMerdiven.etiket(level))
        case .omegatsuMaster, .keyboard:
            return KunyeMetin.tf(anahtar, KunyeSayi.kat(n))       // `Nx` (KARAR 62 b, c)
        default:
            return KunyeMetin.tf(anahtar, KunyeSayi.tam(n))
        }
    }
}

// MARK: - Künye sayısı — dilli, tek biçimleyici

/// Künyenin bastığı her sayı uygulamanın SEÇİLİ diliyle (KARAR 52 b/i) ve
/// tek biçimleyiciden (`SKSayi`) — K6 · I-K6-7. Çarpan ve adet sonda küçük
/// ASCII `x` alır, `×` ve önde x yok (KARAR 62 b, c): EN `25x` · `1,250x`
/// · TR `25x` · `1.250x`. Yüzde CLDR: EN `+20%` · TR `+%20`.
enum KunyeSayi {
    static func tam(_ n: Int) -> String { SKSayi.sayi(Double(n), hane: 0, dil: AppLocale.paraDili) }
    static func kat(_ n: Int) -> String { SKSayi.carpan(Double(n), dil: AppLocale.paraDili, hane: 0...0) }
    static func yuzde(_ n: Int) -> String { SKSayi.yuzde(Double(n), dil: AppLocale.paraDili, hane: 0) }
}

// MARK: - Blok ② · MERDİVEN — basamaklar tek kaynaktan

enum KunyeMerdiven {
    /// Dört basamak — SIRAYLA. Kilitli olan da listede durur (silinmez,
    /// şartıyla gösterilir); nöbet Y4 dördünü de sayar.
    static let basamaklar: [ItemTier] = [.standard, .paragon, .ancient, .primalAncient]

    /// Basamağın İLK iç seviyesi — `TierConstants`ten, literal YOK.
    static func taban(_ tier: ItemTier) -> Int {
        switch tier {
        case .standard:      return 0
        case .paragon:       return TierConstants.standardMax
        case .ancient:       return TierConstants.paragonMax
        case .primalAncient: return TierConstants.ancientMax
        }
    }

    /// Basamağın ADI — tier adı `TierDisplayInfo.prefix`ten; STANDARD sahnenin
    /// kendi literaliyle aynı (`ItemStageView.tierBanner`).
    static func ad(_ tier: ItemTier) -> String {
        let prefix = TierDisplayInfo.from(internalLevel: taban(tier)).prefix
        // i18n:[K] — TIER ADI (F3.1); sahne de aynı literali basar.
        return prefix.isEmpty ? "STANDARD" : prefix.buyukHarf(.kod)
    }

    /// Basamağın aralığı: "+0 → +9" · "+0 → +999" · "+0 → +9999" · "MAX".
    static func aralik(_ tier: ItemTier) -> String {
        switch tier {
        case .standard:
            return KunyeMetin.tf("kunye.ladder.range", KunyeSayi.tam(TierConstants.standardMax - 1))
        case .paragon:
            return KunyeMetin.tf("kunye.ladder.range", KunyeSayi.tam(TierConstants.paragonMax - TierConstants.standardMax - 1))
        case .ancient:
            return KunyeMetin.tf("kunye.ladder.range", KunyeSayi.tam(TierConstants.ancientMax - TierConstants.paragonMax - 1))
        case .primalAncient:
            return KunyeMetin.t("kunye.ladder.range.max")
        }
    }

    /// Bir iç seviyenin OYUNCU etiketi: "+3" · "PARAGON +0" · "ANCIENT +12" ·
    /// "PRIMAL ANCIENT · MAX". Şart/kurban cümlelerinde sunucunun ve tier
    /// rehberinin grameri ("Paragon +0") aynen korunur.
    static func etiket(_ level: Int) -> String {
        let info = TierDisplayInfo.from(internalLevel: level)
        if info.isPrimalAncient { return info.stageTag }
        let dl = info.displayLevel ?? 0
        if info.prefix.isEmpty { return "+\(dl)" }
        return info.prefix.buyukHarf(.kod) + " +\(dl)"
    }

    /// Kilitli basamağın ŞARTI. Şart bir teselli değil bir ölçüdür ve
    /// OYNANARAK karşılanabilir olmak zorundadır:
    ///   · Reforge yolu VARSA (sekiz taslak): bir önceki basamağın tepesi —
    ///     "AFTER PARAGON +999".
    ///   · Yolu YOKSA: bu ad dövülmez; basamağa ancak tahtanın dilimi bir parça
    ///     indirir — "RANK 4–10 LANDS A PIECE" (dilim sunucu-çapa, ad seçilmez).
    static func sart(_ tier: ItemTier, reforgeYolu: Bool) -> String? {
        guard let i = basamaklar.firstIndex(of: tier), i > 0 else { return nil }
        if reforgeYolu {
            return KunyeMetin.tf("kunye.ladder.state.after", etiket(taban(tier) - 1))
        }
        let dilim: (Int, Int)
        switch tier {
        case .paragon:       dilim = KunyeSunucuCapasi.rutbeParagon
        case .ancient:       dilim = KunyeSunucuCapasi.rutbeAncient
        case .primalAncient: dilim = KunyeSunucuCapasi.rutbePrimal
        case .standard:      return nil
        }
        if dilim.0 == dilim.1 {
            return KunyeMetin.tf("kunye.ladder.state.rank.one", KunyeSayi.tam(dilim.0))
        }
        return KunyeMetin.tf("kunye.ladder.state.rank.band", KunyeSayi.tam(dilim.0), KunyeSayi.tam(dilim.1))
    }
}

/// Quantum Reforge önizlemesinin OKUYUCUSU. Sayı buradan gelir ya da gelmez;
/// gelmediğinde ekran susar, formül uydurmaz.
@MainActor
final class KunyeMerdivenOkuyucu: ObservableObject {
    enum Durum {
        /// Sunucu taslağı yok → Reforge bu adı almaz (istek atılmaz; küme
        /// `ITEM_BLUEPRINTS` ile çivili, cevap deterministik).
        case yolYok
        /// Primal Ancient → MAX (sunucu `ALREADY_MAX_LEVEL` der; sormaya gerek yok).
        case zirve
        case okunuyor
        case geldi(RefinementPreviewResponse)
        /// İstek düştü — tahmin YOK.
        case sessiz
    }

    @Published private(set) var durum: Durum
    private let userItemId: String
    private var bag = Set<AnyCancellable>()
    private var basladi = false

    init(item: UserItem) {
        userItemId = item.id
        if KunyeEtkiDali.coz(item.itemCode) == nil {
            durum = .yolYok
        } else if item.level >= TierConstants.ancientMax {
            durum = .zirve
        } else {
            durum = .okunuyor
        }
    }

    func baslat() {
        guard !basladi else { return }
        basladi = true
        guard case .okunuyor = durum else { return }
        let id = userItemId
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<RefinementPreviewResponse, Error> in
                RefinementService.shared.getPreview(userItemId: id, bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] tamamlanma in
                if case .failure = tamamlanma { self?.durum = .sessiz }
            } receiveValue: { [weak self] onizleme in
                self?.durum = .geldi(onizleme)
            }
            .store(in: &bag)
    }
}

// MARK: - Satır

struct KunyeSatir {
    enum Ton {
        /// Sayı taşıyan satır — bandın değer dili.
        case deger
        /// Dürüst sessizlik — GILDED "NOT YET" hücresiyle aynı beyaz %35.
        case sessiz
    }
    let metin: String
    let ton: Ton

    init(_ metin: String, ton: Ton) {
        self.metin = metin
        self.ton = ton
    }
}

// MARK: - Görünüm

struct KunyeUcBlok: View {
    let item: UserItem
    @EnvironmentObject private var userVM: UserViewModel
    @StateObject private var okuyucu: KunyeMerdivenOkuyucu

    init(item: UserItem) {
        self.item = item
        _okuyucu = StateObject(wrappedValue: KunyeMerdivenOkuyucu(item: item))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            oyundaBlogu
            merdivenBlogu
            eldeBlogu
        }
        .onAppear { okuyucu.baslat() }
    }

    // MARK: ① IN PLAY

    private var oyundaBlogu: some View {
        let satir: KunyeSatir = {
            if item.consumable {
                // KARAR 133 (d): Copy Scroll malzemedir → «tüketilir / used up»; Gold ve
                // Boost Scroll bedeldir → «harcanır / spent» (emsal ItemStageView `item.band.consumed.material`).
                return KunyeSatir(KunyeMetin.t(KunyeCopyScroll.anahtar("kunye.effect.consumable", item.itemCode)), ton: .sessiz)
            }
            if let dal = KunyeEtkiDali.coz(item.itemCode), let cumle = dal.cumle(level: item.level) {
                return KunyeSatir(cumle, ton: dal.notr(level: item.level) ? .sessiz : .deger)
            }
            return KunyeSatir(KunyeMetin.t("kunye.effect.none"), ton: .sessiz)
        }()
        return kabuk(baslik: KunyeMetin.t("kunye.block.play"), satirlar: [satir])
    }

    // MARK: ② THE LADDER

    private var merdivenBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            baslikMetni(KunyeMetin.t("kunye.block.ladder"))
            if item.consumable {
                // Consumable'ın merdiveni YOKTUR: Basic kademe eşya merdiveninde
                // yaşamaz (`TierDisplayInfo.from(dropTier: "Basic")` nil döner).
                // Dört basamak çizmek olmayan bir yolu var gibi gösterirdi.
                satirMetni(KunyeSatir(KunyeMetin.t(KunyeCopyScroll.anahtar("kunye.ladder.consumable", item.itemCode)), ton: .sessiz))
            } else {
                ForEach(KunyeMerdiven.basamaklar, id: \.rawValue) { basamak in
                    basamakSatiri(basamak)
                }
                ForEach(Array(merdivenSatirlari.enumerated()), id: \.offset) { _, satir in
                    satirMetni(satir)
                }
            }
        }
        .kunyeKabugu()
        .accessibilityElement(children: .combine)
    }

    private func basamakSatiri(_ basamak: ItemTier) -> some View {
        let mevcut = item.tierInfo.tier
        let sira = KunyeMerdiven.basamaklar.firstIndex(of: basamak) ?? 0
        let mevcutSira = KunyeMerdiven.basamaklar.firstIndex(of: mevcut) ?? 0
        let renk: Color
        let durum: String
        if sira == mevcutSira {
            renk = mevcut.nameColor
            durum = KunyeMetin.t("kunye.ladder.state.here")
        } else if sira < mevcutSira {
            renk = Color.rdlMetin.opacity(0.5)
            durum = KunyeMetin.t("kunye.ladder.state.climbed")
        } else {
            // Kilitli basamak NÖTR — satın alınabilir olanla aynı sessiz dil
            // (`IdentityLadder.rozetRengi` kilitli dalıyla aynı token).
            renk = Color.rdlSolukIkincil.opacity(0.35)
            durum = KunyeMerdiven.sart(basamak, reforgeYolu: KunyeEtkiDali.coz(item.itemCode) != nil) ?? ""
        }
        return HStack(spacing: normalizeWidth(6)) {
            Text(KunyeMerdiven.ad(basamak))
                .font(.system(.caption2, design: .monospaced, weight: .black))
                .tracking(1)
                .frame(width: normalizeWidth(104), alignment: .leading)
            Text(KunyeMerdiven.aralik(basamak))
                .font(.system(.caption2, design: .monospaced, weight: .bold))
            Spacer(minLength: 0)
            Text(durum)
                .font(.system(.caption2, design: .monospaced, weight: .bold))
                .tracking(1)
        }
        .foregroundStyle(renk)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }

    private var merdivenSatirlari: [KunyeSatir] {
        switch okuyucu.durum {
        case .yolYok:
            return [KunyeSatir(KunyeMetin.t("kunye.ladder.noPath"), ton: .sessiz)]
        case .zirve:
            return [KunyeSatir(KunyeMetin.t("kunye.ladder.max"), ton: .deger)]
        case .okunuyor:
            return [KunyeSatir(KunyeMetin.t("kunye.ladder.reading"), ton: .sessiz)]
        case .sessiz:
            return [KunyeSatir(KunyeMetin.t("kunye.ladder.silent"), ton: .sessiz)]
        case .geldi(let onizleme):
            return onizlemeSatirlari(onizleme)
        }
    }

    /// Sıradaki basamağın SÖZLEŞMESİ — her sayı önizlemeden okunur.
    private func onizlemeSatirlari(_ p: RefinementPreviewResponse) -> [KunyeSatir] {
        var satirlar: [KunyeSatir] = []
        satirlar.append(KunyeSatir(
            KunyeMetin.tf("kunye.ladder.next", KunyeMerdiven.etiket(p.nextLevel)),
            ton: .deger
        ))
        // FACT-4 dili: bedel asla kısaltılmaz, tam ve gruplu.
        satirlar.append(KunyeSatir(
            KunyeMetin.tf("kunye.ladder.cost",
                          P1XSymbol.dolar(p.p1xCost, dil: AppLocale.paraDili),  // dalga-8: P1X → sanal $
                          KunyeSayi.tam(p.goldCost),
                          yuzde(p.baseChance)),
            ton: .deger
        ))
        let mevcutEtiket = KunyeMerdiven.etiket(p.currentLevel)
        if p.currentItemTier == .standard {
            let anahtar = p.copyScrollAllowed ? "kunye.ladder.copy.scroll" : "kunye.ladder.copy.crossing"
            satirlar.append(KunyeSatir(KunyeMetin.tf(anahtar, mevcutEtiket), ton: .deger))
        } else {
            satirlar.append(KunyeSatir(
                KunyeMetin.tf("kunye.ladder.copy.tier",
                              KunyeMerdiven.etiket(p.minSacrificeLevel),
                              mevcutEtiket,
                              KunyeSayi.tam(KunyeSunucuCapasi.esitSeviyeBonusu)),
                ton: .deger
            ))
            satirlar.append(KunyeSatir(
                KunyeMetin.tf("kunye.ladder.hundred",
                              KunyeSayi.tam(KunyeSunucuCapasi.esitSeviyeBonusu),
                              KunyeSayi.tam(KunyeSunucuCapasi.scrollBasinaSans * KunyeSunucuCapasi.azamiScroll)),
                ton: .deger
            ))
        }
        // RefineMaster kendi kapısından muaf — kapı satırı ona yazılmaz.
        if item.itemCode != KunyeEtkiDali.refineMaster.rawValue {
            satirlar.append(KunyeSatir(
                KunyeMetin.tf("kunye.ladder.gate", KunyeMerdiven.etiket(p.refineFireRequired)),
                ton: .deger
            ))
        }
        return satirlar
    }

    /// Taban şansı: tam sayıysa tam, değilse tek hane — 98,9 yuvarlanıp 99
    /// olmaz (aşağı yuvarlama dili; sayı okunduğu gibi basılır).
    private func yuzde(_ v: Double) -> String {
        SKSayi.sayi(v, hane: v == v.rounded() ? 0 : 1, dil: AppLocale.paraDili)
    }

    // MARK: ③ IN HAND

    private var eldeBlogu: some View {
        var satirlar: [KunyeSatir] = []

        // Kopyalar — ZERO LAW: tükenmiş satır "×0" basmaz.
        if item.quantity > 0 {
            let rezerve = max(0, item.quantity - item.availableQuantity)
            if rezerve > 0 {
                satirlar.append(KunyeSatir(
                    KunyeMetin.tf("kunye.hand.free.some",
                                  KunyeSayi.kat(item.availableQuantity),
                                  KunyeSayi.kat(item.quantity),
                                  KunyeSayi.tam(rezerve)),
                    ton: .deger
                ))
            } else {
                satirlar.append(KunyeSatir(
                    KunyeMetin.tf("kunye.hand.free.all", KunyeSayi.kat(item.quantity)),
                    ton: .deger
                ))
            }
        } else {
            satirlar.append(KunyeSatir(ZeroLaw.notYet, ton: .sessiz))
        }

        // Feda edilirse ne olur — bu oyunda "bozma" YOK; tek yol Reforge
        // fedasıdır ve feda yalnız KENDİ adına tüketilir (sunucu:
        // SACRIFICE_TYPE_MISMATCH). Taslağı olmayan ad feda edilmez.
        // KARAR 133 (b): «yak-/burn» yalnız korunan hedefin olumsuz güvencesinde;
        // kod adı `burn` değişmez. (d): Copy Scroll malzeme → tüketilir, öteki bedeller harcanır.
        if item.consumable {
            satirlar.append(KunyeSatir(KunyeMetin.t(KunyeCopyScroll.anahtar("kunye.hand.burn.spent", item.itemCode)), ton: .sessiz))
        } else if KunyeEtkiDali.coz(item.itemCode) != nil {
            satirlar.append(KunyeSatir(
                KunyeMetin.tf("kunye.hand.burn.material", KunyeSayi.tam(KunyeSunucuCapasi.esitSeviyeBonusu)),
                ton: .deger
            ))
        } else {
            satirlar.append(KunyeSatir(KunyeMetin.t("kunye.hand.burn.none"), ton: .sessiz))
        }

        // Set yeri — parça kodları elle yazılmaz, `IdentitySet.codes`tan
        // türer; sayım tek kaynaktan (`IdentityLadder.sahiplenilen`).
        if let hat = IdentitySet.allCases.first(where: { $0.codes.contains(item.itemCode) }) {
            let sahip = IdentityLadder.sahiplenilen(hat, items: userVM.userItems)
            satirlar.append(KunyeSatir(
                KunyeMetin.tf("kunye.hand.set",
                              hat.rawValue.buyukHarf(.kod),
                              KunyeSayi.tam(sahip),
                              KunyeSayi.tam(hat.codes.count)),
                ton: .deger
            ))
        } else {
            satirlar.append(KunyeSatir(KunyeMetin.t("kunye.hand.set.none"), ton: .sessiz))
        }

        // KANAL — daha fazlası nereden gelir. Kanalsız içerik yok (nöbet Y2):
        // consumable Basic kademeden ve rütbe 26-100'den; kalan her ad
        // kademeli düşüşten ve tahtanın ilk 25'inden. Tier söylenmez.
        satirlar.append(KunyeSatir(
            KunyeMetin.t(item.consumable ? "kunye.hand.more.consumable" : "kunye.hand.more"),
            ton: .sessiz
        ))

        return kabuk(baslik: KunyeMetin.t("kunye.block.hand"), satirlar: satirlar)
    }

    // MARK: - Ortak çizim (bandın `statCell` diliyle birebir)

    private func kabuk(baslik: String, satirlar: [KunyeSatir]) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            baslikMetni(baslik)
            ForEach(Array(satirlar.enumerated()), id: \.offset) { _, satir in
                satirMetni(satir)
            }
        }
        .kunyeKabugu()
        // Blok bir OKUMADIR, kapı değil: tek öğe, tam cümle — göz ne
        // görüyorsa kulak onu duyar.
        .accessibilityElement(children: .combine)
    }

    private func baslikMetni(_ metin: String) -> some View {
        Text(metin)
            .font(.system(.caption2, design: .monospaced, weight: .black))
            .tracking(1.5)
            .foregroundStyle(Color.rdlSolukIkincil)
    }

    private func satirMetni(_ satir: KunyeSatir) -> some View {
        let deger = satir.ton == .deger
        // ZATEN ÇEVRİLİ: `satir.metin` kaynağında `KunyeMetin.t(...)`dan gelir.
        return Text(verbatim: satir.metin)
            .font(.system(deger ? .caption : .caption2, design: .monospaced, weight: deger ? .bold : .black))
            .tracking(deger ? 0.3 : 0.8)
            .foregroundStyle(deger ? Color.rdlMetin : Color.rdlSolukIkincil)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }
}

private extension View {
    /// `ItemStageView.statCell` kabuğunun aynısı — yeni görsel dil İCAT
    /// EDİLMEDİ: aynı köşe, aynı dolgu, aynı beyaz %6 çizgi.
    func kunyeKabugu() -> some View {
        self
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(normalize(8))
            .background(
                RoundedRectangle(cornerRadius: normalize(8))
                    .fill(Color.rdlKart)
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .stroke(Color.rdlMetin.opacity(0.06), lineWidth: 0.5)
                    )
            )
    }
}

#Preview {
    VStack(spacing: 12) {
        // 0. gün kartı — FIRE_MASTER: dalı var, sayı basar; Standard +0.
        KunyeUcBlok(item: UserItem(
            id: "1", userId: "u", itemId: "i", itemCode: "FIRE_MASTER",
            quantity: 1, availableQuantity: 1, level: 0, consumable: false,
            name: "Fire Master", description: "", imageUrl: "",
            createdAt: "2026-09-10T10:00:00.000Z", masteryCount: nil, gildedAt: nil,
            acquisition: "EARNED_EVENT", sourceLabel: "İlk 10.000 oyuncu"
        ))
        // Dalsız eşya — dürüst sessizlik; set yeri var.
        KunyeUcBlok(item: UserItem(
            id: "2", userId: "u", itemId: "j", itemCode: "BUSHIDO_ZANSHIN_BLADE",
            quantity: 3, availableQuantity: 2, level: 1015, consumable: false,
            name: "Zanshin Blade", description: "", imageUrl: "",
            createdAt: nil, masteryCount: nil, gildedAt: nil,
            acquisition: "EARNED_DROP", sourceLabel: "LFA düşüşü · Ancient"
        ))
    }
    .padding()
    .background(Color.rdlZemin)
    .environmentObject(UserViewModel())
}

/// KARAR 133 (d) · #330: consumable üçlüsünde (GOLD · Boost Scroll · Copy Scroll) yalnız
/// Copy Scroll malzemedir ve «tüketilir / used up»; ortak `.spent` / `.consumable`
/// anahtarları («harcanır / spent», bedel) Gold ve Boost Scroll'da kalır.
enum KunyeCopyScroll {
    static let kod = "REFINEMENT_COPY_SCROLL"

    /// Ortak consumable anahtarı → Copy Scroll'da onun `.material` eşi.
    static func anahtar(_ ortak: String, _ itemCode: String) -> String {
        guard itemCode == kod else { return ortak }
        switch ortak {
        case "kunye.effect.consumable": return "kunye.effect.consumable.material"
        case "kunye.ladder.consumable": return "kunye.ladder.consumable.material"
        case "kunye.hand.burn.spent":   return "kunye.hand.burn.spent.material"
        default: return ortak
        }
    }
}
