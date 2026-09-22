"""
SK ÇEKMECE SÜRÜKLENME NÖBETİ (2026-09-22, M1-B düzeltme · denetim #48)

Sürükleme her karede `kaydirma`yı yazar. Gövde (~100 satırlık liste) aynı
yapıda yaşarsa her karede yeniden kurulur — hüküm 38'in 120 Hz kapısına
karşı bir yük. Nöbet YAPIYI çiviler:
  Y1 · gövde ayrı bir `View` yapısıdır (`SKCekmeceGovdesi`) ve `Equatable`dır;
  Y2 · o yapı `kaydirma`yı OKUMAZ;
  Y3 · dış sarmalayıcı gövdeyi `.equatable()` ile takar.
⚠ KAPSAM: kare maliyetini ÖLÇMEZ (simülatör 60 Hz'e kilitli, OLCUM.md
  simülatör örneklerini hükümden düşürür); cihaz ölçümü perf taramasının işi.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402

DOSYA = KOK / "CryptoHighway/SK/Kabuk/SKCekmece.swift"


def main() -> int:
    if not DOSYA.exists():
        print(f"🔴 KAYNAK YOK: {DOSYA.relative_to(KOK)}")
        return 1
    kod = yorumsuz(DOSYA.read_text(encoding="utf-8"))
    hata = []
    govde = ""
    m = re.search(r"struct SKCekmeceGovdesi\s*:\s*View\s*,\s*Equatable\s*\{", kod)
    if not m:
        hata.append("Y1 gövde ayrı bir `SKCekmeceGovdesi: View, Equatable` yapısı değil")
    else:
        sonraki = re.search(r"\n(private )?(struct|enum|extension) ", kod[m.end():])
        govde = kod[m.end(): m.end() + (sonraki.start() if sonraki else len(kod))]
        if "kaydirma" in govde:
            hata.append("Y2 gövde `kaydirma`yı okuyor — her sürükleme karesi gövdeyi yeniden kurar")
    if not re.search(r"SKCekmeceGovdesi\([^)]*\)\s*\.equatable\(\)", kod):
        hata.append("Y3 dış sarmalayıcı gövdeyi `.equatable()` ile takmıyor")
    if hata:
        print("🔴 SK ÇEKMECE SÜRÜKLENME — gövde sürükleme karesine bağlı:")
        for h in hata:
            print(f"   ✕ {h}")
        return 1
    print(f"✅ SK ÇEKMECE SÜRÜKLENME: gövde {len(govde.splitlines())} satırlık ayrı yapıda (Equatable), "
          "`kaydirma`yı okumuyor, `.equatable()` ile takılı")
    return 0


sys.exit(main())
