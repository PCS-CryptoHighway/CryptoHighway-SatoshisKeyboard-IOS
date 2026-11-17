//
//  OpenSourceLicensesSheet.swift
//  CryptoHighway
//
//  X151 (2026-11-13) — açık kaynak lisansları; yasal alanda Gizlilik ve Kullanım Şartları'nın yanında
//  (Classic Ayarlar › legal kartı · SK çekmecesi LOOK · SETTINGS › LICENSES).
//
//  Başlık ve tek giriş cümlesi uygulamanın dilinde (`settings.row.openSourceLicenses`,
//  `legal.openSourceLicenses.intro`; Onay 278). Lisans metinlerinin kendisi İngilizce kalır
//  (hukuki metin, çevrilmez). Liste ELLE TUTULMAZ: `tools/lisans/uret.py` uygulamaya bağlı SPM
//  ürünlerinden (Package.resolved + checkout lisansları) ve gömülü kod/fontlardan
//  `CryptoHighway/Resources/Lisanslar/lisanslar.html`i üretir; `acik_kaynak_x151_guard` bayatlığı
//  yakalar. Sayfa tek yerel kaynaktır (dış istek yok); renkleri tema rolleri verir. Sayfadaki dış
//  bağlantı (lisans URL'si) WebView'de değil, sistem tarayıcısında açılır.
//  X197 (Onay 279): köken etiketi (`bundled`) sayfa tek dilli kalırken yüklemede uygulamanın diline
//  döner (`LisansSayfasi.etiketBetigi`); HTML, üreteç ve `--dogrula` izi değişmez.
//

import SwiftUI
import UIKit
import WebKit

struct OpenSourceLicensesSheet: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @Environment(\.dismiss) var dismiss
    /// SK'de itilen ekran: başlık kaydırmanın değil sayfanın üstünde, cam payı kadar aşağıda (Terms ile aynı rol).
    @Environment(\.skItilenEkran) private var skItilen

    var body: some View {
        ZStack {
            // Tema zemini (rol): sayfanın kendisi de aynı `--zemin` ile çizilir, iki yüzey tek renk.
            Color.rdlZemin.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                Arrow_Header(title: "") {
                    dismiss()
                }

                VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    Text(AppLocale.t("settings.row.openSourceLicenses"))
                        .font(.rdlBaslik(normalize(24), relativeTo: .title))   // X261 S20: temanın başlık ailesi (önce sabit Inter)
                        .foregroundStyle(Color.rdlMetin)
                        .accessibilityIdentifier("lisans.baslik")

                    Text(AppLocale.t("legal.openSourceLicenses.intro"))
                        .font(.rdlGovde(normalize(13), relativeTo: .footnote))   // X261 S20: temanın gövde ailesi
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("lisans.giris")

                    Divider()
                        .overlay(Color.rdlSolukIkincil.opacity(0.2))
                }
                .padding(.top, normalize(skItilen ? 8 : 24))
                .padding(.bottom, normalize(4))

                LisansSayfasi(renkler: [
                    "zemin": Color.rdlZemin,
                    "metin": Color.rdlMetin,
                    "soluk": Color.rdlSolukIkincil,
                    "cizgi": Color.rdlCizgi,
                    "vurgu": Color.rdlVurgu,
                ], aile: TemaYonetici.yazi.govde, dil: AppLocale.code, etiketler: LisansSayfasi.kokenEtiketleri.reduce(into: [:]) {
                    $0[$1] = AppLocale.t("legal.openSourceLicenses.kind.\($1)")
                })
                .accessibilityIdentifier("lisans.sayfa")
            }
            .padding(.horizontal, normalizeWidth(16))
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}

/// Paketteki `lisanslar.html`; tema renkleri sayfa yüklenmeden CSS değişkenlerine yazılır.
private struct LisansSayfasi: UIViewRepresentable {
    let renkler: [String: Color]
    /// Temanın gövde ailesi (X261 S20): sayfa `--aile` ile uygulamanın geri kalanıyla aynı yazıyla çizilir.
    var aile: SKYaziAilesi = .sistem
    /// Uygulamanın dili (`AppLocale.code`) ve köken etiketlerinin o dildeki karşılığı (X197).
    var dil: String = "en"
    var etiketler: [String: String] = [:]

    static var sayfa: URL? { Bundle.main.url(forResource: "lisanslar", withExtension: "html") }

    /// `--ad: rgba(...)` atamaları — sıralı, tek betik (Android'deki `renkBetigi` ile aynı sözleşme).
    static func renkBetigi(_ renkler: [String: Color]) -> String {
        let atamalar = renkler.keys.sorted().map { ad -> String in
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            UIColor(renkler[ad]!).getRed(&r, green: &g, blue: &b, alpha: &a)
            let css = String(format: "rgba(%d,%d,%d,%.3f)", Int(round(r * 255)), Int(round(g * 255)), Int(round(b * 255)), a)
            return "s.setProperty('--\(ad)','\(css)');"
        }
        return "(function(){var s=document.documentElement.style;\(atamalar.joined())})();"
    }

