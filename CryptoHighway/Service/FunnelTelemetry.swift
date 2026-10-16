//
//  FunnelTelemetry.swift
//  CryptoHighway
//
//  İLK OTURUM GÖRÜNÜRLÜĞÜ — İLERLEME OLAYLARI. ANONİM, DAYANIKLI, ÖN-AUTH.
//
//  NEDEN VAR: 2026-08-06 — Build 1.2 (228) TestFlight'a çıktı ve testçiler
//  girmek üzere. Bugün elimizde YALNIZ `AuthTelemetry` var; o da yalnız
//  BAŞARISIZLIĞI (auth_fail) raporluyor. Yani şu dört sorunun hiçbirinin
//  cevabı yok:
//      · kaç kişi uygulamayı açtı → kaç kişi oyuna ulaştı
//      · ilk oturumda nerede bıraktı
//      · uygulama çöktü mü / temiz kapandı mı
//      · oyunu bir kez bile oynadı mı
//  `AnalyticsManager` bunları YAPISAL OLARAK göremez: buffer'ı yalnız bellekte
//  (uygulama öldürülürse ilk oturumun tamamı buharlaşır) ve flush() Firebase
//  token'ı zorunlu koşar (auth'a ulaşamamış kullanıcıdan hiç veri gelmez).
//  Bu dosya o iki kilidi olmayan İKİNCİ bir hat kurar: hata değil, İLERLEME.
//
//  KANAL: POST /logs/error — `AuthTelemetry` ile BİREBİR aynı public uç,
//  aynı `.strict()` şema (ui-log.schema.ts), aynı zarf. Token İSTEMEZ,
//  Authorization header'ı TAŞIMAZ. Kanıtlanmış desenin genişletilmesidir;
//  yeni uç, yeni bağımlılık, üçüncü taraf SDK YOKTUR.
//
//  NEDEN AYRI SINIF (AuthTelemetry'ye eklenmedi): kuyruk tavanları. auth_fail
//  nadir ve pahalıdır (bir kayıt kaybı = görünmeyen bir kayıt hatası);
//  ilerleme olayları sıktır (~15-20/oturum). Tek kuyrukta paylaşsalardı huni
//  trafiği ilk auth hatasını kuyruktan atardı. İki kuyruk, iki tavan, tek
//  gönderim deseni. Gizlilik kapısı (`AuthTelemetry.acceptToken`), install_id
//  ve zarf biçimi ORTAK — tek gerçek kaynak korunur.
//
//  ────────────────────────────────────────────────────────────────────────
//  GİZLİLİK SÖZLEŞMESİ — DEĞİŞMEZ (AuthTelemetry ile aynı sözleşme)
//
//  GÖNDERİLİR : kapalı sözlükten gelen olay adı (FunnelEvent enum'u), huni
//               adım indeksi/sayacı, ekran/tur adı, oturum içi geçen saniye,
//               açılış sırası (kaçıncı açılış), app sürümü + build,
//               iOS sürümü, dil, çevrimiçi/çevrimdışı, süreç-ömrü oturum
//               kimliği (sid), anonim kurulum kimliği (install_id).
//
//  GÖNDERİLMEZ: e-posta, şifre, kullanıcı adı, isim, doğum tarihi, avatar
//               URL'i, Firebase uid, ID token, OTP kodu, reset token, sunucu
//               ham gövdesi, hata mesajı metni, çöküş "reason" metni,
//               yığın izi, IDFA/IDFV, konum, kişiler, cihaz seri/model
//               kimliği, P1X/Gold bakiyesi, satın alma tutarı.
//
//  `userId` alanı BİLEREK hiç yazılmaz ve istek Authorization header'ı
//  TAŞIMAZ → sunucuda da uid null kalır (ui-log.service.ts:19). Kayıt
//  tamamen anonimdir; kişiye bağlanamaz.
//
//  Olay ADI serbest metin DEĞİLDİR: `FunnelEvent` kapalı enum'undan gelir.
//  Yeni bir ölçüm noktası açmak bu dosyaya bir `case` eklemeyi gerektirir —
//  "kazara kullanıcı verisi olay adına sızdı" sınıfı yapısal olarak imkânsız.
//  props anahtar/değerleri `AuthTelemetry.acceptToken` kapısından geçer:
//  kapı TEMİZLEMEZ, KABUL EDER ya da REDDEDER (bir e-postayı temizlemek onu
//  hâlâ okunabilir bırakır).
//
//  Beyan uyumu: PrivacyInfo.xcprivacy — NSPrivacyCollectedDataTypeOther-
//  DiagnosticData (Linked: false) + NSPrivacyCollectedDataTypeDeviceID
//  (install_id) + NSPrivacyCollectedDataTypeProductInteraction. Üçü de ZATEN
//  beyanlı; bu hat yeni bir veri TİPİ eklemez, mevcut tiplerin kapsamını
//  genişletir ve beyan yorumları buna göre güncellenmiştir. Süre ölçümü
//  `ProcessInfo.systemUptime` iledir → NSPrivacyAccessedAPICategorySystem-
//  BootTime / 35F9.1 zaten beyanlı ("uygulama içinde gerçekleşen olaylar
//  arasında geçen süreyi ölçmek"). Kuyruk UserDefaults'tadır → CA92.1
//  zaten beyanlı. Politika metinleri (legal.route.ts EN+TR,
//  privacy-policy.html, PrivacyPolicySheet EN+TR) aynı değişiklikte
//  güncellenmiştir.
//  ────────────────────────────────────────────────────────────────────────
//
//  PERFORMANS: `emit` ana thread'de YALNIZ bir sözlük kopyası + bir uptime
//  okuması yapar; zarf üretimi, disk yazımı ve ağ .utility qos'lu özel bir
//  kuyrukta olur. Oyun döngüsüne temas YOKTUR: tap yolunda olay yayınlanmaz
//  (`noteCoreAction` tek Int artırımı + tek Bool karşılaştırmasıdır, disk
//  okuması yoktur). LFA sayı/oran/formül/eşik/süresine SIFIR dokunuş.
//
//  DAYANIKLILIK: rapor önce diske (UserDefaults) yazılır, sonra gönderilir;
//  gönderilemezse kuyrukta kalır — uygulama öldürülse bile bir sonraki
//  açılışta gider. 5xx ve 429 tekrar denenir (429 = "sonra dene", "düşür"
//  değil); 4xx (şema hatası) kuyruktan düşer, yoksa sonsuza kadar takılır.
//  Ölçümün KENDİ hatası asla raporlanmaz (özyineleme yasağı).
//

import Foundation
import UIKit
import Darwin

