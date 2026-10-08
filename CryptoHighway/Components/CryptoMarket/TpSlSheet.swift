//
//  TpSlSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 31.10.2025.
//

// 🔴 UYGULAMA İÇİ DİL SEÇİMİ BU EKRANA ULAŞMIYORDU (2026-09-13).
//
// `AppLocale.t` seçilen dile göre AYRI bundle açar; `Text("literal")` ise
// `Bundle.main` üzerinden CİHAZIN dilini okur. Telefonu İngilizce, oyunu
// Türkçe seçmiş oyuncu burada yarım Türkçe görüyordu — ve çeviriler tabloda
// ZATEN VARDI. Eksik olan çeviri değil, ona giden YOLDU.
//
// ⚠ Anahtarlar DEĞİŞMEDİ (cümle-anahtar borcu C4'ün konusu, ayrı kalem);
//   yalnız çözümleme `AppLocale.t`ye alındı.
import SwiftUI

/// EMİR (bekleyen order) TP/SL formu — **GEÇİCİ OLARAK KAPALI.**
///
/// Neden kapalı: backend'de `editOrder(orderId, userId, {})` gövdeyi HİÇ
/// okumuyor ve `Deployment` modelinde TP/SL kolonu YOK. Yani bu form "kaydet"
/// diyor, 200 alıyor ve hiçbir şey yazılmıyordu — pozisyon tarafında kapatılan
/// yalanın birebir ikizi.
///
/// Pozisyon tarafı bu dalgada GERÇEKTEN çalışır hâle geldi. İki form görsel
/// olarak aynı; biri uygularken diğerinin sessizce yutması, ikisi de bozukken
/// olduğundan DAHA KÖTÜDÜR: oyuncu "TP/SL burada çalışıyor" öğrenip
/// genelliyor. Bu yüzden alanlar, emir tarafı da uygulanana kadar devre dışı
/// ve NEDEN'i yazıyor. Silinmedi — dönüştürüldü.
struct TpSlSheet: View {
    // İŞLEV — kırık hata zinciri onarımı: kendi görünmez VM'i yerine OrdersList'in
    // instance'ı inject edilir. editOrder fail'i artık OrdersList'in MEVCUT hata
    // sheet'inde yüzeye çıkar; başarıdaki refreshOrders GÖRÜNÜR listeyi tazeler.
    @ObservedObject var orderVM: OrderViewModel
    @Binding var selectedOrder: Order?
    @Binding var takeProfit: String
    @FocusState private var takeProfitFocused: Bool
    @Binding var stopLoss: String
    @FocusState private var stopLossFocused: Bool
    var cancelAction: () -> Void = {}
    var saveAction: () -> Void = {}
    var body: some View {
        ZStack {
            Color.rdlGirdi
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Text(AppLocale.t("etiket.tpsl"))
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, normalizeHeight(24))

                HStack {
                    VStack(alignment: .leading) {
                        Text(AppLocale.t("Take Profit"))
                            .font(.inter(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextMutedDark)

                        CustomRoundedTextField(
                            value: $takeProfit,
                            placeholder: AppLocale.t("tpsl.price.placeholder"),
                            isFocused: $takeProfitFocused,
                            alignment: .leading,
                            textAlignment: .leading,
                            height: 32
                        )
                        .disabled(true)
                        .opacity(0.4)
                    }

                    Spacer(minLength: normalizeWidth(40))

                    VStack(alignment: .leading) {
                        Text(AppLocale.t("Stop Loss"))
                            .font(.inter(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextMutedDark)

                        CustomRoundedTextField(
                            value: $stopLoss,
                            placeholder: AppLocale.t("tpsl.price.placeholder"),
                            isFocused: $stopLossFocused,
                            alignment: .leading,
                            textAlignment: .leading,
                            width: 152,
                            height: 32
                        )
                        .disabled(true)
                        .opacity(0.4)
                    }
                }
                .padding(.top, normalizeHeight(20))

                // Kapalı olduğunu ve NEREDE çalıştığını söyler; sessiz bir
                // devre dışı alan da bir yalandır.
                Text(
                    "Order-level TP/SL is sealed — it would be saved and never fire. Set it on the position after the order fills; there the server enforces it."
                )
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(Color.rdlSolukIkincil)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, normalizeHeight(8))

                HStack {
                    // his:[YOK]
                    Button {
                        cancelAction()
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: normalize(16))
                                .frame(
                                    width: normalizeWidth(160),
                                    height: normalizeHeight(40)
                                )
                                .foregroundStyle(.clear)

                            Text(AppLocale.t("Cancel"))
                                .font(.inter(normalize(16), weight: .bold))
                                .foregroundStyle(Color.rdlMetin)
                        }
                    }
                    .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

                    Spacer(minLength: normalizeWidth(40))

                    // A · SONUÇLU — canlı bir emre TP/SL bağlıyor: fiyatın kendiliğinden
                    // kapanacağı noktayı SİLAHLANDIRAN dokunuş. `.heavy` bu yüzden.
                    // His GUARD'DAN SONRA: emir yoksa hiçbir şey olmuyor.
                    Button {
                        guard let order = selectedOrder else { return }
                        SFXManager.shared.playEnhanced(.action, haptic: .heavy)
                        let tpPayload: String? =
                            takeProfit.trimmingCharacters(
                                in: .whitespacesAndNewlines
                            ).isEmpty
                            ? nil
                            : payloadString(from: takeProfit)

                        let slPayload: String? =
                            stopLoss.trimmingCharacters(
                                in: .whitespacesAndNewlines
                            ).isEmpty
                            ? nil
                            : payloadString(from: stopLoss)

                        orderVM.editOrder(
                            id: order.id,
                            takeProfitPrice: tpPayload,
                            stopLossPrice: slPayload
                        ) {
                            selectedOrder = nil
                            takeProfit = ""
                            stopLoss = ""
                            orderVM.refreshOrders(
                                targetStatus: "PENDING",
                                forceRefresh: true
                            )
                        }
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: normalize(16))
                                .frame(
                                    width: normalizeWidth(160),
                                    height: normalizeHeight(40)
                                )
                                .foregroundStyle(.colorPrimary1)

                            Text(AppLocale.t("Save"))
                                .font(.inter(normalize(16), weight: .bold))
                                .foregroundStyle(.colorBackgroundDark)
                        }
                    }
                    .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                    // Emir tarafı sunucuda uygulanana kadar yazma YOK: 200
                    // dönüp hiçbir şey yazmayan bir "kaydet" tuşu, kapatmaya
                    // çalıştığımız yalanın ta kendisi.
                    .disabled(true)
                    .opacity(0.4)

                }
                .padding(.top, normalizeHeight(32))

                // Apple 3.1.5(a) — simüle ticaret işareti.
                Text(AppLocale.t("trade.tpsl.simNote"))
                    .font(.inter(normalize(10), weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, normalizeHeight(16))

                Spacer()
            }
            .padding(.horizontal, normalizeWidth(24))
        }
        .onAppear(perform: {
            // Prefill kanonik metinden (yuvarlama/locale kırılması yok) —
            // alanlar salt-okunur olsa da gösterilen değer DOĞRU olmalı.
            takeProfit = canonicalLevelText(selectedOrder?.takeProfitPrice)
            stopLoss = canonicalLevelText(selectedOrder?.stopLossPrice)
        })
        .presentationDetents([.height(normalizeHeight(300))])
        .presentationDragIndicator(.visible)
    }
}
