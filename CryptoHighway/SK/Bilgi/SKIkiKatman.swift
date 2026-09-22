//
//  SKIkiKatman.swift
//  CryptoHighway · Satoshi's Keyboard · iki katman kuralı (M1-B3)
//
//  ═══ KURAL (plan §0.3 · CryptoTerminal yerleşim B) ════════════════════════
//  *"Yüzey: değer, etiket, aksiyon, tek satır durum. Açıklama: ait olduğu
//   öğenin ⓘ sheet'inde. ⓘ cümlenin yerinde kalır."*
//
//  ═══ NİYE BİLEŞEN, NİYE ÜSLUP DEĞİL ═══════════════════════════════════════
//  Bir üslup kuralı her ekranda yeniden hatırlanmak zorundadır ve bir gün
//  hatırlanmaz. Bir BİLEŞEN kuralı yapısal yapar: `SKYuzeyEtiketi`nin
//  açıklama yazacak bir yuvası YOKTUR — açıklamayı ekrana koymanın yolu
//  kapalıdır, unutulacak bir şey kalmaz.
//
//  ═══ TEK SATIR SÖZLEŞMESİ ════════════════════════════════════════════════
//  `lineLimit(1)` + `minimumScaleFactor(0.76)`. İki sayı da karardır:
//   · Bir etiket KIRILMAZ — iki satıra düşen bir etiket yanındaki değerin
//     hizasını bozar ve kart yüksekliğini oynatır (M0'da ölçüldü).
//   · 0,76 tabanı TR için: TR dizeleri EN'in ~1,3 katına çıkabiliyor
//     (`kisa_yuva_tasma_guard`ın kendi ölçümü) ve 1/1,3 ≈ 0,77. Altına
//     inen bir taban okunaksızlığı gizlemek olurdu; üstü kırpardı.
//
//  ⚠ BU DOSYA `Text`E DEĞİL, ROLE BAĞLIDIR. Rol tablosu §0.3'tedir ve
//    `RDLYaziRolu` onu taşır; buradaki bileşenler yalnız o rolleri ÇAĞIRIR.
//    Punto burada yazılı olsaydı rol tablosunun ikinci bir kopyası doğardı.
//

import SwiftUI

// MARK: - Tek satır sözleşmesi

extension View {
    /// Tek satır sözleşmesi. Kırılmaması KARAR olan her yazı bundan geçer:
    /// etiket · değer · başlık · rozet · satır durumu.
    func skTekSatir() -> some View {
        self.lineLimit(1).minimumScaleFactor(SKMetinSozlesmesi.asgariOlcek)
    }
}

enum SKMetinSozlesmesi {
    /// Tek yer. Değişecekse burada değişir ve `metin_sigma_guard` bunu ölçer.
    static let asgariOlcek: CGFloat = 0.76
}

// MARK: - Yüzey öğeleri

/// Etiket (eyebrow) + isteğe bağlı ⓘ. Açıklama yuvası YOKTUR.
///
/// `bilgi` bir sayfa kimliğidir; katalogda karşılığı yoksa ⓘ çizilmez
/// (`SKBilgiDugmesi`in kendi kararı) — sarkan bir düğme doğmaz.
struct SKYuzeyEtiketi: View {
    let metin: String
    var dilAnahtari: String?
    var bilgi: String?
    var canli: [SKCanliDeger] = []

    var body: some View {
        HStack(spacing: normalizeWidth(6)) {
            Text(dilAnahtari.map { AppLocale.t($0, value: metin) } ?? metin)
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            if let bilgi {
                SKBilgiDugmesi(kimlik: bilgi, canli: canli)
            }
        }
    }
}

/// Kart ya da ekran başındaki büyük değer. Sayı kırılmaz, küçülür.
///
/// MÜHÜR 2026-09-22 — `SKYuzeyDegeri`nin BUGÜN ÇAĞRISI YOK, ve bu bir
/// eksik değil bir SIRA.
/// Büyük değer yüzeyleri (kart değeri 18 / ekran başı 20) M1-D'nin
/// CryptoTerminal'inde doğuyor; rol tablosu §0.3'te zaten KARAR. Emsal
/// `RDLYazi.swift`in kendi başlığı: *"Yeni rollerin BUGÜN ÇAĞRISI YOK …
/// kural önce ölçülebilir hâle gelir, sonra yüzeyler ona göçer."*
/// Kardeşleri `SKYuzeyEtiketi` ve `SKYuzeyDurumu` `SKBilgiSayfasi`nin canlı
/// satırında çağrılıyor; bu üçlünün sonuncusu M1-D'de bağlanır.
struct SKYuzeyDegeri: View {
    let metin: String
    var renk: Color = .rdlMetin

    var body: some View {
        Text(metin)
            .rdlYazi(.buyukDeger)
            .foregroundStyle(renk)
            .skTekSatir()
    }
}

/// Tek satır durum — *"No open position"*, `OFFLINE`, `● LIVE DATA · VIRTUAL $`.
/// Yüzeyde kalan tek cümlelik hâl; gerisi ⓘ'dedir.
struct SKYuzeyDurumu: View {
    let metin: String
    var dilAnahtari: String?
    var renk: Color = .rdlSoluk

    var body: some View {
        Text(dilAnahtari.map { AppLocale.t($0, value: metin) } ?? metin)
            .rdlYazi(.satirMetni)
            .foregroundStyle(renk)
            .skTekSatir()
    }
}
