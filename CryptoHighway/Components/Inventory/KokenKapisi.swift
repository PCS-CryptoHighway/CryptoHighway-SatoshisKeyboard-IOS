//
//  KokenKapisi.swift
//  CryptoHighway
//
//  KÖKEN KAPISI — sicil bandının KÖKEN hücresi (2026-09-10)
//
//  ═══ İLKE ════════════════════════════════════════════════════════════════
//  Her parça KENDİ KÖKENİNİ üstünde taşır ve o köken bir METİN DEĞİL bir
//  KAPIDIR. Oyuncu kazandığı bir taşın sicilinde "LFA DROP · ANCIENT" satırını
//  görür, dokunur ve o taşı ÜRETEN sisteme iner. Böylece envanter, oyuncunun
//  hiç girmediği sistemlerin ilan panosuna dönüşür — reklam panosu değil:
//  ilan panosu, çünkü ilanı oyuncunun KENDİ kazandığı parça veriyor.
//
//  MANTRA (doktrin damgası, EN kanonik):
//      EARNED LEAVES A RECORD. BOUGHT LEAVES NONE.
//      THE PIECE KNOWS THE WAY BACK.
//
//  ═══ NEREDE DURUR ════════════════════════════════════════════════════════
//  `ItemStageView` → `bottomPanel` → mono sicil bandı. Band bugün OWNED ·
//  LEVEL · MASTERY · FORGED · GILDED + (2026-09-09) ETKİ hücrelerini taşıyor;
//  altıncı KAYIT TÜRÜ kökendir. Beşi "ne kadar / ne zaman", biri "ne yapar"
//  diyordu; hiçbiri "NEREDEN GELDİ" demiyordu.
//
//  ═══ 🔴 SATIN ALINAN SATIR BU HÜCREDE SESSİZDİR ═══════════════════════════
//  Hücrenin çizilme koşulu TEK: sunucunun kazanım kafesi (`kazanim.ts` →
//  `kazanilmisMi` = `startsWith('EARNED_')`). Aynası iOS'ta TEK yerdedir:
//  `KazanimIzi.rozetBasar` (Model/KazanimIzi.swift). Bu dosya İKİNCİ bir
//  kafes KURMAZ — kural iki yerde dururken mutasyon yeşil kalır
//  ([[feedback_mutasyon_yesil_kalirsa]]).
//    · `PURCHASED_CASH` · `PURCHASED_GOLD` · `GRANT_SUB` → hücre HİÇ çizilmez,
//      rozet basmaz, mağaza rotası AÇMAZ. Para envanterdeki ADEDİ artırır,
//      KANITI değil.
//    · `UNKNOWN` → hiçbir şey. Göçten gelen satıra köken uydurmak "sahte
//      olamaz" yasasının ihlalidir ([[user_zorluk_gece_bekcisi]]).
//
//  ═══ 🔴 KAPI KAPALI SÖZLÜKTEN AÇILIR ══════════════════════════════════════
//  Hücrenin GÖVDESİ `acquisition`tan gelir (kapalı enum, sunucu kafesi).
//  `sourceLabel` SERBEST METİNDİR ve yalnız AYRINTI ekleyebilir: bilinen bir
//  cümlenin kuyruğu (tier adı) tanınırsa eklenir, tanınmazsa DÜŞÜRÜLÜR.
//  Serbest metin ne rozet basar ne rota açar.
//
//  ⚠ `SicilDetaySheet`ten (kardeş hat, 2026-09-10) BİLEREK AYRILIYOR ve fark
//    kayda geçiyor ki bir gün "ikiz ekran" sanılmasın ([[feedback_ikiz_ekran]]):
//      · O yüzey bir KAYITTIR   → sunucunun cümlesi OLDUĞU GİBİ basılır.
//      · Bu hücre bir KAPIDIR   → kapı açacak vokabüler KAPALI olmak zorunda;
//        ayrıca band mono EN doktrin şerididir, ham TR cümle o şeride
//        karışık-dilli tek panel üretirdi (ItemStageView'ın kendi başlığındaki
//        PK-gorsel-30 dersi).
//
//  ═══ VERİ TABLOSU — ÜÇ CANLI YAZAR (2026-09-10 ölçümü, bayrak YOK) ════════
//  ┌────────────┬──────────────┬───────────────────────────────────────────┐
//  │ kanal      │ acquisition  │ CANLI YAZAR (sunucu)                      │
//  ├────────────┼──────────────┼───────────────────────────────────────────┤
//  │ LFA DROP   │ EARNED_DROP  │ src/features/lfa/lfa.drop.ts              │
//  │            │              │   `acquisition: 'EARNED_DROP'` + `kazanim │
//  │            │              │   IziniYukselt(...,'LFA düşüşü · <tier>')` │
//  │            │              │ tetik: lfa.socket.ts#resolveDrop, koşulsuz │
//  ├────────────┼──────────────┼───────────────────────────────────────────┤
//  │ LEADERBOARD│ EARNED_RANK  │ src/workers/lfa-leaderboard-reward.worker  │
//  │            │              │   `'Sıralama · <tierName>'`; PM2           │
//  │            │              │   `cryptohighway-worker`, cron 00:00 UTC   │
//  ├────────────┼──────────────┼───────────────────────────────────────────┤
//  │ EVENT      │ EARNED_EVENT │ src/features/reward/early-user-reward      │
//  │            │              │   `'İlk 10.000 oyuncu'`; kayıt anında,     │
//  │            │              │   dosyada 0 `process.env` kapısı           │
//  └────────────┴──────────────┴───────────────────────────────────────────┘
//
//  ⚠ DÖRDÜNCÜ SATIR YOK. Aday metindeki "Sezon 3 · Kademe 12" örneğinin CANLI
//    YAZARI YOKTUR: o cümle yalnız iki YORUM satırında yaşıyor (schema.prisma
//    `sourceLabel` doc satırı + user.item.service.ts başlığı, ikisi de
//    "Sezon 3 · Rütbe 12"). Sezon/quest/Highway Pass/VIP hiçbir yerde
//    `EARNED_*` YAZMIYOR; abonelik `GRANT_SUB` yazıyor (rozet basmaz, doğru).
//    Buraya bir sezon kapısı yazmak, sunucunun asla göndermeyeceği bir söz
//    vermek olurdu ([[feedback_yorum_kodu_taklit_eder]]).
//    Aynı ölçüm ikinci bir hayalet daha buldu: aday metnin "Sıralama · Diamond"
//    örneği de canlı DEĞİL — `REWARD_TABLE` tier adları Primal · Ancient ·
//    Paragon · Normal · Basic'tir. Bu yüzden kuyruk SABİT LİSTE DEĞİL,
//    sunucudan gelen jetondur; istemci tier sözlüğü UYDURMAZ.
//
//  ═══ KAZANIM EĞRİSİ — ÖLÇÜLDÜ ═════════════════════════════════════════════
//  · GÜN 0: kayıt anında ÜÇ dolu hücre, RNG yok (FIRE_MASTER · KEYBOARD ·
//    REFINE_MASTER; `EARLY_USER_TOTAL_SLOTS = 10_000`). Sistem boş envanterde
//    görünmeyen bir özellik olarak DOĞMUYOR.
//  · Düşüş hücresi combo ile dolar. Oranlar YÜZDEDİR (`lfa.waterfall.ts`:
//    `roll = Math.random() * 100`, `Math.min(..., 100)`), yani:
//        P(herhangi bir düşüş, %) = 1.11069 × (1 + combo × 0.0001)
//    ⇒ c=10.000'de %2,22/Omegatsu · c=100.000'de %12,2 · c≥890.300'de %100.
//    ⚠ ÖLÇÜM NOTU (2026-09-10): `lfa.config.ts` içinde `Basic: 1.00 // 100%`
//      yazıyor ve o YORUM YANLIŞ — gövde 1.00'ı %1 olarak kullanıyor
//      (%100 olsaydı her Omegatsu bir Basic düşürürdü). Kod doğru, cümle
//      100 kat şişik. LFA DONUK olduğu için dosyaya DOKUNULMADI; kalem
//      rapora yazıldı ([[feedback_yorum_kodu_taklit_eder]]).
//  · Rütbe hücresi EN ERKEN 1. günün sonunda ve YALNIZ ilk 100'de
//    (`REWARD_TABLE` + `Math.min(rankedUserIds.length, 100)`).
//
//  ═══ HAREKET ─ NE VAR, NE YOK ═════════════════════════════════════════════
//  VAR : hiçbir YENİ animasyon. Hücre bandın kendi tek-atışlık varışının
//        İÇİNDE gelir (`ItemStageView.bandIn` opaklık+kayma) ve dokunuş hissi
//        `LFAPressStyle` — deponun kanıtlanmış basılı-bırak eğrisi
//        (RDLMotion.tapIn 0.08 / tapOut spring 0.22-0.7 ile aynı sayılar).
//  YOK : `repeatForever` yok · `TimelineView` yok · `Canvas` yok · gölge
//        yığını yok ⇒ `onDisappear` borcu da yok.
//  PARK: altın kanıt çipine "mühür parıltısı" DÜŞÜNÜLDÜ, EKLENMEDİ. Kare
//        başına iş sınıfıdır ve bu hatta taban ölçümü yok; ölçülmemiş maliyet
//        eklenmez. İçerik ve UX parkta BEKLEMEDİ, efekt bekledi.
//  REDUCE MOTION: bu dosya travel animasyonu KURMADIĞI için ayrı bir kapı
//        gerekmiyor; bandın varışı zaten tek atış, kapı bir sonraki ekranın
//        kendi geçişidir. Kapalıyken görünen şey BOŞLUK DEĞİL, aynı hücrenin
//        hareketsiz hâlidir — metin, rozet ve chevron aynen durur.
//
//  ═══ REFERANSTAN ALINMAYANLAR ═════════════════════════════════════════════
//  Referansın "How to Obtain" listesi kaynakları AYIRMIYOR: Challenge
//  (oynayarak) ile Shop (satın alarak) aynı satır tipinde, aynı görsel dilde
//  yan yana duruyor — yani o liste aynı zamanda bir SATIŞ HUNİSİDİR. Alınmadı:
//  burada kaynak etiketi YALNIZ `EARNED_*` satırda basılır. Referansın kaynak
//  satırındaki "şu paketten çıkar" yönlendirmesi de alınmadı. Alınan tek şey
//  MEKANİZMADIR: "nesne kendi kökenini taşır ve köken gezilebilir".
//  Özel isim · ikonografi · hamle adı ALINMADI.
//
import SwiftUI

