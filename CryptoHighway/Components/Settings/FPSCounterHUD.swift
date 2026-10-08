//
//  FPSCounterHUD.swift
//  CryptoHighway
//
//  Canlı kare-hızı sayacı — Settings → Graphics & Performance'tan aç/kapa.
//  CADisplayLink native tavanda (Info.plist CADisableMinimumFrameDurationOnPhone
//  açık → ProMotion 120) frame timestamp'lerini sayar; ekrana yansıyan metin
//  0.5 sn'de bir güncellenir → sayacın kendisi 8.33ms bütçesinden pay almaz.
//
//  KRİTİK MİMARİ (build 214 kök-neden dersi — İKİ aşamada kanıtlandı):
//  Sayaç MainTabView'ın SwiftUI hiyerarşisine MONTE EDİLEMEZ. Build 212'de
//  @AppStorage'lı kabuk NavigationStack push render'ını sessizce kırdı
//  ("Activity açılmıyor"); kabuk @State+notification'a çevrilince de sayaç
//  AÇIKKEN canlı gövde (@StateObject, 2Hz @Published) aynı kırılmayı üretti.
//  Simülatör bisect'i: overlay içeriği boş placeholder → pushlar çalışır;
//  HUD view'i → pushlar ölür. Ders, cihaz-donması kuralının genişlemesi:
//  MainTabView kök hiyerarşisine reaktif/sürekli-güncellenen kaynak EKLENMEZ.
//
//  Çözüm: AAA oyunlardaki debug-HUD deseni — sayaç SwiftUI ağacının tamamen
//  DIŞINDA, dokunuşa kapalı ayrı bir UIWindow'da yaşar (windowLevel statusBar+1).
//  Ana uygulamanın render/navigasyon akışına temas etmesi fiziken imkânsız.
//  Aç/kapa: FPSCounterWindow.sync() — panel toggle'ı + app açılışı çağırır.
//
//  Renk dili: yeşil = native tavanın %92'si+ (tam akıcı), amber = 55+ fps,
//  kırmızı = altı (bütçe aşımı — hangi ekranda düştüğü canlı görülür).
//
//  KABUL KRİTERİ ARTIK TAM OKUNUR (bu turda kapanan kusur). Önceden bu HUD
//  yalnız ANLIK fps basıyordu; oysa teknik sınıfın kriteri İKİ yarılı:
//  min fps ≥ 110 VE hitch ≤ 5 ms/s. Anlık fps ikisini de ölçemez — ortalama
//  tek kötü kareyi yutar (dinlenen ekranda 120 yazar) ve tabanı hiç göstermez.
//  Yani kullanıcıya AÇIK olan tek alet, kriterin hiçbir yarısını okuyamıyordu.
//  Bu yüzden:
//    · hitch biriktirmesi (prevTarget → lateBy → hitchAccumMs → hitchMsPerSec)
//      Components/Common/FpsCounterOverlay.swift'ten AYNEN taşındı (yeniden
//      icat DEĞİL — aynı aritmetik),
//    · minFps eklendi: gözlenen 0,5 sn pencerelerinin EN KÖTÜSÜ.
//  Kaynak dosya aynı turda KALDIRILDI. Bu bir gated feature sökümü değil,
//  TAŞIMA + ikinci yolun kapatılmasıdır: o alet `FpsDebug.on = false` ile
//  derleme-zamanı ÖLÜYDÜ, açıldığındaysa MainTabView'ın kök overlay zincirine
//  @StateObject + 2Hz @Published olarak monte oluyordu — yani ÖLÇTÜĞÜ ŞEYİ
//  BOZAN yol (yukarıdaki build 212/214 dersinin ta kendisi). Buradaki
//  ayrı-pencere mimarisi o tuzağın yokluğudur; hitch de o pencerede kalır.
//
//  110 EŞİĞİ BİLEREK TAŞINMADI: kaynak alet fps'i SABİT 110'a karşı ölçüyordu.
//  Low Power Mode / termal kısıtta panel 60Hz'e kilitlenir ve KUSURSUZ 60fps
//  o eşikte KIRMIZI görünürdü. Buradaki nominal-oransal kural (expectedFPS
//  × 0,92) bunun zaten düzeltilmiş hâlidir ve KORUNUR; kriterin hitch yarısı
//  ona sabit Apple eşiğiyle (5 / 10 ms/s) KESİŞİM olarak eklenir.
//

import SwiftUI

// MARK: - Ayrı pencere yöneticisi (SwiftUI ağacının dışı)

