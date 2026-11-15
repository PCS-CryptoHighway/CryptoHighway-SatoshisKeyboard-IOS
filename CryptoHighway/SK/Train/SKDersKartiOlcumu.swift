//
//  SKDersKartiOlcumu.swift
//  CryptoHighway · Satoshi's Keyboard · X283 + Onay 285 (b) sığma ölçümü — ders kartı (YALNIZ DEBUG)
//
//  ═══ NE · NİYE ═════════════════════════════════════════════════════════════
//  X283 (Onay 285 NOT-7): DERSLER listesinde EN ders başlıkları tür rozetiyle aynı satırda küçülüyor (karede ≈ 0,94–0,98).
//  Onay 285 (b): kart süre satırı `sk.train.kart.bitis.pozisyon` yeni baytı (EN 43) 375 pt'de küçülmeden sığıyor mu.
//  `-sk_ders_olcum` ile `SKDersListesi` ilk HEPSİ yüklemesinden sonra çağırır: kartlar SUNUCUNUN o anki cevabı (test
//  hesabı, `Accept-Language`; fikstür yok, yazım yok). Çizim `SKP10GenislikOlcumu` emsali: `Normalize.olcumBoyutu` +
//  ImageRenderer + `SKTekSatirOlcumu` (gereken ölçek; hükmü çizim verir). Cihazlar mini 375×728 · SE 375×647 · 402 kıyas.
//
//  Başlık satırı = kartın KENDİ kurucusu (`SKYuzeyKarti` başlık + ⓘ, `SKDersKarti` ile aynı argümanlar; X283'ten önce
//  rozet de bu satırdaydı — önce ölçümü rozetliydi). Satırın en uzun yazısı başlıktır. Süre satırı = kartın satırıyla aynı rol (`.etiket` ·
//  `monospacedDigit` · `skTekSatir`); kök «Bugünün dersi» (`SKTrainKoku.dersKarti`) ve oynatıcı başlık kartı
//  (`SKDersOynatici`) AYNI yuva: kaydırma `normalize(12)` + `SKYuzeyKarti` iç boşluğu.
//  Sonuç `SK_KARE_DIZIN/<dil>-ders-olcum.txt` (yoksa yalnız NSLog `X283-DERS`). Release'te derlenmez.
//

#if DEBUG
import SwiftUI

@MainActor
enum SKDersKartiOlcumu {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_ders_olcum") }
    private static var yapildi = false

    static let cihazlar: [(ad: String, alan: CGSize)] = [("mini", CGSize(width: 375, height: 728)),
                                                         ("se", CGSize(width: 375, height: 647)),
                                                         ("ref402", CGSize(width: 402, height: 778))]

    /// Bir kez (liste her süzgeçte yeniden yüklenir).
    static func olcBirKez(_ dersler: [SKTrainDersKartiDTO]) {
        guard acik, !yapildi, !dersler.isEmpty else { return }
        yapildi = true
        let metin = olc(dersler)
        metin.split(separator: "\n").forEach { NSLog("X283-DERS %@", String($0)) }
        if let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] {
            let dil = AppLocale.paraDili == .tr ? "tr" : "en"
            try? metin.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil)-ders-olcum.txt"), atomically: true, encoding: .utf8)
        }
    }

    /// `cihaz|ne|kimlik|ölçek%|harf|metin` satırları; ölçek = satırın en uzun yazısının gereken ölçeği (100 = tam).
    static func olc(_ dersler: [SKTrainDersKartiDTO]) -> String {
        var satirlar: [String] = []
        for c in cihazlar {
            Normalize.olcumBoyutu = c.alan
            let w = c.alan.width - 2 * normalize(12)
            for d in dersler {
                let baslik = enUzunOlcek(AnyView(
                    SKYuzeyKarti(baslik: d.baslik, bilgi: SKDersOynatici.bilgiKimligi(d.id)) { EmptyView() }), w)
                satirlar.append([c.ad, "baslik", d.id, yuzde(baslik), "\(d.baslik.count)", d.baslik + " · " + d.tur.metin].joined(separator: "|"))
                if let sure = SKDersKarti.sureMetni(d) {
                    satirlar.append([c.ad, "sure", d.id, yuzde(sureOlcek(sure, w)), "\(sure.count)", sure].joined(separator: "|"))
                }
            }
            // Onay 285 (b): yeni bayt, listede P08 kartı olmasa da (katalogdaki değer).
            let bitis = AppLocale.t("sk.train.kart.bitis.pozisyon")
            satirlar.append([c.ad, "bitis", "katalog", yuzde(sureOlcek(bitis, w)), "\(bitis.count)", bitis].joined(separator: "|"))
            Normalize.olcumBoyutu = nil
        }
        return satirlar.joined(separator: "\n")
    }

    private static func sureOlcek(_ metin: String, _ w: CGFloat) -> Double? {
        enUzunOlcek(AnyView(SKYuzeyKarti {
            Text(verbatim: metin)
                .rdlYazi(.etiket)
                .monospacedDigit()
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
        }), w)
    }

    /// Görünümü `w` genişliğinde çizer; en geniş doğal yazının ölçeği (`nil` = çizilemedi → ölçülemedi).
    private static func enUzunOlcek(_ v: AnyView, _ w: CGFloat) -> Double? {
        SKTekSatirOlcumu.basla()
        let r = ImageRenderer(content: v.frame(width: w).fixedSize(horizontal: false, vertical: true)
            .background(Color.rdlZemin).environment(\.colorScheme, .dark))
        r.proposedSize = ProposedViewSize(width: w, height: nil)
        r.scale = 3
        let resim = r.uiImage
        let k = SKTekSatirOlcumu.bitir()
        guard resim != nil, let en = k.max(by: { $0.dogal < $1.dogal }) else { return nil }
        return min(1, en.olcek)
    }

    private static func yuzde(_ o: Double?) -> String { o.map { "\(Int(($0 * 100).rounded()))" } ?? "olculemedi" }
}
#endif
