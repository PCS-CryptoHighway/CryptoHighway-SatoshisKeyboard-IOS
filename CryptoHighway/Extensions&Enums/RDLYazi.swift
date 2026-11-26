//
//  RDLYazi.swift
//  CryptoHighway
//
//  RDL YAZI ROLLERİ — bir ŞEKİL değil, bir ROL seçilir
//  ===================================================
//
//  🔴 NEDEN DOĞDU (2026-09-14, G-serisi · G7/G10):
//  The Reader: *"baştan sonra kopuk bir deneyim veriyor."*
//
//  Dört alfabe ölçeğe çekildikten sonra (yarıçap 21→9 · punto 41→20 ·
//  boşluk 64→13 · harf aralığı 20→6) geriye asıl kusur kaldı ve o bir
//  SAYI kusuru değildi:
//
//      ⚠ Oyunun ~4 gerçek yazı ROLÜ var ama 22 ayrı İMZASI vardı.
//        Kopukluk "çok fazla imza olması" değil, imzaların role
//        KARŞILIK GELMEMESİYDİ. İki farklı rol aynı şekli paylaşıyor,
//        bir rol dört ayrı şekille kuruluyordu. Oyuncunun gözü
//        "bu şekil şu anlama gelir" diye ÖĞRENEMİYOR.
//
//  ═══ ÖLÇÜM (2026-09-14, tahmin değil) ═══════════════════════════════════
//  Mono ailesinde `Text` + ağır punto (8-11) + `tracking` bitişik ikilisi:
//      **75 saha · 20 dosya · 22 ayrı imza**
//  ve o 75 sahanın taşıdığı roller anahtar adlarından okundu:
//      `*.title` `*.header` `*.section.*`  → bölüm başlığı
//      `*.cta` `*.action.*` `*.close`      → eylem etiketi
//      `*.mantra*`                          → vecize
//      geri kalan (durum · ad · sayaç)      → satır başlığı
//
//  ⚠ INTER AİLESİ (27 saha) BİLEREK DIŞARIDA. Metinleri okundu:
//    `barter.sheet.title` · `clash.lobby.title` · `friends.gift.cta` ·
//    `lfa.drop.locked.banner` — bunlar BAŞLIK ve CTA'dır, eyebrow DEĞİL.
//    Mono'ya çevirmek gerçek rolleri yok ederdi. (Ham sayı yanıltır:
//    "108 dönüştürülebilir saha" sınıflandırılınca 75'e indi.)
//
//  ═══ ROLLER ═════════════════════════════════════════════════════════════
//      rol       ne                        punto/aralık        KASA
//      .bolum    bölüm başlığı             mono 10 black · 1    BÜYÜK
//      .satir    satır başlığı / DURUM     mono  9 black · 1    BÜYÜK
//      .eylem    CTA etiketi               mono 10 black · 1.5  BÜYÜK
//      .ad       bir şeyin ADI             mono 10 black · 1    dokunulmaz
//      .mantra   vecize                    mono  9 black · 1.5  dokunulmaz
//
//  Puntolar ölçekte (T1), harf aralıkları ölçekte (T5) — yeni harf doğmaz.
//
//  🔴 KASA NEDEN ROLE BAĞLI (2026-09-14, kare kanıtı):
//  `karne/serit/rol-sonra.png` dört ekranı üst üste bindirdi ve tek bir
//  tutarsızlık kaldı: AYNI ROL İKİ KASADA konuşuyordu —
//      `WHAT YOU GIVE UP` (büyük)  ↔  `No mark yet.` (cümle düzeni)
//      `OPEN THE WATCH` (büyük)    ↔  `Go chain` (cümle düzeni)
//  Sebep ölçüldü: büyük harf kararı Swift'te DEĞİL `.strings` içinde
//  yaşıyordu — **853 EN değeri ALL-CAPS** (TR paritesi 851/853). Yani bir
//  STİL kararı İÇERİĞE sızmıştı ve her çevirmen/her yeni dize onu yeniden
//  vermek zorundaydı. ⇒ Kasa artık ROLÜN parçası.
//
//  ⚠ `.textCase(.uppercase)` ile yapılır, `.uppercased()` ile DEĞİL:
//    birincisi YERELE DUYARLIDIR. Elle çevirmek Türkçe'de `i → I`
//    (noktasız) üretirdi — `İSTATİSTİK` değil `ISTATISTIK`. (hüküm 21.179)
//
//  ⚠ `.ad` ve `.mantra` KASAYA DOKUNMAZ: bir eşyanın/sigilin adı ve bir
//    vecize CÜMLEDİR; büyütmek onları bağırtır ve anlamı bozar. Bu yüzden
//    `.ad` `.bolum`dan ayrı bir rol olarak durur — görünüşleri AYNI, kasa
//    kuralları FARKLI. Tek fark bir satırsa bile, o satır yasadır.
//
//  ═══ BU BİLEŞENİN YAPMADIĞI ═════════════════════════════════════════════
//  · RENK KOYMAZ. Aksan ekrandan ekrana değişir ve bu kasıtlıdır; renk
//    `.foregroundStyle` ile çağıranda kalır.
//  · Dizelerdeki hazır büyük harfleri SÖKMEZ — `.uppercase` onlar için
//    etkisizdir (zaten büyük). Dizeleri cümle düzenine indirmek ayrı bir
//    tur ve ayrı bir karardır; burada yapılmadı, **borç olarak yazıldı**.
//
//  ⚠ Çağıran görünüm `@Environment(\.dynamicTypeSize)` OKUMALIDIR —
//    `monoOlcekli` `UIFontMetrics` ile ölçekler, okunmazsa punto donar.
//

