//
//  HaritaKarti.swift
//  CryptoHighway
//
//  ENVANTER HARİTASI — KART · BÖLÜM · OKUMA NOTU (F21.6 · 2026-09-10)
//
//  ═══ İLKE ════════════════════════════════════════════════════════════════
//  Her eşya kendi KANALINI kendi künyesinde yazar. Envanter bir depo olmaktan
//  çıkıp oynanmamış alt sistemlerin haritasına döner: sahip OLUNMAYAN kalem
//  gizlenmez, görünür durur ve ŞARTINI söyler — dokununca oyuncuyu oraya
//  götürür.
//
//  MANTRA (doktrin damgası, EN kanonik — `HaritaSozlugu`, ekrana basılmaz):
//      EVERY PIECE NAMES ITS ROAD.
//      THE ROAD IS NAMED. THE WALK IS YOURS.
//
//  LORE: Haritada kilit yoktur. Kilit "kapalı" der; harita "buradan geçilir"
//  der. Elde olmayan parça bir eksiklik değil bir YÖNDÜR — zorluk bir bedel
//  değil bir MÜLKİYET KANITIDIR ([[user_zorluk_gece_bekcisi]]).
//
//  ═══ NEREDE DURUR ════════════════════════════════════════════════════════
//  `Inventory.swift` → liste kuyruğu: CODEX'in ALTINDA, eski "CATALOG · N
//  LOCKED" ızgarasının YERİNDE (`haritaVeyaKatalog`). Yeni ekran YOK.
//  Dokunuş: Profil → Envanter (2) → kart zaten açık ekranda (0) → kanal
//  satırı 3. ve SON dokunuştur, varış yüzeyine götürür.
//
//  ═══ KANAL METNİ SUNUCUNUNDUR — BU DOSYA HİÇBİR KANAL ADI YAZMAZ ══════════
//  Satırın adı ve mekanizma cümlesi `HaritaKanali.ad/satir` (EN) ya da
//  `adTr/satirTr` (TR) alanlarından OLDUĞU GİBİ basılır; boş hâlin cümlesi de
//  sunucunun (`bosDurumMetni`). Kanallar sunucuda `kanal-haritasi.ts`
//  içinde canlı config'lerden TÜRETİLİR — `vendor-liquidity.config.ts`
//  (`GOLD_PRICES`) · `tier-grant.config.ts` (`TIER_GRANTS`) · LFA havuz
//  yüklemi · canlı `CaravanItem` penceresi. Yeni bir kalem eklendiğinde
//  iOS'ta düzeltilecek bir liste YOKTUR (nöbet Y2 bu dosyada kanal literali
//  bulursa kırmızı yanar).
//
//  ═══ KANAL KANITI — SUNUCU DEFTERİ (2026-09-10 ölçümü) ═══════════════════
//  ┌──────────────────┬────────────┬──────────┬───────────────────────────────┐
//  │ kanal            │ iz         │ talep    │ canlı yazar                   │
//  ├──────────────────┼────────────┼──────────┼───────────────────────────────┤
//  │ LFA_DROP         │ EARNED_DROP│ ACIK     │ lfa.drop.ts resolve*Drop      │
//  │ RANK_SLICE       │ EARNED_RANK│ ACIK     │ lfa-leaderboard-reward.worker │
//  │ TERMINAL_CARAVAN │ PURCH_GOLD │ ACIK     │ matching.engine.ts (nötr)     │
//  │ SUB_DELIVERY     │ GRANT_SUB  │ ACIK     │ subscription-grant (nötr)     │
//  │ CASH_SKU         │ PURCH_CASH │ ACIK     │ purchase.service.ts (nötr)    │
//  │ QUEST_REWARD     │ UNKNOWN    │ BAYRAK   │ karta ÇIKMAZ (QUESTS_ENABLED) │
//  │ SEASON_TIER      │ UNKNOWN    │ BAYRAK   │ karta ÇIKMAZ (SEASON_ENABLED) │
//  │ EVENT_TRACK      │ UNKNOWN    │ BAYRAK   │ karta ÇIKMAZ (EVENTS_ENABLED) │
//  │ EARLY_ARRIVAL    │ EARNED_EVT │ KAPALI   │ karta ASLA çıkmaz (kohort)    │
//  └──────────────────┴────────────┴──────────┴───────────────────────────────┘
//  Karanlık üçlü bayrak açıldığı gün sunucudan kendiliğinden belirir; burada
//  hatırlanacak bir şey yoktur. Sıra da sunucunun: kazanım önce (brandGold),
//  ödeme SONDA (nötr). Bu dosya `sorted`/`reversed` bilmez (nöbet Y6).
//
//  ═══ SAHİP OLUNAN KOPYA — AYNI HÜCRE KÖKENİ GÖSTERİR ═════════════════════
//  Harita elde OLMAYANI çizer. Elde olanın "aynı hücresi" iki kardeş yüzeyde
//  zaten canlı: liste satırında `KokenMuhru` (brandGold damga, yalnız
//  `EARNED_*`) ve sahnede `KokenHucresi` (sunucunun `sourceLabel`i + kapı).
//  Elde olanı burada İKİNCİ kez basmak çifte vitrindir (İ3 kaydı) — yapılmadı.
//  Doktrin parçaları CODEX'te set olarak durur, sarf kodları vitrin kalemi
//  değildir: evren `HaritaBolumuHesap.evren` ile iki canlı kümeden türer.
//
//  ═══ KAZANIM EĞRİSİ — ÖLÇÜLDÜ ═════════════════════════════════════════════
//  Harita 0. günden ücretsizdir ve öyle KALIR (katalogu gizlemek "zorluk
//  gizlenemez" hükmünü çiğner); kazanılan şey HÜCREdir. İlk dolu hücre ≈ 62.
//  Omegatsu (`BASE_DROP_RATES` Σ %1,111 · combo 0 · medyan ln0,5/ln(1−p));
//  combo 10.000'de 31, 100.000'de ≈5. Sıralama dilimi ilk gün ama ilk 100.
//  ⚠ `lfa.config.ts` `Basic: 1.00 // 100%` yorumu YALAN (kod %1 okur) —
//    LFA DONUK, dosyaya dokunulmadı; rapora yazıldı.
//
//  ═══ HAREKET — 🅿 PARK-OLCUM ══════════════════════════════════════════════
//  ÖLÇÜM BORCU: bu dosyada hiçbir animasyon YOKTUR ve bu bir tercih değil
//  ölçümün hükmüdür.
//  TASARLANAN (park):
//    · "+N MORE ROADS" açılışı → `RDLMotion.akici(.reveal)` (0,22 s easeOut,
//      akordiyon; yeni sayı icat edilmez — token repoda zaten yaşıyor)
//    · satır varışı → `RDLMotion.staggerDelay(index)` (tavan 6×35 ms = 210 ms)
//    · basılı-bırak → zaten `LFAPressStyle` (tapIn 0,08 / tapOut spring) —
//      bu VAR, çünkü yeni maliyet değil, deponun kanıtlı dokunuş hissi.
//  (a) KARE BÜTÇESİ — verilemiyor. Taban VAR ve KIRMIZI:
//      `karne/perf-taban-2026-08-22/OLCUM.md` build 360 · iPhone Air · min
//      107 fps (kapı ≥110 ✗) · hitch ORT 14,5 ms/s (kapı ≤5 ✗). Belge park
//      efektlerini BLOK B'ye bağlar: yalnız cihazda "önce/sonra" örneğiyle
//      iner ve önce BLOK A gelir. Cihaz Reader'da; bu oturum "sonra"yı
//      üretemez. Maliyet SINIFI: `tools/perf/offscreen_baseline.txt`
//      kovalarının hiçbirine girmiyor (gölge yok · blur yok · gradyan yok ·
//      GeometryReader yok · Canvas/TimelineView yok · parçacık yok) — sınıf
//      ucuz GÖRÜNÜYOR, sayı YOK; sayı olmadan efekt girmez.
//  (b) REDUCE MOTION HÂLİ = SEVK EDİLEN HÂL: "+N" dokununca satırlar SNAP
//      eder — kaymadan, tam opaklıkta, tam metinle. Boşluk değil, dürüst hâl.
//  (c) YAŞAM DÖNGÜSÜ: `repeatForever` yok ⇒ `onDisappear` borcu yok.
//      Ölçüm indiğinde de tek atış kalır; nöbet Y9 `ÖLÇÜM BORCU` literali
//      dururken herhangi bir animasyon sembolü belirirse kırmızı yanar, ham
//      `withAnimation(.easeInOut` ise koşulsuz yasaktır (Reduce Motion
//      kapısını atlar).
//  Kutlama ÜRETİLMEDİ: harita bir okuma yüzeyidir; kazanım anının töreni
//  zaten `SetCompletionHost`/achievement host'ta.
//
//  ═══ UX — KAZANILAN ≠ SATIN ALINAN, TOKEN DÜZEYİNDE ══════════════════════
//  Renk SUNUCUDAN gelir (`renkRolu`, `kazanimYolu`ndan türetilir); istemci
//  ikinci kez karar VERMEZ, yalnız token'a çevirir ve bunu TEK yerde yapar:
//  `HaritaRenkKanunu`. Bu dosyada `brandGold` YALNIZ o kanunun altın dalında
//  geçer (nöbet Y5). Kazanım satırı: brandGold metin + 2pt brandGold fitil.
//  Ödeme satırı: `colorTextDark.dimmed()`, fitil YOK, ilk ödeme satırından
//  önce hairline ayırıcı — listenin SONUNDA durur.
//  Kilit ikonu YOK · kırmızı "!" YOK · geri sayım YOK · "son şans" YOK.
//  Hedef alanı: her `Button` `.frame(minHeight: 44)` — 44 NORMALIZE EDİLMEZ
//  (HIG mutlak eşiği) — ve `.contentShape(Rectangle())`; native Button ⇒
//  VoiceOver DÜĞME, etiket "<ad>. <satir>", ipucu "Opens <yüzey>".
//  `yuzey == YOK` satırı DÜĞME DEĞİLDİR: gitmediği yere düğme konmaz.
//
//  ═══ REFERANSTAN ALINMAYANLAR ═════════════════════════════════════════════
//  ① 'Shop' satırı kazanım satırlarıyla aynı listede aynı dille — ALINMADI.
//  ② 20+ kırmızı "!" rozet baskısı (ref. 17) — ALINMADI; dürtü bilgi değildir.
//  ③ Kanalın yanına oran/kademe iddiası — ALINMADI; `resolveTieredDrop` her
//     item'ı her kademede düşürür, "Ancient'ten gelir" yanlış olurdu.
//  ④ Kilit ikonu — ALINMADI; biz ŞART söyleriz.
//  Özel isim · ikonografi · hamle adı taşınmadı.
//
import SwiftUI