// MARK: - Kapı

/// Kökenin AÇTIĞI kapı.
///
/// 🔴 `.yok` bir EKSİKLİK DEĞİL BİR HÜKÜMDÜR: kapalı bir kapıya götüren
/// etiket sahte vaattir. `EARNED_EVENT` satırı oyuncunun ELİNDEDİR — "İlk
/// 10.000 oyuncu" kapısı onun için zaten geride kalmıştır; oraya bir rota
/// açmak, tekrar girilebilirmiş gibi konuşmak olurdu.
enum KokenKapisi: Equatable {
    case lfa
    case siralamaTahtasi
    case yok

    var acikMi: Bool { self != .yok }

    /// Kapıyı AÇ. Rota haritası TEK YERDE — çağıran ekran hangi rotanın
    /// hangi kanala ait olduğunu BİLMEZ, yalnız kapıyı yürütür.
    ///
    /// ⚠ `.yok` dalı `break`tir: kapı kazara çağrılsa bile hiçbir yere
    /// gitmez (fail-closed).
    @MainActor
    func yurut(_ router: MainFlowRouter) {
        switch self {
        case .lfa:
            router.pushLFA()
        case .siralamaTahtasi:
            router.pushLeaderBoard(context: .lfa)
        case .yok:
            break
        }
    }
}