import SwiftUI

// ═══ M1-B1 (2026-09-21) — ROLLER TEMAYA BAĞLANDI, METRİKLER DEĞİL ══════
//
// İki şey ayrıldı çünkü iki ayrı karar:
//   · AİLE  temaya bağlıdır. Pro ve Default mono konuşur; Simple/Focus
//     tek aile (Inter); Dōjō başlıkta ayrı aile ister. `SKTema.yazi`.
//   · PUNTO · AĞIRLIK · ARALIK · KASA  role bağlıdır ve TEMADAN BAĞIMSIZ.
//     Bir rozet hangi temada olursa olsun rozet yüksekliğinde kalır; aksi
//     hâlde "aynı rol = aynı görünüm" kuralı (plan §0.3) tema başına
//     yeniden yazılırdı ve dokuz kez bozulurdu.
//
// ⚠ Pro teması etiket ailesinde mono okur — yani aşağıdaki beş 1.3 rolünün
//   bugünkü çıktısı BİREBİR AYNIDIR (kabul ölçütü: Pro'da piksel oynamaz).
//
// ═══ YENİ ROLLER (plan §0.3 "Rol kuralları", Reader 2026-09-20) ════════
//   .etiket       etiket ailesi 400 · 10 px · 0,22 em · BÜYÜK · soluk
//   .rozet        etiket ailesi 700 · 10 px · 0,15 em · BÜYÜK · yükseklik 18
//   .dugme        etiket ailesi 700 · 12 px · 0,15 em · BÜYÜK · köşe 6
//   .tus          etiket ailesi 700 · 15 px · 0,20 em · BÜYÜK · köşe 8
//   .kartBasligi  başlık ailesi 700 · 14 px · 0,04 em
//   .buyukDeger   gövde ailesi  700 · 18 px (kart) — başlık ağırlığı sayıya
//   .ekranDegeri  gövde ailesi  700 · 20 px (ekran başı kademesi, #17)
//                 UYGULANMAZ; §0.3'ün açık hükmü
//   .satirMetni   gövde ailesi  400 · 12 px (yerleşim B: gövde 12/etiket 10)
//
// ⚠ ARALIK BİRİMİ: §0.3 `em` yazar, SwiftUI `tracking` PUNTO ister.
//   Çevrim `em × punto` — 0,22 em × 10 px = 2,2 pt. Elle hesaplanmış bir
//   sayı yazılmadı; `araliki` bunu KENDİSİ çarpar (bir gün punto değişirse
//   aralık kendiliğinden doğru kalsın).
//
// ⚠ Yeni rollerin BUGÜN ÇAĞRISI YOK: bunlar M1-B2/B3'ün ve M1-E'nin
//   kullanacağı sözleşmedir. Çağrısız doğmaları kasıtlı — kural önce
//   ölçülebilir hâle gelir, sonra yüzeyler ona göçer.

