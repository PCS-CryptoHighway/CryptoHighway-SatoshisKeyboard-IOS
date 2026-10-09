//
//  ProbeGestures.swift
//  CryptoHighway
//
//  ÖLÇÜM ALTYAPISI — `-probeScroll` / `-probeTap` (DEBUG-only, 2026-09-04)
//
//  ═══ NEDEN VAR ═════════════════════════════════════════════════════════════
//  Kanıt yasası "rapor metin değil GÖRÜNTÜDÜR" der; ama `simctl io screenshot`
//  yalnız ekranın ÜSTÜNÜ görür ve simülatöre dışarıdan dokunulamaz (System
//  Events erişimi yok, Quartz yok, UITest hedefi yok). F1 görünürlük dalgasında
//  kanıtların çoğu kaydırmanın ALTINDAYDI (CODEX rafı, streak rozet merdiveni,
//  haftalık ray) ya da bir dokunuşun ARKASINDAYDI (LFA el kitabı). Bu dosya
//  o iki boşluğu kapatır — `ProbeDefaultsSeed` perdeleri susturur, bu da
//  parmağın yerine geçer.
//
//  ═══ KULLANIM (launch argümanı; `-uiProbe` ile birlikte) ═══════════════════
//    -probeTap <ad>      a11y ağacında identifier YA DA label == <ad> olan ilk
//                        öğeyi `accessibilityActivate()` ile tetikler.
//    -probeScroll <pt>   anahtar penceredeki EN BÜYÜK kaydırılabilir
//                        UIScrollView'ı <pt> noktaya alır; NEGATİF değer
//                        ALTTAN sayar (-1 = en alt, -700 = alttan 700 pt yukarı).
//    -probeSheet <ad>    dokunuşun ARKASINDAKİ sayfayı doğrudan sunar
//                        (`lfaTutorial` · `streakTutorial`) — `-probeTap`
//                        SwiftUI'da tutmadı: a11y düğümleri yalnız bir a11y
//                        istemcisi bağlıyken kuruluyor (ölçüldü 2026-09-04,
//                        `BULUNAMADI`). Sunum UIKit `present` ile, oyun
//                        koduna dokunmadan; sayfa aynı SwiftUI görünümüdür.
//    -probeDelay <sn>    jestlerin zamanı (varsayılan 8 sn: rota push'u +
//                        sunucu verisi yerleşsin; kare 16. saniyede alınır).
//  Sıra: önce sheet/tap, 1.5 sn sonra scroll (sunulan sayfa varsa kaydırıcı
//  ONUN ağacında aranır). Sonuç NSLog ile yazılır: `[probe] tap … → OK|BULUNAMADI`,
//  `[probe] sheet … → OK|TANIMSIZ`, `[probe] scroll … → OK|SCROLLVIEW YOK` —
//  kare kanıt olmadan önce log okunur (jest uygulanmadıysa kare üst ekrandır
//  ve "vitrin boş" YALANI doğar — [[feedback_vakum_basari]]).
//  ⚠ `SCROLLVIEW YOK` NE DEMEK DEĞİL (2026-09-12, ölçüldü): bu satır
//    *"şu anda KAYDIRILABİLİR bir scroll view bulamadım"* der — *"kodda
//    ScrollView yok"* DEMEZ. İçerik ekrandan kısaysa scroll view vardır ama
//    kaydırılmaz ve arama onu bulmaz. İki durum aynı satırı basar:
//      · KERVAN — kodda gerçekten YOKTU (ayrıca statik olarak da doğrulandı;
//        düzeltilince ekranın üst yarısı ilk kez göründü),
//      · CÜZDAN — kodda VARDI, içerik kısaydı; gerçek kusur alt şerit
//        açıklığıydı (son kart şeridin arkasında kesiliyordu).
//    ⇒ Bu satırı tek başına KANIT saymak, iki ayrı kusuru tek ada sıkıştırır.
//      Doğru okuma: satır bir İŞARETTİR, hükmü kod + kare birlikte verir.
//
//  Bilinen sınır: `-probeScroll -1` LazyVStack'te BOŞLUĞA düşebilir (tahmini
//  contentSize gerçekten uzun) — alttan sayarken -900 gibi bir pay verilir.
//
//  ═══ SÖZLEŞME ══════════════════════════════════════════════════════════════
//  · YALNIZ `#if DEBUG` — Release'e derlenmez.
//  · Hiçbir oyun/hesap verisi yazılmaz; yalnız UIKit görünüm ağacı OKUNUR ve
//    bir kaydırma ofseti / bir a11y aktivasyonu / bir sayfa sunumu uygulanır —
//    gerçek parmağın yapabileceğinden fazlası değil.
//  · Oda gövdelerine, LFA mekaniğine, tap-zone'a dokunmaz.
//