// MARK: - Punto kapısı — Dynamic Type

/// Haritanın TEK punto kapısı. `dinamik_tip_guard` (2026-09-10) sabit punto
/// sitesini mandallıyor: 2.484 taban, yeni site GİREMEZ. Bu yüzeyin ilk
/// kesimi 17 sabit site taşıyordu ve mandal kırmızıydı. Punto artık yalnız
/// buradan gelir ve oyuncunun "Daha Büyük Metin" ayarıyla büyür:
///   · Inter gövde → `Font.custom(_:size:relativeTo:)` — ayar değişince
///     kendi başına yeniden ölçeklenir (varsayılan Large'da piksel aynı).
///   · Mono bant / SF Symbol → SEMANTİK stil (`.caption2` / `.caption`,
///     `design: .monospaced`) — `KunyeUcBlok` ile aynı seçim.
/// ⚠ ÜÇÜNCÜ KOPYA, BİLEREK VE KAYITLI: aynı mekanizma `KanitTip` ve
///   `WitnessTip`te yaşıyor; ikisi de aynı gün uçuşta olan kardeş hatların
///   HENÜZ İNMEMİŞ dosyaları. Onlara bağlanmak bu haritayı başka bir hattın
///   düşüşüne bağlardı. Ortak `RDLTip`e terfi üç hat da indikten sonraki
///   KALAN kalemidir. Bu bir eşik/kural kopyası değil bir ÖLÇEK MEKANİZMASI
///   kopyasıdır — sayı taşımaz, hüküm taşımaz.
/// `@MainActor`: `normalize()` ana aktöre bağlı (KanitTip'in sim derlemesi
/// dersi, 2026-09-10).
@MainActor
enum HaritaTip {
    /// Inter gövde — Dynamic Type ile canlı ölçeklenir.
    static func inter(_ punto: CGFloat, weight: Font.Weight = .regular) -> Font {
        Font.custom(interAdi(weight), size: normalize(punto), relativeTo: .body)
    }