@MainActor
enum FPSCounterWindow {
    private static var window: UIWindow?

    /// Ayar durumunu pencereye yansıt — Graphics paneli toggle'ı ve app
    /// açılışı (MainTabView.onAppear, statik çağrı — reaktif bağ değil) çağırır.
    static func sync() {
        if EffectsSettings.fpsCounterOn {
            show()
        } else {
            hide()
        }
    }

    private static func show() {
        guard window == nil else { return }
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let scene = scenes.first(where: { $0.activationState == .foregroundActive }) ?? scenes.first else { return }
        let w = UIWindow(windowScene: scene)
        w.windowLevel = .statusBar + 1
        w.backgroundColor = .clear
        w.isUserInteractionEnabled = false   // dokunuşa tamamen görünmez
        let host = UIHostingController(rootView: FPSCounterOverlayRoot())
        host.view.backgroundColor = .clear
        w.rootViewController = host
        w.isHidden = false
        window = w
    }

    private static func hide() {
        window?.isHidden = true
        window = nil
    }
}

/// Pencere kökü — sayacı sağ üstte, page-title şeridinin altına hizalar.
private struct FPSCounterOverlayRoot: View {
    var body: some View {
        VStack {
            HStack {
                Spacer()
                FPSCounterBody()
                    .padding(.trailing, normalizeWidth(8))
                    .padding(.top, normalizeHeight(48))
            }
            Spacer()
        }
    }
}

// MARK: - Ölçüm

/// CADisplayLink sarmalayıcı — frame sayımı + 0.5s pencerede fps/frame-time.
@MainActor
final class FPSMonitor: ObservableObject {
    @Published var fps: Double = 0
    @Published var frameMs: Double = 0
    /// Denetim fix (MEDIUM) — anlık NOMİNAL kadans (sistemin o an verdiği tavan).
    /// Low Power Mode / termal kısıtlamada panel 60Hz'e kilitlenir; sabit
    /// UIScreen tavanına (120) karşı ölçmek kusursuz 60fps'i AMBER gösterirdi.
    /// targetTimestamp-timestamp'ten türetilir, yalnız 0.5s flush'ında yayınlanır.
    @Published var expectedFPS: Double = 0
    /// HITCH ORANI (ms/s) — Apple'ın kendi metriği. Hitch = bu karenin, BİR
    /// ÖNCEKİ karenin vaat ettiği teslim tarihini (targetTimestamp) KAÇIRDIĞI
    /// süre; saniye başına biriken kaçırma milisaniyesi raporlanır. Hedef
    /// ≤ 5 ms/s. Kriterin bu yarısı fps'ten TÜRETİLEMEZ: 120Hz'de tek bir
    /// 40 ms'lik takılma, 0,5 sn ortalamasını ancak birkaç fps düşürür ama
    /// oyuncunun gördüğü şey tam olarak o takılmadır.
    @Published var hitchMsPerSec: Double = 0
    /// TABAN fps — gözlenen 0,5 sn pencerelerinin EN KÖTÜSÜ (benchmark
    /// dilindeki min/avg/max'ın "min"i). Kriterin birinci yarısı (min fps
    /// ≥ 110) anlık fps ile ölçülemez: HUD'a bakıldığı an 120 yazıyor olması,
    /// 30 sn'lik seansın hiçbir yerinde düşmediği anlamına gelmez.
    @Published var minFps: Double = 0

