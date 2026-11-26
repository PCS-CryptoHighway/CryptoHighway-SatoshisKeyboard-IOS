//
//  SKKabukDurumu.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu (M1-B2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Kabuğun DURUMU: hangi kabuk (Classic ↔ SK), hangi mod, her dünyanın pil
//  değeri. Dünya SEÇİMİ burada DEĞİL — o `SKKokKabuk`un kendi `@State`i ve
//  `MainFlowRouter.activeTab`; iki gerçeklik yaratılmaz.
//
//  ═══ NEDEN AYRI BİR NESNE (kök disiplini) ═════════════════════════════════
//  Bu nesneyi KÖK OKUMAZ. Yalnız yapraklar okur: `SKRaySatiri`, `SKCekmece`.
//  Emsal aynı depodan: `CoachmarkBridge` / `OmegatsuTransparencyModifier` —
//  *"nesneyi MODIFIER tutar, kök tutmaz; yayın gelince yalnız modifier
//  gövdesi yeniden değerlendirilir, `content` opak kalır"*. Pil dokunuşu
//  120 Hz bütçesinde kökü ellememelidir.
//
//  ⚠ `@AppStorage` KULLANILMADI: `@AppStorage` bir View özelliğidir ve onu
//    köke koymak kökün reaktif kaynak sayısını artırır. Kalıcılık burada,
//    `UserDefaults`tan SENKRON okunur — açılışta yarış yoktur.
//

import Foundation
import Combine
import UIKit

// MARK: - Kabuk modu

/// Hangi kabuk çalışıyor (plan §0.3 · "Classic modu").
///
/// ⚠ VARSAYILAN `.classic` VE ÖYLE KALDI. M1-B4 anahtarı koydu ama
///   varsayılanı DEĞİŞTİRMEDİ: bugün uygulamayı açan biri yine Classic'te
///   açar, yalnız artık bir kapı görür. Varsayılanın çevrileceği gün
///   ekranların yeni token'lara göçmüş olması gerekir (plan §0.6'daki açık
///   hüküm, `TemaYonetici.varsayilanTema`nın komşusu).
///
/// ⚠ AÇIK KABUĞU BURADAN OKUMA. Bu enum yalnız kabuğun ADIDIR; "şu an hangi
///   kabuk açık" sorusunun tek cevabı `SKKabukSecimi.ortak.mod`tur.
enum KabukModu: String, CaseIterable, Hashable {
    case classic
    case sk

    static let anahtar = "sk_kabuk"

    /// AÇILIŞTAKİ kabuk — `SKKabukSecimi` bunu bir kez okur ve sonra canlı
    /// hâli kendisi taşır. `static let` olması BİLEREK: açılış değeri süreç
    /// boyunca değişmez bir OLGUdur; değişen şey oyuncunun seçimidir.
    ///
    /// ⚠ BAŞLATMA ARGÜMANI KALICI SEÇİMİ EZER (`-sk_kabuk sk`) ve bu doğrudur:
    ///   argüman bir ÖLÇÜM aletidir (kare çekimi), oyuncunun tercihi değil.
    ///   Argümanla açılan bir koşuda anahtara basmak `UserDefaults`a yazar —
    ///   yani ölçüm koşusu oyuncunun tercihini bozmaz, çünkü o koşuda
    ///   oyuncunun tercihi zaten okunmamıştır.
    static let baslangic: KabukModu = {
        let a = ProcessInfo.processInfo.arguments
        if let ix = a.firstIndex(of: "-\(anahtar)"), ix + 1 < a.count,
           let m = KabukModu(rawValue: a[ix + 1]) {
            return m
        }
        if let kayit = UserDefaults.standard.string(forKey: anahtar),
           let m = KabukModu(rawValue: kayit) {
            return m
        }
        // #66: kabuk anahtarı boş ama kart daha önce cevaplanmışsa (eski
        // sürüm "STAY IN CLASSIC"i `sk_kabuk`a yazmıyordu) cevap kurtarılır.
        // ⚠ Varsayılan `.sk`ye çevrildiği gün bu satır ŞARTTIR.
        if let cevap = UserDefaults.standard.string(forKey: "sk_kabuk_karti"),
           let m = KabukModu(rawValue: cevap) {
            return m
        }
        return .classic
    }()

