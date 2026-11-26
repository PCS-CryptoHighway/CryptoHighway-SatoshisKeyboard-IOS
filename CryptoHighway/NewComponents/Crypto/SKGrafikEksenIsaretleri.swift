//
//  SKGrafikEksenIsaretleri.swift
//  CryptoHighway · X401 (TF 2017 aday 290c27f2 · V3 Parça A'2a gözlem G-A2, 2026-11-17)
//
//  ═══ NEDEN ═══════════════════════════════════════════════════════════════════
//  Piyasa grafiği (`CandleStickGraph` › Swift Charts) çimdikle yakınlaşınca zaman ekseni aynı saati iki kez yazıyordu
//  («10:13 · 10:13 · 10:14 · 10:14 · 10:15», kare `TF-2017-kanit/son-dogrulama-290c27f2/akis2a/tr/1-grafik-cimdik-sonra`).
//  Kök iki satırdı: işaretler GÖRÜNEN pencereyi eşit altıya bölüyordu (`fixedTicks`: 2 dk pencerede 24 sn arayla, yuvarlak
//  ana hizasız) ve sözün biçimi GÖRÜNEN pencereden değil ARALIĞIN varsayılan penceresinden geliyordu (`labelFormat(for:)`:
//  «Süre» = 10 dk → hep saat + dakika). 24 sn arayla dakika çözünürlüğü → aynı dakika iki işarette.
//  Aynı kusur her aralıkta vardı: 1SA (7 gün) 1,75 güne yakınlaşınca altı işaret «16 Kas · 16 Kas · 17 Kas …».
//
//  ═══ KURAL ═══════════════════════════════════════════════════════════════════
//  İşaretler görünen pencereden türer ve YUVARLAK anlara oturur (1 · 2 · 5 · 10 · 15 · 30 sn · 1 · 2 · 5 · 10 · 15 · 30 dk ·
//  1 · 2 · 3 · 6 · 12 sa · 1 · 2 · 3 · 5 · 7 · 14 gün · 1 · 2 · 3 · 6 · 12 · 24 · 60 ay). Pencereye en çok `enCok` işaret düşen EN
//  KÜÇÜK adım seçilir; sözün çözünürlüğü adımdan türer, adımdan kaba olamaz → iki işaret aynı sözü basamaz:
//    adım < 1 dk → saat:dakika:saniye · adım < 1 gün → saat:dakika (pencere 1 günü aşıyorsa gün + ay + saat:dakika) ·
//    gün adımı → gün + ay · ay adımı → ay + yıl.
//  İşaretler yarı açık pencerede, `(bas, son]`: tam 24 saatlik pencerede aynı saat iki uçta birden durmaz.
//  Kaydırırken işaretler veriyle birlikte akar (yuvarlak ana bağlı), eskisi gibi pencereyle birlikte kaymaz.
//
//  Saf blok: Foundation dışında bağımlılık yok (nöbet `x401_grafik_emir_guard` swiftc altında KOŞAR).
//

import Foundation

enum SKGrafikEksenIsaretleri {
    /// Sözün çözünürlüğü (biçimi çağıran `SKGrafikEksenBicimi`nden seçer).
    enum Cozunurluk: Equatable {
        case saniye, dakika, gunSaat, gun, ay
    }

    /// Adım: saniye cinsinden (saniye · dakika · saat), takvim günü, takvim ayı.
    enum Adim: Equatable {
        case saniye(Int), gun(Int), ay(Int)

        /// Ön eleme için yaklaşık uzunluk (sn); işaret sayısı kesin üretimle sayılır.
        var yaklasikSaniye: Double {
            switch self {
            case .saniye(let n): return Double(n)
            case .gun(let n): return Double(n) * 86_400
            case .ay(let n): return Double(n) * 30.44 * 86_400
            }
        }
    }

    struct Sonuc: Equatable {
        let anlar: [Date]
        let cozunurluk: Cozunurluk
        let adim: Adim
    }