    /// Mono bant (başlık · sayaç · kanal adı · cümle) — semantik stil.
    static func mono(_ stil: Font.TextStyle = .caption2, weight: Font.Weight = .bold) -> Font {
        Font.system(stil, design: .monospaced, weight: weight)
    }

    /// SF Symbol — yanındaki metinle birlikte büyür.
    static func simge(weight: Font.Weight = .bold) -> Font {
        Font.system(.caption2, weight: weight)
    }

    /// Ad haritası `Extensions&Enums/Font.swift` → `Font.inter` ile AYNI
    /// (Inter18pt-*); yalnız bu yüzeyin kullandığı ağırlıklara daraltıldı,
    /// bilinmeyen ağırlık Regular'a düşer.
    private static func interAdi(_ w: Font.Weight) -> String {
        switch w {
        case .black:    return "Inter18pt-Black"
        case .bold:     return "Inter18pt-Bold"
        case .semibold: return "Inter18pt-SemiBold"
        case .medium:   return "Inter18pt-Medium"
        default:        return "Inter18pt-Regular"
        }
    }
}

// MARK: - Renk kanunu — TEK YER

/// Sunucunun `renkRolu`sunu token'a çevirir. Dosyada `brandGold` yalnız burada,
/// yalnız `.brandGold` dalında geçer. Bilinmeyen rol `.notr`a düşer
/// (`HaritaRenkRolu.coz`, fail-closed) — kanıt dili kazara giydirilmez.
enum HaritaRenkKanunu {
    static func metin(_ rol: HaritaRenkRolu) -> Color {
        switch rol {
        case .brandGold: return Color.brandGold
        case .notr:      return Color.colorTextDark.dimmed()
        }
    }

