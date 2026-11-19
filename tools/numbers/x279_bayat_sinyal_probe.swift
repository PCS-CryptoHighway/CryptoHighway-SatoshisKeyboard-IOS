// X279 çekirdek sınavı — `SignalUpdateEnvelope.coz` (RealTimeService.swift'ten nöbet keser) + dürtü zinciri.
// Çıktı tek satır JSON: [{"ad": …, "tuttu": Bool}]. Yalnız `x279_bayat_sinyal_guard` derler.

import Foundation

/// SignalRepository'nin önbellek davranışının sahte eşi: geçersiz kılma + zorla çekme sayacı.
final class SahteDepo {
    var onbellek: String? = "eski"
    var gecersiz = 0
    var cekme = 0
    func invalidateCurrent() { onbellek = nil; gecersiz += 1 }
    func fetch(forceRefresh: Bool) {
        if forceRefresh || onbellek == nil { cekme += 1; onbellek = "yeni" }
    }
}

/// ViewModel `sinyalDegisti()` zinciri: kare çözülürse geçersiz + zorla çek.
func kare(_ ham: String) -> SahteDepo {
    let d = SahteDepo()
    if SignalUpdateEnvelope.coz(Data(ham.utf8)) != nil {
        d.invalidateCurrent()
        d.fetch(forceRefresh: true)
    }
    return d
}

@main
struct X279Probe {
    static func main() {
        var v: [(String, Bool)] = []
        let upd = #"{"type":"signal:update","payload":{"kind":"UPDATED","signalId":"s1","ts":"2026-11-19T09:00:00Z"}}"#
        let d1 = kare(upd)
        v.append(("UPDATED karesi: önbellek düşer, bir kez çekilir", d1.gecersiz == 1 && d1.cekme == 1 && d1.onbellek == "yeni"))
        let cre = #"{"type":"signal:update","payload":{"kind":"CREATED","signalId":"s2","ts":"2026-11-19T09:00:00Z"}}"#
        v.append(("CREATED karesi de çeker", kare(cre).cekme == 1))
        let u = SignalUpdateEnvelope.coz(Data(upd.utf8))
        v.append(("alanlar çözülür", u == SignalUpdate(kind: "UPDATED", signalId: "s1", ts: "2026-11-19T09:00:00Z")))
        let yanlisTip = #"{"type":"clash:changed","payload":{"kind":"UPDATED","signalId":"s1","ts":"x"}}"#
        v.append(("başka tip: çekme 0", kare(yanlisTip).cekme == 0))
        let yanlisTur = #"{"type":"signal:update","payload":{"kind":"DELETED","signalId":"s1","ts":"x"}}"#
        v.append(("tanınmayan kind: çekme 0", kare(yanlisTur).cekme == 0))
        let bosId = #"{"type":"signal:update","payload":{"kind":"UPDATED","signalId":"  ","ts":"x"}}"#
        v.append(("boş signalId: çekme 0", kare(bosId).cekme == 0))
        let eksik = #"{"type":"signal:update","payload":{"kind":"UPDATED"}}"#
        v.append(("eksik alan: çekme 0", kare(eksik).cekme == 0))
        v.append(("bozuk JSON: çekme 0", kare("{not json").cekme == 0))

        let json = v.map { #"{"ad":"\#($0.0)","tuttu":\#($0.1)}"# }.joined(separator: ",")
        print("[\(json)]")
    }
}
