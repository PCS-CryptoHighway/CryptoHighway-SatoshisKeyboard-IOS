//
//  ZincirSahnesi.swift
//  CryptoHighway
//
//  ZİNCİR SAHNESİ — ekipman sayfasının GÖRSEL nizamı (2026-09-15 · 21.210)
//  ======================================================================
//
//  ═══ REFERANS READER'DAN GELDİ ═══════════════════════════════════════════
//  *"oyuna dair hiçbir yerde gerçek authenticity göremiyorum. SADECE VIP
//  MEMBERSHIP sayfasında bir görsel authenticity hâkim."*
//  *"ben GÖRSELDEN bahsediyorum, yazılardan ya da işlevden değil."*
//  *"en azından ANATOMİK OLARAK NİZAMİ duruyor, bozuk değil."*
//
//  ⇒ Ölçüt yazı değil, işlev değil: **GÖRSEL NİZAM.**
//
//  ═══ VIP'İN NİZAMI — kareden okundu (`karne/probe/vip.png`) ══════════════
//  Her şey TEK BİR DİKEY EKSENDE dizilir ve üst üste binen üç katman
//  derinlik kurar:
//
//      katman 1  ZEMİN     yıldız alanı → ekran bir DÜNYAYLA açılır
//      katman 2  IŞIK      radial hale → merkezi ısıtır, göz oraya düşer
//      katman 3  NESNE     taç → oyulmuş çerçeve → TAŞ KAİDE
//                          ↑ hepsi aynı eksende, ortalanmış
//      altında   KAZINMIŞ METİN (çift-katman inset) → mertebe TAŞA oyulu
//      sonra     RİTMİK LİSTE → her basamak AYNI yapıda, sola hizalı
//
//  Ekipman sayfasında bunların HİÇBİRİ yoktu:
//    · zemin yok (düz renk), ışık yok, kaide yok, kazıma yok
//    · eksen YOK: başlık ortalı, kartlar sola yaslı, skor kutuları solda,
//      MR sağda — göz her blokta yeni bir hizaya atlıyordu
//    · derinlik yok: her şey aynı düzlemde, tek katman
//
//  ═══ BU DOSYA NE YAPAR ═══════════════════════════════════════════════════
//  Aynı üç katmanı ekipmana kurar ve oyuncunun ÜÇ PARÇASINI sahneye koyar.
//  Yeni görsel dil İCAT EDİLMEDİ — VIP'in kanıtlanmış dağarcığı çağrıldı:
//  `StarfieldBackdrop` · radial hale · `ThronePlinth` · `TierFrameView`
//  · kazınmış çift-metin. Kütüphane numuneden SONRA doğar; bu numunedir.
//
//  ═══ HAREKET ════════════════════════════════════════════════════════════
//  TEK ATIŞ, VIP'in birebir aynısı: `spring(0.55, 0.6)` ile `sahneIn`.
//  `repeatForever` YOK · parçacık YOK · ikinci bir jest YOK.
//

import SwiftUI