    static func altSatir(_ rol: HaritaRenkRolu) -> Color {
        switch rol {
        case .brandGold: return Color.brandGold.opacity(0.62)
        case .notr:      return Color.colorTextDark.opacity(0.42)
        }
    }

    /// Kazanım satırının 2pt fitili. Ödeme satırında fitil YOKTUR (`nil`).
    static func fitil(_ rol: HaritaRenkRolu) -> Color? {
        switch rol {
        case .brandGold: return Color.brandGold.opacity(0.85)
        case .notr:      return nil
        }
    }
}

// MARK: - Bölüm

/// Envanter kuyruğunun HARİTA bölümü — elde olmayan kartlar, sunucu sırasıyla.
struct HaritaBolumu: View {
    let kartlar: [HaritaKarti]
    /// CODEX'in çizdiği kodlar — burada tekrar edilmez (çifte vitrin yok).
    let doktrinKodlari: Set<String>
    /// Sarf malzemeleri — vitrin kalemi değil, ayrı ekonomi sınıfı.
    let sarfKodlari: Set<String>
    @EnvironmentObject private var router: MainFlowRouter

    var body: some View {
        let evren = HaritaBolumuHesap.evren(kartlar, doktrinKodlari: doktrinKodlari, sarfKodlari: sarfKodlari)
        let sayim = HaritaBolumuHesap.sayim(evren)
        let acikKartlar = HaritaBolumuHesap.eldeOlmayan(evren)

        VStack(alignment: .leading, spacing: normalizeHeight(10)) {
            baslik(sayim)

            if acikKartlar.isEmpty {
                haritaEmptyState
            } else {
                ForEach(acikKartlar) { kart in
                    HaritaKartiGorunumu(kart: kart)
                }
            }
        }
        .padding(.horizontal, normalizeWidth(4))
    }

    // MARK: Başlık

