//
//  SubscriptionCompareStrip.swift
//  CryptoHighway
//
//  MONEY IN — paywall içi kompakt tier karşılaştırması. Önceden gerçek
//  karşılaştırma yalnız SubscriptionTutorialView'daydı (bir tık ötede
//  gizli); oyuncu tier farkını paywall'da tarayamıyordu.
//
//  DÜZELTME (2026-08-11 skill koşusu + kod doğrulaması):
//   1. "LFA buff" satırı SÖKÜLDÜ — VAR OLMAYAN bir avantajı satıyordu.
//      `signalLevel` (mission.progress.service.ts:49-70) LFA'ya HİÇ dokunmuyor:
//      src/features/lfa/, leaderboard/, refinement/ altında SIFIR referans.
//      iOS'ta yalnız bir rozet rengi + "LEVEL" sayısı (SignalStreakBar,
//      StreakHubView:487). Aboneliğin GERÇEK LFA etkisi lvl10 master item'ları
//      üzerindendir ve o zaten "Masters" satırında yazıyor. Satır hem yanlış
//      hem mükerrerdi; üstelik highlightLast ile Ultimate'te parlatılıyordu.
//   2. "Paragon+" diye bir kademe YOK: Pro firstGrant equipment
//      (tier-grant.config.ts:160-163) ile Ultimate (:186-189) BİREBİR AYNI liste.
//   3. 2. AY GERÇEĞİ eklendi — vitrin ilk ayı gösterip aylık teslimi
//      gizliyordu: Basic hiç ekipman almaz (:129), Premium/Pro Standard'a
//      DÜŞER (:148, :174), yalnız Ultimate Paragon'da kalır (:202-205).
//
//  Değerler backend tier-grant.config.ts + mission.progress.service.ts
//  ile birebir hizalı — değişirse burası da güncellenir (tek ekran, statik).
//  Statik grid: animasyon yok, 120Hz bütçesine etkisi sıfır.
//

import SwiftUI

