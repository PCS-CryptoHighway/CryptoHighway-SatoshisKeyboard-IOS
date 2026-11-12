//
//  TemaYonetici.swift
//  CryptoHighway
//
//  TEMA İMLECİ — hangi temanın yürürlükte olduğunu bilen TEK yer
//  ============================================================
//
//  Renk/punto/ölçü token'ları buradan okur; oyun kodu temayı SORMAZ, rolü
//  okur. Tek imleç olmasının sebebi ölçülebilirlik: "bu ekran hangi temada
//  çizildi" sorusunun tek bir cevabı olur.
//
//  ═══ ÜÇ KALDIRAÇ (öncelik sırasıyla) ═══════════════════════════════════
//   1. `-sk_tema <ad>` BAŞLATMA ARGÜMANI — ölçüm koşuları için.
//      `UserDefaults`un ARGÜMAN ALANI kalıcı alanı YENER; ayrı bir kod
//      yolu gerekmez. (Bu deponun kayıtlı dersi: `-AppleLanguages` ve
//      `simctl spawn defaults write` ÜÇ KEZ yanlış kaldıraçtı; doğru olan
//      `-anahtar değer` başlatma argümanıdır — `scripts/sim-probe.sh`
//      başlığındaki ölçüm.)
//   2. `UserDefaults` `sk_tema` anahtarı — oyuncunun seçimi (Ayarlar › Look
//      anahtarı M1-B4'te bağlanır; bugün yazan yok, okuyan var).
//   3. Varsayılan `.varsayilan` (Default) — lansman görünümü (X95, 2026-11-10).
//      Pro teması bugünkü CH'nin kendisidir ve Classic'te sabit kalır.
//
//  ⚠ AÇILIŞ TEMASI (X95, 2026-11-10): plan §0.3 lansman varsayılanı Default.
//    Çevrilmeden önce 97 ekran × EN/TR Default'ta çekildi (DENETIM-X95):
//    görünür kopukluk zeminsiz itilen ekranlardı (pencere siyahı); zemin
//    `SKItilenKabuk`ta tek yerden verildi. Statik taraf (asset ve sabit hex
//    renkleri) koyu Default'ta görünür bozulma vermedi; açık temalara (Simple,
//    Focus) göç ayrı dilimdir, `tema_gocu_guard` mandalı yeni sabit rengi durdurur.
//
//  ⚠ CANLI DEĞİŞİM: `@Published` var, yani temayı gözleyen görünüm anında
//    yeniden çizilir. Bugün token'ları OKUYAN yerlerin çoğu (`Color.brandCyan`
//    gibi statikler) gözlemci DEĞİLDİR — o yüzden bugün tema değişimi
//    yeniden açılışla tam olur. Tam canlı geçiş Ayarlar anahtarıyla birlikte
//    (M1-B4) bağlanır; burada iddia edilmiyor, YAZILIYOR.
//

import Foundation
import Combine

final class TemaYonetici: ObservableObject {
    /// Tek imleç.
    static let ortak = TemaYonetici()

    /// Lansman görünümü: Default (plan §0.3 · X95, 2026-11-10). Classic
    /// bundan etkilenmez (`classicTema`). Değiştirmek bir ürün kararıdır.
    static let varsayilanTema: SKTema = .varsayilan

    /// `UserDefaults` anahtarı **ve** başlatma argümanının adı.
    static let anahtar = "sk_tema"

    @Published private(set) var tema: SKTema

    /// Yazı seçimi (h.53 eşik seçicisi). `nil` = "Auto": temanın preseti.
    /// Anahtar yoksa bugünkü görünüm aynen (temanın kendi yazısı).
    static let yaziAnahtari = "sk_yazi"
    @Published private(set) var yaziSecimi: SKYaziSecimi?

    /// Hangi kabuk giyiyor (1b · Reader "düzelt", 2026-09-25): tema yalnız
    /// SK kabuğunu boyar; Classic her zaman bugünkü görünümü (`classicTema`)
    /// giyer. Kök kurulurken yazılır (`kapsamSec`); oyun kodu okumaz.
    @Published private(set) var kapsam: KabukModu

