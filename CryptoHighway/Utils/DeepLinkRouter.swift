//
//  DeepLinkRouter.swift
//  CryptoHighway
//
//  `cryptohighway://` URL ŞEMASININ SAHİBİ (TR-05, 2026-08-22).
//
//  ═══ KAPATILAN KUSUR ═══════════════════════════════════════════════════
//  Şema `Info.plist` → `CFBundleURLTypes` içinde KAYITLIYDI:
//
//      CFBundleURLName    = "app.cryptohighway"
//      CFBundleURLSchemes = ["cryptohighway"]
//
//  ama depoda `cryptohighway://` bir URL'i TÜKETEN tek bir satır yoktu:
//  `onOpenURL` sıfır isabet, `scene(_:openURLContexts:)` yok,
//  `application(_:open:options:)` yok. Sonuç sessizdi ve ölçülmesi zordu —
//  çünkü BAŞARISIZLIĞIN ŞEKLİ BAŞARININ ŞEKLİYLE AYNIYDI: linke dokunan
//  kullanıcı uygulamanın AÇILDIĞINI görüyordu. Açılış "çalıştı" izlenimi
//  veriyor, oysa link hedefine GİTMİYOR, oyuncu köke düşüyordu. Paylaşılan,
//  tıklanan, e-postaya konan her `cryptohighway://…` linki bugüne dek ölüydü.
//
//  ═══ İKİZ SÖZLÜK YAZILMADI — VAR OLAN HAT BESLENİR ═════════════════════
//  Push tarafında bu iş ZATEN çözülmüş durumda ve hattın tamamı hazır:
//
//      AppDelegate.didReceive → PushDeepLinkRouter.shared.handle(path)
//        → NotificationCenter → PushDeepLinkHost.route(path)
//        → MainFlowRouter (selectedBottomTab / pushActivity / pushPurchase …)
//
//  Bu dosya o hattın YANINA İKİNCİ bir yönlendirici KURMAZ. Yaptığı tek şey
//  URL'i hattın zaten konuştuğu dile — kanonik yol dizesine — çevirip
//  `PushDeepLinkRouter.shared.handle(_:)`e teslim etmektir. Yol → eylem
//  eşlemesi (hangi yol hangi sekmeye gider) TEK BİR YERDE, yalnızca
//  `PushDeepLinkHost.route(_:)` içinde yaşamaya devam eder.
//
//  Gerekçe `site.shell.ts`in kendi gerekçesidir: *"dört kopya kaçınılmaz
//  olarak dört farklı gerçeğe ayrışır."* Push linki `/store`u Store'a
//  götürüp URL linki başka bir yere götürseydi, bu ayrışma sessiz olurdu.
//
//  ⚠ Aşağıdaki `acceptedPaths` bir EYLEM SÖZLÜĞÜ DEĞİLDİR — hiçbir rota
//  kararı içermez; yalnızca KABUL EDİLEN SÖZ DAĞARCIĞIDIR ve tek sebebi
//  var: bilinmeyen hedefin SESSİZCE YUTULMAMASI. `PushDeepLinkHost`in
//  `default:` dalı güvenli bir no-op'tur (eski build yeni şablonda kırılmasın
//  diye — doğru karar), ama bu no-op ölçülmezse "yanlış link" ile "çalışan
//  link" yine aynı şekle sahip olur. Kümenin kopya olarak ÇÜRÜMESİNİ
//  `tools/numbers/deeplink_sahipligi_guard.py` engeller: küme ile
//  `PushDeepLinkHost.route(_:)`in `case` etiketleri EŞİT değilse nöbet
//  KIRMIZI yanar. Yani kopya mekanik olarak ayrışamaz.
//

import Foundation

enum DeepLinkRouter {

    /// `Info.plist` → `CFBundleURLTypes[CFBundleURLName == "app.cryptohighway"]`.
    /// Nöbet bu sabiti plist'teki gerçek değere karşı doğrular.
    static let scheme = "cryptohighway"