    /// Kabuğun oyuncuya görünen adı. §0.3: uygulamanın App Store adı
    /// *CryptoHighway*, alt başlığı *Satoshi's Keyboard*; anahtarın iki yakası
    /// bu ikisidir.
    var etiket: String {
        switch self {
        case .classic: return "CLASSIC"
        case .sk:      return "SATOSHI'S KEYBOARD"
        }
    }

    var dilAnahtari: String {
        switch self {
        case .classic: return "sk.kabuk.classic"
        case .sk:      return "sk.kabuk.sk"
        }
    }
}

// MARK: - Durum

@MainActor
final class SKKabukDurumu: ObservableObject {

    static let ortak = SKKabukDurumu()

    /// `terminal` dünyasının modu — sol tuşun adı budur.
    @Published var mod: SKMod {
        didSet { modKaydiniErtele() }
    }

    /// #476 · MOD KAYDI GEÇİŞ KARESİNİN DIŞINDA. `UserDefaults` yazımı ucuzdur ama ardından gelen İLK okuma cfprefsd
    /// ile eşitlenir ve bellekteki dil önbelleğini (`UygulamaDili`, her yazımda bayatlar) düşürür. Kayıt `didSet`te
    /// yazılırken FUN ↔ RANKED geçişinin ağır karesinde gövdelerdeki ayar okumaları bu bedeli ödüyordu (Release izi,
    /// geçiş başına: `EffectsSettings.flag` 3,4 ms + `UygulamaDili.kod` 1,4 ms + `AppStorage` 0,9 ms — patlamanın ~%14'ü).
    /// Kayıt kısa bir süre sonra yazılır; hızlı dizide yalnız SON değer yazılır; uygulama öne çıkmayı bırakırken
    /// bekleyen kayıt hemen yazılır (kayıp yok). Değerin kendisi (`mod`) anında değişir — ekran beklemez.
    static let modKayitErtelemesi: Duration = .milliseconds(300)
    private var bekleyenModKaydi: Task<Void, Never>?
    private var arkaPlanGozcusu: NSObjectProtocol?

    private func modKaydiniErtele() {
        bekleyenModKaydi?.cancel()
        bekleyenModKaydi = Task { @MainActor [weak self] in
            try? await Task.sleep(for: Self.modKayitErtelemesi)
            guard !Task.isCancelled else { return }
            self?.modKaydiniYaz()
        }
    }

    /// Bekleyen mod kaydını HEMEN yazar (bekleyen yoksa hiçbir şey yapmaz).
    func modKaydiniYaz() {
        guard bekleyenModKaydi != nil else { return }
        bekleyenModKaydi?.cancel()
        bekleyenModKaydi = nil
        yaz(SKDunya.terminal, mod.rawValue)
    }

    /// Öteki dünyaların pil değerleri (anahtar = `SKPilSecenegi.anahtar`).
    /// `pro` burada YOK: Pro'nun coin'i `MainFlowRouter.proSelectedCoin`tır
    /// ve onun tek sahibi `CryptoView`dir — ikinci bir gerçeklik yazmayız.
    @Published private(set) var altPil: [SKDunya: String]

    /// Dünya İÇİNDE açık duran ray çipi (M3 · I4-A, orkestra KARARI 2026-09-28,
    /// kaynak plan §0.3 + M0 anatomisi): *ray çipleri dünyanın içinde açılır —
    /// üst çubuk + pil + ray yerinde, çip seçili; çekmece satırları itilen
    /// ekran kalır.* `nil` = rayın ilk çipi (kök). Kalıcı DEĞİL: bir oturum
    /// tercihi, kayıt değil — açılış her zaman kökten. Hangi çiplerin içeride
    /// açıldığını `SKRayKoku` söyler; burada yalnız seçim yaşar.
    @Published private(set) var rayCipi: [SKDunya: String] = [:]

