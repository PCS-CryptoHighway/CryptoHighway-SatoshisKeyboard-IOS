//
//  UnvanMuhru.swift
//  CryptoHighway
//
//  KAZANIM MÜHRÜ — TAHTADAKİ YARISI ("THE EARNED SEAL", 21.6, 2026-09-10)
//
//  ═══ KAPATILAN KUSUR — İKİSİ EKRANDA BİREBİR AYNIYDI ═════════════════════
//  Sunucu unvanın KÖKENİNİ gönderiyor: `leaderboard.service.ts` satıra
//  `identityTitleEarned` yazar (`unvanHesapla` → 5/5 parçanın BEŞİ DE
//  `EARNED_*` ise `true`) ve fastify tarafında bu rotanın response şeması
//  YOK, yani serializer alanı KIRPMIYOR. iOS'ta ise `identityTitleEarned`
//  için 0 isabet vardı ve `RankUserScore` unvan kapsülünü KOŞULSUZ
//  `Color.brandGold` ile boyuyordu.
//
//  ⇒ Rütbeyle kazanılmış bir unvan ile Gold'la toplanmış bir set, aynı
//    tahtada, aynı altın kapsülle görünüyordu. Bu "zorluk GİZLENEMEZ"in
//    doğrudan ihlalidir ([[user_zorluk_gece_bekcisi]]): kanıt üretiliyor,
//    taşınıyor ve TELEFONDA YERE DÜŞÜYORDU.
//
//  ═══ REFERANSTAN ALINAN VE ALINMAYAN ════════════════════════════════════
//  ALINAN (mekanizma): kozmetik ızgarasının "her karoya TEK durum satırı"
//  fikri. ALINMAYAN (körlük): o satırın kökeni TAŞIMAMASI — orada dükkân ile
//  dolap KONUMDA ayrılır, DİLDE birleşir ("Unlocked" tek kelimesi rozet
//  parasıyla alınanı nakitle alınanla aynı cümleye sokar). Bizde durum
//  satırının KENDİSİ kökeni taşır. Günlük yenilenen vitrin / geri sayım da
//  ALINMADI (sahte kıtlık). Özel isim / ikonografi hiç taşınmadı.
//
//  ═══ 🔴 `origin` BU İŞ İÇİN KULLANILMAZ ═════════════════════════════════
//  `UserItem.origin` ('EARNED' | 'PURCHASE') PARA GÜVENLİĞİ kafesidir ve
//  karışımda `PURCHASE`a yapışır; `acquisition` MÜLKİYET KANITI kafesidir ve
//  karışımda EN GÜÇLÜ `EARNED_*`e yapışır. İKİ KAFES ZIT YÖNDE KAPANIR.
//  Mührü `origin`e bağlamak, rütbeyle kazanılmış bir kalemin ikinci kopyası
//  Gold'la alındığında KANITI SİLERDİ. Bu dosya `origin`e HİÇ dokunmaz —
//  nöbet (`tools/numbers/unvan_muhru_guard.py`, yasa Y3) o kelimeyi burada
//  görürse kırmızı yanar.
//
//  ═══ MÜHÜR BİR ŞEKİLDİR, YALNIZ BİR RENK DEĞİL ══════════════════════════
//  Ayrım rengin YANINDA bir GLİF taşır (`checkmark.seal.fill`). Renk körü
//  bir oyuncuda ya da gri tonlamalı ekran görüntüsünde altın↔nötr farkı
//  kaybolabilir; şekil kaybolmaz. Kanıt, algılanamıyorsa kanıt değildir.
//
//  ═══ HAREKET: YOK — VE BU BİR KARAR ═════════════════════════════════════
//  Bu dosyada tek bir animasyon yoktur. Mühür bir DURUM işaretidir, bir olay
//  değil: satır zaten listenin kendi varışıyla gelir ve mühür onunla gelir.
//  Aday efekt (bir kereye mahsus 220 ms opaklık varışı,
//  `RDLMotion.honest(.reveal, travel: false)` üzerinden — yol almayan, yani
//  Reduce Motion'ın KISALTMADIĞI sınıf) TASARLANDI ama PARK EDİLDİ: bu depo
//  bugün üç ayrı kalemde aynı kararı verdi — TABAN ÖLÇÜMÜ YOKKEN GÖRSEL
//  MALİYET EKLENMEZ. Sıralama listesi kaydırma sırasında hücre geri dönüşümü
//  yapar; her yeniden kullanılan hücrede tetiklenen bir opaklık interpolasyonu
//  ana iş parçacığında ölçülmemiş bir yük demektir ve bütçe 8.33 ms'tir.
//  PARKI AÇMA REÇETESİ: 100 satırlık tahtada Instruments → Animation Hitches,
//  kaydırma sırasında hitch oranı ve commit süresi efektli/efektsiz ölçülür;
//  fark ana iş parçacığında ≤0.2 ms ise efekt eklenir, değilse KALICI PARK.
//
import SwiftUI

// MARK: - İki dil, tek yerde