// MARK: - Kanal

/// Sunucunun CANLI YAZDIĞI kazanım kanalları. Ham değerler `kazanim.ts`
/// sözlüğünden birebirdir; burada YENİ bir kanal İCAT EDİLMEZ — bir kanal
/// ancak canlı bir sunucu yazarı doğduğunda eklenir (nöbetin 1. yasası).
enum KokenKanali: String, CaseIterable {
    case dusus = "EARNED_DROP"
    case rutbe = "EARNED_RANK"
    case olay  = "EARNED_EVENT"

    static func coz(_ ham: String?) -> KokenKanali? {
        guard let ham else { return nil }
        return KokenKanali(rawValue: ham)
    }

    /// Kanal adının tablo anahtarı — kazanım rafının hat adıyla AYNI anahtar
    /// (`SicilHatti.adKey`): aynı parça rafta ve kartta tek adla gezer.
    var adKey: String {
        switch self {
        case .dusus: return "sicil.line.drop"
        case .rutbe: return "sicil.line.rank"
        case .olay:  return "sicil.line.event"
        }
    }

    /// Hücrenin GÖVDESİ — mono band dili (OWNED/LEVEL/FORGED ile aynı şerit),
    /// UYGULAMA dilinde. EN: LFA DROP · LEADERBOARD · EVENT; TR: LFA DÜŞÜŞÜ ·
    /// LİDERLİK TABLOSU · ETKİNLİK. Bant 2026-10-09'da (Blok 139) bütünüyle
    /// anahtarlandı — yarısı anahtarlı yarısı ham bir şerit karışık dilli tek
    /// panel üretirdi. "LFA" iki dilde aynı (KARAR 57/58 kanonik ad).
    var ad: String { SicilMetin.t(adKey) }