    private var link: CADisplayLink?
    private var frames: Int = 0
    private var windowStart: CFTimeInterval = 0
    /// Bir önceki karenin ilan ettiği teslim tarihi — hitch'in ölçüldüğü çapa.
    private var prevTarget: CFTimeInterval = 0
    private var hitchAccumMs: Double = 0
    /// 🔴 HITCH'İN ADRESİ (indeks:17.3, 2026-09-11) — `ekran` alanı EMİSYON ANININ ekranıdır;
    /// 30 sn'lik pencerede oyuncu 3-4 yüzey gezer ve takılma bambaşka birinde olmuş olabilir.
    /// Ölçüm sebebi göstermiyorsa bir ALARMDIR, ADRES değildir (17.3'ün kendi cümlesi).
    /// Bu iki defter her takılmayı OLDUĞU ANDAKİ yüzeye yazar: ms toplamı + sayı.
    /// ⚠ SICAK YOLDA İŞ YOK: sözlüğe yalnız `lateBy > 0` olduğunda dokunulur (takılma nadirdir);
    /// ekran adı kareden DEĞİL, 0,5 sn'lik pencere başında bir kez `UserDefaults`tan okunur
    /// (`MainFlowRouter.triggerNavLoading` yazar). Normal karede ek maliyet SIFIR.
    private var hitchNeredeMs: [String: Double] = [:]
    private var hitchNeredeSay: [String: Int] = [:]
    /// Pencere başında tazelenen ekran adı — karede UserDefaults okunmaz.
    private var suAnkiEkran: String = "kok"
    /// Ölçüm ısınması: İLK pencere tabana KATILMAZ. O pencere aletin kendi
    /// kuruluşunu taşır (UIWindow + UIHostingController ilk layout'u), oyunun
    /// değil; sayılırsa taban kalıcı olarak aletin doğum maliyetine çakılır ve
    /// "min" bir daha asla oyunu ölçmez. Isınma penceresi hitch'e DAHİLDİR —
    /// orada biriken gecikme gerçekten yaşanmıştır, taban ise kalıcı bir
    /// rekordur; ikisinin kuralı bu yüzden farklıdır.
    private var windowsSeen: Int = 0
    /// 🔴 PRICESTORE YAYIN FARKI (2026-08-24) — hipotez kanıtı için.
    /// Terminal `uzun` faz hitch 133 ms/s ölçüldü; `PriceStore.shared` global
    /// singleton `@Published tickers`i her fiyat mesajında sözlük atamasıyla
    /// yayınlıyor. Bu alan gönderim penceresinden önceki ile son sayaç
    /// arasındaki FARKI taşır — "bu 30 sn'de kaç `objectWillChange` oldu."
    /// Sayı yüksekse hipotez ayakta, düşükse çürür.
    private var yayinBasi: Int = 0
    /// 🔴 GÖNDERİM PENCERESİ EN KÖTÜLERİ (2026-08-24) — `minFps`/`hitchMsPerSec`
    /// HUD için oturum-boyu / anlık değerlerdir; TELEMETRİ için o iki anlam da
    /// yanlıştır. Bu iki alan yalnız gönderim penceresi (30 sn) içinde birikir
    /// ve gönderimden SONRA sıfırlanır — böylece her örnek KENDİ 30 saniyesini
    /// anlatır ve iyileşme ölçülebilir olur.
    private var gonderimMinFps: Double = 0
    private var gonderimHitchMax: Double = 0
    /// 🔴 PENCERE ORTALAMASI (2026-08-24) — Apple'ın eşiğiyle KIYASLANABİLİR
    /// tek sayı. `gonderimHitchMax` "en kötü yarım saniye"yi taşır; Apple'ın
    /// `5 ms/s` eşiği ise **hitch time ratio**, yani tüm süre boyunca biriken
    /// hitch'in TOPLAM süreye oranı — bir ORTALAMA. Bir MAX'ı bir ORTALAMA
    /// eşiğiyle kıyaslamak sistematik olarak kırmızı üretir; ölçüm o yüzden
    /// *"0/94 geçiyor"* diyordu ve o cümle FAZLA SERTTİ.
    /// İkisi de gönderilir çünkü farklı soruya cevap:
    ///   `hitchMax` → oyuncunun hissettiği EN KÖTÜ takılma
    ///   `hitchOrt` → Apple eşiğinin sorduğu genel kayıp oranı
    private var gonderimHitchTop: Double = 0
    private var gonderimHitchSay: Int = 0
    /// 🔴 TABAN TELEMETRİSİ (TALEP-05, 2026-08-24) — ölçüm ekranda kalmasın.
    /// Kural ("taban alınmadan chrome dokunuşu land edilemez") yazılıydı ve
    /// aleti yoktu: OLCUM.md 479 commit boyunca `OLCULEMEDI` kaldı çünkü
    /// ölçüm birinin HUD'a bakıp sayıyı YAZMASINA bağlıydı. Artık HUD açıkken
    /// taban kendiliğinden prod'a düşer.
    private var sonGonderimPenceresi: Int = 0