    /// X331 denetim (DENETIM-TUR5 § 1): çekmeceden AYNI çip yeniden seçildi — sayaç artar, dünyanın kökü
    /// yeniden kurulur (`SKDunyaSekmesi` `.id`) ve X320'nin kayma sıfırlaması koşar. `rayCipi` aynı değere
    /// dönünce yayın birleşir, sayfa kaydırılmış yerde kalıyordu (çubuk + şerit gizli); tabanda (79c36e7e)
    /// çip bir tur `nil` kaldığı için sayfa tepeden kurulurdu. Kural: çekmeceden seçilen sayfa tepeden açılır.
    @Published private(set) var cipAcilisi: [SKDunya: Int] = [:]

    /// Pro'nun COIN'i — TEK kaynak (M1-E · E-2, notu §2.2: "coin seçimi üç
    /// yerde" → ray pili, ProCoinCard, tekrar basış hepsi buradan okur).
    /// `CryptoView` kendi `selectedCoin`ini buraya AYNALAR (Classic'te de
    /// yazar, zararsız); `router.proSelectedCoin` sekme tinti için kalır.
    @Published private(set) var proCoin: String = SKDunya.proPiyasalari[0].coin
    /// Pro'nun PİYASASI — coin'in pilindeki seçenek (BTC · ETH/PAXG · SOL/KEY).
    /// Coin değişince coin'in kendi piyasasına düşer. Oturum tercihi, kayıt değil.
    @Published private(set) var proPiyasa: String = SKDunya.proPiyasalari[0].coin

    /// Activity'nin hangi kartına KAYACAĞI (M1-E · E-2, mimari notu §9 D8):
    /// TRUE MIND çipi ayrı ekran değildir, Activity'nin `TrueMindCard`
    /// çıpasıdır. `ActivityView` belirince okur, kayar, siler. Router'a
    /// yazılmadı: bu bir SK kabuk tercihidir, Classic'in gezinme grafiği değil.
    @Published var activityCipasi: String?

    /// Dünya değişim İSTEĞİ (M1-E · E-2): kabuk dışından (router'ın SK dalı)
    /// bir dünyaya geçiş — `SKKokKabuk` okur, sekmeyi seçer, siler. Router'ın
    /// sekme alanına yazılmaz (Classic'te kapalı sekmeye rota `esik`/`terminal
    /// rotası` nöbetlerinin yasağı); SK'nin dünyası SK'nin kanalından geçer.
    @Published private(set) var dunyaIstegi: SKDunya?
    func dunyaIste(_ d: SKDunya) { dunyaIstegi = d }
    func dunyaIstegiAlindi() { if dunyaIstegi != nil { dunyaIstegi = nil } }

