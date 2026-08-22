//
//  PurchaseAlerts.swift
//  CryptoHighway
//
//  PARA YÜZEYİNİN ALERT SÖZLEŞMESİ — TEK KAYNAK (2026-08-17)
//
//  ═══ NEDEN VAR ═════════════════════════════════════════════════════════════
//  Uygulamanın EN GÜVENLİK-KRİTİK iki alert'i — (1) "para alındı, teslim
//  düştü" ve (2) Restore sonucu — ÜÇ AYRI YERDE birebir kopya hâlinde
//  yaşıyordu (ölçüldü 2026-08-17):
//      `PurchaseScreen` → `SubscriptionsContent`  (:934, :950)
//      `PurchaseScreen` → `PacksContent`          (:2221, :2250)
//      `LiveEventDetailView`                      (:65, :95)
//
//  Metin tarafı ZATEN tek kaynaktaydı (`IAPManager.RestoreOutcome`ın
//  `alertTitle`/`alertBody`/`offersRetry`si) — ama SUNUM SÖZLEŞMESİ değildi:
//  retry butonu, 0,3 sn gecikme, "OK" rolü, para-alındıysa Restore düğmesini
//  gösterme kararı ve gerekçe yorumu ÜÇE kopyalanmıştı.
//
//  🔴 SOMUT RİSK: yeni bir `RestoreOutcome` durumu eklenir ya da retry
//  mekanizması değişirse iki kopya SESSİZCE eski davranışta kalır. Bu depoda
//  o sınıf bugün İKİ KEZ ateşlendi ([[feedback-ikiz-ekran]]): doktrin satırı
//  ve ZeroLaw koruması yalnız ikizin BİRİNDE vardı. Burada henüz ateşlenmedi
//  — bu dosya onu ateşlenmeden kapatıyor.
//
//  ═══ NE DEĞİŞMEZ (davranış birebir korunur) ═══════════════════════════════
//  Gövdeler kopyalardan AYNEN taşındı: aynı anahtarlar, aynı buton sırası,
//  aynı 0,3 sn `asyncAfter`, aynı `role: .cancel`. Bu bir cila turu DEĞİL,
//  tekilleştirme — görsel ve davranışsal fark SIFIR olmalı.
//
//  ═══ ALERT SÖZLEŞMESİ (2026-08-12, F0-F denetimi — gerekçe AYNEN taşındı) ═══
//  Her alert (1) ne olduğunu söyler, (2) ne yapılacağını söyler, (3) en az bir
//  İLERLETEN aksiyon taşır. Yalnız "OK" taşıyan alert bir ÇIKMAZDIR.
//
//  Para-alındı hâlinde ilerleten aksiyon İCAT EDİLMEDİ: o durumu FİİLEN
//  düzelten mekanizma zaten var — Restore, bitirilmemiş işlemi Apple'dan
//  yeniden çeker ve backend'e teslim ettirir. Yalnız para alındıysa gösterilir;
//  alınmadıysa restore edilecek bir şey YOKTUR ve düğme boş bir vaat olurdu.
//

import SwiftUI

extension View {
    /// Restore sonucunun kanonik sunumu. `outcome` non-nil olduğunda açılır,
    /// kapanışta `nil`e döner. Retry düğmesi YALNIZ `offersRetry` true iken.
    func restoreOutcomeAlert(
        _ outcome: Binding<IAPManager.RestoreOutcome?>,
        onRetry: @escaping () -> Void
    ) -> some View {
        alert(
            outcome.wrappedValue?.alertTitle ?? "",
            isPresented: Binding(
                get: { outcome.wrappedValue != nil },
                set: { if !$0 { outcome.wrappedValue = nil } }
            )
        ) {
            if outcome.wrappedValue?.offersRetry == true {
                Button(AppLocale.t("common.retry")) {
                    // 0,3 sn: alert kapanış animasyonu bitmeden yeni bir
                    // StoreKit akışı başlatmak sunumu yutuyordu (kopyalardan
                    // AYNEN taşındı — sayı değiştirilmedi).
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { onRetry() }
                }
            }
            Button("OK", role: .cancel) {}
        } message: {
            Text(outcome.wrappedValue?.alertBody ?? "")
        }
    }

    /// Satın alma arızasının kanonik sunumu — başlık PARA ALINDI/ALINMADI
    /// ayrımını taşır, ve yalnız para alındıysa Restore ilerleten aksiyonu.
    ///
    /// - Parameters:
    ///   - isPresented: arıza görünürlüğü (çağıranın kendi `showError`ı)
    ///   - paymentTaken: para alındı mı — başlığı VE Restore düğmesini belirler
    ///   - body: gösterilecek gövde; `nil` ise dürüst varsayılan
    ///   - onRestore: para-alındı dalının ilerleten aksiyonu
    ///   - isGuestWall: hata MİSAFİR DUVARI mı (`StoreError.accountLinkRequired`)
    ///
    /// 🔴 MİSAFİR DUVARI BİR ÇIKMAZDI (2026-08-22).
    ///
    /// Misafir Satın Al'a bastığında `IAPManager` StoreKit akışı BAŞLAMADAN
    /// `accountLinkRequired` fırlatıyor ve bu alert açılıyordu — ama ilerleten
    /// aksiyon YALNIZ `paymentTaken` dalındaydı ve misafir duvarında o `false`.
    /// Yani oyuncuya *"Hesabını bağla"* deniyor ve **bağlayacak yol
    /// verilmiyordu**; tek düğme "OK". Bu dosyanın kendi başlığındaki yasa:
    /// *"Yalnız 'OK' taşıyan alert bir ÇIKMAZDIR."*
    ///
    /// ⚠ VE ÇÖZÜM ZATEN KURULUYDU: `.presentAccountLink` bildirimi
    /// `MainTabView`daki `AccountLinkBridge`i tetikleyip `LinkAccountSheet`i
    /// açıyor. Ama o bildirim tüm depoda YALNIZ 2 yerden post ediliyordu
    /// (`DailyReturnViewModel`, `QuestHomeViewModel`) — **hiçbir satın alma
    /// yolundan değil**. Köprü vardı, para yüzeyinden çağrılmıyordu.
    ///
    /// Ölçülen sonuç: misafir→kalıcı dönüşüm **0/14**. Ve misafir ödeyemez.
    func purchaseFaultAlert(
        isPresented: Binding<Bool>,
        paymentTaken: Bool,
        body: String?,
        isGuestWall: Bool = false,
        onRestore: @escaping () -> Void
    ) -> some View {
        alert(
            paymentTaken
                ? AppLocale.t("purchase.fault.titlePaid")
                : AppLocale.t("purchase.fault.titleUnpaid"),
            isPresented: isPresented
        ) {
            if paymentTaken {
                Button(LocalizedStringKey("purchase.fault.action.restore")) { onRestore() }
            } else if isGuestWall {
                // İLERLETEN AKSİYON: alert kapanır kapanmaz bağlama sheet'i açılır.
                // Oyuncunun Side-Navigator → Profile → Account Info yolunu kendi
                // başına bulması gerekmez (4+ işaretsiz dokunuştu).
                Button(LocalizedStringKey("purchase.fault.action.link")) {
                    NotificationCenter.default.post(name: .presentAccountLink, object: nil)
                }
            }
            Button("OK", role: .cancel) {}
        } message: {
            Text(body ?? AppLocale.t("purchase.fault.bodyUnpaid"))
        }
    }
}