    /// Pencerede en çok işaret (dar sözler). Eski `fixedTicks` 6 üretiyor, 6.sı sağ uçta kırpılıyordu: görünen 5.
    static let enCok = 5
    /// Gün + ay + saat sözü geniş (TR «17 Kas 12:00»): en çok 4.
    static let enCokGenis = 4

    static let adimlar: [Adim] = [
        .saniye(1), .saniye(2), .saniye(5), .saniye(10), .saniye(15), .saniye(30),
        .saniye(60), .saniye(120), .saniye(300), .saniye(600), .saniye(900), .saniye(1_800),
        .saniye(3_600), .saniye(7_200), .saniye(10_800), .saniye(21_600), .saniye(43_200),
        .gun(1), .gun(2), .gun(3), .gun(5), .gun(7), .gun(14),
        .ay(1), .ay(2), .ay(3), .ay(6), .ay(12), .ay(24), .ay(60),
    ]

    static func cozunurluk(_ adim: Adim, pencere: TimeInterval) -> Cozunurluk {
        switch adim {
        case .saniye(let n):
            if n < 60 { return .saniye }
            return pencere > 86_400 ? .gunSaat : .dakika
        case .gun: return .gun
        case .ay: return .ay
        }
    }

    static func sinir(_ c: Cozunurluk) -> Int { c == .gunSaat ? enCokGenis : enCok }

    // EKSEN-SOZ-SEYRELTME:BAS
    /// X420 Ş2 (alfa denetimi 11-19; tabanda da var: `x420-ax1/celiski/a2-kaydirma-grafikten` «16:… 16:… 16:… 16:50»):
    /// eksen sözü metin boyuyla büyür, eksenin eni büyümez — AX1'de beş söz sığmıyor, Swift Charts sığmayanı «18:…» diye
    /// kısaltıyordu. İşaretler (çizgi + çentik) AYNEN kalır; SÖZ seyrelir: her `k`. işaret söz taşır, `k` sözlerin toplam
    /// eninin eksene sığdığı en küçük adım. Ölçü L'deki söz eni cinsinden: `yaziOlcegi` = sözün yazı boyu / L'deki boyu
    /// (AX1 ≈ 1,67), kapasite `sozKapasitesi` (ölçüldü: AX1'de dört söz sığdı = 6,7, beşincisi kısaldı = 8,3). Sayım SON
    /// işaretten geriye: en yeni an hep sözlüdür. L'de (ölçek 1) her işaret sözlü — bugünkü görünüm aynen.
    static let sozKapasitesi = 6.5
    static func sozAdimi(sayi: Int, cozunurluk: Cozunurluk, yaziOlcegi: Double) -> Int {
        guard sayi > 1, yaziOlcegi.isFinite, yaziOlcegi > 1 else { return 1 }
        let kapasite = sozKapasitesi * Double(sinir(cozunurluk)) / Double(enCok)
        var k = 1
        while k < sayi, (Double(sayi) / Double(k)).rounded(.up) * yaziOlcegi > kapasite { k += 1 }
        return k
    }
    static func sozluler(_ anlar: [Date], cozunurluk: Cozunurluk, yaziOlcegi: Double) -> [Date] {
        let k = sozAdimi(sayi: anlar.count, cozunurluk: cozunurluk, yaziOlcegi: yaziOlcegi)
        return anlar.enumerated().filter { (anlar.count - 1 - $0.offset) % k == 0 }.map(\.element)
    }
    // EKSEN-SOZ-SEYRELTME:SON

