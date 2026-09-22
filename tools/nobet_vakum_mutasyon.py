#!/usr/bin/env python3
"""
`nobet_vakum_kapisi` GEÇİCİ YÜKSELİŞİ KÖR MÜ? — mutasyon sınavı (2026-09-22,
denetim M1-B #33).

Taban 5 → 6 yükselişi artık adlı ve tarihlidir. Bu betik o iki bağın ve
mandalın kendisinin gerçekten kırmızı yaktığını gösterir.

⚠ CANLI AĞACA DOKUNMAZ: `tools/` geçici bir köke kopyalanır, mutasyon
  KOPYADA yapılır ve kopyadaki kapı koşulur (kapı kökünü kendi yerinden
  çözer, boş ağacı da kendi `tools/`undan kurar). Canlı dosyalar okunur,
  yazılmaz.

Koşum: python3 tools/nobet_vakum_mutasyon.py
"""
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[1]
KAPI = "tools/nobet_vakum_kapisi.py"
TABAN = "tools/nobet_vakum_taban.txt"


def kapi_mut(kaynak: str, eski: str, yeni: str) -> str:
    if kaynak.count(eski) != 1:
        raise SystemExit(f"🔴 SINAV VAKUMU: `{eski}` kapıda tam bir kez YOK.")
    return kaynak.replace(eski, yeni, 1)


def taban_mut(kaynak: str, deger: int) -> str:
    return re.sub(r"\A\s*\d+", str(deger), kaynak, count=1)


MUTASYONLAR = [
    ("M1 son gün geçmişte", KAPI,
     lambda s: kapi_mut(s, '"son_gun": "2026-10-05"', '"son_gun": "2000-01-01"'),
     "SÜRE DOLDU"),
    ("M2 yükselişin sahibi başka nöbet", KAPI,
     lambda s: kapi_mut(s, '"nobet": "tools/numbers/anayasa_kapi_kaydi_guard.py"',
                        '"nobet": "tools/numbers/olmayan_guard.py"'),
     "SAHİBİ KÖR DEĞİL"),
    ("M3 taban 6 → 7 (genişleme)", TABAN, lambda s: taban_mut(s, 7),
     "gerekçesiz genişleme"),
    ("M4 taban 6 → 5 (kör 6 > taban)", TABAN, lambda s: taban_mut(s, 5),
     "MANDAL KIRILDI"),
]


def kos(kok: Path):
    r = subprocess.run([sys.executable, str(kok / KAPI)], cwd=kok,
                       capture_output=True, text=True, timeout=300)
    return r.returncode, r.stdout + r.stderr


def main() -> int:
    kalan = 0
    with tempfile.TemporaryDirectory(prefix="vakum-mut-") as tmp:
        kok = Path(tmp)
        shutil.copytree(KOK / "tools", kok / "tools",
                        ignore=shutil.ignore_patterns("__pycache__"))
        rc, out = kos(kok)
        if rc != 0:
            print("🔴 SINAV VAKUMU: mutasyonsuz kopya zaten kırmızı — sınav ölçmüyor.")
            print(out[-600:])
            return 1
        print("ⓘ  mutasyonsuz kopya                        → 🟢 yeşil")
        for ad, dosya, mut, beklenen in MUTASYONLAR:
            yol = kok / dosya
            asil = yol.read_text(encoding="utf-8")
            try:
                yol.write_text(mut(asil), encoding="utf-8")
                rc, out = kos(kok)
            finally:
                yol.write_text(asil, encoding="utf-8")
            if rc != 0 and beklenen in out:
                print(f"🔴 {ad:<40} → kırmızı ({beklenen})")
            else:
                kalan += 1
                print(f"✕  {ad:<40} → KIRMIZI YANMADI (rc {rc})")
    if kalan:
        print(f"\n🔴 {kalan}/{len(MUTASYONLAR)} mutasyon görülmedi — kapı KÖR.")
        return 1
    print(f"\n✅ {len(MUTASYONLAR)}/{len(MUTASYONLAR)} mutasyon kırmızı yaktı; "
          "canlı ağaca yazılmadı.")
    return 0


# ⚠ Nöbet keşif kuyruğu tek parça YAZILMAZ: `nobetler.sh` ve
# `nobet_vakum_kapisi` o deseni nöbet sayar (emsal activity_kart_envanteri_mutasyon).
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
