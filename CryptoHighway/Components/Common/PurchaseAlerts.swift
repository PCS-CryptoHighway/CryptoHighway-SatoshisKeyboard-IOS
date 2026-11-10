//
//  PurchaseAlerts.swift
//  CryptoHighway
//
//  PARA YÜZEYİNİN BİLDİRİM SÖZLEŞMESİ — TEK KAYNAK (2026-08-17)
//
//  ═══ NEDEN VAR ═════════════════════════════════════════════════════════════
//  Uygulamanın EN GÜVENLİK-KRİTİK iki bildirimi — (1) "para alındı, teslim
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
//  ═══ SÖZLEŞME (2026-08-12, F0-F denetimi — gerekçe AYNEN taşındı) ═════════
//  Her bildirim (1) ne olduğunu söyler, (2) ne yapılacağını söyler, (3) en az
//  bir İLERLETEN aksiyon taşır. Yalnız "Tamam" taşıyan bildirim bir ÇIKMAZDIR.
//
//  Para-alındı hâlinde ilerleten aksiyon İCAT EDİLMEDİ: o durumu FİİLEN
//  düzelten mekanizma zaten var — Restore, bitirilmemiş işlemi Apple'dan
//  yeniden çeker ve backend'e teslim ettirir. Yalnız para alındıysa gösterilir;
//  alınmadıysa restore edilecek bir şey YOKTUR ve düğme boş bir vaat olurdu.
//
//  ═══════════════════════════════════════════════════════════════════════════
//  🔴 SİSTEM KUTUSU BIRAKILDI — RDL KARTINA GEÇİLDİ (2026-08-22, PK-gorsel-05)
//  ═══════════════════════════════════════════════════════════════════════════
//
//  KUSUR NEYDİ. Oyunun para hattı 45 dakika boyunca kendi dilini konuşuyor
//  (RDL kartlar, `LFAPressStyle`, `DoctrineAtmosphere`, inter tipografisi) —
//  sonra ödeme düştüğü AN, yani oyuncunun güvene en muhtaç olduğu saniyede,
//  ekrana MARKASIZ bir iOS kutusu düşüyordu. O kutu her uygulamada aynı
//  görünür: sistem uyarısı ile kimlik avı arasında görsel fark yoktur.
//  "Ödemen alındı" cümlesini oyuncunun tanımadığı bir yüzeyden duyması, o
//  cümlenin taşıması gereken TEK şeyi — güveni — zayıflatır.
//
//  Ölçüldü: bu depoda 17 sistem uyarısı canlıydı ve bunların 2'si buradaydı.
//  Sayının artmasını engelleyen hiçbir şey yoktu; artık var:
//  `tools/numbers/rdl_alert_guard.py` tek yönlü mandal (taban ancak DÜŞER).
//
//  ═══ NE DEĞİŞMEDİ ══════════════════════════════════════════════════════════
//  · Fonksiyon İMZALARI birebir aynı — beş çağrı yerinin (PurchaseScreen ×4,
//    LiveEventDetailView ×2) hiçbiri değişmedi. Adlarındaki "Alert" kelimesi
//    artık yüzeyi değil SÖZLEŞMEYİ adlandırıyor; yeniden adlandırma beş çağrı
//    yerine dokunur ve AYRI bir adımdır (bu turda o dosyalar başka ellerde).
//  · Metin tek kaynağı: başlık/gövde yine `RestoreOutcome` ve `purchase.fault.*`
//    anahtarlarından geliyor. Tek bir yeni metin yazılmadı.
//  · Buton SIRASI ve KOŞULU aynı: ilerleten aksiyon üstte, kapatma altta;
//    Restore yalnız `paymentTaken`, bağlama yalnız `isGuestWall`, retry yalnız
//    `offersRetry`.
//  · Tören DEĞİL: ses yok, konfeti yok, `repeatForever` yok. Bu bir HATA
//    yüzeyi; `PnLCelebrationOverlay` buraya yalnız basış fiziğiyle
//    (`LFAPressStyle`) emsaldir.
//
//  ═══ NE DEĞİŞTİ (üçü de düzeltmedir, üçü de gerekçeli) ═════════════════════
//
//  (1) 0,3 SANİYELİK TAHMİN SİLİNDİ — YERİNE GARANTİ KONDU.
//      Eski kod retry'ı `asyncAfter(0.3)` ile geciktiriyordu, gerekçesi
//      dosyanın kendi yorumundaydı: *"uyarı kapanış animasyonu bitmeden yeni
//      bir StoreKit akışı başlatmak sunumu yutuyordu."* Yani 0,3 bir ölçüm
//      değil, bir YARIŞA karşı atılmış tahmindi — ve yüzey değiştiği an o
//      tahminin kalibrasyonu da geçersiz olurdu (sayfa kapanışı uyarı
//      kapanışından uzun sürer; rakamı korumak, korumanın kendisini
//      kaybetmek olurdu). `sheet(onDismiss:)` kapanış BİTTİKTEN sonra koşar:
//      tahmin kalktı, sıralama artık yapısal.
//
//  (2) AYNI DÜZELTME MİSAFİR DUVARINI DA KAPSIYOR. `.presentAccountLink`
//      bildirimi eskiden uyarı kapanırken post ediliyordu ve köprünün açtığı
//      `LinkAccountSheet` tam da (1)'deki yarışın kurbanı olabilirdi —
//      ilerleten aksiyon SESSİZCE hiçbir şey yapmayabilirdi. Artık o da
//      kapanış sonrası koşuyor.
//
//  (3) "OK" ÇEVRİLMEMİŞTİ. Eski kod `Button("OK", role: .cancel)` yazıyordu:
//      düz İngilizce literal. Aynı kartın başlığı `AppLocale.t` ile oyuncunun
//      seçtiği dilden geliyor — yani Türkçe oynayan biri "Ödemen alındı"
//      başlığının altında "OK" görüyordu. `common.ok` anahtarı EN+TR ikisinde
//      de mevcut (ölçüldü); ilerleten aksiyon etiketleri de `LocalizedStringKey`
//      (CİHAZ dili) yerine `AppLocale.t` (UYGULAMA dili) okuyor — tek kartın
//      iki ayrı dilde konuşması bir kusurdu.
//

