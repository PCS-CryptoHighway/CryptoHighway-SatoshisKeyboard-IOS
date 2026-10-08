//
//  SKDunya.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu (M1-B2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Beş dünyanın SÖZLEŞMESİ: adı, pili, rayı, çipleri, kök ekranı. Görünüm
//  YOK — bu dosya saf veridir ve `tools/numbers/sk_kabuk_sozlesme_guard.py`
//  onu plan §0.3'ün tablosuyla satır satır karşılaştırır.
//
//  ═══ NEDEN SAF ════════════════════════════════════════════════════════════
//  Ray listeleri bir KARARDIR (plan §0.3), bir çizim değil. Çizimin içine
//  gömülürlerse nöbet onları okuyamaz; okunamayan karar, bir turda sessizce
//  değişir. Bu yüzden liste burada, tek yerde ve düz metin olarak durur.
//
//  ⚠ `terminal` DÜNYASININ ADI TUŞUNDA YAZMAZ: plan §0.3 *"sol tuş = modun
//    adı Fun/Ranked"* diyor. Dünyanın kendi adı `terminal`dir çünkü iki modun
//    da rayı `TERMINAL` çipiyle başlar ve kökü CryptoTerminal'dir; tuşta
//    görünen etiket pilden okunur (`SKDunya.etiket(mod:)`).
//

import Foundation

// MARK: - Dünya

/// Alt navigatörün beş dünyası (plan §0.3 · "alt navigatör").
enum SKDunya: String, CaseIterable, Identifiable, Hashable {
    case terminal
    case train
    case keyboard
    case signal
    case pro

    var id: String { rawValue }

    /// M0 taslağındaki konum adı (`build/parts/chrome.js` SEMBOL `POSES`).
    /// Kare karşılaştırması bu eşlemeyle MEKANİK yapılır; göz kararı değil.
    var m0Konum: String {
        switch self {
        case .terminal: return "left"
        case .train:    return "mid"
        case .keyboard: return "kb"
        case .signal:   return "sig"
        case .pro:      return "right"
        }
    }

    /// Hangi gezinme yığınında yaşar.
    ///
    /// ⚠ BU BİR EŞLEMEDİR, YENİ BİR GERÇEKLİK DEĞİL. `MainFlowRouter` beş
    ///   yığın taşıyor (`activityPath` · `lfaPath` · `mainPath` · `proPath` ·
    ///   `streakPath`) ve `BottomTab`ın tam beş hâli var. SK'nin beş dünyası
    ///   onlara eşlenince router'a TEK SATIR eklemeden beş ayrı gezinme
    ///   yığını doğuyor. Alternatif — router'a altıncı bir yığın ailesi
    ///   eklemek — Classic'in gözlediği nesneyi büyütürdü.
    ///
    /// Eşleme keyfi değil, BOŞLUĞA göre: `.lfa` ve `.activity` bugün Classic'te
    /// KAPALI (`showLfaTab` / `showActivityTab` = false), yani o iki yığın
    /// 1.3'te kullanılmıyor; SK'nin iki yeni dünyası (Keyboard · Signal)
    /// oraya oturur. Kalan üçü kendi anlamına yakın düşer.
    var yigin: BottomTab {
        switch self {
        case .terminal: return .main
        case .train:    return .streak
        case .keyboard: return .lfa
        case .signal:   return .activity
        case .pro:      return .pro
        }
    }

    /// Alt navigatör ikonu (SF Symbol). M0 taslağının varlıkları:
    /// `cryptogames.png`/`cup.png` · graduation-cap SVG · `item-keyboard.svg` ·
    /// `flash.svg` · `proButton.png` — sistem sembolüyle karşılanır, pakete
    /// yeni varlık eklenmez (Reader kararı 2026-09-21: yeni dosya yok).
    func ikon(mod: SKMod) -> String {
        switch self {
        case .terminal: return mod == .ranked ? "trophy.fill" : "gamecontroller.fill"
        case .train:    return "graduationcap.fill"
        case .keyboard: return "keyboard.fill"
        case .signal:   return "bolt.fill"
        case .pro:      return "chart.line.uptrend.xyaxis"
        }
    }

    /// Tuşta yazan ad. Yalnız `terminal` moddan okur (plan §0.3).
    func etiket(mod: SKMod) -> String {
        switch self {
        case .terminal: return mod.tusAdi
        case .train:    return "Train"
        case .keyboard: return "Keyboard"
        case .signal:   return "Signal"
        case .pro:      return "Pro"
        }
    }