    // EKSEN-SOZ-YERI:BAS
    /// X420 denetim 2 şart 4 (#259, 11-19; tabanda ve L'de de var): `sozluler` en yeni anı sözlü seçiyor, ama Swift Charts
    /// çizim alanının sağ kenarından taşan sözü HİÇ basmıyordu (EN AX1 «20:10 · 20:14», 20:18 sözsüz; L'de beşinci işaret
    /// sözsüz) ve doğal enindeki sözü komşu işaretin payında kırpıyordu («20:3▌»). Sözü grafik kendi basar
    /// (`CandleStickGraph` › `eksenSozleri`); yeri bu kuraldan: söz işaretin `bosluk` kadar sağında başlar, grafiğin
    /// (Y ekseni payı dahil) sağ kenarını aşacaksa sola çekilir — sağ kenarı grafiğin kenarına oturur. Hiç düşmez.
    /// Ölçü yoksa işaretin yanı.
    static let sozBoslugu = 4.0
    static func sozSolu(isaret: Double, soz: Double, en: Double, bosluk: Double = sozBoslugu) -> Double {
        guard isaret.isFinite, soz.isFinite, en.isFinite, soz > 0, en > 0 else { return isaret.isFinite ? max(0, isaret + bosluk) : 0 }
        return max(0, min(isaret + bosluk, en - soz))
    }
    // EKSEN-SOZ-YERI:SON

    // CANLI-DUGME-YERI:BAS
    /// #402 (TF 2017, #259 odaklı denetimi 11-20): yakınlaştırınca çıkan «LIVE» düğmesi grafiğin sağ üst köşesine
    /// basılıyordu; orası Y ekseni bandı (eksen `.trailing`) ve en üst söz düğmenin altında kalıyordu (AX1 «62.»). Düğme
    /// bandın SOLUNA, çizim alanının içine oturur: sağ pay = bant eni (grafik eni − çizim alanı eni) + `canliDugmePayi`.
    /// Ölçü yoksa (ilk kare) yalnız pay — bir sonraki ölçümde yerine oturur.
    static let canliDugmePayi = 8.0
    static func canliDugmeSagPayi(grafikEni: Double, cizimEni: Double, pay: Double = canliDugmePayi) -> Double {
        guard grafikEni.isFinite, cizimEni.isFinite, grafikEni > 0, cizimEni > 0, cizimEni <= grafikEni else { return pay }
        return (grafikEni - cizimEni) + pay
    }
    // CANLI-DUGME-YERI:SON

    // FIYAT-ETIKETI-ORTUSU:BAS
    /// X420 denetim 2 (#259, 11-19; L'de de var): güncel fiyat etiketi («$62.924,78», Y ekseninin üstünde, çizginin
    /// hizasında) hizasına düşen Y ekseni sözünü yarım örtüyordu («63.100,00» etiketin altından taşıyordu). Etiketin
    /// hizasındaki söz basılmaz (o hizanın fiyatını etiket söylüyor); ızgara çizgisi ve çentik kalır. Örtüşme = iki
    /// kutunun dikey mesafesi yarı boylarının toplamından küçük: `|değer − fiyat| / aralık × çizim boyu < (söz + etiket) / 2`.
    /// Ölçü yoksa (ilk kare) örtüşme sayılmaz: söz basılır.
    /// Denetim 4 (b): `sozBoyu` sözün MÜREKKEP boyudur (rakam boyu + nefes), satır boyu değil — satır kutusu etikete
    /// değse de rakamı değmeyen söz basılır (grafik `eksenSozMurekkebi` verir).
    static func fiyatEtiketiOrter(deger: Double, fiyat: Double?, aralik: Double, cizimBoyu: Double, sozBoyu: Double, etiketBoyu: Double) -> Bool {
        guard let fiyat, deger.isFinite, fiyat.isFinite, aralik.isFinite, aralik > 0, cizimBoyu.isFinite, cizimBoyu > 0,
              sozBoyu > 0, etiketBoyu > 0 else { return false }
        return abs(deger - fiyat) / aralik * cizimBoyu < (sozBoyu + etiketBoyu) / 2
    }
    // FIYAT-ETIKETI-ORTUSU:SON