struct SubscriptionCompareStrip: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    private struct Row {
        let label: String
        let values: [String]
        /// Ultimate kolonunu parlatan satır (kanca satırları).
        let highlightLast: Bool
    }

    private static let tiers = ["BASIC", "PREMIUM", "PRO", "ULTIMATE"]
    private static let tierColors: [Color] = [.brand, .tierPremium, .tierPro, .tierUltimate]

    // DİL (2026-08-16): satır adları TR cihazda İngilizce basıyordu ve burası
    // PARA YÜZEYİ — oyuncunun hangi kademeyi alacağına karar verdiği şerit.
    // `rows` artık `static let` DEĞİL, hesaplanmış: `AppLocale.t` uygulamanın
    // dil ayarını okur ve o ayar çalışırken değişebilir; `static let` bir kez
    // hesaplanıp süreç ömrü boyunca donar (F3.3'ün bayat-metin tuzağı).
    //
    // [K] kalanlar — kademe ve tier ADLARI çevrilmez (F3.1):
    // BASIC/PREMIUM/PRO/ULTIMATE · Paragon · Std(=Standard) · Gold · Master.
    // "All" niceleyicidir, ada ait değildir → çevrilir ("Tüm Std").
    private static var rows: [Row] {
        let allStd = AppLocale.t("purchase.compare.allStd")
        return [
            // 🔴 SAYILAR `TIER_GRANTS`E HİZALANDI (2026-08-22).
            //
            // Bu iki satır sunucunun FİİLEN verdiği Gold'dan sapıyordu ve
            // burası satın alma ekranı — yani yalanın en gürültülü yüzeyi.
            // Sunucudaki tek kaynak (`grant/tier-grant.config.ts` TIER_GRANTS):
            //   Basic 1.500 · Premium 4.000 · Pro 22.500 · Ultimate 225.000
            // ve DÖRT kademede de `monthly.gold === firstGrant.gold`.
            //
            // Eskiden "1K/10K/100K/10M" ve "200/2K/10K/1M" yazıyordu; ikinci
            // satır "2. ay ÇOK DAHA AZ" diye bir azalan-koli anlatıyordu ve o
            // anlatı config'te ARTIK YOK. Sapma yalnız Gold'daydı — teçhizat/
            // master satırları doğrudur, o yüzden onlara DOKUNULMADI.
            //
            // ⚠ Ultimate içeriği DONMUŞ bir Reader kararıdır (K1). Burada
            // içerik DEĞİŞMİYOR; metin, o kararın kodda yazılı hâline
            // hizalanıyor.
            Row(label: AppLocale.t("purchase.compare.firstDrop"),
                values: ["1.5K", "4K", "22.5K", "225K"], highlightLast: true),
            Row(label: AppLocale.t("purchase.compare.month2Gold"),
                values: ["1.5K", "4K", "22.5K", "225K"], highlightLast: false),
            Row(label: AppLocale.t("purchase.compare.firstGear"),
                values: ["1", allStd, "Paragon", "Paragon"], highlightLast: false),
            Row(label: AppLocale.t("purchase.compare.month2Gear"),
                values: ["—", allStd, allStd, "Paragon"], highlightLast: true),
            Row(label: AppLocale.t("purchase.compare.masters"),
                values: ["—", "1", "2", "4"], highlightLast: false),
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(AppLocale.t("purchase.subs.compare"))
                .foregroundStyle(Color.rdlSoluk)
                .rdlYazi(.bolum)

            VStack(spacing: 0) {
                // Başlık satırı — tier renkleri
                HStack(spacing: 0) {
                    Text("")
                        .frame(width: normalizeWidth(86), alignment: .leading)
                    ForEach(Array(Self.tiers.enumerated()), id: \.offset) { i, name in
                        Text(name)
                            .foregroundStyle(Self.tierColors[i])
                            .rdlYazi(.satir)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.vertical, normalizeHeight(8))

                ForEach(Array(Self.rows.enumerated()), id: \.offset) { rowIndex, row in
                    HStack(spacing: 0) {
                        Text(row.label)
                            .font(.inter(normalize(10), weight: .semibold))
                            .foregroundStyle(Color.rdlMetin.opacity(0.65))
                            .frame(width: normalizeWidth(86), alignment: .leading)

                        ForEach(Array(row.values.enumerated()), id: \.offset) { col, value in
                            Text(value)
                                .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .bold))
                                .foregroundStyle(
                                    row.highlightLast && col == 3
                                        ? Self.tierColors[3]
                                        : Color.rdlMetin.opacity(0.85)
                                )
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.vertical, normalizeHeight(6))
                    .background(
                        rowIndex.isMultiple(of: 2)
                            ? Color.rdlMetin.opacity(0.03)
                            : Color.clear
                    )
                }
            }
            .padding(.horizontal, normalizeWidth(8))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.rdlMetin.opacity(0.03))
                    // X60-F C1: opak taban (mevcut derinlik malzemesi) — yıldız bandı yarı saydam kartın içinden geçmesin.
                    .background(RoundedRectangle(cornerRadius: normalize(12)).fill(Color.rdlDerinlik.opacity(0.97)))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .strokeBorder(Color.rdlMetin.opacity(0.08), lineWidth: 1)
                    )
            )

            // Karar dili (as-built hüküm): emek KÜÇÜLTÜLMEZ, kapsam söylenir.
            // "Free players grind X" kıyası oyuncunun kendi yolunu aşağılıyordu.
            //
            // 2026-08-11: eski cümle "MAX'a tırmanış 316-640 gün" diyordu; o eşikler
            // signalLevel'in eşikleri (mission.progress.service.ts:8-9) ve signalLevel
            // LFA'ya HİÇ dokunmuyor — yani "MAX" bir rozet rengi. Satılmayan bir zirveyi
            // çıpa yapmak fiyat-uydurma sınıfına girer. Cümle, aboneliğin GERÇEKTEN
            // verdiği şeye ve GERÇEKTEN veremediği şeye indirildi.
            Text(AppLocale.t("purchase.compare.closing"))
                .font(.inter(normalize(10), weight: .medium))
                .foregroundStyle(Color.tierUltimate.opacity(0.9))
        }
        // Yatay padding EKLEME — SubscriptionsContent kartlarıyla aynı
        // seviyede durur, dış konteyner padler (çift-pad önlenir).
    }
}