    /// Tuş adının dil anahtarı (`sk.sekme.fun` … `sk.sekme.pro`). Değer iki
    /// dilde de aynı ad: dünya ve mod adları çevrilmez (Reader KARARI
    /// 2026-09-24). Anahtar yine de var, çünkü "çevrilmez" bir tablo
    /// kararıdır, kodun değil.
    func dilAnahtari(mod: SKMod) -> String {
        "sk.sekme." + SKDilAnahtari.slug(etiket(mod: mod))
    }

    /// Kendi tuşuna basınca ne olur (plan §0.3 · Reader KARARI 2026-09-23).
    var kendiTusu: SKKendiTusu {
        self == .pro ? .coinDongusu : .tepeYenile
    }
}

/// Kendi tuşunun İKİNCİ kademesi. Birinci kademe her dünyada aynıdır ve
/// burada yazmaz: **dünyada itilmiş ekran varsa önce köke dönülür**.
///
/// 🔴 READER KARARI 2026-09-23 (telefonda 2.0 (2001) denedikten sonra):
///   *"alt navigatörün HİÇBİR tuşu çekmeceyi açmaz."* Bulunduğun dünyanın
///   tuşuna tekrar basış = sayfa tepeye çıkar ve yenilenir; Pro'da ek olarak
///   coin döngüsü BTC→ETH→SOL (Pro bugünkü hâliyle). Çekmece yalnız üst
///   çubuktan (`SKUstBar` · `skCekmeceAc`).
///   *Eski (tarihçe):* Reader 2026-09-21 · h.49 — Fun/Train/Keyboard/Signal'de
///   ikinci kademe çekmeceydi. O vaka bu enum'dan SÖKÜLDÜ: geri dönmesi
///   derleyiciyle ve `sk_kabuk_sozlesme_guard` Y3/Y4 ile kırmızı yanar.
enum SKKendiTusu {
    case tepeYenile
    case coinDongusu
}

// MARK: - Mod (sol pil)

//
// 🔴 `SKMod` BURADA YENİDEN TANIMLANMAZ — ZATEN VAR.
//
// İlk yazımda bu dosya kendi `SKMod`unu doğurdu ve derleyici onu yakaladı:
// *"invalid redeclaration of 'SKMod'"*. Tip 2026-09-21'de saf çekirdeğe
// girmişti (`SK/Cekirdek/SKKlavyeMerdiveni.swift`) ve prototiple eşliği
// `sk_cekirdek_guard`ın 4.224 alanlık karşılaştırmasında ölçülüyor —
// `fun` ↔ `play`, `ranked` ↔ `craft`.
//
// İkinci bir mod enum'u derlense bile YANLIŞ olurdu: modun ne olduğu bir
// EKONOMİ kararıdır (Ranked'te KEYS şeritleri sayılır), bir kabuk kararı
// değil. Kabuk yalnız ADINI sorar ve aşağıdaki uzantıyla sorar.
//

extension SKMod {
    /// Tuşta ve pilde görünen ad. Büyük harfi ROL verir
    /// (`RDLYaziRolu.rozet` · `.textCase(.uppercase)`), bu dize değil.
    var tusAdi: String { self == .fun ? "Fun" : "Ranked" }
}

// MARK: - Pil

struct SKPilSecenegi: Hashable {
    /// Kalıcı anahtar — M0 taslağının `data-val` değeriyle BİREBİR
    /// (`fun`/`ranked` · `lessons`/`dojo` · `workshop`/`legend` ·
    /// `signals`/`ai` · `BTC`/`ETH`/`SOL`).
    let anahtar: String
    /// Ekranda görünen ad — **varsayılan**, çeviri yoksa basılan.
    let etiket: String

    /// Dil katmanının anahtarı. Etiket bugün İngilizce doğar ve TR tablosunda
    /// karşılığı henüz YOKTUR; `AppLocale.t(_:value:)` o durumda varsayılanı
    /// basar. Anahtarın BUGÜN var olması, M1-E'deki metin göçünü bir KOD işi
    /// olmaktan çıkarıp bir VERİ işine çevirir.
    var dilAnahtari: String { "sk.pil." + SKDilAnahtari.slug(anahtar) }
}