import SwiftUI

// MARK: - Bildirim modeli
//
// `Identifiable` olması KASITLI ve `sheet(item:)` yüzündendir. `sheet(isPresented:)`
// kullanılsaydı içerik, çağıranın state'inden CANLI okunurdu — ve
// `LiveEventDetailView` kapanışta `purchaseError`ı nil'e çektiği için kart,
// kapanma animasyonu boyunca "Ödemen alındı" başlığından "Satın alma
// tamamlanmadı" varsayılanına DÖNERDİ. Sistem uyarısında bu görünmezdi
// (UIAlertController içeriği sunum anında dondurur), sayfada görünürdü.
// `sheet(item:)` sunulan değeri kapanış boyunca tutar.
//
// `id` içerikten türetilir, `UUID()`den DEĞİL: her `get` çağrısında yeni bir
// kimlik üretmek SwiftUI'a "bu başka bir kayıt" dedirtir ve sayfayı sonsuz
// yeniden sunardı.
struct PurchaseNotice: Identifiable {
    let baslik: String
    let govde: String
    let vurgu: Color
    let ikon: String
    /// İlerleten aksiyonun etiketi — `nil` ise kart yalnız kapatma taşır.
    let ilerletenEtiket: String?
    let ilerletenEylem: (() -> Void)?
    let anahtar: String

    var id: String { anahtar }
}

// MARK: - RDL kartı

struct PurchaseNoticeCard: View {
    let bildirim: PurchaseNotice
    let onIlerlet: () -> Void
    let onKapat: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                Image(systemName: bildirim.ikon)
                    .font(.system(size: normalize(16), weight: .semibold))
                    .foregroundStyle(bildirim.vurgu)
                Text(bildirim.baslik)
                    .font(.inter(normalize(16), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }

            // Gövde kaydırılabilir: `purchase.fault.generic` StoreKit'in ham
            // hata metnini taşıyabiliyor ve uzunluğu ÖNCEDEN bilinemez.
            // Sabit yükseklikli bir kutuya sığdırmak, paranın akıbetini
            // anlatan cümlenin kırpılması demekti.
            ScrollView {
                Text(bildirim.govde)
                    .font(.inter(normalize(14), weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .lineSpacing(normalizeHeight(3))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .scrollIndicators(.hidden)

            Spacer(minLength: normalizeHeight(4))

            VStack(spacing: normalizeHeight(8)) {
                if let etiket = bildirim.ilerletenEtiket {
                    Button {
                        hapticFeedback()
                        onIlerlet()
                    } label: {
                        Text(etiket)
                            .font(.inter(normalize(14), weight: .semibold))
                            .foregroundStyle(bildirim.vurgu)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, normalizeHeight(12))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(12))
                                    .stroke(bildirim.vurgu.opacity(0.3), lineWidth: 1)
                            )
                    }
                    .buttonStyle(LFAPressStyle())
                }

                // Kapatma İKİNCİL kalır — hiyerarşi RDL buton merdiveninden:
                // ilerleten aksiyon çerçeveli, çıkış çıplak metin.
                Button {
                    hapticFeedback()
                    onKapat()
                } label: {
                    Text(AppLocale.t("common.ok"))
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(12))
                }
                .buttonStyle(LFAPressStyle())
            }
        }
        .padding(.horizontal, normalizeWidth(20))
        .padding(.top, normalizeHeight(24))
        .padding(.bottom, normalizeHeight(20))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

// MARK: - Sunum sözleşmesi
//
// İlerleten aksiyonu `onDismiss`e park eden yer BURASI. Kartın butonu eylemi
// ÇALIŞTIRMAZ, yalnız kuyruğa alır ve sayfayı kapatır; eylem kapanış bittikten
// sonra koşar. Sebep dosya başlığında (1): StoreKit akışını ya da
// `LinkAccountSheet`i kapanış animasyonunun içinde başlatmak sunumu yutar.
struct PurchaseNoticeModifier: ViewModifier {
    @Binding var bildirim: PurchaseNotice?
    @State private var bekleyenEylem: (() -> Void)?

