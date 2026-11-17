//
//  SicilKaidesi.swift
//  CryptoHighway
//
//  KAİDE — kazanım sicilinin tek hattı. Raf BOŞKEN BİLE hedefi gösterir.
//
//  ═══ NİYE KAİDE BOŞKEN DE DURUYOR ════════════════════════════════════════
//  "Zorluk satılamaz · sahte olamaz · GİZLENEMEZ" ([[user_zorluk_gece_bekcisi]]).
//  Bir hattı, oyuncu ona dokunana kadar SAKLAMAK, zorluğu gizlemektir: oyuncu
//  neyin peşinde olduğunu bilmeden yorulur. Bu yüzden kaide daima çizilir,
//  daima yanıktır ve KURALI üstünde yazılıdır. Boş kaide bir eksiklik değil
//  bir ADRESTİR.
//
//  ═══ ⚠ ALTIN NEREDE DURUR ════════════════════════════════════════════════
//  `Color.brandGold` bu yüzeyde İKİ yerde meşrudur:
//    (a) `kaideIsigi` — boş kaidenin HEDEF ışığı (statik, tek katman),
//    (b) `sicilRozeti` — KAZANILMIŞ satırın kanıt çipi.
//  Üçüncü bir yer YOKTUR. Sahip olunan ama kazanılmamış her şey `notrOzet`
//  içinde NÖTR görünür (`brandMuted`) ve o gövdede altın ARANMAZ —
//  nöbetin 2. yasası tam olarak bu iki gövdeyi karşılaştırır.
//
//  ═══ HAREKET ─ NE VAR, NE YOK ════════════════════════════════════════════
//  VAR : tek atışlık varış (`RDLMotion.reveal` + `staggerDelay`, tavan 6) —
//        yalnız opaklık + 6pt kayma. Kademe 6 × 0.035 = 210 ms; panelin
//        kendi 340 ms'inin İÇİNDE biter, yani iki animasyon değil TEK jest.
//  YOK : `repeatForever` yok, nefes yok, parıltı yok, `TimelineView` yok,
//        `Canvas` yok. Nefes alan kaide ölçülmedi ⇒ EKLENMEDİ
//        (ölçülmemiş maliyet eklenmez). Statik radyal gradyan aynı hedefi
//        gösterir ve her karede sıfır iş ister.
//  REDUCE MOTION: kayma SIFIRLANIR, opaklık kalır ve süre `RDLMotion.honest`
//        kapısında 120 ms'e iner. Kapalıyken oyuncu BOŞLUK değil, aynı rafı
//        anında yerinde görür.
//
import SwiftUI