    private init() {
        let d = UserDefaults.standard
        let a = ProcessInfo.processInfo.arguments

        func baslangic(_ dunya: SKDunya) -> String {
            // Ölçüm argümanı: `-sk_pil <dunya>:<deger>` (kare çekimi için).
            if let ix = a.firstIndex(of: "-sk_pil"), ix + 1 < a.count {
                let parca = a[ix + 1].split(separator: ":", maxSplits: 1)
                if parca.count == 2, String(parca[0]) == dunya.rawValue {
                    let deger = String(parca[1])
                    if dunya.pil.secenekler.contains(where: { $0.anahtar == deger }) {
                        return deger
                    }
                }
            }
            if let kayit = d.string(forKey: Self.anahtar(dunya)),
               dunya.pil.secenekler.contains(where: { $0.anahtar == kayit }) {
                return kayit
            }
            return dunya.pil.varsayilan
        }

        mod = SKMod(rawValue: baslangic(.terminal)) ?? .fun
        var sozluk: [SKDunya: String] = [:]
        for dunya in [SKDunya.train, .keyboard, .signal] {
            sozluk[dunya] = baslangic(dunya)
        }
        altPil = sozluk
        // Ölçüm argümanı `-sk_pil pro:<piyasa>` (kare): coin piyasadan çıkar.
        if let ix = a.firstIndex(of: "-sk_pil"), ix + 1 < a.count {
            let parca = a[ix + 1].split(separator: ":", maxSplits: 1)
            if parca.count == 2, parca[0] == "pro",
               let coin = SKDunya.proCoin(piyasa: String(parca[1])) {
                proCoin = coin
                proPiyasa = String(parca[1])
            }
        }
        // #476: ertelenen mod kaydı uygulama öne çıkmayı bırakırken beklemez (kayıp yok).
        arkaPlanGozcusu = NotificationCenter.default.addObserver(
            forName: UIApplication.willResignActiveNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.modKaydiniYaz() }
        }
    }

    /// Pro coin'i seçildi (döngü, kart, seçim sayfası → `CryptoView` aynalar):
    /// piyasa coin'in kendi piyasasına döner.
    func proCoinSec(_ coin: String) {
        guard SKDunya.proPiyasalari.contains(where: { $0.coin == coin }) else { return }
        // Coin AYNIYSA piyasa dokunulmaz (ETH'de PAXG seçiliyken ekranın ETH
        // aynası piyasayı ETH'ye düşürmesin); coin değişince coin'in piyasası.
        guard proCoin != coin else { return }
        proCoin = coin
        proPiyasa = coin
    }

    /// Bir dünyanın BUGÜNKÜ pil değeri. Pro için `proSelectedCoin` dışarıdan
    /// verilir — bu nesne coin'i saklamaz.
    func pilDegeri(_ dunya: SKDunya, proCoin: String) -> String {
        switch dunya {
        case .terminal: return mod.rawValue
        case .pro:      return proPiyasa   // `proCoin` parametresi Pro'da artık okunmaz (tek kaynak burada)
        default:        return altPil[dunya] ?? dunya.pil.varsayilan
        }
    }

    func sec(_ dunya: SKDunya, _ deger: String) {
        guard dunya.pil(proCoin: proCoin).secenekler.contains(where: { $0.anahtar == deger }) else { return }
        // Pil rayı değiştirir ve o rayın KÖKÜNE gider (M0 `pill click`):
        // eski rayın açık çipi yeni rayda yoktur, seçim düşer.
        rayCipi[dunya] = nil
        if dunya == .pro {
            // Piyasa seçimi: coin değişmez, Pro o coinin öteki piyasasını okur.
            if proPiyasa != deger { proPiyasa = deger }
        } else if dunya == .terminal {
            mod = SKMod(rawValue: deger) ?? mod
        } else {
            altPil[dunya] = deger
            yaz(dunya, deger)
        }
    }

    /// Ray çipini dünya içinde aç (`ad`) ya da köke dön (`nil`).
    func cipSec(_ dunya: SKDunya, _ ad: String?) {
        if rayCipi[dunya] != ad { rayCipi[dunya] = ad }
    }

    /// Dünyanın kendi tuşu, dünya İÇİNDE açık bir çipteyken KÖKE döner
    /// (I4-K2 · M0 `chrome.js` `tabPress`: *kök dışındaki ekrandan köke*).
    /// Çip açıksa kapatır ve `true` döner — itilmiş ekranın `popToRoot`u ile
    /// aynı kademe (birinci kademe: önce köke, sonra tepeye/yenile/coin).
    func acikCipiKapat(_ dunya: SKDunya) -> Bool {
        guard rayCipi[dunya] != nil else { return false }
        rayCipi[dunya] = nil
        return true
    }

    /// Bir dünyanın KÖKÜNE git (I4-K2): çekmecenin dünya-kökü satırları
    /// (TERMINAL · TRAIN · LFA · KEYBOARD · LEGEND · SIGNAL · SK·AI · PRO) ve
    /// Signal kökünde pozisyon dokunuşu. `pil` verilirse o taraf seçilir (Pro'da
    /// piyasa dokunulmaz — tek kaynak coin döngüsü), açık çip düşer, dünyanın
    /// yığını boşalır; dünya başkaysa kabuğa İSTEK gider (`SKKokKabuk` okur).
    /// Zaten o dünyadaysak istek GİTMEZ: istenen kökün kendisiydi, dünyanın
    /// tuşuna basış (tepeye/yenile) değil.
    func dunyaKokuneGit(_ dunya: SKDunya, pil: String?, router: MainFlowRouter) {
        bekleyenAcilis = nil
        if let pil, dunya != .pro { sec(dunya, pil) }
        cipSec(dunya, nil)
        router.skYiginiBosalt(dunya.yigin)
        if router.activeTab != dunya.yigin { dunyaIste(dunya) }
    }

    /// Çekmece satırı KENDİ dünyasının rayında açılır (dil-rol K8 · TF 2009:
    /// Keyboard·Workshop › PACKS, Signal › ALERTS, MORE · SK › BOARDS · INVITE
    /// & GIFT · TRANSPARENCY o anki dünyanın yığınına itiliyordu). Sahip dünya
    /// `SKCekmeceIcerigi.sahip`ten (tek eşleme). Önce o dünyanın köküne (pil
    /// seçilir, açık çip düşer, yığın boşalır); sonra çip o rayda içeride
    /// açılıyorsa DÜNYA İÇİNDE seçilir (`SKRaySatiri.cipGit` ile aynı yol),
    /// değilse ekran O DÜNYANIN yığınına itilir. Dünya başkaysa yalnız İTME
    /// kabuk isteği aldıktan sonra (`SKKokKabuk` → `bekleyenAcilisiKos`) koşar:
    /// itme ancak sekme değiştikten sonra doğru yığına düşer.
    ///
    /// X331 (TF 2017 doğrulama 79c36e7e): dünya İÇİ çip bekletilmez, dünya
    /// isteğinden ÖNCE seçilir (`dunyaKokuneGit`in pil + kök yazımı gibi). Ölçüm
    /// (`TF-2017-kanit/x331-kare/teshis/ziyaret-log.txt`): daha önce açılmış bir
    /// dünyanın sekmesi, çipin sayfası AYNI işlemde eklenirken yeniden gösterilince
    /// SwiftUI sayfaya önce `onAppear` sonra `onDisappear` gönderiyor ve bir daha
    /// `onAppear` göndermiyor — sayfa ekranda kalırken `.task`ı iptal ediliyordu
    /// (çekmece › DERSLER: `GET /sk/train/dersler` hiç gitmedi, kart BAĞLANIYOR →
    /// sınırda ÇEVRİMDIŞI; sunucu ayaktaydı). Çip sekme gizliyken seçilince
    /// sekmenin gösterilişi sayfaya son olarak `onAppear` verir, görev yeniden koşar.
    func raydaAc(_ yol: SKYol, dunya: SKDunya, pil: String?, router: MainFlowRouter) {
        let acikCip = rayCipi[dunya]
        // X331 ikinci denetim (DENETIM-TUR6 § A-1): yeniden kurulum yalnız BAŞKA sekmeden gelince. Aynı dünyada aynı
        // satır tabandaki gibi hiçbir şey yapmaz (görünen sayfanın yerel durumu — LASER koşusu, düello odası — silinmez).
        let baskaSekme = router.activeTab != dunya.yigin
        if let pil, dunya != .pro { sec(dunya, pil) }
        let cip = SKRayKoku.cip(yol, dunya: dunya, pilDegeri: pilDegeri(dunya, proCoin: router.proSelectedCoin))
        let ac: () -> Void = { [weak self] in
            if let cip {
                // X331 denetim: başka sekmeden gelinip aynı çip zaten açıksa sayfa yeniden kurulur (tepeden; kayma sıfırlanır).
                if baskaSekme, acikCip == cip.ad { self?.cipAcilisi[dunya, default: 0] += 1 }
                self?.cipSec(dunya, cip.ad)
                SKRayKoku.secildi(yol, router: router)
                // X367: aynı dünyada aynı çip yeniden istendi — sayfa yeniden kurulmaz (DENETIM-TUR6 § A-1), ama yerinde
                // yanıt veren ekran (Liderlik · Mağaza) X348 kuralıyla girişine döner: yan menünün `push…` yoluyla aynı istek.
                if !baskaSekme, acikCip == cip.ad, let ekran = SKRayKoku.ekran(yol) { router.ayniCipCagrisi(ekran) }
            } else {
                yol.yurut(router)
            }
        }
        cipSec(dunya, nil)
        router.skYiginiBosalt(dunya.yigin)
        if router.activeTab != dunya.yigin {
            if cip != nil {
                // X331: dünya içi çip ŞİMDİ (sekme gizliyken) — bekletilirse sayfanın görevi iptal kalır.
                bekleyenAcilis = nil
                ac()
            } else {
                // İtme sekme değişince (doğru yığın).
                bekleyenAcilis = ac
            }
            dunyaIste(dunya)
        } else {
            bekleyenAcilis = nil
            ac()
        }
    }

    /// Dünya isteği alındı — bekleyen çekmece açılışı (varsa) şimdi koşar.
    func bekleyenAcilisiKos() {
        let ac = bekleyenAcilis
        bekleyenAcilis = nil
        ac?()
    }

    /// Yayınlanmaz: görünümü değil, bir sonraki dünya değişimini bekler.
    private var bekleyenAcilis: (() -> Void)?

    /// 🔴 ANAHTARLAR İNŞA EDİLMEZ, YAZILIR.
    ///
    /// İlk yazımda bu satır `"sk_pil_\(dunya.rawValue)"` idi ve derleme
    /// geçti — ama `hesap_kapsam_guard` o anahtarları GÖREMİYORDU: kaynakta
    /// dize olarak yoklar. Görülmeyen bir anahtar sınıflandırılamaz, ve
    /// sınıflandırılmamış bir anahtar hesap değişiminde ne silinir ne kalır —
    /// kararı kimse vermemiştir. Beşi de aşağıda düz yazılı.
    private static func anahtar(_ dunya: SKDunya) -> String {
        switch dunya {
        case .terminal: return "sk_pil_terminal"
        case .train:    return "sk_pil_train"
        case .keyboard: return "sk_pil_keyboard"
        case .signal:   return "sk_pil_signal"
        case .pro:      return "sk_pil_pro"
        }
    }

    private func yaz(_ dunya: SKDunya, _ deger: String) {
        UserDefaults.standard.set(deger, forKey: Self.anahtar(dunya))
    }
}

