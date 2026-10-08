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
        bak("Tier %d'ye Ulaşıldı", [2], "Tier 2'ye Ulaşıldı")
        bak("Tier %d'ye Ulaşıldı", [3], "Tier 3'e Ulaşıldı")
        bak("Tier %d'ye Ulaşıldı", [6], "Tier 6'ya Ulaşıldı")
        bak("Slot %d'e Kuşan", [2], "Slot 2'ye Kuşan")
        bak("Slot %d'e Kuşan", [1], "Slot 1'e Kuşan")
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
        bak("Tier %1$d'desin · Tier %3$d'ye %2$d HXP.", [3, 120, 4], "Tier 3'tesin · Tier 4'e 120 HXP.")
        bak("Tier %1$d'desin · Tier %3$d'ye %2$d HXP.", [6, 120, 7], "Tier 6'dasın · Tier 7'ye 120 HXP.")
        bak("Tier %d'desin — zirve.", [9], "Tier 9'dasın — zirve.")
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
        // İşaret ve sözcük
        bak("GÜN %d'İ AL", [-3], "GÜN -3'Ü AL")
        bak("%@'den beri", ["Ekim"], "Ekim'den beri")
        bak("%@'den beri", ["Mayıs"], "Mayıs'tan beri")
        // EN ve tanınmayan ek dokunulmaz
        bak("CLAIM DAY %d", [3], "CLAIM DAY 3", dil: "en")
        bak("%@'s day %d'e", ["Bob", 2], "Bob's day 2'e", dil: "en")
        bak("%d'xyz", [3], "3'xyz")
        // Çoğul yolu: stringsdict biçimi bozulmasın diye ek, biçimlenmiş metinde düzeltilir
        iddia += 1
        let cikti = TurkceSayiEki.ciktiyiDuzelt("Pro yerini 12 gün tutuyor — Mayıs 2026'den beri.",
                                                sablon: "%1$@ yerini %2$#@days@ tutuyor — %3$@'den beri.",
                                                ["Pro", 12, "Mayıs 2026"], dil: "tr")
        if cikti != "Pro yerini 12 gün tutuyor — Mayıs 2026'dan beri." {
            dusen += 1
            print("✕ çoğul yolu → \(cikti)")
        }
        print("IDDIA \(iddia) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