    private func baslik(_ sayim: HaritaBolumuHesap.Sayim) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(6)) {
                Text(HaritaMetin.t("harita.title"))
                    .font(HaritaTip.mono(.caption, weight: .black))
                    .foregroundStyle(.white.opacity(0.55))
                    .tracking(2)
                Spacer()
                Text(sayacMetni(sayim))
                    .font(HaritaTip.mono(.caption2, weight: .bold))
                    .foregroundStyle(.white.opacity(0.35))
            }
            .padding(.top, normalizeHeight(20))

            Text(HaritaMetin.t("harita.subtitle"))
                .font(HaritaTip.inter(11, weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.5))
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    /// "N ON THE MAP · H OF T HELD". Üç sayı TEK evrenden (`Sayim.tutarli`);
    /// tutarsızsa başlık sayı BASMAZ — yalan bir sayı boş bir sayaçtan pahalıdır.
    /// ZERO LAW: elde sıfırsa "0 OF T" yerine kelime konuşur.
    private func sayacMetni(_ s: HaritaBolumuHesap.Sayim) -> String {
        guard s.tutarli else { return "" }
        if s.elde == 0 {
            return HaritaMetin.tf("harita.count.none", HaritaBicim.sayi(s.haritada))
        }
        let elde = HaritaMetin.tf("harita.count.held", HaritaBicim.sayi(s.elde), HaritaBicim.sayi(s.toplam))
        if s.haritada == 0 { return elde }
        return HaritaMetin.tf("harita.count.unheld", HaritaBicim.sayi(s.haritada), elde)
    }

    // MARK: Boş durum — her mevki elde

    /// Adı `<ad>EmptyState` — `bos_durum_altin_standart_guard` boş durumu
    /// SEMBOL ADINDAN keşfeder; başka bir ad bu yüzeyi dört-parça yasasının
    /// (glif · başlık + sebep · kapı · EN+TR) görüş alanı DIŞINDA bırakırdı
    /// (`tek_bos_durum_recete_guard`ın kayıtlı kusur sınıfı).
    private var haritaEmptyState: some View {
        VStack(spacing: normalizeHeight(8)) {
            Image(systemName: "map")
                .font(.system(.title, weight: .light))
                .foregroundStyle(.colorTextDark.opacity(0.35))
            Text(HaritaMetin.t("harita.empty.title"))
                .font(HaritaTip.inter(14, weight: .semibold))
                .foregroundStyle(.colorTextDark.opacity(0.55))
            Text(HaritaMetin.t("harita.empty.body"))
                .font(HaritaTip.inter(11, weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.4))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, normalizeWidth(28))
            Button {
                hapticFeedback()
                SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                router.pushQuantumForge()
            } label: {
                Text(HaritaMetin.t("harita.empty.cta"))
                    .font(HaritaTip.inter(13, weight: .black))
                    .foregroundStyle(Color.colorBackgroundDark)
                    // 🔴 KAPININ ADI KIRPILMAZ (2026-09-13, G-serisi).
                    // `karne/probe/inventory-alt.png`: `OPEN QUANTUM REFOR…`
                    // Boş-durum kapısının ÜSTÜNDEKİ YAZI kesilirse oyuncu
                    // nereye gittiğini bilmez — kapı hâlâ orada ama adı yok.
                    // Emsal ve gerekçe `UpgradeBadge`de yazılı: daralması
                    // gereken taraf GÖVDE metnidir, çağrının kendisi değil.
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                    .padding(.horizontal, normalizeWidth(18))
                    .padding(.vertical, normalizeHeight(12))
                    .frame(minHeight: 44)
                    .background(Capsule().fill(Color.brandCyan))
                    .contentShape(Rectangle())
            }
            .buttonStyle(LFAPressStyle())
            .accessibilityAddTraits(.isButton)
            .padding(.top, normalizeHeight(6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(20))
    }
}

// MARK: - Kart

/// Elde OLMAYAN bir kalemin kartı: ad + "NOT HELD" + kanal satırları.
struct HaritaKartiGorunumu: View {
    let kart: HaritaKarti
    @State private var acik = false
    @EnvironmentObject private var router: MainFlowRouter

