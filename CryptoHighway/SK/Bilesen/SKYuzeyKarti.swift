//
//  SKYuzeyKarti.swift
//  CryptoHighway · Satoshi's Keyboard · iki katman kuralının KART sarmalayıcısı
//  (M1-E · E-1, mimari notu §4)
//
//  ═══ KURAL ════════════════════════════════════════════════════════════════
//  Plan §0.3 (yerleşim B): *"yüzey: değer, etiket, aksiyon, tek satır durum;
//  açıklama ⓘ'de"* — ve *"kalan ekranlar Swift'te BİLEŞEN kuralıyla"*.
//  `SKIkiKatman.swift` üç yüzey öğesini verdi (etiket · değer · durum);
//  KARTIN kendisi eksikti: 70 `cardStyle()` çağrısı başlığını, ⓘ'sini ve
//  rozetini her seferinde elle diziyor, çoğu içine iki-üç satır nesir
//  koyuyordu (D3: iki satırı geçen nesir ⓘ'ye).
//
//  ═══ NE VERİR ═════════════════════════════════════════════════════════════
//   · Malzeme: `cardStyle()` — kanonun kendisi, yeniden çizilmez (Classic'te
//     aynı kabuk; köşe/dolgu `RDLOlcu`/`kartZemini`den, temaya bağlı).
//   · Başlık satırı: `.kartBasligi` rolü (14 · 700 · 0,04 em) + isteğe bağlı
//     ⓘ (`SKBilgiDugmesi`, katalogda yoksa çizilmez) + isteğe bağlı rozet
//     (`SKRozet`, sağa yaslı).
//   · Gövde yuvası: `@ViewBuilder govde`.
//   · İç boşluk: `RDLOlcu.kartIcBosluk` (12) ya da `yogun: true` → 10
//     (terminalin yoğun kartları).
//   · Vurgu kenarı (Brif 543): `vurgu: .rdlAmber` → pilotun çağrı kartı
//     (P03 `.cagri`); varsayılan `nil` bugünkü görünümü değiştirmez.
//
//  ⚠ NESİR YUVASI YOK. Açıklama yazmanın yolu `bilgi:` kimliğidir; kart
//    başlığının altına bir paragraf koymak istiyorsan o paragraf ⓘ
//    sayfasıdır (`ch.<ekran>.<kart>`, ev Server). `sk_iki_katman_guard`
//    gövdede sınırsız `lineLimit` paragrafı bulursa kırmızı.
//  ⚠ BAŞLIK OPSİYONELDİR: başlıksız kart (ör. tek satırlık durum kutusu)
//    yalnız malzeme + boşluk alır — `cardStyle()`ın yerine geçer, üstüne
//    boş bir satır eklemez.
//

import SwiftUI

struct SKYuzeyKarti<Govde: View>: View {
    var baslik: String? = nil
    /// Başlığın dil anahtarı; `baslik` varsayılan metindir.
    var dilAnahtari: String? = nil
    /// ⓘ sayfası kimliği (`ch.activity.truemind` gibi). Katalogda yoksa ⓘ yok.
    var bilgi: String? = nil
    /// Sağdaki rozet — `LIVE` · `VIRTUAL $` · `CARAVAN · OFFICIAL`.
    var rozet: SKRozet? = nil
    /// Terminalin yoğun kartları (iç boşluk 10).
    var yogun: Bool = false
    /// Kart aksanı — `cardStyle(accent:)`; varsayılan vurgu.
    var aksan: Color = .rdlVurgu
    /// Vurgu kenarı (Brif 543): pilot `.cagri{border-color:var(--amber)}` (P03-T014:26) — 1 pt dolu
    /// kenar. `nil` (varsayılan) → bugünkü kart birebir; öteki modüller değişmez.
    var vurgu: Color? = nil
    /// #443: başlık bir CÜMLE ise (Train ders başlığı, sunucu dilli) sarar, küçülmez (`skSatirSarar`). Varsayılan
    /// `false` → etiket başlıklar tek satır sözleşmesinde kalır, öteki kartlar birebir.
    var baslikSarar: Bool = false
    @ViewBuilder let govde: () -> Govde

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            if baslik != nil || rozet != nil {
                HStack(alignment: baslikSarar ? .firstTextBaseline : .center, spacing: normalizeWidth(6)) {
                    if let baslik {
                        if baslikSarar {
                            Text(dilAnahtari.map { AppLocale.t($0, value: baslik) } ?? baslik)
                                .rdlYazi(.kartBasligi)
                                .foregroundStyle(Color.rdlMetin)
                                .skSatirSarar()
                                .layoutPriority(1)   // Spacer'la eni paylaşmaz: cümle tüm satırı kullanır
                        } else {
                            Text(dilAnahtari.map { AppLocale.t($0, value: baslik) } ?? baslik)
                                .rdlYazi(.kartBasligi)
                                .foregroundStyle(Color.rdlMetin)
                                .skTekSatir()
                        }
                    }
                    if let bilgi {
                        SKBilgiDugmesi(kimlik: bilgi)
                    }
                    Spacer(minLength: 0)
                    if let rozet {
                        rozet
                    }
                }
            }
            govde()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(yogun ? RDLOlcu.yogunKartIcBosluk : RDLOlcu.kartIcBosluk)
        .cardStyle(accent: aksan)
        .overlay {
            if let vurgu {
                RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(vurgu, lineWidth: 1)
            }
        }
    }
}
