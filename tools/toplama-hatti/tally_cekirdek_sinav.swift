//
//  tally_cekirdek_sinav.swift — TallyCekirdegi'nin ÇALIŞAN sınavı (2026-09-10)
//
//  Nöbet (`tools/numbers/tally_icerik_guard.py` Y3/Y14) bu dosyayı çekirdekle
//  birlikte DERLER ve ÇALIŞTIRIR:
//      xcrun swiftc -O -o <tmp> CryptoHighway/Components/Tally/TallyCekirdegi.swift \
//                             tools/toplama-hatti/tally_cekirdek_sinav.swift && <tmp>
//  Çıkış 0 = bütün iddialar tuttu; 1 = bir iddia düştü (düşenler basılır).
//
//  Neden statik regex değil: "eşik 10 mu" sorusu VARLIK sorgusudur ve kördür.
//  Çalışan sınav DAVRANIŞI ölçer: 1. düğüme ilk zincir tek başına ULAŞIYOR MU.
//
//  ⚠ Bu dosya `CryptoHighway/` dışında durur: Xcode hedefine girmez, yalnız
//    nöbet derler. `@main` ile giriş noktası.
//

import Foundation

@main
enum TallyCekirdekSinavi {
    static var dusen: [String] = []
    static func iddia(_ kosul: Bool, _ ad: String) { if !kosul { dusen.append(ad) } }

