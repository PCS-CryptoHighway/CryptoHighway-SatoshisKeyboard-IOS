//
//  SKBilgiKatalog.swift
//  CryptoHighway · Satoshi's Keyboard · ⓘ sistemi (M1-B3)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  195 bilgi sayfasının uygulama içindeki okuyucusu. Sayfalar JSON'dur ve
//  uygulamanın KAYNAĞINDA durur (`SK/Bilgi/icerik/`); ağ yoktur.
//
//  ═══ NİYE JSON, NİYE SWIFT DEĞİL (Reader kararı 2026-09-22, K1=A) ═════════
//  Üç yol vardı ve ikisi ölçülerek elendi:
//   · Swift'e çevirmek — 191 sayfa × sekiz alan tek bir literal ağacı demek;
//     M1-B2'de `-warn-long-expression-type-checking=300` ile ÖLÇÜLEN tip
//     denetleyicisi bütçesini ikinci kez zorlardı.
//   · Sunucudan çekmek — ⓘ bir AÇIKLAMADIR, canlı veri değil. İnternetsiz
//     bir telefonda "bu nedir?" sorusunun cevabı kaybolamaz.
//  Kalan yol: kaynak Server'da, kopya burada, ikisini bir nöbet eşitler
//  (`tools/sk-bilgi/ayna.py`). Kopya elle düzenlenirse de kırmızı yanar —
//  "iki gerçek" bu deponun en pahalı kusur sınıfı.
//
//  ═══ İNŞAATÇI NOTLARI OYUNCUYA GÖSTERİLMEZ ════════════════════════════════
//  Katalogda `urun`, `urunKarari` ve `kararRef` alanları var; üçü de bu
//  yapının KENDİ hakkındaki notlarıdır — ürünün ne yapacağı, kararın hangi
//  belgede olduğu. Plan §0.3'ün cümlesi açık: *"oyuncu ekranında inşaatçı
//  notu bulunmaz."* M0 taslağı `kararRef`i basıyordu; bir TASLAK bunu
//  yapabilir, ürün yapamaz.
//
//  Bu yüzden üçü de BURADA OKUNMAZ. Okunmayan bir alan ekrana yanlışlıkla
//  düşemez — bir `if` unutulabilir, olmayan bir `let` unutulamaz.
//
//  ═══ SUSMAZ ═══════════════════════════════════════════════════════════════
//  Bir sayfa bulunamazsa katalog `nil` döner ve çağıran yer ⓘ'yi ÇİZMEZ.
//  Uydurma bir "bu değerin kendi sayfası var" cümlesi basılmaz: olmayan bir
//  açıklamayı var gibi göstermek, hiç göstermemekten kötüdür.
//

import Foundation
import OSLog

// MARK: - Sayfa

// SÖZLEŞME: PAKET-İÇİ — bu JSON bir AĞ YANITI DEĞİLDİR. Kaynağı
// uygulamanın kendi paketidir (`SK/Bilgi/icerik`, Reader kararı K1=A);
// sunucu bu tipi hiç göndermez, göndermesi de gerekmez. `ios_sozlesme_guard`
// bu mührü okur ve alanlarını sunucu deposunda ARAMAZ — aramak yanlış soruyu
// sormak olurdu.
/// Bir ⓘ sayfası. Alan adları katalogla BİREBİRDİR; `CodingKeys` yok, çünkü
/// iki yazım iki gerçektir.
struct SKBilgiSayfa: Decodable {
    let baslik: String
    let nedir: String
    let nasil: [String]?
    /// "IN THIS GAME" bölümü. Kataloğun alan adı tarihsel (`prototip`);
    /// ekranda bölümün adı oyunun kendisidir.
    let prototip: String?
    let dengeler: [String]?

    var nasilSatirlari: [String] { nasil ?? [] }
    var dengeSatirlari: [String] { dengeler ?? [] }
}

// MARK: - Katalog

enum SKBilgiKatalog {

    /// Manifest: hangi dosya aynalı, hangisi yerli. Yükleyici dosya adlarını
    /// BURADAN alır — `Bundle`da "json" arayıp ne bulursa okumaz, çünkü
    /// o yol bir gün başka bir json eklendiğinde sessizce genişlerdi.
    // SÖZLEŞME: PAKET-İÇİ — manifest, paketle birlikte gelir (yukarıdaki
    // gerekçe). Sunucu bir `AYNA.json` üretmez; onu `tools/sk-bilgi/ayna.py`
    // yazar ve aynı betik kaynakla eşitliğini ölçer.
    private struct Ayna: Decodable {
        let aynali: [String: String]
        let yerli: [String: String]
        let sayfa: Int
        /// Onaylı TR gruplarının aynası (`icerik-tr/`, Server `index.json` ›
        /// `tr.onayli`). Eski manifestte yoksa `nil` → TR aynası boş, sayfa EN.
        let aynaliTr: [String: String]?
    }