/// KAZANILAN ile SATIN ALINANIN görsel dili. İkisi de BURADA tanımlıdır —
/// çünkü ayrımın kendisi bir yasadır ve iki yere dağılırsa biri sessizce
/// ötekine benzer ([[feedback_ikiz_ekran]]).
///
/// 🔒 ALTIN YASASI (`tools/numbers/altin_yasasi_guard.py`): `brandGold` bu
/// depoda "bunu KAZANDIN" aksanıdır ve bu dosyada TEK bir yerde geçer —
/// `kazanilmisDolgu`. `notr*` alanlarının hiçbiri altın TAŞIYAMAZ; nöbetin
/// 1. yasası tam olarak budur.
enum UnvanMuhruDili {
    /// KAZANILMIŞ — kanıt rozeti. Altın yalnız burada.
    static let kazanilmisDolgu = Color.brandGold
    /// KAZANILMIŞ — altın zeminin üstündeki mürekkep (RDL `inkOnGold` — kimlik dolgusunun kör mürekkebi, M1-E G6).
    static var kazanilmisMurekkep: Color { Color.inkOnGold }
    /// KAZANILMIŞ — mührün ŞEKLİ. Renkten bağımsız ikinci kanal.
    static let kazanilmisGlif = "checkmark.seal.fill"

    /// NÖTR — satın alınmış ya da kökeni bilinmeyen. Dolgu YOK: satın alınan
    /// bir unvan tahtada bir yüzey işgal etmez, yalnız kendini söyler.
    static let notrDolgu = Color.clear
    static var notrCizgi: Color { Color.brandMuted.opacity(0.55) }
    static var notrMurekkep: Color { Color.brandMuted }

    /// Damga kelimesi — EN kanonik doktrin damgası; sunucu tarafındaki
    /// `src/features/user/item/kazanim-muhru.ts#MUHUR_DAMGASI` ile aynı.
    ///
    /// ⚠ NİYE "EARNED" DEĞİL: `'EARNED'` tam olarak ÖTEKİ kafesin (`origin`)
    /// değeridir. Ekranda o kelime yazsaydı, bir gün biri onu kodda arar,
    /// `origin`i bulur ve mührü YANLIŞ kafese bağlardı. Ad burada süs değil
    /// KORKULUKTUR.
    static let damga = "PROVEN"
}

// MARK: - Unvan kapsülü

/// Tahtadaki unvan çipi — KÖKENİYLE.
///
/// Kazanılmış: altın kapsül + mühür glifi. Satın alınmış / bilinmiyor: nötr
/// dış çizgi, glif YOK, altın YOK. İki hâl aynı görsel dili PAYLAŞMAZ.
///
/// ⚠ SESSİZLİK PARİTESİ (erişilebilirlik): mühürsüz hâl VoiceOver'a da
/// "mühürsüz" DEMEZ, yalnız unvanı okur. Ekranda görünmeyen bir suçlama
/// seste de doğmaz; yokluk zaten cümledir.
///
/// ⚠ Bu bir MARKtır, bir kontrol değil: dokunma jesti YOKTUR, dolayısıyla
/// 44pt hedef kuralı bu çipe değil onu taşıyan SATIRA aittir (tahta satırı
/// zaten kendi dokunuş alanını taşır). Mühre jest eklemek, tahtada bir
/// yüzeyi "tıklanabilir" göstermek olurdu — olmadığı hâlde.
struct UnvanMuhruKapsulu: View {
    let unvan: String
    /// Sunucunun hükmü (`identityTitleEarned`). İstemci bu kararı ÜRETMEZ;
    /// yalnız taşır. Alan gelmezse `false` — kanıt uydurulmaz.
    let kazanilmis: Bool

    var body: some View {
        HStack(spacing: normalizeWidth(2)) {
            if kazanilmis {
                Image(systemName: UnvanMuhruDili.kazanilmisGlif)
                    .font(.system(size: normalize(7), weight: .bold))
            }
            Text(unvan)
                .font(.system(size: normalize(7), weight: .black, design: .monospaced))
                .tracking(0.5)
                .lineLimit(1)
        }
        .foregroundStyle(kazanilmis ? UnvanMuhruDili.kazanilmisMurekkep : UnvanMuhruDili.notrMurekkep)
        .padding(.horizontal, normalizeWidth(4))
        .padding(.vertical, 2)
        .background(
            Capsule().fill(kazanilmis ? UnvanMuhruDili.kazanilmisDolgu : UnvanMuhruDili.notrDolgu)
        )
        .overlay(
            Capsule().stroke(
                kazanilmis ? Color.clear : UnvanMuhruDili.notrCizgi,
                lineWidth: kazanilmis ? 0 : 1
            )
        )
        .fixedSize()
        .accessibilityElement(children: .combine)
        .accessibilityLabel(sesliEtiket)
    }

    /// Sesli hâl: mühür varsa damga kelimesi OKUNUR; yoksa yalnız unvan.
    /// Damga EN kanoniktir ve çeviri tablosuna girmez — mühür bir marka değil
    /// bir hükümdür; dilden dile kayarsa iki cihazda iki farklı kanıt doğar.
    private var sesliEtiket: String {
        kazanilmis ? "\(unvan), \(UnvanMuhruDili.damga)" : unvan
    }
}
