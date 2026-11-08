//
//  ProActionPanel.swift
//  CryptoHighway
//
//  Pro sayfası tek-pill aksiyon paneli — Terminal BUY butonu (NewActionButton)
//  ile aynı geometrik ebat (14pt vertical padding, 12pt corner radius), tek
//  fark: 3 zone'a bölünmüş tap area (LFAButton multi-zone pattern).
//
//  Sol  — A      (Attack / Short)
//  Orta — Action (Realize)
//  Sağ  — R      (Reinforce / Long)
//
// ═══════════════════════════════════════════════════════════════════════════
// 🔴 ŞERİT BİR GÖKKUŞAĞIYDI VE ORTA ZONE'UN RENGİ KENDİSİNİN DEĞİLDİ
//    (2026-09-15 · `kare_uyumu_guard` `pro` karesini bayrakladı)
// ═══════════════════════════════════════════════════════════════════════════
//
// Reader, Pro sayfası için: *"renkler uymuyor, geometri uymuyor, butonlar
// görsel deneyim hâlâ bozuk."* Kare ölçümü bu şeridi ADRES olarak verdi:
// y 586–627 · x 17–100 · 404 piksel — ekranın en doygun nesnesi, ve nöbet
// onu `statusAlarm` (HATA rengi) diye okudu.
//
// ⚠ ÖLÇÜM ŞÜPHEMİ İKİYE BÖLDÜ — ikisi de gerçek çıktı:
//
//   ① `statusAlarm` bir SIZINTI DEĞİLDİ. Gradyan YEREL TAKMA ADLARLA
//      kuruluyordu (`[attackRed, actionCyan, reinforceGreen]`); nöbetin çift
//      çözücüsü takma adı göremez, ara renkler en yakın BAŞKA token'a
//      yazılır. Kod, çizdiği rengin adını çizdiği yerde söylemiyordu.
//      ⇒ Takma adlar kaldırıldı; token'lar çizim yerinde, adlarıyla duruyor.
//
//   ② ASIL KUSUR RENK DEĞİL ANLAMDI. Hex'ler ölçüldü:
//            brandCyan  #2DD4A8   hue 162°
//            brandGreen #10B981   hue 160°
//      **İki derece.** Yani "kırmızı → cyan → yeşil" diye YAZILAN şerit
//      gözde "kırmızı → yeşil → yeşil"di: ORTA ZONE (REALIZE — pozisyonu
//      KAPATMA) sağdaki LONG'un rengini giyiyordu. Bir ticaret kumandasında
//      bu bir cila kusuru değil bir YÖN YANLIŞIDIR: nötr eylem "al" gibi
//      görünüyor, ve iki zone'un sınırı gözle bulunamıyordu.
//
// ⇒ OYUNUN KENDİ CEVABI ZATEN VARDI, ÖLÇÜLDÜ VE ALINDI — icat yok:
//   `TerminalActionPanel` yönü **TEK SEFERDE BİR** gösterir
//   (`vm.isBuyMode ? .brandGreen : .brandRed`). Yön rengi ŞERİDİN değil
//   EYLEMİN malıdır. Burada da öyle oldu:
//     · zemin = `kartZemini` + dövülmüş bizote (`cardStyle` kanonik kabuk)
//     · yön   = yalnız İKİ UÇTA yıkama; orta üçte bir NÖTR
//     · sınır = `accentBorder()` saç teli — zone'ları RENK değil GEOMETRİ
//               ayırır (Reader: *"geometrik inşa edilmiş anatomik nizam"*)
//     · yazı  = alt satır kendi yönünün token'ını taşır (Terminal grameri)
//
// ⚠ 2026-05-04 KARARI DURUYOR: *"3 solid block yan yana keskin renk kesişimi
//   yaratıyordu"* — bu yüzden uçlar hâlâ YUMUŞAK iner, bloklara dönülmedi.
//
// ⚠ GEOMETRİ SÖZLEŞMESİNE DOKUNULMADI: HStack spacing 0 · zone genişlikleri
//   `maxWidth: .infinity` · dikey padding 8 · yarıçap 12 · 44pt · punto ·
//   `LFAPressStyle` · `hapticFeedback()` · coachmark çapaları · a11y
//   etiketleri — hepsi aynı. Yeni state/gesture/animasyon YOK. Saç telleri
//   ARKA PLANDA çizilir, HStack'e üye GİRMEZ: tap bölgeleri değişmez.
//