/// Huni olaylarının KAPALI sözlüğü. Adlar backend regex'iyle uyumludur
/// (`/^[a-z][a-z0-9_]*$/`). İsimlendirme kuralı: `coachmark_step_3` gibi
/// türetilmiş ad ÜRETİLMEZ — `coachmark_step` + `props["ix"] = "3"`.
enum FunnelEvent: String {
    // Huninin girişi — auth'tan ÖNCE, AppDelegate'te.
    case appLaunch = "app_launch"
    // Oturum bütünlüğü.
    case uncleanShutdown = "unclean_shutdown"
    case uncaughtException = "uncaught_exception"
    // Auth hunisinin PAYDASI (auth_fail zaten AuthTelemetry'de).
    case authStep = "auth_step"
    // İlk oturumun okuma yükü.
    case disclaimerView = "disclaimer_view"
    case disclaimerAccept = "disclaimer_accept"
    case onboardingPageView = "onboarding_page_view"
    case onboardingDone = "onboarding_done"
    // Huninin çıkışı.
    case reachedGame = "reached_game"
    // Rehberli tur.
    case coachmarkStep = "coachmark_step"
    case coachmarkDone = "coachmark_done"
    // Oyunun kalbi.
    case lfaSessionStart = "lfa_session_start"
    case lfaSessionEnd = "lfa_session_end"
    case firstCoreAction = "first_core_action"
    // İ-12 — iki ilk-oturum töreninin görülme oranı (k: dojo|founder).
    case ceremonyShown = "ceremony_shown"
    /// 🔴 2026-08-16 — `unclean_shutdown` NEDENİ. Ölçüm şunu gösterdi:
    /// gerçek kurulumlarda 97 ölüm / 139 açılış = **%70**, bazı cihazlarda
    /// %95. Ama `unclean_shutdown` yalnız "ön planda öldü" der, NEDEN
    /// öldüğünü söylemez — ve `uncaught_exception` sıfır olduğu için ObjC
    /// istisnası da değil. Yani en büyük kayıp kalemi görünür AMA teşhis
    /// edilemez durumdaydı. Bu olay Apple'ın kendi MetricKit tanısını
    /// taşır: sinyal / istisna tipi / OOM. Üçüncü-parti SDK YOK — gizlilik
    /// sayfası taahhüdü korunur.
    case crashDiagnostic = "crash_diagnostic"
    /// 🔴 2026-08-16 — OOM HİPOTEZİNİN ÖLÇÜSÜ. iOS bir uygulamayı belleği
    /// bitmeden ÖNCE uyarır; uyarı gelip ardından ölüm geliyorsa sebep
    /// tartışmasız jetsam'dır. MetricKit ve TestFlight çökme raporlarının
    /// İKİSİ DE kullanıcının "geliştiricilerle paylaş" iznine bağlıdır ve
    /// çoğu kullanıcı onu açmaz — bu olay İZNE BAĞLI DEĞİLDİR.
    case memoryWarning = "memory_warning"
    /// MetricKit `MXAppExitMetric` — ön/arka plan çıkışlarının SEBEBE göre
    /// birikimli sayıları (bellek sınırı · baskı · watchdog · anormal · bad
    /// access · illegal · normal). OOM'un dürüst sayacı; günde bir teslim.
    /// Kapalı küme, yalnız sayılar (`CrashDiagnostics.didReceive([MXMetricPayload])`).
    case appExit = "app_exit"