    static func main() {
        let d = TallyHatti.dugumler
        let z = TallyTablosu.zincirBasamaklari

        // ── Y3 · ULAŞILABİLİRLİK — sayıyla, yorumla değil ────────────────────
        iddia(d.count == 8, "sekiz düğüm")
        iddia(zip(d, d.dropFirst()).allSatisfy { $0.esik < $1.esik }, "eşikler kesin artan")
        iddia(zip(d, d.dropFirst()).allSatisfy { $0.sira + 1 == $1.sira }, "sıralar ardışık")
        iddia(Set(d.map(\.sigilId)).count == d.count, "her düğümün nişanı ayrı")
        iddia(z.map(\.esik) == [1, 10, 100, 500, 1000], "zincir eşikleri başarım kataloğuyla aynı (1·10·100·500·1000)")
        iddia(zip(z, z.dropFirst()).allSatisfy { $0.vurus < $1.vurus }, "zincir vuruşları artan")
        let chain1 = z[0].vurus
        let chain10 = z[1].vurus
        iddia(d[0].esik <= chain1, "1. DÜĞÜM: ilk zincir tek başına ulaşır (ilk gün, ilk seans)")
        iddia(d[1].esik <= chain1 + chain10, "2. DÜĞÜM: 10 zincir ulaşır")
        iddia(d[2].esik <= chain1 + chain10 + TallyTablosu.yaldizVurusu, "3. DÜĞÜM: 10 zincir + ilk yaldız ulaşır")
        iddia(d[2].esik <= chain1 + chain10 + z[2].vurus, "3. DÜĞÜM: yaldızsız oyuncu 100 zincirle de ulaşır (ikinci yol)")
        iddia(TallyTablosu.zincirTavani >= d[4].esik, "5. DÜĞÜM: zincir tek başına ulaşır (1000 zincir)")
        iddia(TallyTablosu.zincirTavani < d[5].esik, "6. DÜĞÜM: zincir tek başına ULAŞAMAZ — koleksiyon şart")
        iddia(TallyHatti.sonEsik <= TallyTablosu.tavan, "son düğüm kaynak tavanının ALTINDA (büyük ödül ulaşılabilir)")
        iddia(TallyTablosu.tavan == 1190, "kaynak tavanı 1190 (210 + 450 + 380 + 150)")
        iddia(TallyHatti.sonEsik == 1000, "hattın tavanı 1000")

        // ── Düğüm hâlleri — geri sayımsız, kapanmaz ─────────────────────────
        iddia(TallyHatti.sonraki(vurus: 0)?.sira == 1, "0 vuruşta sıradaki 1. düğüm")
        iddia(TallyHatti.sonraki(vurus: 10)?.sira == 2, "10 vuruşta 1. ulaşıldı, sıradaki 2.")
        iddia(TallyHatti.sonraki(vurus: 999)?.sira == 8, "999'da sıradaki 8.")
        iddia(TallyHatti.sonraki(vurus: 1000) == nil, "1000'de hat biter — tavan cümlesi")
        iddia(TallyHatti.sonraki(vurus: 1190) == nil, "tavanın ötesinde de düğüm yok, sayım sürer")
        iddia(TallyHatti.ulasilan(vurus: 0) == 0, "0 vuruşta ulaşılan 0")
        iddia(TallyHatti.ulasilan(vurus: 60) == 3, "60 vuruşta üç düğüm")
        iddia(TallyHatti.ulasilan(vurus: 5000) == 8, "tavan üstünde sekiz")
        iddia(TallyHatti.durum(d[0], vurus: 60, cekilenler: [1]) == .cekildi, "çekilmiş düğüm ÇEKİLDİ")
        iddia(TallyHatti.durum(d[1], vurus: 60, cekilenler: [1]) == .bekliyor, "ulaşılmış çekilmemiş BEKLİYOR")
        iddia(TallyHatti.durum(d[3], vurus: 60, cekilenler: [1]) == .kilitli, "eşik altı KİLİTLİ")
        iddia(TallyHatti.bekleyenler(vurus: 60, cekilenler: [1, 2]).map(\.sira) == [3], "bekleyenler yalnız 3.")
        iddia(TallyHatti.bekleyenler(vurus: 1000, cekilenler: []).count == 8, "hiç çekilmemişse sekizi de bekler — süre şartı YOK")
        iddia(TallyHatti.bekleyenler(vurus: 0, cekilenler: []).isEmpty, "0 vuruşta bekleyen yok")
        iddia(TallyHatti.kilometreTasiMi(d[7]) && !TallyHatti.kilometreTasiMi(d[0]), "kilometre taşı yalnız SON düğüm")

        // ── Aileler — para hareketli aile YOK ────────────────────────────────
        iddia(TallyAilesi.allCases.map(\.rawValue) == ["chain", "gild", "relic", "line"], "dört aile, bu sırayla")
        iddia(TallyAilesi.chain.sunucuAdi == "CHAIN", "sunucu adı büyük harf")
        iddia(TallyTablosu.vurusHer(.chain) == nil, "zincir basamaklı — tek vuruş değeri yok")
        iddia(TallyTablosu.vurusHer(.gild) == 30 && TallyTablosu.vurusHer(.relic) == 10 && TallyTablosu.vurusHer(.line) == 50, "yaldız 30 · relik 10 · hat 50")

        // ── Y11 · Defter sunucudan; toplam yeniden üretilmiyorsa kırılım basılmaz ─
        let knots = d.map(\.esik)
        let olaylar = [
            TallyOlayi(family: "CHAIN", subject: "1", strokes: 10, at: "2026-09-10T00:00:00Z"),
            TallyOlayi(family: "CHAIN", subject: "10", strokes: 20, at: "2026-09-10T00:00:00Z"),
            TallyOlayi(family: "GILD", subject: "BUSHIDO_ENSO_BRUSH", strokes: 30, at: "2026-09-10T00:00:00Z"),
        ]
        let tutarli = TallyDefteri(strokes: 60, events: olaylar, drawn: [TallySigilKaydi(knot: 1, sigilId: "one-stroke", drawnAt: "2026-09-10T00:00:00Z")], ceiling: 1000, knots: knots)
        iddia(TallyDogrulama.tutarliMi(tutarli), "tutarlı defter tutarlı")
        iddia(TallyDogrulama.sunum(tutarli) == .kirilimla(tutarli), "tutarlı → kırılımla")
        iddia(TallyDogrulama.cekilenler(tutarli) == [1], "çekilenler sunucu kaydından")
        let sisik = TallyDefteri(strokes: 61, events: olaylar, drawn: [], ceiling: 1000, knots: knots)
        iddia(!TallyDogrulama.tutarliMi(sisik), "1 vuruş şişik toplam TUTARSIZ")
        iddia(TallyDogrulama.sunum(sisik) == .yalnizToplam(61), "tutarsız → yalnız toplam (banka gerçeği)")
        let yabanci = TallyDefteri(strokes: 60, events: olaylar + [TallyOlayi(family: "GOLD", subject: "x", strokes: 0, at: "")], drawn: [], ceiling: 1000, knots: knots)
        iddia(!TallyDogrulama.tutarliMi(yabanci), "sözlük dışı aile (GOLD) TUTARSIZ")
        let sifir = TallyDefteri(strokes: 60, events: olaylar + [TallyOlayi(family: "RELIC", subject: "x", strokes: 0, at: "")], drawn: [], ceiling: 1000, knots: knots)
        iddia(!TallyDogrulama.tutarliMi(sifir), "sıfır vuruşlu satır TUTARSIZ")
        let yanlisTablo = TallyDefteri(strokes: 60, events: olaylar, drawn: [], ceiling: 1000, knots: [10, 30, 60, 100, 200, 350, 600, 999])
        iddia(!TallyDogrulama.tutarliMi(yanlisTablo), "sunucu düğüm tablosu ayrışırsa TUTARSIZ (ayna)")
        let yanlisTavan = TallyDefteri(strokes: 60, events: olaylar, drawn: [], ceiling: 1400, knots: knots)
        iddia(!TallyDogrulama.tutarliMi(yanlisTavan), "tavan ayrışırsa TUTARSIZ")
        let tasan = TallyDefteri(strokes: 1, events: [TallyOlayi(family: "CHAIN", subject: "1", strokes: Int.max, at: ""), TallyOlayi(family: "CHAIN", subject: "10", strokes: 2, at: "")], drawn: [], ceiling: 1000, knots: knots)
        iddia(!TallyDogrulama.tutarliMi(tasan), "taşma sessizce yuvarlanmaz — TUTARSIZ")

        // ── Kutlama kartı — kanonik host, altın, yalnız son düğüm kilometre taşı ─
        let kart8 = TallyKutlama.kart(d[7])
        let kart1 = TallyKutlama.kart(d[0])
        iddia(kart8.isMilestone && !kart1.isMilestone, "yalnız 8. düğüm kilometre taşı")
        // Renk artık ÇEKİRDEKTE YOK: import etmeyen bir çekirdek rengi ancak HAM
        // KOPYA olarak taşıyabilirdi. Sınav bunun yerine kartın nişandan
        // doğduğunu ölçer; rengi şerit defterden söyler (nöbet Y14).
        iddia(kart8.icon == TallySigilleri.glif(d[7].sigilId), "kart glifi nişandan gelir")
        iddia(kart1.headerKey == "tally.title", "başlık anahtarı sözlükten")
        iddia(kart1.titleKey == "tally.sigil.one-stroke.name" && kart1.descKey == "tally.sigil.one-stroke.lore", "nişan anahtarları sözlükten")
        iddia(kart1.id == "tally-knot-1", "kart kimliği düğümden")
        iddia(kart8.icon == "checkmark.seal.fill", "glif tablodan")
        iddia(TallySigilleri.glif("yok-boyle-nisan") == "circle", "bilinmeyen nişan glifi nötr daire")

        // ── Y13 · 22 sayaç — para hareketli sayaç BAĞLANMAZ ──────────────────
        let t = TallySayaclari.tablo
        iddia(t.count == 22, "yirmi iki sayaç")
        iddia(Set(t.map(\.id)).count == 22, "sayaç kimlikleri tekil")
        iddia(TallySayaclari.karar("wealth-gold-1k")?.karar == .baglanmaz, "Gold sayacı BAĞLANMAZ (IAP)")
        iddia(TallySayaclari.karar("collector-100")?.karar == .baglanmaz, "toplam adet BAĞLANMAZ (Gold ile alınan kopyalar)")
        iddia(t.filter { $0.id.hasPrefix("forge-") }.allSatisfy { $0.karar == .baglanmaz }, "Reforge sayaçları BAĞLANMAZ (bedel Gold)")
        iddia(t.filter { $0.id.hasPrefix("wealth-") }.allSatisfy { $0.karar == .baglanmaz }, "bakiye sayaçları BAĞLANMAZ")
        iddia(t.filter { $0.id.hasPrefix("streak-") }.allSatisfy { $0.karar == .baglanmaz }, "streak kendi rayını öder — BAĞLANMAZ")
        iddia(t.filter { $0.id.hasPrefix("combat-aps") }.allSatisfy { $0.karar == .baglanmaz }, "APS sıralama ekseni — BAĞLANMAZ")
        iddia(t.filter { $0.id.hasPrefix("combat-chains") || $0.id == "combat-first-omegatsu" }.allSatisfy { $0.karar == .bagli && $0.aile == .chain }, "zincir sayaçları BAĞLI · chain")
        iddia(t.filter { $0.id.hasPrefix("collector-master") }.allSatisfy { $0.karar == .sartli && $0.aile == .relic }, "Master sayaçları ŞARTLI · relic (EARNED_* kapısı)")
        iddia(t.filter { $0.karar == .baglanmaz }.allSatisfy { $0.aile == nil }, "BAĞLANMAZ sayacın ailesi yok")
        iddia(t.filter { $0.karar != .baglanmaz }.allSatisfy { $0.aile != nil }, "BAĞLI/ŞARTLI sayacın ailesi var")
        iddia(TallySayaclari.kasayaBaglilar.count == 7, "kasaya yazan 7 sayaç (5 BAĞLI + 2 ŞARTLI)")
        iddia(TallySayaclari.karar("yok-boyle-sayac") == nil, "bilinmeyen sayaç karar üretmez")

        if dusen.isEmpty {
            print("✅ TALLY ÇEKİRDEK SINAVI — bütün iddialar tuttu")
            exit(0)
        }
        print("✕ TALLY ÇEKİRDEK SINAVI — \(dusen.count) iddia düştü:")
        for s in dusen { print("   🔴 \(s)") }
        exit(1)
    }
}
