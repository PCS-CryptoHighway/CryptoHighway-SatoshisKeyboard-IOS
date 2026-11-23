#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
DİL KODU ÖNBELLEĞİ NÖBETİ — #478 (sk-478-dil-onbellek, 2026-11-23)

`UygulamaDili.kod` her `AppLocale.t` / `buyukHarf(.dil)` çağrısında
UserDefaults okuyordu; SK Terminal'de (Debug, sim) ana iş parçacığının %43'ü
(IOS-xcode `donusum-kanit/perf/OLCUM.md`). Değer artık bellekte; bu nöbet
önbelleğin hem ÇALIŞTIĞINI hem BAYAT KALMADIĞINI ölçer. Gerçek
`CryptoHighway/Utils/BuyukHarf.swift` probla `swiftc` derlenir (dosya
bağımsızdır: yalnız Foundation + SwiftUI).

Yasalar:
  D1  dil yazılınca (önbellek doluyken) sonraki okuma yeni dili döner; yerel de
  D2  anahtar silinince "en"
  D3  başka UserDefaults örneği / başka iş parçacığı yazımı da tazeler
  D4  önbellek çalışır: değişmeyen dilde okuma doğrudan okumadan ≥ 5 kat hızlı
  D5  süreç dışı yazım (`defaults write`) 3 sn içinde görülür (KVO gözcüsü)
  D6  TEK OKUYUCU: uygulama kodunda `string(forKey: "app_language")` yalnız
      BuyukHarf.swift'te (+ LanguageManager'ın ilk açılış tohumu) geçer

Çıkış: kırmızı yasa varsa 1. Derleyici yoksa ÖLÇÜLEMEDİ (kırmızı).
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK))
from tools.ortak.derleyici import on_kontrol  # noqa: E402

UYG = KOK / "CryptoHighway"
BH = UYG / "Utils/BuyukHarf.swift"
PROB = Path(__file__).with_name("dil_onbellek_478_probe.swift")
ENV = {**os.environ, "DEVELOPER_DIR": os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")}
TOHUM = {"CryptoHighway/Service/LanguageManager.swift"}


def kos(argv, sure, **kw):
    try:
        return subprocess.run(argv, capture_output=True, text=True, timeout=sure, env=ENV, **kw)
    except subprocess.TimeoutExpired:
        return None


def d6() -> list[str]:
    kirmizi = []
    desen = re.compile(r'string\(forKey:\s*"app_language"\)')
    for p in sorted(UYG.rglob("*.swift")):
        rel = str(p.relative_to(KOK))
        if p == BH or rel in TOHUM:
            continue
        for i, l in enumerate(p.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
            if desen.search(l) and not l.lstrip().startswith("//"):
                kirmizi.append(f"{rel}:{i}")
    return kirmizi


def main() -> int:
    k = on_kontrol("DİL ÖNBELLEĞİ 478")
    if k is not None:
        return k
    sonuc: dict[str, tuple[bool, str]] = {}
    with tempfile.TemporaryDirectory() as td:
        ad = f"dilprob478_{os.getpid()}"
        exe = Path(td) / ad
        d = kos(["xcrun", "swiftc", "-O", "-parse-as-library", "-o", str(exe), str(BH), str(PROB)], 300, cwd=td)
        if d is None or d.returncode != 0:
            hata = "zaman aşımı" if d is None else ([l for l in d.stderr.splitlines() if "error:" in l] or ["?"])[0]
            print(f"🔴 DİL ÖNBELLEĞİ 478 — prob DERLENMEDİ: {hata}")
            return 1
        r = kos([str(exe)], 60, cwd=td)
        for l in (r.stdout if r else "").splitlines():
            p = l.split(" ", 2)
            if len(p) == 3 and p[1] in ("OK", "KIRMIZI"):
                sonuc[p[0]] = (p[1] == "OK", p[2])
        # D5 — süreç dışı yazım
        try:
            pr = subprocess.Popen([str(exe), "bekle"], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                  text=True, cwd=td, env=ENV)
            ilk = pr.stdout.readline().strip()
            if ilk.startswith("HAZIR"):
                kos(["defaults", "write", ad, "app_language", "tr"], 20)
            pr.stdin.write("\n")
            pr.stdin.flush()
            cikti, _ = pr.communicate(timeout=20)
            for l in cikti.splitlines():
                p = l.split(" ", 2)
                if len(p) == 3 and p[0] == "D5":
                    sonuc["D5"] = (p[1] == "OK", p[2])
        except Exception as e:  # noqa: BLE001
            try:
                pr.kill()
            except Exception:  # noqa: BLE001
                pass
            sonuc["D5"] = (False, f"prob koşmadı: {e}")
        finally:
            kos(["defaults", "delete", ad], 20)
    d6k = d6()
    sonuc["D6"] = (not d6k, "doğrudan okuyucu yok" if not d6k else "doğrudan okuyucu: " + ", ".join(d6k))

    kirmizi = 0
    for yasa in ("D1", "D1y", "D2", "D3", "D3b", "D4", "D5", "D6"):
        ok, ayr = sonuc.get(yasa, (False, "ÖLÇÜLEMEDİ: prob satırı yok"))
        print(f"{'✅' if ok else '🔴'} {yasa} {ayr}")
        kirmizi += 0 if ok else 1
    print(f"── DİL ÖNBELLEĞİ 478: {8 - kirmizi}/8 yasa yeşil")
    return 1 if kirmizi else 0


if __name__ == "__main__":
    sys.exit(main())