    /// 🔴 TABAN FPS/HITCH ÖRNEĞİ — TALEP-05'in cihaz yarısı (2026-08-24).
    ///
    /// Kural yazılıydı ve ALETİ YOKTU: `karne/perf-taban-2026-08-22/OLCUM.md`
    /// bugüne dek `OLCULEMEDI` ile duruyordu, çünkü ölçüm "birinin telefonda
    /// HUD'a bakıp sayıyı yazması"na bağlıydı — ve o adım 479 commit boyunca
    /// hiç gelmedi. Sessizliğin sebebi ölçümün zor olması değil, ÖLÇÜMÜN
    /// KENDİSİNİ TAŞIYAN BİR YOL OLMAMASIYDI.
    ///
    /// Artık HUD açıkken taban kendiliğinden prod'a düşer: oyuncunun yaptığı
    /// tek şey oynamaktır. props: `minFps` · `hitchMsPerSec` · `windows`.
    /// ⚠ Isınma penceresi hariç en az 60 pencere (~30 sn) görülmeden
    /// gönderilmez — kısa bir seansın "min"i oyunu değil aleti ölçer.
    case perfSample = "perf_sample"
    /// 🔴 2026-08-17 — DÖNÜŞ KARTININ TETİK ORANI (plan §2B).
    ///
    /// `DojoReturnCardHost.tryPresent()` içinde HİÇBİR telemetri yoktu:
    /// kart aday mı oldu, neden düştü, gösterildi mi, kabul edildi mi —
    /// hiçbiri bilinmiyordu. Ve Reforge Trial'ın aksine bu **sunucudan
    /// TÜRETİLEMEZ**: karar tamamen istemcide, `@AppStorage("lfaLastChainTs")`
    /// ve tören dışlama bayraklarından veriliyor. Türetilemeyen tek şey için
    /// olay eklenir — türetilebilene eklenmez (trial'da eklenmedi).
    ///
    /// `k` KAPALI sözlüktür (AuthTelemetry kanonu — serbest metin ASLA):
    ///   `candidate`   — kart adaylığı doğdu (dönüş algılandı)
    ///   `in_dojo`     — oyuncu ZATEN dōjō'da → aday DÜŞÜRÜLDÜ (davet gereksiz)
    ///   `busy`        — tören/disclaimer meşgul → retry kuyruğuna alındı
    ///   `shown`       — kart GERÇEKTEN görüldü
    ///   `enter`       — oyuncu dōjō'ya girdi (kartın işini yaptığı an)
    ///   `dismiss`     — kapatıldı
    ///
    /// "Tetik oranı" = `shown / candidate`. Kartın DEĞERİ ise `enter / shown`.
    /// İkisi ayrı sorudur ve tek sayıya sıkıştırılmaz.
    case dojoReturn = "dojo_return"
    /// 🔴 2026-08-22 — MİSAFİR ÖDEME DUVARININ HUNİSİ (PK-surec-09).
    ///
    /// KUSUR NEYDİ. Misafir duvarı köprüsü (`.presentAccountLink` →
    /// `AccountLinkBridge` → `LinkAccountSheet`) BUGÜN indi ve "misafir→kalıcı
    /// dönüşüm **0/14**" kaybını kapattığı İDDİA edildi. Ama köprünün hiçbir
    /// noktasında ölçüm yoktu: duvar kaç kez gösterildi, kaç kişi bağlamaya
    /// başladı, kaç kişi bitirdi — üçü de bilinmiyordu. Yani düzeltmenin İŞE
    /// YARADIĞI ile HİÇ İNMEMİŞ OLDUĞU birbirinden AYIRT EDİLEMİYORDU: iki
    /// durumda da ölçü 0'dır ([[feedback-vakum-basari]] — aracın BAŞARISIZLIĞI
    /// başarısıyla aynı şekle sahiptir).
    ///
    /// NEDEN BU HAT — `AnalyticsManager` DEĞİL. Olay MİSAFİR kullanıcıda
    /// atılır. `AnalyticsManager.flush()` Firebase token'ı ZORUNLU koşar ve
    /// `/analytics/events` ucu `req.user.uid` ister → misafirde olay 401'e
    /// düşer ve SESSİZCE kaybolurdu. Yani ölçmek için eklenen satır, ölçmesi
    /// gereken TAM KİTLEDE boş dönerdi — vakumun ta kendisi. Bu dosyanın hattı
    /// `/logs/error` (public, token İSTEMEZ) üzerinden gider ve diske
    /// kuyruklanır: misafir oturumunu da uygulama ölümünü de atlatır.
    ///
    /// `source` KAPALI sözlüktür (AuthTelemetry kanonu — serbest metin ASLA):
    ///   `purchase_alert` — para yüzeyinin arıza kartındaki bağlama aksiyonu
    ///   `iap_manager`    — `misafirDuvariniAc` kapısı (Caravan/Founder rayları)
    ///   `daily_return`   — günlük ödül claim'i
    ///   `quest_home`     — Quest claim'i
    ///   `unknown`        — etiketsiz post; ölçü SUSMAZ, "bilmiyorum" der
    ///
    /// Huni: `guest_wall_shown` → `account_link_start` → `account_link_done`.
    /// Duvarın İKNA gücü `start / shown`; DÖNÜŞÜM ise `done / shown`. İkisi
    /// ayrı sorudur ve tek sayıya sıkıştırılmaz (`dojoReturn` ile aynı doktrin).
    ///
    /// ⚠ OKUMA UYARISI — `start / shown` 1.0'I AŞABİLİR, VE BU BİR HATA DEĞİL.
    /// `LinkAccountSheet` İKİ yerden sunuluyor: `AccountLinkBridge` (duvar
    /// yolu, `source` etiketli) ve `AccountInfo.swift` (oyuncunun KENDİ
    /// isteğiyle Profil'den açtığı yol — duvar hiç görünmez). İkincisi
    /// `source: "unknown"` taşır. Yani oran okunurken payda DUVAR yolundan,
    /// pay ise İKİ yoldan gelir. Dürüst okuma `source != "unknown"` süzgeciyle
    /// yapılır; süzgeçsiz oran duvarı olduğundan ikna edici gösterir.
    /// (`AccountInfo` bu turda BAŞKA ellerdeydi; etiketi geçirmek ayrı kalem.)
    ///
    /// ⚠ SAYIM NOKTASI TEKTİR. Olay DÖRT post noktasının hiçbirinde basılmaz;
    /// `AccountLinkBridge`in TEK dinleyicisinde ve yalnız sunumu FİİLEN
    /// doğuran false→true geçişinde basılır. Dörde dağıtılsaydı tek duvar
    /// gösterimi 2-4 kez sayılır ve dönüşümün PAYDASI şişerdi — düzeltmeyi
    /// başarısız gösteren bir ölçü, ölçmemekten daha kötüdür.
    case guestWallShown = "guest_wall_shown"
    case accountLinkStart = "account_link_start"
    case accountLinkDone = "account_link_done"
    /// F11.7 (2026-09-04) — Profil'deki "koltuğunu saydır" paylaşım satırına
    /// dokunuş. Uygulama içi ön kayıt FORMU bilerek yok (SKILL: harcama);
    /// kurulum getiren istemci paylaşım bağlantısıdır (`?ref=share-ios` →
    /// web formu → doğrulama → PREREG koltuk). props: `source` (yüzey).
    case seatShareTap = "seat_share_tap"
    /// 20.33 — cihazda hesap değişti, önceki hesabın yerel izleri silindi.
    /// props: `wiped` (silinen anahtar sayısı). uid GÖNDERİLMEZ.
    case accountSwitch = "account_switch"
    /// 18.3 (2026-09-07) — oyuncu "Aboneliği Yönet" kapısına dokundu (Apple'ın
    /// abonelik sayfasına gider: iptal · plan değiştirme · geri yükleme).
    ///
    /// 🔴 NİYE ÖLÇÜLÜYOR: bu dokunuş bir CHURN SİNYALİDİR ve bugüne dek
    /// hiçbir yere yazılmıyordu — "kimse iptal etmeye kalkmadı" ile "herkes
    /// kalktı ve gitti" aynı şekle sahipti. Ölçmek iptali engellemek için
    /// değil, sebebini SORABİLMEK içindir. Kapı ASLA zorlaştırılmaz
    /// (karanlık desen yasağı): ölçüm dokunuşun ARDINDAN gelir, önüne değil.
    ///
    /// props: `opened` (Apple sayfası gerçekten açıldı mı — "tıkladı ama
    /// hiçbir şey olmadı" ayrı bir arızadır ve ayrı sayılır).
    case manageSubscriptionTap = "manage_subscription_tap"
    /// 🔴 DERSLER KARAR 19 (2026-09-27) — PARA YOLUNUN AKIBET SAYIMI.
    ///
    /// `restore_outcome`: oyuncu Restore'a bastı; props `outcome` (restored ·
    /// nothing · sync_failed · owned_elsewhere · delivery_failed · unverified)
    /// + `delivered` `failed` `unverified` `owned_elsewhere` `sync_ok`. Eskiden
    /// `.failed/.unverified` sayılmıyor ve oyuncu "bekleyen yok" okuyordu; bu
    /// olay o ayrımı SUNUCUDA da görünür kılar (bozuk hâl başarı gibi görünmez).
    case restoreOutcome = "restore_outcome"
    /// Açılış/öne geliş taraması ödenmiş işlemi teslim etti — SESSİZ DEĞİL:
    /// tost + yerel defter + bu satır. props `trigger` (launch · foreground), `count`.
    case unfinishedDelivered = "unfinished_delivered"
    /// Aynı tarama teslim EDEMEDİ. props `trigger`, `failed`, `unverified`,
    /// `owned_elsewhere`. Sayı 0 değilse ödenmiş bir şey hâlâ bekliyor demektir.
    case unfinishedNotDelivered = "unfinished_not_delivered"
    /// 🔴 DENETİM IAP-RESTORE F6 (2026-09-28): açılış/öne geliş taraması HER
    /// SEFERİNDE bir satır bırakır — 0 çıksa da. TF 2008'de "yerel StoreKit
    /// deposu boş muydu" sorusu tahmindi, çünkü boş tarama hiç yazılmıyordu:
    /// "taradım, yok" ile "hiç taramadım" aynı şekle sahipti. props `trigger`,
    /// `n` (görülen işlem), `delivered` `already` `failed` `unverified` `owned_elsewhere`.
    case unfinishedScan = "unfinished_scan"
    /// 🔴 2026-09-10 — GEZİNTİ GÖZLEMİ (TALEP-56'nın ölçüm aleti).
    ///
    /// Reader: *"main navigatoru ve side menüyü öyle bir ayarlasın ki en
    /// bilmeyen anlamayanın bile anlayabileceği…"* — ölçütü bir GÖZLEM ister
    /// (hangi sekmede kayboluyorlar, hangi satıra hiç basmıyorlar) ve o
    /// gözlem bugüne dek YOKTU; kalem bu yüzden PARK-ARAC'taydı. Yeniden
    /// tasarım ancak sayıyla açılır: hangi kapıya kaç kez basıldı, bir
    /// kapıdan kaç saniye sonra başka kapıya kaçıldı.
    ///
    /// props (KAPALI sözlük — serbest metin ASLA):
    ///   `kaynak` — `tabbar` · `menu`
    ///   `hedef`  — tabbar: `BottomTab.rawValue` (streak · lfa · main · pro …)
    ///              menu: satırın SF Symbol adı (`bell` · `bag` …) — satır
    ///              başlığı DEĞİL (başlık dil taşır, ikon adı taşımaz)
    ///   `sn`     — bir önceki gezinti dokunuşundan bu yana geçen saniye
    ///              (0-3600, tam sayı; 3 sn altı "kaçış" sinyalidir)
    /// Kilitli satır (isLocked) SAYILMAZ — o bir gezinti değil bir duvardır.
    case navTap = "nav_tap"