/// Oyunun yazı ROLLERİ. Bir şekil değil, bir rol seçilir.
enum RDLYaziRolu {
    /// Bölüm başlığı — `COLLECTION` · `LINE DEPTH`
    case bolum
    /// Yoğun satır başlığı ya da durum — `LOCKED` · `OPEN`
    case satir
    /// Eylem etiketi (CTA) — `OPEN THE WATCH` · `CLAIM`
    case eylem
    /// Bir şeyin ADI — sigil, set, eşya. Kasası dokunulmaz.
    case ad
    /// Vecize — *"A mark is not a wish."* Kasası dokunulmaz.
    case mantra
    /// Etiket (eyebrow) — `MARKET OPS` · `LIVE DATA`.
    case etiket
    /// Rozet (pill/tag) — `LIVE` · `RANKED`.
    case rozet
    /// Birincil düğme etiketi.
    case dugme
    /// Aksiyon tuşu — `REINFORCE` · `LONG` · `UP`.
    case tus
    /// Kart başlığı.
    case kartBasligi
    /// Kart içindeki büyük sayı.
    case buyukDeger
    /// Büyük değerin EKRAN BAŞI kademesi — §0.3 "Büyük değer … 18 px kart
    /// değeri / 20 px ekran başı" (DENETIM-M1B #17, M1-E · E-0). Aynı aile ve
    /// ağırlık, yalnız punto 20. Ayrı rol değil, `buyukDeger`in ikinci
    /// kademesi; iki kademeyi `yazi_rolu_guard` ayrı ayrı ölçer.
    case ekranDegeri
    /// Satır ve liste metni.
    case satirMetni
    /// ⓘ glifi (§0.3 rol tablosu): gövde ailesi · 400 · 10 · aralık 0 ·
    /// kasasız. Etiket rolü DEĞİLDİR — 2026-09-22'ye kadar `.etiket`ti ve
    /// büyük harf + 2,2 pt aralık glifi daireden kaydırıyordu (denetim #8).
    case bilgi
    /// Uyanış istemi — `TAP THE KEYBOARD` (denetim D, 2026-09-25). M0 ölçüsü:
    /// 12 px · 400 · 0,3 em · büyük harf · ana metin rengi, 1,6 sn amber nabız
    /// (prototip `Landing.tsx` `text-xs uppercase tracking-[0.3em]`). Etiket
    /// rolünden AYRI: etiket 10 px · 0,22 em · soluktur, istem okunmak için var.
    case istem
    /// Strike'ın kahraman sayısı — canlı PnL ve sonuç kartı (M1-C4d). M0
    /// ölçüsü `text-3xl` (30 px) · 700 · gövde · aralık 0. `buyukDeger`den
    /// AYRI: o kart değeridir (18); bu ekranın tek dev sayısıdır ve iki yerde
    /// (strike-live · strike-result) aynı görünür.
    case sonucDegeri

    /// Tasarım puntosu (ölçek T1 içinde).
    var punto: CGFloat {
        switch self {
        case .bolum, .eylem, .ad: return 10
        case .satir, .mantra: return 9
        case .etiket, .rozet, .bilgi: return 10
        case .dugme, .satirMetni, .istem: return 12
        case .tus: return 15
        case .kartBasligi: return 14
        case .buyukDeger: return 18
        case .ekranDegeri: return 20
        case .sonucDegeri: return 30
        }
    }

    /// Harf aralığı — PUNTO cinsinden. 1.3 rolleri sabit pt taşır (ölçek
    /// T5: 0 · 0,5 · 1 · 1,5 · 2 · 3); §0.3 rolleri `em × punto` ile çevrilir.
    var araliki: CGFloat {
        switch self {
        case .bolum, .satir, .ad: return 1
        case .eylem, .mantra: return 1.5
        case .etiket: return 0.22 * punto
        case .istem: return 0.30 * punto
        case .rozet, .dugme: return 0.15 * punto
        case .tus: return 0.20 * punto
        case .kartBasligi: return 0.04 * punto
        case .buyukDeger, .ekranDegeri, .sonucDegeri, .satirMetni, .bilgi: return 0
        }
    }