struct SKPil {
    let secenekler: [SKPilSecenegi]
    /// Pilin ⓘ'sinin kimliği (bilgi sayfası M1-B3'te doğar).
    let bilgiKimligi: String
    /// Varsayılan seçenek AÇIKÇA yazılırsa (Train: DŌJŌ) o; yazılmazsa ilk
    /// seçenek. Seçeneklerin SIRASI M0'ın `data-val` sırasıdır ve kararın
    /// parçasıdır (Y2); varsayılan ondan ayrı bir karardır.
    var acikVarsayilan: String? = nil
    /// Varsayılan seçenek — kayıt yoksa bu doğar.
    var varsayilan: String { acikVarsayilan ?? secenekler[0].anahtar }
}

extension SKDunya {
    /// Bu dünyanın pili.
    ///
    /// ⚠ DÖRDÜ HENÜZ **ÖNERİ**: plan §0.4 · **h.43** Train · Keyboard ·
    ///   Signal · Pro pillerini AÇIK hüküm olarak tutuyor. Taslaktaki öneri
    ///   inşa edildi (M0 `build/parts/rails.js` SEMBOL `PILL`); KARAR gelince
    ///   değişecek tek yer burasıdır. Fun/Ranked KARARDIR (§0.3 · KARAR C).
    var pil: SKPil {
        switch self {
        case .terminal:
            return SKPil(secenekler: [.init(anahtar: "fun", etiket: "FUN"),
                                      .init(anahtar: "ranked", etiket: "RANKED")],
                         bilgiKimligi: "craft.mode")
        case .train:
            // 🔴 VARSAYILAN DŌJŌ (KARAR 16, I4-K2 2026-10-02 — ders atfı
            //   `IOS/DURUM.md` › I4-K2): LESSONS kökü (`SKTrainKoku`, TI-0)
            //   `SK_TRAIN_ENABLED` kapalıyken dürüst "kapalı" yazar; Train'e
            //   ilk basan oyuncu boş sayfaya değil oynanan pratiğe iner.
            //   LESSONS çipi ve pili yerinde, bir basış uzakta. Bayrak açılınca
            //   varsayılan LESSONS kuralını TI-K ölçer (plan §4 K-1; Y11 satırı).
            return SKPil(secenekler: [.init(anahtar: "lessons", etiket: "LESSONS"),
                                      .init(anahtar: "dojo", etiket: "DŌJŌ")],
                         bilgiKimligi: "pill.mid",
                         acikVarsayilan: "dojo")
        case .keyboard:
            return SKPil(secenekler: [.init(anahtar: "workshop", etiket: "WORKSHOP"),
                                      .init(anahtar: "legend", etiket: "LEGEND")],
                         bilgiKimligi: "pill.kb")
        case .signal:
            return SKPil(secenekler: [.init(anahtar: "signals", etiket: "SIGNALS"),
                                      .init(anahtar: "ai", etiket: "SK·AI")],
                         bilgiKimligi: "pill.sig")
        case .pro:
            // Pro'nun pili COIN'e göre değişir (aşağıda `proPili(coin:)`);
            // sözleşmenin sabit girişi açılış coin'inin pilidir.
            return Self.proPili(coin: Self.proPiyasalari[0].coin)
        }
    }

    /// Bu dünyanın pili, Pro'da SEÇİLİ COIN'in piyasalarıyla (M1-E · E-2).
    func pil(proCoin: String) -> SKPil {
        self == .pro ? Self.proPili(coin: proCoin) : pil
    }

    // ── Pro piyasa pili (plan §0.3 KARAR "piyasa pili"; M1-E · E-2, notu §2.2) ──
    //
    // Coin tekrar basışla döner (BTC → ETH → SOL, Y4d aynen); pil o coinin
    // PİYASALARINI gösterir: BTC'de [BTC] · ETH'de [ETH | PAXG] · SOL'da
    // [SOL | KEY]. PAXG akışı Server işi (E-S): gelmezse bölme OFFLINE
    // rozetiyle durur, sahte fiyat yok. KEY (h.42) Faz 3'e dek OFFLINE,
    // Long/Short çizilmez. `sk_kabuk_sozlesme_guard` Y2 bu tabloyu ölçer.
    static let proPiyasalari: [(coin: String, piyasalar: [SKPilSecenegi])] = [
        ("BTC", [.init(anahtar: "BTC", etiket: "BTC")]),
        ("ETH", [.init(anahtar: "ETH", etiket: "ETH"),
                 .init(anahtar: "PAXG", etiket: "PAXG")]),
        ("SOL", [.init(anahtar: "SOL", etiket: "SOL"),
                 .init(anahtar: "KEY", etiket: "KEY")]),
    ]