    /// SİCİL SATIRI — kanalın kendi cümlesi. Mekanizmayı söyler, teselli
    /// etmez: zorluk bir bedel değil bir MÜLKİYET KANITIDIR.
    var sicilSatiri: String {
        switch self {
        // i18n:[K] 2026-09-10 — köken mührü mantrası — zincir kapandığında düşen kopya. Doktrin metni EN-kanonik
        // kalır; çevrilirse töreni taşıyan cümle değil, tarifi olur.
        case .dusus: return "IT FELL WHEN THE CHAIN CLOSED."
        case .rutbe: return "YOU HELD THE BOARD WHEN THE DAY CLOSED."
        // i18n:[K] 2026-09-10 — köken mührü mantrası — ilk on binin içindeki oyuncu. Doktrin metni EN-kanonik
        // kalır; çevrilirse töreni taşıyan cümle değil, tarifi olur.
        case .olay:  return "YOU WERE INSIDE THE FIRST TEN THOUSAND."
        }
    }

    var kapi: KokenKapisi {
        switch self {
        case .dusus: return .lfa
        case .rutbe: return .siralamaTahtasi
        // 🔴 KAPALI KAPI — gerekçe `KokenKapisi.yok` başlığında.
        case .olay:  return .yok
        }
    }

    /// VoiceOver ipucu — işlevsel, şiirsel değil.
    ///
    /// 🔴 ÜÇÜ DE SÖZLÜKTEN GELİR (2026-09-10). İlk yazımda ham İngilizce
    /// döndürülüyordu ve `strings_doctor` C12'yi kırdı. Doğrusu buydu:
    /// bu satırlar doktrin DEĞİL, ekranı GÖREMEYEN oyuncunun tek yön
    /// tarifidir — erişilebilirlik metni çevrilmezse o oyuncu için ekran
    /// hiç yoktur.
    var sesliIpucu: String {
        switch self {
        case .dusus: return AppLocale.t("koken.gate.hint.drop", value: "Opens LFA")
        case .rutbe: return AppLocale.t("koken.gate.hint.rank", value: "Opens the leaderboard")
        case .olay:  return AppLocale.t("koken.gate.hint.none", value: "No destination — this gate is behind you")
        }
    }

    /// 🔴 KANAL KANITI — bu kanalı YAZAN canlı sunucu dosyası. Nöbet bu yolu
    /// diskte AÇAR ve ham değeri İÇİNDE arar; yol çürürse kanal kanıtsız
    /// kalır ve kırmızı yanar (kanalsız içerik ölü içeriktir).
    var sunucuYazari: String {
        switch self {
        case .dusus: return "src/features/lfa/lfa.drop.ts"
        case .rutbe: return "src/workers/lfa-leaderboard-reward.worker.ts"
        case .olay:  return "src/features/reward/early-user-reward.service.ts"
        }
    }

    /// Sunucunun `sourceLabel` cümlesinin ÖN EKİ — birebir, olduğu gibi.
    var etiketOnEki: String {
        switch self {
        case .dusus: return "LFA düşüşü"
        case .rutbe: return "Sıralama"
        case .olay:  return "İlk 10.000 oyuncu"
        }
    }

    /// Ön ek TEK BAŞINA geldiğinde eklenecek ayrıntı. Yalnız `.olay`ın var:
    /// onun cümlesi kuyruksuzdur ve kendisi bir ayrıntıdır. EN FIRST 10,000 ·
    /// TR İLK 10.000 (sunucunun TR ön ekiyle aynı söz).
    var sabitAyrinti: String? {
        switch self {
        case .dusus, .rutbe: return nil
        case .olay:          return AppLocale.t("koken.band.first10k")
        }
    }
}