    /// PARA OLAYI — kuyruk taşmasında KORUNUR ve gönderimde ÖNE alınır
    /// (DENETİM IAP-RESTORE F4). Restore sonucu ve teslim sayımı, ekran
    /// gezintisiyle aynı kuyruğu paylaşır; 60'lık tavanda en eski satır
    /// atılırken bunlar atılmaz. Kapalı küme: yeni bir para olayı buraya
    /// eklenmezse sıradan sayılır — nöbet dört adı sayar.
    var paraOlayi: Bool {
        switch self {
        case .restoreOutcome, .unfinishedDelivered, .unfinishedNotDelivered, .unfinishedScan:
            return true
        default:
            return false
        }
    }
}

/// Sürecin ANLIK bellek durumu. İki sayı da tek bir syscall'dır (µs);
/// `emit` seyrek çağrılır (tap yolunda DEĞİL), 120 Hz bütçesine etkisi yok.
extension FunnelTelemetry {
    /// Derleme zamanı gerçeği — çalışma zamanı tahmini DEĞİL.
    ///
    /// ⚠ TEK KAYNAK `AuthTelemetry`DİR (2026-08-21). Bu iki sabit burada
    /// TANIMLIYKEN yalnız TEK bir meta bloğunda kullanılıyordu; diğer iki
    /// gönderim yolu (çökme yolu `enqueueSynchronously` ve `AuthTelemetry`)
    /// bayrağı hiç koymuyordu. Sonucu prod'da ölçüldü: bayrak build 246'da
    /// doğduğu hâlde 246-250 arasında **340 satır** bayraksız gitti ve sunucu
    /// tarafında aktivasyon oranının paydasının **%83'ü** sınıflandırılamaz
    /// hâle geldi.
    ///
    /// Kopya SİLİNMEDİ, DELEGE edildi: ikinci bir tanım ikinci bir gerçek
    /// üretir ve zamanla kayar. Bir gün biri `FunnelTelemetry.isSimulator`
    /// yazarsa artık aynı cevabı alır.
    static var isDebugBuild: Bool { AuthTelemetry.isDebugBuild }
    static var isSimulator: Bool { AuthTelemetry.isSimulator }
}

enum MemoryProbe {
    /// Jetsam'a kalan pay — iOS'un uygulamaya söylediği GERÇEK bütçe (MB).
    /// OOM'un tek dürüst ölçüsü budur: "ne kadar kullandım" değil,
    /// "ne kadar KALDI".
    static var availableMB: Int {
        // ⚠ SİMÜLATÖRDE BU API 0 DÖNER (belgelenmiş davranış) — ve ham 0,
        // bir grafikte "BELLEK BİTTİ" diye okunur. İki tamamen farklı durum
        // aynı sayıya düşerse ölçü yalan söyler.
        //
        // Ölçüldü (2026-08-17): gerçek cihazda 176 örnek, en düşük free
        // **3162 MB**; simülatörde 5 örnek, hepsi **0**. Yani sıfırların
        // tamamı simülatördü ve OOM hipotezi bu veriyle ÇÜRÜDÜ
        // (`memory_warning` de 24 saatte SIFIR).
        //
        // Belirsizlik `0` ile değil `-1` (= ÖLÇÜLEMEDİ) ile işaretlenir.
        #if targetEnvironment(simulator)
        return -1
        #else
        return Int(os_proc_available_memory() / (1024 * 1024))
        #endif
    }

    /// Fiziksel ayak izi (MB) — Xcode'un "Memory" göstergesiyle aynı sayı.
    static var footprintMB: Int {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size) / 4
        let kr = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count)
            }
        }
        guard kr == KERN_SUCCESS else { return -1 }
        return Int(info.phys_footprint / (1024 * 1024))
    }
}

/// Auth adımının SONUCU. `fail` burada YOKTUR — başarısızlık zaten
/// `AuthTelemetry.report` ile hata koduyla birlikte gider. Buradaki iki
/// değer o sayının PAYDASIDIR: payda olmadan "12 hata" anlamsızdır.
///
/// `blocked` (T0-8): adım hatasız tamamlandı ama huni BİLEREK durduruldu —
/// kayıtlı e-posta signup kodu isteyince kapı "hesabın var, giriş yap" dedi.
/// Bu ne hata ne başarı; kapının kaç kişiyi Login'e çevirdiğinin sayısıdır.
enum AuthOutcome: String {
    case enter
    case ok
    case blocked
    /// Oyuncunun KENDİ kararı — sheet'i kapattı. Arıza değildir ama ÖLÇÜLMELİDİR:
    /// vazgeçen oyuncuyla düşen giriş aynı sayıya düşerse ikisi de görünmez olur.
    case cancel
    /// Giriş DÜŞTÜ. 2026-09-11 ölçümüne kadar bu sonuç YOKTU ve başarısız her
    /// giriş huniden sessizce siliniyordu: `oauth` 129 `enter` / 0 `ok` görünüyor,
    /// 121 hata AYRI bir kanalda yaşıyordu ve ikisi eşleşmiyordu.
    case fail
}

final class FunnelTelemetry {
    static let shared = FunnelTelemetry()

    // MARK: - Sabitler

    private static let path = "/logs/error"
    private static let queueKey = "chw.funnelTelemetry.pending"
    private static let sessionOpenKey = "chw.funnel.sessionOpen"
    private static let lastStageKey = "chw.funnel.lastStage"
    private static let sessionBuildKey = "chw.funnel.sessionBuild"
    private static let launchCountKey = "chw.funnel.launchCount"
    private static let firstCoreActionKey = "chw.funnel.firstCoreActionDone"