// MARK: - Yığın köke (I4-K2)

extension MainFlowRouter {
    /// Verilen yığını KÖKE indir — görünen yığından bağımsız (`popToRoot`
    /// yalnız etkin yığını boşaltır; dünya-kökü kapısı başka dünyayı ister).
    func skYiginiBosalt(_ tab: BottomTab) {
        switch tab {
        case .main:     if !mainPath.isEmpty { mainPath.removeAll() }
        case .streak:   if !streakPath.isEmpty { streakPath.removeAll() }
        case .lfa:      if !lfaPath.isEmpty { lfaPath.removeAll() }
        case .activity: if !activityPath.isEmpty { activityPath.removeAll() }
        case .pro:      if !proPath.isEmpty { proPath.removeAll() }
        }
    }
}

// MARK: - Dar gözlem (#476)

/// `SKKabukDurumu`nun bir DİLİMİNİ gözleyen ince yayıncı.
///
/// ═══ NİYE ═════════════════════════════════════════════════════════════════
/// `@ObservedObject` nesnenin TAMAMINI gözler (DENETIM-M1B #53): `mod` yazılınca kabuğun kökü (`SKKokKabuk`) ve BEŞ
/// dünyanın sekmesi (`SKDunyaSekmesi`) aynı karede yeniden değerlendiriliyordu. Kökün gövdesi her koşuda ortam
/// kapanışlarını (`skSekmeSec` · `skCekmeceAc` · `skBilgiAc`) YENİDEN kurar; kapanış karşılaştırılamaz ⇒ ortam bütün
/// ağaçta «değişti» sayılır ve o anahtarları okuyan her görünüm yeniden koşar. #476 ölçümü (Release, gövde sayacı,
/// FUN ↔ RANKED geçişi başına): `SKBilgiDugmesi` 22 · `SKDunyaSekmesi` 5 · `SKKokKabuk` 1 · `SKSinyalSeridi` 1 —
/// hiçbirinin girdisi modla değişmiyordu.
///
/// Dilim yalnız KENDİ değerleri değişince yayınlar. `@Published` yeni değeri `willSet`te yollar; dilim onu
/// öncekiyle karşılaştırır ve değiştiyse `objectWillChange` gönderir — yani `ObservableObject`in kendi zamanlaması
/// (yazımdan hemen önce), yalnız dar. Değerler yine `SKKabukDurumu.ortak`tan okunur: ikinci bir gerçeklik YOK.
@MainActor
final class SKKabukDilimi: ObservableObject {

