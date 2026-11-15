// sk_p08_pozisyon_guard D — P08 pozisyon saf çekirdeği + DTO çözümü (I-P08a). Nöbet kesitlerle derler:
// `SKP08Saf` (P08-SAF bloğu) + `SKTrainTasfiye*` (modeller) + `SKHamJSON`. Argüman: fikstür JSON yolu.
import Foundation

@main
struct P08PozisyonProbe {
    static var iddia = 0
    static var dusen = 0

    static func bak(_ ad: String, _ kosul: Bool) {
        iddia += 1
        if !kosul { dusen += 1; print("✕ \(ad)") }
    }

    static func yakin(_ a: Double?, _ b: Double, _ e: Double = 1e-9) -> Bool {
        guard let a else { return false }
        return abs(a - b) <= e
    }

    static func nesne(_ h: SKHamJSON) -> [String: SKHamJSON]? {
        if case .nesne(let o) = h { return o }
        return nil
    }

    static func main() {
        let yol = CommandLine.arguments[1]
        guard let veri = FileManager.default.contents(atPath: yol),
              let f = try? JSONDecoder().decode(SKHamJSON.self, from: veri) else {
            print("✕ fikstür okunamadı"); print("IDDIA 0 DUSEN 1"); exit(1)
        }
        let gr = f["gorunur"], bz = f["bozuk"], on = f["onizleme"]

        // D1 · görünür durum — canlı (S-P08 şeması)
        let c = SKTrainTasfiyeGorunurDurumu(nesne(gr["canli"]))
        bak("D1 canlı çözülür", c != nil)
        bak("D1 iskelet", c?.yon == .long && c?.kaldirac == 50 && c?.teminatP1x == 10_000 && c?.buyuklukP1x == 500_000)
        bak("D1 çizgi sunucunun", yakin(c?.tasfiyeFiyati, 64000 * (1 - 1 / 50.0) / (1 - 0.004), 1e-6))
        bak("D1 canlı alanlar", c?.canliVar == true && c?.markFiyat == 64640 && c?.sonIslem == 64641.5)
        bak("D1 pilot +%1 net +$39,95", c?.kzNetP1x == 3995 && c?.ucretP1x == 1005)
        bak("D1 bant veri", c?.bant == .veri && c?.uyari == false && c?.tasfiyeBekliyor == false)
        bak("D1 atr + eşik + ölçek", c?.atr.deger == 320.5 && c?.atr.kesik == false && c?.esikAtr.uyari == 1 && c?.esikAtr.veri == 3
            && c?.olcekAtr == 6)
        bak("D1 funding boş", c?.funding.netP1x == 0 && c?.funding.satirlar.isEmpty == true && c?.funding.sonrakiMs == 1_762_070_400_000)

        // D2 · canlı yok → iskelet aynı, canlı alanlar nil
        let o = SKTrainTasfiyeGorunurDurumu(nesne(gr["cevrimdisi"]))
        bak("D2 OFFLINE çözülür", o != nil && o?.kaldirac == 50 && o?.giris == 64000)
        bak("D2 canlı alan yok", o?.canliVar == false && o?.markFiyat == nil && o?.mesafe == nil && o?.bant == nil && o?.kzNetP1x == nil
            && o?.tasfiyeBekliyor == nil)

        // D3 · tasfiye bekliyor (short) + funding satırları + kesik ATR + ATR'siz bant
        let t = SKTrainTasfiyeGorunurDurumu(nesne(gr["tasfiye"]))
        bak("D3 short tasfiye bekliyor", t?.yon == .short && t?.tasfiyeBekliyor == true && t?.bant == .zarar && t?.uyari == true)
        bak("D3 eksi K/Z", t?.kzNetP1x == -10_500)
        let fu = SKTrainTasfiyeGorunurDurumu(nesne(gr["funding"]))
        bak("D3 funding satırları", fu?.funding.satirlar.count == 2 && fu?.funding.netP1x == -125
            && fu?.funding.satirlar.first?.tutarP1x == -50 && fu?.funding.satirlar.last?.kaynak == "funding:1762070400000")
        bak("D3 kesik ATR", fu?.atr.kesik == true)
        let az = SKTrainTasfiyeGorunurDurumu(nesne(gr["atrsiz"]))
        bak("D3 bant yok ama canlı", az?.bant == nil && az?.canliVar == true && az?.mesafe?.atr == nil)
        let yc = SKTrainTasfiyeGorunurDurumu(nesne(gr["yarimCanli"]))
        bak("D3 yarım canlı OFFLINE", yc != nil && yc?.markFiyat != nil && yc?.canliVar == false)
        bak("D3 nil girdi", SKTrainTasfiyeGorunurDurumu(nil) == nil)

        // D4 · bozuk → nil (uydurma yok)
        for ad in ["yonYok", "kaldiracKesirli", "olcekSifir", "esikYok", "fundingSatirBozuk", "fundingAniYok", "atrYok"] {
            bak("D4 bozuk \(ad) → nil", SKTrainTasfiyeGorunurDurumu(nesne(bz[ad])) == nil)
        }

        // D5 · önizleme dalları
        guard case .acilis(let a)? = SKTrainTasfiyeOnizlemesi(on["acilis"]) else {
            bak("D5 açılış çözülür", false); son(); return
        }
        bak("D5 açılış", a.secim.yon == .long && a.secim.kaldirac == 25 && a.secim.teminat == 100 && a.buyuklukP1x == 250_000
            && a.acilisUcretiP1x == 250 && a.bakiyeP1x == 100_000)
        bak("D5 seçenekler sunucunun", a.secenekler.kaldiracMin == 1 && a.secenekler.kaldiracMax == 50 && a.secenekler.teminatlar == [50, 100, 250]
            && a.varsayilan == a.secim)
        bak("D5 açılış canlı", a.canli?.sonIslem == 64210.5 && a.canli?.mark == 64205.2 && a.mesafe?.atr == 2.31 && a.bakiyeYeter == true
            && a.red == false && a.atr == 1000)
        guard case .acilis(let ao)? = SKTrainTasfiyeOnizlemesi(on["acilisOff"]) else { bak("D5 off çözülür", false); son(); return }
        bak("D5 açılış OFFLINE", ao.canli == nil && ao.tasfiyeFiyati == nil && ao.mesafe == nil && ao.adet == nil && ao.bakiyeYeter == nil)
        guard case .acilis(let ay)? = SKTrainTasfiyeOnizlemesi(on["acilisYetmez"]),
              case .acilis(let a1)? = SKTrainTasfiyeOnizlemesi(on["acilisBir"]),
              case .acilis(let ar)? = SKTrainTasfiyeOnizlemesi(on["acilisRed"]) else { bak("D5 dallar çözülür", false); son(); return }
        bak("D5 1x LONG çizgi 0", a1.tasfiyeFiyati == 0)
        guard case .kaldirac(let ks)? = SKTrainTasfiyeOnizlemesi(on["kisildi"]),
              case .kaldirac(let kr)? = SKTrainTasfiyeOnizlemesi(on["red"]),
              case .kaldirac(let km)? = SKTrainTasfiyeOnizlemesi(on["markYok"]) else { bak("D5 kaldıraç çözülür", false); son(); return }
        bak("D5 kısıldı", ks.istenen == 1 && ks.kaldirac == 4 && ks.kisildi && ks.red == false && ks.ekTeminatP1x == 52_500
            && ks.mevcut.kaldirac == 25 && ks.teminatP1x == 62_500)
        bak("D5 RED", kr.red == true && kr.istenen == 50 && kr.mesafe == nil && kr.ekTeminatP1x == -5_000)
        bak("D5 mark yok red nil", km.red == nil && km.canli == nil)
        for ad in ["yanlisKalip", "bilinmezDal", "acilisEksik", "teminatBozuk", "kaldiracEksik"] {
            bak("D5 \(ad) nil", SKTrainTasfiyeOnizlemesi(on[ad]) == nil)
        }

        // D6 · OPEN kapısı (KARAR 97 sırası)
        bak("D6 önizleme yok", SKP08Saf.acilisBeklemesi(nil, saatOturuyor: false) == .onizlemeYok)
        bak("D6 OFFLINE", SKP08Saf.acilisBeklemesi(ao, saatOturuyor: false) == .cevrimdisi)
        bak("D6 OFFLINE saatten önce", SKP08Saf.acilisBeklemesi(ao, saatOturuyor: true) == .cevrimdisi)
        bak("D6 RED", SKP08Saf.acilisBeklemesi(ar, saatOturuyor: false) == .reddedildi)
        bak("D6 RED saat ve bakiyeden önce", SKP08Saf.acilisBeklemesi(ar, saatOturuyor: true) == .reddedildi)
        bak("D6 saat oturuyor", SKP08Saf.acilisBeklemesi(a, saatOturuyor: true) == .saatOturuyor)
        bak("D6 saat bakiyeden önce", SKP08Saf.acilisBeklemesi(ay, saatOturuyor: true) == .saatOturuyor)
        bak("D6 bakiye yetmez", SKP08Saf.acilisBeklemesi(ay, saatOturuyor: false) == .yetersiz)
        bak("D6 açık", SKP08Saf.acilisBeklemesi(a, saatOturuyor: false) == nil)
        bak("D6 1x LONG açılabilir", SKP08Saf.acilisBeklemesi(a1, saatOturuyor: false) == nil)
        bak("D6 eşleşir", SKP08Saf.eslesir(a, yon: .long, kaldirac: 25, teminat: 100))
        bak("D6 yön değişti", !SKP08Saf.eslesir(a, yon: .short, kaldirac: 25, teminat: 100))
        bak("D6 kaldıraç değişti", !SKP08Saf.eslesir(a, yon: .long, kaldirac: 26, teminat: 100))
        bak("D6 teminat değişti", !SKP08Saf.eslesir(a, yon: .long, kaldirac: 25, teminat: 250))

        // D7 · ara hâller (§3 ders 4)
        guard let c, let t, let fu, let o else { son(); return }
        bak("D7 tasfiye ediliyor", SKP08Saf.araHal(t, simdiMs: 0) == .tasfiyeEdiliyor)
        bak("D7 tasfiye funding'den önce", SKP08Saf.araHal(t, simdiMs: 9e12) == .tasfiyeEdiliyor)
        bak("D7 funding anı geçti", SKP08Saf.araHal(c, simdiMs: 1_762_070_400_000) == .fundingBekliyor)
        bak("D7 funding anı gelmedi", SKP08Saf.araHal(c, simdiMs: 1_762_070_399_999) == nil)
        bak("D7 OFFLINE'da funding sayar", SKP08Saf.araHal(o, simdiMs: 1_762_070_400_001) == .fundingBekliyor)
        bak("D7 sonraki an ileride", SKP08Saf.araHal(fu, simdiMs: 1_762_070_400_001) == nil)
        bak("D7 NaN saat", SKP08Saf.araHal(c, simdiMs: .nan) == nil)

        // D8 · gösterge (pilot gauge)
        bak("D8 0 ATR boş", SKP08Saf.gostergeOrani(nil, olcek: 6) == 0)
        bak("D8 3 ATR yarı", yakin(SKP08Saf.gostergeOrani(3, olcek: 6), 0.5))
        bak("D8 taşan doldu", SKP08Saf.gostergeOrani(40, olcek: 6) == 1)
        bak("D8 küçük %2", SKP08Saf.gostergeOrani(0.01, olcek: 6) == 0.02)
        bak("D8 eksi %2", SKP08Saf.gostergeOrani(-1, olcek: 6) == 0.02)
        bak("D8 ölçek 0", SKP08Saf.gostergeOrani(3, olcek: 0) == 0)
        bak("D8 çentik 1", yakin(SKP08Saf.centikOrani(1, olcek: 6), 1 / 6.0))
        bak("D8 çentik 3", yakin(SKP08Saf.centikOrani(3, olcek: 6), 0.5))
        bak("D8 çentik dışı", SKP08Saf.centikOrani(6, olcek: 6) == nil && SKP08Saf.centikOrani(0, olcek: 6) == nil)

        // D9 · kaydırıcı
        bak("D9 sol 1", SKP08Saf.kaldiracDegeri(oran: 0, min: 1, max: 50, adim: 1) == 1)
        bak("D9 sağ 50", SKP08Saf.kaldiracDegeri(oran: 1, min: 1, max: 50, adim: 1) == 50)
        bak("D9 orta 25", SKP08Saf.kaldiracDegeri(oran: 0.5, min: 1, max: 50, adim: 1) == 26 || SKP08Saf.kaldiracDegeri(oran: 0.5, min: 1, max: 50, adim: 1) == 25)
        bak("D9 taşan kırpılır", SKP08Saf.kaldiracDegeri(oran: 1.7, min: 1, max: 50, adim: 1) == 50
            && SKP08Saf.kaldiracDegeri(oran: -0.3, min: 1, max: 50, adim: 1) == 1)
        bak("D9 adım 5", SKP08Saf.kaldiracDegeri(oran: 0.5, min: 0, max: 50, adim: 5) == 25)
        bak("D9 bölünmeyen adım son tam adımda", SKP08Saf.kaldiracDegeri(oran: 1, min: 0, max: 10, adim: 4) == 8
            && SKP08Saf.kaldiracDegeri(oran: 0.9, min: 0, max: 10, adim: 4) == 8)
        bak("D9 NaN nil", SKP08Saf.kaldiracDegeri(oran: .nan, min: 1, max: 50, adim: 1) == nil)
        bak("D9 bozuk aralık nil", SKP08Saf.kaldiracDegeri(oran: 0.5, min: 50, max: 1, adim: 1) == nil
            && SKP08Saf.kaldiracDegeri(oran: 0.5, min: 1, max: 50, adim: 0) == nil)
        bak("D9 oran", yakin(SKP08Saf.kaldiracOrani(25, min: 1, max: 50), 24 / 49.0) && SKP08Saf.kaldiracOrani(5, min: 5, max: 5) == 0)
        bak("D9 adımla", SKP08Saf.adimla(50, yon: 1, min: 1, max: 50, adim: 1) == 50 && SKP08Saf.adimla(1, yon: -1, min: 1, max: 50, adim: 1) == 1
            && SKP08Saf.adimla(25, yon: 1, min: 1, max: 50, adim: 1) == 26)
        bak("D9 yatay baskın", SKP08Saf.yatayBaskin(dx: 12, dy: 3) && SKP08Saf.yatayBaskin(dx: -12, dy: 3))
        bak("D9 dikey sayfaya kalır", !SKP08Saf.yatayBaskin(dx: 3, dy: 12) && !SKP08Saf.yatayBaskin(dx: 2, dy: -40)
            && !SKP08Saf.yatayBaskin(dx: 8, dy: 8) && !SKP08Saf.yatayBaskin(dx: .nan, dy: 0))
        bak("D9 teminatlar", SKP08Saf.teminatlar("250, 50,100") == [50, 100, 250])
        bak("D9 teminat bozuk", SKP08Saf.teminatlar("50,x,100") == nil && SKP08Saf.teminatlar("") == nil && SKP08Saf.teminatlar("50,-1") == nil)

        // D10 · kaldıraç notu + karar kapısı
        if case .kaldirac(let rk)? = SKTrainTasfiyeOnizlemesi(on["redKisildi"]) {
            bak("D10 RED kısıldıyı ezer", SKP08Saf.kaldiracNotu(rk, taslak: 1) == .reddedildi)
        } else {
            bak("D10 RED+kısıldı çözülür", false)
        }
        bak("D10 kısıldı notu", SKP08Saf.kaldiracNotu(ks, taslak: 1) == .kisildi(4))
        bak("D10 RED notu", SKP08Saf.kaldiracNotu(kr, taslak: 50) == .reddedildi)
        bak("D10 mark yok sus", SKP08Saf.kaldiracNotu(km, taslak: 1) == .kisildi(4))
        bak("D10 bayat önizleme sus", SKP08Saf.kaldiracNotu(ks, taslak: 2) == nil && SKP08Saf.kaldiracNotu(nil, taslak: 1) == nil)
        bak("D10 taslak yok sus", SKP08Saf.kaldiracNotu(ks, taslak: nil) == nil)
        bak("D10 RED gönderilmez", !SKP08Saf.kaldiracGonderilir(kr, hedef: 50, simdiki: 25))
        bak("D10 aynı değer gönderilmez", !SKP08Saf.kaldiracGonderilir(nil, hedef: 25, simdiki: 25))
        bak("D10 kısıldı gönderilir", SKP08Saf.kaldiracGonderilir(ks, hedef: 1, simdiki: 25))
        bak("D10 red nil gönderilir", SKP08Saf.kaldiracGonderilir(km, hedef: 1, simdiki: 25))
        bak("D10 önizlemesiz gönderilir", SKP08Saf.kaldiracGonderilir(nil, hedef: 40, simdiki: 25))
        bak("D10 başka değerin RED'i engellemez", SKP08Saf.kaldiracGonderilir(kr, hedef: 40, simdiki: 25))

        // D11 · gövdeler = Server katı şemaları
        bak("D11 açılış gövdesi", SKP08Saf.acilisGovdesi(yon: .short, kaldirac: 50, teminat: 250)
            == ["yon": .metin("short"), "kaldirac": .sayi(50), "teminat": .sayi(250)])
        bak("D11 kaldıraç gövdesi", SKP08Saf.kaldiracGovdesi(40) == ["islem": .metin("kaldirac"), "kaldirac": .sayi(40)])
        bak("D11 kapat gövdesi", SKP08Saf.kapatGovdesi == ["islem": .metin("kapat")])

        // D12 · canlı rozet
        // KARAR 97 Ek 1 · X252: rozet ekrandaki sayının hâli; hiçbir hâlde `nil` (spot akışa düşüş) yok.
        func rz(_ g: SKTrainTasfiyeGorunurDurumu?, _ e: SKTrainTasfiyeOnizlemesi.Acilis?, hata: Bool = false,
                istenir: Bool = true) -> SKBeslemeDurumu {
            SKP08Saf.canli(pozisyon: g, okumaDustu: false, eslesen: e, onizlemeOkunamadi: hata, istenebilir: istenir)
        }
        bak("D12 pozisyon canlı", rz(c, nil) == .canli && rz(c, ao, hata: true, istenir: false) == .canli)
        bak("D12 pozisyon OFFLINE", rz(o, a) == .cevrimdisi)
        bak("D12 pozisyonda okuma düştü = OFFLINE", SKP08Saf.canli(pozisyon: c, okumaDustu: true, eslesen: a,
                                                                   onizlemeOkunamadi: false, istenebilir: true) == .cevrimdisi)
        bak("D12 pozisyon yokken anlık görüntü = SON İŞLEM (canlı değil)", a.canli != nil && rz(nil, a) == .sonIslem
            && rz(nil, a, hata: true) == .sonIslem)
        bak("D12 önizleme perp canlısız = OFFLINE", ao.canli == nil && rz(nil, ao) == .cevrimdisi)
        bak("D12 önizleme okunamadı = OFFLINE", rz(nil, nil, hata: true) == .cevrimdisi)
        bak("D12 istenemez = OFFLINE", rz(nil, nil, istenir: false) == .cevrimdisi)
        bak("D12 önizleme yolda = bağlanıyor", rz(nil, nil) == .baglaniyor)

        // D13 · ritim sabitleri
        bak("D13 ≤ 4/sn", SKP08Saf.kaydiriciOnizlemeSn >= 0.25)
        bak("D13 1 sn", SKP08Saf.pozisyonTazelemeSn == 1)
        bak("D13 MUM_GECIKME 5 sn", SKP08Saf.saatOturmaSn == 5)
        son()
    }

    static func son() {
        print("IDDIA \(iddia) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
