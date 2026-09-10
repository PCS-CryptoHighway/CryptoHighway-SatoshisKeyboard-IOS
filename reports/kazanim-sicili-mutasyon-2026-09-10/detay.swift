//
//  SicilDetaySheet.swift
//  CryptoHighway
//
//  BİR SATIRIN SİCİLİ — "bunu ne zaman, hangi kanaldan kazandım".
//
//  ═══ TÖREN BİR ANDIR; SİCİL O ANIN KANITIDIR ═════════════════════════════
//  Düşüş anı zaten kendi töreninde yaşandı (ItemDropPopup / Omegatsu sonuç
//  kartı). Bu perde o töreni TEKRARLAMAZ: burada kutlama yok, ses yok,
//  patlama yok. Burada bir KAYIT vardır. Kazanım bir andan bir mülke ancak
//  YAZILDIĞINDA döner — bu ekran o yazının kendisidir.
//
//  ═══ ⚠ CÜMLEYİ SUNUCU KURAR ══════════════════════════════════════════════
//  `kaynakEtiketi` sunucunun `sourceLabel` alanıdır ve OLDUĞU GİBİ basılır.
//  İstemci burada etiket ÜRETMEZ, birleştirmez, güzelleştirmez. Etiket
//  yoksa yerine bir cümle UYDURULMAZ — eksikliğin kendisi yazılır.
//
//  ═══ HAREKET ─ SIFIR ═════════════════════════════════════════════════════
//  Bu perdenin İÇİNDE animasyon YOKTUR. Tek hareket sistemin kendi sheet
//  sunumudur. Sebep: perde zaten bir varış; içine ikinci bir varış koymak
//  aynı jesti iki kez çalmaktır (RDL yasası 2) ve ölçülmemiş bir maliyettir.
//
import SwiftUI

struct SicilDetaySheet: View {
    let satir: SicilSatiri
    let kapat: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(16)) {
            baslik

            alan(
                etiket: SicilMetin.t("sicil.detail.proof"),
                deger: SicilMetin.t(satir.hat.adKey),
                kanit: true
            )

            if let kaynak = satir.kaynakEtiketi {
                alan(
                    etiket: SicilMetin.t("sicil.detail.channel"),
                    deger: kaynak,
                    kanit: true
                )
            } else {
                alan(
                    etiket: SicilMetin.t("sicil.detail.channel"),
                    deger: SicilMetin.t("sicil.detail.noLabel"),
                    kanit: false
                )
            }

            if let yazildi = satir.yazildi {
                alan(
                    etiket: SicilMetin.t("sicil.detail.written"),
                    deger: yazildi,
                    kanit: false
                )
            }

            if satir.yaldizli {
                yaldizBlogu
            }

            Text(SicilMetin.t("sicil.mantra"))
                .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                .tracking(1.4)
                .foregroundStyle(.colorTextMutedDark2)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                hapticFeedback()
                kapat()
            } label: {
                Text(SicilMetin.t("sicil.detail.close"))
                    .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                    .tracking(1.2)
                    .foregroundStyle(Color.brand)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(ScaleButtonStyle())
            .accessibilityAddTraits(.isButton)
            .accessibilityLabel(SicilMetin.t("sicil.detail.close"))
        }
        .padding(normalizeWidth(20))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.colorSurfaceDark2.ignoresSafeArea())
    }

    // MARK: - Parçalar

    private var baslik: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            // i18n:[K] 2026-09-10 — SUNUCUNUN CÜMLESİ — modelin kendi notu: "İstemci burada metin ÜRETMEZ". Çok dilli sicil sunucu tarafı bir kalemdir.
            Text(satir.ad)
                .font(.dmSans(normalize(20), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .fixedSize(horizontal: false, vertical: true)

            Text(SicilMetin.t("sicil.detail.subtitle"))
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
        }
    }

    /// Tek alan. `kanit == true` ise değer KAZANIM dilinde (altın);
    /// değilse nötr. İki dil aynı satırda buluşmaz.
    private func alan(etiket: String, deger: String, kanit: Bool) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(3)) {
            Text(etiket)
                .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                .tracking(1.6)
                .foregroundStyle(.colorTextMutedDark2)

            Text(deger)
                .font(.inter(normalize(14), weight: .semibold))
                .foregroundStyle(kanit ? Color.brandGold : Color.brandMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var yaldizBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(6)) {
                Text(SicilMetin.t("sicil.gild.title"))
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .tracking(1.4)
                    .foregroundStyle(Color.brandGold)

                Text(SicilMetin.tf("sicil.gild.count", satir.zincirSayaci))
                    .font(.system(size: normalize(10), weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.brandGold.opacity(0.8))
            }

            Text(SicilMetin.t("sicil.gild.rule"))
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.62))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(normalizeWidth(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalize(8))
                .stroke(Color.brandGold.opacity(0.4), lineWidth: 1)
        )
    }
}