    // FIYAT-ETIKETI-BANDI:BAS
    /// X420 denetim 4 (a) (#259, 11-19): güncel fiyat etiketi Y ekseni bandının başında durur ve sözden geniştir (kalın +
    /// `$` + iç pay) → grafiğin sağ kenarını aşar. Swift Charts bandı en geniş sözden biraz geniş tutar (iz: L'de söz 55,7 →
    /// bant 62; yer tutucu 61 → bant 69; etiket bandın ≈ 1 pt içinde başlar) — `bantPayi` bunun temkinli payı.
    /// Etiketin sözden taşan kısmı kenar boşluğu + bant payına sığıyorsa etiket kırpılmıyordur (L: 73,7 − 55,7 = 18 ≤ 16,7 + 4):
    /// bant açılmaz (0), çizim alanı daralmaz. Sığmıyorsa (AX1: 120 − 94,7 = 25,3; etiket ekranın kenarında kırpılıyordu)
    /// yer tutucu = etiket − kenar boşluğu − bant payı + kenar payı → etiket pencerenin kenarına `kenarPayi`ndan fazla
    /// yaklaşmaz. Ölçü yoksa (ilk kare) 0: bant sözün eninde.
    static let etiketKenarPayi = 4.0
    static let etiketBantPayi = 4.0
    static func etiketBantEni(etiket: Double, soz: Double, grafikSagi: Double, pencere: Double,
                              kenarPayi: Double = etiketKenarPayi, bantPayi: Double = etiketBantPayi) -> Double {
        guard etiket.isFinite, soz.isFinite, grafikSagi.isFinite, pencere.isFinite, etiket > 0, soz > 0, grafikSagi > 0, pencere > 0 else { return 0 }
        let kenar = max(0, pencere - grafikSagi)
        if etiket - soz <= kenar + bantPayi { return 0 }
        return max(0, etiket - kenar - bantPayi + kenarPayi)
    }
    // FIYAT-ETIKETI-BANDI:SON

    // PENCEREYE-KIRP:BAS
    /// X420 denetim 4 (3) (#259, 11-19): Swift Charts çizim alanını kırpmaz — görünen pencerenin dışındaki nokta çizim
    /// alanının dışına (solda kenar boşluğuna, sağda Y ekseni bandına) çizilir. Pencere yeni mumla kayınca eski mumlar
    /// solda taşıyordu. Seri pencereye kırpılır: içerideki noktalar aynen (sınır dahil); pencereyi KESEN parçanın kenardaki
    /// değeri doğrusal aradeğerle eklenir (çizgi kenara dek sürer, kenarda biter). `x` artan sıralı. Pencere okunamıyorsa aynen.
    struct Nokta: Equatable {
        let x: Double
        let y: Double
    }
    static func pencereyeKirp(_ noktalar: [Nokta], bas: Double, son: Double) -> [Nokta] {
        guard bas.isFinite, son.isFinite, bas < son else { return noktalar }
        func kenar(_ a: Nokta, _ b: Nokta, _ x: Double) -> Nokta { Nokta(x: x, y: a.y + (b.y - a.y) * (x - a.x) / (b.x - a.x)) }
        var sonuc: [Nokta] = []
        sonuc.reserveCapacity(noktalar.count)
        for i in noktalar.indices {
            let p = noktalar[i]
            if i > 0 {
                let q = noktalar[i - 1]
                if q.x < bas, p.x > bas { sonuc.append(kenar(q, p, bas)) }
                if q.x < son, p.x > son { sonuc.append(kenar(q, p, son)) }
            }
            if p.x >= bas, p.x <= son { sonuc.append(p) }
        }
        return sonuc
    }
    // PENCEREYE-KIRP:SON