    // SÖZLEŞME: PAKET-İÇİ — katalog dosyasının kabuğu (yukarıdaki gerekçe).
    private struct Dosya: Decodable {
        let sayfalar: [String: SKBilgiSayfa]
    }

    /// Yükleme sonucu — sayı da taşınır, çünkü "195 sayfa var" bir İDDİA
    /// değil ölçüm olmalı (`SKBilgiTanisi` bunu ekrana basabilir).
    struct Tani {
        let sayfa: [String: SKBilgiSayfa]
        let beklenenSayfa: Int
        let eksikDosya: [String]

        var saglam: Bool { eksikDosya.isEmpty && sayfa.count == beklenenSayfa }
    }

    private static let tani: Tani = yukle()

    /// Katalog HAZIR mı — bloklamayan bakış (DENETIM-M1B #49). `tani` bir
    /// `static let`tir: ilk okuyan iş parçacığı çözümü bekler. İlk SK
    /// karesindeki ⓘ düğmeleri bunu okur ve katalog gelene dek çizilmez;
    /// `sayfa(_:)` çağıran (sayfa açma, kare argümanı) yine bekler.
    @MainActor
    final class Durum: ObservableObject {
        static let ortak = Durum()
        @Published fileprivate(set) var hazir = false
        private init() {}
    }

    private static var onyuklemeBasladi = false

    /// Yükleme SÜRESİ günlüğe yazılır (2026-10-08: TR karesinde ⓘ 10–25 sn
    /// geç geldi; ölçülmeden onarılamazdı). Dört sayı: görevin başlamayı
    /// BEKLEDİĞİ süre (zamanlayıcı açlığı), EN, TR ayna, TR kabuk çözümü.
    /// Okuma: `log stream --predicate 'subsystem == "sk.bilgi"'`.
    private static let gunluk = Logger(subsystem: "sk.bilgi", category: "katalog")

    private static func ms(_ d: Duration) -> Int {
        Int(d.components.seconds) * 1000 + Int(d.components.attoseconds / 1_000_000_000_000_000)
    }

    /// Kataloğu ARKA PLANDA çöz; bitince `Durum.ortak.hazir` yayınlanır.
    /// Süreç başına bir kez; ikinci çağrı boş döner.
    ///
    /// ⚠ ÖNCELİK `.userInitiated`, `.utility` DEĞİL (2026-10-08). Katalog
    ///   ilk SK karesinin ⓘ'lerini besler: oyuncunun baktığı şeydir, bir
    ///   temizlik işi değil. `.utility` yüklü makinede (sim turu, yük ~90)
    ///   saniyelerce sıra beklemişti; 271 sayfanın çözümü ölçüldü 0,18–1,0 sn.
    ///   Çağıran iki yer: `SKKabukSecimi.init` (kabuk SK ise, kök kurulmadan
    ///   önce) ve `SKKokKabuk.onAppear` (kabuk Classic'ten SK'ye dönünce).
    ///   Ana iş parçacığı yine bloklanmaz (DENETIM-M1B #49 korunur).
    @MainActor
    static func onyukle() {
        guard !onyuklemeBasladi else { return }
        onyuklemeBasladi = true
        let istek = ContinuousClock.now
        gunluk.notice("önyükleme istendi · dil \(AppLocale.code, privacy: .public)")
        Task.detached(priority: .userInitiated) {
            let basla = ContinuousClock.now
            let t = tani
            let enBitti = ContinuousClock.now
            let ayna = trAyna
            let aynaBitti = ContinuousClock.now
            let kabuk = trKabuk
            let kabukBitti = ContinuousClock.now
            gunluk.notice("katalog çözüldü · bekleme \(ms(basla - istek)) ms · EN \(t.sayfa.count) sayfa \(ms(enBitti - basla)) ms · TR ayna \(ayna.count) \(ms(aynaBitti - enBitti)) ms · TR kabuk \(kabuk.count) \(ms(kabukBitti - aynaBitti)) ms · toplam \(ms(kabukBitti - istek)) ms")
            await MainActor.run {
                Durum.ortak.hazir = true
                gunluk.notice("hazır yayınlandı · istekten \(ms(ContinuousClock.now - istek)) ms")
            }
        }
    }

    /// Sayfayı UYGULAMA dilinde verir. TR'de sıra: (1) kabuğun kendi TR'si
    /// (`icerik-tr/kabuk.icerik.tr.json`, yerli) → (2) aynalı TR — YALNIZ
    /// manifestin `aynaliTr` listesindeki, Server'da `onayli` gruplar
    /// (2026-09-28, TR denetimi 33/34; `terminal` bekliyor) → (3) İngilizce.
    /// Sayfa hiçbir dilde kaybolmaz; onaysız grubun TR'si pakete hiç girmez.
    static func sayfa(_ kimlik: String) -> SKBilgiSayfa? {
        if AppLocale.code.lowercased().hasPrefix("tr") {
            if let tr = trKabuk[kimlik] { return tr }
            if let tr = trAyna[kimlik] { return tr }
        }
        return tani.sayfa[kimlik]
    }