    /// auth_fail kuyruğundan (20) daha geniş: ilk oturum ~15-20 olay üretir ve
    /// tamamı çevrimdışıyken birikebilmeli.
    private static let maxQueued = 60
    /// 🔴 DENETİM IAP-RESTORE F2+F3 (2026-09-28). Eskiden `maxPerSession = 120`
    /// SÜREÇ ÖMRÜ boyunca sayıyordu: 08:25'te açılan süreç 16:20'de tavana
    /// dayanmış, Restore sonuçları 11 dakika kuyrukta susmuştu; yeniden
    /// açılışta 30 satır aynı saniyede gidip sunucunun dakikalık cihaz
    /// kovasına (30) çarptı — 31.'si 429. Şimdi iki sınır, ikisi de KAYAN:
    ///   · 10 dakikada en çok 120 (kaçak çağrı noktası ağı dövemesin —
    ///     paylaşımlı IP kalkanı app.ts networkShieldLimiter — ama uzun açık
    ///     süreç bir daha SUSMAZ, pencere kayar),
    ///   · ardışık iki gönderim arası ≥ 3 sn → dakikada ≤ 20; Auth hattının
    ///     6 sn'siyle toplam 30 = sunucu cihaz tavanı. Kural ve tablosu
    ///     `TelemetriKurallari.swift` (nöbet swiftc ile koşturur).
    private static let gonderimPencere: TimeInterval = 600
    private static let gonderimTavan = 120
    private static let gonderimAralik: TimeInterval = 3
    /// Ağ reddettiğinde (429/5xx) tekrar denemeden önceki sessiz süre.
    private static let retryBackoff: TimeInterval = 30

    // MARK: - Durum

    private let worker = DispatchQueue(label: "app.cryptohighway.funnelTelemetry", qos: .utility)
    private let defaults = UserDefaults.standard

    // worker üzerinde yaşar
    private var gonderimKurali = TelemetriGonderimKurali(
        pencere: FunnelTelemetry.gonderimPencere,
        tavan: FunnelTelemetry.gonderimTavan,
        aralik: FunnelTelemetry.gonderimAralik)
    private var isFlushing = false
    private var nextRetryAt: TimeInterval = 0
    /// Bekleme süresi için kurulmuş bir yeniden-deneme var mı (ikinci kurulmasın).
    private var bosaltmaKuruldu = false
    private var dedupeSeen: Set<String> = []

    // ana thread üzerinde yaşar (tap yolu + view lifecycle)
    private static var coreActionCount: Int = 0
    private static var lfaSessionBaseActions: Int = 0
    private static var lfaSessionStartedAt: TimeInterval?
    private static var firstCoreActionDone = false
    private static var previousExceptionHandler:
        (@convention(c) (NSException) -> Void)?

    /// Süreç ömrü boyunca sabit. Sunucuda aynı oturumun olaylarını bir araya
    /// getirmeye yarar; kalıcı DEĞİLDİR, kişiye bağlanamaz.
    private let sid = String(UUID().uuidString.prefix(8))
    private let processStart = ProcessInfo.processInfo.systemUptime
    private var launchNo = 0
    private var lifecycleObserved = false

    private init() {}

    // MARK: - Zarf

    /// `.strict()` şemasıyla BİREBİR (ui-log.schema.ts). `stack`, `url` ve
    /// `userId` BİLEREK yok.
    private struct Envelope: Codable {
        let message: String
        let appVersion: String?
        let locale: String?
        let userAgent: String?
        let meta: [String: String]
    }

    // MARK: - Oturum yaşam döngüsü

    /// AppDelegate `didFinishLaunchingWithOptions` içinden çağrılır.
    /// SENKRON AĞ YAPMAZ — yalnız birkaç UserDefaults okuması; gönderim
    /// worker'a devredilir (400 ms soğuk açılış bütçesi korunur).
    @MainActor
    func beginSession() {
        // "Önceki oturum temiz kapandı mı" — üçüncü taraf SDK olmadan çöküş
        // oranını ölçmenin dürüst yolu. Bayrak ÖN PLANDA açıktır; arka plana
        // geçişte ve willTerminate'te kapanır. Yani arka planda öldürülmek
        // (iOS'un normal davranışı) çöküş SAYILMAZ — yanlış pozitif üretmez.
        // Swift trap'ini, OOM'u, watchdog kill'ini ve donma sonrası zorla
        // kapatmayı hepsini birden yakalar.
        let uncleanPrevious = defaults.bool(forKey: Self.sessionOpenKey)
        let previousStage = defaults.string(forKey: Self.lastStageKey)
        let previousBuild = defaults.string(forKey: Self.sessionBuildKey)
        let n = defaults.integer(forKey: Self.launchCountKey) + 1
        launchNo = n

        defaults.set(n, forKey: Self.launchCountKey)
        defaults.set(true, forKey: Self.sessionOpenKey)
        defaults.set(AuthTelemetry.appBuild ?? "?", forKey: Self.sessionBuildKey)
        defaults.removeObject(forKey: Self.lastStageKey)

        // Ömür-boyu-bir-kez bayrağı BURADA belleğe alınır; tap yolunda
        // UserDefaults okuması yapılmaz (120 Hz bütçesi).
        Self.firstCoreActionDone = defaults.bool(forKey: Self.firstCoreActionKey)

        if uncleanPrevious {
            emit(
                .uncleanShutdown,
                props: [
                    // Önceki oturumun EN SON gördüğü huni adımı = "nerede öldü".
                    "stage": previousStage ?? "unknown",
                    "prev_build": Self.clampToken(previousBuild ?? "?"),
                ]
            )
        }

        emit(
            .appLaunch,
            props: [
                "n": String(min(n, 9999)),
                "first": n == 1 ? "1" : "0",
            ]
        )

        observeLifecycle()
    }

    /// ObjC istisnalarının SINIFINI yakalar. Sinyal handler'ı BİLEREK
    /// kurulmaz: sinyal bağlamından UserDefaults/Foundation çağırmak
    /// async-signal-safe değildir ve yanlış yazılmış bir çöküş raporlayıcısı
    /// çöküşü DERİNLEŞTİRİR. Swift `fatalError`/force-unwrap çöküşleri
    /// (sinyaldir) buradan geçmez — onları temiz-kapanış bayrağı yakalar.
    @MainActor
    func installCrashHandlers() {
        Self.previousExceptionHandler = NSGetUncaughtExceptionHandler()
        NSSetUncaughtExceptionHandler { exception in
            FunnelTelemetry.recordUncaughtException(exception)
            FunnelTelemetry.previousExceptionHandler?(exception)
        }
    }

