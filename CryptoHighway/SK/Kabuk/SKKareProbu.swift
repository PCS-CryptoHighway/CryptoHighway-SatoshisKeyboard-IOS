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

// MARK: - Kök ölçüm kapısı (M1-B düzeltme · denetim #22 #42 #43) — DEBUG-ONLY

/// 🔴 `-sk_kok_probe <senaryo>` — router'ın hâlini KONSOLA basar.
///
/// Kök kusurlarının kanıtı bir kare değil bir SAYIDIR: "push hangi yığına
/// gitti", "activeTab görünen sekmeyle aynı mı". Dokunuş bu Mac'te sürülemiyor
/// (`xcode-select` CommandLineTools, proje `CLAUDE.md` §9), bu yüzden kapı
/// oyuncunun dokunuşunun çağırdığı KODUN KENDİSİNİ çağırır (router metotları,
/// `SKKabukSecimi.sec`) ve sonucu basar. Sahte veri yok, ağa yazma yok.
///   · `degis`    — itilmiş bir ekranla kabuk değişir, sonra push (#43)
///   · `sekme`    — bir CH ekranı gibi `selectedBottomTab = .pro` yazar (#42)
///   · `terminal` — Pro'dayken `navigateToTerminal` (ITEM TERMINAL çipi, #22)
///   · `activity` — `pushActivity()` ("/activity" deep link'i, #42)
///   · `ayarlar`  — `pushSettings()` (SK Ayarlar › Look karesi, M1-C 1a)
/// ⚠ RELEASE'te bu kod DERLENMEZ.
extension View {
    func skKokProbu() -> some View {
        onAppear {
            #if DEBUG
            let a = ProcessInfo.processInfo.arguments
            guard let ix = a.firstIndex(of: "-sk_kok_probe"), ix + 1 < a.count else { return }
            SKKokProbu.kos(a[ix + 1])
            #endif
        }
    }
}

#if DEBUG
@MainActor
enum SKKokProbu {
    static func bas(_ an: String) {
        guard let r = SKKabukSecimi.ortak.probeRouter else { print("[skKokProbe] \(an) router YOK"); return }
        func son(_ p: [MainFlowRouter.Screen]) -> String { p.last.map { String(describing: $0) } ?? "—" }
        print("[skKokProbe] \(an) kabuk=\(SKKabukSecimi.ortak.mod.rawValue)"
              + " activeTab=\(r.activeTab) selected=\(r.selectedBottomTab)"
              + " main=\(r.mainPath.count)/\(son(r.mainPath)) streak=\(r.streakPath.count)/\(son(r.streakPath))"
              + " lfa=\(r.lfaPath.count) activity=\(r.activityPath.count)/\(son(r.activityPath))"
              + " pro=\(r.proPath.count)/\(son(r.proPath))")
    }

    static func sonra(_ sn: Double, _ isle: @escaping @MainActor () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + sn) { MainActor.assumeIsolated { isle() } }
    }

    static func kos(_ senaryo: String) {
        guard let r = SKKabukSecimi.ortak.probeRouter else { return }
        sonra(2) { bas("T0 başlangıç") }
        switch senaryo {
        case "degis":
            sonra(3) { r.pushWallet(); bas("T1 wallet itildi") }
            sonra(5) {
                let hedef: KabukModu = SKKabukSecimi.ortak.mod == .sk ? .classic : .sk
                SKKabukSecimi.ortak.sec(hedef); bas("T2 kabuk değişti")
            }
            sonra(9) { r.pushFriends(); bas("T3 friends itildi (yeni kabukta)") }
        case "sekme":
            let proSekmesi: BottomTab = .pro
            sonra(3) { r.selectedBottomTab = proSekmesi; r.activeTab = proSekmesi; bas("T1 CH ekranı gibi .pro yazıldı") }
            sonra(5) { r.pushWallet(); bas("T2 wallet itildi") }
        case "terminal":
            sonra(3) { r.navigateToTerminal(.item); bas("T1 navigateToTerminal(.item)") }
        case "activity":
            sonra(3) { r.pushActivity(); bas("T1 pushActivity()") }
        case "ayarlar":
            sonra(3) { r.pushSettings(); bas("T1 pushSettings()") }
        case "coachmark":
            // #21 kalıntısı: CH ekranının coachmark turu SK kökünde törenleri susturuyor mu?
            // Activity turunun "bitti" bayrağı silinir ki tur gerçekten başlamaya kalksın.
            UserDefaults.standard.removeObject(forKey: "coach_\(CoachmarkScreen.activity.rawValue)_done")
            func tur(_ an: String) {
                print("[skKokProbe] \(an) coachmarkActive=\(CelebrationExclusion.coachmarkActive)"
                      + " quietForAutoPresent=\(CelebrationExclusion.quietForAutoPresent)")
            }
            sonra(3) { tur("T1 önce") ; r.pushActivity(); bas("T1 pushActivity()") }
            sonra(6) { tur("T2 +3 sn") }
            sonra(15) { tur("T3 +12 sn") }
            sonra(33) { tur("T4 +30 sn (tur kapatıldıysa false)") }
        default:
            print("[skKokProbe] bilinmeyen senaryo: \(senaryo)")
        }
    }
}
#endif