    func start() {
        guard link == nil else { return }
        let l = CADisplayLink(target: self, selector: #selector(tick(_:)))
        // Native tavanı ölç — ProMotion'da 120'ye kadar gözlemlenir.
        l.preferredFrameRateRange = CAFrameRateRange(minimum: 15, maximum: 120, preferred: 120)
        l.add(to: .main, forMode: .common)
        link = l
        frames = 0
        windowStart = CACurrentMediaTime()
        // Taban ve hitch her koşumda SIFIRDAN başlar: arka plandan dönen bir
        // seansın tabanı, önceki seansın en kötü penceresini miras almamalı.
        prevTarget = 0
        hitchAccumMs = 0
        hitchNeredeMs = [:]
        hitchNeredeSay = [:]
        suAnkiEkran = UserDefaults.standard.string(forKey: "perf.ekran") ?? "kok"
        windowsSeen = 0
        sonGonderimPenceresi = 0
        minFps = 0
        gonderimMinFps = 0
        gonderimHitchMax = 0
        gonderimHitchTop = 0
        gonderimHitchSay = 0
    }

    func stop() {
        // invalidate şart — CADisplayLink target'ı güçlü tutar (retain döngüsü).
        link?.invalidate()
        link = nil
        fps = 0
        frameMs = 0
        hitchMsPerSec = 0
        minFps = 0
        gonderimMinFps = 0
        gonderimHitchMax = 0
        gonderimHitchTop = 0
        gonderimHitchSay = 0
        prevTarget = 0
        hitchAccumMs = 0
        hitchNeredeMs = [:]
        hitchNeredeSay = [:]
        windowsSeen = 0
        sonGonderimPenceresi = 0
    }

    /// Yüzey adını sözlük kapısından GEÇECEK hâle getirir.
    ///
    /// Kapı (`AuthTelemetry.acceptToken`) TEMİZLEMEZ, REDDEDER: geçmeyen bir
    /// ad sessizce düşer ve adres yine boş görünür — düzelttiğimiz kusurun
    /// ta kendisi. O yüzden ad BURADA, gönderilmeden önce kırpılır.
    ///
    /// Sınır 24: kapı "≤32" der ama nokta içeren değere "≤24" uygular ve
    /// yüzey adlarımız noktalıdır (`tab.ev`). İki sınırı birden sağlayan tek
    /// sayı 24'tür; 32 yazmak noktalı adları sessizce düşürürdü.
    static func guvenliAd(_ ham: String) -> String {
        let temiz = ham.unicodeScalars.map { s -> Character in
            let ok = CharacterSet.alphanumerics.contains(s)
                || s == "." || s == "_" || s == "-" || s == ":"
            return ok ? Character(s) : "_"
        }
        let kirpik = String(String(temiz).prefix(24))
        // Boş dize kapıdan geçmez (`!raw.isEmpty`) — boş ad da bir adrestir.
        return kirpik.isEmpty ? "bilinmiyor" : kirpik
    }

    @objc private func tick(_ l: CADisplayLink) {
        frames += 1
        // Bu kare, bir önceki karenin vaat ettiği teslim tarihinden ne kadar
        // geç geldi? Pozitif fark = hitch. (İlk karede prevTarget yok — atla.)
        // Flush'tan ÖNCE ve HER karede çalışmak ZORUNDA: 0,5 sn'de bir
        // örneklenseydi kaçırmaların neredeyse tamamı hiç görülmezdi — hitch
        // bir ORTALAMA değil, biriktirilen bir borçtur.
        if prevTarget > 0 {
            // 🔴 BİR KAREYİ AŞAN KISIM BORÇTUR (17.5, 2026-09-11 · PROD CEBİRİYLE).
            //
            // Önceki hâl ham gecikmeyi sayıyordu ve canlı veri şunu gösterdi:
            //     hitchMsPerSec ≈ (1 − fps / 120) × 1000
            //     · minFps 18  → beklenen 850 · ÖLÇÜLEN 852,1
            //     · minFps 105 → beklenen 125 · ÖLÇÜLEN  83,5
            // Yani alan bağımsız bir takılma ölçüsü değil, `minFps`in yeniden
            // yazılmış hâliydi. Sebep: `preferred: 120` isteniyor,
            // `targetTimestamp` o İSTEĞE göre kuruluyor ve 120'nin altındaki
            // her kare — TAMAMEN AKICI 60 Hz dahil — "geç" sayılıyordu.
            //
            // Sonucu: `hitch ≤ 5 ms/s` kapısı yapısal olarak geçilemezdi ve
            // altı görsel efekt o kapının arkasında park etti.
            //
            // Doğru tanım (Apple'ın hitch tanımı da budur): kaçırılan teslim
            // BİR KAREDEN uzun olmalı. Kararlı 60 Hz → 0 borç. 55 ms süren bir
            // kare → 38,9 ms borç.
            let kareSuresi = max(l.targetTimestamp - l.timestamp, 1.0 / 240.0)
            let lateBy = (l.timestamp - prevTarget) - kareSuresi
            if lateBy > 0 {
                let ms = lateBy * 1000
                hitchAccumMs += ms
                // ADRES: takılma HANGİ yüzeydeyken oldu (17.3).
                //
                // 🔴 ADRES BİR TOTOLOJİYDİ (2026-09-14, ilk cihaz ölçümü).
                // Anahtar YALNIZ `suAnkiEkran`dı — yani `ekran` alanının
                // birebir kopyası. Prod okumasında `hnA` = "tab.main" çıktı
                // ve o zaten bildiğimiz şeydi. HUD'un kendi iddiası
                // (*"ölçüm bir alarm, ama bir adres değildir"*) TUTMUYORDU:
                // alan vardı, çözünürlüğü bir EKRAN genişliğindeydi.
                //
                // ⇒ Anahtara TEK bir ayrım eklendi ve o ayrım bir HİPOTEZİ
                //   sınıyor: takılma anında canlı fiyat yayını yeni mi geldi?
                //   `·fiyat` ile `·diger` ayrı toplanır; ikisi de ölçüldüğünde
                //   "kaynak PriceStore mu" sorusu TAHMİNLE değil SAYIYLA
                //   cevaplanır. Eşik bir kare (~8,3 ms) değil, iki kare
                //   payıyla 20 ms: yayın→çizim aynı kareye düşmeyebilir.
                // 🔴 VE `·diger` KOVASI DA AÇILDI (2026-09-13, ikinci tur).
                // Yukarıdaki ayrım bir hipotezi sınadı ve CEVAP VERDİ:
                // prod ölçümünde `·fiyat` takılmanın yalnız **%2,2**'siydi
                // (110 ms / 4962 ms) ⇒ `PriceStore` AKLANDI. Ama `%78`i
                // `·diger` adlı İSİMSİZ kovada kaldı — ve isimsiz bir kova,
                // tam da `hnA`nın bir zamanlar `tab.main` deyip "zaten
                // bildiğimiz şeyi" söylemesi gibi, adres DEĞİL alarmdır.
                //
                // ⇒ Terminal kökünün gözlediği yayıncılar artık kendi son
                //   yayın anlarını damgalıyor (`YayinIzi`); adres o damgadan
                //   okunuyor. Hiçbiri pencerede değilse `·diger` KALIR ve bu
                //   da bilgidir: kaynak gözlenen yayıncılar değildir.
                let fiyatYakin = (l.timestamp - PriceStore.shared.sonYayinAt) < 0.020
                let ek: String
                if fiyatYakin {
                    ek = "·fiyat"
                } else if let yayinci = YayinIzi.enYakin(l.timestamp) {
                    ek = "·" + yayinci
                } else {
                    ek = "·diger"
                }
                let adres = suAnkiEkran + ek
                hitchNeredeMs[adres, default: 0] += ms
                hitchNeredeSay[adres, default: 0] += 1
            }
        }
        prevTarget = l.targetTimestamp

        let now = l.timestamp
        let span = now - windowStart
        guard span >= 0.5 else { return }
        // Ekran adı PENCERE BAŞINA bir kez okunur (saniyede iki kez) — kare başına değil.
        suAnkiEkran = UserDefaults.standard.string(forKey: "perf.ekran") ?? "kok"
        fps = Double(frames) / span
        frameMs = span * 1000.0 / Double(frames)
        expectedFPS = 1.0 / max(l.targetTimestamp - l.timestamp, 1e-6)
        hitchMsPerSec = hitchAccumMs / span
        windowsSeen += 1
        // Isınma penceresi tabana katılmaz (bkz. windowsSeen gerekçesi).
        if windowsSeen > 1 {
            // HUD'un ekranda gösterdiği değer: OTURUM BOYU en kötü (kullanıcı
            // "bugün en kötü ne oldu"yu görmek ister; ekranda sıfırlanan bir
            // sayı okunmaz).
            if minFps == 0 || fps < minFps { minFps = fps }
            // 🔴 GÖNDERİLEN değer AYRI: bu 30 sn'lik gönderim penceresinin en
            // kötüsü. 2026-08-24'te ölçülerek bulundu — tek alan kullanılıyordu
            // ve `minFps` yalnız start/stop'ta sıfırlandığı için PROD'DA 112
            // ÖRNEĞİN 112'Sİ AYNI DEĞERİ (41) TAŞIYORDU: oturumun ilk
            // dakikalarında bir kez 41'e düşmüş, sonraki 55 dakika boyunca o
            // sayı donmuştu. Yani alan bir ÖLÇÜM değil bir MÜHÜRDÜ ve
            // iyileşme YAPISAL OLARAK GÖRÜNEMEZDİ ([[feedback-vakum-basari]]:
            // aracın başarısızlığı başarısıyla aynı şekle sahip).
            if gonderimMinFps == 0 || fps < gonderimMinFps { gonderimMinFps = fps }
            // Aynı kusurun ikizi: gönderilen `hitchMsPerSec` SON 0,5 sn'nin
            // anlık değeriydi — 30 sn'de olan bir hitch %98 ihtimalle tam
            // gönderim anına denk gelmez ve HİÇ GÖRÜLMEZDİ. Artık pencerenin
            // en kötüsü taşınıyor ([[feedback-ikiz-ekran]]: bir yerde
            // kapatılan kusur ikizinde yaşar).
            gonderimHitchMax = max(gonderimHitchMax, hitchMsPerSec)
            // Ortalama için TOPLAM + SAYAÇ — her 0,5 sn penceresi bir örnek.
            gonderimHitchTop += hitchMsPerSec
            gonderimHitchSay += 1
        }
        hitchAccumMs = 0
        frames = 0
        windowStart = now

        // Sayaç FARKI — bir sonraki gönderim penceresi için baseline'ı ilerlet.
        // İlk pencere için `yayinBasi=0` mantıklı: mutlak sayaçtan farksızdır.

        // ── TABAN ÖRNEĞİ (60 pencere ≈ 30 sn'de bir)
        // ⚠ Isınmadan hemen sonra gönderilmez: kısa bir seansın "min"i oyunu
        // değil ALETİ ölçer (ilk layout maliyeti). Eşik `windowsSeen`e göredir,
        // duvar saatine göre DEĞİL — arka plandan dönen seans sayacı sıfırlar.
        if windowsSeen - sonGonderimPenceresi >= 60 {
            sonGonderimPenceresi = windowsSeen
            // ── 🔴 ADRESİN ANAHTARLARI (17.4, 2026-09-11 · PROD ÖLÇÜMÜYLE) ──
            // Adres ÖNCE tek pakette gidiyordu: "tab.ev=412/3·kok=88/1".
            // 500 prod örneğinin 9'u alanı taşıdı ve DOKUZUNUN DA değeri
            // "yok"tu — alan YALNIZ takılma olmadığında görünüyordu. Sebep
            // sözlük kapısı (`AuthTelemetry.acceptToken`): '=' '/' '·'
            // kabul etmez, 32 karakteri aşanı düşürür, nokta içeren 24
            // üstünü düşürür. Paketli adres ÜÇÜNE birden takılıyor ve
            // `emit` içinde SESSİZCE düşürülüyordu.
            //
            // Aracın başarısızlığı başarısıyla aynı şekle sahipti: ekranda
            // "adres yok" ile "takılma yok" AYNI görünüyordu
            // ([[feedback_vakum_basari]]). Nöbet de yeşildi çünkü VARLIK
            // soruyordu ([[feedback_varlik_sorgusu_kordur]]).
            //
            // ⚠ KAPI GEVŞETİLMEZ — o bir PII kalkanıdır. Ölçüm onun
            //   ÜSTÜNDEN değil ALTINDAN geçer: her yüzey KENDİ anahtarında.
            let adresler = hitchNeredeMs.sorted { $0.value > $1.value }.prefix(3)
            var props: [String: String] = [
                    // 🔴 PENCERE değerleri — oturum-boyu/anlık DEĞİL.
                    // Gönderimden sonra sıfırlanırlar (aşağıda); her örnek
                    // KENDİ 30 saniyesini anlatır. Eski davranış prod'da 112
                    // örneğin 112'sine aynı sayıyı yazdırmıştı.
                    "minFps": String(Int(gonderimMinFps.rounded())),
                    "hitchMsPerSec": String(format: "%.1f", gonderimHitchMax),
                    // Apple `hitch time ratio` karşılığı — eşik (≤5) YALNIZ
                    // buna uygulanır. `hitchOrt ≤ hitchMsPerSec` her örnekte
                    // doğru olmalıdır (ortalama max'ı geçemez); bu, hesabın
                    // kendi tutarlılık testidir.
                    "hitchOrt": String(format: "%.1f",
                        gonderimHitchSay > 0 ? gonderimHitchTop / Double(gonderimHitchSay) : 0),
                    "windows": String(windowsSeen),
                    // Hitch'in NEREDE olduğunu söyleyen tek alan. Bu olmadan
                    // ölçüm bir alarm, ama bir adres değildir.
                    "ekran": UserDefaults.standard.string(forKey: "perf.ekran") ?? "kok",
                    // 🔴 KAÇ AYRI YÜZEYDE takıldı. "0" DA BİR ÖLÇÜMDÜR: bu alan
                    // olmadan "alanı hiç taşımayan eski build" ile "takılma
                    // olmadı" ayırt edilemez ve ayırt edilemeyen iki hâl bir
                    // ölçüm değildir. Adreslerin kendisi `hnA/hnB/hnC`
                    // anahtarlarında, KAPIDAN GEÇECEK boyda gönderilir.
                    "hitchYuzeySay": String(hitchNeredeMs.count),
                    // 🔴 FAZ — hitch'in NE ZAMAN olduğu (2026-08-24 gerçek prod
                    // ölçümü sonrası eklendi): `settings`in %62'sinde hitch 0
                    // ama en kötüsü 962 ms/s. `w` kümülatif pencere sayısı
                    // olduğundan sıralı olsa da tek başına "açılış" ile "uzun
                    // oturumun ortası"nı ayıramaz — bu alan onu ayırır.
                    //   acilis  = ilk ~30 sn  (w ≤ 60)
                    //   orta    = 30–180 sn   (60 < w ≤ 360)
                    //   uzun    = 180 sn+     (w > 360)
                    "faz": windowsSeen <= 60 ? "acilis"
                        : windowsSeen <= 360 ? "orta" : "uzun",
                    // Bu 30 sn'de kaç PriceStore yayını oldu — hipotez kanıtı.
                    // Yüksek + hitch yüksek = kaynak PriceStore. Düşük + hitch
                    // yüksek = kaynak başka; hipotez çürür ve BLOK B başka
                    // yere hedeflenir.
                    "priceStorePub": {
                        // İlk çağrıda yayinBasi=0 → fark = mutlak sayaç
                        // (o oturumda o ana kadarki toplam). Sonraki
                        // çağrılarda son pencereden bu yana ARTIŞ.
                        let simdi = PriceStore.shared.yayinSayaci
                        let fark = simdi &- yayinBasi
                        yayinBasi = simdi
                        return String(fark)
                    }(),
            ]
            // Her yüzey ÜÇ anahtar: adı · toplam ms · takılma adedi. Üçü de
            // tek başına kapıdan geçer (ad kırpılır, sayılar zaten rakam).
            for (sira, parca) in adresler.enumerated() {
                let harf = sira == 0 ? "A" : (sira == 1 ? "B" : "C")
                props["hn" + harf] = Self.guvenliAd(parca.key)
                props["hn" + harf + "ms"] = String(Int(parca.value.rounded()))
                props["hn" + harf + "n"] = String(hitchNeredeSay[parca.key] ?? 0)
            }
            FunnelTelemetry.shared.emit(.perfSample, props: props)
            // 🔴 PENCERE SIFIRLAMA — gönderimin AYRILMAZ parçası. Bu iki satır
            // olmadan alanlar "oturum boyu en kötü"ye dönüşür ve prod'da
            // ölçülen kusur (112 örnek, tek değer) aynen geri gelir.
            // `pencere_sifirlama_guard` bunu çiviler.
            gonderimMinFps = 0
            gonderimHitchMax = 0
            gonderimHitchTop = 0
            gonderimHitchSay = 0
            // Adres defteri de PENCERE değeridir — sıfırlanmazsa "oturum boyu en ağır
            // yüzey"e dönüşür ve 112 örneğin 112'sinde aynı adı taşır (aynı kusurun üçüncü ikizi).
            hitchNeredeMs = [:]
            hitchNeredeSay = [:]
        }
    }
}

// MARK: - Görsel gövde (yalnız ayrı pencerede yaşar)

private struct FPSCounterBody: View {
    @StateObject private var monitor = FPSMonitor()

