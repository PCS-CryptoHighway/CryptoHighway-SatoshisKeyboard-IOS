//
//  KokenMuhru.swift
//  CryptoHighway
//
//  KÖKEN MÜHRÜ — envanter SATIRININ kazanım izi (2026-09-10)
//
//  ═══ İLKE ════════════════════════════════════════════════════════════════
//  Kazanım EKRANIN değil EŞYANIN özelliğidir. `KokenHucresi` (kardeş dosya)
//  bunu TEK bir eşyanın sicil bandında söylüyor — ama oyuncu envanterini
//  LİSTE olarak okur ve karşılaştırmayı orada yapar. Liste kör kaldığı sürece
//  künye bir DETAY EKRANI ayrıcalığıdır: oyuncu iki satırı yan yana görür,
//  hangisinin kazanıldığını bilmez ve öğrenmek için iki kez içeri girer.
//
//  Mühür o iki dokunuşu SIFIRA indirir. Satırın kendisi kanıtı taşır.
//
//  MANTRA (doktrin damgası, EN kanonik):
//      TWO OF THE SAME NAME. ONLY ONE CARRIES THE RECORD.
//      THE FORGE KEEPS THE RECORD.
//
//  ═══ 🔴 "YAN YANA" GERÇEKTEN OLUYOR MU — ÖLÇÜLDÜ ══════════════════════════
//  Aday metin *"aynı kodlu iki eşya yan yana durduğunda"* diyor. Bu cümle bu
//  şemada YARISI DOĞRUDUR ve doğru yarısı KOPYA ekseni değil SEVİYE eksenidir:
//
//    · `schema.prisma:425` → `@@unique([userId, itemId, level])`.
//      ⇒ AYNI kod + AYNI seviye İKİ SATIR OLAMAZ: kopyalar tek satırda
//        ÇÖKER, `quantity` artar. Yani "iki kopya yan yana" DURMAZ.
//        Bu bir kusur değil, çökme kuralının kendisidir: `user.item.service`
//        `upsert.update` dalı `acquisition`a HİÇ DOKUNMAZ, satın alınan
//        ikinci kopya kazanılmış izi SİLEMEZ ([[user_zorluk_gece_bekcisi]]).
//    · `refinement.service.ts:551-576` → Quantum Reforge parçayı `nextLevel`e
//      taşır ve o seviyede stack YOKSA **YENİ SATIR** açar; yeni satır
//      `acquisition: targetItem.acquisition` + `sourceLabel` ile doğar.
//      ⇒ AYNI kod, FARKLI seviye = AYRI SATIRLAR ve ikisi de envanterde
//        durur. `Inventory.swift` tier bölümünü `sorted { $0.level > $1.level }`
//        ile dizdiği için bu satırlar KOMŞUDUR.
//
//  ⇒ Oyuncunun gerçekten gördüğü kıyas budur: **aynı adın +11'i ile +0'ı yan
//    yana**, ve mühür hangisinin kazanılmış hattan geldiğini söyler.
//
//  ═══ 🔴 İKİNCİ ÖLÇÜM — MÜHÜR OCAKTAN SAĞ ÇIKAR ════════════════════════════
//  Yukarıdaki `create` dalı izi TAŞIYOR. Yani Primal bir düşüşten gelen parça
//  +11'e dövülse bile künyesinde hâlâ "LFA düşüşü · Primal" yazar. Kazanım
//  ocakta ERİMEZ. "THE FORGE KEEPS THE RECORD" uydurulmuş bir slogan değil,
//  o satırın Türkçesidir.
//
//  ⚠ AYNI ÖLÇÜMÜN BULDUĞU AÇIK KALEM (bu dosyanın işi DEĞİL, rapora yazıldı):
//    `refinement.service.ts:554` — hedef seviyede stack ZATEN VARSA gövde
//    yalnız `quantity: { increment: 1 }` yapıyor ve `kazanimIziniYukselt`
//    ÇAĞRILMIYOR. Kazanılmış bir parça, satın alınmış bir stack'in üstüne
//    dövülürse iz YUKARI ÇIKMAZ. Çökme kuralının ("iz yalnız yukarı hareket
//    eder") tek sessiz deliği orası. Sunucu kalemi; burada DÜZELTİLMEDİ,
//    ölçüldü ve bildirildi.
//
//  ═══ 🔴 KAFES İKİNCİ KEZ KURULMAZ ════════════════════════════════════════
//  Bu dosya YENİ bir "kazanıldı mı" testi, YENİ bir kanal sözlüğü, YENİ bir
//  glif tablosu KURMAZ. Üçü de zaten TEK yerdedir:
//    · kazanıldı mı → `KazanimIzi.rozetBasar` (Model/KazanimIzi.swift)
//    · kanal adı    → `KokenKanali.ad`        (Inventory/KokenKapisi.swift)
//    · glif         → `SicilHatti.glif`       (Model/KazanimIzi.swift)
//  Kural iki yerde durursa mutasyon yeşil kalır ([[feedback_mutasyon_yesil_kalirsa]]).
//
//  ═══ 🔴 SATIN ALINAN AŞAĞILANMAZ — SESSİZDİR ═════════════════════════════
//  Kazanılmamış satırda mühür HİÇ ÇİZİLMEZ. Gri bir mühür, üstü çizili bir
//  mühür, "UNSEALED" yazan bir rozet YOKTUR — bunların hepsi satın alanı
//  etiketlemek olurdu ve anayasa bunu yasaklar. Nötr satır bir cümle de
//  BASMAZ: teselli cümlesi ("bu da senin" gibi) sakinleştirme dilidir ve bu
//  depoda ona nöbet vardır. Nötr olan şey SESSİZDİR — eksik değil, sessiz.
//
//  ⇒ Ayrım token düzeyinde: kanıt `Color.brandGold`, nötr HİÇBİR ŞEY.
//
//  ═══ MÜHÜR NİYE `seal.fill` DEĞİL — ÖLÇÜLMÜŞ ÇAKIŞMA ══════════════════════
//  Satırda ZATEN brandGold bir `seal.fill` var: mastery mührü (kullanımla
//  kazanılan yaldız, `InventoryPageItem` içinde `masteryCount`). Köken mührü
//  de `seal.fill` olsaydı aynı satırda AYNI renkte İKİ mühür dururdu ve
//  ikisi FARKLI şeyler söylerdi — "kaç zincir kapattın" ile "nereden geldi".
//  Bu yüzden köken mührü KANAL GLİFİNİ taşır (`link` · `chart.bar.fill` ·
//  `figure.walk.arrival`) ve hairline altın kapsül içine alınır: mühür bir
//  DURUM İKONU gibi değil bir DAMGA gibi okunur. Mastery'nin sayısı vardır,
//  kökenin yoktur — iki mühür sayıyla da ayrışır.
//
//  ═══ KANAL KANITI — ÜÇ CANLI YAZAR (2026-09-10, bayrak YOK) ═══════════════
//  Bu dosya YENİ bir kazanılabilir doğurmaz; canlı defteri OKUR.
//  ┌──────────────┬─────────────────────────────────────────────────────────┐
//  │ EARNED_DROP  │ src/features/lfa/lfa.drop.ts                            │
//  │ EARNED_RANK  │ src/workers/lfa-leaderboard-reward.worker.ts            │
//  │ EARNED_EVENT │ src/features/reward/early-user-reward.service.ts        │
//  └──────────────┴─────────────────────────────────────────────────────────┘
//  Seviye ekseninin (bu dosyanın "aile" iddiasının) canlı dayanağı ayrıca:
//    · prisma/schema.prisma            → `@@unique([userId, itemId, level])`
//    · src/features/refinement/refinement.service.ts → `acquisition: targetItem.acquisition`
//  Nöbet (YASA-7) bu iki çapayı diskte AÇAR: biri çürürse "aile" iddiası
//  dayanaksız kalır ve içerik yeniden yazılmalıdır.
//
//  ⇩ MAKİNE OKUR — `koken_muhru_guard.py` YASA-7 bu satırları ayrıştırır,
//    yolu diskte açar ve `::`den sonraki sembolü İÇİNDE arar. Yani aşağısı
//    bir AÇIKLAMA değil bir İDDİADIR ve yalan söylerse kırmızı yanar
//    ([[feedback_yorum_kodu_taklit_eder]]: yorum kodu taklit eder — bu
//    yüzden bu yorum DOĞRULANIR, güvenilmez).
//
//  AILE-CAPA: prisma/schema.prisma :: @@unique([userId, itemId, level]
//  AILE-CAPA: src/features/refinement/refinement.service.ts :: acquisition: targetItem.acquisition
//
//  ═══ HAREKET ─ NE VAR, NE YOK ═════════════════════════════════════════════
//  VAR : hiçbir yeni animasyon. Mühür satırın KENDİ varışıyla gelir ve
//        satırın kendi `LFAPressStyle` basılı-bırak hissini paylaşır.
//  YOK : `repeatForever` yok · `TimelineView` yok · `Canvas` yok · gölge yok ·
//        blur yok ⇒ `onDisappear` borcu YOK, `disablesAnimations` borcu YOK.
//  PARK: mührün "varış parıltısı" (kazanılmış satır listeye ilk girdiğinde
//        tek atışlık altın sweep) DÜŞÜNÜLDÜ, EKLENMEDİ. Bu bir `LazyVStack`
//        satırıdır ve kaydırma sırasında saniyede onlarca kez doğar; oradaki
//        kare bütçesi için bu hatta TABAN ÖLÇÜMÜ YOK. Ölçülmemiş maliyet
//        eklenmez — efekt parkta, içerik ve UX parkta DEĞİL.
//  REDUCE MOTION: bu dosya travel animasyonu KURMADIĞI için ayrı bir
//        `RDLMotion.honest` kapısına ihtiyacı yoktur. Kapalıyken görünen şey
//        BOŞLUK DEĞİL: aynı mühür, aynı yerde, hareketsiz. Mühür bir
//        hareketle değil bir VARLIKLA konuşur.
//
//  ═══ REFERANSTAN ALINMAYANLAR ═════════════════════════════════════════════
//  Referansın NADİRLİK TEŞHİRİ ve sunucu-geneli çekiliş bandı ALINMADI: o
//  şerit başkasının şansını senin baskına çevirir; bizde loot box/gacha yok,
//  whale-avı yok, sahte kıtlık yok. Harf-derece ikonografisi (S/A/B rozetleri)
//  ve kart-açılış nadirlik sinematiği ALINMADI. Mühür bir kıtlık dramına
//  çevrilmez: ÖDÜL VERMEZ, çarpanı YOKTUR, sıralamaya DOKUNMAZ (skor çiğ APS —
//  LFA DONUK), drop oranına etki ETMEZ. "Mührü tamamla" paketi, "köken
//  yükseltme" ürünü, mühür rotasyonu YOKTUR. Alınan tek şey MEKANİZMADIR:
//  nesne kendi kökenini üstünde taşır ve o köken listede de okunur.
//
import SwiftUI

