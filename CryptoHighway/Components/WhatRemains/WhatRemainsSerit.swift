//
//  WhatRemainsSerit.swift
//  CryptoHighway
//
//  WHAT REMAINS — üçüncü ritim, GÜN DEFTERİ'nin KALICI katmanında (21.9).
//
//  ═══ NİYE AYRI EKRAN DEĞİL ════════════════════════════════════════════════
//  İçerik paketinin kendi kararı: *"Gün defteri zaten 'dört saat döner, biri
//  dönmez' diyen yüzeydir. Dönmeyen saati AYRI bir ekrana taşımak aynı
//  gerçeği iki yerde anlatırdı."* Bu şerit o yüzden KALICI bölümünün içinde
//  yaşar; yeni ekran açmaz, yeni dokunuş istemez.
//
//  ═══ NE ANLATIR ═══════════════════════════════════════════════════════════
//  Oyunun iki ritmi de sıfırlanıyor: günlük zincir gece yarısı 1'e döner,
//  haftalık ray başa sarar. Ömür boyu biriken sayaçlar hiçbir yüzeyde ADIYLA
//  görünmüyordu ve üstünde ödeyen hiçbir düğüm yoktu — emek birikiyor,
//  karşılığı söylenmiyordu. Bu şerit o boşluğu kapatır:
//    · WHAT IT HOLDS — dört ömür boyu sayaç, hiçbiri sıfırlanmaz.
//    · WHAT IT PAYS  — basamaklar; ulaşılan basamak GERÇEKTEN ödeyen bir
//                      düğümdür (`POST /ledger/claim`, ödeme idempotent).
//
//  ═══ EŞİK VE ÖDÜL SUNUCUNUN ══════════════════════════════════════════════
//  Ad · cümle · eşik · ödül miktarı SUNUCU KATALOGUNDAN gelir. İstemci
//  hiçbirini kendi tablosundan basmaz; "ulaşıldı" hükmü de sunucunundur.
//  İki yerde yazılan bir eşik bir gün ayrışır ve o gün hangisinin yalan
//  söylediği görünmez.
//
//  ═══ SATILMAZ ═════════════════════════════════════════════════════════════
//  Basamak atlatan bir ürün YOK, rastgelelik YOK, kıtlık YOK. Her basamak
//  yalnız OYNANIŞLA ölçülen bir sayacın üstündedir. Misafir hesapta sayaç
//  İŞLER ama ödül bağlı hesap ister — ve bu ÖNCEDEN söylenir, düğmeye
//  bastıktan sonra değil.
//
//  ═══ HAREKET ══════════════════════════════════════════════════════════════
//  Tek atış varış (`RDLMotion.reveal` + kademe), Reduce Motion'da kayma
//  sıfır. Yeni maliyet sınıfı yok — aynı satır `HighWaterHall` ·
//  `DayLedgerView` · `RecordHallView` içinde canlıda koşuyor.
//
import SwiftUI

