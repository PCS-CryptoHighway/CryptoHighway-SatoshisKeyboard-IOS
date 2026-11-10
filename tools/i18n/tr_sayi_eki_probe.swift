// TR SAYI EKİ TABLOSU — `tr_sayi_eki_guard.py` S1 bunu `TurkceSayiEki.swift`
// ile derler ve KOŞAR. Her satır canlı TR şablonunun kendisi (ya da onun
// yapısı) + gerçek bir argüman → oyuncunun okuyacağı metin.
import Foundation

@main
struct TrSayiEkiProbe {
    static var iddia = 0
    static var dusen = 0

    static func bak(_ sablon: String, _ args: [CVarArg], _ beklenen: String, dil: String = "tr") {
        iddia += 1
        let olan = TurkceSayiEki.bicimle(sablon, args, dil: dil)
        if olan != beklenen {
            dusen += 1
            print("✕ \(sablon) \(args) → \(olan) (beklenen \(beklenen))")
        }
    }

    /// Çoğul (stringsdict) yolu: biçimlenmiş metin + canlı şablon → düzeltilmiş metin.
    static func bakCogul(_ metin: String, sablon: String, _ args: [CVarArg], _ beklenen: String) {
        iddia += 1
        let olan = TurkceSayiEki.ciktiyiDuzelt(metin, sablon: sablon, args, dil: "tr")
        if olan != beklenen {
            dusen += 1
            print("✕ çoğul \(sablon) \(args) → \(olan) (beklenen \(beklenen))")
        }
    }