    /// KABUL EDİLEN HEDEFLER — tek gerçek kaynak `PushDeepLinkHost.route(_:)`.
    /// Sunucunun `notification-template.seed.ts` içindeki `deepLink` değerleri
    /// de birebir bu sözcüklerdir; üç yer nöbetle eşitlenir.
    static let acceptedPaths: Set<String> = [
        "/terminal",
        "/pro",
        "/lfa",
        // 🔴 SOSYAL HEDEFLER (2026-08-27) — ve bu satırlar bir NÖBETİN
        // ÇAĞRISIYLA eklendi: `PushDeepLinkHost`e iki `case` ekledim, buraya
        // eklemeyi ATLADIM ve `deeplink_sahipligi_guard` kırmızı yandı —
        // URL linki reddederken push linki çalışırdı, yani aynı hedefin İKİ
        // GERÇEĞİ olurdu. Nöbet benim testimden daha sıkıydı ve HAKLIYDI.
        "/friends",
        "/dm-inbox",
        "/activity",
        "/store",
        "/signals",
        "/market/deployments",
        // 🔴 ÖDÜL BİLDİRİMİ ÇIKMAZDI (19.4, 2026-09-10): sunucu `leaderboard_reward`
        // şablonuna `/inventory` eklemişti ("haber bir YERE götürür"); iOS sözlüğünde
        // yoktu — oyuncu dokunuyor, uygulama açılıyor, ödülü göremiyordu. Nöbet
        // (`deeplink_sahipligi_guard` R5) seed'in DATA dosyasını okumadığı için
        // kör kalmıştı; ikisi aynı turda düzeldi.
        "/inventory",
        // M3 (I4-K, 2026-09-28): davet linki INVITE & GIFT köküne iner. Üç
        // yer birlikte: bu küme · `PushDeepLinkHost` · Server seed (S4-E);
        // `deeplink_sahipligi_guard` R6 varışı da kilitler.
        "/invite",
        // TI-5 (2026-10-08): Train LESSONS köküne iner (`cryptohighway://train`).
        // Sunucu Train bildirimi bugün `deepLink` YAZMIYOR (`bildir()` çağrıları
        // alanı boş bırakır; ölçüm `IOS/DURUM.md` › TI-5) — yol URL'le ve
        // üretici doğunca push'la aynı yere gider; nöbet R7 üreticiyi sayar.
        "/train",
    ]

    /// Bir URL'in başına gelebilecek HER SONUÇ — `Void` dönen bir işleyici
    /// "gitti mi, yutuldu mu" sorusunu cevapsız bırakırdı. Çağıran taraf
    /// (SceneDelegate bağlama kalemi) bu değere bakarak karar verebilir.
    enum Outcome: Equatable {
        /// Yol tanındı ve mevcut hatta teslim edildi.
        case routed(String)
        /// Şema bizim ama hedef sözlükte yok — YUTULMADI, kaydedildi.
        case unknownTarget(String)
        /// Başka bir SDK'nın şeması (ör. GoogleSignIn ters-client-ID).
        case foreignScheme(String)
        /// Şema bizim ama hedef boş/çözümlenemedi (`cryptohighway://`).
        case malformed
    }

    // ══ SAF ÇEVİRİ ════════════════════════════════════════════════════════

    /// URL → kanonik yol dizesi. YAN ETKİSİ YOKTUR, bu yüzden testten
    /// doğrudan çağrılabilir ve nöbet davranışı statik okuyabilir.
    ///
    /// İki yazım da aynı yere çıkar (link üreten her yüzeyi tek biçime
    /// zorlamak sahada tutmaz):
    ///     `cryptohighway://lfa`                → "/lfa"
    ///     `cryptohighway:///lfa`               → "/lfa"
    ///     `cryptohighway://market/deployments` → "/market/deployments"
    ///     `cryptohighway://store/`             → "/store"   (sondaki / atılır)
    ///
    /// ⚠ `lowercased()` BİLEREK locale'siz çağrılır. Bu depo tam da bunun
    /// bedelini ödedi: kayıt hunisinde büyük harfli e-posta, Türkçe locale'de
    /// `I → ı` dönüşümüyle kullanıcıları kesiyordu. `lowercased()` Unicode
    /// varsayılan eşlemesidir (locale'e bağlı DEĞİL); `lowercased(with:)`
    /// olsaydı `cryptohighway://LFA` Türkçe cihazda "/lfa"ya inmez, sessizce
    /// bilinmeyen hedefe düşerdi.
    static func normalize(_ url: URL) -> String? {
        guard let comps = URLComponents(url: url, resolvingAgainstBaseURL: false),
              comps.scheme?.lowercased() == scheme
        else { return nil }

        // `host` ve `path` birleşir: authority'siz (`:///lfa`) ve
        // authority'li (`://lfa`) iki yazım tek yola iner.
        let host = comps.host ?? ""
        var raw = host.isEmpty ? comps.path : "/" + host + comps.path

        // Sondaki eğik çizgi(ler) atılır — "/store/" ile "/store" aynı hedef.
        while raw.count > 1, raw.hasSuffix("/") { raw.removeLast() }

        let path = raw.lowercased()
        guard !path.isEmpty, path != "/" else { return nil }
        return path
    }

    // ══ TESLİM ════════════════════════════════════════════════════════════