    /// Coin'in piyasa pili; tanınmayan coin ilk coin'in piline düşer.
    static func proPili(coin: String) -> SKPil {
        let p = proPiyasalari.first { $0.coin == coin }?.piyasalar ?? proPiyasalari[0].piyasalar
        return SKPil(secenekler: p, bilgiKimligi: "pro.market")
    }

    /// Bir piyasanın coin'i (`PAXG` → `ETH`, `KEY` → `SOL`); bilinmeyen → `nil`.
    static func proCoin(piyasa: String) -> String? {
        proPiyasalari.first { $0.piyasalar.contains { $0.anahtar == piyasa } }?.coin
    }
}

// MARK: - Çip

struct SKCip: Identifiable, Hashable {
    /// Çipin KANONİK adı (plan §0.3'ün yazdığı hâl) — hem kimlik hem de
    /// çeviri yokken basılan varsayılan.
    let ad: String
    let hedef: SKCipHedefi
    var id: String { ad }

    /// Dil katmanının anahtarı (bkz. `SKPilSecenegi.dilAnahtari`).
    var dilAnahtari: String { "sk.cip." + SKDilAnahtari.slug(ad) }
}

/// Ada bakıp anahtar üreten TEK yer. İki ayrı yerde yazılırsa bir gün
/// ayrışırlar ve çeviri sessizce düşer.
///
/// ⚠ Parça başına yalnız ASCII harf, rakam ve `_` kalır. İlk hâli `&`ı
///   bırakıyordu: `STREAK & QUESTS` → `sk.cekmece.streak.&.quests`, yani
///   `strings_doctor`ın nokta-anahtar kalıbına uymayan bir anahtar — tabloya
///   girse C4 cırcırını kırardı, girmese satır İngilizce kalırdı (kabuk dili
///   partisi 2026-09-24). Boş kalan parça (`&`) düşer: `streak.quests`.
enum SKDilAnahtari {
    static func slug(_ ad: String) -> String {
        ad.lowercased()
            .replacingOccurrences(of: "·", with: " ")
            .split(separator: " ")
            .map { $0.filter { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "_") } }
            .filter { !$0.isEmpty }
            .joined(separator: ".")
    }
}

/// Bir çipin varış yeri.
///
/// ⚠ ÜÇÜNCÜ HÂL BİLEREK VAR. 2.0'ın rayı planın rayıdır ve o rayın çoğu ekranı
///   HENÜZ YAZILMADI (M1-D · M2 · M3 · M4). Bir çipi sessizce hiçbir yere
///   bağlamak, oyuncuya çalışmayan bir düğme satmaktır ve aracın başarısızlığı
///   başarısıyla aynı şekle sahip olur. `henuzYok` çipi SÖNÜK çizer ve
///   dokunuşu kapatır: eksik olan şey GÖRÜNÜR.
enum SKCipHedefi: Hashable {
    /// Dünyanın kendi kökü. Kökteysen tepeye gider (birinci kademe).
    case kok
    /// Bugün gerçekten var olan bir CH ekranı.
    case yol(SKYol)
    /// Henüz yazılmadı; hangi kilometre taşında doğacağı yazılır.
    case henuzYok(String)
}

extension SKDunya {
    /// Bu dünyanın, verilen pil değerindeki rayı (plan §0.3 · "Raylar").
    func ray(_ pilDegeri: String) -> [SKCip] {
        switch self {
        case .terminal:
            return pilDegeri == "ranked" ? Self.rayRanked : Self.rayFun
        case .train:
            return pilDegeri == "dojo" ? Self.rayDojo : Self.rayLessons
        case .keyboard:
            return pilDegeri == "legend" ? Self.rayLegend : Self.rayWorkshop
        case .signal:
            return pilDegeri == "ai" ? Self.raySkAi : Self.raySignals
        case .pro:
            return Self.rayPro
        }
    }

    // ── Fun · Ranked ──────────────────────────────────────────────────────
    static let rayFun: [SKCip] = [
        .init(ad: "TERMINAL",     hedef: .kok),
        .init(ad: "ARCADE",       hedef: .yol(.arcade)),
        .init(ad: "MANIPULATION", hedef: .yol(.manipulation)),
        .init(ad: "EVENTS",       hedef: .yol(.events)),
    ]
    static let rayRanked: [SKCip] = [
        .init(ad: "TERMINAL", hedef: .kok),
        .init(ad: "PVP",      hedef: .yol(.arenaDuel)),
        .init(ad: "LSA",      hedef: .yol(.lsa)),
    ]