    /// GİRİŞ AKIŞI (X130, 2026-11-12): giriş zinciri (karşılama · Sign in ·
    /// hesap açma · şifre) HİÇBİR kabuğun içinde değildir; SK kabuğundan önce
    /// açılır. Önce `kapsam` açılışta Classic olduğu için giriş her temada Pro
    /// çiziliyordu (T3 ölçümü). Akış açıkken tema oyuncunun seçimidir, seçim
    /// yoksa varsayılan (Default). `AppCoordinator.startAuthFlow` açar,
    /// `startMainFlow` kapatır; Classic kabuğu girişten sonra yine Pro.
    @Published private(set) var girisAkisi = false

    /// Classic'in sabit teması = bugünkü CH (Pro: palet + yazı + ölçü).
    /// Classic lite; seçim ona sızmaz (plan §0.3 "Classic modu").
    static let classicTema: SKTema = .pro

    private init() {
        tema = Self.okunanTema()
        kapsam = KabukModu.baslangic
        yaziSecimi = UserDefaults.standard.string(forKey: Self.yaziAnahtari).flatMap(SKYaziSecimi.init(rawValue:))
        #if DEBUG
        // ÖLÇÜM İZİ (yalnız DEBUG) — "tema argümanı uygulandı mı" sorusunun
        // tahminle değil KAYITLA cevaplanması için. Bu deponun kayıtlı dersi:
        // bir kaldıraç üç kez yanlış seçildi ve araç "çalışıyor" sanıldı,
        // çünkü cevap her koşuda aynıydı (`scripts/sim-probe.sh` başlığı).
        // Kare karşılaştırması "fark yok" derken iki şeyi ayırt edemez:
        // tema uygulanmadı mı, yoksa o ekranda temaya bağlı token yok mu?
        print("[tema] yürürlükte=\(tema.rawValue) kapsam=\(kapsam.rawValue) argüman=\(UserDefaults.standard.string(forKey: Self.anahtar) ?? "—")")
        #endif
    }

    /// Argüman alanı → kalıcı alan → varsayılan. Tanınmayan ad SESSİZCE
    /// varsayılana düşer (bir yazım hatası uygulamayı kapatmaz), ama DEBUG'da
    /// `assertionFailure` ile geliştiriciye bağırır: ölçüm koşusunda yanlış
    /// yazılmış bir tema adı "fark yok" diye raporlanmamalı.
    private static func okunanTema() -> SKTema {
        guard let ad = UserDefaults.standard.string(forKey: anahtar),
              !ad.isEmpty else { return varsayilanTema }
        guard let t = SKTema(rawValue: ad) else {
            assertionFailure("Tanınmayan tema adı: \"\(ad)\" — \(SKTema.allCases.map(\.rawValue))")
            return varsayilanTema
        }
        return t
    }

    /// Kök kurulurken çağrılır: açılış (`init`) · `SKKabukSecimi.sec` ·
    /// `AppCoordinator.startMainFlow` · SK eşiği. Kalıcı değildir; kalıcı
    /// kabuk seçimi `SKKabukSecimi`nin işidir.
    func kapsamSec(_ yeni: KabukModu) {
        guard yeni != kapsam else { return }
        kapsam = yeni
    }

    /// Giriş akışı açık/kapalı (yalnız `AppCoordinator`).
    func girisAkisiSec(_ acik: Bool) {
        guard acik != girisAkisi else { return }
        girisAkisi = acik
    }

    /// Ekrana giden tema: giriş akışında ve SK'de seçilen, Classic'te sabit.
    var etkinTema: SKTema { !girisAkisi && kapsam == .classic ? Self.classicTema : tema }

    /// Oyuncunun/ayarın seçimi. Kalıcı alana yazar.
    func sec(_ yeni: SKTema) {
        guard yeni != tema else { return }
        UserDefaults.standard.set(yeni.rawValue, forKey: Self.anahtar)
        tema = yeni
    }

    /// Oyuncunun yazı seçimi; `nil` = Auto (anahtar silinir).
    func yaziSec(_ yeni: SKYaziSecimi?) {
        guard yeni != yaziSecimi else { return }
        if let yeni {
            UserDefaults.standard.set(yeni.rawValue, forKey: Self.yaziAnahtari)
        } else {
            UserDefaults.standard.removeObject(forKey: Self.yaziAnahtari)
        }
        yaziSecimi = yeni
    }