    // SEYRELT:BAS
    /// #440 (Piyasa boşta 160–300 ms/s): canlı tik animasyonunun her karesinde Swift Charts çizilen HER nokta için bir
    /// `LineMark` + bir `AreaMark` kurar; «Süre» açılışta ≈ 1 200 nokta taşır, çizim alanı ≈ 330 pt → pt başına 3–4 nokta
    /// üst üste basılır. Seri ekran çözünürlüğüne seyreltilir: zaman ekseni `kovaEni` pt'lik kovalara bölünür (kova çizgi
    /// kalınlığından geniş değildir), her kovadan dört nokta kalır — İLK, EN DÜŞÜK, EN YÜKSEK, SON (zaman sırasıyla).
    /// «Her şey gerçek» (#401): kalan her nokta gerçek kapanıştır (ortalama, aradeğer yok), hiçbir tepe / dip kaybolmaz;
    /// ilk + son kaldığı için çizgi kovadan kovaya kopmadan geçer. Serinin SON (canlı) noktası her zaman kalır.
    /// Kovalar pencereye değil MUTLAK zamana oturur (`x / kova süresi`): pencere yeni mumla kayınca eski kovaların
    /// seçtiği noktalar değişmez, çizgi kıpırdamaz. Kova süresi üç anlamlı basamağa yuvarlanır (pencere süresindeki
    /// kayan nokta tozu kovaları kaydırmasın). Dönen: kalan noktaların sıra numaraları (artan). `x` artan sıralı.
    /// Okunamayan girdi ya da seyrek seri (kova başına ≤ 1 nokta) → hepsi aynen.
    static let seyreltKovaEni: Double = 2
    static func seyreltKovaSuresi(bas: Double, son: Double, en: Double, kovaEni: Double = seyreltKovaEni) -> Double? {
        guard bas.isFinite, son.isFinite, en.isFinite, kovaEni.isFinite, kovaEni > 0, bas < son, en >= kovaEni else { return nil }
        let ham = (son - bas) / (en / kovaEni).rounded(.down)
        let basamak = pow(10, log10(ham).rounded(.down) - 2)
        let sure = (ham / basamak).rounded() * basamak
        return sure.isFinite && sure > 0 ? sure : nil
    }
    static func seyrelt(_ noktalar: [Nokta], bas: Double, son: Double, en: Double, kovaEni: Double = seyreltKovaEni) -> [Int] {
        let n = noktalar.count
        guard n > 2, let sure = seyreltKovaSuresi(bas: bas, son: son, en: en, kovaEni: kovaEni) else { return Array(noktalar.indices) }
        func kovaNo(_ x: Double) -> Double { (x / sure).rounded(.down) }
        var kalan: [Int] = []
        kalan.reserveCapacity(n)
        var ilk = 0
        while ilk < n {
            let kova = kovaNo(noktalar[ilk].x)
            var sonSira = ilk, enDusuk = ilk, enYuksek = ilk
            while sonSira + 1 < n, kovaNo(noktalar[sonSira + 1].x) == kova {
                sonSira += 1
                if noktalar[sonSira].y < noktalar[enDusuk].y { enDusuk = sonSira }
                if noktalar[sonSira].y > noktalar[enYuksek].y { enYuksek = sonSira }
            }
            kalan.append(ilk)
            let once = min(enDusuk, enYuksek), sonra = max(enDusuk, enYuksek)
            if once > ilk, once < sonSira { kalan.append(once) }
            if sonra > ilk, sonra < sonSira, sonra != once { kalan.append(sonra) }
            if sonSira > ilk { kalan.append(sonSira) }
            ilk = sonSira + 1
        }
        return kalan
    }
    // SEYRELT:SON

