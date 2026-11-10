//
//  PassiveHarvestSheet.swift
//  CryptoHighway
//
//  ⚠️ MÜHÜRLÜ — ÇAĞRISIZ YÜZEY (2026-08-17, V26)
//
//  Bu sheet'i sunan TEK yol `LFAPlayView`deki `.sheet(isPresented:
//  $showHarvestSheet)` idi ve o bayrak **hiçbir yerde `true` yapılmıyordu**
//  (repo taraması: iki isabet, ikisi de tanım + sunum). Yani sheet'in
//  açılması YAPISAL OLARAK İMKÂNSIZDI — ölü olduğu iddia değil, ölçüm.
//
//  Pasif hasadın GERÇEK EVİ `LFALaserView`dir: kendi `harvestCard`ı, kendi
//  `TycoonViewModel`i ve `claimPassiveHarvest()` çağrısı var; o ekran ÜÇ
//  yerden erişilebilir (`LFAPairSelectCard` .laser · `SideMenuView` ·
//  `LFATutorialView`). Yani bu dosya eksik bir yüzey değil, AŞILMIŞ bir kopya.
//
//  🚫 NEDEN SİLİNMEDİ ([[feedback-transform-dont-delete]]): korunan şey render
//  yolu değil **BİLGİ** — `lfa.laser.harvestTitle`/`harvestBody` anahtarlarını
//  ve hasat sonucunun sunum dilini bu dosya taşıyor. Silinseydi iki anahtar
//  yetim kalır (C3) ve gelecekte hasat bir sheet olarak geri gelmek isterse
//  bu kadraj sıfırdan yeniden keşfedilirdi. `NewCustomTabBar` emsali aynıdır.
//
//  🔓 GERİ AÇILIRSA: yeni bir bayrak yetmez — `LFALaserView.harvestCard` ile
//  ÇİFT YÜZEY olurdu. O gün karar önce verilir: ya kart ya sheet.
//

import SwiftUI

struct PassiveHarvestSheet: View {
    @ObservedObject var tycoonVM: TycoonViewModel
    @Environment(\.dismiss) private var dismiss

    private var tavanCumlesi: String {
        if case .okundu(let o) = tycoonVM.onizleme {
            return AppLocale.plural("lfa.laser.status.capped", Int(o.maxHours.rounded(.down)))
        }
        if let tavan = tycoonVM.harvestResult?.maxHours {
            return AppLocale.plural("lfa.laser.status.capped", Int(tavan.rounded(.down)))
        }
        return AppLocale.t("lfa.laser.harvestBody")
    }

    var body: some View {
        VStack(spacing: normalizeHeight(20)) {
            // Header
            Image(systemName: "leaf.fill")
                .font(.system(size: normalize(40)))
                .foregroundStyle(Color.brandCyan)
                .padding(.top, normalizeHeight(8))

            Text(AppLocale.t("lfa.laser.harvestTitle"))
                .font(.inter(normalize(20), weight: .bold))
                .foregroundStyle(Color.rdlMetin)

            // Blok 348 eki (onay 52 D-4): tavan DTO `maxHours`tan; yoksa sayısız cümle.
            Text(tavanCumlesi)
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(32))

            // Result display
            if let result = tycoonVM.harvestResult {
                if result.claimed {
                    VStack(spacing: normalizeHeight(12)) {
                        HStack {
                            Text(AppLocale.t("harvest.passive.offlineHours"))
                                .font(.inter(normalize(14), weight: .medium))
                                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                            Spacer()
                            Text(verbatim: SureBirimi.saat(result.formattedHours))
                                .font(.inter(normalize(14), weight: .bold))
                                .foregroundStyle(Color.rdlMetin)
                        }

                        Divider().background(Color.rdlMetin.opacity(0.1))

                        HStack {
                            Text(AppLocale.t("harvest.passive.p1xEarned"))
                                .font(.inter(normalize(14), weight: .medium))
                                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                            Spacer()
                            Text("+\(result.formattedAmount)")
                                .font(.inter(normalize(14), weight: .bold))
                                .foregroundStyle(Color.brandCyan)
                        }
                    }
                    .padding(normalizeWidth(16))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .fill(Color.rdlMetin.opacity(0.05))
                    )
                    .padding(.horizontal, normalizeWidth(24))

                    Button {
                        dismiss()
                    } label: {
                        Text("Done")
                            .font(.inter(normalize(14), weight: .bold))
                            .foregroundStyle(Color.rdlVurguUstu)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, normalizeHeight(12))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(12))
                                    .fill(Color.brandCyan)
                            )
                    }
                    .padding(.horizontal, normalizeWidth(32))
                } else {
                    Text(AppLocale.t("lfa.laser.harvestEmpty"))
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(Color.rdlSoluk)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, normalizeWidth(32))
                }
            } else {
                // Claim button
                Button {
                    tycoonVM.claimPassiveHarvest()
                } label: {
                    if tycoonVM.isLoading {
                        ProgressView()
                            .tint(Color.rdlVurguUstu)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, normalizeHeight(12))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(12))
                                    .fill(Color.brandCyan.opacity(0.6))
                            )
                    } else {
                        Text(AppLocale.t("lfa.laser.claimSentence"))
                            .font(.inter(normalize(14), weight: .bold))
                            .foregroundStyle(Color.rdlVurguUstu)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, normalizeHeight(12))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(12))
                                    .fill(Color.brandCyan)
                            )
                    }
                }
                .disabled(tycoonVM.isLoading)
                .padding(.horizontal, normalizeWidth(32))
            }

            if let error = tycoonVM.errorMessage {
                Text(error)
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlZararCH)
                    .padding(.horizontal, normalizeWidth(32))
            }

            Spacer()
        }
        .padding(.top, normalizeHeight(24))
    }
}
