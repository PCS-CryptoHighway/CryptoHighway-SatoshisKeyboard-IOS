//
//  LineDepthRail.swift
//  CryptoHighway
//
//  LINE DEPTH — HAT DERİNLİĞİ · CODEX satırının okuma şeridi
//  (2026-09-10 · indeks 21.6 · iç ad hat-ocagi)
//
//  ═══ NEDEN VAR ══════════════════════════════════════════════════════════
//  CODEX satırı bugün bir KOLEKSİYON ekseni taşıyor: `setOwned/5`, yaldız
//  yıldızı, 5/5 unvan kapsülü. Bir YATIRIM ekseni yok: hattın seviyesi,
//  hatta biriken emek, o emeği açan tavan, geri alma — hiçbiri ekranda
//  değil. Oysa sayaç ZATEN dönüyor: takılı kimlik parçası, kapanan her
//  Omegatsu zincirinde `masteryCount` +1 alıyor ve oyuncu bunu sahnede
//  "m/25" olarak görüyor. Bu şerit o parçalık sayaçların HAT TOPLAMINI,
//  toplamın açtığı kademeyi ve kademeyi tutan tavanı aynı satıra yazar.
//
//  ═══ İKİ KANAL — ikisi de canlı, ikisi de bayraksız ═════════════════════
//  YAKIT  = ZİNCİR  (`registerIdentityMasteryTick` → `UserItem.masteryCount`)
//  TAVAN  = STREAK  (`recordActivity` → `SignalProgress.currentStreak`)
//  Kanal cümleleri oyuncuya AÇIKÇA yazılır (`identity.depth.fuel` ·
//  `identity.depth.ceiling`) — derinliği gösterip nasıl kazanılacağını
//  söylememek bir tuzaktır.
//
//  🔴 TAVAN YALNIZ `currentStreak`. `SignalProgress` aynı gövdede `paidTier`
//     ve `signalLevel` de taşır; sunucuda `signalLevel` aboneliğe ANINDA
//     4 döner. Bu dosya o iki adı KULLANMAZ (nöbet Y3 kodda arar).
//
//  ═══ KAZANILAN ≠ SATIN ALINAN — tek renk kapısı ═════════════════════════
//  `Color.brandGold` bu dosyada YALNIZ `renk(_:)` içinde geçer ve yalnız
//  çekirdek `"brandGold"` dediğinde döner (tamamı kazanılmış). Satın alınan
//  parça SAYILIR ama nötr kalır; cümlesi ekranda: "Bought pieces still
//  count. They just do not wear the gold."
//
//  ═══ GERİ ALMA YAPIDADIR ════════════════════════════════════════════════
//  Burada harcanan bir şey yok ⇒ geri alınacak bir şey yok. Bir düğme
//  DEĞİL, bir cümle: `identity.depth.reset` her hâlde yazılıdır.
//
//  ═══ ÇIKTI YALNIZ KİMLİK/KANIT ══════════════════════════════════════════
//  Kademe adı [K] (`HatDerinligiKademeleri`, `Text(verbatim:)`), düğüm
//  sayacı, katkı listesi. Sıralama satırı değişmez; combo/drop/tier/quantum/
//  pasif okunmaz. LFA'nın ETRAFINA, İÇİNE değil.
//
//  ═══ 🔴 ÖLÇÜM BORCU — HAREKET BİLEREK YOK ═══════════════════════════════
//  Bu dosyada tek bir animasyon yoktur ve bu bir eksiklik değil bir KARARDIR.
//  Taban ölçümü VAR ve KIRMIZI (`karne/perf-taban-2026-08-22/OLCUM.md`:
//  build 360 · iPhone Air · min 107 fps (kapı ≥110 ✗) · hitch 14,5 ms/s
//  (kapı ≤5 ✗)). Belge park efektlerini BLOK B'ye bağlıyor: yalnız
//  önce/sonra cihaz örnekleriyle iner. Sunucu bildirimindeki
//  `hareket.dugum-varisi` (RDLMotion.reveal · 0 yeni katman) bu yüzden
//  PARK-OLCUM; sevk edilen hâl Reduce Motion hâlinin ta kendisidir: sayı
//  değişince SNAP eder, katkı listesi açılınca SNAP eder. Nöbet (Y7) bu
//  borcu kırmızıyla korur: buraya hareket girerse önce ölçüm, sonra yasa.
//
//  ═══ DOKUNUŞ ════════════════════════════════════════════════════════════
//  Okuma bloğu 0 dokunuş (CODEX satırı zaten görünür). Tek dokunma hedefi
//  katkı listesini açan `Button` — ≥44pt, VoiceOver'a DÜĞME der, ipucu
//  taşır. Yeni ekran AÇILMAZ (kazanılmış ödüle üç adım kusuru tekrar
//  edilmedi; `MainFlowRouter`e dokunulmadı). Jest YOK: `onTapGesture`
//  değil `Button`.
//
//  Nöbet: `tools/numbers/hat_ocagi_guard.py` · Mutasyon: `hat_ocagi_mutasyon.py`
//