struct ZincirSahnesi: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    /// Yuva sırasına göre kuşanılan parçalar (boş yuva `nil`).
    let yuvalar: [(kademe: ItemTier, ad: String, kod: String)?]

    @State private var sahneIn: CGFloat = 0.78

    private var durus: ZincirDurusu {
        ZincirCekirdegi.oku(
            yuvalar: yuvalar.map { $0.map { (kademe: $0.kademe, ad: $0.ad) } },
            yuvaSayisi: yuvalar.count
        )
    }

    /// Sahnenin aksanı DURUŞTAN gelir: zincir hangi kademede duruyorsa
    /// dünyanın sıcaklığı odur. Çıplakken soğuk-ama-senin (VIP'in sönük
    /// taht hâliyle aynı kural).
    private var aksan: Color {
        switch durus {
        case .ciplak: return Color.brandMuted
        case .duruyor(let k, _): return k.frameBorderColor
        }
    }

    private var yanik: Bool {
        if case .duruyor = durus { return true }
        return false
    }

    var body: some View {
        ZStack {
            // ── KATMAN 1 · ZEMİN — ekran bir dünyayla açılır ──────────────
            StarfieldBackdrop(starCount: 40, height: normalizeHeight(208), accent: aksan)

            // ── KATMAN 2 · IŞIK — merkez ısınır, göz oraya düşer ──────────
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            aksan.opacity(yanik ? 0.26 : 0.05),
                            aksan.opacity(yanik ? 0.07 : 0.02),
                            .clear,
                        ],
                        center: .center, startRadius: 0, endRadius: normalize(112)
                    )
                )
                .frame(width: normalize(224), height: normalize(224))
                .scaleEffect(0.86 + 0.14 * sahneIn)
                .offset(y: -normalizeHeight(16))
                .allowsHitTesting(false)

            // ── KATMAN 3 · NESNE — hepsi TEK EKSENDE ─────────────────────
            VStack(spacing: normalizeHeight(6)) {
                // Nişan: zincir halkası. VIP'te taç, burada ZİNCİR — sayfanın
                // kendi tezi ("sharper chains"), ödünç bir simge değil.
                Image(systemName: "link")
                    .font(.glifOlcekli(normalize(18), relativeTo: .title3, weight: .black))
                    .foregroundStyle(yanik ? aksan : aksan.opacity(0.3))
                    .shadow(color: aksan.opacity(yanik ? 0.7 : 0), radius: normalize(10))
                    .scaleEffect(0.7 + 0.3 * sahneIn)

                // Üç parça TAŞ KAİDENİN üstünde durur — "kuşanılmış".
                ZStack(alignment: .bottom) {
                    ThronePlinth()
                        .fill(
                            LinearGradient(
                                colors: [Color.rdlDerinlik.opacity(0.92), aksan.opacity(0.16)],
                                startPoint: .bottom, endPoint: .top
                            )
                        )
                        .overlay(
                            ThronePlinth().stroke(aksan.opacity(yanik ? 0.45 : 0.2), lineWidth: 1)
                        )
                        .frame(width: normalize(192), height: normalize(48))
                        .offset(y: normalize(20))

                    HStack(spacing: normalizeWidth(8)) {
                        ForEach(Array(yuvalar.enumerated()), id: \.offset) { sira, yuva in
                            parca(yuva)
                                // Ortadaki parça ÖNDE ve büyük: üç eşit kutu
                                // bir sıra yapar, kademeli üçlü bir SAHNE yapar.
                                .scaleEffect(sira == 1 ? 1.0 : 0.84)
                                .offset(y: sira == 1 ? -normalize(6) : 0)
                                .zIndex(sira == 1 ? 1 : 0)
                        }
                    }
                    .scaleEffect(sahneIn)
                }
                .padding(.top, normalize(2))

                // ── KAZINMIŞ MERTEBE — taşa oyulmuş çift-metin ───────────
                Text(baslikSatiri)
                    .rdlYazi(.satir)
                    .foregroundStyle(aksan.opacity(0.85))
                    .padding(.top, normalize(6))

                kazinmis(mertebeSatiri, size: 18)

                Text(altSatir)
                    .rdlYazi(.mantra)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(24))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(sesliOkuma)
        .onAppear {
            // 🔴 İLK HÂLİM VIP'İN HAM SÜRESİNİ KOPYALADI ve dört nöbet birden
            //    yandı. Yani "authenticity" diye eklediğim yüzey, tam da
            //    şikâyet edilen şekilde YABANCI DOĞDU: kendi süresini,
            //    kendi puntosunu, kendi boşluğunu icat etti.
            //    Mandal yükseltilmedi; BİLEŞEN kanona çekildi.
            withAnimation(RDLMotion.honest(RDLMotion.panel)) { sahneIn = 1 }
        }
    }

    // MARK: - Parçalar

    @ViewBuilder
    private func parca(_ yuva: (kademe: ItemTier, ad: String, kod: String)?) -> some View {
        if let yuva {
            TierFrameView(
                tier: yuva.kademe,
                size: .medium,
                motif: TierFrameMotif.forItemCode(yuva.kod)
            ) {
                ItemIcon(itemCode: yuva.kod, imageUrl: nil, tier: yuva.kademe)
            }
        } else {
            // BOŞ HALKA — kesik çizgi. Sessiz kalmaz: zincirdeki DELİKTİR.
            RoundedRectangle(cornerRadius: normalize(8))
                .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [5]))
                .foregroundStyle(Color.brandMuted.opacity(0.35))
                .frame(width: normalize(56), height: normalize(56))
        }
    }

    /// Taşa oyulmuş metin — alt-ofset koyu gölge + üst ana katman.
    /// Kaynak: `VIPStatusView.engravedText` (AYNEN; yeni bir derinlik dili
    /// icat etmek, tam da kaçındığımız şey olurdu).
    private func kazinmis(_ text: String, size: CGFloat) -> some View {
        ZStack {
            Text(text)
                .foregroundStyle(Color.rdlKazima(0.55))
                .offset(y: 1)
            Text(text)
                .foregroundStyle(Color.rdlMetin)
        }
        .font(.interOlcekli(normalize(size), relativeTo: .title3, weight: .bold))
        .tracking(2)
    }

    // MARK: - Metin

    private var baslikSatiri: String {
        switch durus {
        case .ciplak: return ZincirMetin.t("chain.bare.title")
        case .duruyor: return ZincirMetin.t("chain.stands")
        }
    }

    private var mertebeSatiri: String {
        switch durus {
        case .ciplak: return ZincirMetin.t("chain.locked")
        case .duruyor(let k, _): return k.rawValue.replacingOccurrences(of: "_", with: " ")
        }
    }

    private var altSatir: String {
        switch durus {
        case .ciplak: return ZincirMetin.t("chain.bare.note")
        case .duruyor(_, let zayif): return ZincirMetin.tf("chain.weakest", zayif)
        }
    }

    private var sesliOkuma: String {
        switch durus {
        case .ciplak(let bos):
            return ZincirMetin.tf("chain.a11y.bare", bos)
        case .duruyor(let k, let zayif):
            return ZincirMetin.tf("chain.a11y.stands",
                                  k.rawValue.replacingOccurrences(of: "_", with: " "), zayif)
        }
    }
}
