//
//  ProbeActions.swift
//  CryptoHighway
//
//  ÖLÇÜM ALTYAPISI — `-probeAction` EYLEM KAYDI (DEBUG-only, 2026-09-18)
//
//  ═══ NEDEN VAR — 21.296'NIN BORCU ══════════════════════════════════════════
//  `scripts/kof-avi.sh` bir eylemin KOF olup olmadığını ölçebiliyor (bas →
//  ekranın öncesi/sonrası → değişmiyorsa o an koftur) ama BASACAK YERİ yoktu:
//
//    · `-probeTap` a11y ağacına bakar; SwiftUI'da a11y düğümleri yalnız bir
//      a11y istemcisi bağlıyken kurulur (ProbeGestures başlığı, 2026-09-04
//      ölçümü) ve depoda UITest hedefi YOK (2026-09-18'de kontrol edildi).
//    · Oyunda `accessibilityIdentifier` sayısı 1 ve o da bir `Text` —
//      yani makineyle tetiklenebilir TEK BİR EYLEM yoktu.
//
//  ⇒ Bu dosya o boşluğu `-probeSheet`in yaptığı gibi kapatır: a11y'ye hiç
//    bakmadan, EYLEMİN KENDİSİNİ adıyla çağırır. Buton ne yapıyorsa o yapılır;
//    sonda parmağın yerine geçmez, parmağın BASTIĞI ŞEYE geçer.
//
//  ═══ KULLANIM ══════════════════════════════════════════════════════════════
//    Görünümde:  .probeEylem("purchase.buy.starter") { satinAl() }
//    Sondada:    -uiProbe store -probeAction purchase.buy.starter
//    Listeleme:  -probeActionList      → `[probe] actions: a · b · c`
//
//  ═══ SÖZLEŞME ══════════════════════════════════════════════════════════════
//  · YALNIZ `#if DEBUG` — Release'e HİÇ derlenmez; `probeEylem` orada `self`
//    döndürür, yani yayında ne kayıt ne kapanış vardır.
//  · Kayıt görünüm YAŞARKEN tutulur (`onAppear` → kaydet, `onDisappear` → sil).
//    Ölü bir ekranın eylemi kayıtta kalmaz; kalsaydı sonda GÖRÜNMEYEN bir
//    düğmeyi tetikler ve "ekran değişmedi" diye KOF raporlardı — aracın
//    kendi ürettiği sahte bulgu.
//  · Eylem gövdesi KOPYALANMAZ, REFERANSLA verilir. Kopyalanan bir gövde
//    zamanla üretimden ayrılır ve sonda gerçekte olmayan bir şeyi ölçer
//    ([[feedback_ikiz_ekran]] · aynı sabit iki yerde yaşarsa kayar).
//  · Oyun/hesap verisi YAZMAZ; yalnız var olan bir closure çağrılır —
//    gerçek parmağın yapabileceğinden fazlası değil.
//
//  ⚠ ÖLÇÜNÜN SINIRI: kayıt "bu ad tetiklenebilir" der, "bu ad DOĞRU eylemi
//    tetikler" DEMEZ. Adın gövdeye bağlılığı tek satırlık bir insan kararıdır
//    ve nöbeti `tools/numbers/probe_eylem_kaydi_guard.py`dir.
//

import SwiftUI

enum ProbeActions {
    #if DEBUG
    /// ad → eylem. Yalnız MainActor'da okunur/yazılır (UI eylemleri).
    @MainActor private static var kayit: [String: () -> Void] = [:]

    @MainActor
    static func kaydet(_ ad: String, _ eylem: @escaping () -> Void) {
        kayit[ad] = eylem
    }

    @MainActor
    static func sil(_ ad: String) {
        kayit[ad] = nil
    }

    /// Adı kayıtlıysa eylemi çağırır. Dönüş: bulundu mu.
    /// 🔴 `false` "eylem hiçbir şey yapmadı" DEMEZ — "böyle bir ad YOK" der.
    ///   İki hâli karıştırmak, kof avında körlüğü bulgu diye satmak olurdu.
    @MainActor
    static func calistir(_ ad: String) -> Bool {
        guard let eylem = kayit[ad] else { return false }
        eylem()
        return true
    }

    /// O an EKRANDA olan kayıtlı adlar (vakum kapısı: liste boşsa sonda
    /// "bulunamadı" derken sebebin kayıt yokluğu olduğu görünür).
    @MainActor
    static var adlar: [String] { kayit.keys.sorted() }

    /// `-uiProbe <rota>` bir ekranı itip ardından o ekranın KAYITLI eylemini
    /// çağırır (Blok 262: `-uiProbe leverage` → Market › kaldıraç
    /// etkileşimi → `LeverageWarningSheet`, gerçek sunum yolu). Ekranın
    /// kurulması beklenir; ad kayıtta yoksa `TANIMSIZ` + o anki kayıt basılır.
    @MainActor
    static func sonraCalistir(_ ad: String, gecikme: TimeInterval, iz: String) {
        DispatchQueue.main.asyncAfter(deadline: .now() + gecikme) {
            let bulundu = calistir(ad)
            let kayitli = adlar.joined(separator: " · ")
            print("[uiProbe:" + iz + "] eylem " + ad + ": " + (bulundu ? "çağrıldı" : "TANIMSIZ — kayıt: " + kayitli))
        }
    }
    #endif
}

extension View {
    /// Bu görünüm ekrandayken `ad` ile tetiklenebilir bir eylem kaydeder.
    /// Release'de HİÇBİR ŞEY yapmaz (gövde `self`e iner).
    ///
    /// 🔴 `etkin` — OYUNCUNUN BASAMADIĞI DÜĞME KAYDA GİRMEZ (2026-09-18).
    ///   Kapalı (`disabled`) bir düğmeyi kaydetseydik, sonda onu tetikler ve
    ///   "ekran değişmedi ⇒ KOF" derdi. Oysa o an oyuncu ona zaten BASAMIYOR:
    ///   ölçüm, gerçek oyuncunun görmediği bir hâli üretmiş olurdu
    ///   ([[feedback_nobet_sadakati]]). Kapalıyken kayıt SİLİNİR ⇒ sonda
    ///   `TANIMSIZ` der, ki doğru cevap odur.
    func probeEylem(_ ad: String, etkin: Bool = true, _ eylem: @escaping () -> Void) -> some View {
        #if DEBUG
        return self
            .onAppear { if etkin { ProbeActions.kaydet(ad, eylem) } else { ProbeActions.sil(ad) } }
            .onChange(of: etkin) { _, yeni in
                if yeni { ProbeActions.kaydet(ad, eylem) } else { ProbeActions.sil(ad) }
            }
            .onDisappear { ProbeActions.sil(ad) }
        #else
        return self
        #endif
    }
}