import SwiftUI

struct ProActionPanel: View {
    /// SK: fiyat akışı canlı mı — değilse Long/Short SÖNÜK (sahte fiyatla
    /// pozisyon açılmaz; sunucu zaten reddeder, tuş bunu önceden söyler).
    var canliAkis: Bool = true
    /// SK: KEY piyasası (h.42) — Long/Short ÇİZİLMEZ (gizli değil, yok);
    /// ACTION (Realize All) kalır, açık pozisyonlar coin'e bağlı değildir.
    var keyPiyasasi: Bool = false
    var onAttack: () -> Void
    var onAction: () -> Void
    var onReinforce: () -> Void

    /// SK kabuğunda tuşlar `SKAksiyonTusu` (M1-D birleşik tuş; plan §0.3
    /// KARAR: REINFORCE / Long · ATTACK / Short · ACTION / Realize All —
    /// M0 `pro` kartı: ↑ LONG · ↓ SHORT satırı, altında REALIZE). Classic
    /// bugünkü üç bölgeli paneli aynen çizer (piksel 0).
    @Environment(\.skKabukIcinde) private var skKabukIcinde

    var body: some View {
        if skKabukIcinde {
            skGovde
        } else {
            classicGovde
        }
    }

    // ── SK ───────────────────────────────────────────────────────────────

    private var skGovde: some View {
        VStack(spacing: normalize(8)) {
            if !keyPiyasasi {
                HStack(spacing: normalize(8)) {
                    SKAksiyonTusu(
                        etiket: AppLocale.t("sk.pro.tus.reinforce", value: "REINFORCE"),
                        ikon: .yanda("arrow.up"),
                        altYazi: AppLocale.t("sk.pro.tus.long", value: "Long"),
                        renk: .rdlKazanc,
                        boy: .esnek(asgariYukseklik: 56),
                        acik: canliAkis,
                        basildi: onReinforce
                    )
                    .coachmarkAnchor("pro.reinforce")
                    .accessibilityLabel(Text(LocalizedStringKey("pro.zone.long.a11y")))

                    SKAksiyonTusu(
                        etiket: AppLocale.t("sk.pro.tus.attack", value: "ATTACK"),
                        ikon: .yanda("arrow.down"),
                        altYazi: AppLocale.t("sk.pro.tus.short", value: "Short"),
                        renk: .rdlZarar,
                        boy: .esnek(asgariYukseklik: 56),
                        acik: canliAkis,
                        basildi: onAttack
                    )
                    .coachmarkAnchor("pro.attack")
                    .accessibilityLabel(Text(LocalizedStringKey("pro.zone.short.a11y")))
                }
            }
            SKAksiyonTusu(
                etiket: AppLocale.t("sk.pro.tus.action", value: "ACTION"),
                altYazi: AppLocale.t("sk.pro.tus.realizeAll", value: "Realize All"),
                renk: .rdlVurgu,
                boy: .esnek(asgariYukseklik: 44),
                basildi: onAction
            )
            .coachmarkAnchor("pro.action")
            .accessibilityLabel(Text(LocalizedStringKey("pro.zone.realize.a11y")))
        }
    }

    // ── Classic (bugünkü panel, dokunulmadı) ─────────────────────────────

    private var classicGovde: some View {
        HStack(spacing: 0) {
            zoneButton(label: "A", sub: "pro.zone.short", a11y: "pro.zone.short.a11y",
                       yon: .brandRed, action: onAttack)
                .coachmarkAnchor("pro.attack")
            zoneButton(label: AppLocale.t("pro.zone.action"), sub: "pro.zone.realize", a11y: "pro.zone.realize.a11y",
                       yon: nil, action: onAction)
                .coachmarkAnchor("pro.action")
            zoneButton(label: "R", sub: "pro.zone.long", a11y: "pro.zone.long.a11y",
                       yon: .brandGreen, action: onReinforce)
                .coachmarkAnchor("pro.reinforce")
        }
        .background(yonYikamasi)
        // `cardStyle()` varsayılan yarıçapı zaten 12 — açıkça yazmak kap
        // dilinin alfabesine ÖLÇEKLENMEMİŞ bir harf daha eklerdi
        // (`kap_dili_guard` K3 bunu aynı turda yakaladı). Varsayılan
        // kullanılınca yarıçap TEK yerde yaşar: kanonda.
        .cardStyle()
    }

