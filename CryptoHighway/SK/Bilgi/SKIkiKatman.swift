//
//  SKIkiKatman.swift
//  CryptoHighway · Satoshi's Keyboard · iki katman kuralı (M1-B3)
//
//  ═══ KURAL (plan §0.3 · CryptoTerminal yerleşim B) ════════════════════════
//  *"Yüzey: değer, etiket, aksiyon, tek satır durum. Açıklama: ait olduğu
//   öğenin ⓘ sheet'inde. ⓘ cümlenin yerinde kalır."*
//
//  ═══ NİYE BİLEŞEN, NİYE ÜSLUP DEĞİL ═══════════════════════════════════════
//  Bir üslup kuralı her ekranda yeniden hatırlanmak zorundadır ve bir gün
//  hatırlanmaz. Bir BİLEŞEN kuralı yapısal yapar: `SKYuzeyEtiketi`nin
//  açıklama yazacak bir yuvası YOKTUR — açıklamayı ekrana koymanın yolu
//  kapalıdır, unutulacak bir şey kalmaz.
//
//  ═══ TEK SATIR SÖZLEŞMESİ ════════════════════════════════════════════════
//  `lineLimit(1)` + `minimumScaleFactor(0.76)`. İki sayı da karardır:
//   · Bir etiket KIRILMAZ — iki satıra düşen bir etiket yanındaki değerin
//     hizasını bozar ve kart yüksekliğini oynatır (M0'da ölçüldü).
//   · 0,76 tabanı TR için: TR dizeleri EN'in ~1,3 katına çıkabiliyor
//     (`kisa_yuva_tasma_guard`ın kendi ölçümü) ve 1/1,3 ≈ 0,77. Altına
//     inen bir taban okunaksızlığı gizlemek olurdu; üstü kırpardı.
//
//  ⚠ BU DOSYA `Text`E DEĞİL, ROLE BAĞLIDIR. Rol tablosu §0.3'tedir ve
//    `RDLYaziRolu` onu taşır; buradaki bileşenler yalnız o rolleri ÇAĞIRIR.
//    Punto burada yazılı olsaydı rol tablosunun ikinci bir kopyası doğardı.
//

import SwiftUI

// MARK: - Tek satır sözleşmesi

extension View {
    /// Tek satır sözleşmesi. Kırılmaması KARAR olan her yazı bundan geçer:
    /// etiket · değer · başlık · rozet · satır durumu.
    @ViewBuilder
    func skTekSatir() -> some View {
        #if DEBUG
        // K4 375 pt ölçümü (`SKP10GenislikOlcumu`): yalnız ölçüm çizimi süresince açık, oyuncu yolu bu dalı görmez.
        if SKTekSatirOlcumu.acik {
            SKTekSatirOlcer(icerik: self.lineLimit(1).minimumScaleFactor(SKMetinSozlesmesi.asgariOlcek), ham: self)
        } else {
            self.lineLimit(1).minimumScaleFactor(SKMetinSozlesmesi.asgariOlcek)
        }
        #else
        self.lineLimit(1).minimumScaleFactor(SKMetinSozlesmesi.asgariOlcek)
        #endif
    }
}

#if DEBUG
// SK-TEK-SATIR-OLCUM:BAS
/// K4 375 pt ölçümü (orkestra KARAR 2026-11-06: XCTest + ImageRenderer, canlı hesap yok). Ölçüm kipinde her
/// `skTekSatir` yazısı iki genişlik bırakır: YUVA (yerleşimin ona verdiği) ve DOĞAL (`fixedSize`, kısıtsız). Gereken
/// ölçek = yuva / doğal: ≥ 1 TAM · ≥ `asgariOlcek` ÖLÇEKLİ (sözleşme küçültür, kesmez) · altı KESİK (… ile kesilir).
/// Sarılan cümleler (`skTekSatir` taşımayan) bu ölçüme girmez — sarmak kesmek değildir.
@MainActor
enum SKTekSatirOlcumu {
    static var acik = false
    private(set) static var kayitlar: [Kayit] = []

    struct Kayit: Hashable {
        let dogal: Int
        let yuva: Int
        /// Gereken ölçek (yuva / doğal), 1'de tavan.
        var olcek: Double { dogal <= 0 ? 1 : min(1, Double(yuva) / Double(dogal)) }
    }

    static func basla() { kayitlar = []; acik = true }
    static func bitir() -> [Kayit] { acik = false; return Array(Set(kayitlar)) }
    /// Yarım punto yuvarlama: aynı yazının yinelenen yerleşim geçişleri tek kayıt olur.
    static func kaydet(dogal: CGFloat, yuva: CGFloat) {
        kayitlar.append(Kayit(dogal: Int((dogal * 2).rounded()), yuva: Int((yuva * 2).rounded())))
    }
}

struct SKTekSatirOlcer<Icerik: View, Ham: View>: View {
    let icerik: Icerik
    let ham: Ham

    var body: some View {
        icerik.background(GeometryReader { yuva in
            ham.fixedSize().hidden().background(GeometryReader { dogal in
                let _ = SKTekSatirOlcumu.kaydet(dogal: dogal.size.width, yuva: yuva.size.width)
                Color.clear
            })
        })
    }
}
// SK-TEK-SATIR-OLCUM:SON
#endif