// MARK: - Sözlük

enum KokenMuhruSozlugu {
    /// Doktrin damgaları — EN kanonik. Oyuncuya SATIRDA metin basılmaz;
    /// bunlar dosyanın ve sicilin dilidir.
    static let MANTRA_AILE = "TWO OF THE SAME NAME. ONLY ONE CARRIES THE RECORD."
    static let MANTRA_OCAK = "THE FORGE KEEPS THE RECORD."

    /// Kanalı tanınmayan ama sunucunun KAZANILMIŞ dediği satırın glifi.
    /// `seal` (İÇİ BOŞ) — mastery'nin `seal.fill`inden kasıtlı olarak ayrı.
    static let BILINMEYEN_GLIF = "seal"
}

// MARK: - Mühür

/// Envanter satırının köken mührü.
///
/// 🔴 DÜĞME DEĞİLDİR. Satırın kendisi zaten bir `Button` (Inventory.swift →
/// `detailItem = item`). Mühre ikinci bir dokunuş hedefi koymak iç içe düğme
/// üretir: VoiceOver iki hedef duyurur, dokunuş alanları çakışır ve satırın
/// kendi 44pt hedefi bölünür. Köken GEZİLEBİLİR bir kapıdır — ama o kapının
/// evi sicil bandıdır (`KokenHucresi`), liste satırı DEĞİL. Liste satırında
/// mühür bir KIYAS ARACIDIR: bakılır, dokunulmaz.
struct KokenMuhru: View {
    let acquisition: String?