    /// Kökün dilimi: dünya isteği + Train pili (`SKKokKabuk` gövdesinin okuduğu iki alan).
    static let kok: SKKabukDilimi = {
        let d = SKKabukDurumu.ortak
        return SKKabukDilimi(Publishers.CombineLatest(d.$dunyaIstegi, d.$altPil.map { $0[.train] })
            .map { Kok(istek: $0, trainPili: $1) })
    }()

    /// Bir dünyanın dilimi: o dünyanın pil değeri + açık ray çipi + çip açılış sayacı (`SKDunyaSekmesi`).
    static func dunya(_ dunya: SKDunya) -> SKKabukDilimi {
        if let var_ = dunyalar[dunya] { return var_ }
        let d = SKKabukDurumu.ortak
        let pil: AnyPublisher<String?, Never>
        switch dunya {
        case .terminal: pil = d.$mod.map { Optional($0.rawValue) }.eraseToAnyPublisher()
        case .pro:      pil = d.$proPiyasa.map { Optional($0) }.eraseToAnyPublisher()
        default:        pil = d.$altPil.map { $0[dunya] }.eraseToAnyPublisher()
        }
        let yeni = SKKabukDilimi(Publishers.CombineLatest3(pil, d.$rayCipi.map { $0[dunya] }, d.$cipAcilisi.map { $0[dunya] })
            .map { Dunya(pil: $0, cip: $1, acilis: $2) })
        dunyalar[dunya] = yeni
        return yeni
    }