    // ── Train ─────────────────────────────────────────────────────────────
    static let rayLessons: [SKCip] = [
        .init(ad: "TRAIN",       hedef: .kok),
        // TI-0: dört Train yüzeyi `SK/Train/*` köküne; kapı `SKCipKapisi.train`.
        .init(ad: "LESSONS",     hedef: .yol(.trainDersler)),
        .init(ad: "PATHS",       hedef: .yol(.trainYollar)),
        .init(ad: "MASTERCLASS", hedef: .yol(.trainUstalik)),
        .init(ad: "TRUE MIND",   hedef: .yol(.trueMind)),
        .init(ad: "TUTORIALS",   hedef: .yol(.tutorials)),
        .init(ad: "PROGRESS",    hedef: .yol(.trainIlerleme)),
    ]
    static let rayDojo: [SKCip] = [
        .init(ad: "LFA",           hedef: .kok),
        .init(ad: "LFA PLAY",      hedef: .yol(.lfaPlay)),
        .init(ad: "LFA EQUIPMENT", hedef: .yol(.lfaEquipment)),
        .init(ad: "LFA LASER",     hedef: .yol(.lfaLaser)),
        .init(ad: "PRACTICE",      hedef: .yol(.dojoHome)),
    ]

    // ── Keyboard ──────────────────────────────────────────────────────────
    static let rayWorkshop: [SKCip] = [
        .init(ad: "KEYBOARD",        hedef: .kok),
        .init(ad: "LASER",           hedef: .yol(.laser)),
        // M2 D1 (h.29 tek giriş · T18 ad): FORGE çipi QUANTUM REFORGE'a birleşti — klavye örsü
        // o ekranın içinde; `sk.cip.forge` doğmaz.
        .init(ad: "QUANTUM REFORGE", hedef: .yol(.quantumForge)),
        // M2 I3-k kararı (M2 notu §8.2): Workshop PACKS = SK açık oranlı paketler. Mağaza
        // paketleri (`.packs`) çekmecede ve Packs ekranının "Store bundles ›" satırında kalır.
        .init(ad: "PACKS",           hedef: .yol(.skPacks)),
        .init(ad: "INVENTORY",       hedef: .yol(.inventory)),
    ]
    static let rayLegend: [SKCip] = [
        .init(ad: "LEGEND",            hedef: .kok),
        .init(ad: "COUNCIL",           hedef: .yol(.council)),
        .init(ad: "VOTE",              hedef: .yol(.vote)),
        .init(ad: "HALL OF CHAMPIONS", hedef: .yol(.hallOfChampions)),
    ]

    // ── Signal ────────────────────────────────────────────────────────────
    // I4-K2 (denetim EKSİLTME 2026-10-01): iki ölü çip kendi sayfasına —
    // SIGNAL BOARD = `SKTahtaPaneli` tam sayfa (M0 `sig-board`), ALERTS =
    // dürüst iskelet (M0 `sig-alerts`; SK·AI uyarıları dolduracak).
    static let raySignals: [SKCip] = [
        .init(ad: "SIGNAL",       hedef: .kok),
        .init(ad: "SIGNAL BOARD", hedef: .yol(.skSinyalTahtasi)),
        .init(ad: "ALERTS",       hedef: .yol(.skUyarilar)),
    ]
    // I-d (2026-09-27) iki paneli kökün gövdesine koydu; çip dokunuşu görünür
    // bir şey yapmıyordu (denetim EKSİLTME). I4-K2: M0 `sig-flow` / `sig-token`
    // gibi KENDİ sayfaları (başlık + açıklama + panel). Kök gövdesi aynen.
    static let raySkAi: [SKCip] = [
        .init(ad: "SK·AI",        hedef: .kok),
        .init(ad: "LIVE FLOW",    hedef: .yol(.skAkis)),
        .init(ad: "TOKEN REPORT", hedef: .yol(.skJeton)),
    ]