    /// Kasa rolün parçasıdır. `nil` = dokunma (ad ve vecize cümledir;
    /// sayı ve satır metni de cümledir — bir bakiyeyi büyütmek anlamsızdır).
    var kasa: Text.Case? {
        switch self {
        case .bolum, .satir, .eylem: return .uppercase
        case .etiket, .rozet, .dugme, .tus, .istem: return .uppercase
        case .ad, .mantra, .kartBasligi, .buyukDeger, .ekranDegeri, .sonucDegeri, .satirMetni, .bilgi: return nil
        }
    }

    /// Ağırlık. 1.3 rolleri `.black` (bugünkü imza, dokunulmadı);
    /// §0.3 rolleri tablosundaki 400/700.
    var agirlik: Font.Weight {
        switch self {
        case .bolum, .satir, .eylem, .ad, .mantra: return .black
        case .etiket, .satirMetni, .bilgi, .istem: return .regular
        case .rozet, .dugme, .tus, .kartBasligi, .buyukDeger, .ekranDegeri, .sonucDegeri: return .bold
        }
    }

    /// Rolün AİLESİ — gövde · başlık · etiket üçlüsünden hangisi (plan §0.3).
    /// Hangi fonta düştüğünü TEMA söyler (`SKTema.yazi`).
    var aile: SKYaziAilesi {
        switch self {
        // 1.3 rolleri etiket ailesidir (bugünkü mono imza).
        case .bolum, .satir, .eylem, .ad, .mantra,
             .etiket, .rozet, .dugme, .tus, .istem:
            return TemaYonetici.yazi.etiket
        case .kartBasligi:
            return TemaYonetici.yazi.baslik
        // ⚠ Sayılar GÖVDE ailesindedir: "başlık ağırlığı sayılara
        //   uygulanmaz" (§0.3) — rakam hizası başlık ailesinde bozulur.
        case .buyukDeger, .ekranDegeri, .sonucDegeri, .satirMetni, .bilgi:
            return TemaYonetici.yazi.govde
        }
    }

    /// Dynamic Type çapası — punto büyüdükçe hangi sistem stiliyle büyür.
    var stil: Font.TextStyle {
        switch self {
        case .kartBasligi: return .headline
        case .buyukDeger: return .title3
        case .ekranDegeri: return .title2
        case .sonucDegeri: return .largeTitle
        case .satirMetni, .dugme, .tus, .istem: return .footnote
        default: return .caption2
        }
    }
}

/// ŞERİT ÖLÇEĞİ — tek satır sözleşmesinin ÇOK ÇİPLİ hâli (sk-ustbar-sigma,
/// 2026-10-08). `skTekSatir` her `Text`i KENDİ oranıyla küçültür; yan yana
/// beş çipin her biri ayrı oranda küçülürse aynı roldeki beş yazı beş ayrı
/// puntoda çizilir (rol kuralı ihlali, Reader: "bu yazı öbüründen farklı").
/// `SKSigmaMerdiveni` bu değeri satırın bütününe verir: her rolün puntosu ve
/// harf aralığı AYNI oranla iner, taban `SKMetinSozlesmesi.asgariOlcek`.
/// Varsayılan 1 = rol tablosunun kendisi; ölçek yalnız merdivenden gelir.
private struct SKYaziOlcegiKey: EnvironmentKey { static let defaultValue: CGFloat = 1 }
extension EnvironmentValues {
    var skYaziOlcegi: CGFloat {
        get { self[SKYaziOlcegiKey.self] }
        set { self[SKYaziOlcegiKey.self] = newValue }
    }
}

