//
//  AnteroomShortlist.swift
//  CryptoHighway
//
//  THE ANTEROOM ② — THE SHORTLIST süzgeci (2026-09-10).
//
//  Oyuncu PLAY'e basmadan önce adaylarını SÜZER. Bu dosya LFA seçicisine
//  (`LFAItemEquipSection.itemPickerSheet`) çipler ekler: aday ETKİ TÜRÜNE
//  göre süzülür ve yalnız AYNI BİRİM içinde değere göre sıralanır.
//
//  ═══ ÜÇ ÖLÇÜM, ÜÇ KARAR ══════════════════════════════════════════════════
//  1. "BUGÜNÜN KOŞULUNA UYAR" rozeti ÜRETİLMEDİ. Günün operasyonu yalnız
//     `targetScore` (kaç zincir) + `bonusMultiplier` (kese) taşır; modifier
//     id'nin oyun içindeki tek kullanımı bir SF Symbol eşlemesi
//     (`DailyChallengeView.iconForModifier`). Bir eşyanın "koşula uyduğunu"
//     türetecek mekanik EKSEN YOK — böyle bir rozet uydurma sinyal olurdu
//     (zorluk sahte olamaz). Nöbet: anteroom_icerik_guard.py Y11.
//  2. "ETKİYE GÖRE SIRALAMA" türler ARASI yapılmaz: APS tavanı (adet),
//     Omegatsu çarpanı (×) ve Fire yığın tavanı (adet) üç ayrı birimdir;
//     ×6 ile 8'i tek sıraya dizmek sayıyla yalan söylemektir. Sıralama
//     yalnız SEÇİLİ tür içinde, `computeStat(level:)` ile — DONUK formül,
//     burada yalnız OKUNUR.
//  3. Türler İCAT EDİLMEZ: `ItemBlueprint.motoraBagli` motorun gerçek
//     okuyucularından türer (`kazanc_beyani_guard` çiviler); ikinci liste
//     yok. Motora bağlı olmayan taslak (ULTIMATE / ATACK) çip olmaz ve
//     süzülünce görünmez; süzgeç yokken bugünkü sırayla durur. "Etkisiz"
//     etiketi BASILMAZ — "olmayan güç yazılmaz" kararının aynası: olmayan
//     güçsüzlük de yazılmaz (sunucu tarafı ölçülmedi).
//
//  ⚠ HAREKET SIFIR: süzgeç değişimi animasyonsuz (HIG: sık etkileşime
//    hareket EKLEME). Ölçülmemiş maliyet eklenmedi; Reduce Motion hâli
//    aynı; durdurulacak yaşam döngüsü yok. Doğrudan `withAnimation(` YOK.
//  ⚠ DİL: çip etiketleri CANLI anahtarlardır (`stat.APS_MASTER` ·
//    `stat.OMEGATSU_MASTER` · `stat.FIRE_MASTER`; EN+TR ikisi de
//    Localizable.strings'te) — bekleyen dize YOK, ham anahtar basılmaz.
//  ⚠ PUNTO: semantik `.caption2` — `dinamik_tip_guard` mandalına (2484)
//    yeni sabit punto sitesi EKLENMEDİ; iOS "Daha Büyük Metin" burada çalışır.
//  ⚠ LFA DONUK: combo/drop/tier/sıralama/quantum/pasif hesabına dokunmaz;
//    tap zone'a sıfır temas — seçici PLAY'den ÖNCEKİ ekrandır.
//

import SwiftUI

/// Kısa listenin SAF süzgeci — girdi liste, çıktı liste; ne ağ ne durum.
enum AnteroomShortlist {

    /// Okunabilir etki türleri — motorun gerçek okuyucularından TÜRETİLİR.
    static var readableKinds: [ItemBlueprint] {
        ItemBlueprint.allCases.filter { $0.motoraBagli }
    }

    /// Listede EN AZ BİR adayı olan türler — yalnız bunlar çip olur, böylece
    /// bir süzgeç asla boş liste ÜRETEMEZ ("eşyan yok" boş durumu yalan olurdu).
    static func kindsPresent(in items: [UserGameItem]) -> [ItemBlueprint] {
        readableKinds.filter { kind in
            items.contains { ItemBlueprint.from(itemCode: $0.itemCode) == kind }
        }
    }

    /// Süz, sonra AYNI BİRİM içinde değere göre (büyükten küçüğe) sırala.
    /// `kind == nil` ⇒ liste OLDUĞU GİBİ döner (bugünkü davranış korunur).
    static func apply(_ items: [UserGameItem], kind: ItemBlueprint?) -> [UserGameItem] {
        guard let kind else { return items }
        return items
            .filter { ItemBlueprint.from(itemCode: $0.itemCode) == kind }
            .sorted { kind.computeStat(level: $0.level ?? 0) > kind.computeStat(level: $1.level ?? 0) }
    }
}

/// Etki türü çipleri. Dokun: süz · yeniden dokun: kaldır.
struct AnteroomShortlistFilterRow: View {
    let items: [UserGameItem]
    @Binding var secilen: ItemBlueprint?

    var body: some View {
        let kinds = AnteroomShortlist.kindsPresent(in: items)
        // Tek türlü listede süzgeç anlamsızdır — çizilmez (gereksiz kontrol yok).
        if kinds.count >= 2 {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: normalizeWidth(8)) {
                    ForEach(kinds, id: \.self) { kind in
                        chip(kind, secili: secilen == kind)
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
            }
            .padding(.bottom, normalizeHeight(10))
            .onChange(of: items.map(\.id)) { _, _ in
                // Seçili tür listeden düştüyse (eşya kuşanıldı) süzgeç kendiliğinden kalkar.
                if let s = secilen, !AnteroomShortlist.kindsPresent(in: items).contains(s) {
                    secilen = nil
                }
            }
        }
    }

    private func chip(_ kind: ItemBlueprint, secili: Bool) -> some View {
        Button {
            // Bu dosyanın komşusu (slot kartı) ile aynı his — sessiz dokunuş yok.
            SFXManager.shared.haptic(.selectionChange)
            secilen = secili ? nil : kind
        } label: {
            // ZATEN ÇEVRİLİ: `statLabel` kaynağında `AppLocale.t("stat." + rawValue)`.
            Text(verbatim: kind.statLabel)
                .textCase(.uppercase)
                .font(.system(.caption2, design: .monospaced, weight: .bold))
                .tracking(1)
                .lineLimit(1)
                .foregroundStyle(secili ? Color.brandCyan : .colorTextDark.opacity(0.55))
                .padding(.horizontal, normalizeWidth(12))
                .frame(minWidth: 44, minHeight: 44)   // hedef alanı ≥ 44pt
                .background(
                    Capsule()
                        .fill(secili ? Color.brandCyan.opacity(0.12) : .colorBlack.opacity(0.2))
                        .overlay(
                            Capsule()
                                .strokeBorder(secili ? Color.brandCyan.opacity(0.5) : Color.white.opacity(0.1), lineWidth: 1)
                        )
                )
                .contentShape(Capsule())
        }
        .buttonStyle(LFAPressStyle())
        .accessibilityLabel(kind.statLabel)
        .accessibilityAddTraits(secili ? [.isButton, .isSelected] : [.isButton])
    }
}
