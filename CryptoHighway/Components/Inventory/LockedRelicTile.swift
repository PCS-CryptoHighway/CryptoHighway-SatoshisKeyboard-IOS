//
//  LockedRelicTile.swift
//  CryptoHighway
//
//  İ3 — kilitli item vitrini (2026-08-24, plan §piksel/talepler TALEP-31/44/74
//  ailesi; "sahip olunmayan yalnız silüettir — dürüst eksiklik, sahte kıtlık
//  değil" [`Inventory.swift` CODEX yorumu, Dalga 4 P6]).
//
//  YENİ GÖRSEL İCAT EDİLMEDİ. Bu, `Inventory.codexRow`daki "UNFORGED"
//  kilit-kartının BİREBİR aynı çizimi — yalnız 3 doktrin setine değil, TÜM
//  kataloğa uygulanabilir hâle getirildi (parametrik, kendi dosyasında).
//  `codexRow`a bilerek DOKUNULMADI: kanıtlanmış kod aynen kalır, regresyon
//  riski sıfır.
//
//  🔴 TIER İDDİASI YOK VE OLAMAZ — kod-kanıtlı sınır (2026-08-24 ölçümü):
//  `lfa.drop.ts resolveTieredDrop` önce TIER'i roll eder, SONRA o tier
//  seviyesinde "ALL game items"tan (consumable hariç) RASTGELE bir item
//  seçer. Yani her item HERHANGİ bir tier'de gelebilir — "bu item Ancient'ten
//  düşer" cümlesi bu yüzden HER ZAMAN yanlış olurdu. Kart yalnız KANAL
//  söyler (LFA drop / Terminal pazarı), TIER söylemez.
//

import SwiftUI

struct LockedRelicTile: View {
    let itemCode: String
    let imageUrl: String?
    /// Kilit kartının halka rengi — doktrin setinde `set.accent`, genel
    /// katalogda nötr `brandCyan` (RONIN paletiyle aynı damar: F0-A/F2.1'in
    /// kostümsüz-hâl kararı — kimliksiz item "eksik" değil NÖTR görünür).
    var accent: Color = .brandCyan
    let onWinInLFA: () -> Void
    let onFindMarket: () -> Void
    /// ÜÇÜNCÜ SEÇENEK — AV DEFTERİ (2026-09-12). Verilmezse menüde GÖRÜNMEZ:
    /// bir kapı ancak arkasında bir şey varken çizilir.
    var onMarkIt: (() -> Void)? = nil

    var body: some View {
        Menu {
            Button {
                hapticFeedback()
                SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                onWinInLFA()
            } label: {
                Label(AppLocale.t("inventory.unforged.winLfa"), systemImage: "scope")
            }
            Button {
                hapticFeedback()
                SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                onFindMarket()
            } label: {
                Label(AppLocale.t("inventory.unforged.findMarket"), systemImage: "cart")
            }
            // ⛏ AV DEFTERİ — MENÜNÜN ÜÇÜNCÜ SEÇENEĞİ (2026-09-12 · 21.19).
            //
            // ⚠ YENİ JEST YOK: menü ZATEN vardı ve gizli jest bütçesi 1 ve
            //   DOLU. Üçüncü satır aynı menüye girer, yeni bir dokunuş
            //   grameri doğurmaz.
            // ⚠ HİS AYNI KOŞULDAN: kardeş iki satırın deseni aynen.
            if let onMarkIt {
                Button {
                    hapticFeedback()
                    SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                    onMarkIt()
                } label: {
                    Label(HuntMetin.t("hunt.action.mark"), systemImage: "scope")
                }
            }
        } label: {
            VStack(spacing: 2) {
                ItemIcon(itemCode: itemCode, imageUrl: imageUrl, size: normalize(40))
                    .opacity(0.12)
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .stroke(
                                accent.opacity(0.25),
                                style: StrokeStyle(lineWidth: 1, dash: [3, 3])
                            )
                    )
                // 🔴 OKUNMAYAN ETİKET HİÇBİR DURUMU ADLANDIRMAZ (21.253)
                //    Ölçüm: 6pt · beyaz α=0.25 → kontrast 2.18 (WCAG 4.5 ister)
                //    ve gömülü İngilizce. 6 punto alfabede AYKIRI (2092 içinde 4).
                //    Kilitlilik sinyalini ÜSTTEKİ İKON taşıyor (opacity 0.12 +
                //    kesikli çerçeve); etiketin işi durumu ADLANDIRMAK.
                //    ⇒ nesne hayalet KALIR, adı OKUNUR. α=0.5 → 5.30.
                Text(AppLocale.t("item.unforged"))
                    .font(.system(size: normalize(7), weight: .bold, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.5))
                    .tracking(0.5)
            }
        }
        .buttonStyle(LFAPressStyle())
    }
}