    static func main() {
        // Belirtme (-(y)I) — daily.claimDay "GÜN %d'İ AL" (büyük harf korunur)
        bak("GÜN %d'İ AL", [1], "GÜN 1'İ AL")
        bak("GÜN %d'İ AL", [2], "GÜN 2'Yİ AL")
        bak("GÜN %d'İ AL", [3], "GÜN 3'Ü AL")
        bak("GÜN %d'İ AL", [4], "GÜN 4'Ü AL")
        bak("GÜN %d'İ AL", [5], "GÜN 5'İ AL")
        bak("GÜN %d'İ AL", [6], "GÜN 6'YI AL")
        bak("GÜN %d'İ AL", [7], "GÜN 7'Yİ AL")
        bak("GÜN %d'İ AL", [8], "GÜN 8'İ AL")
        bak("GÜN %d'İ AL", [9], "GÜN 9'U AL")
        bak("GÜN %d'İ AL", [10], "GÜN 10'U AL")
        bak("GÜN %d'İ AL", [20], "GÜN 20'Yİ AL")
        bak("GÜN %d'İ AL", [30], "GÜN 30'U AL")
        bak("GÜN %d'İ AL", [40], "GÜN 40'I AL")
        bak("GÜN %d'İ AL", [0], "GÜN 0'I AL")
        // Yönelme (-(y)A) — pass.notif.tierUp · equip.toSlot · footing.locked.II
        bak("Kademe %d'ye Ulaşıldı", [2], "Kademe 2'ye Ulaşıldı")
        bak("Kademe %d'ye Ulaşıldı", [3], "Kademe 3'e Ulaşıldı")
        bak("Kademe %d'ye Ulaşıldı", [6], "Kademe 6'ya Ulaşıldı")
        bak("Yuva %d'e Kuşan", [2], "Yuva 2'ye Kuşan")
        bak("Yuva %d'e Kuşan", [1], "Yuva 1'e Kuşan")
        bak("ilk %d'e girince", [100], "ilk 100'e girince")
        bak("ilk %d'e girince", [10], "ilk 10'a girince")
        bak("ilk %d'e girince", [25], "ilk 25'e girince")
        bak("ilk %d'e girince", [9], "ilk 9'a girince")
        // Bulunma (-DA) — tally.locked · rift.nextKey · dojo.worn.locked (sertleşme)
        bak("%1$d'DE", [3], "3'TE")
        bak("%1$d'DE", [5], "5'TE")
        bak("%1$d'DE", [6], "6'DA")
        bak("%1$d'DE", [10], "10'DA")
        bak("%1$d'DE", [1000], "1000'DE")
        bak("%1$d'DE", [1_000_000], "1000000'DA")
        bak("%1$d/%2$d RELIC · %3$d'TE AÇILIR", [1, 5, 2], "1/5 RELIC · 2'DE AÇILIR")
        bak("%1$d/%2$d RELIC · %3$d'TE AÇILIR", [1, 5, 4], "1/5 RELIC · 4'TE AÇILIR")
        bak("hat %1$d'de biter", [50], "hat 50'de biter")
        bak("hat %1$d'de biter", [40], "hat 40'ta biter")
        // Ayrılma (-DAn) — daily.return.trackKept (ikinci argüman)
        bak("Gün %d/%d'den devam", [3, 7], "Gün 3/7'den devam")
        bak("Gün %d/%d'den devam", [3, 30], "Gün 3/30'dan devam")
        bak("Gün %d/%d'den devam", [3, 4], "Gün 3/4'ten devam")
        // Bulunma + 2. tekil (-DAsIn) ve yönelme — daily.nudge.momentum (konumlu)
        bak("Kademe %1$d'desin · Kademe %3$d'ye %2$d HXP.", [3, 120, 4], "Kademe 3'tesin · Kademe 4'e 120 HXP.")
        bak("Kademe %1$d'desin · Kademe %3$d'ye %2$d HXP.", [6, 120, 7], "Kademe 6'dasın · Kademe 7'ye 120 HXP.")
        bak("Kademe %d'desin — zirve.", [9], "Kademe 9'dasın — zirve.")
        // İyelik (-(s)I) — "M X'in N'i" kesir yapısı (footing.result.partial · highway.earn.usedA11y)
        bak("%2$d parçanın %1$d'i kuruldu.", [2, 5], "5 parçanın 2'si kuruldu.")
        bak("%2$d parçanın %1$d'i kuruldu.", [3, 5], "5 parçanın 3'ü kuruldu.")
        bak("%2$d parçanın %1$d'i kuruldu.", [6, 9], "9 parçanın 6'sı kuruldu.")
        bak("%1$@: bugün %3$d hakkın %2$d'i", ["Arena", 2, 5], "Arena: bugün 5 hakkın 2'si")
        // İyelik + yönelme (-(s)InA) — fight.bout.answered; çağrı (cevaplanan, toplam),
        // TR toplamı önce okur → konumlu (Blok 117; eski sırasız şablon "2 vuruşun 5'ine" basıyordu)
        bak("%2$d vuruşun %1$d'ine karşılık verdin.", [2, 5], "5 vuruşun 2'sine karşılık verdin.")
        bak("%2$d vuruşun %1$d'ine karşılık verdin.", [3, 5], "5 vuruşun 3'üne karşılık verdin.")
        bak("%2$d vuruşun %1$d'ine karşılık verdin.", [6, 9], "9 vuruşun 6'sına karşılık verdin.")
        bak("%2$d vuruşun %1$d'ine karşılık verdin.", [9, 9], "9 vuruşun 9'una karşılık verdin.")
        // Metin argümanı — saat (streak.dayBoundary), ay + yıl (subs.tenure.dayOne), yüzde (sk.ajan.likMesafesi)
        bak("Gün %@'te kapanır", ["03:00"], "Gün 03:00'te kapanır")
        bak("Gün %@'te kapanır", ["21:00"], "Gün 21:00'de kapanır")
        bak("Gün %@'te kapanır", ["22:30"], "Gün 22:30'da kapanır")
        bak("Gün %@'te kapanır", ["00:00"], "Gün 00:00'da kapanır")
        bak("%@ yerini %@'den beri tutuyor", ["Pro", "Mayıs 2026"], "Pro yerini Mayıs 2026'dan beri tutuyor")
        bak("%@ yerini %@'den beri tutuyor", ["Pro", "Ekim 2025"], "Pro yerini Ekim 2025'ten beri tutuyor")
        bak("%%1'lik hareket marjın %%%@'si.", ["2"], "%1'lik hareket marjın %2'si.")
        bak("%%1'lik hareket marjın %%%@'si.", ["10"], "%1'lik hareket marjın %10'u.")
        bak("%%1'lik hareket marjın %%%@'si.", ["2,5"], "%1'lik hareket marjın %2,5'i.")
        bak("%%1'lik hareket marjın %%%@'si.", ["1.000"], "%1'lik hareket marjın %1.000'i.")
        // Ondalık (Blok 117; web 112 + RN 109 buldu): virgülden sonrası KENDİ sayısı
        // olarak okunur — "1,00" bir virgül sıfır sıfır (sıfır), "2,50" iki virgül elli;
        // nokta TR'de binlik ayırıcıdır. Eskiden virgül atılıp "1,00" → 100 (yüz) okunuyordu.
        bak("%@'den sonra", ["1,00"], "1,00'dan sonra")
        bak("%@'den sonra", ["2,00"], "2,00'dan sonra")
        bak("%@'den sonra", ["0,00"], "0,00'dan sonra")
        bak("%@'den sonra", ["2,50"], "2,50'den sonra")
        bak("%@'den sonra", ["1,05"], "1,05'ten sonra")
        bak("%@'den sonra", ["3,10"], "3,10'dan sonra")
        bak("%@'den sonra", ["12,5"], "12,5'ten sonra")
        bak("%@'den sonra", ["1.000,00"], "1.000,00'dan sonra")
        bak("%@'den sonra", ["1.000,40"], "1.000,40'tan sonra")
        bak("%%%@'si", ["2,00"], "%2,00'ı")
        bak("%%%@'si", ["0,25"], "%0,25'i")
        // -ki ünlü uyumuna girmez (Blok 117; web 112 + RN 109 buldu): bulunma + ki,
        // ilgi + ki; arkasındaki ek "ki"nin i'sine uyar ("6'dakiler")
        bak("%d'deki", [0], "0'daki")
        bak("%d'deki", [6], "6'daki")
        bak("%d'deki", [10], "10'daki")
        bak("%d'deki", [3], "3'teki")
        bak("%d'deki", [1000], "1000'deki")
        bak("%d'DEKİ", [6], "6'DAKİ")
        bak("%d'dekiler", [6], "6'dakiler")
        bak("%d'inki", [5], "5'inki")
        bak("%d'inki", [2], "2'ninki")
        bak("%d'inki", [6], "6'nınki")
        bak("%d'inki", [3], "3'ünki")
        // a11y ilerleme sayaçları (Blok 132) — VoiceOver "N of M" → TR "M X'in N'i"
        bak("%2$d zincirin %1$d'i", [1, 12], "12 zincirin 1'i")
        bak("%2$d zincirin %1$d'i", [2, 12], "12 zincirin 2'si")
        bak("%2$d zincirin %1$d'i", [3, 12], "12 zincirin 3'ü")
        bak("%2$d zincirin %1$d'i", [6, 12], "12 zincirin 6'sı")
        bak("%2$d zincirin %1$d'i", [10, 12], "12 zincirin 10'u")
        bak("%2$d görevin %1$d'i toplandı", [1, 3], "3 görevin 1'i toplandı")
        bak("%2$d görevin %1$d'i toplandı", [2, 3], "3 görevin 2'si toplandı")
        bak("%2$d görevin %1$d'i toplandı", [3, 3], "3 görevin 3'ü toplandı")
        // a11y.relics.owned (Blok 143; onay 70 L3 KARAR 57 d): ekli kesir yazılmaz (A7); İngilizce
        // relic eksiz, ayrılma eki Türkçe sözde («içinden»), sayı eksiz — motor dokunmaz
        bak("%2$d relic içinden %1$d elde", [3, 5], "5 relic içinden 3 elde")
        bak("%2$d relic içinden %1$d elde", [6, 9], "9 relic içinden 6 elde")
        // Canlı şablonlar (Blok 122): tr.lproj'daki sayı+ekli HER şablon BİREBİR
        // (nöbet S6). daily.claimDay Daily Return döngüsünün 28 gününün hepsi.
        // daily.claimDay
        bak("GÜN %d'İ AL", [11], "GÜN 11'İ AL")
        bak("GÜN %d'İ AL", [12], "GÜN 12'Yİ AL")
        bak("GÜN %d'İ AL", [13], "GÜN 13'Ü AL")
        bak("GÜN %d'İ AL", [14], "GÜN 14'Ü AL")
        bak("GÜN %d'İ AL", [15], "GÜN 15'İ AL")
        bak("GÜN %d'İ AL", [16], "GÜN 16'YI AL")
        bak("GÜN %d'İ AL", [17], "GÜN 17'Yİ AL")
        bak("GÜN %d'İ AL", [18], "GÜN 18'İ AL")
        bak("GÜN %d'İ AL", [19], "GÜN 19'U AL")
        bak("GÜN %d'İ AL", [21], "GÜN 21'İ AL")
        bak("GÜN %d'İ AL", [22], "GÜN 22'Yİ AL")
        bak("GÜN %d'İ AL", [23], "GÜN 23'Ü AL")
        bak("GÜN %d'İ AL", [24], "GÜN 24'Ü AL")
        bak("GÜN %d'İ AL", [25], "GÜN 25'İ AL")
        bak("GÜN %d'İ AL", [26], "GÜN 26'YI AL")
        bak("GÜN %d'İ AL", [27], "GÜN 27'Yİ AL")
        bak("GÜN %d'İ AL", [28], "GÜN 28'İ AL")
        // footing.a11y.locked
        bak("Kilitli. %1$@. %3$d parçanın %2$d'i.", ["Kale", 2, 9], "Kilitli. Kale. 9 parçanın 2'si.")
        bak("Kilitli. %1$@. %3$d parçanın %2$d'i.", ["Kale", 3, 9], "Kilitli. Kale. 9 parçanın 3'ü.")
        bak("Kilitli. %1$@. %3$d parçanın %2$d'i.", ["Kale", 6, 9], "Kilitli. Kale. 9 parçanın 6'sı.")
        // footing.locked.II
        bak("II. dizilim haftalık tabloda ilk %d'e girince açılır.", [2], "II. dizilim haftalık tabloda ilk 2'ye girince açılır.")
        bak("II. dizilim haftalık tabloda ilk %d'e girince açılır.", [3], "II. dizilim haftalık tabloda ilk 3'e girince açılır.")
        bak("II. dizilim haftalık tabloda ilk %d'e girince açılır.", [6], "II. dizilim haftalık tabloda ilk 6'ya girince açılır.")
        bak("II. dizilim haftalık tabloda ilk %d'e girince açılır.", [10], "II. dizilim haftalık tabloda ilk 10'a girince açılır.")
        // footing.result.partial
        bak("%2$d parçanın %1$d'i kuruldu. %3$d yuva boş kaldı.", [2, 9, 1], "9 parçanın 2'si kuruldu. 1 yuva boş kaldı.")
        bak("%2$d parçanın %1$d'i kuruldu. %3$d yuva boş kaldı.", [3, 9, 1], "9 parçanın 3'ü kuruldu. 1 yuva boş kaldı.")
        bak("%2$d parçanın %1$d'i kuruldu. %3$d yuva boş kaldı.", [6, 9, 1], "9 parçanın 6'sı kuruldu. 1 yuva boş kaldı.")
        bak("%2$d parçanın %1$d'i kuruldu. %3$d yuva boş kaldı.", [0, 9, 1], "9 parçanın 0'ı kuruldu. 1 yuva boş kaldı.")
        // hunt.compass.board
        bak("Günlük tablo ilk %d'ye eşya öder. Sıran: %d.", [3, 4], "Günlük tablo ilk 3'e eşya öder. Sıran: 4.")
        bak("Günlük tablo ilk %d'ye eşya öder. Sıran: %d.", [6, 4], "Günlük tablo ilk 6'ya eşya öder. Sıran: 4.")
        bak("Günlük tablo ilk %d'ye eşya öder. Sıran: %d.", [10, 4], "Günlük tablo ilk 10'a eşya öder. Sıran: 4.")
        // daily.nudge.momentum
        bak("Highway Pass'te Kademe %1$d'desin · Kademe %3$d'ye %2$d HXP.", [1, 50, 2], "Highway Pass'te Kademe 1'desin · Kademe 2'ye 50 HXP.")
        bak("Highway Pass'te Kademe %1$d'desin · Kademe %3$d'ye %2$d HXP.", [3, 50, 4], "Highway Pass'te Kademe 3'tesin · Kademe 4'e 50 HXP.")
        bak("Highway Pass'te Kademe %1$d'desin · Kademe %3$d'ye %2$d HXP.", [6, 50, 7], "Highway Pass'te Kademe 6'dasın · Kademe 7'ye 50 HXP.")
        bak("Highway Pass'te Kademe %1$d'desin · Kademe %3$d'ye %2$d HXP.", [5, 50, 6], "Highway Pass'te Kademe 5'tesin · Kademe 6'ya 50 HXP.")
        // daily.nudge.top
        bak("Kademe %d'desin — Highway Pass'in zirvesi.", [1], "Kademe 1'desin — Highway Pass'in zirvesi.")
        bak("Kademe %d'desin — Highway Pass'in zirvesi.", [3], "Kademe 3'tesin — Highway Pass'in zirvesi.")
        bak("Kademe %d'desin — Highway Pass'in zirvesi.", [6], "Kademe 6'dasın — Highway Pass'in zirvesi.")
        bak("Kademe %d'desin — Highway Pass'in zirvesi.", [40], "Kademe 40'tasın — Highway Pass'in zirvesi.")
        // daily.return.trackKept
        bak("Streak sıfırlandı. Parkur sıfırlanmadı — Gün %d/%d'den devam ediyorsun.", [5, 7], "Streak sıfırlandı. Parkur sıfırlanmadı — Gün 5/7'den devam ediyorsun.")
        bak("Streak sıfırlandı. Parkur sıfırlanmadı — Gün %d/%d'den devam ediyorsun.", [5, 4], "Streak sıfırlandı. Parkur sıfırlanmadı — Gün 5/4'ten devam ediyorsun.")
        bak("Streak sıfırlandı. Parkur sıfırlanmadı — Gün %d/%d'den devam ediyorsun.", [5, 6], "Streak sıfırlandı. Parkur sıfırlanmadı — Gün 5/6'dan devam ediyorsun.")
        bak("Streak sıfırlandı. Parkur sıfırlanmadı — Gün %d/%d'den devam ediyorsun.", [5, 30], "Streak sıfırlandı. Parkur sıfırlanmadı — Gün 5/30'dan devam ediyorsun.")
        // dojo.worn.locked
        bak("%1$d/%2$d RELIC · %3$d'TE AÇILIR", [1, 5, 6], "1/5 RELIC · 6'DA AÇILIR")
        bak("%1$d/%2$d RELIC · %3$d'TE AÇILIR", [1, 5, 10], "1/5 RELIC · 10'DA AÇILIR")
        // equip.toSlot
        bak("Yuva %d'e Kuşan", [3], "Yuva 3'e Kuşan")
        bak("Yuva %d'e Kuşan", [6], "Yuva 6'ya Kuşan")
        // fight.bout.answered
        bak("%2$d vuruşun %1$d'ine karşılık verdin. Kapı açık kalır — hiçbir yuva yanmadı.", [2, 9], "9 vuruşun 2'sine karşılık verdin. Kapı açık kalır — hiçbir yuva yanmadı.")
        bak("%2$d vuruşun %1$d'ine karşılık verdin. Kapı açık kalır — hiçbir yuva yanmadı.", [3, 9], "9 vuruşun 3'üne karşılık verdin. Kapı açık kalır — hiçbir yuva yanmadı.")
        bak("%2$d vuruşun %1$d'ine karşılık verdin. Kapı açık kalır — hiçbir yuva yanmadı.", [6, 9], "9 vuruşun 6'sına karşılık verdin. Kapı açık kalır — hiçbir yuva yanmadı.")
        bak("%2$d vuruşun %1$d'ine karşılık verdin. Kapı açık kalır — hiçbir yuva yanmadı.", [9, 9], "9 vuruşun 9'una karşılık verdin. Kapı açık kalır — hiçbir yuva yanmadı.")
        bak("%2$d vuruşun %1$d'ine karşılık verdin. Kapı açık kalır — hiçbir yuva yanmadı.", [0, 9], "9 vuruşun 0'ına karşılık verdin. Kapı açık kalır — hiçbir yuva yanmadı.")
        // highway.earn.usedA11y
        bak("%1$@: bugün %3$d hakkın %2$d'i", ["Quest", 3, 9], "Quest: bugün 9 hakkın 3'ü")
        bak("%1$@: bugün %3$d hakkın %2$d'i", ["Quest", 6, 9], "Quest: bugün 9 hakkın 6'sı")
        // rift.nextKey
        bak("SONRAKİ ANAHTAR %d'DE", [1], "SONRAKİ ANAHTAR 1'DE")
        bak("SONRAKİ ANAHTAR %d'DE", [3], "SONRAKİ ANAHTAR 3'TE")
        bak("SONRAKİ ANAHTAR %d'DE", [6], "SONRAKİ ANAHTAR 6'DA")
        bak("SONRAKİ ANAHTAR %d'DE", [40], "SONRAKİ ANAHTAR 40'TA")
        // sk.ajan.likMesafesi — X119: «marjın» → «teminatın» (Onay 268 B, Server c75346ae/52710750 aynası)
        bak("%@ kaldıraçla likidasyon girişten yaklaşık %%%@ uzakta; %%1'lik hareket teminatın %%%@'si.", ["10x", "9,5", "10"], "10x kaldıraçla likidasyon girişten yaklaşık %9,5 uzakta; %1'lik hareket teminatın %10'u.")
        bak("%@ kaldıraçla likidasyon girişten yaklaşık %%%@ uzakta; %%1'lik hareket teminatın %%%@'si.", ["10x", "9,5", "20"], "10x kaldıraçla likidasyon girişten yaklaşık %9,5 uzakta; %1'lik hareket teminatın %20'si.")
        bak("%@ kaldıraçla likidasyon girişten yaklaşık %%%@ uzakta; %%1'lik hareket teminatın %%%@'si.", ["10x", "9,5", "2,50"], "10x kaldıraçla likidasyon girişten yaklaşık %9,5 uzakta; %1'lik hareket teminatın %2,50'si.")
        bak("%@ kaldıraçla likidasyon girişten yaklaşık %%%@ uzakta; %%1'lik hareket teminatın %%%@'si.", ["10x", "9,5", "6"], "10x kaldıraçla likidasyon girişten yaklaşık %9,5 uzakta; %1'lik hareket teminatın %6'sı.")
        // streak.dayBoundary.voice
        bak("Streak günü senin saatinle %@'te kapanır", ["03:00"], "Streak günü senin saatinle 03:00'te kapanır")
        bak("Streak günü senin saatinle %@'te kapanır", ["06:00"], "Streak günü senin saatinle 06:00'da kapanır")
        bak("Streak günü senin saatinle %@'te kapanır", ["21:00"], "Streak günü senin saatinle 21:00'de kapanır")
        // subs.tenure.dayOne
        bak("%@ yerini %@'den beri tutuyor — ilk gün.", ["Pro", "Ocak 2025"], "Pro yerini Ocak 2025'ten beri tutuyor — ilk gün.")
        bak("%@ yerini %@'den beri tutuyor — ilk gün.", ["Pro", "Mayıs 2026"], "Pro yerini Mayıs 2026'dan beri tutuyor — ilk gün.")
        bak("%@ yerini %@'den beri tutuyor — ilk gün.", ["Pro", "Ekim"], "Pro yerini Ekim'den beri tutuyor — ilk gün.")
        bak("%@ yerini %@'den beri tutuyor — ilk gün.", ["Pro", "Mart"], "Pro yerini Mart'tan beri tutuyor — ilk gün.")
        // tally.a11y.ceiling
        bak("hat %1$d'de biter, sayım bitmez", [1], "hat 1'de biter, sayım bitmez")
        bak("hat %1$d'de biter, sayım bitmez", [3], "hat 3'te biter, sayım bitmez")
        bak("hat %1$d'de biter, sayım bitmez", [6], "hat 6'da biter, sayım bitmez")
        // tally.a11y.knot.locked
        bak("%1$@, kilitli, %2$d'de", ["Düğüm", 1], "Düğüm, kilitli, 1'de")
        bak("%1$@, kilitli, %2$d'de", ["Düğüm", 3], "Düğüm, kilitli, 3'te")
        bak("%1$@, kilitli, %2$d'de", ["Düğüm", 6], "Düğüm, kilitli, 6'da")
        // I-P12a-1 · `sk.train.p12.sonraVardi` (Server S-P12-1, Onay 226 A-7): %3$@ yalnız TP/SL alır (pilot `lh.after`);
        // yardımcı «TP'ye · SL'ye» baytını korur. Sayı satırı yardımcının bu şablonda eki gerçekten yeniden kurduğunu sınar.
        bak("Tur %1$@: %2$@ fiyatından elle kapandı; fiyat %4$@ sonra %3$@'ye vardı.", ["3", "76.006,11", "TP", "12 dk"], "Tur 3: 76.006,11 fiyatından elle kapandı; fiyat 12 dk sonra TP'ye vardı.")
        bak("Tur %1$@: %2$@ fiyatından elle kapandı; fiyat %4$@ sonra %3$@'ye vardı.", ["7", "75.910,02", "SL", "4 dk"], "Tur 7: 75.910,02 fiyatından elle kapandı; fiyat 4 dk sonra SL'ye vardı.")
        bak("Tur %1$@: %2$@ fiyatından elle kapandı; fiyat %4$@ sonra %3$@'ye vardı.", ["3", "76.006,11", "76.425,79", "12 dk"], "Tur 3: 76.006,11 fiyatından elle kapandı; fiyat 12 dk sonra 76.425,79'a vardı.")
        // tally.ceiling
        bak("HAT %1$d'DE BİTER. SAYIM BİTMEZ.", [1], "HAT 1'DE BİTER. SAYIM BİTMEZ.")
        bak("HAT %1$d'DE BİTER. SAYIM BİTMEZ.", [3], "HAT 3'TE BİTER. SAYIM BİTMEZ.")
        bak("HAT %1$d'DE BİTER. SAYIM BİTMEZ.", [6], "HAT 6'DA BİTER. SAYIM BİTMEZ.")
        // İşaret ve sözcük
        bak("GÜN %d'İ AL", [-3], "GÜN -3'Ü AL")
        bak("%@'den beri", ["Ekim"], "Ekim'den beri")
        bak("%@'den beri", ["Mayıs"], "Mayıs'tan beri")
        // EN ve tanınmayan ek dokunulmaz
        bak("CLAIM DAY %d", [3], "CLAIM DAY 3", dil: "en")
        bak("%@'s day %d'e", ["Bob", 2], "Bob's day 2'e", dil: "en")
        bak("%d'xyz", [3], "3'xyz")
        // Çoğul yolu (subs.tenure): stringsdict biçimi bozulmasın diye ek, biçimlenmiş metinde düzeltilir
        bakCogul("Pro yerini 12 gün tutuyor — Mayıs 2026'den beri.", sablon: "%1$@ yerini %2$#@days@ tutuyor — %3$@'den beri.",
                 ["Pro", 12, "Mayıs 2026"], "Pro yerini 12 gün tutuyor — Mayıs 2026'dan beri.")
        bakCogul("Pro yerini 1 gün tutuyor — Ocak 2025'den beri.", sablon: "%1$@ yerini %2$#@days@ tutuyor — %3$@'den beri.",
                 ["Pro", 1, "Ocak 2025"], "Pro yerini 1 gün tutuyor — Ocak 2025'ten beri.")
        bakCogul("Pro yerini 40 gün tutuyor — Ekim'den beri.", sablon: "%1$@ yerini %2$#@days@ tutuyor — %3$@'den beri.",
                 ["Pro", 40, "Ekim"], "Pro yerini 40 gün tutuyor — Ekim'den beri.")
        print("IDDIA \(iddia) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
