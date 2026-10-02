#!/usr/bin/env python3
"""
`para_yolu_plan_guard` mutasyonu — her bozulma KIRMIZI olmalı, kontrol yeşil.
Plan dosyalarına DOKUNMAZ: planların kopyası scratch'e (geçici dizin) yazılır,
nöbet `PARA_YOLU_PLANLARI` ile o kopyalara bakar. Sunucu gerçek olanıdır.

  K  kontrol: üç planın değişmemiş kopyası → yeşil
  M1 bir SK para dizini (`sk-paket`) bütün plan kopyalarından silinir → kırmızı (TÜRETİLEN adsız)
     🔴 (2026-10-02) Eskiden `sk-onboarding` idi; sunucuda o dizin artık para
     sembollerine dokunmuyor (para yolu `sk-paket`e taşındı) → TÜRETİLEN
     listede değil, silinmesi haklı olarak yeşil. Kurban artık kontrol
     koşusunun TÜRETİLEN satırında DOĞRULANIR; yoksa M1 KURULAMADI der.
  M2 yalnız 1.3 planı okunur (ilk-bulunan tek dosya davranışına dönüş) → kırmızı
  M3 hiçbir plan adayı yok → kırmızı (ÖLÇÜLEMEDİ)
  M4 `v3-apple` bütün plan kopyalarından silinir → kırmızı (ADLI adsız + F1)

Elle koşum:  python3 tools/numbers/para_yolu_plan_mutasyon.py
"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/para_yolu_plan_guard.py"
PLANLAR = Path.home() / ".claude" / "plans"
ESKI = PLANLAR / "continue-nifty-pnueli.md"
SK = [PLANLAR / "humming-yawning-moon.md", PLANLAR / "humming-yawning-moon-arsiv.md"]


M1_KURBAN = "sk-paket"


def kos(yollar: list[Path], tam: bool = False):
    env = dict(os.environ, PARA_YOLU_PLANLARI=os.pathsep.join(str(y) for y in yollar))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True)
    ilk = next((s for s in r.stdout.splitlines() if s.strip()), "")
    return (r.returncode, ilk, r.stdout) if tam else (r.returncode, ilk)


def turetilen(cikti: str) -> set[str]:
    for s in cikti.splitlines():
        if "TÜRETİLEN para dizini" in s and ":" in s:
            return {a.strip() for a in s.split(":", 1)[1].split("·")}
    return set()


def kopyala(d: Path, kaynaklar: list[Path], sil: str | None = None) -> list[Path]:
    cikti = []
    for k in kaynaklar:
        ham = k.read_text(encoding="utf-8")
        if sil is not None:
            ham = ham.replace(sil, "")
        hedef = d / k.name
        hedef.write_text(ham, encoding="utf-8")
        cikti.append(hedef)
    return cikti


def main() -> int:
    tum = [ESKI, *SK]
    eksik = [y.name for y in tum if not y.exists()]
    if eksik:
        print("🔴 ÖLÇÜLEMEDİ: plan dosyası yok → " + " · ".join(eksik))
        return 1
    sonuc: list[bool] = []
    with tempfile.TemporaryDirectory() as t:
        t = Path(t)
        dk, dm1, dm4 = t / "k", t / "m1", t / "m4"
        for d in (dk, dm1, dm4):
            d.mkdir()

        kontrol, ilk, kontrol_cikti = kos(kopyala(dk, tum), tam=True)
        print(f"K  kontrol (değişmemiş kopyalar): çıkış {kontrol} {'✅' if kontrol == 0 else '🔴'} · {ilk}")

        m1 = kopyala(dm1, tum, sil=M1_KURBAN)
        if M1_KURBAN not in turetilen(kontrol_cikti):
            print(f"M1: KURULAMADI — {M1_KURBAN} kontrol koşusunun TÜRETİLEN listesinde yok 🔴")
            sonuc.append(False)
        elif any(M1_KURBAN in y.read_text(encoding="utf-8") for y in m1):
            print("M1: silme uygulanamadı 🔴")
            sonuc.append(False)
        else:
            k, ilk = kos(m1)
            print(f"M1 {M1_KURBAN} planlardan silindi: çıkış {k} {'✅ kırmızı' if k == 1 else '🔴 yakalanmadı'} · {ilk}")
            sonuc.append(k == 1)

        k, ilk = kos([dk / ESKI.name])
        print(f"M2 yalnız 1.3 planı: çıkış {k} {'✅ kırmızı' if k == 1 else '🔴 yakalanmadı'} · {ilk}")
        sonuc.append(k == 1)

        k, ilk = kos([t / "yok-1.md", t / "yok-2.md"])
        print(f"M3 plan adayı yok: çıkış {k} {'✅ kırmızı' if k == 1 else '🔴 yakalanmadı'} · {ilk}")
        sonuc.append(k == 1)

        k, ilk = kos(kopyala(dm4, tum, sil="v3-apple"))
        print(f"M4 v3-apple planlardan silindi: çıkış {k} {'✅ kırmızı' if k == 1 else '🔴 yakalanmadı'} · {ilk}")
        sonuc.append(k == 1)

    yakalanan = sum(sonuc)
    print(f"MUTASYON {yakalanan}/{len(sonuc)} kırmızı · kontrol {'yeşil' if kontrol == 0 else 'KIRMIZI'}")
    return 0 if kontrol == 0 and yakalanan == len(sonuc) else 1


if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