import SwiftUI

struct LineDepthRail: View {
    // Ölçekli tipografi ORTAM OKUMASI ister: `monoOlcekli`/`interOlcekli`
    // `UIFontMetrics`i gövde çizilirken sorar; ortam okunmazsa SwiftUI
    // ayar değişince gövdeyi yeniden çizmez ve punto DONAR.
    @Environment(\.dynamicTypeSize) private var dinamikTip

    let hat: IdentitySet
    let items: [UserItem]

    /// Boş durumun KAPISI — kuşanmanın yapıldığı yere çıkar.
    ///
    /// Opsiyonel: kanalı olmayan montaj yeri değişmek zorunda değil, ama
    /// kanal verildiği an kapı canlanır. `nil` iken düğme görünmez ve
    /// dokunulamaz — boş durum hiçbir zaman OLMAYAN bir yere söz vermez.
    var gardirobaGit: (() -> Void)? = nil

    /// TAVAN kaynağı — `currentStreak`. Kök enjeksiyonu `AppCoordinator`
    /// (`.environmentObject(signalVM)`); Profil ağacında `AchievementsTeaserCard`
    /// aynı nesneyi aynı yolla okur.
    @EnvironmentObject private var signalVM: SignalViewModel

    @State private var katkiAcik = false

    // MARK: - Türev

    private var envanter: [HatParcasi] {
        items.map {
            HatParcasi(itemCode: $0.itemCode,
                       masteryCount: $0.masteryCount ?? 0,
                       quantity: $0.quantity,
                       acquisition: $0.acquisition)
        }
    }

    private var maliyet: Int { IdentityAppearanceSlot.ustaEsik }

    private var sonuc: HatDerinligiSonucu {
        HatDerinligi.hesapla(kodlar: hat.codes,
                             envanter: envanter,
                             currentStreak: signalVM.signalProgress?.currentStreak ?? 0,
                             maliyet: maliyet)
    }

    private var ulasilan: HatDerinligiKademeleri.Kademe? {
        HatDerinligiKademeleri.ulasilan(hat: hat.rawValue, dugum: sonuc.dugum)
    }

    private var sonraki: HatDerinligiKademeleri.Kademe? {
        HatDerinligiKademeleri.sonraki(hat: hat.rawValue, dugum: sonuc.dugum)
    }

    /// TEK renk kapısı — `brandGold` yalnız burada ve yalnız çekirdek
    /// "kazanıldı" dediğinde.
    private func renk(_ ton: String) -> Color {
        ton == HatDerinligi.altinToken ? Color.brandGold : Color.brandMuted
    }

    private var tavanMetni: String {
        sonuc.tavan > 0 ? AppLocale.plural("identity.depth.days", sonuc.tavan) : ZeroLaw.dayOne
    }

    // MARK: - Gövde

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            okumaBlogu
                .accessibilityElement(children: .combine)
                .accessibilityLabel(sesliCumle)