// MARK: - Sözlük

enum KokenSozlugu {
    /// Hücre etiketi — band mono dili, uygulama dilinde (EN ORIGIN · TR KÖKEN).
    static var HUCRE_ETIKETI: String { AppLocale.t("koken.band.origin") }

    /// Kanalı tanınmayan ama sunucunun KAZANILMIŞ dediği satır. Kanal adı
    /// uydurulmaz; kafese güvenilir, kapı açılmaz. EN EARNED · TR KAZANILDI
    /// (`kanit.state.earned` ile aynı söz).
    static var BILINMEYEN_AD: String { AppLocale.t("koken.band.earned") }
    static let BILINMEYEN_SATIR = "THE RECORD SAYS EARNED. THE ROAD IS NOT NAMED YET."

    /// Doktrin damgaları — EN kanonik.
    static let MANTRA = "EARNED LEAVES A RECORD. BOUGHT LEAVES NONE."
    static let MANTRA_KAPI = "THE PIECE KNOWS THE WAY BACK."

    static let AYIRAC = " · "

    /// Kuyruk jetonu için izinli alfabe. Tier adları (PRIMAL/ANCIENT/…) ve
    /// "+11" biçimli ekler geçer; başka her şey DÜŞER.
    private static let IZINLI = CharacterSet(
        charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789+ "
    )
    private static let KUYRUK_TAVANI = 16

    /// SERBEST METİNDEN AYRINTI — tanınmayan her şey düşer.
    ///
    /// Kural: etiket ya kanalın ön ekinin KENDİSİDİR (sabit ayrıntı), ya da
    /// "ön ek · kuyruk" biçimindedir ve kuyruk izinli alfabededir. Üçüncü bir
    /// hâl YOKTUR — çünkü üçüncü hâl ekrana ham sunucu metni basmak olurdu.
    static func ayrinti(_ kanal: KokenKanali, _ etiket: String?) -> String? {
        guard let ham = etiket?.trimmingCharacters(in: .whitespacesAndNewlines),
              !ham.isEmpty else { return nil }

        if ham == kanal.etiketOnEki { return kanal.sabitAyrinti }

        let bas = kanal.etiketOnEki + AYIRAC
        guard ham.hasPrefix(bas) else { return nil }
        return jeton(String(ham.dropFirst(bas.count)))
    }

    private static func jeton(_ ham: String) -> String? {
        let t = ham.trimmingCharacters(in: .whitespacesAndNewlines).buyukHarf(.kod)
        guard !t.isEmpty, t.count <= KUYRUK_TAVANI else { return nil }
        guard t.unicodeScalars.allSatisfy({ IZINLI.contains($0) }) else { return nil }
        return t
    }

    /// Hücrenin okuduğu satır: gövde + (varsa) ayrıntı.
    static func govde(_ kanal: KokenKanali?, _ etiket: String?) -> String {
        guard let kanal else { return BILINMEYEN_AD }
        guard let ek = ayrinti(kanal, etiket) else { return kanal.ad }
        return kanal.ad + AYIRAC + ek
    }
}

// MARK: - Hücre

