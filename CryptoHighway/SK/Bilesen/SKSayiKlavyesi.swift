//
//  SKSayiKlavyesi.swift
//  CryptoHighway · Satoshi's Keyboard · sayı klavyesinin kapanışı
//
//  ═══ NEDEN (orkestra elle deneme 2026-09-29, `sk` e17133ed) ═════════════
//  `.decimalPad` / `.numberPad` Return tuşu taşımaz. Terminal › TEMİNAT'a
//  dokunan oyuncu klavyeyi kapatamıyordu: Tamam yok, dışarı dokunuş boş,
//  `.scrollDismissesKeyboard` grafiğin üstünde jesti kaybediyor. Klavye
//  LONG/SHORT'u ve kotasyonu örtüyordu → pozisyon açılamıyordu.
//
//  ═══ ROL KURALI — TEK ÇÖZÜM, HER SAYI ALANI ══════════════════════════════
//  `.skSayiKlavyesiKapanisi()` alanların KABINA (ekran/sayfa kökü) bir kez
//  konur; alan başına konmaz.
//    1. "Tamam" çubuğu (`SKKlavyeCubugu`, `sk.klavye.tamam`): klavye açıkken
//       klavyenin hemen üstünde. SK dünya kökü ve itilen ekranlarda çubuğu
//       `SKAltKapsul` çizer (kapsülün YERİNDE); sayfalar (Item Terminal)
//       kendi alt insetinde çizer (`cubuk: true`).
//       ⚠ SwiftUI `.toolbar(placement: .keyboard)` SK kabuğunda ÇİZİLMEDİ
//       (SK-m1c, iOS 27, 2026-09-29 ölçüldü: klavye açık, çubuk yok) — o
//       yüzden sistem araç çubuğuna değil kendi insetimize dayanır.
//       X413 (2026-11-17, SK-ork-2017): artık ÇİZİLİYOR (cam hap) — Piyasa'da
//       iki «Tamam» üst üste duruyordu. SK yığınında `CustomRoundedTextField`
//       sistem çubuğunu vermez (`sistemTamami: false`); tek «Tamam» bu çubuk.
//    2. Odak dışı dokunuş: pencereye ham dokunuş İZLEYİCİSİ (hiç tanımaz →
//       hiçbir jesti engellemez, engellenemez; WKWebView grafiği tap
//       tanıyıcıyı yutuyordu — ölçüldü). Başka bir metin alanına dokunuş
//       odak geçişidir, klavye kalır; her yerde (grafik dahil) kısa dokunuş
//       klavyeyi kapatır, alttaki tuş yine basılır.
//
//  Uygulandığı kaplar: `SKTerminalKoku` (TEMİNAT · KÂR AL · ZARAR DURDUR ·
//  TRAILING) · `SKManipulasyonKoku` (piyasa girdileri) · Item Terminal
//  (`BuyItemSheet` BID/ASK · `OpenMerchant` fiyat/adet/toplam ·
//  `InsufficientBalanceSheet` BID/ASK). `CustomRoundedTextField` sayfada
//  (TP/SL) ve Classic'te kendi araç çubuğunu taşır; SK yığınında (Piyasa
//  emir alanları) taşımaz (X413); dışarı dokunuş kapısı alanın kendisinde.
//

import SwiftUI
import UIKit

extension View {
    /// Sayı klavyesi taşıyan bir KABA bir kez konur (bkz. dosya başlığı).
    /// `cubuk`: kap `SKAltKapsul` altında DEĞİLSE (sayfa) "Tamam" çubuğunu
    /// kendi alt insetinde çizer.
    func skSayiKlavyesiKapanisi(cubuk: Bool = false) -> some View {
        modifier(SKSayiKlavyesiKapanisi(cubuk: cubuk))
    }

    /// Yalnız odak dışı dokunuş kapısı — araç çubuğunu kendisi çizen
    /// alanlar için (Pro `CustomRoundedTextField`).
    func skKlavyeDisDokunusKapisi() -> some View {
        background(SKDisDokunusKapisi().allowsHitTesting(false))
    }
}

private struct SKSayiKlavyesiKapanisi: ViewModifier {
    let cubuk: Bool

    func body(content: Content) -> some View {
        content
            .skKlavyeDisDokunusKapisi()
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if cubuk && SKKlavye.ortak.acik { SKKlavyeCubugu() }
            }
    }
}

/// Klavyenin üstündeki ince çubuk: sağda "Tamam". Tek yer.
struct SKKlavyeCubugu: View {
    var body: some View {
        HStack(spacing: 0) {
            Spacer(minLength: 0)
            SKKlavyeTamamDugmesi()
        }
        .padding(.horizontal, normalize(16))
        .frame(minHeight: 44)
        // Üst çubuğun cam rolü (`SKCamZemin`: malzeme + `rdlCam`) — arkadaki içerik okunmaz.
        .background { Rectangle().fill(.ultraThinMaterial).overlay(Color.rdlCam) }
        .overlay(alignment: .top) { Rectangle().fill(Color.rdlCizgi).frame(height: 1) }
        // X413: üst kenar klavyeyi kendisi taşıyan ekrana (Piyasa) — kontroller çubuğun altında kalmaz.
        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { SKKlavye.ortak.cubukYaz($0) }
    }
}