    var body: some View {
        let kat = HaritaBolumuHesap.katlanan(kart.kanallar, acik: acik)

        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            kunye

            if let bos = kart.bosDurumMetni {
                bosSatiri(bos)
            }

            ForEach(Array(kat.gorunen.enumerated()), id: \.element.id) { sira, kanal in
                // Ödeme satırları listenin SONUNDA (sıra sunucunun); ilk nötr
                // satırdan önce hairline ayırıcı — iki dil aynı blokta karışmaz.
                if sira > 0, kat.gorunen[sira - 1].rol == .brandGold, kanal.rol == .notr {
                    Rectangle()
                        .fill(Color.white.opacity(0.08))
                        .frame(height: 0.5)
                        .padding(.vertical, normalizeHeight(2))
                }
                kanalSatiri(kanal)
            }

            if HaritaBolumuHesap.katlamaDugmesiVar(kart.kanallar.count) {
                katlamaDugmesi(gizli: kat.gizli)
            }
        }
        .padding(.horizontal, normalizeWidth(14))
        .padding(.vertical, normalizeHeight(10))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(.colorSurfaceDark2)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .stroke(Color.white.opacity(0.08), lineWidth: 0.5)
                )
        )
        .padding(.horizontal, normalizeWidth(12))
    }

    // MARK: Künye — ikon silüet, ad, NOT HELD

    private var kunye: some View {
        HStack(spacing: normalizeWidth(10)) {
            // Silüet grameri `LockedRelicTile` ile aynı: düşük opaklık + kesikli
            // çerçeve. KİLİT İKONU YOK — kilit "kapalı" der, biz şart söyleriz.
            ItemIcon(itemCode: kart.itemCode, imageUrl: kart.imageUrl.isEmpty ? nil : kart.imageUrl, size: normalize(40))
                .opacity(0.45)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .stroke(Color.white.opacity(0.18), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                )
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                // SUNUCUDAN gelir (`KanalSatiri.ad/adTr`) — dil orada seçilir.
            Text(verbatim: kart.name)
                    .font(HaritaTip.inter(14, weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.7))
                    .lineLimit(1)
                Text(HaritaMetin.t("harita.card.unheld"))
                    .font(HaritaTip.mono(.caption2, weight: .bold))
                    .foregroundStyle(.white.opacity(0.35))
                    .tracking(1)
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Boş hâl — sunucunun cümlesi, olduğu gibi, nötr, dokunulmaz

    private func bosSatiri(_ bos: HaritaBosMetin) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            Text(bos.ad.uppercased(with: LanguageManager.shared.locale))
                .font(HaritaTip.mono(.caption2, weight: .black))
                .foregroundStyle(.white.opacity(0.4))
                .tracking(1.2)
            // SUNUCUDAN gelir (`KanalSatiri.satir/satirTr`) — dil orada seçilir.
            Text(verbatim: bos.satir)
                .font(HaritaTip.mono(.caption2, weight: .bold))
                .foregroundStyle(.white.opacity(0.35))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, normalizeHeight(4))
        .accessibilityElement(children: .combine)
    }

    // MARK: Kanal satırı — açık yüzey DÜĞMEDİR, kapalı yüzey DEĞİLDİR

    private func kanalAdi(_ kanal: HaritaKanali) -> String {
        let ham = HaritaDil.tr ? kanal.adTr : kanal.ad
        return ham.uppercased(with: LanguageManager.shared.locale)
    }

    private func kanalCumlesi(_ kanal: HaritaKanali) -> String {
        HaritaDil.tr ? kanal.satirTr : kanal.satir
    }

    private func sesliEtiket(_ kanal: HaritaKanali) -> String {
        "\(kanalAdi(kanal)). \(kanalCumlesi(kanal))"
    }

    @ViewBuilder
    private func kanalSatiri(_ kanal: HaritaKanali) -> some View {
        if kanal.varis.acikMi {
            Button {
                hapticFeedback()
                SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                kanal.varis.yurut(router)
            } label: {
                kanalGovdesi(kanal)
            }
            .buttonStyle(LFAPressStyle())
            .accessibilityElement(children: .combine)
            .accessibilityLabel(Text(sesliEtiket(kanal)))
            .accessibilityHint(Text(HaritaMetin.t(kanal.varis.ipucuKey)))
            .accessibilityAddTraits(.isButton)
        } else {
            kanalGovdesi(kanal)
                .accessibilityElement(children: .combine)
                .accessibilityLabel(Text(sesliEtiket(kanal)))
                .accessibilityHint(Text(HaritaMetin.t(kanal.varis.ipucuKey)))
        }
    }

    private func kanalGovdesi(_ kanal: HaritaKanali) -> some View {
        HStack(alignment: .top, spacing: normalizeWidth(8)) {
            if let fitil = HaritaRenkKanunu.fitil(kanal.rol) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(fitil)
                    .frame(width: 2)
                    .padding(.vertical, normalizeHeight(4))
            }
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                Text(kanalAdi(kanal))
                    .font(HaritaTip.mono(.caption2, weight: .black))
                    .foregroundStyle(HaritaRenkKanunu.metin(kanal.rol))
                    .tracking(1.2)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(kanalCumlesi(kanal))
                    .font(HaritaTip.mono(.caption2, weight: .bold))
                    .foregroundStyle(HaritaRenkKanunu.altSatir(kanal.rol))
                    .tracking(0.3)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            if kanal.varis.acikMi {
                Image(systemName: "chevron.right")
                    .font(HaritaTip.simge(weight: .bold))
                    .foregroundStyle(HaritaRenkKanunu.metin(kanal.rol).opacity(0.55))
                    .padding(.top, normalizeHeight(3))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, normalizeHeight(5))
        // 44 NORMALIZE EDİLMEZ: HIG mutlak eşiği; normalize küçük cihazda deler.
        .frame(minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
    }

    // MARK: "+N MORE ROADS" — SNAP (ÖLÇÜM BORCU: animasyon park)

    private func katlamaDugmesi(gizli: Int) -> some View {
        Button {
            hapticFeedback()
            acik.toggle()
        } label: {
            HStack(spacing: normalizeWidth(6)) {
                Text(acik
                     ? HaritaMetin.t("harita.less")
                     : HaritaMetin.tf("harita.more", HaritaBicim.sayi(gizli)))
                    .font(HaritaTip.mono(.caption2, weight: .black))
                    .foregroundStyle(.white.opacity(0.45))
                    .tracking(1)
                Spacer(minLength: 0)
                Image(systemName: acik ? "chevron.up" : "chevron.down")
                    .font(HaritaTip.simge(weight: .bold))
                    .foregroundStyle(.white.opacity(0.35))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(LFAPressStyle())
        .accessibilityLabel(Text(HaritaMetin.t(acik ? "harita.a11y.less" : "harita.a11y.more")))
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - Okuma notu — düşüş DÜRÜSTTÜR, sessiz değil

/// Harita okunamadığında eski kilitli vitrinin üstünde durur ve bunu SÖYLER.
/// Sahip olunan hiçbir şey gizlenmez; yalnız kanallar okunamamıştır.
struct HaritaOkumaNotu: View {
    let yenidenOku: () -> Void

    var body: some View {
        HStack(spacing: normalizeWidth(8)) {
            Text(HaritaMetin.t("harita.failed.title"))
                .font(HaritaTip.mono(.caption2, weight: .black))
                .foregroundStyle(.white.opacity(0.45))
                .tracking(1)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button {
                hapticFeedback()
                yenidenOku()
            } label: {
                Text(HaritaMetin.t("harita.failed.cta"))
                    .font(HaritaTip.mono(.caption2, weight: .black))
                    .foregroundStyle(Color.brandCyan.opacity(0.85))
                    .tracking(1)
                    .padding(.horizontal, normalizeWidth(8))
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(LFAPressStyle())
            .accessibilityAddTraits(.isButton)
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(16))
    }
}

#Preview {
    let altin = HaritaKanali(
        id: "LFA_DROP", ad: "LFA Drop",
        satir: "Every Omegatsu you close rolls once. The chain decides, not the wallet.",
        adTr: "LFA Düşüşü", satirTr: "Kapattığın her Omegatsu bir kez zar atar.",
        renkRolu: "brandGold", yuzey: "LFA"
    )
    let rutbe = HaritaKanali(
        id: "RANK_SLICE", ad: "Rank Slice",
        satir: "Hold a place in the standings when the board closes. This one cannot be bought.",
        adTr: "Sıralama Dilimi", satirTr: "Tahta kapanırken sıralamada bir yer tut.",
        renkRolu: "brandGold", yuzey: "LEADERBOARD"
    )
    let kervan = HaritaKanali(
        id: "TERMINAL_CARAVAN", ad: "Terminal Caravan",
        satir: "The caravan lists it for Gold. Gold changes hands; no proof is minted.",
        adTr: "Terminal Kervanı", satirTr: "Kervan onu Gold ile ilana çıkarır.",
        renkRolu: "notr", yuzey: "TERMINAL"
    )
    let kart = HaritaKarti(
        itemId: "i1", itemCode: "MOMENTUM_LENS", name: "Momentum Lens", imageUrl: "",
        sahip: false, adet: 0, acquisition: nil, sourceLabel: nil, kanitRozeti: false,
        kanallar: [altin, rutbe, kervan], bosDurum: "YOK", bosDurumMetni: nil
    )
    let yolsuz = HaritaKarti(
        itemId: "i2", itemCode: "ITM_099", name: "Unlisted Relic", imageUrl: "",
        sahip: false, adet: 0, acquisition: nil, sourceLabel: nil, kanitRozeti: false,
        kanallar: [], bosDurum: "YOLSUZ",
        bosDurumMetni: HaritaBosMetin(ad: "No open road", satir: "This piece sits outside every live pool today.")
    )
    return ScrollView {
        HaritaBolumu(kartlar: [kart, yolsuz], doktrinKodlari: [], sarfKodlari: [])
    }
    .background(Color.colorBackgroundDark)
    .environmentObject(MainFlowRouter())
}
