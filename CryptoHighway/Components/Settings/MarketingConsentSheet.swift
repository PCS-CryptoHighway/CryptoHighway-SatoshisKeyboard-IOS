//
//  MarketingConsentSheet.swift
//  CryptoHighway
//
//  §10 C·SOR — PAZARLAMA İZİN KARTI (KVKK + 6563/İYS).
//
//  🔴 NEDEN ALERT DEĞİL KART: ilk yazımda sistem alert'i kullandım ve
//  `rdl_alert_guard` haklı olarak kırmızı yandı ("sistem alert'i GERİ
//  GELMEZ"). Runbook §10 zaten "izin KARTI" diyor — ve hukuken de doğrusu
//  bu: geçerli rıza, ne gönderileceğini ve nasıl vazgeçileceğini OKUNUR
//  biçimde göstermeyi ister. Bir alert gövdesi o metni taşıyamaz.
//
//  ⚠ ÖNCEDEN İŞARETLİ HİÇBİR ŞEY YOK. Kart açık onayla kapanır; kapatmak
//  ya da geri kaydırmak RIZA SAYILMAZ.
//

import SwiftUI

struct MarketingConsentSheet: View {
    @ObservedObject private var vm = MarketingConsentViewModel.shared
    @Environment(\.dismiss) private var dismiss
    /// Onay verildiğinde çağrılır — tercih toggle'ı ancak o zaman açılır.
    let onGranted: () -> Void

    var body: some View {
        ZStack {
            Color.colorBackgroundDark.ignoresSafeArea()

            VStack(alignment: .leading, spacing: normalizeHeight(16)) {
                HStack {
                    Image(systemName: "megaphone.fill")
                        .font(.system(size: normalize(15), weight: .semibold))
                        .foregroundStyle(Color.brandCyan)
                    Text(LocalizedStringKey("consent.marketing.title"))
                        .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                        .foregroundStyle(.colorTextDark)
                        .tracking(2.5)
                    Spacer()
                    // his:[YOK] — kapatma; kapanış hareketi geri bildirimdir.
                    // ⚠ Kapatmak RIZA DEĞİLDİR: hiçbir kayıt yazılmaz.
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: normalize(20)))
                            .foregroundStyle(.colorTextDark.opacity(0.4))
                    }
                }

                Text(LocalizedStringKey("consent.marketing.body"))
                    .font(.inter(normalize(13), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)

                Text(LocalizedStringKey("consent.marketing.withdraw"))
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
                    .fixedSize(horizontal: false, vertical: true)

                if let hata = vm.errorMessage {
                    Text(hata)
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(.colorError)
                }

                Button {
                    hapticFeedback()
                    // Önce KAYIT, sonra tercih. Ters sıra olsaydı kayıt
                    // düşünce toggle açık kalır ve "açık ama kapalı" yalanı
                    // geri gelirdi.
                    vm.grant(source: "SETTINGS") { ok in
                        if ok { onGranted(); dismiss() }
                    }
                } label: {
                    // 🔴 ÇARK YOK — BUTONUN KENDİSİ KONUŞUR.
                    // İlk yazımda buraya bir `ProgressView` koydum ve
                    // `tek_yukleme_dili_guard` haklı olarak kırmızı yandı:
                    // ad-hoc çark sayısı tabandan ARTAMAZ. Ve nöbetin dayattığı
                    // şey burada daha iyisini üretti — bir rıza kaydı yazılırken
                    // "KAYDEDİLİYOR" demek, dönen bir çarktan fazlasını söyler:
                    // oyuncu neyin sürdüğünü okur, sadece "bir şey oluyor"u değil.
                    Text(LocalizedStringKey(vm.isWorking
                        ? "consent.marketing.saving"
                        : "consent.marketing.accept"))
                        .font(.inter(normalize(14), weight: .black))
                        .foregroundStyle(.colorBackgroundDark)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(14))
                    .background(Capsule().fill(Color.brandCyan))
                }
                .buttonStyle(LFAPressStyle())
                .disabled(vm.isWorking)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, normalizeWidth(20))
            .padding(.top, normalizeHeight(20))
        }
    }
}
