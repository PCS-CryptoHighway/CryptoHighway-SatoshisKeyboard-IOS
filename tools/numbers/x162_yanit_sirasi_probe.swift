// X162 çekirdek sınavı — `SKYanitSirasi` + `SKYenilemeKapisi` (yalnız Foundation).
// Çıktı tek satır JSON: [{"ad": …, "tuttu": Bool}]. Yalnız `x162_yanit_sirasi_guard` derler.

import Foundation

@main
struct X162SiraProbe {
    static func main() {
        var v: [(String, Bool)] = []
        var s = SKYanitSirasi()
        v.append(("hiç istek yokken nesil 0 yazar", s.yazar("a", 0) && s.sonNo("a") == 0))
        let a1 = s.basla("a")
        let a2 = s.basla("a")
        v.append(("eski numara yazmaz", !s.yazar("a", a1)))
        v.append(("son numara yazar", s.yazar("a", a2)))
        v.append(("istek çıkınca nesil 0 artık yazmaz", !s.yazar("a", 0)))
        let b1 = s.basla("b")
        v.append(("anahtarlar ayrık: b a'yı bozmaz", s.yazar("a", a2) && s.yazar("b", b1)))
        s.basla("a")
        v.append(("geçersiz kılma: numarası atılan basla eskiyi düşürür", !s.yazar("a", a2)))
        v.append(("sonNo son verilen numara", s.sonNo("a") == 3 && s.sonNo("b") == 1))
        v.append(("canlı yokken yanıt yazar", !SKYanitSirasi.canliKalir(canliDamga: nil, yanitNo: 3)))
        v.append(("canlı istekten ÖNCE geldi → yanıt ezer", !SKYanitSirasi.canliKalir(canliDamga: 2, yanitNo: 3)))
        v.append(("canlı istek çıktıktan sonra geldi → kalır", SKYanitSirasi.canliKalir(canliDamga: 3, yanitNo: 3)))
        v.append(("canlı daha yeni istekten sonra → kalır", SKYanitSirasi.canliKalir(canliDamga: 4, yanitNo: 3)))

        var k = SKYenilemeKapisi()
        v.append(("boş kapı: ilk sinyal okur", k.iste()))
        v.append(("uçuşta sinyal atılmaz, biriktirilir", !k.iste() && k.bekleyen))
        v.append(("kare yağmuru tek ek tura iner", !k.iste() && !k.iste()))
        v.append(("uçuş bitti, biriken var → bir tur daha", k.bitti() && k.suruyor && !k.bekleyen))
        v.append(("ek tur bitti → kapı açılır", !k.bitti() && !k.suruyor))
        v.append(("açık kapıda sinyal yine okur", k.iste()))
        _ = k.iste()
        k.sifirla()
        v.append(("sıfırla: kapı açılır, biriken düşer", !k.suruyor && !k.bekleyen && k.iste()))

        // Sohbet geçmişi birleştirme: (id, an)
        typealias M = (id: String, an: String)
        let gecmis: [M] = [("a", "2026-11-13T10:00:00Z"), ("b", "2026-11-13T10:01:00Z")]
        let yerel: [M] = [("x", "2026-11-13T09:59:00Z"), ("b", "2026-11-13T10:01:00Z"), ("c", "2026-11-13T10:02:00Z")]
        let bir = SKYanitSirasi.gecmisBirlestir(gecmis: gecmis, yerel: yerel, kimlik: { $0.id }, an: { $0.an }).map(\.id)
        v.append(("geçmiş uçarken gelen canlı mesaj kalır", bir == ["a", "b", "c"]))
        v.append(("geçmişte olan mesaj iki kez girmez", bir.filter { $0 == "b" }.count == 1))
        v.append(("geçmişten eski yerel mesaj düşer (geçmiş gerçek)", !bir.contains("x")))
        let bos = SKYanitSirasi.gecmisBirlestir(gecmis: [M](), yerel: yerel, kimlik: { $0.id }, an: { $0.an }).map(\.id)
        v.append(("boş geçmiş yerel canlıyı silmez", bos == ["x", "b", "c"]))

        let satirlar = v.map { "{\"ad\":\"\($0.0)\",\"tuttu\":\($0.1)}" }
        print("[" + satirlar.joined(separator: ",") + "]")
    }
}