    /// `--aile` ataması (X261 S20). WebView uygulamanın paketlediği Inter'i görmez → Inter adı önde, sistem sans geride;
    /// SF Mono `ui-monospace` ile sistemden gelir. Sayfanın kendi geri dönüşü (`var(--aile, sistem sans)`) bugünkü hâl.
    static func aileBetigi(_ aile: SKYaziAilesi) -> String {
        let css: String
        switch aile {
        case .sfMono: css = "ui-monospace,Menlo,monospace"
        case .inter:  css = "Inter,-apple-system,system-ui,sans-serif"
        case .sistem: css = "-apple-system,system-ui,sans-serif"
        }
        return "document.documentElement.style.setProperty('--aile','\(css)');"
    }

    /// Köken etiketleri (X197, Onay 279). Üreteç etiketi kaynak baytıyla yazar (`uret.py › TUR`: `bundled`;
    /// `SPM` teknik ad, KARAR 121 a·d, sözlükte yok), CSS büyütür. Uygulamanın dilinde karşılığı kaynaktan
    /// farklı olan etiket yüklemede değişir ve `lang` alır — büyük harf o dilin kuralıyla (KARAR 110 e).
    /// Karşılık kaynağa eşitse (EN) DOM'a dokunulmaz → EN sayfa bayt bayt aynı. Sözlükte olmayan etiket
    /// AYNEN kalır; yeni tür `lisans_etiket_x197_guard` E2'de 🔴. Gövde RN `etiketBetigi` ile bayt bayt aynı.
    /// Çevrilen etiket bölünmez (`white-space:nowrap`; RN 411 px ölçümü: «TELİF | BİLDİRİMİ» 2 satırda bölünüyordu).
    static let kokenEtiketleri = ["bundled"]
    static let etiketGovdesi = #"function f(){var e=document.querySelectorAll('.t');for(var i=0;i<e.length;i++){var k=e[i].textContent;if(Object.prototype.hasOwnProperty.call(m,k)&&m[k]!==k){e[i].textContent=m[k];e[i].setAttribute('lang',d);e[i].style.whiteSpace='nowrap';}}}if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',f);else f();"#

    static func etiketBetigi(dil: String, sozluk: [String: String]) -> String {
        let kod = String(dil.split(separator: "-").first ?? "en")
        func json<T: Encodable>(_ x: T) -> String {
            let e = JSONEncoder()
            e.outputFormatting = [.sortedKeys]
            return (try? e.encode(x)).flatMap { String(data: $0, encoding: .utf8) } ?? "null"
        }
        return "(function(){var d=\(json(kod)),m=\(json(sozluk));" + etiketGovdesi + "})();"
    }

    /// Yerel sayfa ve çapaları WebView'de kalır; http(s) sistem tarayıcısına gider; başka şema açılmaz.
    static func karar(_ url: URL?, ac: (URL) -> Void) -> WKNavigationActionPolicy {
        guard let url else { return .cancel }
        if url.isFileURL, let sayfa, url.path == sayfa.path { return .allow }
        if let s = url.scheme?.lowercased(), s == "http" || s == "https" { ac(url) }
        return .cancel
    }

    func makeCoordinator() -> Yonetici { Yonetici() }

    func makeUIView(context: Context) -> WKWebView {
        let ayar = WKWebViewConfiguration()
        ayar.userContentController.addUserScript(
            WKUserScript(source: Self.renkBetigi(renkler), injectionTime: .atDocumentStart, forMainFrameOnly: true))
        ayar.userContentController.addUserScript(
            WKUserScript(source: Self.aileBetigi(aile), injectionTime: .atDocumentStart, forMainFrameOnly: true))
        ayar.userContentController.addUserScript(
            WKUserScript(source: Self.etiketBetigi(dil: dil, sozluk: etiketler), injectionTime: .atDocumentEnd, forMainFrameOnly: true))
        let web = WKWebView(frame: .zero, configuration: ayar)
        // Saydam değil: arka plan sayfanın kendi `--zemin`i (tema rolü), WebView yüzeyi onu gösterir.
        web.isOpaque = false
        web.navigationDelegate = context.coordinator
        if let sayfa = Self.sayfa {
            web.loadFileURL(sayfa, allowingReadAccessTo: sayfa.deletingLastPathComponent())
        }
        return web
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Yonetici: NSObject, WKNavigationDelegate {
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            decisionHandler(LisansSayfasi.karar(navigationAction.request.url) { UIApplication.shared.open($0) })
        }
    }
}