    /// URL'i mevcut deep-link hattına teslim eder.
    ///
    /// `@MainActor` çünkü `PushDeepLinkRouter` `@MainActor`dır ve teslim
    /// `NotificationCenter.post` tetikler. Soğuk açılışta host henüz mount
    /// olmamışsa yol `pendingPath`te bekler — bu, hattın ZATEN sahip olduğu
    /// davranıştır, burada yeniden kurulmaz.
    @MainActor
    @discardableResult
    static func handle(_ url: URL) -> Outcome {
        guard let incoming = url.scheme?.lowercased() else { return .malformed }

        // Bize ait olmayan şemaya DOKUNULMAZ. GoogleSignIn'in ters-client-ID
        // şeması da plist'te kayıtlıdır; onu tüketmek OAuth dönüşünü bozardı.
        guard incoming == scheme else { return .foreignScheme(incoming) }

        guard let path = normalize(url) else {
            recordUnhandled("<malformed>")
            return .malformed
        }

        guard acceptedPaths.contains(path) else {
            // 🔴 SESSİZ YUTMA YOK. Bu dal, "link paylaşıldı ama uygulama
            // hiçbir yere gitmedi" vakasının TEK görünür izidir.
            recordUnhandled(path)
            return .unknownTarget(path)
        }

        PushDeepLinkRouter.shared.handle(path)
        return .routed(path)
    }

    // ══ BİLİNMEYEN HEDEFİN İZİ ════════════════════════════════════════════
    //
    // ⚠ NEDEN TELEMETRİ DEĞİL, YEREL SAYAÇ (2026-08-22 ölçümü):
    // İki telemetri hattının İKİSİ DE bu kalemde kapalıydı.
    //   · `FunnelTelemetry` — olay adı KAPALI `FunnelEvent` enum'undan gelir;
    //     yeni ölçüm noktası o dosyaya `case` eklemeyi gerektirir.
    //   · `AnalyticsManager.track` — serbest ad alır AMA sunucunun
    //     `ALLOWED_EVENTS` defteri BEYAZ LİSTEDİR ve defterde olmayan ad 400
    //     yiyip SESSİZCE DÜŞER (`olay_taksonomi_guard.py` R5). Üstelik o hat
    //     auth'a bağlıdır; deep-link ise tipik olarak SOĞUK AÇILIŞTA,
    //     auth'tan ÖNCE gelir — yani yazılsa bile yapısal olarak görünmezdi.
    // Kaydı ağa çıkarmak bu iki dosyayı da değiştirmeyi gerektirir; ikisi de
    // bu kalemin dosya listesinde değildir (bkz. `engel`). Bu yüzden iz
    // ŞİMDİLİK YEREL ve DAYANIKLIDIR: kaybolmaz, bir sonraki oturumda
    // telemetriye bağlanacak yeri hazır bekler. Yerel sayaç ağ ölçümünün
    // yerini TUTMAZ — ama sessiz `break`ten kesinlikle iyidir.

    private enum Key {
        static let count = "deeplink.unhandled.count"
        static let last = "deeplink.unhandled.last"
        static let lastAt = "deeplink.unhandled.lastAt"
    }

    /// Kaç bilinmeyen hedef geldi (kurulum ömrü boyunca).
    static var unhandledCount: Int { UserDefaults.standard.integer(forKey: Key.count) }
    /// En son hangi hedef düştü.
    static var lastUnhandledTarget: String? { UserDefaults.standard.string(forKey: Key.last) }

    private static func recordUnhandled(_ target: String) {
        let d = UserDefaults.standard
        d.set(d.integer(forKey: Key.count) + 1, forKey: Key.count)
        d.set(isSafeToRecord(target) ? target : "<unsafe>", forKey: Key.last)
        d.set(Date().timeIntervalSince1970, forKey: Key.lastAt)

        #if DEBUG
        print("🔗 DeepLinkRouter: SAHİPSİZ HEDEF '\(target)' — kabul edilenler \(acceptedPaths.sorted())")
        #endif
    }

    /// Hedef dizesi bir URL'den gelir; yani DIŞ GİRDİDİR ve saldırgan onu
    /// istediği gibi doldurabilir (`cryptohighway://<e-posta>`). Kayıt yerel
    /// kalsa bile ham dış girdiyi diske yazmak, yarın biri bu alanı
    /// telemetriye bağladığında gizlilik sözleşmesini sessizce delerdi.
    /// `AuthTelemetry` kanonu uygulanır: kapı TEMİZLEMEZ — KABUL EDER ya da
    /// REDDEDER (bir e-postayı kırpmak onu hâlâ okunabilir bırakır).
    private static func isSafeToRecord(_ s: String) -> Bool {
        // ⚠ `allSatisfy` BOŞ dizide `true` döner — `all([])` tuzağı.
        // Boşluk kontrolü önce gelir, yoksa boş dize "güvenli" sayılırdı.
        guard !s.isEmpty, s.count <= 40 else { return false }
        let allowed = Set("abcdefghijklmnopqrstuvwxyz0123456789/_-<>")
        return s.allSatisfy { allowed.contains($0) }
    }
}
