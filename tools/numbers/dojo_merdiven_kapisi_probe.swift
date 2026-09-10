//
//  dojo_merdiven_kapisi_probe.swift
//  MERDİVEN YASASI fikstür sınavı — `FightCeremonyGate.swift` ile birlikte
//  swiftc'e verilip GERÇEKTEN koşturulur. Derlenmeyen kanıt kanıt değildir.
//
//  Sınanan yasa (FightCeremonyCTA.decide):
//   1. Yenilgi merdiven AÇMAZ (unlocked dolu gelse bile).
//   2. Kapı yoksa tekrar hakkı (.oneMoreBout) durur.
//   3. Kapı varsa BİRİNCİL tuş kapıdır: hem AD hem SIRA hem HEDEF taşır.
//

import Foundation

@main
struct MerdivenProbe {
    static var dusen = 0

    static func iddia(_ kosul: Bool, _ ad: String) {
        if kosul {
            print("  ✓ \(ad)")
        } else {
            print("  ✕ \(ad)")
            dusen += 1
        }
    }

    static func main() {
        let kapi = FightUnlockedKataDTO(id: "kata_02", index: 2, title: "TWIN GATES")

        // ── YASA 3: temizlendi + kapı açıldı → kapı birincil, ADIYLA ve HEDEFİYLE
        let a = FightCeremonyCTA.decide(defeated: false, unlocked: kapi)
        if case let .openGate(kataId, label) = a {
            iddia(kataId == "kata_02", "acilan kapinin HEDEFI tasiniyor (kataId=kata_02)")
            iddia(label.contains("TWIN GATES"), "etikette dugumun ADI var")
            iddia(label.contains("02"), "etikette merdiven SIRASI var")
            iddia(!label.contains("ONE MORE BOUT"), "birincil tus artik 'bir daha dov' demiyor")
        } else {
            iddia(false, "temizlenen bout + acilan kapi → .openGate (gelen: \(a))")
        }

        // ── YASA 1: yenilgi merdiven açmaz (kapı dolu gelse bile)
        let b = FightCeremonyCTA.decide(defeated: true, unlocked: kapi)
        iddia(b == .attackAgain, "YENILGI: kapi dolu gelse bile birincil tus ATTACK AGAIN")
        let c = FightCeremonyCTA.decide(defeated: true, unlocked: nil)
        iddia(c == .attackAgain, "YENILGI + kapi yok: ATTACK AGAIN")

        // ── YASA 2: temizledi ama yeni kapı yok (tekrar temizleyiş / tepe)
        let d = FightCeremonyCTA.decide(defeated: false, unlocked: nil)
        iddia(d == .oneMoreBout, "kapi yok → tekrar antrenman hakki (.oneMoreBout) DURUYOR")

        // ── Etiket biçimi: sıra iki hane, ad büyük harf, ilerleme oku
        iddia(
            FightCeremonyCTA.gateLabel(index: 2, title: "Twin Gates") == "KATA 02 · TWIN GATES ›",
            "etiket bicimi: 'KATA 02 · TWIN GATES ›'"
        )
        iddia(
            FightCeremonyCTA.gateLabel(index: 10, title: "X") == "KATA 10 · X ›",
            "iki haneli sira kirpilmiyor (KATA 10)"
        )

        // ── Kapı ≠ tekrar: iki hâl EŞİT olamaz (tuş gerçekten değişiyor)
        iddia(a != d, ".openGate ile .oneMoreBout ayri hallerdir")

        if dusen > 0 {
            print("🔴 MERDİVEN YASASI: \(dusen) iddia düştü")
            exit(1)
        }
        print("🟢 MERDİVEN YASASI: 10/10 iddia geçti")
    }
}