/// Klavye araç çubuğunun "Tamam"ı — tek yer (terminal · piyasa · Item Terminal · Pro).
struct SKKlavyeTamamDugmesi: View {
    var body: some View {
        Button {
            hapticFeedback(style: .light)
            SKKlavye.kapat()
        } label: {
            Text(verbatim: AppLocale.t("sk.klavye.tamam", value: "Done"))
                .rdlYazi(.dugme)
                .foregroundStyle(Color.rdlVurgu)
                .skTekSatir()
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("sk.klavye.tamam")
    }
}

/// Yazılım klavyesinin açık olup olmadığı — olayda değişir (göster/gizle
/// bildirimi), karede değil. Okuyan: `SKAltKapsul` (kapsül klavyeyle kalkmaz)
/// ve dış dokunuş kapısı (klavye kapalıyken dokunuşa hiç bakmaz).
@MainActor @Observable
final class SKKlavye {
    static let ortak = SKKlavye()

    private(set) var acik = false
    /// X413 — «Tamam» çubuğunun (`SKKlavyeCubugu`) ekrandaki üst kenarı (global, pt). Klavyeyi kendisi taşıyan
    /// ekran (Piyasa, `Market.klavyePayi`) kontrollerini bu kenarın üstünde bitirir; çubuk yokken 0.
    private(set) var cubukUstY: CGFloat = 0
    @ObservationIgnored private var gozculer: [NSObjectProtocol] = []

    private init() {
        let m = NotificationCenter.default
        gozculer = [
            m.addObserver(forName: UIResponder.keyboardWillShowNotification, object: nil, queue: .main) { _ in
                MainActor.assumeIsolated { SKKlavye.ortak.yaz(true) }
            },
            m.addObserver(forName: UIResponder.keyboardWillHideNotification, object: nil, queue: .main) { _ in
                MainActor.assumeIsolated { SKKlavye.ortak.yaz(false) }
            },
        ]
    }

    private func yaz(_ v: Bool) {
        if acik != v { acik = v }
        if !v, cubukUstY != 0 { cubukUstY = 0 }
    }

    /// X413 — çubuğun üst kenarını yazar (≥ 1 pt değişimde; kare başına yayın yok).
    func cubukYaz(_ y: CGFloat) {
        guard abs(y - cubukUstY) >= 1 else { return }
        cubukUstY = y
    }

    /// İlk yanıtlayıcıyı bırakır (hangi alan odaktaysa).
    static func kapat() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

// MARK: - Odak dışı dokunuş kapısı

/// Görünmez yaprak: penceresine ham dokunuş izleyicisi takar, pencereden
/// ayrılınca söker. İzleyici hiçbir zaman TANIMAZ (hep `.failed`), yani
/// grafik, kaydırma ve tuşlar olduğu gibi çalışır; WKWebView'in jestleri onu
/// engelleyemez (engellenecek bir tanıma yok).
private struct SKDisDokunusKapisi: UIViewRepresentable {
    func makeUIView(context: Context) -> KapiGorunumu { KapiGorunumu() }
    func updateUIView(_ uiView: KapiGorunumu, context: Context) {}

    final class KapiGorunumu: UIView {
        private let izleyici = SKDokunusIzleyicisi()
        private weak var takiliPencere: UIWindow?

        override init(frame: CGRect) {
            super.init(frame: frame)
            isUserInteractionEnabled = false
            backgroundColor = .clear
        }

        required init?(coder: NSCoder) { fatalError("init(coder:) kullanılmaz") }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            takiliPencere?.removeGestureRecognizer(izleyici)
            takiliPencere = window
            window?.addGestureRecognizer(izleyici)
        }
    }
}

/// Kısa dokunuşu (≤ 10 pt kayma) izler, bırakışta klavyeyi kapatır; kendisi
/// asla tanımaz. Dokunuş bir metin alanında başladıysa bakmaz (odak geçişi).
private final class SKDokunusIzleyicisi: UIGestureRecognizer {
    private var baslangic: CGPoint?
    static let esik: CGFloat = 10

    init() {
        super.init(target: nil, action: nil)
        cancelsTouchesInView = false
        delaysTouchesBegan = false
        delaysTouchesEnded = false
        name = "sk.klavye.disDokunus"
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        guard SKKlavye.ortak.acik, touches.count == 1, let t = touches.first, !Self.metinAlaniMi(t.view) else {
            baslangic = nil; state = .failed; return
        }
        baslangic = t.location(in: view)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        guard let b = baslangic, let t = touches.first else { return }
        let p = t.location(in: view)
        if hypot(p.x - b.x, p.y - b.y) > Self.esik { baslangic = nil; state = .failed }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) { bitir(touches) }
    /// WKWebView dokunuşu kendine alınca iptal gelir — kısa dokunuşsa yine kapat.
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) { bitir(touches) }

    private func bitir(_ touches: Set<UITouch>) {
        defer { baslangic = nil; state = .failed }
        guard let b = baslangic, let t = touches.first else { return }
        let p = t.location(in: view)
        guard hypot(p.x - b.x, p.y - b.y) <= Self.esik else { return }
        view?.endEditing(true)
    }

    override func reset() { baslangic = nil }

    private static func metinAlaniMi(_ v: UIView?) -> Bool {
        var v = v
        while let g = v {
            if g is UITextField || g is UITextView { return true }
            v = g.superview
        }
        return false
    }

    override func canPrevent(_ g: UIGestureRecognizer) -> Bool { false }
    override func canBePrevented(by g: UIGestureRecognizer) -> Bool { false }
}
