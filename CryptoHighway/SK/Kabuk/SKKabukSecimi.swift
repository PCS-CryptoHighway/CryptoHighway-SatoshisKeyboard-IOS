//
//  SKKabukSecimi.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu (M1-B4)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Hangi kabuk AÇIK: Classic mı, Satoshi's Keyboard mı. Anahtarın üç yeri
//  (Ayarlar › Mode · 2.0'ın ilk açılış kartı · iki çekmecenin tepesi) bu TEK
//  nesneyi yazar; `SKKabukKapisi` onu okur. Üç yüzey, tek gerçek.
//
//  ═══ NİYE ARTIK `static let` DEĞİL — B2'NİN HÜKMÜ BURADA KAPANDI ══════════
//  M1-B2'de kabuk seçimi `KabukModu.aktif` adlı bir `static let`ti ve kendi
//  yorumu şöyle diyordu: *"kabuk değişimi kök ağacını yeniden kurar, yani bir
//  `@Published` olarak yaşaması anlamsız ve pahalı olurdu."* O cümle
//  ANAHTARI OLMAYAN bir kabuk için doğruydu. B4 anahtarı koydu ve Reader'ın
//  1c hükmü açık: *"kök canlı yeniden kurulsun; 'uygulamayı yeniden başlat'
//  yazısı YOK."* Oyuncuya "çık ve tekrar gir" demek hüküm 38'in
//  ("ucuz durmayacak") tam karşıtı olurdu.
//
//  ═══ NİYE KÖKÜN ÜSTÜNDE, TabView'IN İÇİNDE DEĞİL ══════════════════════════
//  `root_purity_guard`ın kapattığı kusur *"TabView İÇİNDEKİ bir ekran
//  gövdesine reaktif modifier"*tir. Bu aboneliğin tek okuyucusu
//  `SKKabukKapisi`dir ve o kapı TabView'ın ÜSTÜNDEDİR
//  (`AppCoordinator.startMainFlow`). Yayın geldiğinde yeniden değerlendirilen
//  şey bir TabView'ın gövdesi değil, HANGİ TabView'ın kurulacağıdır — desen
//  yapısal olarak başkadır ve bu nöbetin kendi tarifidir, bir umut değil.
//
//  ⚠ KABUK DEĞİŞİMİ UCUZ DEĞİLDİR VE OLMAMALIDIR: eski kabuğun bütün `@State`i
//    yıkılır. Doğrusu budur — iki kabuk İKİ AYRI KÖKTÜR, birinin yarıda kalmış
//    yığını ötekine taşınmaz. ⚠ Bu cümle 2026-09-22'ye kadar YALNIZ `@State`
//    için doğruydu: router'ın beş yığını ve `activeTab`i ortak nesnede
//    yaşıyor ve TAŞINIYORDU (denetim #43). Artık `sec(_:)` router'ı sıfırlar. Değişim oyuncunun kendi dokunuşuyla ve seyrek
//    olur; her karede değil.
//

import Foundation
import Combine

@MainActor
final class SKKabukSecimi: ObservableObject {

    static let ortak = SKKabukSecimi()

    /// Açık kabuk. `private(set)` — yazmanın tek yolu `sec(_:)`, çünkü
    /// kalıcılık ile ekrandaki hâlin ayrışması bu deponun "iki gerçek"
    /// sınıfıdır.
    @Published private(set) var mod: KabukModu

    private init() {
        mod = KabukModu.baslangic
        // ⓘ kataloğu kabuğun SK olduğu öğrenilir öğrenilmez çözülmeye başlar
        // (2026-10-08): kök kurulana dek geçen süre kataloğun payına yazılır,
        // ilk kare ⓘ'leriyle gelir. Classic'te başlamaz; SK'ye dönüşte
        // `SKKokKabuk.onAppear` başlatır (aynı çağrı, süreç başına bir kez).
        if mod == .sk { SKBilgiKatalog.onyukle() }
    }