    func body(content: Content) -> some View {
        content.sheet(
            item: $bildirim,
            onDismiss: {
                let eylem = bekleyenEylem
                bekleyenEylem = nil
                eylem?()
            }
        ) { kayit in
            PurchaseNoticeCard(
                bildirim: kayit,
                onIlerlet: {
                    bekleyenEylem = kayit.ilerletenEylem
                    bildirim = nil
                },
                onKapat: { bildirim = nil }
            )
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
            .presentationBackground { DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")) }
        }
    }
}

extension View {
    /// Restore sonucunun kanonik sunumu. `outcome` non-nil olduğunda açılır,
    /// kapanışta `nil`e döner. Retry düğmesi YALNIZ `offersRetry` true iken.
    ///
    /// Vurgu rengi ALTI hâlde de nötr (`.brand`): `RestoreOutcome` dışarıya
    /// yalnız başlık/gövde/retry veriyor, "bu bir arıza mı" ayrımını vermiyor.
    /// Renkle bir sınıflandırma UYDURMAK yerine hükmü başlığa bırakıyoruz —
    /// başlık zaten altı hâli altı ayrı cümleyle söylüyor.
    func restoreOutcomeAlert(
        _ outcome: Binding<IAPManager.RestoreOutcome?>,
        onRetry: @escaping () -> Void
    ) -> some View {
        modifier(PurchaseNoticeModifier(bildirim: Binding<PurchaseNotice?>(
            get: {
                guard let sonuc = outcome.wrappedValue else { return nil }
                let retry = sonuc.offersRetry
                return PurchaseNotice(
                    baslik: sonuc.alertTitle,
                    govde: sonuc.alertBody,
                    vurgu: Color.rdlVurgu,
                    ikon: "arrow.clockwise",
                    ilerletenEtiket: retry ? AppLocale.t("common.retry") : nil,
                    ilerletenEylem: retry ? onRetry : nil,
                    anahtar: "restore|\(sonuc.alertTitle)|\(sonuc.alertBody)|\(retry)"
                )
            },
            set: { if $0 == nil { outcome.wrappedValue = nil } }
        )))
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
    /// `accountLinkRequired` fırlatıyor ve bu bildirim açılıyordu — ama
    /// ilerleten aksiyon YALNIZ `paymentTaken` dalındaydı ve misafir duvarında
    /// o `false`. Yani oyuncuya *"Hesabını bağla"* deniyor ve **bağlayacak yol
    /// verilmiyordu**; tek düğme "OK". Bu dosyanın kendi başlığındaki yasa:
    /// *"Yalnız 'Tamam' taşıyan bildirim bir ÇIKMAZDIR."*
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
        modifier(PurchaseNoticeModifier(bildirim: Binding<PurchaseNotice?>(
            get: {
                guard isPresented.wrappedValue else { return nil }
                let baslik = paymentTaken
                    ? AppLocale.t("purchase.fault.titlePaid")
                    : AppLocale.t("purchase.fault.titleUnpaid")
                let govde = body ?? AppLocale.t("purchase.fault.bodyUnpaid")

                // Buton KOŞULLARI eski dallanmadan AYNEN taşındı: para
                // alındıysa Restore, alınmadı ama misafir duvarıysa bağlama,
                // aksi hâlde ilerleten aksiyon YOK (icat edilmez).
                let etiket: String?
                let eylem: (() -> Void)?
                if paymentTaken {
                    etiket = AppLocale.t("purchase.fault.action.restore")
                    eylem = onRestore
                } else if isGuestWall {
                    etiket = AppLocale.t("purchase.fault.action.link")
                    eylem = {
                        // `object` = duvarı AÇAN yüzeyin adı (PK-surec-09).
                        // Kusur: dört post noktası da `object: nil` geçiyordu,
                        // yani duvar açıldığında HANGİ yüzeyden açıldığı
                        // kayboluyordu — "0/14 dönüşüm" tek bir yığın sayıydı ve
                        // hangi rayın tıkandığı sorulamıyordu. Etiket BURADA
                        // doğar, olay ise tek dinleyicide basılır (çift sayım
                        // kapısı `AccountLinkBridge`te).
                        NotificationCenter.default.post(
                            name: .presentAccountLink,
                            object: "purchase_alert"
                        )
                    }
                } else {
                    etiket = nil
                    eylem = nil
                }

                // Para ALINDIYSA kayıp yoktur, teslim yoldadır — yüzey kırmızı
                // konuşmaz (`.brand`). Alınmadıysa arıza dili (`brandRed`).
                return PurchaseNotice(
                    baslik: baslik,
                    govde: govde,
                    vurgu: paymentTaken ? Color.rdlVurgu : Color.brandRed,
                    ikon: paymentTaken ? "creditcard.fill" : "exclamationmark.triangle.fill",
                    ilerletenEtiket: etiket,
                    ilerletenEylem: eylem,
                    anahtar: "fault|\(paymentTaken)|\(isGuestWall)|\(govde)"
                )
            },
            set: { if $0 == nil { isPresented.wrappedValue = false } }
        )))
    }
}