    private var maxHz: Double { Double(UIScreen.main.maximumFramesPerSecond) }

    /// İlk gerçek taban yazılana kadar (ısınma penceresi) anlık fps aynalanır.
    /// Kalıcı "0" basmak ölçümü YANLIŞ okutur — taban sıfırmış gibi görünür,
    /// oysa henüz tek bir örnek bile yoktur.
    private var displayMinFps: Double { monitor.minFps > 0 ? monitor.minFps : monitor.fps }

    /// Kadans yarısının şiddeti: 0 = tam akıcı, 1 = orta, 2 = bütçe aşımı.
    /// Anlık NOMİNAL kadansa göre ölçülür (Low Power Mode 60Hz kilidi = 60'ta
    /// YEŞİL; sabit panel tavanına karşı değil). Fallback: UIScreen tavanı.
    private func fpsSeverity(_ value: Double) -> Int {
        let nominal = monitor.expectedFPS > 0 ? monitor.expectedFPS : maxHz
        if value >= nominal * 0.92 { return 0 }
        if value >= nominal * 0.75 { return 1 }
        return 2
    }

    /// Hitch yarısının şiddeti — Apple'ın SABİT eşikleri (5 / 10 ms/s). Bu yarı
    /// oransal DEĞİLDİR: 60Hz'e kilitli bir panelde de kaçırılan teslim tarihi
    /// aynı milisaniyedir, kadansa göre affedilmez.
    private var hitchSeverity: Int {
        if monitor.hitchMsPerSec <= 5 { return 0 }
        if monitor.hitchMsPerSec <= 10 { return 1 }
        return 2
    }