            // KATKI LİSTESİ — tek dokunma hedefi. ≥44pt · DÜĞME · ipucu.
            Button {
                // ÜÇ DUYU: açılıp kapanan bir liste parmakta da duyulur.
                // Ses YOK — bu bir kutlama değil bir GÖZ AÇMA (kakofoni yasası).
                HapticManager.fire(.soft)
                katkiAcik.toggle()
            } label: {
                HStack(spacing: normalizeWidth(6)) {
                    Text(AppLocale.t("identity.depth.carried"))
                        .font(.monoOlcekli(normalize(8), relativeTo: .caption2, weight: .black))
                        .tracking(1.5)
                        .foregroundStyle(Color.brandMuted)
                    Spacer(minLength: 0)
                    Image(systemName: katkiAcik ? "chevron.up" : "chevron.down")
                        .font(.glifOlcekli(normalize(8), relativeTo: .caption2, weight: .bold))
                        .foregroundStyle(Color.brandMuted)
                }
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(AppLocale.t("identity.depth.carried"))
            .accessibilityHint(AppLocale.t("identity.depth.bought"))

            if katkiAcik {
                katkiListesi
            }

            // Hattın mantrası — [K], çevrilmez.
            Text(verbatim: HatDerinligiKademeleri.hatMantrasi(hat.rawValue)
                 ?? HatDerinligiKademeleri.sistemMantrasi)
                .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                .foregroundStyle(hat.accent.opacity(0.55))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Okuma bloğu (0 dokunuş)

    private var okumaBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(6)) {
                Text(AppLocale.t("identity.depth.title"))
                    .font(.monoOlcekli(normalize(8), relativeTo: .caption2, weight: .black))
                    .tracking(2)
                    .foregroundStyle(Color.brandMuted)
                Spacer(minLength: 0)
                // Düğüm sayacı — ton çekirdekten: tamamı kazanılmışsa altın.
                Text(AppLocale.plural("identity.depth.nodes", sonuc.dugum))
                    .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .black))
                    .monospacedDigit()
                    .tracking(1)
                    .foregroundStyle(renk(sonuc.ton))
            }

            Text(AppLocale.t("identity.depth.subtitle"))
                .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .medium))
                .foregroundStyle(Color.textBright.opacity(0.7))
                .fixedSize(horizontal: false, vertical: true)

            if sonuc.sahiplenilen == 0 {
                // BOŞ DURUM — hedef yazılır ("0 düğüm" basılmaz). Eşik metne
                // yazılmaz, `ustaEsik`ten gelir (ikiz sayı yasağı).
                Text(AppLocale.t("identity.depth.empty.first", maliyet))
                    .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(Color.brandMuted)
            } else if sonuc.zincir == 0 {
                Text(AppLocale.t("identity.depth.empty.noChains"))
                    .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                    .foregroundStyle(Color.brandMuted)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                derinlikSatirlari
            }

            // KANAL — iki eksen, ikisi de yazılı. Derinliği gösterip yolunu
            // söylememek tuzaktır.
            Text(AppLocale.t("identity.depth.fuel"))
                .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .medium))
                .foregroundStyle(Color.textBright.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)
            Text(AppLocale.t("identity.depth.ceiling"))
                .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .medium))
                .foregroundStyle(Color.textBright.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)

            // GERİ ALMA — bir düğme değil, yazılı bir yokluk.
            Text(AppLocale.t("identity.depth.reset"))
                .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .medium))
                .foregroundStyle(Color.textBright.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Zincir · tavan · kademe · sonraki — yalnız zincir varken.
    private var derinlikSatirlari: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(3)) {
            Text(AppLocale.t("identity.depth.chains",
                             sonuc.zincir,
                             HatDerinligi.sonrakiDugumZinciri(zincir: sonuc.zincir, maliyet: maliyet)))
                .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                .monospacedDigit()
                .foregroundStyle(renk(sonuc.ton))

            Text(AppLocale.t("identity.depth.ceiling.readout", tavanMetni))
                .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                .monospacedDigit()
                .foregroundStyle(Color.brandMuted)

            if sonuc.tavaninTuttugu > 0 {
                // TAVAN TUTUYOR — gizlenmez, sayısı ve gerekçesi yazılır.
                Text(AppLocale.plural("identity.depth.held", sonuc.tavaninTuttugu))
                    .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(Color.brandMuted)
                Text(AppLocale.t("identity.depth.ceiling.wall"))
                    .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .medium))
                    .foregroundStyle(Color.textBright.opacity(0.6))
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let k = ulasilan {
                // KADEME — unvan derinliği. [K], çevrilmez. Set unvanının
                // YERİNE değil ALTINA.
                Text(verbatim: k.ad)
                    .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .black))
                    .tracking(1.2)
                    .foregroundStyle(renk(sonuc.ton))
                Text(verbatim: k.cumle)
                    .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .medium))
                    .foregroundStyle(Color.textBright.opacity(0.7))
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let s = sonraki {
                // Sonraki kilit ŞARTIYLA BİRLİKTE görünür durur.
                Text(AppLocale.t("identity.depth.next", s.ad, s.dugum))
                    .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(Color.brandMuted)
            }

            if sonuc.kazanilmisZincir < sonuc.zincir {
                // Satın alınan katkı — sayılır, altın giymez; cümlesi nötr.
                Text(AppLocale.t("identity.depth.bought"))
                    .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .medium))
                    .foregroundStyle(Color.brandMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: - Katkı listesi (1 dokunuş)

    /// Boş durum — DÖRT PARÇA (glif · başlık · SEBEP · kapı).
    ///
    /// Ayrı bir sembolde durur çünkü `.isEmpty` dalının içine çizilen boş
    /// durum ÖLÇÜLEMEZ: `bos_durum_altin_standart_guard` adaylarını sembol
    /// adından keşfeder ve adsız yüzeyi hiç görmez. Görülmeyen yer yeşil
    /// sayılmaz.
    private var katkiEmptyState: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(5)) {
            Image(systemName: "circle.dotted")
                .font(.glifOlcekli(normalize(16), relativeTo: .subheadline, weight: .light))
                .foregroundStyle(Color.brandMuted.opacity(0.6))

            Text(AppLocale.t("identity.depth.empty.nothingWorn"))
                .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                .foregroundStyle(Color.brandMuted)

            // SEBEP — "boş" bir olgu; oyuncunun bilmediği MEKANİK bu satırda.
            Text(AppLocale.t("identity.depth.empty.why"))
                .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.55))
                .fixedSize(horizontal: false, vertical: true)

            // KAPI — kuşanma ODA'da yapılır; boş durum çıkmaz olamaz.
            Button {
                // ÜÇ DUYU: kapıya basmak parmakta da duyulur. Kutlama DEĞİL
                // bir GEÇİŞ — ses yok, yalnız temasın onayı.
                HapticManager.fire(.soft)
                gardirobaGit?()
            } label: {
                HStack(spacing: normalizeWidth(5)) {
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.glifOlcekli(normalize(10), relativeTo: .caption2, weight: .semibold))
                    Text(AppLocale.t("identity.depth.empty.cta"))
                        .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .black))
                        .tracking(0.8)
                }
                .foregroundStyle(.colorBackgroundDark)
                .padding(.horizontal, normalizeWidth(12))
                .padding(.vertical, normalizeHeight(6))
                .background(Capsule().fill(renk(HatDerinligi.altinToken)))
            }
            .buttonStyle(LFAPressStyle())
            .opacity(gardirobaGit == nil ? 0 : 1)
            .allowsHitTesting(gardirobaGit != nil)
            .padding(.top, normalizeHeight(2))
        }
    }

    private var katkiListesi: some View {
        let sahip = HatDerinligi.parcalar(kodlar: hat.codes, envanter: envanter)
        return VStack(alignment: .leading, spacing: normalizeHeight(3)) {
            if sahip.isEmpty {
                katkiEmptyState
            } else {
                ForEach(sahip, id: \.itemCode) { parca in
                    HStack(spacing: normalizeWidth(6)) {
                        // KOD, metin değil — çevrilmez (verbatim beyanı).
                        Text(verbatim: parca.itemCode)
                            .font(.monoOlcekli(normalize(8), relativeTo: .caption2, weight: .bold))
                            .foregroundStyle(renk(HatDerinligi.katkiTonu(acquisition: parca.acquisition)))
                            .lineLimit(1)
                        Spacer(minLength: 0)
                        Text("\(max(0, parca.masteryCount))")
                            .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .black))
                            .monospacedDigit()
                            .foregroundStyle(renk(HatDerinligi.katkiTonu(acquisition: parca.acquisition)))
                    }
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - VoiceOver

    /// Okuma bloğu TEK cümle: nerede duruyorsun, ne açıldı, tavan ne, nasıl
    /// kazanılır, geri alma neden yok.
    private var sesliCumle: String {
        var p: [String] = [
            AppLocale.t("identity.depth.title"),
            hat.title,
            AppLocale.plural("identity.depth.nodes", sonuc.dugum),
        ]
        if sonuc.sahiplenilen == 0 {
            p.append(AppLocale.t("identity.depth.empty.first", maliyet))
        } else if sonuc.zincir == 0 {
            p.append(AppLocale.t("identity.depth.empty.noChains"))
        } else {
            p.append(AppLocale.t("identity.depth.chains",
                                 sonuc.zincir,
                                 HatDerinligi.sonrakiDugumZinciri(zincir: sonuc.zincir, maliyet: maliyet)))
            p.append(AppLocale.t("identity.depth.ceiling.readout", tavanMetni))
            if sonuc.tavaninTuttugu > 0 {
                p.append(AppLocale.plural("identity.depth.held", sonuc.tavaninTuttugu))
            }
            if let k = ulasilan { p.append(k.ad) }
            if let s = sonraki { p.append(AppLocale.t("identity.depth.next", s.ad, s.dugum)) }
            if sonuc.kazanilmisZincir < sonuc.zincir { p.append(AppLocale.t("identity.depth.bought")) }
        }
        p.append(AppLocale.t("identity.depth.fuel"))
        p.append(AppLocale.t("identity.depth.ceiling"))
        p.append(AppLocale.t("identity.depth.reset"))
        return p.joined(separator: ". ")
    }
}