    /// Onaylı aynalı grupların Türkçesi. Dosya adları MANİFESTTEN okunur
    /// (`aynaliTr`) — `icerik-tr/`de ne bulursa okumaz. Çözülemeyen dosya
    /// sessizce atlanır ve o grubun sayfaları İngilizce açılır.
    private static let trAyna: [String: SKBilgiSayfa] = {
        guard let manifestURL = kaynakURL("AYNA", "json"),
              let ham = try? Data(contentsOf: manifestURL),
              let ayna = try? JSONDecoder().decode(Ayna.self, from: ham)
        else { return [:] }
        var toplam: [String: SKBilgiSayfa] = [:]
        for ad in (ayna.aynaliTr ?? [:]).keys.sorted() {
            let taban = (ad as NSString).deletingPathExtension
            guard let url = Bundle.main.url(forResource: taban, withExtension: "json",
                                            subdirectory: "icerik-tr")
                    ?? Bundle.main.url(forResource: taban, withExtension: "json"),
                  let veri = try? Data(contentsOf: url),
                  let dosya = try? JSONDecoder().decode(Dosya.self, from: veri)
            else { continue }
            toplam.merge(dosya.sayfalar) { eski, _ in eski }
        }
        return toplam
    }()

    /// Kabuk sayfalarının Türkçesi. Manifestte DEĞİL, bilerek: `ayna.py`
    /// `icerik/` altındaki her `kabuk.*.json`u manifestle eşler ve yükleyici
    /// manifestteki her dosyanın sayfasını sayar — TR orada olsaydı dört
    /// sayfa iki kez sayılır, katalog "EKSİK" derdi. Dosya yoksa ya da
    /// çözülemezse boş sözlük: sayfa İngilizce açılır, sessiz boşluk olmaz.
    private static let trKabuk: [String: SKBilgiSayfa] = {
        guard let url = Bundle.main.url(forResource: "kabuk.icerik.tr", withExtension: "json",
                                        subdirectory: "icerik-tr")
                ?? Bundle.main.url(forResource: "kabuk.icerik.tr", withExtension: "json"),
              let veri = try? Data(contentsOf: url),
              let dosya = try? JSONDecoder().decode(Dosya.self, from: veri)
        else { return [:] }
        return dosya.sayfalar
    }()

    static var kimlikler: Set<String> { Set(tani.sayfa.keys) }

    static var sayfaSayisi: Int { tani.sayfa.count }

    static var saglikRaporu: String {
        tani.saglam
            ? "ⓘ katalog: \(tani.sayfa.count) sayfa"
            : "ⓘ katalog EKSİK: \(tani.sayfa.count)/\(tani.beklenenSayfa) sayfa"
              + (tani.eksikDosya.isEmpty ? "" : " · kayıp: \(tani.eksikDosya.joined(separator: ", "))")
    }

    // ── Yükleme ──────────────────────────────────────────────────────────

    private static func yukle() -> Tani {
        guard let manifestURL = kaynakURL("AYNA", "json"),
              let ham = try? Data(contentsOf: manifestURL),
              let ayna = try? JSONDecoder().decode(Ayna.self, from: ham)
        else {
            return Tani(sayfa: [:], beklenenSayfa: 0, eksikDosya: ["AYNA.json"])
        }

        var toplam: [String: SKBilgiSayfa] = [:]
        var eksik: [String] = []

        for ad in ayna.aynali.keys.sorted() + ayna.yerli.keys.sorted() {
            let taban = (ad as NSString).deletingPathExtension
            guard let url = kaynakURL(taban, "json"),
                  let veri = try? Data(contentsOf: url),
                  let dosya = try? JSONDecoder().decode(Dosya.self, from: veri)
            else {
                eksik.append(ad)
                continue
            }
            toplam.merge(dosya.sayfalar) { eski, _ in eski }
        }

        return Tani(sayfa: toplam, beklenenSayfa: ayna.sayfa, eksikDosya: eksik)
    }

    /// ⚠ İKİ YERE BİRDEN BAKAR VE SEBEBİ ÖLÇÜLDÜ. Xcode'un senkron klasör
    ///   grubu (`fileSystemSynchronizedGroups`) kaynakları paketin köküne
    ///   düzleyebilir ya da klasör yapısını koruyabilir; hangisini yaptığı
    ///   proje ayarının değil Xcode sürümünün kararıdır. Tek yere bakan bir
    ///   yükleyici, o karar değiştiği gün SESSİZCE boş katalog döndürürdü.
    private static func kaynakURL(_ ad: String, _ uzanti: String) -> URL? {
        Bundle.main.url(forResource: ad, withExtension: uzanti, subdirectory: "icerik")
            ?? Bundle.main.url(forResource: ad, withExtension: uzanti)
    }
}
