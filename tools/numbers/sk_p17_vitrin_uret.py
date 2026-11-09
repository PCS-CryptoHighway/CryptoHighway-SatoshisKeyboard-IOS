#!/usr/bin/env python3
"""
sk_p17_vitrin_uret — I-P17b vitrin fikstürü: `karne-*` hâllerini Server'ın saf işlevleriyle (`sk_p17_vitrin_karne_uret.ts`) kurar,
ders metnini (`p17.json › metin.{en,tr}`) `ders` · `dersTr`a koyar, Swift gömüsünü bayt bayt yeniden yazar. Nöbet değildir.
Kullanım: python3 tools/numbers/sk_p17_vitrin_uret.py <Server kökü>
"""
from __future__ import annotations

import copy
import json
import subprocess
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
FIKSTUR = BURASI / "sk_p17_vitrin_fikstur.json"
URET = BURASI / "sk_p17_vitrin_karne_uret.ts"
GOMU = BURASI.parent.parent / "CryptoHighway/SK/Train/SKP17VitrinFiksturu.swift"


def main() -> int:
    kok = Path(sys.argv[1]).resolve()
    f = json.loads(FIKSTUR.read_text(encoding="utf-8"))
    cikti = subprocess.run([str(kok / "node_modules/.bin/tsx"), str(URET), str(kok), str(FIKSTUR)], cwd=kok, capture_output=True, text=True, check=True)
    haller = json.loads(cikti.stdout.strip().splitlines()[-1])
    taban = f["haller"]["tur-bitti"]
    for ad, h in haller.items():
        s = copy.deepcopy(taban["sefer"])
        t = s["turlar"][-1]
        s["durum"] = h["durum"]
        s["karne"], s["araKarne"] = None, None
        s[h["alan"]] = h["karne"]
        acik = h["durum"] == "ACIK"
        s["bitenTur"] = 0 if acik else 1
        s["bitti"] = None if acik else s["bitti"]
        s["id"] = "vitrin-" + ad
        t["durum"] = h["turDurum"]
        t["sonuc"] = h["sonuc"]
        t["netP1x"] = None if acik else 0
        t["kapandi"] = None if acik else t["kapandi"]
        t["kapatan"] = None if acik else t["kapatan"]
        t["gorunurDurum"]["bolgeler"] = h["bolgeler"]
        f["haller"][ad] = {"sefer": s, "onizleme": None, "taslak": None}
    # tur-bitti: gerçek akış (biten sefer + karne); karne-bitti ile aynı karne.
    f["haller"]["tur-bitti"]["sefer"]["karne"] = haller["karne-az"]["karne"]
    # HAZIR_DEGIL satırı sunucunun (Server `kabulRetOnizlemesi`).
    f["haller"]["hazir-degil"]["onizleme"].pop("kilitSatiri", None)
    f["haller"]["hazir-degil"]["onizleme"]["kilitMum"] = 21
    metin = json.loads((kok / "src/content/sk/train/dersler/p17.json").read_text(encoding="utf-8"))["metin"]
    f["ders"]["sonucCumleleri"] = metin["en"]["sonucCumleleri"]
    tr = copy.deepcopy(f["ders"])
    for alan in ("baslik", "vaat", "sonucCumleleri"):
        if alan in metin["tr"]:
            tr[alan] = metin["tr"][alan]
    f["dersTr"] = tr
    json_metni = json.dumps(f, ensure_ascii=False, indent=1)
    FIKSTUR.write_text(json_metni, encoding="utf-8")
    g = GOMU.read_text(encoding="utf-8")
    bas = g.index('#"""\n') + 5
    son = g.rindex('"""#')
    GOMU.write_text(g[:bas] + json_metni + "\n" + g[son:], encoding="utf-8")
    print(f"vitrin {len(f['haller'])} hâl · ders + dersTr")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