struct WhatRemainsSerit: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @ObservedObject private var vm = WhatRemainsViewModel.shared

    @Environment(\.accessibilityReduceMotion) private var azHareket
    @State private var varildi = false

    private var durum: LedgerDurum? { vm.durum }

    /// Sayaçların HEPSİ sıfırsa üçüncü saat henüz işlememiştir.
    private var bosMu: Bool {
        guard let d = durum else { return true }
        return d.sayaclar.allSatisfy { (Int($0.deger) ?? 0) == 0 }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(WhatRemainsMetin.t("whatRemains.title"))
                .rdlYazi(.bolum)
                .foregroundStyle(Color.rdlAltinMetin)

            if durum == nil {
                // Okuma düşmüşse SEBEBİ söylenir; "hiç basamak yok" DENMEZ.
                if let hata = vm.hataMesaji {
                    Text(hata)
                        .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else if bosMu {
                Text(WhatRemainsMetin.t("whatRemains.empty"))
                    .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
                    .foregroundStyle(Color.rdlSoluk)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                sayaclarBolumu
                basamaklarBolumu
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            varildi = true
            vm.okuIfStale()
        }
    }

    // MARK: - WHAT IT HOLDS

    private var sayaclarBolumu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(WhatRemainsMetin.t("whatRemains.section.counters"))
                .rdlYazi(.bolum)
                .foregroundStyle(Color.rdlSoluk)

            ForEach(Array((durum?.sayaclar ?? []).enumerated()), id: \.element.id) { indeks, s in
                HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                    Text(WhatRemainsMetin.t("whatRemains.counter." + s.kod))
                        .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .medium))
                        .foregroundStyle(Color.rdlMetin.opacity(0.8))
                    Spacer(minLength: normalizeWidth(6))
                    // FACT SAYI KISALTILMAZ — sunucunun dizesi olduğu gibi.
                    Text(verbatim: s.deger)
                        .font(.monoOlcekli(normalize(12), relativeTo: .footnote, weight: .black))
                        .foregroundStyle(Color.rdlAltinMetin)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel(WhatRemainsMetin.cogul("whatRemains.a11y.counter." + s.kod, s.deger, Int(s.deger.filter(\.isNumber)) ?? 0))
                .opacity(varildi ? 1 : 0)
                .offset(y: azHareket ? 0 : (varildi ? 0 : 6))
                .animation(
                    RDLMotion.honest(RDLMotion.reveal.delay(RDLMotion.staggerDelay(indeks))),
                    value: varildi)
            }
        }
    }

    // MARK: - WHAT IT PAYS

    private var basamaklarBolumu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(WhatRemainsMetin.t("whatRemains.section.rungs"))
                .rdlYazi(.bolum)
                .foregroundStyle(Color.rdlSoluk)
                .padding(.top, normalizeHeight(4))

            ForEach(Array((durum?.katalog.basamaklar ?? []).enumerated()), id: \.element.id) { indeks, k in
                basamakSatiri(k, hal: durum?.basamaklar.first { $0.kod == k.kod })
                    .opacity(varildi ? 1 : 0)
                    .offset(y: azHareket ? 0 : (varildi ? 0 : 6))
                    .animation(
                        RDLMotion.honest(RDLMotion.reveal.delay(RDLMotion.staggerDelay(indeks))),
                        value: varildi)
            }
        }
    }

    private func basamakSatiri(_ k: LedgerKatalogBasamak, hal: LedgerBasamak?) -> some View {
        let ulasildi = hal?.ulasildi ?? false
        let toplandi = hal?.toplandi ?? false
        let uygun = durum?.odulUygun ?? true
        return VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                // Ad SUNUCUNUN — istemci tablosunda kopyası YOK.
                Text(verbatim: k.adEn)
                    .rdlYazi(.ad)
                    .foregroundStyle(ulasildi ? Color.brandGold : Color.rdlSoluk)
                Spacer(minLength: normalizeWidth(6))
                Text(verbatim: "\(k.esik)")
                    .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
            }
            // iOS Blok 163 — BASAMAK_SATIRI a11y'si (içerik paketi
            // `sifirlanmayan-defter`): VoiceOver adı ve çıplak eşik sayısını
            // ayrı okuyordu ("250"); şimdi tek öğe "Rung …. Reached at 250
            // chains." (EN tekil/çoğul stringsdict, Blok 156). Görünen metin aynı.
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(WhatRemainsMetin.cogul("whatRemains.a11y.rung", k.adEn, "\(k.esik)", k.esik))

            // 🔴 CÜMLE SUNUCUNUN. iOS tablosunda İKİNCİ bir kopyası vardı ve
            // `kirilma_karti_guard` onu yakaladı; kopya SÖKÜLDÜ. İki yerde
            // yazılan bir cümle bir gün ayrışır ve o gün hangisinin yalan
            // söylediği görünmez.
            Text(verbatim: AppLocale.code.hasPrefix("tr") ? k.satirTr : k.satirEn)
                .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.rdlSoluk)
                .fixedSize(horizontal: false, vertical: true)

            if toplandi {
                Text(WhatRemainsMetin.t("whatRemains.state.taken"))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlAltinMetin.opacity(0.7))
            } else if !ulasildi {
                Text(WhatRemainsMetin.t("whatRemains.state.locked"))
                    .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
            } else if !uygun {
                // 🔴 ÖNCEDEN SÖYLENİR: misafir hesapta sayaç işler ama ödül
                // bağlı hesap ister. Emek harcandıktan SONRA söylemek, hiç
                // söylememenin pahalı biçimidir.
                Text(WhatRemainsMetin.t("whatRemains.state.guest"))
                    .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .fixedSize(horizontal: false, vertical: true)
            } else if vm.toplanan == k.kod {
                // 🔴 SESSİZ KAPI YOK: toplama sürerken düğme kapanmaz, satır
                // kendi HÂLİNİ söyler. Kapalı ama sebepsiz bir düğme, ölü
                // dokunuşla aynı şeydir (`olu_tap_guard` bunu yakaladı).
                Text(WhatRemainsMetin.t("whatRemains.state.taking"))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .frame(minHeight: normalizeHeight(44), alignment: .leading)
            } else {
                Button {
                    hapticFeedback()
                    vm.topla(k.kod)
                } label: {
                    Text(WhatRemainsMetin.t("whatRemains.claim.cta"))
                        .rdlYazi(.eylem)
                        .foregroundStyle(Color.rdlMetin)
                        .frame(minHeight: normalizeHeight(44))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(WhatRemainsMetin.tf("whatRemains.a11y.claim", "\(k.odulGold)"))
                // HATA YERİNDE — ret bu basamağın tuşunun hemen altında.
                if vm.hataBasamagi == k.kod, let hata = vm.hataMesaji {
                    Text(hata)
                        .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                        .foregroundStyle(Color.rdlZararCH)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .accessibilityElement(children: .contain)
    }
}