    private static var dunyalar: [SKDunya: SKKabukDilimi] = [:]

    /// #526 · Modun dilimi: yalnız `$mod` (Signal › SK·AI panelinin çerçeve rengi ve `ajan.sor(mod:)` girdisi).
    /// Panel modu gözlemsiz okuyordu: ajan Signal'deyken modu değiştirince (`SKAjanDurumu` `.mod`) Signal sekmesinin
    /// dilimi (`$altPil[.signal]` · çip · açılış) yayınlamaz, panel ESKİ modla kalırdı.
    static let mod: SKKabukDilimi = SKKabukDilimi(SKKabukDurumu.ortak.$mod)

    /// Modun kendisi — mod diliminin izlediği alan, aynı tek kaynaktan.
    var mod: SKMod { SKKabukDurumu.ortak.mod }

    /// Train pili — kök diliminin izlediği alan, aynı tek kaynaktan (`SKKabukDurumu.altPil`). Kök `onChange`i bunu okur.
    var trainPili: String? { SKKabukDurumu.ortak.altPil[.train] }

    private struct Kok: Equatable { let istek: SKDunya?; let trainPili: String? }
    private struct Dunya: Equatable { let pil: String?; let cip: String?; let acilis: Int? }

    private var abone: AnyCancellable?

    private init<Y: Publisher>(_ yayin: Y) where Y.Output: Equatable, Y.Failure == Never {
        // İlk değer aboneliğin kendisidir (değişim değil) → `dropFirst`.
        abone = yayin.removeDuplicates().dropFirst().sink { [weak self] _ in self?.objectWillChange.send() }
    }
}