    /// İKİ UÇ YÖNÜ SÖYLER, ORTA SUSAR. Orta üçte bir tamamen `.clear` —
    /// yani REALIZE zemininde hiçbir yön rengi YOK. Uçlar `.clear`e
    /// yumuşayarak iner (2026-05-04: keskin kesişim yasak).
    private var yonYikamasi: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(
                LinearGradient(
                    stops: [
                        .init(color: Color.brandRed.opacity(0.26), location: 0.00),
                        .init(color: Color.brandRed.opacity(0.09), location: 0.19),
                        .init(color: .clear, location: 0.33),
                        .init(color: .clear, location: 0.67),
                        .init(color: Color.brandGreen.opacity(0.09), location: 0.81),
                        .init(color: Color.brandGreen.opacity(0.26), location: 1.00),
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .overlay(zoneSaclari)
    }

    /// Zone sınırı artık bir RENK SIÇRAMASI değil bir ÇİZGİ. Oyunun kendi
    /// saç teli malzemesi (`accentBorder()` = 0.18) — `hairlineDivider` ile
    /// aynı dil, yalnız yönü dikey.
    private var zoneSaclari: some View {
        HStack(spacing: 0) {
            Spacer(minLength: 0)
            sacTeli
            Spacer(minLength: 0)
            sacTeli
            Spacer(minLength: 0)
        }
        .padding(.vertical, normalizeHeight(8))
    }

    private var sacTeli: some View {
        Rectangle()
            .fill(Color.colorTextDark.accentBorder())
            .frame(width: 0.5)
    }

    /// K3 (Adım 3) — KALICI MİKRO-ETİKET: "A" artık yalnız bir harf değil,
    /// "A / SHORT" — her oyuncuya, her ziyarette. Tek anlatım tek-seferlik
    /// coachmark'tı; tur atlanırsa harfler ömür boyu isimsiz kalıyordu.
    /// GEOMETRİ SÖZLEŞMESİ KORUNUR (dosya başlığı: Terminal NewActionButton
    /// paritesi): eski 16pt + 2×14pt padding = 44pt; yeni 14pt + 1 + 9pt alt
    /// satır + 2×10pt = 44pt. Tamamen statik — yeni state/gesture/animasyon
    /// YOK; hit bölgeleri ve coachmark anchor'ları aynen.
    ///
    /// `yon`: bu zone bir YÖN mü taşıyor? SHORT → `brandRed`, LONG →
    /// `brandGreen`, REALIZE → `nil` (nötr). Yön rengi yalnız ALT SATIRDA
    /// yaşar — dolguda değil; Terminal'in grameri bu.
    @ViewBuilder
    private func zoneButton(
        label: String,
        sub: String,
        a11y: String,
        yon: Color?,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: {
            hapticFeedback()
            action()
        }) {
            VStack(spacing: normalizeHeight(0)) {
                Text(label)
                    // X60 · ölçekli punto (alt satır `rdlYazi` ölçekli; ham 14 SE'de orantısızdı).
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                Text(LocalizedStringKey(sub))
                    .rdlYazi(.satir)
                    .foregroundStyle(yon ?? Color.rdlSoluk)
            }
            .padding(.vertical, normalizeHeight(8))
            // X60-C (548 çapraz #1): şeridin boyu yazı + ölçekli dolgudan geliyordu → SE 34 pt,
            // 18 Pro 40 pt. Taban artık ortak şerit boyu (48, ölçeksiz) — alttaki sekme şeridiyle eşit.
            .frame(maxWidth: .infinity, minHeight: RDLOlcu.seritBoyu)
            .contentShape(Rectangle())
        }
        .buttonStyle(LFAPressStyle())
        .accessibilityLabel(Text(LocalizedStringKey(a11y)))
    }
}