    /// İki kabuğun paylaştığı router (denetim #43). `AppCoordinator` her ana
    /// akış kurulumunda bağlar; zayıf, çünkü router'ın sahibi o.
    private weak var router: MainFlowRouter?

    func bagla(_ router: MainFlowRouter) { self.router = router }

    #if DEBUG
    /// Yalnız `-sk_kok_probe` ölçüm kapısı okur (`SKKareProbu`). RELEASE'te yok.
    var probeRouter: MainFlowRouter? { router }
    #endif

    func sec(_ yeni: KabukModu) {
        // Kalıcılık guard'dan ÖNCE (DENETIM-M1B #66): "STAY IN CLASSIC" o an
        // zaten Classic'teyken seçilir; guard yazımı da atlıyordu ve cevap
        // yalnız varsayılanın `.classic` olmasına dayanıyordu. Varsayılan bir
        // gün `.sk` olursa o oyuncu sessizce SK'ye taşınırdı.
        UserDefaults.standard.set(yeni.rawValue, forKey: KabukModu.anahtar)
        guard yeni != mod else { return }
        // ⚠ SIRA BİLEREK: router `mod`dan ÖNCE sıfırlanır — yeni kök kurulurken
        //   eski kabuğun yığınları ve sekmesi artık yoktur (gerekçe:
        //   `MainFlowRouter.kabukDegisimindeSifirla`).
        router?.kabukDegisimindeSifirla()
        // Tema kapsamı da `mod`dan ÖNCE: yeni kök kendi temasıyla kurulur (1b).
        TemaYonetici.ortak.kapsamSec(yeni)
        mod = yeni
    }
}

// MARK: - 2.0'ın ilk açılış kartı

/// Mevcut hesapların 2.0'ı ilk açtığında bir kez gördüğü kart (plan §0.3,
/// h.46): *"Satoshi's Keyboard geldi · Dene / Classic'te kal."*
///
/// ⚠ YENİ OYUNCUYA SORULMAZ (§0.3). Bugün bunun kapısı `yanitlandi`dır ve
///   kapıyı kapatacak olan M1-C'dir: uyanış SK kabuğunda biter, yani uyanışı
///   tamamlayan oyuncu için son adım `yanitla(.sk)` çağırır ve kart hiç
///   doğmaz. Bugün uyanış YOK — bu yüzden kart bugün TestFlight'taki herkese
///   bir kez çıkar, ve bu doğrudur: bugün 2.0'ı açan herkes zaten 1.3'ten
///   gelen biridir.
///
/// ⚠ TEK ANAHTAR, ÜÇ HÂL. Ayrı bir "gösterildi mi" bayrağı YOK: cevabın
///   kendisi zaten gösterildiğini söyler. İki bayrak iki gerçektir ve
///   ayrışabilirler.
enum SKKabukKarti {

    static let anahtar = "sk_kabuk_karti"

    /// Kart daha önce cevaplandı mı. Boş dize = hiç sorulmadı.
    static var yanitlandi: Bool {
        !(UserDefaults.standard.string(forKey: anahtar) ?? "").isEmpty
    }

    /// Kartın cevabı. Kabuğu da BURADAN değiştirir: kartın iki düğmesi ile
    /// çekmecenin anahtarı aynı kapıdan geçsin, yoksa "Dene"nin yaptığı şey
    /// ile anahtarın yaptığı şey bir gün ayrışır.
    @MainActor
    static func yanitla(_ secilen: KabukModu) {
        UserDefaults.standard.set(secilen.rawValue, forKey: anahtar)
        // Kabuk anahtarı da her durumda AÇIKÇA yazılır (#66); `sec` de yazar,
        // bu satır cevabın kalıcılığını tek çağrıya bağlamamak için.
        UserDefaults.standard.set(secilen.rawValue, forKey: KabukModu.anahtar)
        SKKabukSecimi.ortak.sec(secilen)
    }
}