struct SicilKaidesi: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let hat: SicilHatti
    let satirlar: [SicilSatiri]
    /// Boş kaidenin çıkış kapısı. Kapısız boş durum, çıkmaz sokaktır.
    let kapiyaGit: () -> Void
    let satiraDokun: (SicilSatiri) -> Void

    @Environment(\.accessibilityReduceMotion) private var azHareket
    @State private var varildi = false

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            baslikSatiri

            // ⚠ KANAL KURALI İKİ DALIN İÇİNDE (2026-09-12). Eskiden burada,
            //   iki daldan da ÖNCE basılıyordu; çıktı aynıydı ama BOŞ DURUM
            //   kendi SEBEBİNİ gövdesinde taşımıyordu ve altın standart
            //   nöbeti onu göremiyordu. Kopyalanmadı, TAŞINDI: aynı anda
            //   yalnız bir dal çizilir.
            if satirlar.isEmpty {
                kaideEmptyState
            } else {
                doluKaide
            }
        }
        .padding(normalizeWidth(12))
        .background(kaideZemini)
        .onAppear { varildi = true }
    }

    // MARK: - Başlık

    private var baslikSatiri: some View {
        HStack(spacing: normalizeWidth(8)) {
            Image(systemName: hat.glif)
                .font(.system(size: normalize(12), weight: .bold))
                .foregroundStyle(Color.rdlSolukIkincil)

            Text(SicilMetin.t(hat.adKey))
                .rdlYazi(.bolum)
                .foregroundStyle(Color.rdlMetin)

            Spacer(minLength: 0)

            if !satirlar.isEmpty {
                Text(SicilMetin.tf("sicil.count.format", satirlar.count))
                    .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .bold))
                    .foregroundStyle(Color.rdlSolukIkincil)
            }
        }
    }

    // MARK: - Zemin + hedef ışığı

    /// Kaide zemini. Işık STATİKTİR: bir kez birleştirilir, kare başına iş
    /// istemez. Hedefi göstermek için hareket gerekmiyor.
    private var kaideZemini: some View {
        ZStack {
            RoundedRectangle(cornerRadius: normalize(8))
                .fill(Color.rdlGirdi)
            if satirlar.isEmpty {
                kaideIsigi
            }
            RoundedRectangle(cornerRadius: normalize(8))
                .stroke(
                    satirlar.isEmpty
                        ? Color.brandGold.opacity(0.30)
                        : Color.rdlSolukIkincil.opacity(0.16),
                    lineWidth: 1
                )
        }
    }

    /// BOŞ KAİDENİN SPOT IŞIĞI — altın, statik, tek katman.
    private var kaideIsigi: some View {
        RoundedRectangle(cornerRadius: normalize(8))
            .fill(
                RadialGradient(
                    colors: [Color.brandGold.opacity(0.13), Color.clear],
                    center: .top,
                    startRadius: 0,
                    endRadius: normalizeWidth(150)
                )
            )
    }

    // MARK: - Boş kaide (altın standart: glif + başlık + sebep + kapı)

    private var kaideEmptyState: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "circle.dashed")
                    .font(.system(size: normalize(14), weight: .semibold))
                    .foregroundStyle(Color.rdlAltinMetin.opacity(0.75))

                Text(SicilMetin.t(hat.bosBaslikKey))
                    .rdlYazi(.bolum)
                    .foregroundStyle(Color.rdlMetin)
            }

            // SEBEP — boşluk bir olgudur; sebebi oyuncunun bilmediği şeydir.
            // Bu kanalın kuralı: raf boşken bile hedef YAZILIDIR.
            Text(SicilMetin.t(hat.kuralKey))
                .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.62))
                .fixedSize(horizontal: false, vertical: true)

            // ⚠ `sicil.empty.shelfFree` BURADA BASILMAZ. O cümlenin
            //   kapsamı RAFTIR, kaide değil — kaide başına basılınca üç boş
            //   kaidede ÜÇ KEZ okunuyordu (ölçüm: karne/probe/sicil.png,
            //   2026-09-12). Kapsamı raf olan cümle rafın altında, bir kez.

            Button {
                hapticFeedback()
                kapiyaGit()
            } label: {
                Text(SicilMetin.t(hat.kapiKey))
                    .rdlYazi(.bolum)
                    .foregroundStyle(Color.rdlVurgu)
                    .padding(.horizontal, normalizeWidth(12))
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
            .buttonStyle(ScaleButtonStyle())
            .accessibilityAddTraits(.isButton)
            .accessibilityLabel(SicilMetin.t(hat.kapiKey))
        }
    }

    // MARK: - Dolu kaide

    private var doluKaide: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            // Kanal kuralı dolu kaidede de yazılıdır — kural kazanınca
            // kaybolmaz, ne olduğunu anlatmaya devam eder.
            Text(SicilMetin.t(hat.kuralKey))
                .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.62))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, normalizeHeight(2))

            ForEach(Array(satirlar.enumerated()), id: \.element.id) { indeks, satir in
                Button {
                    hapticFeedback()
                    satiraDokun(satir)
                } label: {
                    sicilRozeti(satir)
                }
                .buttonStyle(ScaleButtonStyle())
                .accessibilityAddTraits(.isButton)
                .accessibilityLabel(erisimEtiketi(satir))
                .opacity(varildi ? 1 : 0)
                .offset(y: azHareket ? 0 : (varildi ? 0 : 6))
                .animation(
                    RDLMotion.honest(RDLMotion.reveal.delay(RDLMotion.staggerDelay(indeks))),
                    value: varildi
                )
            }
        }
    }

    /// KAZANILMIŞ SATIRIN KANIT ÇİPİ — altın burada meşrudur.
    /// Yaldız (25 zincir) ayrı bir işaret değil, aynı kanıtın kalınlaşmış
    /// hâlidir: kenar çizgisi kalınlaşır, yeni bir renk GİRMEZ.
    private func sicilRozeti(_ satir: SicilSatiri) -> some View {
        HStack(spacing: normalizeWidth(8)) {
            Circle()
                .fill(Color.brandGold)
                .frame(width: normalizeWidth(6), height: normalizeWidth(6))

            VStack(alignment: .leading, spacing: 2) {
                // i18n:[K] 2026-09-10 — SUNUCUNUN CÜMLESİ — kaideye düşen kaydın kendi adı, istemci üretmez.
                Text(satir.ad)
                    .font(.inter(normalize(13), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                    .lineLimit(1)

                if let etiket = satir.kaynakEtiketi {
                    Text(etiket)
                        .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .medium))
                        .foregroundStyle(Color.rdlAltinMetin.opacity(0.85))
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 0)

            if satir.yaldizli {
                Text(SicilMetin.t("sicil.gild.title"))
                    .rdlYazi(.bolum)
                    .foregroundStyle(Color.rdlAltinMetin)
                    .padding(.horizontal, normalizeWidth(6))
                    .padding(.vertical, normalizeHeight(2))
                    .background(
                        Capsule().stroke(Color.brandGold.opacity(0.7), lineWidth: 1)
                    )
                    .skTekSatir()
            }
        }
        .padding(.horizontal, normalizeWidth(8))
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalize(8))
                .fill(Color.brandGold.opacity(0.07))
        )
        .contentShape(Rectangle())
    }

    private func erisimEtiketi(_ satir: SicilSatiri) -> String {
        var parcalar = [satir.ad, SicilMetin.t(satir.hat.adKey)]
        if let etiket = satir.kaynakEtiketi { parcalar.append(etiket) }
        if satir.yaldizli { parcalar.append(SicilMetin.t("sicil.gild.title")) }
        return parcalar.joined(separator: ", ")
    }
}

