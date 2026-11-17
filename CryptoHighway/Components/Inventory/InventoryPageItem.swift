//
//  InventoryPageItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//
//  Vitrin-1 — mini-sahne satırı: relic kendi tier ışığının zemin havuzunda
//  durur (statik RadialGradient, blur YOK), sol kenarda rarity fitili yanar,
//  üstte RDL monospaced künye (stageTag), isim yanında mono ×adet + taze-dövme
//  ▲ izi (createdAt gerçeği) + kazanılmış mastery mührü (brandGold kanon).
//  Hairline tier ile kalınlaşır (Diablo ağırlığı). Standard sessizdir —
//  ağırlık kazanılır, hediye edilmez.
//

import Kingfisher
import SwiftUI

struct InventoryPageItem: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    var imageName: String
    var quantity: Int
    var title: String
    var description: String
    var tierInfo: TierDisplayInfo?
    var itemCode: String? = nil
    /// Veteran yaldızı (kullanımla kazanılır — brandGold yıldız).
    var gilded: Bool = false
    /// Takılıyken biten Omegatsu chain sayısı (mastery mührü); nil/0 → gizli.
    var masteryCount: Int? = nil
    /// FIRST MARKS izi (▲) — createdAt'ten türetilen DÜRÜST tazelik.
    var isNew: Bool = false
    /// KÖKEN MÜHRÜ — sunucunun kazanım izi (`EARNED_DROP` · `EARNED_RANK` ·
    /// `EARNED_EVENT` · satın alma değerleri · `UNKNOWN`).
    ///
    /// ⚠ VARSAYILAN `nil` VE BU BİR KARARDIR: mühür YALNIZ envanter listesine
    /// düşer. `CreateStoreItem` (Silkroad ilan kurma) aynı satırı kullanıyor
    /// ve orası bir PARA yüzeyidir — oyuncunun sattığı parçayı seçtiği ekran.
    /// Oraya sessizce bir kanıt rozeti düşürmek, ölçülmemiş bir değişikliği
    /// bir para akışına eklemek olurdu. Alan açık geçilir; o yüzeyin kararı
    /// kendi turunda verilir.
    var acquisition: String? = nil

    var body: some View {
        HStack {
            // Mini-sahne: relic kendi zemin ışığında durur (statik radyal,
            // blur YOK — 120Hz scroll bütçesi; Standard'da sessiz).
            ZStack {
                if let tier = tierInfo?.tier, tier != .standard {
                    Ellipse()
                        .fill(
                            RadialGradient(
                                colors: [tier.frameBorderColor.opacity(0.28), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: normalize(24)
                            )
                        )
                        .frame(width: normalize(48), height: normalize(12))
                        .offset(y: normalize(19))
                        .allowsHitTesting(false)
                }
                TierFrameView(tier: tierInfo?.tier ?? .standard, size: .small, motif: TierFrameMotif.forItemCode(itemCode)) {
                    // ItemIcon: bilinen itemCode (GOLD dahil) → yerel pixel-art SVG;
                    // yoksa imageName (imageUrl) fallback; boşsa cube.
                    ItemIcon(itemCode: itemCode, imageUrl: imageName.isEmpty ? nil : imageName, tier: tierInfo?.tier, gilded: gilded)
                }
            }

            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                // RDL monospaced mikro-künye — tier'ı satırda karakter yapar
                // (Standard sessiz; tek kaynak: TierDisplayInfo.stageTag).
                if let info = tierInfo, !info.stageTag.isEmpty {
                    // 🔴 İKİZ KUSUR (indeks:21.199) — solda `TierFrameView` var
                    //    ve bu künye kademeyi ZATEN KELİMEYLE söylüyor
                    //    ("PARAGON +3"). Rengi de taşıması saf tekrardır ve
                    //    satırı kademenin rengine boyar.
                    Text(info.stageTag)
                        .foregroundStyle(Color.rdlSoluk)
                        .rdlYazi(.satir)
                }

                HStack(spacing: normalizeWidth(6)) {
                    Text(title)
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(Color.rdlMetin)
                        .lineLimit(1)
                    Text("\(quantity)x")
                        .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .bold))
                        .foregroundStyle(Color.rdlSoluk)
                    if isNew {
                        // FIRST MARKS — taze dövülmüş relic (createdAt gerçeği).
                        Text("▲")
                            .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .black))
                            .foregroundStyle(Color.brandCyan)
                    }
                    // KÖKEN MÜHRÜ — kıyas aracı. Aynı adın +11'i ile +0'ı
                    // komşu satırlarda durur (`@@unique([userId,itemId,level])`
                    // + tier bölümünün `level` sıralaması); mühür hangisinin
                    // kazanılmış hattan geldiğini SATIRDA söyler.
                    //
                    // 🔴 GÖRÜNÜRLÜK ÇAĞRI YERİNDE SORULUR: `HStack`in spacing'i
                    // gövdesi boş bir sarmalayıcıya da boşluk ayırır —
                    // kazanılmamış her satırın adının yanında sessiz bir delik
                    // kalırdı. Sessiz olan MÜHÜR olmalı, boşluk değil.
                    // Kapı TEK fonksiyondur (`KokenMuhru.gorunur`); burada
                    // ikinci bir "kazanıldı mı" testi KURULMAZ.
                    if KokenMuhru.gorunur(acquisition) {
                        KokenMuhru(acquisition: acquisition)
                    }
                    if let m = masteryCount, m > 0 {
                        // Mastery mührü — kullanımla KAZANILIR (brandGold kanon).
                        HStack(spacing: 2) {
                            Image(systemName: "seal.fill")
                                .font(.system(size: normalize(7), weight: .black))
                            Text("\(m)")
                                .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                        }
                        .foregroundStyle(Color.rdlAltinMetin.opacity(0.85))
                    }
                }

                // X311 · G16 (`tur2/48`): açıklama kesilmez — Klavye'nin kaldıraç
                // kademeleri «Parago…» ile kesiliyordu; satırın başka okunduğu yer yok.
                Text(description)
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(Color.rdlMetin.opacity(0.6))
                    .fixedSize(horizontal: false, vertical: true)

                // K5 (Adım 5) — KÖKEN SATIRI: "+N"in anlamı değil KAYNAĞI
                // söylenir (restatement öğretmez; eksik bilgi sayının nereden
                // geldiğiydi). Yalnız isNew'de görünür — per-item İLK İZ:
                // relic'le ilk karşılaşmada isimlendirir, sonra emekliye
                // ayrılır; 120Hz LazyVStack'te hiçbir satır kalıcı büyümez.
                // Kalıcı ev ItemStageView'ın tier banner'ıdır (vitrin).
                //
                // 🔒 GATING MÜHÜRLENDİ (2026-08-17). Envanter bunu açık bir
                // Reader kapısı olarak taşıyordu: *"gating'i The Reader'ın
                // ZEVK kararı; koşulsuz kalıcılık isterse isNew guard'ı
                // düşürülür — perf değil zevk"*. Hüküm (skill · kadraj yetkisi;
                // Reader'ın vetosu saklı): **`isNew` GUARD'I KALIR** — ve
                // gerekçe zevk DEĞİL, planın kendi ÜÇ-KATMAN modeli:
                //   L1 İLK İZ (ömürde bir) · L2 KALICI ETİKET · L3 CODEX.
                // Bu satır tanımı gereği L1'dir — yukarıdaki yorum bunu zaten
                // söylüyor ("per-item İLK İZ ... sonra emekliye ayrılır") — ve
                // L2'nin evi ItemStageView tier banner'ıdır. Guard düşerse bir
                // L1 kapsülü L2'nin yerine oturur ve kalıcı etiketi İKİ KEZ
                // söyler: modelin açık ihlali. Karar "hangisi hoşuma gidiyor"
                // ile değil "hangi katman" sorusuyla çözülür — o yüzden bu bir
                // zevk kapısı değildi ve Reader'a gitmesi gerekmiyordu.
                if isNew, let info = tierInfo {
                    // Onay 287 G15 (8b)(8c): künye durum sözüdür, [K] değil (KARAR 132) →
                    // iki dal da tablodan: «REFORGE EDİLMEMİŞ · TABAN» (`item.unforged` +
                    // `item.level.base`, öteki kartlarla aynı söz) · «REFORGE EDİLDİ %dx»
                    // (`item.reforged.count`; sayı + küçük x sonda, KARAR 62 c).
                    RDLCarpanliMetin(
                        (info.displayLevel ?? 0) > 0
                            ? String(format: AppLocale.t("item.reforged.count"), info.displayLevel ?? 0)   // KARAR 62 c
                            : AppLocale.t("item.unforged") + " · " + AppLocale.t("item.level.base")
                    )
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlSolukIkincil)
                }
            }
            .padding(.leading, normalizeWidth(16))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, normalizeWidth(12))
        .padding(.vertical, normalizeHeight(8))
        // Mini-sahne zemini: RDL kart reçetesi (radius 12 + tier hairline —
        // kalınlık tier ile artar) + soldan süzülen tier ışığı + rarity kenar
        // fitili (hepsi statik; Standard'da nötr — eski görünüm birebir).
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(Color.rdlGirdi)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .fill(
                            LinearGradient(
                                colors: [stageTint.opacity(0.12), .clear],
                                startPoint: .leading,
                                endPoint: .center
                            )
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .stroke(tierInfo?.tier.frameBorderColor ?? Color.rdlMetin.opacity(0.08), lineWidth: hairlineWidth)
                )
                .overlay(alignment: .leading) {
                    if let tier = tierInfo?.tier, tier != .standard {
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [tier.frameBorderColor.opacity(0.9), tier.frameBorderColor.opacity(0.1)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: normalize(3))
                            .padding(.vertical, normalizeHeight(8))
                            .offset(x: normalize(1.5))
                    }
                }
        )
        .padding(.horizontal, normalizeWidth(16))
    }

    /// Kart zemin ışığının rengi — Standard'da .clear (görünmez), diğer
    /// tier'larda çerçeve imza rengi. Tek kaynak: ItemTier.frameBorderColor.
    private var stageTint: Color {
        guard let tier = tierInfo?.tier, tier != .standard else { return .clear }
        return tier.frameBorderColor
    }

    /// Diablo ağırlığı — hairline tier ile kalınlaşır (ucuz fiziksel hiyerarşi;
    /// layout kaymaz, satır boyu sabit kalır).
    private var hairlineWidth: CGFloat {
        switch tierInfo?.tier {
        case .ancient:       return 1
        case .primalAncient: return 1.5
        default:             return 0.5
        }
    }
}