import SwiftUI
import UIKit

enum ProbeGestures {
    static func scheduleIfRequested() {
        #if DEBUG
        let args = ProcessInfo.processInfo.arguments
        func deger(_ anahtar: String) -> String? {
            guard let i = args.firstIndex(of: anahtar), i + 1 < args.count else { return nil }
            return args[i + 1]
        }
        let tap = deger("-probeTap")
        let sheet = deger("-probeSheet")
        // 2026-09-18 (21.297) — EYLEM KAYDI: a11y ağacına HİÇ bakmadan, butonun
        // eyleminin KENDİSİNİ adıyla çağırır (bkz. ProbeActions.swift). `-probeTap`
        // SwiftUI'da tutmuyor ve oyunda tetiklenebilir a11y kimliği YOKTU.
        let eylem = deger("-probeAction")
        // Vakum kapısı: "bulunamadı" derken kayıtta ne VARDI görünsün.
        let listele = args.contains("-probeActionList")
        let scroll = deger("-probeScroll").flatMap(Double.init)
        guard tap != nil || sheet != nil || scroll != nil || eylem != nil || listele else { return }
        let gecikme = deger("-probeDelay").flatMap(Double.init) ?? 8
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64(gecikme * 1_000_000_000))
            if let sheet {
                let ok = sun(sheet)
                NSLog("[probe] sheet %@ → %@", sheet, ok ? "OK" : "TANIMSIZ")
            }
            if listele {
                let adlar = ProbeActions.adlar
                NSLog("[probe] actions(%d): %@", adlar.count,
                      adlar.isEmpty ? "KAYIT YOK" : adlar.joined(separator: " · "))
            }
            if let eylem {
                // ⚠ `TANIMSIZ` = "böyle bir ad kayıtlı değil"; "eylem hiçbir şey
                //   yapmadı" DEMEZ. Kof avı bu iki hâli ayrı tutar.
                let ok = ProbeActions.calistir(eylem)
                NSLog("[probe] action %@ → %@", eylem, ok ? "OK" : "TANIMSIZ")
            }
            if let tap {
                let ok = etkinlestir(ad: tap)
                NSLog("[probe] tap %@ → %@", tap, ok ? "OK" : "BULUNAMADI")
            }
            if let scroll {
                // Eylem de bir sayfa sunabilir (ör. `inventory.item.*` eşya sahnesi,
                // Blok 139): kaydırıcı sunulan sayfanın ağacında aransın diye bekle.
                if tap != nil || sheet != nil || eylem != nil {
                    try? await Task.sleep(nanoseconds: 1_500_000_000)
                }
                let ok = kaydir(scroll)
                NSLog("[probe] scroll %.0f → %@", scroll, ok ? "OK" : "SCROLLVIEW YOK")
            }
        }
        #endif
    }

    #if DEBUG
    @MainActor
    private static var pencereler: [UIWindow] {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .sorted { $0.windowLevel.rawValue > $1.windowLevel.rawValue }
    }

    /// En üstte sunulmuş view controller (varsa) — kaydırma ve sunum onun üstünden.
    @MainActor
    private static var ustDenetleyici: UIViewController? {
        guard let kok = (pencereler.first { $0.isKeyWindow } ?? pencereler.first)?.rootViewController else { return nil }
        var ust = kok
        while let p = ust.presentedViewController { ust = p }
        return ust
    }

    /// Dokunuşun arkasındaki sayfayı doğrudan sunar (kayıt: ad → görünüm).
    @MainActor
    static func sun(_ ad: String) -> Bool {
        let icerik: AnyView
        switch ad {
        case "lfaTutorial":
            // LFAPlayView:680 / LFAGame:189 ile aynı görünüm; router yalnız
            // yönlendirme tuşları için gerekir — kare için taze örnek yeter.
            icerik = AnyView(LFATutorialView().environmentObject(MainFlowRouter()))
        case "streakTutorial":
            icerik = AnyView(StreakTutorialSheet())
        default:
            return false
        }
        guard let ust = ustDenetleyici else { return false }
        let vc = UIHostingController(rootView: icerik)
        vc.modalPresentationStyle = .pageSheet
        ust.present(vc, animated: false)
        return true
    }

    /// En büyük kaydırılabilir UIScrollView'ı bulur ve ofseti uygular.
    /// Sunulmuş bir sayfa varsa yalnız onun ağacına bakılır.
    @MainActor
    static func kaydir(_ pt: Double) -> Bool {
        var aday: UIScrollView?
        func gez(_ v: UIView) {
            if let s = v as? UIScrollView, s.isScrollEnabled,
               s.contentSize.height > s.bounds.height + 1, s.bounds.height > 200,
               !s.isHidden, s.window != nil {
                if let a = aday {
                    if s.bounds.width * s.bounds.height > a.bounds.width * a.bounds.height { aday = s }
                } else {
                    aday = s
                }
            }
            v.subviews.forEach(gez)
        }
        if let ust = ustDenetleyici, ust.presentingViewController != nil, let v = ust.view {
            gez(v)
        } else {
            pencereler.forEach(gez)
        }
        guard let s = aday else { return false }
        let ust = s.adjustedContentInset.top
        let maxY = max(-ust, s.contentSize.height - s.bounds.height + s.adjustedContentInset.bottom)
        let hedef: CGFloat = pt < 0 ? maxY + CGFloat(pt) + 1 : CGFloat(pt) - ust
        let y = min(max(hedef, -ust), maxY)
        s.setContentOffset(CGPoint(x: s.contentOffset.x, y: y), animated: false)
        return true
    }

    /// a11y ağacında identifier/label eşleşen ilk öğeyi etkinleştirir.
    @MainActor
    static func etkinlestir(ad: String) -> Bool {
        func eslesir(_ o: NSObject) -> Bool {
            if let kimlik = (o as? UIAccessibilityIdentification)?.accessibilityIdentifier, kimlik == ad { return true }
            return o.accessibilityLabel == ad
        }
        func ara(_ o: NSObject, derinlik: Int) -> NSObject? {
            if derinlik > 80 { return nil }
            if eslesir(o) { return o }
            if let elemanlar = o.accessibilityElements as? [NSObject] {
                for e in elemanlar { if let b = ara(e, derinlik: derinlik + 1) { return b } }
            } else {
                let n = o.accessibilityElementCount()
                if n > 0 && n != NSNotFound {
                    for i in 0..<n {
                        if let e = o.accessibilityElement(at: i) as? NSObject,
                           let b = ara(e, derinlik: derinlik + 1) { return b }
                    }
                }
            }
            if let v = o as? UIView {
                for sv in v.subviews { if let b = ara(sv, derinlik: derinlik + 1) { return b } }
            }
            return nil
        }
        for w in pencereler {
            if let b = ara(w, derinlik: 0) { return b.accessibilityActivate() }
        }
        return false
    }
    #endif
}