/// `rdlYazi`nin gövdesi — ortamdaki şerit ölçeğini okuyabilmek için
/// modifier (bir `View` uzantısı ortam okuyamaz). Zincir aynen.
private struct RDLYaziUygulayici: ViewModifier {
    let rol: RDLYaziRolu
    /// #513 — rolün tasarım puntosu yerine (yalnız punto; ağırlık · aralık · kasa rolden). `nil` → `rol.punto`.
    var punto: CGFloat? = nil
    private var puntoCarpani: CGFloat { punto.map { $0 / rol.punto } ?? 1 }
    @Environment(\.skYaziOlcegi) private var olcek
    /// X412 (TF 2017 son tarama ✗3): metin boyu uygulama açıkken değişince ekran «yarım uyuyordu» — mono / sistem
    /// puntosu (`Font.sinirliOlcek`) gövde çizilirken bir kez hesaplanır; bu modifier ortamı OKUMADIĞI için SwiftUI onu
    /// yeniden koşmuyordu (kendi verisi değişen yüzey yeni boya geçiyor, değişmeyen eski boyda kalıyordu; soğuk
    /// açılışta düzeliyordu). Dosya başlığındaki «çağıran OKUMALIDIR» kuralı rolün TEK uygulayıcısında karşılanır:
    /// bütün `rdlYazi` siteleri boy değişince birlikte yeniden çizilir.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    #if DEBUG
    /// Tek satır ölçümü (`SKTekSatirOlcer`): harf aralıksız doğal genişlik için 0. `minimumScaleFactor` puntoyu
    /// küçültür, `tracking`i KÜÇÜLTMEZ — ölçer ikisini ayrı bilmek zorunda (544 bulgusu, 11-06). Oyuncu yolunda 1.
    @Environment(\.skOlcumAraliksiz) private var araliksiz
    private var aralikCarpani: CGFloat { araliksiz ? 0 : 1 }
    #else
    private var aralikCarpani: CGFloat { 1 }
    #endif

    func body(content: Content) -> some View {
        content
            .font(.rdlAile(rol.aile,
                           normalize(rol.punto) * olcek * puntoCarpani,
                           relativeTo: rol.stil,
                           weight: rol.agirlik))
            .tracking(rol.araliki * olcek * aralikCarpani)
            .textCase(rol.kasa)
            // Kasanın yereli UYGULAMA dilidir, cihazınki değil (sk-dil-tarama:
            // ortamı kurulmamış kökte EN "TRIAL" → "TRİAL"). `AppLocale.appBuyukHarf` ile aynı.
            .environment(\.locale, AppLocale.locale)
            #if DEBUG
            .preference(key: SKOlcumHarfAraligiKey.self, value: araliksiz ? rol.araliki * olcek : 0)
            #endif
    }
}

extension View {
    /// RDL yazı rolü uygular — punto + ağırlık + harf aralığı + KASA.
    ///
    /// Renk KOYMAZ (bkz. dosya başlığı: aksan bilerek çağıranda bırakıldı).
    func rdlYazi(_ rol: RDLYaziRolu) -> some View {
        modifier(RDLYaziUygulayici(rol: rol))
    }

    /// #513 — rol + YÜZEYE ÖZEL tasarım puntosu (ör. Classic LFA hap başlığı resmi CH 1.3 ile 9 pt, SK kabuğu `eylem` 10).
    /// Ağırlık, harf aralığı, kasa ve ölçek rolün kendisinden; yalnız punto değişir.
    func rdlYazi(_ rol: RDLYaziRolu, punto: CGFloat) -> some View {
        modifier(RDLYaziUygulayici(rol: rol, punto: punto))
    }

    /// ÇERÇEVELİ/DOLU TUŞ ETİKETİNİN İÇ BOŞLUĞU — tek yer (sk-tus-etiket, 09-29).
    ///
    /// Bulgu: Terminal kartının KAPAT'ı `.fixedSize` ile yazı genişliğine
    /// daraldı ve iç boşluk YOKTU → "K" çerçeveye değdi (EN "CLOSE" de).
    /// İkinci ders: SwiftUI `tracking` son harften SONRA da aralık bırakır;
    /// ortalı etikette yazı `araliki` kadar sola kayar. Sol boşluk bu kadar
    /// fazla verilir ki harfler çerçevenin ortasında dursun.
    ///
    /// Çerçeve/zemin bu çağrıdan SONRA gelir. `tus_ic_boslugu_guard` ölçer.
    func rdlTusIcBoslugu(_ rol: RDLYaziRolu, _ yatay: CGFloat = 12) -> some View {
        self
            .padding(.leading, normalize(yatay) + rol.araliki)
            .padding(.trailing, normalize(yatay))
    }
}