    /// 🔴 GÖRÜNÜRLÜK KAPISI — TEK FONKSİYON, İKİ ÇAĞIRAN.
    ///
    /// Satır bunu mührü YERLEŞTİRMEDEN önce sorar, mühür de kendi gövdesinde
    /// sorar. İkisi aynı FONKSİYONU çağırır; kural iki yerde YAZILI DEĞİLDİR.
    /// Satırın da sorması ZORUNLU: `HStack`in `spacing`i gövdesi boş bir
    /// sarmalayıcıya da boşluk ayırır — kazanılmamış her satırın adının
    /// yanında sessiz bir delik kalırdı. Sessiz olan MÜHÜR olmalı, boşluk
    /// değil (kardeş dosyanın `KokenHucresi.gorunur` dersi, aynı sınıf).
    static func gorunur(_ acquisition: String?) -> Bool {
        KazanimIzi.coz(acquisition).rozetBasar
    }

    private var iz: KazanimIzi { KazanimIzi.coz(acquisition) }

    /// Glif TEK KAYNAKTAN: `SicilHatti.glif`. Kanal tanınmıyorsa (yarın doğacak
    /// bir `EARNED_*`) mühür yine basılır ama glif NÖTRDÜR — kanıta güvenilir,
    /// kanal adı UYDURULMAZ (fail-open kanıtta, fail-closed adlandırmada).
    private var glif: String {
        SicilHatti.allCases.first { $0.iz == iz }?.glif
            ?? KokenMuhruSozlugu.BILINMEYEN_GLIF
    }

