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
//  ═══ PERDEYİ PARMAK AÇAR, SAAT DEĞİL ═════════════════════════════════════
//  İ1 sentezinin ③. boşluğu: bu oyunda ödülü açan el DAİMA SAATTİ. Bu perde
//  yalnız oyuncunun dokunuşuyla açılır ve içinde HİÇBİR zamanlayıcı yoktur
//  (`asyncAfter` nöbetle yasak). Oyuncu kendi kazandığının seyircisi değil,
//  okuyucusudur.
//
//  ═══ ⚠ CÜMLEYİ SUNUCU KURAR ══════════════════════════════════════════════
//  `kaynakEtiketi` sunucunun `sourceLabel` alanıdır ve OLDUĞU GİBİ basılır.
//  İstemci burada etiket ÜRETMEZ, birleştirmez, güzelleştirmez. Etiket
//  yoksa yerine bir cümle UYDURULMAZ — eksikliğin kendisi yazılır.
//  KAYIT satırı (`KokenKanali.sicilSatiri`) bir etiket DEĞİL, kanalın kendi
//  doktrin cümlesidir; envanter sahnesiyle aynı cümle, tek kaynaktan.
//
//  ═══ ETİKET METİN DEĞİL KAPI OLUR ════════════════════════════════════════
//  İ1 `envanter-kullanimi` hükmü: "kökene dokununca oyuncu o alt sisteme
//  gider" — reklam panosu tam burada doğar. Kapı haritası TEK YERDE
//  (`KokenKapisi.yurut`); bu perde rota BİLMEZ, yalnız kendisine verilen
//  kapıyı yürütür. Kapı `.yok` ise (etkinlik: on bin koltuk, kapıda bir kez)
//  düğme ÇİZİLMEZ — kapalı kapıya düğme koymak ölü varıştır; yerine kapının
//  arkada kaldığı yazılır.
//
//  ═══ HAREKET ─ SIFIR ═════════════════════════════════════════════════════
//  Bu perdenin İÇİNDE animasyon YOKTUR. Tek hareket sistemin kendi sheet
//  sunumudur. Sebep: perde zaten bir varış; içine ikinci bir varış koymak
//  aynı jesti iki kez çalmaktır (RDL yasası 2) ve ölçülmemiş bir maliyettir
//  (taban: `karne/perf-taban-2026-08-22/OLCUM.md` — KAPI-1 kırmızı, itilen
//  ekranlar için örnek yok).
//
import SwiftUI

struct SicilDetaySheet: View {
    // Ölçekli tipografi ORTAM OKUMASI ister; okunmazsa punto DONAR.
    @Environment(\.dynamicTypeSize) private var dinamikTip

    let satir: SicilSatiri
    /// Kanalın kapısı — `nil` ise kapı arkada kalmıştır ve düğme çizilmez.
    let kapiyaGit: (() -> Void)?
    let kapat: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(16)) {
            baslik

            alan(
                etiket: SicilMetin.t("sicil.detail.proof"),
                deger: SicilMetin.t(satir.hat.adKey),
                kanit: true
            )

            alan(
                etiket: SicilMetin.t("sicil.detail.record"),
                deger: satir.hat.kanal.sicilSatiri,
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

            kapiBlogu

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
                    .font(.monoOlcekli(normalize(11), relativeTo: .caption, weight: .black))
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
                .font(.inter(normalize(20), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .fixedSize(horizontal: false, vertical: true)

            Text(SicilMetin.t("sicil.detail.subtitle"))
                .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .regular))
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

    /// KANALIN KAPISI — açıksa düğme (≥44pt, VoiceOver'a DÜĞME), kapalıysa
    /// kapının arkada kaldığı cümle. Üçüncü hâl yok: kapalı kapıya düğme
    /// konmaz, açık kapı cümleyle geçiştirilmez.
    @ViewBuilder
    private var kapiBlogu: some View {
        if let kapiyaGit {
            Button {
                hapticFeedback()
                kapiyaGit()
            } label: {
                HStack(spacing: normalizeWidth(8)) {
                    Image(systemName: satir.hat.glif)
                        .font(.glifOlcekli(normalize(11), relativeTo: .caption, weight: .bold))
                    Text(SicilMetin.t(satir.hat.kapiKey))
                        .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                        .tracking(1.2)
                }
                .foregroundStyle(Color.brand)
                .padding(.horizontal, normalizeWidth(14))
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .stroke(Color.brand.opacity(0.35), lineWidth: 1)
                )
            }
            .buttonStyle(ScaleButtonStyle())
            .accessibilityAddTraits(.isButton)
            .accessibilityLabel(SicilMetin.t(satir.hat.kapiKey))
            .accessibilityHint(satir.hat.kanal.sesliIpucu)
        } else {
            Text(SicilMetin.t("sicil.detail.closed"))
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.62))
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