    // ── Pro ───────────────────────────────────────────────────────────────
    //
    // 26 çip; plan §0.3'ün sırası BİREBİR korunur. Sıra bir tercih değil,
    // kararın kendisidir — nöbet sırayı da ölçer.
    static let rayPro: [SKCip] = [
        .init(ad: "PRO",             hedef: .kok),
        .init(ad: "ACTIVITY",        hedef: .yol(.activity)),
        .init(ad: "ITEM TERMINAL",   hedef: .yol(.itemTerminal)),
        .init(ad: "QUANTUM REFORGE", hedef: .yol(.quantumForge)),
        .init(ad: "INVENTORY",       hedef: .yol(.inventory)),
        .init(ad: "LEADERBOARDS",    hedef: .yol(.leaderboards)),
        .init(ad: "WALLET",          hedef: .yol(.wallet)),
        .init(ad: "STREAK",          hedef: .yol(.streakHub)),
        .init(ad: "DAILY CHALLENGE", hedef: .yol(.dailyChallenge)),
        .init(ad: "ACHIEVEMENTS",    hedef: .yol(.achievements)),
        .init(ad: "HIGHWAY PASS",    hedef: .yol(.highwayPass)),
        .init(ad: "LIVE EVENTS",     hedef: .yol(.liveEvents)),
        .init(ad: "VIP",             hedef: .yol(.vip)),
        .init(ad: "ORDERS",          hedef: .yol(.orders)),
        .init(ad: "CLASH",           hedef: .yol(.clash)),
        .init(ad: "FIGHT ARENA",     hedef: .yol(.fightArena)),
        .init(ad: "MINERIFT",        hedef: .yol(.rift)),
        .init(ad: "BTC FALL",        hedef: .yol(.btcFall)),
        .init(ad: "SEFER",           hedef: .yol(.sefer)),
        .init(ad: "HUNT",            hedef: .yol(.hunt)),
        // TME = True Mind Engine; tek ad TRUE MIND (M1-E · E-2, notu §9 D8).
        .init(ad: "TRUE MIND",       hedef: .yol(.trueMind)),
        .init(ad: "HONEST PART",     hedef: .yol(.honestPart)),
        .init(ad: "GAMES",           hedef: .yol(.games)),
        .init(ad: "TUTORIALS",       hedef: .yol(.tutorials)),
        .init(ad: "SETTINGS",        hedef: .yol(.settings)),
        .init(ad: "NOTIFICATIONS",   hedef: .yol(.notifications)),
    ]
}

// MARK: - Sunucu kapısı (I4-K2 · 1.3 `FeatureGate` notu)

/// Sunucu bayrağına bağlı çipler — 1.3 bu girişleri bayrak kapalıyken
/// GİZLİYORDU (`SideMenuView` · `GamesHubView`; `FeatureGate`: *"istemci önce
/// açılırsa oyuncu 404 alan bir menü görür"*). SK'de ray kararı gereği çip
/// yerinde KALIR (eksiltme yasak) ama kapı kapalıyken dürüst KAPALI çizilir:
/// sönük, basılmaz, çekmecede "CLOSED" rozeti. Kapının ne okuduğu (uzak bayrak
/// ya da sunucunun `available` alanı) `SKKapiDurumu.olc`ta; burada yalnız
/// HANGİ yolun HANGİ kapıya bağlı olduğu yazar — `sk_kabuk_sozlesme_guard` Y9
/// bu tabloyu satır satır ölçer.
enum SKCipKapisi: String, CaseIterable {
    case clash
    case rift
    case fightArena
    case orders
    case highwayPass
    case liveEvents
    case vip
    /// TRAIN (TI-0) — `SK_TRAIN_ENABLED`; Lessons rayının dört çipi (plan §4 K-1).
    case train
    /// DAILY QUESTS (KARAR 61, 2026-10-08) — sunucunun `GET /quests/home`
    /// `available` alanı; ajan panelinin `SKAjanBaglam.gorevlerAcik` kapısıyla
    /// AYNI kaynak (`QuestHomeViewModel.home`). Kapalıyken çekmece satırı boş
    /// Activity'ye inmez, dürüst KAPALI çizilir.
    case gunlukGorevler

    /// Yolun kapısı; kapısız yol `nil`.
    static func kapi(_ yol: SKYol) -> SKCipKapisi? {
        switch yol {
        case .clash:       return .clash
        case .rift:        return .rift
        case .fightArena:  return .fightArena
        case .orders:      return .orders
        case .highwayPass: return .highwayPass
        case .liveEvents:  return .liveEvents
        case .vip:         return .vip
        case .trainDersler, .trainYollar, .trainUstalik, .trainIlerleme: return .train
        case .dailyQuests: return .gunlukGorevler
        default:           return nil
        }
    }

    /// Hedefin kapısı — yalnız `.yol` hedefleri kapı taşır.
    static func kapi(_ hedef: SKCipHedefi) -> SKCipKapisi? {
        if case .yol(let y) = hedef { return kapi(y) }
        return nil
    }
}
