#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""THE TALLY — yüzey haritası kaydı (idempotent).

`~/.claude/plans/piksel/yuzeyler.json`e `TallySeridi`yi ULASILAMAZ halkasıyla
yazar; kayıt varsa dokunmaz. Sayımlar (host · toplam) bir artar. Nöbet
`tally_icerik_guard.py` Y4 bu kaydı mühür ve dış-çağrı sayısıyla birlikte
ölçer; `yuzey_an_guard.py` ise ULAŞILAMAZ iddiasını KODA karşı doğrular.

Kullanım: python3 tools/toplama-hatti/yuzey_kaydi.py [--yol DOSYA]
"""
import argparse
import json
from pathlib import Path

KAYIT = {
    "ad": "TallySeridi",
    "sinif": "host",
    "halka": "ULASILAMAZ",
    "dosya": "Components/Tally/TallySeridi.swift",
    "adet": 1,
    "an": (
        "ULAŞILAMAZ — çetele şeridi (THE TALLY, toplama-hatti 21.6) kendi klasörü dışında "
        "hiçbir yerden çağrılmıyor (2026-09-10 ölçümü: dış=0) ve çağrılMAMALI: kasa "
        "(src/features/tally · GET /tally · POST /tally/draw) sunucuda henüz yok; defter "
        "inmeden monte edilen şerit oyuncuyu ulaştığı düğümde hiçliğe vardırır. Mühür kasa "
        "inip AchievementsView bağlayınca kalkar (tally_icerik_guard Y4 üç tarafı birden ölçer)."
    ),
}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--yol", default=str(Path.home() / ".claude/plans/piksel/yuzeyler.json"))
    a = ap.parse_args()
    yol = Path(a.yol).expanduser()
    d = json.loads(yol.read_text(encoding="utf-8"))
    ys = d["yuzeyler"]
    if any(y.get("ad") == KAYIT["ad"] for y in ys):
        print("zaten kayıtlı — dokunulmadı")
        return 0
    ys.append(KAYIT)
    d["sayimlar"]["host"] = d["sayimlar"].get("host", 0) + 1
    d["toplam"] = d.get("toplam", 0) + 1
    yol.write_text(json.dumps(d, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"eklendi · host={d['sayimlar']['host']} · toplam={d['toplam']} · adet={len(ys)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