/// Sicil bandının KÖKEN hücresi.
///
/// Çizilme koşulu TEK: `KazanimIzi.rozetBasar` (sunucu kafesinin iOS aynası).
/// Kazanılmamış satırda gövde HİÇ doğmaz — satın alınan sessizdir.
struct KokenHucresi: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let acquisition: String?
    let sourceLabel: String?
    /// Kapıyı açan çağrı. Ekran perdeyi kendi kapatır, sonra yürütür.
    let kapiyiAc: (KokenKapisi) -> Void

    /// 🔴 GÖRÜNÜRLÜK KAPISI — TEK FONKSİYON, İKİ ÇAĞIRAN.
    ///
    /// Band bunu satırı ÇİZMEDEN önce sorar, hücre de kendi gövdesinde sorar.
    /// İkisi aynı FONKSİYONU çağırır; kural iki yerde YAZILI DEĞİLDİR.
    /// Neden band da sormak zorunda: `VStack`in kendi `spacing`i, gövdesi boş
    /// bir sarmalayıcıya da boşluk ayırır — satın alınmış bir parçanın
    /// bandında 10pt'lik sessiz bir delik kalırdı. Sessiz olan SATIR olmalı,
    /// boşluk değil.
    static func gorunur(_ acquisition: String?) -> Bool {
        KazanimIzi.coz(acquisition).rozetBasar
    }

    private var kazanildiMi: Bool { KokenHucresi.gorunur(acquisition) }
    private var kanal: KokenKanali? { KokenKanali.coz(acquisition) }
    private var kapi: KokenKapisi { kanal?.kapi ?? .yok }
    private var govde: String { KokenSozlugu.govde(kanal, sourceLabel) }
    private var satir: String { kanal?.sicilSatiri ?? KokenSozlugu.BILINMEYEN_SATIR }

    var body: some View {
        if kazanildiMi {
            if kapi.acikMi {
                Button {
                    hapticFeedback()
                    SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                    kapiyiAc(kapi)
                } label: { hucre }
                .buttonStyle(LFAPressStyle())
                .accessibilityElement(children: .combine)
                .accessibilityLabel(Text("\(KokenSozlugu.HUCRE_ETIKETI), \(govde)"))
                .accessibilityHint(Text(kanal?.sesliIpucu ?? ""))
                // VoiceOver bunu DÜĞME duyursun — dokunulan her hücre düğmedir.
                .accessibilityAddTraits(.isButton)
            } else {
                hucre
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel(Text("\(KokenSozlugu.HUCRE_ETIKETI), \(govde)"))
            }
        }
    }

    private var hucre: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            HStack(spacing: normalizeWidth(4)) {
                // Blok 139: etiket ANAHTARDA, çözülmüş gelir (EN ORIGIN · TR KÖKEN) → verbatim.
                Text(verbatim: KokenSozlugu.HUCRE_ETIKETI)
                    .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                    // 🔴 KANIT ALTINDIR. Kazanılmamış hücreler bandın nötr
                    // dilinde (beyaz %40) durur; bu hücre YALNIZ kazanılmış
                    // satırda doğduğu için altın burada meşrudur.
                    .foregroundStyle(Color.rdlAltinMetin.opacity(0.8))
                    .tracking(1.5)
                Spacer(minLength: 0)
                if kapi.acikMi {
                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(7), weight: .bold))
                        .foregroundStyle(Color.rdlAltinMetin.opacity(0.55))
                }
            }

            Text(govde)
                .font(.monoOlcekli(normalize(12), relativeTo: .caption2, weight: .black))
                .foregroundStyle(Color.rdlAltinMetin)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(satir)
                .foregroundStyle(Color.rdlSolukIkincil)
                .rdlYazi(.satir)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(8))
        // ⚠ 44 NORMALIZE EDİLMEZ: hedef alanı bir TASARIM ölçüsü değil, HIG
        // mutlak eşiğidir. `normalize` küçük cihazda 1'in altına çarpar ve
        // eşiği sessizce delerdi.
        .frame(minHeight: 44, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalize(8))
                .fill(Color.rdlKart)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(8))
                        // Kanıt satırının çerçevesi de altındır (nötr hücre
                        // beyaz %6). KAZANILAN ile SATIN ALINAN aynı görsel
                        // dili paylaşmaz — ayrım token düzeyinde yazılıdır.
                        .stroke(Color.brandGold.opacity(0.22), lineWidth: 0.5)
                )
        )
    }
}

#Preview {
    VStack(spacing: 8) {
        KokenHucresi(
            acquisition: "EARNED_DROP",
            sourceLabel: "LFA düşüşü · Ancient",
            kapiyiAc: { _ in }
        )
        KokenHucresi(
            acquisition: "EARNED_RANK",
            sourceLabel: "Sıralama · Primal",
            kapiyiAc: { _ in }
        )
        KokenHucresi(
            acquisition: "EARNED_EVENT",
            sourceLabel: "İlk 10.000 oyuncu",
            kapiyiAc: { _ in }
        )
        // Satın alınan SESSİZDİR — aşağıdaki ikisi hiçbir şey çizmez.
        KokenHucresi(acquisition: "PURCHASED_GOLD", sourceLabel: nil, kapiyiAc: { _ in })
        KokenHucresi(acquisition: "UNKNOWN", sourceLabel: nil, kapiyiAc: { _ in })
    }
    .padding()
    .background(Color.rdlZemin)
}
