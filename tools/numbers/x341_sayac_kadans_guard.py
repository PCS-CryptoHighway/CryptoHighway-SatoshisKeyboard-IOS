#!/usr/bin/env python3
"""X341 SAYAÇ SANİYESİ DONMAZ — TF 2017 söz doğrulaması Y3 (2026-11-16)

Kanıt: `TF-2017-kanit/son-dogrulama-79c36e7e/RAPOR-SOZ.md` Y3 · kareler `soz/tr/s26` · `s27`:
Pro › GÜNLÜK OPERASYON › SAYAÇ «SONRAKİ ROTASYON 09:22:10» 14 sn arayla iki karede aynı.
Kök: `CountdownCadence.step` (PK-teknik-21) kalan > 1 sa iken 60 sn adım veriyordu; metin
`TimeWindow.clock` «SS:DD:SS» saniye basıyor → saniye hanesi 60 sn donup 60 atlıyordu
(swiftc ölçümü, onarım öncesi: 9 sa 22 dk 10 sn kala tik aralıkları 60, 60, 60, 60).
Rol: kadans metnin çözünürlüğünü aşmaz (`CountdownSchedule.cozunurluk`, varsayılan 1 sn).

  S · Saf takvim (swiftc, `Utils/CountdownCadence.swift` + sınav): varsayılan çözünürlükte
      9 sa · 45 dk · 3 dk kala adım 1 sn; `cozunurluk: 60` 9 sa kala 60, 3.630 sn kala 30
      (eşik kırpması); bilinmeyen kalan 1; süre dolunca 60; düşük frekans kipi 60.
  Ç · Çözünürlük sözleşmesi: `CountdownSchedule.cozunurluk` varsayılanı `CountdownCadence.fine`,
      `step` onu uygular; `cozunurluk:` argümanı yalnız `TimeWindowLabel`de, yalnız `.ledger`
      (dakika çözünürlüklü «2 sa 11 dk») için kaba. Başka yerde açık `cozunurluk:` 🔴.
  P · Donmuş kadans: `.periodic(… by: CountdownCadence.interval(…))` kurulumda BİR KEZ okunur
      (sonra inceltilmez). Saniye basan sayaçta yok; izin yalnız saniye basmayan
      `SK/Train/SKP09Parcalari.swift` (STARTS saat ↔ k/n geçişi). İzin yalnız azalır.
  V · Vakum: Swift ≥ 400, `.countdown(` / `CountdownSchedule(` kullanan yüzey ≥ 40, swiftc koştu.

`SK_X341_KOK=<kök>` ile `CryptoHighway` başka kökten okunur (mutasyon koşusu).
Çıkış: 0 yeşil · 1 ihlal. Mutasyon: `x341_sayac_kadans_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
CH = Path(os.environ.get("SK_X341_KOK", str(KOK))) / "CryptoHighway"
KADANS = "Utils/CountdownCadence.swift"
ETIKET = "Components/Common/TimeWindowLabel.swift"
PERIODIC_IZIN = {"SK/Train/SKP09Parcalari.swift": 1}

SINAV = r'''
import SwiftUI
func adimlar(_ s: CountdownSchedule, kalan: TimeInterval?, mod: TimelineScheduleMode = .normal, n: Int = 3) -> [Int] {
    let t0 = Date(timeIntervalSince1970: 1_000_000)
    let s2 = CountdownSchedule(deadline: kalan.map { t0.addingTimeInterval($0) }, cozunurluk: s.cozunurluk)
    let it = s2.entries(from: t0, mode: mod)
    var once = it.next()!, cikti: [Int] = []
    for _ in 0..<n { let x = it.next()!; cikti.append(Int(x.timeIntervalSince(once).rounded())); once = x }
    return cikti
}
let ince = CountdownSchedule(deadline: nil)
let kaba = CountdownSchedule(deadline: nil, cozunurluk: CountdownCadence.coarse)
print("S1", adimlar(ince, kalan: 9 * 3600 + 22 * 60 + 10))
print("S2", adimlar(ince, kalan: 45 * 60))
print("S3", adimlar(ince, kalan: 180))
print("S4", adimlar(kaba, kalan: 9 * 3600))
print("S5", adimlar(kaba, kalan: 3630, n: 1))
print("S6", adimlar(ince, kalan: nil))
print("S7", adimlar(ince, kalan: -5))
print("S8", adimlar(ince, kalan: 9 * 3600, mod: .lowFrequency))
'''
BEKLENEN = {
    "S1": "[1, 1, 1]", "S2": "[1, 1, 1]", "S3": "[1, 1, 1]", "S4": "[60, 60, 60]",
    "S5": "[30]", "S6": "[1, 1, 1]", "S7": "[60, 60, 60]", "S8": "[60, 60, 60]",
}


def kod(src: str) -> str:
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    return "\n".join(s if s.find("//") < 0 else s[: s.find("//")] for s in src.split("\n"))


def swiftc_sinav(hata) -> bool:
    env = dict(os.environ, DEVELOPER_DIR="/Applications/Xcode.app/Contents/Developer")
    with tempfile.TemporaryDirectory(prefix="sk-x341-") as d:
        main = Path(d) / "main.swift"
        main.write_text(SINAV, encoding="utf-8")
        exe = Path(d) / "sinav"
        try:
            p = subprocess.run(["xcrun", "--sdk", "macosx", "swiftc", "-o", str(exe), str(CH / KADANS), str(main)],
                               capture_output=True, text=True, env=env, timeout=300)
        except subprocess.TimeoutExpired:
            hata("V", False, "swiftc 300 sn'de bitmedi — ÖLÇÜLEMEDİ")
            return False
        if p.returncode != 0:
            hata("S", False, "swiftc derlemedi: " + (p.stderr.strip().splitlines() or ["?"])[0][:200])
            return False
        try:
            q = subprocess.run([str(exe)], capture_output=True, text=True, timeout=60)
        except subprocess.TimeoutExpired:
            hata("V", False, "sınav 60 sn'de bitmedi — ÖLÇÜLEMEDİ")
            return False
        gelen = dict(l.split(" ", 1) for l in q.stdout.strip().splitlines() if " " in l)
        for k, v in BEKLENEN.items():
            hata("S", gelen.get(k) == v, f"{k} adım {gelen.get(k)} ≠ {v}")
        return True


def main() -> int:
    hata_l: list[str] = []

    def yasa(harf: str, kosul: bool, ileti: str) -> None:
        if not kosul:
            hata_l.append(f"{harf} {ileti}")

    dosyalar = sorted(CH.rglob("*.swift"))
    yasa("V", len(dosyalar) >= 400, f"Swift dosyası {len(dosyalar)} < 400")

    kd = kod((CH / KADANS).read_text(encoding="utf-8")) if (CH / KADANS).exists() else ""
    yasa("V", bool(kd), f"{KADANS} yok")
    yasa("Ç", "var cozunurluk: TimeInterval = CountdownCadence.fine" in kd, "CountdownSchedule.cozunurluk varsayılanı 1 sn değil")
    yasa("Ç", "return min(adim, max(fine, cozunurluk))" in kd, "step çözünürlüğü uygulamıyor")
    yasa("Ç", "cozunurluk: cozunurluk)" in kd, "takvim çözünürlüğü step'e geçirmiyor")

    yuzey, periodic, acik = 0, {}, []
    for p in dosyalar:
        rel = p.relative_to(CH).as_posix()
        t = kod(p.read_text(encoding="utf-8", errors="ignore"))
        if rel == KADANS:
            continue
        yuzey += len(re.findall(r"TimelineView\((\.countdown\(|CountdownSchedule\()", t))
        for m in re.finditer(r"\.periodic\([^\n]*by:\s*CountdownCadence\.interval\(", t):
            periodic.setdefault(rel, []).append(f"{rel}:{t.count(chr(10), 0, m.start()) + 1}")
        for m in re.finditer(r"cozunurluk:", t):
            satir = t[t.rfind("\n", 0, m.start()) + 1: t.find("\n", m.start())]
            if not (rel == ETIKET and "cozunurluk: format == .ledger ? CountdownCadence.coarse : CountdownCadence.fine" in satir):
                acik.append(f"{rel}:{t.count(chr(10), 0, m.start()) + 1}")
    yasa("Ç", not acik, "açık `cozunurluk:` (saniye basan sayaç kabalaşır): " + ", ".join(acik))
    et = kod((CH / ETIKET).read_text(encoding="utf-8")) if (CH / ETIKET).exists() else ""
    yasa("Ç", "cozunurluk: format == .ledger ? CountdownCadence.coarse : CountdownCadence.fine" in et,
         "TimeWindowLabel çözünürlüğü biçimden türetmiyor")
    for rel, yerler in sorted(periodic.items()):
        yasa("P", len(yerler) <= PERIODIC_IZIN.get(rel, 0), "kurulumda donan kadans: " + ", ".join(yerler))
    for rel, izin in PERIODIC_IZIN.items():
        yasa("P", len(periodic.get(rel, [])) == izin, f"izin bayat: {rel} izin {izin}, bulunan {len(periodic.get(rel, []))}")
    yasa("V", yuzey >= 40, f"geri sayım yüzeyi {yuzey} < 40 (tarama kör)")

    sinav = swiftc_sinav(yasa) if kd else False

    if hata_l:
        print("\n".join(hata_l))
        print(f"🔴 x341_sayac_kadans: {len(hata_l)} ihlal")
        return 1
    print(f"✅ x341_sayac_kadans: S swiftc {len(BEKLENEN)} vaka{'' if sinav else ' (koşmadı)'} · Ç çözünürlük · P izin {sum(PERIODIC_IZIN.values())} · {yuzey} geri sayım yüzeyi")
    return 0


if __name__ == "__main__":
    sys.exit(main())
