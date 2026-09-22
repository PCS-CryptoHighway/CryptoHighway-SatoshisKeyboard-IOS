//
//  SKKareProbu.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu (M1-B4)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Kare çekimi için DEBUG-only bir kapı: `-sk_cekmece` argümanıyla açılan
//  uygulama çekmecesi AÇIK doğar.
//
//  ═══ NİYE BİR ARGÜMAN, NİYE DOKUNUŞ DEĞİL ════════════════════════════════
//  Çekmece bir DOKUNUŞ ister. `xcrun simctl`in dokunma yeteneği yok ve bu
//  Mac'in `xcode-select`i CommandLineTools'u gösteriyor (proje `CLAUDE.md` §9:
//  **değiştirilmez**), yani yerel simülatör sürücüsü de kapalı — M1-B3'te
//  ⓘ karesi için aynı duvara çarpıldı ve aynı çözüm alındı (`-sk_bilgi`,
//  emsal `-kabukProbe`, h.51). Ölçülemeyen şeye "ölçüldü" demektense
//  ölçülebilir bir kapı açılır; kapı RELEASE'te derlenmez.
//
//  ═══ NİYE BU DOSYADA, `SideMenuView`DE DEĞİL ══════════════════════════════
//  `SideMenuView.swift` Classic'in korumalı dosyasıdır (Reader hükmü 1a: o
//  dosyaya YALNIZ çekmecenin tepesindeki anahtar için dokunulur). Mantık,
//  DEBUG kapısı ve gerekçe BURADA yaşar; orada duran şey tek satırlık bir
//  çağrıdır. Böylece o dosyanın diff'i okunabilir kalır ve "ne değişti"
//  sorusunun cevabı bir satır sayısı olur, bir hikâye değil.
//
//  ⚠ ARGÜMAN YALNIZ AÇAR, KAPATMAZ. Oyuncunun kapatma yolları (arka plana
//    dokunma, sürükleme, VoiceOver kaçışı) aynen çalışır; kapı bir kilit
//    değildir.
//

import SwiftUI

extension View {
    /// Kare argümanı: `-sk_cekmece` verilmişse çekmeceyi açık doğurur.
    /// RELEASE'te gövdesi BOŞTUR — üründe bir kapı bırakmaz.
    func skKareProbu(cekmece acik: Binding<Bool>) -> some View {
        onAppear {
            #if DEBUG
            guard ProcessInfo.processInfo.arguments.contains("-sk_cekmece"),
                  !acik.wrappedValue else { return }
            acik.wrappedValue = true
            #endif
        }
    }

    /// 🔴 CANLI KABUK DEĞİŞİMİNİ ÖLÇEN KAPI — `-sk_kabuk_degis <mod>`.
    ///
    /// Reader hükmü 1c ("kök canlı yeniden kurulsun") bu adımın EN RİSKLİ
    /// iddiasıdır: çalışan bir `MainTabView` sökülüp yerine `SKKokKabuk`
    /// kuruluyor. Bu tam olarak `root_purity_guard`ın kapattığı kusur
    /// sınıfının yaşadığı yerdir — *"derleme geçer, testler yeşildir,
    /// simülatör açılır, CİHAZ DONAR."* Bir dokunuşla denemenin yolu bu
    /// Mac'te kapalı olduğuna göre (`xcode-select`, `CLAUDE.md` §9), iddiayı
    /// ölçüsüz bırakmak ile ölçülebilir bir kapı açmak arasında seçim vardı.
    ///
    /// Kapı GERÇEK yolu kullanır: `SKKabukSecimi.sec(_:)` — yani ölçülen şey
    /// oyuncunun dokunuşunun çağıracağı kodun ta kendisidir, taklidi değil.
    /// Gecikme, kökün ilk kurulumunun bitmesi içindir.
    ///
    /// ⚠ RELEASE'te derlenmez.
    func skKareProbuKabukDegisimi() -> some View {
        onAppear {
            #if DEBUG
            let a = ProcessInfo.processInfo.arguments
            guard let ix = a.firstIndex(of: "-sk_kabuk_degis"), ix + 1 < a.count,
                  let hedef = KabukModu(rawValue: a[ix + 1]) else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                SKKabukSecimi.ortak.sec(hedef)
            }
            #endif
        }
    }
}
