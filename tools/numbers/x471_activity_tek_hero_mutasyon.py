#!/usr/bin/env python3
"""X471 ACTIVITY TEK HERO — mutasyon koşusu (2026-11-22) · tools/numbers/x471_activity_tek_hero_guard.py

Nöbetin okuduğu Swift dosyalarının GEÇİCİ kopyası bozulur; nöbet `SK_X471_KOK=<kopya>` ile koşar ve beklenen
yasayla KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı. KONTROL'ler yeşil kalır. M0 düzeltmenin GERİ ALINMIŞ hâlidir
(`ActivityView` taban e738a53b7'deki iki-hero düzeni, `git show` ile). Depoya YAZILMAZ. Bu dosya nöbet değildir.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x471_activity_tek_hero_guard.py"
ACT = "CryptoHighway/View/Main/Activity/ActivityView.swift"
HERO = "CryptoHighway/NewComponents/Activity/CharacterHeroCard.swift"
AMB = "CryptoHighway/Utils/AmbientBreath.swift"
SIG = "CryptoHighway/View/Main/Signal/Signal.swift"
DOSYALAR = [ACT, HERO, AMB, SIG]
TABAN = "e738a53b7"

KAPI = "                    if kademe >= (sadeClassic ? 1 : 2) {"
HERO_BLOK = ("                        CharacterHeroCard()                                    // Loadout\n"
             "                            #if DEBUG || SK_K4_ABLATION\n")

MUTANTLAR = [
    ("M1 bütün düzene ikinci hero", ACT, "                    IdentityHailStrip()\n",
     "                    IdentityHailStrip()\n                    CharacterHeroCard()\n", "H1"),
    ("M2 hero sade dalına geri", ACT, KAPI, "                    if sadeClassic && kademe >= 1 {", "H2"),
    ("M3 hero bütün düzen dalının içinde", ACT,
     "                    IdentityHailStrip()\n                    }   // X362 kademe 2\n                    }\n",
     "                    IdentityHailStrip()\n                    }   // X362 kademe 2\n", "H2"),
    ("M4 sade düzende Daily Streak hero'nun üstünde", ACT, KAPI + "   //",
     "                    DailyReturnActivityCard()\n" + KAPI + "   //", "H3"),
    ("M5 TRUE MIND hero'nun üstünde", ACT, "                    IdentityHailStrip()\n",
     "                    IdentityHailStrip()\n                    TrueMindCard()\n", "H3"),
    ("M6 ikinci heroRing sürücüsü", HERO, '                    AmbientNabiz(screenKey: "activity.heroRing",',
     '                    AmbientNabiz(screenKey: "activity.heroRing", renk: .clear)\n'
     '                    AmbientNabiz(screenKey: "activity.heroRing",', "H4"),
    ("M7 assert gevşetildi", AMB, "(activeKeys[key] ?? 0) <= 1,", "(activeKeys[key] ?? 0) <= 2,", "H5"),
    ("M8 register denetimsiz", AMB, "            auditPersistentDuplicate(key)\n", "            _ = key\n", "H5"),
    ("M9 başka dosyada hero", SIG, "struct Signal: View {", "struct Signal: View {\n    var x: some View { CharacterHeroCard() }", "H1"),
    ("M10 ActivityView okunamaz", ACT, None, None, "V1"),
]

KONTROLLER = [
    ("K1 hero yorumda anılır", ACT, "                    IdentityHailStrip()\n",
     "                    IdentityHailStrip()\n                    // CharacterHeroCard() burada değil\n"),
    ("K2 hero satırında ek boşluk", ACT, HERO_BLOK, HERO_BLOK.replace("CharacterHeroCard()", "CharacterHeroCard()  ")),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X471_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=120)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    for d in DOSYALAR:
        q = hedef / d
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / d, q)


def bozul(kok: Path, dosya: str, eski: str | None, yeni: str | None) -> bool:
    p = kok / dosya
    if eski is None:
        p.unlink()
        return True
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    sonuc = []
    with tempfile.TemporaryDirectory(prefix="x471-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc, _ = kos(temiz)
        sonuc.append(("K0 temiz kopya yeşil", rc == 0, f"rc={rc}"))

        # M0 — düzeltme geri alınır: tabandaki ActivityView.
        m0 = Path(t) / "m0"
        kopya(m0)
        try:
            eski = subprocess.run(["git", "-C", str(KOK), "show", f"{TABAN}:{ACT}"], capture_output=True, text=True,
                                  timeout=30, check=True).stdout
            (m0 / ACT).write_text(eski, encoding="utf-8")
            rc, out = kos(m0)
            sonuc.append(("M0 düzeltme geri alındı (taban ActivityView)", rc == 1 and "🔴 H1" in out, f"rc={rc}"))
        except (subprocess.SubprocessError, OSError) as e:
            sonuc.append(("M0 düzeltme geri alındı (taban ActivityView)", False, f"taban okunamadı: {e}"))

        for i, (ad, dosya, eski_, yeni, beklenen) in enumerate(MUTANTLAR):
            d = Path(t) / f"m{i + 1}"
            kopya(d)
            if not bozul(d, dosya, eski_, yeni):
                sonuc.append((ad, False, "çapa bulunamadı"))
                continue
            rc, out = kos(d)
            isaret = "⚪ V1" if beklenen == "V1" else f"🔴 {beklenen}"
            hedef_rc = 2 if beklenen == "V1" else 1
            sonuc.append((ad, rc == hedef_rc and isaret in out, f"rc={rc}"))

        for ad, dosya, eski_, yeni in KONTROLLER:
            d = Path(t) / ("k" + ad[1])
            kopya(d)
            if not bozul(d, dosya, eski_, yeni):
                sonuc.append((ad, False, "çapa bulunamadı"))
                continue
            rc, _ = kos(d)
            sonuc.append((ad, rc == 0, f"rc={rc}"))

    ok = sum(1 for _, b, _ in sonuc if b)
    for ad, b, n in sonuc:
        print(f"  {'✓' if b else '✕'} {ad} ({n})", flush=True)
    print(f"X471 mutasyon: {ok}/{len(sonuc)}")
    return 0 if ok == len(sonuc) else 1


# Nöbet keşif desenini taşımaz (kuyruk iki satır; emsal odul_seridi_mutasyon.py).
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
