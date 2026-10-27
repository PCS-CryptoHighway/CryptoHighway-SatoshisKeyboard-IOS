// sk_deneme_toreni_probe.swift — sk_deneme_toreni_guard fikstürü (Blok 269 · T5).
//
// `CelebrationExclusion.swift` + `SKDenemeTorenKapisi.swift` + `SKKlavyeKusanma.swift`
// ile birlikte `swiftc -parse-as-library` derlenir. Taşıyıcı sahte değil SAYAÇTIR:
// ağ yok, yalnız kaç istek, hangi yol, hangi gövde gittiği sayılır.
// Çıktı: her iddia `✓ <yasa> …` ya da `✕ <yasa> …`, sonda `IDDIA n DUSEN m`.

import Foundation

final class SKProbeSayaci {
    var cagrilar: [(yol: String, govde: Data)] = []
}

@main
struct SKDenemeToreniProbe {
    static var iddia = 0
    static var dusen = 0

    static func bak(_ yasa: String, _ tamam: Bool, _ ad: String) {
        iddia += 1
        if tamam { print("✓ \(yasa) \(ad)") } else { dusen += 1; print("✕ \(yasa) \(ad)") }
    }

    static func kus(_ cevap: SKKusanmaCevabi, id: String = "6f9b2c1e-0b7a-4c55-9d1e-2a4f0c3b7e10")
        async -> (SKKusanmaSonucu, SKProbeSayaci) {
        let s = SKProbeSayaci()
        let r = await SKKlavyeKusanma.kus(id: id) { yol, govde in
            s.cagrilar.append((yol, (try? JSONEncoder().encode(govde)) ?? Data()))
            return cevap
        }
        return (r, s)
    }

    static func main() async {
        // ── C1 · başka tören açıkken açılmaz; açılınca kendini ilan eder ────────
        let bayraklar: [(String, (Bool) -> Void)] = [
            ("setCeremonyActive", { CelebrationExclusion.setCeremonyActive = $0 }),
            ("omegatsuActive", { CelebrationExclusion.omegatsuActive = $0 }),
            ("achievementActive", { CelebrationExclusion.achievementActive = $0 }),
            ("dojoHandoffActive", { CelebrationExclusion.dojoHandoffActive = $0 }),
            ("purchaseAscensionActive", { CelebrationExclusion.purchaseAscensionActive = $0 }),
            ("moneySurfaceActive", { CelebrationExclusion.moneySurfaceActive = $0 }),
            ("firstLaunchDisclaimerBlocking", { CelebrationExclusion.firstLaunchDisclaimerBlocking = $0 }),
        ]
        for (ad, yaz) in bayraklar {
            yaz(true)
            let acildi = SKDenemeTorenKapisi.ac()
            bak("C1", !acildi && !CelebrationExclusion.trialCeremonyActive, "\(ad) açıkken deneme töreni açılmaz")
            yaz(false)
        }
        bak("C1", CelebrationExclusion.quietForAutoPresent, "fikstür sessiz başlıyor")
        let ilk = SKDenemeTorenKapisi.ac()
        bak("C1", ilk && CelebrationExclusion.trialCeremonyActive, "sessizken açılır ve trialCeremonyActive ilan edilir")
        bak("C1", !CelebrationExclusion.quietForAutoPresent, "deneme töreni açıkken başka auto-present için ortam sessiz değil")
        bak("C1", !SKDenemeTorenKapisi.ac(), "açıkken ikinci kez açılmaz")
        SKDenemeTorenKapisi.kapat()
        bak("C1", !CelebrationExclusion.trialCeremonyActive && CelebrationExclusion.quietForAutoPresent,
            "kapanınca bayrak iner, ortam yeniden sessiz")

        // ── C2 · Equip → tek POST /sk/keyboard/equip, gövde {keyboardId} ─────────
        let id = "6f9b2c1e-0b7a-4c55-9d1e-2a4f0c3b7e10"
        let (r2, s2) = await kus(.tamam, id: id)
        bak("C2", s2.cagrilar.count == 1, "bir basış = tek istek (\(s2.cagrilar.count))")
        bak("C2", s2.cagrilar.first?.yol == "/sk/keyboard/equip", "yol /sk/keyboard/equip")
        let govde = s2.cagrilar.first.flatMap { try? JSONSerialization.jsonObject(with: $0.govde) as? [String: Any] }
        bak("C2", govde?.count == 1 && (govde?["keyboardId"] as? String) == id, "gövde yalnız {keyboardId: <klavye id>}")
        bak("C2", r2 == .kusandi, "200 → kuşandı")
        bak("C2", SKKlavyeKusanma.basilabilir(.hazir) && !SKKlavyeKusanma.basilabilir(.gidiyor)
            && !SKKlavyeKusanma.basilabilir(.sonuc(.kusandi)), "istek giderken ikinci basış istek doğurmaz")
        bak("C2", SKKlavyeKusanma.satir(.sonuc(.kusandi)) == nil, "kuşanınca satır yok")

        // ── C3 · 404 → satır, düğme yok, tek istekten fazlası yok ────────────────
        let (r3, s3) = await kus(.ret(durum: 404, kod: nil, satir: nil))
        bak("C3", r3 == .kapali(satir: nil), "404 (slot bayrağı kapalı) → kapalı, kuşanma yok")
        bak("C3", s3.cagrilar.count == 1, "404'te tek istek (\(s3.cagrilar.count))")
        bak("C3", !SKKlavyeKusanma.dugmeVar(.sonuc(r3)), "404'ten sonra Equip düğmesi çizilmez")
        bak("C3", !SKKlavyeKusanma.basilabilir(.sonuc(r3)), "404'ten sonra yeni istek yok")
        bak("C3", SKKlavyeKusanma.satir(.sonuc(r3)) == .kapali, "satırsız 404 → kapalı satırı")
        let (r3b, _) = await kus(.ret(durum: 404, kod: "KEYBOARD_NOT_FOUND", satir: "Keyboard not found"))
        bak("C3", SKKlavyeKusanma.satir(.sonuc(r3b)) == .sunucu("Keyboard not found"), "sunucunun satırı aynen yazılır")
        let (r3c, _) = await kus(.ret(durum: 409, kod: "TRIAL_ENDED", satir: "This trial keyboard has gone back to the Quantum Reforge"))
        bak("C3", r3c != .kusandi && !SKKlavyeKusanma.dugmeVar(.sonuc(r3c)), "409 ret kuşanma sayılmaz, satır düğmenin yerinde")
        let (r3d, _) = await kus(.ulasilamadi)
        bak("C3", r3d == .ulasilamadi && SKKlavyeKusanma.satir(.sonuc(r3d)) == .ulasilamadi, "ulaşılamadı → OFFLINE satırı")
        bak("C3", SKKlavyeKusanma.dugmeVar(.hazir) && SKKlavyeKusanma.satir(.hazir) == nil, "cevaptan önce düğme var, satır yok")

        print("IDDIA \(iddia) DUSEN \(dusen)")
    }
}