    // KUYRUK:BAS
    /// #440 ikinci aşama (Piyasa boşta patlama): canlı tik yalnız SON noktayı oynatır, ama `.animation(_, value: son kapanış)`
    /// bütün `Chart`ı animasyona sokar → Swift Charts 0,22 sn boyunca HER karede çizilen her noktanın `LineMark` + `AreaMark`ını
    /// yeniden kurar (iz: tik başına ≈ 14 kare × 6 ms + 30 ms; 500 ms'de bir tik). Kök kesim: seri iki katmana bölünür —
    /// tikle DEĞİŞMEYEN gövde ayrı, animasyonsuz bir `Chart`ta; tikle oynayan KUYRUK (son birkaç nokta) canlı `Chart`ta.
    /// İkisi tek dikey DİKİŞTE birleşir (gövde dikişin soluna, kuyruk sağına maskelenir). Görünüm aynı kalsın diye:
    ///  · OYNAK noktalar (son nokta + seyreltmenin son kovası: tik kovanın en düşük / en yükseğini değiştirebilir) gövdeye girmez.
    ///  · Tekdüze eğri bir noktadaki eğimi iki komşusundan kurar → uçtaki parça (komşusu eksik) yanlış eğimle çizilir. Gövde
    ///    oynak olmayan son iki noktanın ilkinde, kuyruk kendi ikinci noktasında doğrudur; dikiş bu ikisinin arasına düşer.
    ///  · Çizgi kalemi yanlış parçadan yarım kalem eni taşar → dikiş her iki yandan `kalem / 2 + 0,5` pt içeride.
    ///  · Dikiş ekran pikseline oturur (yarım piksel örtüşme çizgiyi soldurur); iki maske arasında `kuyrukDikisPayi` piksel
    ///    aralık kalır (tam bitişik iki maske aynı piksel sütununu iki kez boyayabiliyor — ölçüm: nöbet x440b).
    /// Dönen `nil` → bölünmez (seri kısa, ölçü yok, dikiş pencerenin dışında): hepsi canlı katmanda, bugünkü gibi.
    struct Kuyruk: Equatable {
        /// Gövde `0 ..< sabitSon` noktalarını çizer (oynak nokta yok).
        let sabitSon: Int
        /// Kuyruk `kuyrukBas ...` noktalarını çizer.
        let kuyrukBas: Int
        /// Gövde maskesinin sağ kenarı · kuyruk maskesinin sol kenarı (x birimi: saniye).
        let solSon: Double
        let sagBas: Double
    }
    static let kuyrukEnAzGovde: Int = 8
    static let kuyrukDikisPayi: Double = 0.01
    static func kuyrukBol(_ xs: [Double], bas: Double, son: Double, alanSolu: Double, alanEni: Double, olcek: Double,
                          kovaSuresi: Double?, kalem: Double = 2) -> Kuyruk? {
        let n = xs.count
        guard n > kuyrukEnAzGovde, bas.isFinite, son.isFinite, bas < son, alanSolu.isFinite, alanEni.isFinite, alanEni >= 1,
              olcek.isFinite, olcek >= 1, kalem.isFinite, kalem >= 0 else { return nil }
        // İlk oynak nokta: son nokta ve (seyreltme varsa) onunla aynı kovadaki her nokta.
        var oynak = n - 1
        if let sure = kovaSuresi, sure.isFinite, sure > 0 {
            let kova = (xs[n - 1] / sure).rounded(.down)
            while oynak > 0, (xs[oynak - 1] / sure).rounded(.down) == kova { oynak -= 1 }
        }
        guard oynak >= 3 else { return nil }
        let ptSuresi = (son - bas) / alanEni
        let pay = kalem / 2 + 0.5
        let ham = alanSolu + (xs[oynak - 2] - bas) / ptSuresi - pay
        let piksel = (ham * olcek).rounded(.down) / olcek
        let dikis = bas + (piksel - alanSolu) * ptSuresi
        guard dikis.isFinite, dikis > bas else { return nil }
        var j = oynak - 2
        while j >= 0, xs[j] + pay * ptSuresi > dikis { j -= 1 }
        guard j >= kuyrukEnAzGovde else { return nil }
        let aralik = kuyrukDikisPayi / olcek * ptSuresi
        return Kuyruk(sabitSon: oynak, kuyrukBas: j - 1, solSon: dikis - aralik, sagBas: dikis + aralik)
    }
    /// Alan dolgusunun (yukarıdan aşağı solan renk) başladığı yer, çizim alanının boyuna oranla (0 = üst kenar, 1 = alt).
    /// Swift Charts dolguyu varsayılan olarak serinin KENDİ kutusuna yayar (üst = çizilen en yüksek kapanış, alt = taban).
    /// Seri iki katmana bölününce her parçanın kutusu ayrı olurdu; iki katman da dolguyu çizim alanına hizalar ve bu oranla
    /// başlatır → dolgu bölünmeden önceki ile aynı yerde başlar ve biter.
    static func dolguUstu(enYuksek: Double, alt: Double, ust: Double) -> Double {
        guard enYuksek.isFinite, alt.isFinite, ust.isFinite, ust > alt else { return 0 }
        return min(1, max(0, (ust - enYuksek) / (ust - alt)))
    }
    // KUYRUK:SON

