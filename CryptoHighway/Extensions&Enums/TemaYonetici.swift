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
//   3. Varsayılan `.pro` — **bugünkü görünüm**. Bu katman görünümü
//      değiştirmemeli; Pro teması bugünkü CH'nin kendisidir.
//
//  ⚠ AÇILIŞ TEMASI AÇIK HÜKÜM (Reader'a): plan §0.3 lansmanda ilk seçicide
//    Default + Simple diyor. Varsayılanı Default'a çevirmek TEK SATIRdır
//    (`varsayilanTema`), ama o gün bütün ekranlar yeni tokenlere göçmüş
//    olmalı — yoksa yarısı Default yarısı bugünkü görünür. Karar gelmeden
//    değiştirilmez.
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

    /// Bugünkü görünüm. Değiştirmek bir ürün kararıdır (dosya başlığı).
    static let varsayilanTema: SKTema = .pro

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

    /// Ekrana giden tema: SK'de seçilen, Classic'te sabit.
    var etkinTema: SKTema { kapsam == .classic ? Self.classicTema : tema }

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
    static var yazi: SKYaziPreseti {
        ortak.kapsam == .classic ? classicTema.yazi : (ortak.yaziSecimi?.preset ?? ortak.tema.yazi)
    }
    static var olcu: SKOlcu { ortak.etkinTema.olcu }
}