    // MARK: - Token'ların okuduğu kestirmeler
    //
    // Statik token'lar (`Color.brandCyan`, `RDLOlcu.aktif`…) her çağrıda
    // buradan okur. Singleton erişimi ucuzdur; ölçülen tek maliyet bir
    // sözlük araması değil, bir `switch`tir.
    //
    // Üçü de `etkinTema`dan okur: Classic'te seçim (tema ve yazı) YOK sayılır.
    static var palet: SKPalet { ortak.etkinTema.palet }

    // ═══ DERİNLİK (h.49 · M1-E mimari notu §9 D4, KARAR 16) ═══════════════
    //
    // Ekran zemininden bir kademe içerde duran yüzey: oda zemini, sahne
    // perdesi, hero arka planı. Bugün bu iş dokuz ayrı kör lacivertle
    // yapılıyor (`colorTabBar` 83 · `zeminBosluk` · `deepNavy`…) ve açık
    // temada hepsi koyu kalıyor (harita K1–K4).
    //
    // TEK FORMÜL, TEK YER: derinlik = zemin ile metin arasında %6. Koyu
    // temada zeminden biraz açık, açık temada biraz koyu — palete dokuz el
    // rengi yazılmaz (D4: "ayrı dokuz el rengi = ikinci stil kaynağı").
    // Tablo AÇILIŞTA BİR KEZ kurulur (`static let`); body'de formül yok
    // (perf bütçesi §6 "derinlik hesabı açılışta bir kez").
    //
    // ⚠ Pro'nun DERİNLİĞİ bu tablodan OKUNMAZ: Pro = bugünkü görünüm, bugünkü
    //   derinlik `colorTabBar` #031822'dir; o dal `Color.rdlDerinlik`de
    //   (Color.swift'in "Pro → asset" deseni). Tablo Pro için de hesaplanır
    //   (formül eksiksiz kalsın) ama Pro'da çağıran yok.
    // ⚠ AÇIK TEMADA DERİNLİK = ZEMİN (M1-E E1-4, ölçüldü): %6 formülü Simple'da
    //   F1F1F1 veriyordu — kartın (F4F4F5) KOYUSU; kart derinlik üstünde kayboldu
    //   (GamesHub Simple karesi, `karne/m1e/e1/h2`). M0 Simple/Focus'ta ikinci bir
    //   zemin yok: gövde #FFFFFF, panel #F4F4F5 + hairline (`--line`). Formül koyu
    //   temalarda aynen; açık temada tablo zemini yazar. Rol sırası açıkta:
    //   zemin FFFFFF < kart F4F4F5 < girdi EBEBED (koyulaşan = derinleşen).
    static let derinlikTablosu: [SKTema: String] = Dictionary(
        uniqueKeysWithValues: SKTema.allCases.map { t in
            (t, t.acik ? t.palet.zemin : karisim(t.palet.zemin, t.palet.metin, oran: derinlikOrani))
        }
    )
    /// %6 — M0 tema tahtasında ölçülen zemin↔panel adımına en yakın tek
    /// oran (Default: zemin 031822 → panel 0A2230 ≈ metine doğru %5–7).
    static let derinlikOrani = 0.06
    static var derinlik: String { derinlikTablosu[ortak.etkinTema] ?? palet.zemin }

    /// İki 6 haneli hex'in doğrusal karışımı (sRGB kanal başına). Tema
    /// değerleri dizedir (SKTema başlığındaki kapı gerekçesi); karışım da
    /// dize döner, `Color`a çevirme kanon dosyasının işidir.
    static func karisim(_ a: String, _ b: String, oran: Double) -> String {
        guard let x = UInt32(a, radix: 16), let y = UInt32(b, radix: 16) else { return a }
        func k(_ s: UInt32) -> UInt32 {
            let p = Double((x >> s) & 0xFF), q = Double((y >> s) & 0xFF)
            return UInt32((p + (q - p) * oran).rounded()) & 0xFF
        }
        return String(format: "%02X%02X%02X", k(16), k(8), k(0))
    }

    static var yazi: SKYaziPreseti {
        ortak.kapsam == .classic ? classicTema.yazi : (ortak.yaziSecimi?.preset ?? ortak.tema.yazi)
    }
    static var olcu: SKOlcu { ortak.etkinTema.olcu }
}