    private func color(_ severity: Int) -> Color {
        switch severity {
        case 0: return Color.statusOk           // tam akıcı
        case 1: return Color.brandAmberBright   // orta
        default:
            // `statusAlarm`, `ItemTier.primalAncient.nameColor` ile AYNI hex'i
            // taşır (F87171) ama aynı şey DEĞİLDİR: burada anlamı "kare bütçesi
            // aşıldı", orada "eşyanın en üst basamağı". Bir denetim bu ikisini
            // aynı token'da birleştirmeye kalkarsa: REDDEDİLİR.
            return Color.statusAlarm            // bütçe aşımı
        }
    }

    private var statusColor: Color { color(fpsSeverity(monitor.fps)) }

    /// Kapsülün kendisi KRİTERİN TAMAMINI gösterir: taban fps ve hitch iki ayrı
    /// yarıdır, hüküm KESİŞİMLERİDİR — yani en kötü yarı. Böylece "yeşil kapsül"
    /// tek başına "min fps ≥ 110 VE hitch ≤ 5 ms/s" demektir; anlık fps'in o an
    /// 120 yazıyor olması hükmü yeşile çeviremez.
    private var verdictColor: Color { color(max(fpsSeverity(displayMinFps), hitchSeverity)) }

    var body: some View {
        HStack(spacing: normalizeWidth(4)) {
            Circle()
                .fill(statusColor)
                .frame(width: normalize(5), height: normalize(5))
            Text("\(Int(monitor.fps.rounded()))")
                .font(.system(size: normalize(13), weight: .bold, design: .monospaced))
                .foregroundStyle(statusColor)
                .contentTransition(.numericText())
            Text(AppLocale.t("etiket.fps"))
                .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                .foregroundStyle(Color.rdlSoluk)
            Text(String(format: "%.1f ms", monitor.frameMs))
                .font(.system(size: normalize(9), weight: .semibold, design: .monospaced))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
            // Kriterin İKİ yarısı ayrı ayrı ve kendi rengiyle basılır — hangi
            // yarının düştüğü tek bakışta okunsun diye. H = hitch ms/s (≤ 5),
            // min = gözlenen en kötü pencere (≥ 110).
            Text(String(format: "H %.1f", monitor.hitchMsPerSec))
                .font(.system(size: normalize(9), weight: .semibold, design: .monospaced))
                .foregroundStyle(color(hitchSeverity))
                .contentTransition(.numericText())
            // `verbatim:` bilerek — enterpolasyonlu `Text("…")` SwiftUI'da
            // LocalizedStringKey başlatıcısına gider ve sözlükte olmayan bir
            // anahtar ("min %lld") arar. Bu bir GELİŞTİRİCİ aleti; çeviri
            // envanterine hayalet anahtar sokmaz.
            Text(verbatim: "min \(Int(displayMinFps.rounded()))")
                .font(.system(size: normalize(9), weight: .semibold, design: .monospaced))
                .foregroundStyle(color(fpsSeverity(displayMinFps)))
                .contentTransition(.numericText())
                .skTekSatir()
        }
        .padding(.horizontal, normalizeWidth(8))
        .padding(.vertical, normalizeHeight(4))
        .background(
            Capsule()
                .fill(Color.black.opacity(0.55))
                .overlay(Capsule().stroke(verdictColor.opacity(0.35), lineWidth: 1))
        )
        .onAppear { monitor.start() }
        .onDisappear { monitor.stop() }
        // Arka planda link'i durdur (minimum enerji) — ayrı pencerede scenePhase
        // güvenilmez; UIApplication lifecycle notification'ları kullanılır.
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)) { _ in
            monitor.stop()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            monitor.start()
        }
    }
}