// MARK: - Nötr özet (sahip olunan ama KAZANILMAMIŞ)

/// SAHİP OLMAK ≠ KAZANMAK. Bu şerit rafın altında durur ve envanterin geri
/// kalanını NÖTR dille sayar: altın yok, çip yok, kenar yok. Kazanılan ile
/// satın alınan aynı görsel dili paylaşmaz — ayrımı ANLATAN bir cümle değil,
/// GÖSTEREN iki ayrı gövde vardır.
struct SicilNotrOzet: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let adet: Int

    var body: some View {
        notrOzet
    }

    private var notrOzet: some View {
        HStack(spacing: normalizeWidth(8)) {
            Image(systemName: "square.stack")
                .font(.system(size: normalize(11), weight: .semibold))
                .foregroundStyle(Color.brandMuted)

            Text(SicilMetin.tf("sicil.neutral.count", adet))
                .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .bold))
                .foregroundStyle(Color.brandMuted)

            Text(SicilMetin.t("sicil.neutral.rule"))
                .font(.inter(normalize(11), weight: .regular))
                .foregroundStyle(Color.brandMuted.opacity(0.75))
                .lineLimit(1)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, normalizeWidth(12))
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalize(8))
                .fill(Color.rdlGirdi.opacity(0.6))
        )
    }
}
