//
//  AltSeritAcikligi.swift
//  CryptoHighway
//
//  YÜZEN SEKME ŞERİDİNİN ALTINDA KALAN METİN — tek sayı, tek yer (2026-09-12).
//
//  ═══ NİYE VAR ══════════════════════════════════════════════════════════════
//  Okuma yüzeylerinin son kartı yüzen sekme şeridinin ARKASINDA kalıyordu ve
//  her ekran kendi payını EL YORDAMIYLA yazıyordu. `normalizeHeight(70)` üç
//  ayrı dosyada tekrarlanmıştı ve ÜÇÜ DE YETMİYORDU: `karne/probe/dayledger.png`
//  (2026-09-12) 70pt payla çekildi ve kapanış paragrafının son dört satırı
//  hâlâ şeridin altında kaldı.
//
//  ⚠ Sayı ÖLÇÜLDÜ, TÜRETİLMEDİ: şeridin geometrisi çağrı yerinde değil kök
//    görünümde kuruluyor ve `tabBarStaticHeight` sabiti (65) hiçbir yerde
//    KULLANILMIYOR — yani koddan okunacak bir gerçek yok. Ölçü karenin
//    kendisinden alındı: 896pt yüksekliğinde bir karede şeridin üst kenarı
//    ~812pt'de duruyor ⇒ 84pt örtülü alan. Buna bir nefes payı eklenir.
//
//  ⚠ TEK YER: aynı sayı iki dosyada durursa bir gün ayrışır ve ayrışan
//    kopya SESSİZ olur — okunmayan metin hata vermez, yalnız okunmaz.
//
import SwiftUI

@MainActor
enum AltSeritAcikligi {
    /// Yüzen sekme şeridinin ÖRTTÜĞÜ yükseklik + nefes payı.
    ///
    /// Kullanım: kaydırma gövdesinin en dışına `.padding(.bottom, AltSeritAcikligi.pay)`.
    /// `normalizeHeight` çağrısı BURADA yapılır; çağıran yalnız adı taşır.
    ///
    /// ⚠ `@MainActor`: `normalizeHeight` ana aktöre bağlıdır (ekran ölçüsünü
    ///   okur). Sabit onu SARDIĞI için aynı yalıtımı taşımak zorunda —
    ///   çağıran görünüm gövdeleri zaten ana aktördedir.
    ///
    /// X258 · SK KABUĞUNDA 0: SK'nin kapsül payını artık kabuk verir
    /// (`SKAltPay`, kök + itilen ekran içeriğinin `safeAreaInset`i —
    /// `SKAltNavigator.ortuPayi`). Bu sayı SK'de de 96 kalsaydı aynı sayfa
    /// iki kez pay alır (önce ölçüsü: bu sayıyı kullanan Train ana / Dersler /
    /// İlerleme dipte kapsülün 58–78 pt üstünde bitiyordu; kabuk payıyla +57
    /// olurdu — sonra karesi henüz alınmadı). Classic'in yüzen şeridi yer
    /// ayırmaz; orada 96 aynen.
    static var pay: CGFloat { SKKabukSecimi.ortak.mod == .sk ? 0 : normalizeHeight(96) }
}

/// X111 — yüzen sekme kapsülünün altına giren kaydırma içeriği: iOS 26 sistem alt kenar efekti
/// (`.soft`). Kapsül camının ardında yarım okunan satır ve kapsülün altından taşan yazı bu efektle
/// yumuşar. iOS 26 altında efekt yok (dokunmaz). Kaydırma görünümünün KENDİSİNE uygulanır.
struct AltKenarSolmasi: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.scrollEdgeEffectStyle(.soft, for: .bottom)
        } else {
            content
        }
    }
}