    /// VoiceOver sözü — kanal ADI da tek kaynaktan (`KokenKanali.ad`).
    /// Tanınmayan kanalda kardeş dosyanın sözcüğü: "EARNED".
    private var sesliSoz: String {
        let ad = KokenKanali.coz(acquisition)?.ad ?? KokenSozlugu.BILINMEYEN_AD
        return "\(KokenSozlugu.HUCRE_ETIKETI), \(ad)"
    }

    var body: some View {
        if KokenMuhru.gorunur(acquisition) {
            Image(systemName: glif)
                .font(.system(size: normalize(7), weight: .black))
                // 🔴 KANIT ALTINDIR. Satırdaki nötr künyeler beyaz opaklıkta
                // durur; bu mühür YALNIZ kazanılmış satırda doğduğu için
                // altın burada meşrudur. KAZANILAN ile SATIN ALINAN aynı
                // görsel dili paylaşmaz — ayrım token düzeyinde yazılıdır.
                .foregroundStyle(Color.rdlAltinMetin)
                .padding(.horizontal, normalize(4))
                .padding(.vertical, normalize(2))
                .background(
                    Capsule()
                        .stroke(Color.brandGold.opacity(0.35), lineWidth: 0.5)
                )
                // Mühür DEKORATİF DEĞİL — satırın sesli okumasına KATILIR.
                // Satır bir düğme olduğu için etiket birleşir; mühre ayrıca
                // `.isButton` VERİLMEZ: düğme olan satırdır, mühür değil.
                .accessibilityLabel(Text(sesliSoz))
        }
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 12) {
        // Kazanılmış — üç kanal, üç ayrı glif.
        HStack { Text("STORM KEYBOARD +11").font(.system(size: 13, design: .monospaced))
                 KokenMuhru(acquisition: "EARNED_DROP") }
        HStack { Text("STORM KEYBOARD +4").font(.system(size: 13, design: .monospaced))
                 KokenMuhru(acquisition: "EARNED_RANK") }
        HStack { Text("FIRE MASTER +0").font(.system(size: 13, design: .monospaced))
                 KokenMuhru(acquisition: "EARNED_EVENT") }
        // Satın alınan SESSİZDİR — aşağıdaki üçü hiçbir şey çizmez.
        HStack { Text("STORM KEYBOARD +0").font(.system(size: 13, design: .monospaced))
                 KokenMuhru(acquisition: "PURCHASED_GOLD") }
        HStack { Text("BOOST SCROLL").font(.system(size: 13, design: .monospaced))
                 KokenMuhru(acquisition: "GRANT_SUB") }
        HStack { Text("GOLD").font(.system(size: 13, design: .monospaced))
                 KokenMuhru(acquisition: "UNKNOWN") }
    }
    .foregroundStyle(.white)
    .padding()
    .background(Color.colorBackgroundDark)
}
