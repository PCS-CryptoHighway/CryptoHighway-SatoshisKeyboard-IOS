//
//  PageTitleModifier.swift
//  CryptoHighway
//
//  Plan §59 PASS 2 — Sayfa başlığı set ViewModifier. Top-Navigator'un
//  YUKARISINDA sol-üst aligned page title gösterimi için her view tek
//  satır `.pageTitle("X")` modifier kullanır.
//
//  Kullanım:
//    var body: some View {
//        VStack { ... }
//            .pageTitle(AppLocale.t("page.achievements"))
//    }
//
//  Mekanik: View `.onAppear`'da `router.pageTitle` published string'ini
//  set eder. TopNavigatorBar (HeaderView üzerinden render edilir) bu
//  string'i sol-üst gösterir.
//

import SwiftUI

struct PageTitleModifier: ViewModifier {
    @EnvironmentObject var router: MainFlowRouter
    let title: String

    func body(content: Content) -> some View {
        content.onAppear {
            router.pageTitle = title
            // CHROME DALGA 1 — HAZIR SİNYALİ: destination göründü, perdenin
            // grace penceresi iptal (perde hiç açılmaz) ya da açık perde
            // kapanır. Bu TEK satır 46 rotanın tamamını 450ms sahte perdeden
            // kurtarır; gerçekten bekleyenler extendLoading ile geri çağırır.
            router.dismissNavLoading()
        }
    }
}

extension View {
    /// Sayfa başlığını set eder (Top-Navigator'un yukarısında, sol-üst).
    /// `.onAppear`'da tetiklenir; sayfa değişince yeni `.pageTitle()` override eder.
    func pageTitle(_ title: String) -> some View {
        modifier(PageTitleModifier(title: title))
    }
}