enum SKMetinSozlesmesi {
    /// Tek yer. Değişecekse burada değişir ve `metin_sigma_guard` bunu ölçer.
    static let asgariOlcek: CGFloat = 0.76
    /// Şerit merdiveninin basamakları: tam → taban. Dört basamak; arası
    /// göze görünmeyecek kadar sık, sayısı ölçüm maliyetini küçük tutacak
    /// kadar az (`ViewThatFits` sığanı bulana dek her basamağı ÖLÇER).
    static let seritBasamaklari: [CGFloat] = [1, 0.92, 0.84, asgariOlcek]
}

// MARK: - Şerit sığma merdiveni

/// Tek satır sözleşmesinin ÇOK ÇİPLİ hâli (sk-ustbar-sigma, 2026-10-08).
///
/// Bulgu (kare `karne/ustbar-h2o-entegre/01-ustbar-terminal-tr.png`, 402 pt):
/// üst çubuk şeridi `$ · gold · H2O · 🔥N` bir `ScrollView`de kayıyordu ve
/// kayan bir kapta öneri genişliği SONSUZDUR — çiplerin taşıdığı `skTekSatir`
/// hiç devreye girmez, son çip (seri) sağ solmanın altında kalır. Sözleşme
/// (lineLimit 1 + 0,76'ya kadar ölçek) satır için vardı ama satıra ulaşmıyordu.
///
/// Merdiven: `icerik` önce 1,0'da ölçülür; sığmazsa aynı içerik TEK ORANLA
/// küçültülür (`skYaziOlcegi` ortamı → `rdlYazi` puntoyu ve aralığı çarpar;
/// beş çip beş ayrı puntoda değil, hep aynı puntoda) — basamaklar
/// `SKMetinSozlesmesi.seritBasamaklari`, taban sözleşmenin tabanı. Tabanda da
/// sığmazsa `tasarsa` çizilir: M0'ın kendi davranışı (`chrome.js` topbar
/// `overflow-x-auto`), yani kayan şerit. Eksiltme yok: hiçbir çip gizlenmez,
/// sıralama ve anatomi aynen.
///
/// ⚠ Yan yana esnek kardeşi olan bir satırda (`Spacer`) `.layoutPriority(1)`
///   ile kullanılır; yoksa `HStack` kalan genişliği esnek çocuklar arasında
///   BÖLER ve merdiven yarım genişliğe göre "sığmadı" der (HeaderView'in
///   `ViewThatFits` + `layoutPriority` emsali, 21.144).
struct SKSigmaMerdiveni<Icerik: View, Tasma: View>: View {
    @ViewBuilder let icerik: () -> Icerik
    @ViewBuilder let tasarsa: () -> Tasma

    var body: some View {
        let b = SKMetinSozlesmesi.seritBasamaklari
        ViewThatFits(in: .horizontal) {
            icerik().environment(\.skYaziOlcegi, b[0])
            icerik().environment(\.skYaziOlcegi, b[1])
            icerik().environment(\.skYaziOlcegi, b[2])
            icerik().environment(\.skYaziOlcegi, b[3])
            tasarsa()
        }
    }
}

// MARK: - Yüzey öğeleri

/// Etiket (eyebrow) + isteğe bağlı ⓘ. Açıklama yuvası YOKTUR.
///
/// `bilgi` bir sayfa kimliğidir; katalogda karşılığı yoksa ⓘ çizilmez
/// (`SKBilgiDugmesi`in kendi kararı) — sarkan bir düğme doğmaz.
struct SKYuzeyEtiketi: View {
    let metin: String
    var dilAnahtari: String?
    var bilgi: String?
    var canli: [SKCanliDeger] = []

    var body: some View {
        HStack(spacing: normalizeWidth(6)) {
            Text(dilAnahtari.map { AppLocale.t($0, value: metin) } ?? metin)
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            if let bilgi {
                SKBilgiDugmesi(kimlik: bilgi, canli: canli)
            }
        }
    }
}

/// Kart ya da ekran başındaki büyük değer. Sayı kırılmaz, küçülür.
///
/// MÜHÜR 2026-09-22 — `SKYuzeyDegeri`nin BUGÜN ÇAĞRISI YOK, ve bu bir
/// eksik değil bir SIRA.
/// Büyük değer yüzeyleri (kart değeri 18 / ekran başı 20) M1-D'nin
/// CryptoTerminal'inde doğuyor; rol tablosu §0.3'te zaten KARAR. Emsal
/// `RDLYazi.swift`in kendi başlığı: *"Yeni rollerin BUGÜN ÇAĞRISI YOK …
/// kural önce ölçülebilir hâle gelir, sonra yüzeyler ona göçer."*
/// Kardeşleri `SKYuzeyEtiketi` ve `SKYuzeyDurumu` `SKBilgiSayfasi`nin canlı
/// satırında çağrılıyor; bu üçlünün sonuncusu M1-D'de bağlanır.
struct SKYuzeyDegeri: View {
    let metin: String
    var renk: Color = .rdlMetin

    var body: some View {
        Text(metin)
            .rdlYazi(.buyukDeger)
            .foregroundStyle(renk)
            .skTekSatir()
    }
}

/// Tek satır durum — *"No open position"*, `OFFLINE`, `● LIVE DATA · VIRTUAL $`.
/// Yüzeyde kalan tek cümlelik hâl; gerisi ⓘ'dedir.
struct SKYuzeyDurumu: View {
    let metin: String
    var dilAnahtari: String?
    var renk: Color = .rdlSoluk

    var body: some View {
        Text(dilAnahtari.map { AppLocale.t($0, value: metin) } ?? metin)
            .rdlYazi(.satirMetni)
            .foregroundStyle(renk)
            .skTekSatir()
    }
}