    /// Görünen pencerenin işaretleri. `takvim` çizimin saat dilimi (cihazın; biçim de onu kullanır).
    static func kur(bas: Date, son: Date, takvim: Calendar = .current) -> Sonuc {
        let pencere = son.timeIntervalSince(bas)
        guard pencere > 0 else { return Sonuc(anlar: [], cozunurluk: .saniye, adim: .saniye(1)) }
        for adim in adimlar {
            let c = cozunurluk(adim, pencere: pencere)
            let s = sinir(c)
            // Ön eleme: kaba sayım sınırı açıkça aşıyorsa üretme (5 yıllık pencerede 1 sn adımı üretilmez).
            if pencere / adim.yaklasikSaniye > Double(s) + 2 { continue }
            let anlar = uret(adim, bas: bas, son: son, takvim: takvim, tavan: s + 1)
            if anlar.count <= s { return Sonuc(anlar: anlar, cozunurluk: c, adim: adim) }
        }
        let son60 = Adim.ay(60)
        return Sonuc(anlar: uret(son60, bas: bas, son: son, takvim: takvim, tavan: enCok), cozunurluk: .ay, adim: son60)
    }

    /// `(bas, son]` içindeki yuvarlak anlar; `tavan`ı aşınca durur (seçimde «sınırı aştı» bilgisi yeter).
    static func uret(_ adim: Adim, bas: Date, son: Date, takvim: Calendar, tavan: Int) -> [Date] {
        var sonuc: [Date] = []
        switch adim {
        case .saniye(let n):
            let fark = Double(takvim.timeZone.secondsFromGMT(for: bas))
            let basY = bas.timeIntervalSince1970 + fark
            let sonY = son.timeIntervalSince1970 + fark
            var k = (basY / Double(n)).rounded(.down) + 1
            while k * Double(n) <= sonY, sonuc.count < tavan {
                sonuc.append(Date(timeIntervalSince1970: k * Double(n) - fark))
                k += 1
            }
        case .gun(let n):
            var gun = takvim.startOfDay(for: bas)
            if gun <= bas, let ertesi = takvim.date(byAdding: .day, value: 1, to: gun) { gun = ertesi }
            var adimSayisi = 0
            while gun <= son, sonuc.count < tavan, adimSayisi < 400 {
                let sira = takvim.ordinality(of: .day, in: .era, for: gun) ?? 0
                if sira % n == 0 { sonuc.append(gun) }
                guard let ertesi = takvim.date(byAdding: .day, value: 1, to: gun) else { break }
                gun = ertesi
                adimSayisi += 1
            }
        case .ay(let n):
            let bilesen = takvim.dateComponents([.year, .month], from: bas)
            guard var ay = takvim.date(from: bilesen) else { return [] }
            if ay <= bas, let ertesi = takvim.date(byAdding: .month, value: 1, to: ay) { ay = ertesi }
            var adimSayisi = 0
            while ay <= son, sonuc.count < tavan, adimSayisi < 1_200 {
                let b = takvim.dateComponents([.year, .month], from: ay)
                let sira = (b.year ?? 0) * 12 + (b.month ?? 1) - 1
                if sira % n == 0 { sonuc.append(ay) }
                guard let ertesi = takvim.date(byAdding: .month, value: 1, to: ay) else { break }
                ay = ertesi
                adimSayisi += 1
            }
        }
        return sonuc
    }
}
