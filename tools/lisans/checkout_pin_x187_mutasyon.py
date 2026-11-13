#!/usr/bin/env python3
"""CHECKOUT PİN — mutasyon koşusu (X187, 2026-11-13) · tools/lisans/checkout_pin_x187_guard.py

Her mutant üretecin (`tools/lisans/uret.py`) GEÇİCİ kopyasını bozar; nöbet `SK_X187_KOK=<kopya>` ile koşar ve
beklenen yasayla KIRMIZI olmalı (çıkış ≠ 0, yasa adı çıktıda). KONTROL yeşil kalır. Depoya YAZILMAZ.
Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/lisans/checkout_pin_x187_guard.py"
U = "tools/lisans/uret.py"

# (ad, eski, yeni, beklenen yasa — None = KONTROL)
MUTANTLAR = [
    ("M1 yalnız ada bakar (HEAD karşılaştırması yok)", '            if h != p["revizyon"]:', "            if False:", "C1"),
    ("M2 --checkouts denetlenmez", '        return (None, [f"--checkouts {k} · {x}" for x in u]) if u else (k, [])', "        return (k, [])", "C3"),
    ("M3 en yeni ad-uyumlu aday koşulsuz seçilir", "        if not u:\n            return d, []", "        return d, []", "C1"),
    ("M4 revision'sız pin hoş görülür", '        elif not p.get("revizyon"):', "        elif False:", "C4"),
    ("M5 dal HEAD'i çözülmez (rev-parse yok)",
     '    r = subprocess.run(["git", "-C", d, "rev-parse", "--verify", "-q", "HEAD"], capture_output=True, text=True, env=git_ortami())\n'
     '    h = r.stdout.strip()\n    return h if r.returncode == 0 and re.fullmatch(r"[0-9a-f]{40}", h) else None',
     "    return None", "C4"),
    ("M6 uyuşmazlıkta üreteç durmaz", "    kok, uyusmaz = checkout_kok(pins)\n    if not kok:",
     "    kok, uyusmaz = checkout_kok(pins)\n    if not kok and not uyusmaz:", "C5"),
    ("M7 pin revision'ı okunmaz", '          "revizyon": p["state"].get("revision", "")}', '          "revizyon": ""}', "C4"),
    ("M8 uyumsuzlukta en yeni aday döner", "    return None, (ilk or [])", "    return (sorted(adaylar)[-1][1], []) if adaylar else (None, [])", "C2"),
    ("M9 ağaçta revision'sız pin (yalnız sürüm adı)", '        "revision" : "', '        "revisionX" : "', "C0"),
    ("M10 checkout_head dış GIT_DIR'i okur (X187-b eski hâli)",
     '"HEAD"], capture_output=True, text=True, env=git_ortami())', '"HEAD"], capture_output=True, text=True)', "C6"),
    ("KONTROL yorum satırı", 'DD_KOKU = "~/Library/Developer/Xcode/DerivedData"', '# kontrol\nDD_KOKU = "~/Library/Developer/Xcode/DerivedData"', None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = {"SK_X187_KOK": str(kok), "PATH": "/usr/bin:/bin:/usr/local/bin:/opt/homebrew/bin"}
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    kod, cikti = kos(KOK)
    print(f"M0 temiz ağaç exit={kod}  {cikti.splitlines()[-1][:110] if cikti else ''}")
    if kod != 0:
        print(cikti)
        return 1
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x187-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "tools/lisans", kopya / "tools/lisans", ignore=shutil.ignore_patterns("__pycache__"))
        rp = "CryptoHighway.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved"
        (kopya / rp).parent.mkdir(parents=True)
        shutil.copyfile(KOK / rp, kopya / rp)
        temiz = (KOK / U).read_text(encoding="utf-8")
        pin_temiz = (kopya / rp).read_text(encoding="utf-8")
        for ad, eski, yeni, beklenen in MUTANTLAR:
            hedef, kaynak = (kopya / rp, pin_temiz) if ad.startswith("M9") else (kopya / U, temiz)
            (kopya / U).write_text(temiz, encoding="utf-8")
            (kopya / rp).write_text(pin_temiz, encoding="utf-8")
            if kaynak.count(eski) < 1 or (kaynak is temiz and kaynak.count(eski) != 1):
                print(f"🔴 {ad}: çapa {kaynak.count(eski)} (1 olmalı)")
                continue
            hedef.write_text(kaynak.replace(eski, yeni, 1), encoding="utf-8")
            k, c = kos(kopya)
            ok = (k == 0) if beklenen is None else (k != 0 and f"✕ {beklenen} ·" in c)
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad:<46} exit={k} (beklenen {'0' if beklenen is None else '≠0 · ' + beklenen})")
            if not ok:
                print("      " + c.replace("\n", "\n      ")[:700])
    print(f"\n{'✅' if tamam == len(MUTANTLAR) else '🔴'} checkout_pin_x187 mutasyon {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
