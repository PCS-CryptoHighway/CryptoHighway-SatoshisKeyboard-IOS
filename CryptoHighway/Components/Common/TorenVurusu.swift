//
//  TorenVurusu.swift
//  CryptoHighway
//
//  OYUNUN İLK ÇOK-VURUŞLU TÖRENİ (2026-09-14 · indeks:21.195 · 21.197)
//  ====================================================================
//
//  ÖLÇÜM ÖNCE: depoda 0 (sıfır) `KeyframeAnimator` ve 0 `PhaseAnimator`
//  vardı. 518 hareket çağrısının tamamı TEK bir A→B geçişiydi. Bir şeyin
//  "iki vuruşu" olması istendiğinde 48 ayrı yerde `asyncAfter` ile ELLE
//  kuruluyordu — ritim kodun değil ZAMANLAYICININ içindeydi:
//    · iki vuruş birbirini tanımıyor (hızlı tekrarda ilki ikinciyi söndürür;
//      `PrimaryCTAStyle` bu kusuru kendi başına `hideWorkItem` ile yamadı),
//    · Reduce Motion kapısı `asyncAfter`ı GÖRMEZ — kapatılan hareket yine
//      zamanlayıcıyla geliyordu,
//    · ve her yeni "ikinci vuruş" zaman alfabesine yeni bir harf ekliyordu
//      (46 süre + 69 gecikme; 0.3 ve 0.30 aynı anda yaşıyordu).
//
//  BU DOSYA YENİ SAYI İCAT ETMEZ. Tören üç vuruştur ve üçü de RDLMotion'da
//  ZATEN yaşayan harflerdir:
//        ① ÇARPMA  0.08  (tapIn)   olayın kendisi — sert giriş
//        ② TUTUŞ   0.22  (reveal)  gözün yakaladığı an — tepede durma
//        ③ OTURUŞ  0.14  (state)   olayın bitmesi — sakinleşme
//        toplam    0.44  ≈ arrive (0.45) → tören UZUN değil TEK jesttir.
//
//  MAXIMINIMALIST SINIR (ölçülmemiş maliyet eklenmez):
//    · TEK ATIŞ — `repeatForever` YOK, `TimelineView` YOK, `Canvas` YOK.
//    · İki GPU modifier'ı: `scaleEffect` + bir `stroke` opaklığı. Parçacık,
//      blur, gölge, gradyan EKLENMEZ — durağan hâlde maliyet SIFIRDIR
//      (tetik değişmedikçe hiçbir kare çizilmez).
//
//  ÜÇ DUYU: bu dosya yalnız GÖZ'ü taşır. Kulak ve dokunuş çağrı yerinde,
//  AYNI KOŞULDAN doğar (bkz. LFAViewModel.equipItem/unequipItem).
//

import SwiftUI

/// Törenin tek karesi — üç vuruş boyunca değişen iki nicelik.
struct TorenKaresi: Equatable {
    var olcek: CGFloat = 1.0
    var halka: CGFloat = 0.0
}

private struct TorenVurusuModifier<Tetik: Equatable>: ViewModifier {
    let tetik: Tetik
    let vurgu: Color
    let kose: CGFloat

    /// ② Sistem "Hareketi Azalt" — YOL ALAN (travel) vuruş susar, RENK kalır.
    ///   `RDLMotion.honest(_:travel:)` ile aynı ayrım; keyframe'in `Animation`
    ///   parametresi olmadığı için kapı burada ELDE kurulur.
    @Environment(\.accessibilityReduceMotion) private var azalt

    func body(content: Content) -> some View {
        // ① Oyuncunun kendi düğmesi her şeyin önündedir — kapalıysa tören YOK.
        //    (`honest`ın birinci sorusu; sıra ÖNEMLİ.) Kapı kare DEĞERİNİ
        //    susturur, `content`i dallandırmaz: Blok 384 · KARAR 119 O1 (rol
        //    kuralı). Eski hâl `if !motionOn { content } else { content… }`
        //    idi; ayar değişince sarılan kart YENİ kimlikle kuruluyordu.
        //    Kapalıyken ölçek 1, halka 0 — görünen tören yok.
        // Kapı DEĞERLERİ kapanıştan önce okunur — keyframe gövdesi
        // Sendable bir kapanıştır ve @Environment'a oradan bakılamaz.
        let acik = EffectsSettings.motionOn
        let yolAlsin = !azalt
        content.keyframeAnimator(
            initialValue: TorenKaresi(),
            trigger: tetik
        ) { govde, kare in
            govde
                .scaleEffect(acik && yolAlsin ? kare.olcek : 1.0)
                .overlay {
                    RoundedRectangle(cornerRadius: kose)
                        .stroke(vurgu, lineWidth: 1.5)
                        .opacity(acik ? kare.halka : 0)
                        .allowsHitTesting(false)
                }
        } keyframes: { _ in
            // ÖLÇEK — çarpma yukarı, oturuş geri. Yol alan vuruş budur.
            KeyframeTrack(\.olcek) {
                CubicKeyframe(1.04, duration: RDLMotion.vurusCarpma)
                CubicKeyframe(1.04, duration: RDLMotion.vurusTutus)
                CubicKeyframe(1.00, duration: RDLMotion.vurusOturus)
            }
            // HALKA — kademenin kendi rengi yuvanın kenarında yanar ve söner.
            // Renk olayı: Reduce Motion'da AYNEN kalır (HIG ayrımı).
            KeyframeTrack(\.halka) {
                LinearKeyframe(1.0, duration: RDLMotion.vurusCarpma)
                LinearKeyframe(1.0, duration: RDLMotion.vurusTutus)
                LinearKeyframe(0.0, duration: RDLMotion.vurusOturus)
            }
        }
    }
}

extension View {
    /// TEK ATIŞLIK ÜÇ VURUŞLU TÖREN — `tetik` her değiştiğinde bir kez oynar.
    ///
    /// - Parameters:
    ///   - tetik: yalnız GERÇEK olay değiştirmeli. Veri yüklenmesi (nil → değer)
    ///     bir olay DEĞİLDİR; yoksa ekran her açılışta kutlama yapar ve
    ///     kutlama anlamını kaybeder. Çağrı yeri damga/sayaç kullanır.
    ///   - vurgu: olayın KENDİ rengi (kademe rengi gibi) — sabit marka rengi
    ///     değil; tören neyin olduğunu renkle de söyler.
    ///   - kose: halkanın yuvaya oturması için kap yarıçapı.
    func torenVurusu<Tetik: Equatable>(
        tetik: Tetik,
        vurgu: Color,
        kose: CGFloat
    ) -> some View {
        modifier(TorenVurusuModifier(tetik: tetik, vurgu: vurgu, kose: kose))
    }
}