    private func observeLifecycle() {
        guard !lifecycleObserved else { return }
        lifecycleObserved = true
        let center = NotificationCenter.default
        center.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            // Ön plana dönüş = bayrağı yeniden kur + bekleyenleri dene.
            self?.defaults.set(true, forKey: Self.sessionOpenKey)
            self?.flush()
        }
        center.addObserver(
            forName: UIApplication.didEnterBackgroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.markCleanExit()
        }
        center.addObserver(
            forName: UIApplication.willTerminateNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.markCleanExit()
        }
    }

    private func markCleanExit() {
        defaults.set(false, forKey: Self.sessionOpenKey)
        flush()
    }

    // MARK: - Genel API

    /// Tek giriş noktası. `dedupe` verilirse aynı anahtar bu SÜREÇ ömründe
    /// bir kez gider (view `.onAppear`'ları tek seferlik değildir).
    func emit(_ event: FunnelEvent, props: [String: String] = [:], dedupe: String? = nil) {
        #if DEBUG || SK_ISITMA_OLCUM
        // Blok 356 ölçüm yuvası: ısıtma penceresinde telemetry sayımı (Release'te yok).
        SKIsitmaSayaci.ortak.say(.telemetry, event.rawValue)
        #endif
        // Ana thread'de YALNIZ bir uptime okuması + sözlük kopyası. Ağ durumu
        // ve zarf üretimi bilerek worker'da: `beginSession` soğuk açılış
        // yolundadır ve NetworkMonitor'un ilk kurulumunu oraya taşımak
        // 400 ms açılış bütçesini korur.
        let elapsed = Int(ProcessInfo.processInfo.systemUptime - processStart)

        worker.async { [weak self] in
            guard let self else { return }
            let online = NetworkMonitor.shared.isConnected ? "1" : "0"
            if let dedupe {
                guard !self.dedupeSeen.contains(dedupe) else { return }
                self.dedupeSeen.insert(dedupe)
            }

            var meta: [String: String] = [
                "event": event.rawValue,
                "platform": "ios",
                "os": AuthTelemetry.osVersion,
                "build": AuthTelemetry.appBuild ?? "?",
                "online": online,
                "sid": self.sid,
                // Süreç başlangıcından bu yana geçen saniye. "Çekirdeğe süre"
                // ve "aha anına süre" metrikleri bu alandan hesaplanır.
                "t": String(max(0, min(elapsed, 86_400))),
                "install_id": AuthTelemetry.installId,
                // 🔴 20.34 — OLAY KİMLİĞİ (2026-09-06). Kuyruk at-least-once:
                // `error != nil`/5xx görünce satır kuyrukta KALIR ama sunucu
                // onu ZATEN yazmış olabilir. Ölçüldü (prod, 21.660 satır):
                // 84 satır birebir özdeş bir ikizin kopyasıydı (`mem_free`
                // dahil her alan aynı ⇒ iki emit değil, aynı gövdenin iki
                // gönderimi). `eid` sunucudaki KISMİ UNIQUE index ile ikinci
                // yazımı yapısal olarak imkânsız kılar; okuyucuların
                // "tekille" diye hatırlaması gerekmez.
                // ⚠ Gövde BİR KEZ üretilir: yeniden gönderim AYNI eid'i taşır.
                "eid": UUID().uuidString,
                // 🔴 OOM İZİ (2026-08-16). `unclean_shutdown` gerçek
                // kurulumlarda %70 ve iOS sürümüyle TERS orantılı
                // (26.3.1 %94 · 26.6.1 %0) — yani düşük bellekli cihaz
                // imzası. Ama "OOM" bir HİPOTEZDİ; bu iki alan onu
                // KANITLAYACAK ya da ÇÜRÜTECEK. `mem_free` jetsam'a kalan
                // paydır: ölümden hemen önceki olayda küçükse sebep bellektir,
                // büyükse bellek DEĞİLDİR ve hipotez düşer.
                "mem_free": String(MemoryProbe.availableMB),
                "mem_used": String(MemoryProbe.footprintMB),
                // 🔴 2026-08-16 — TELEMETRİNİN YAPISAL KUSURU KAPATILDI.
                //
                // `unclean_shutdown` "ön planda öldü" der ve SİMÜLATÖRÜ
                // gerçek cihazdan AYIRT EDEMİYORDU. Simülatör her build'de,
                // her `simctl terminate`te, her ekran görüntüsü turunda
                // öldürülür → doğal olarak ~%91 "kirli kapanış" üretir.
                // Bu yüzden "oturumların %70'i ölüyor" diye YANLIŞ bir
                // teşhis kondu; ölçüldüğünde 216/237'si simülatör, kalan
                // 51'in tamamı da `device-deploy.sh`in ZORLA sonlandırdığı
                // geliştirme telefonuydu. Gerçek kullanıcıda açıklanamayan
                // çökme: SIFIR.
                //
                // Bir daha karışmasın diye kaynak artık kendini söylüyor.
                // Ayrım OLMADAN bu metrik bir daha okunmamalıdır.
                "sim": AuthTelemetry.ortamBayraklari["sim"] ?? "0",
                // 🔴 SON KİRLİLİK KAYNAĞI (2026-08-17). `sim` simülatörü
                // ayırdı ama GELİŞTİRME TELEFONU hâlâ karışıyordu:
                // `device-deploy.sh` her koşusunda uygulamayı ÖN PLANDAYKEN
                // zorla sonlandırır ve bu, gerçek bir çökmeden ayırt
                // edilemeyen bir `unclean_shutdown` üretir. Dün tam bu yüzden
                // "oturumların %70'i ölüyor" diye YANLIŞ bir teşhis kondu.
                //
                // `dbg` ayrımı derleme zamanındadır: geliştirme telefonu
                // Debug koşar, TestFlight/App Store DAİMA Release. Yani
                // gerçek kullanıcı verisi artık kendi başına süzülebilir.
                "dbg": AuthTelemetry.ortamBayraklari["dbg"] ?? "0",
            ]
            // props DIŞARIDAN gelir → kapıdan geçer. Kapı temizlemez; uymayan
            // çift SESSİZCE DÜŞÜRÜLÜR (kırpılıp gönderilmez).
            for (key, value) in props {
                guard let safeKey = AuthTelemetry.acceptToken(key),
                    let safeValue = AuthTelemetry.acceptToken(value)
                else { continue }
                meta[safeKey] = safeValue
            }

            let envelope = Envelope(
                message: "funnel \(event.rawValue)",
                appVersion: AuthTelemetry.appVersion,
                locale: Locale.current.identifier,
                userAgent: AuthTelemetry.userAgent,
                meta: meta
            )

            // "En son nereye kadar geldi" — çöküş sonrası tek ipucu.
            self.defaults.set(event.rawValue, forKey: Self.lastStageKey)
            self.enqueue(envelope)
            self.drain()
        }
    }

    func flush() {
        worker.async { [weak self] in self?.drain() }
    }

    // MARK: - Auth hunisi (payda)

    /// `AuthTelemetry.report` DÜŞENLERİ sayar; bu ise GİRENLERİ ve
    /// GEÇENLERİ. İkisi olmadan oran hesaplanamaz.
    /// `provider` (2026-09-05, HAT ⑮): oauth `enter`/`ok` Apple mı Google mı —
    /// 211 `enter` sağlayıcıya ayrılamıyordu; kapalı küme ("apple" · "google").
    func authStep(_ step: AuthStep, _ outcome: AuthOutcome, provider: String? = nil) {
        var props = ["step": step.rawValue, "out": outcome.rawValue]
        if let provider { props["provider"] = provider }
        emit(.authStep, props: props)
    }

    /// Oturum ekseni — `AuthTelemetry` (auth_fail) zarfına `sid` + `t` eklemek için
    /// (2026-09-05: 296 auth_fail satırının 0'ı oturuma bağlanabiliyordu).
    func oturumEki() -> [String: String] {
        let elapsed = Int(ProcessInfo.processInfo.systemUptime - processStart)
        return ["sid": sid, "t": String(max(0, min(elapsed, 86_400)))]
    }

    // MARK: - LFA (yalnız gözlem — mekaniğe SIFIR temas)

    @MainActor
    func lfaSessionStart() {
        Self.lfaSessionStartedAt = ProcessInfo.processInfo.systemUptime
        Self.lfaSessionBaseActions = Self.coreActionCount
        emit(.lfaSessionStart)
    }

    /// Toplu props ile TEK olay — tap başına olay YASAK (120 Hz bütçesi).
    ///
    /// ZARF v2 (2026-09-05, 20.30): eski `peak` alanı cihazın TÜM-ZAMAN rekoruydu
    /// (rekorla tohumlanan `runningPeak`) ve `min(·, 99_999_999)` ile kırpılıyordu —
    /// GODLIKE kademesinin son değeri; ≥1e8 rekorlu 12 cihaz 2386 satır boyunca
    /// aynı sayıyı gönderdi ("dolu alan ≠ doğru değer"). Şimdi:
    ///   `peak` = BU OTURUMUN zirvesi (0'dan/giriş combosundan başlar)
    ///   `rec`  = cihaz rekoru (Sensei Memory; kırpma YOK, Int64 ≤19 hane)
    ///   `tier` = rekorun ComboTier basamağı (0 idle … 10 absolute) — kırpma yerine sınıflama
    ///   `v`    = "2" (eski donuk satırlar karneden ayrılsın)
    /// `taps` yalnız NORMAL tap sayar (dash/ulti/pasif değil) — "0 tap" = "0 normal tap".
    @MainActor
    func lfaSessionEnd(sessionPeak: Int, record: Int) {
        guard let started = Self.lfaSessionStartedAt else { return }
        Self.lfaSessionStartedAt = nil
        let seconds = Int(ProcessInfo.processInfo.systemUptime - started)
        let taps = Self.coreActionCount - Self.lfaSessionBaseActions
        // 20.35 (2026-09-06) — kuyruk sayaçları: `qf` kopuklukta birikip sonradan giden
        // vuruş, `qd` 25 s+ eski diye düşen vuruş. Prod'da "kopukluk sonrası patlama"
        // ilk kez ÖLÇÜLÜR olur (Release'de iz yoktu). Sayaç RealTime kuyruğundan
        // asenkron okunur; olay sayaçla birlikte atılır.
        RealTimeCenter.shared.lfaOutboxSayaclariniAlVeSifirla { [weak self] flushed, dropped in
            self?.emit(
                .lfaSessionEnd,
                props: [
                    "sec": String(max(0, min(seconds, 86_400))),
                    "taps": String(max(0, min(taps, 999_999))),
                    "peak": String(max(0, sessionPeak)),
                    "rec": String(max(0, record)),
                    "tier": String(ComboTier.forCombo(max(0, record)).rawValue),
                    "qf": String(max(0, min(flushed, 999_999))),
                    "qd": String(max(0, min(dropped, 999_999))),
                    "v": "3",
                ]
            )
        }
    }

    /// TAP YOLU. Ana thread. Tek `&+=` + tek `Bool` karşılaştırması; disk
    /// okuması YOK, olay yayını YOK (ilk seferin dışında), gesture YOK,
    /// tap-frekansına bağlı state YOK. LFA sayı/oran/formül/eşik/süresine
    /// dokunmaz — yalnız sayar.
    // ── TALEP-56 gezinti gözlemi (2026-09-10) ────────────────────────────
    /// Son gezinti dokunuşunun anı — `sn` (kaçış sinyali) bundan türer.
    /// Yalnız UI dokunuşlarından (ana iş parçacığı) yazılır.
    @MainActor private var sonGezinti: Date? = nil

    /// Bir gezinti dokunuşu: sekme (`tabbar`) ya da yan menü satırı (`menu`).
    /// `hedef` kapalı sözlüktür (tab adı / SF Symbol adı) — serbest metin
    /// ASLA; `acceptToken` zaten 32 karakter + [a-zA-Z0-9._-:] ile kapılıyor.
    @MainActor
    func navTap(kaynak: String, hedef: String) {
        let simdi = Date()
        let sn = sonGezinti.map { Int(min(3600, max(0, simdi.timeIntervalSince($0)))) }
        sonGezinti = simdi
        var props = ["kaynak": kaynak, "hedef": hedef]
        if let sn { props["sn"] = String(sn) }
        emit(.navTap, props: props)
    }

    @MainActor
    func noteCoreAction() {
        Self.coreActionCount &+= 1
        guard !Self.firstCoreActionDone else { return }
        Self.firstCoreActionDone = true
        defaults.set(true, forKey: Self.firstCoreActionKey)
        // props["t"] = süreç başından beri geçen saniye → "aha anına süre".
        emit(.firstCoreAction, props: ["launch": String(min(launchNo, 9999))])
    }

    // MARK: - Çöküş (senkron yol)

    /// Süreç ÖLMEK ÜZERE: worker kuyruğuna atmak yetişmez, senkron yazılır.
    /// YALNIZ istisna SINIFI (NSInvalidArgumentException gibi sabit bir ObjC
    /// sözlüğünden) gider; `reason` metni ve yığın izi GİTMEZ — serbest metin
    /// kullanıcı verisi taşıyabilir.
    private static func recordUncaughtException(_ exception: NSException) {
        // KAPI, FİLTRE DEĞİL (denetim bulgusu 2026-08-06).
        //
        // Burası `sanitize` kullanıyordu — o karakter DEĞİŞTİRİR, reddetmez.
        // Bu dosyanın kendi doktrini bunun tam tersini söylüyor: karakter
        // değiştirmek PII kalkanı değildir, çünkü "ad@ornek.com" → "ad_ornek.com"
        // hâlâ okunabilir bir e-postadır. ObjC istisna adları pratikte sabit bir
        // sözlükten gelir (NSInvalidArgumentException gibi) ve risk düşüktür —
        // ama `NSException` adı ÇAĞIRAN tarafından serbestçe belirlenebilir ve
        // bir gün üçüncü taraf bir kütüphane oraya serbest metin koyabilir.
        // Sözlüğe uymayan ad artık SESSİZCE DÜŞER; olay yine gider, yalnız adı
        // olmadan — çünkü "çöktü" bilgisi tek başına da değerlidir.
        var props: [String: String] = [:]
        if let name = AuthTelemetry.acceptToken(exception.name.rawValue) {
            props["name"] = name
        }
        shared.enqueueSynchronously(.uncaughtException, props: props)
    }

    private func enqueueSynchronously(_ event: FunnelEvent, props: [String: String]) {
        var meta: [String: String] = [
            "event": event.rawValue,
            "platform": "ios",
            "os": AuthTelemetry.osVersion,
            "build": AuthTelemetry.appBuild ?? "?",
            "sid": sid,
            "t": String(max(0, min(Int(ProcessInfo.processInfo.systemUptime - processStart), 86_400))),
            "install_id": AuthTelemetry.installId,
            "stage": defaults.string(forKey: Self.lastStageKey) ?? "unknown",
        ]
        // 🔴 ÇÖKME YOLU DA BAYRAK TAŞIR. Bu blok onları koymuyordu — yani
        // `unclean_shutdown` ve `uncaughtException` sınıflandırılamıyordu,
        // tam da bu dosyanın 424-435. satırlardaki yorumunun simülatör
        // kirliliği diye anlattığı olaylar.
        meta.merge(AuthTelemetry.ortamBayraklari) { mevcut, _ in mevcut }
        for (key, value) in props {
            guard let safeKey = AuthTelemetry.acceptToken(key),
                let safeValue = AuthTelemetry.acceptToken(value)
            else { continue }
            meta[safeKey] = safeValue
        }
        let envelope = Envelope(
            message: "funnel \(event.rawValue)",
            appVersion: AuthTelemetry.appVersion,
            locale: Locale.current.identifier,
            userAgent: AuthTelemetry.userAgent,
            meta: meta
        )
        enqueue(envelope)
        // Süreç birazdan ölecek — diske yazımın ertelenmesini göze alamayız.
        defaults.synchronize()
    }

    // MARK: - Kuyruk

    /// Kuyruktaki ham zarf PARA olayı mı (`FunnelEvent.paraOlayi`). Zarf bir
    /// kez serileştirilip saklanır (`eid` sözleşmesi); ad JSON'dan okunur.
    private static func paraSatiri(_ govde: Data) -> Bool {
        guard let ad = TelemetriKuyrugu.olayAdi(govde),
              let olay = FunnelEvent(rawValue: ad) else { return false }
        return olay.paraOlayi
    }

    private func enqueue(_ envelope: Envelope) {
        guard let data = try? JSONEncoder().encode(envelope) else { return }
        var pending = defaults.array(forKey: Self.queueKey) as? [Data] ?? []
        // 🔴 F4 (2026-09-28): taşmada körlemesine en eski değil, korunmayan en
        // eski düşer — restore/teslim ölçüsü ekran gezintisi yüzünden atılmaz.
        pending = TelemetriKuyrugu.ekle(pending, data, tavan: Self.maxQueued, korunur: Self.paraSatiri)
        defaults.set(pending, forKey: Self.queueKey)
    }

    private func drain() {
        guard !isFlushing else { return }
        let simdi = ProcessInfo.processInfo.systemUptime
        guard simdi >= nextRetryAt else { return }
        // 🔴 F2+F3: kayan pencere + aralık. Bekleme gerekiyorsa boşaltma o
        // süre sonra KENDİ kurulur — yeni bir olay gelmesini beklemez (eski
        // süreç-ömrü tavanı burada sessizce `return` ediyor ve bir daha hiç
        // dönmüyordu).
        let bekle = gonderimKurali.bekleme(simdi: simdi)
        if bekle > 0 {
            guard !bosaltmaKuruldu else { return }
            bosaltmaKuruldu = true
            worker.asyncAfter(deadline: .now() + bekle) { [weak self] in
                self?.bosaltmaKuruldu = false
                self?.drain()
            }
            return
        }
        let pending = defaults.array(forKey: Self.queueKey) as? [Data] ?? []
        // Para olayı sırada önde: birikmiş 60 satırın içinde restore sonucu
        // 59. sırada beklemez.
        guard let ix = TelemetriKuyrugu.siradaki(pending, korunur: Self.paraSatiri) else { return }
        let next = pending[ix]

        isFlushing = true
        send(next) { [weak self] ok in
            guard let self else { return }
            self.worker.async {
                self.isFlushing = false
                guard ok else {
                    // Ağ yok / 429 / 5xx → kuyrukta kalsın. Sessiz aralık
                    // koy, yoksa her yeni olay anında yeni bir deneme açar.
                    self.nextRetryAt =
                        ProcessInfo.processInfo.systemUptime + Self.retryBackoff
                    return
                }
                self.gonderimKurali.kaydet(simdi: ProcessInfo.processInfo.systemUptime)
                var current = self.defaults.array(forKey: Self.queueKey) as? [Data] ?? []
                if let i = current.firstIndex(of: next) { current.remove(at: i) }
                self.defaults.set(current, forKey: Self.queueKey)
                if !current.isEmpty { self.drain() }
            }
        }
    }

    /// Ham `URLSession` — BİLEREK `APIClient` değil: bu yol asla Authorization
    /// header'ı taşımamalı ve ölçümün kendi hatası hiçbir yere akmamalı
    /// (özyineleme yasağı).
    private func send(_ body: Data, completion: @escaping (Bool) -> Void) {
        // API adresi yok (OFFLINE derleme): gönderilmedi = kuyrukta kalır.
        guard let taban = APIConfig.adres else { return completion(false) }
        var request = URLRequest(
            url: taban.appendingPathComponent(Self.path),
            timeoutInterval: APIConfig.timeout
        )
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        // 🔴 F1 (2026-09-28): sunucu `/logs/error` cihaz kovasını bu başlıktan
        // seçer (ui-log.route.ts `UI_LOG_INSTALL_HEADER`); başlık yoksa IP'ye
        // düşer ve aynı Wi-Fi'deki her cihaz + iki telemetri kanalı TEK 30/dk
        // kovayı paylaşır. install_id zaten zarfın içinde gidiyordu; kimlik
        // değil, anonim kurulum kimliği (gizlilik sözleşmesi değişmez).
        request.setValue(AuthTelemetry.installId, forHTTPHeaderField: AuthTelemetry.installIdBasligi)
        request.httpBody = body

        URLSession.shared.dataTask(with: request) { _, response, error in
            if error != nil { return completion(false) }
            guard let http = response as? HTTPURLResponse else {
                return completion(false)
            }
            // 4xx = gövde/şema hatası → kuyruktan düş (sonsuza kadar takılmasın).
            // 429 = "şimdi değil, sonra" → DÜŞÜRME, tekrar dene.
            // 5xx = sunucu → tekrar dene.
            completion(http.statusCode < 500 && http.statusCode != 429)
        }.resume()
    }

    // MARK: - Yardımcı

    /// Sözlük kapısına takılmayacak hâle getirir (build numarası gibi bizim
    /// ürettiğimiz kısa değerler için; kullanıcı verisi bu yoldan geçmez).
    private static func clampToken(_ raw: String) -> String {
        String(AuthTelemetry.sanitize(raw).prefix(24))
    }
}
