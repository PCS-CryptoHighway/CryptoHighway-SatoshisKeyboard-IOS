#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `sunucu_koku_guard.py` (iOS-KOPRU-18 · 2026-10-01)

Nöbet "sabit sunucu yolu kalmadı" diyor; bu sınav o cümlenin kör olmadığını
gösterir: `tools/` ağacının GEÇİCİ bir kopyası bozulur ve nöbet o kopyaya
`SUNUCU_KOKU_TARAMA` ile çevrilir. Canlı ağaca DOKUNULMAZ; sunucu deposuna
hiçbir şey yazılmaz.

  M0  kontrol: bozulmamış kopya                                   → YEŞİL
  M1  bir nöbete "ev" sabit yolu geri konur (emir_penceresi)      → KIRMIZI
  M2  "kardeş" sabit yolu geri konur (toren_sabitligi)            → KIRMIZI
  M3  expanduser dizesiyle geri konur (uzak_bayrak)               → KIRMIZI
  M4  köprü adı `<kök>/…Server` geri konur (sk_strike_sozlesme)   → KIRMIZI
  M5  ad yalnız `#` YORUMUNDA geçer                               → YEŞİL
  M6  ad yalnız DOCSTRING'de geçer                                → YEŞİL
  M7  bir `.sh` betiği sabit yolu okur                            → KIRMIZI
  M8  bir nöbet yardımcıyı bırakır, adsız elle yol yazar (Y3)     → KIRMIZI
  M9  tarama ağacı boş (Y0 vakum)                                 → ÖLÇÜLEMEDİ
  M10 `SK_SUNUCU_WORKTREE` olmayan bir klasör (Y2)                → ÖLÇÜLEMEDİ
  M11 iki değişken iki ayrı kök gösterir (Y2)                     → ÖLÇÜLEMEDİ
  M12 ayrıştırılamayan dosya                                      → KIRMIZI

⚠ Bu dosya da nöbetin taradığı ağaçtadır: sunucu deposunun eski adları
  burada PARÇALI yazılır, yoksa sınav kendi nöbetini yakar.

Koşum:  python3 tools/numbers/sunucu_koku_mutasyon.py
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sunucu_koku_guard.py"
C1 = "Crypto" + "H1"
CHS = "CryptoHighway" + "Server"


def kopya_kur(hedef: Path) -> Path:
    shutil.copytree(KOK / "tools", hedef / "tools",
                    ignore=shutil.ignore_patterns("__pycache__", ".*"))
    return hedef / "tools"


def degistir(tools: Path, rel: str, eski: str, yeni: str) -> None:
    p = tools / rel
    t = p.read_text(encoding="utf-8")
    if t.count(eski) != 1:
        raise SystemExit(f"🔴 MUTASYON ÇIPASI KAYIP: {rel} içinde `{eski}` {t.count(eski)} kez — sınav ölçmüyor")
    p.write_text(t.replace(eski, yeni), encoding="utf-8")


def kos(tools: Path, **ek) -> tuple[int, str]:
    env = {k: v for k, v in os.environ.items() if k not in ("SK_SUNUCU_WORKTREE", "CHW_SERVER")}
    env.update(SUNUCU_KOKU_TARAMA=str(tools), PYTHONDONTWRITEBYTECODE="1", **ek)
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=120)
    return r.returncode, (r.stdout + r.stderr).strip()


def m1(t):
    degistir(t, "numbers/emir_penceresi_guard.py", 'SUNUCU = ortak_kok("ev")',
             f'SUNUCU = Path.home() / "Documents/{C1}/{CHS}"')
    return "numbers/emir_penceresi_guard.py"


def m2(t):
    degistir(t, "numbers/toren_sabitligi_guard.py", 'ortak_kok("kardes") / "src/',
             f'IOS_KOK.parent / "{C1}/{CHS}/src/')
    return "numbers/toren_sabitligi_guard.py"


def m3(t):
    degistir(t, "numbers/uzak_bayrak_guard.py", 'SUNUCU = [str(p) for p in ortak_adaylar("ev")]',
             f'SUNUCU = [os.path.expanduser("~/Documents/{C1}/{CHS}")]')
    return "numbers/uzak_bayrak_guard.py"


def m4(t):
    degistir(t, "numbers/sk_strike_sozlesme_guard.py", 'SRV = ortak_kok("kok") / "src/features"',
             f'SRV = KOK.parent / "{CHS}" / "src/features"')
    return "numbers/sk_strike_sozlesme_guard.py"


def m5(t):
    p = t / "numbers/emir_penceresi_guard.py"
    p.write_text(p.read_text(encoding="utf-8") + f"\n# eski yol: ~/Documents/{C1}/{CHS}\n", encoding="utf-8")


def m6(t):
    p = t / "numbers/emir_penceresi_guard.py"
    p.write_text(p.read_text(encoding="utf-8") + f'\n\ndef _tarihce():\n    """eski yol: ~/Documents/{C1}/{CHS}"""\n',
                 encoding="utf-8")


def m7(t):
    (t / "hooks/eski_yol.sh").write_text(f'#!/bin/bash\n# not\nls ~/Documents/{C1}/{CHS}/src\n', encoding="utf-8")
    return "hooks/eski_yol.sh"


def m8(t):
    degistir(t, "numbers/emir_penceresi_guard.py",
             "from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)\n", "")
    degistir(t, "numbers/emir_penceresi_guard.py", 'SUNUCU = ortak_kok("ev")',
             'SUNUCU = Path.home() / "Documents" / "elle" / "sunucu"')
    return "Y3"


def m12(t):
    (t / "numbers/bozuk_dosya.py").write_text("def (:\n", encoding="utf-8")
    return "numbers/bozuk_dosya.py"


VAKALAR = [
    # ad, bozucu, beklenen, ek ortam
    ("M0  kontrol (bozulmamış kopya)", None, "YEŞİL", {}),
    ("M1  ev sabit yolu geri", m1, "KIRMIZI", {}),
    ("M2  kardeş sabit yolu geri", m2, "KIRMIZI", {}),
    ("M3  expanduser dizesi geri", m3, "KIRMIZI", {}),
    ("M4  köprü adı geri", m4, "KIRMIZI", {}),
    ("M5  ad yalnız yorumda", m5, "YEŞİL", {}),
    ("M6  ad yalnız docstring'de", m6, "YEŞİL", {}),
    ("M7  .sh sabit yolu okur", m7, "KIRMIZI", {}),
    ("M8  yardımcı bırakıldı (Y3)", m8, "KIRMIZI", {}),
    ("M9  boş tarama ağacı (Y0)", "bos", "ÖLÇÜLEMEDİ", {}),
    ("M10 olmayan kardeş klasör (Y2)", None, "ÖLÇÜLEMEDİ", {"SK_SUNUCU_WORKTREE": "Server-yok-kopru18-mutasyon"}),
    ("M11 iki değişken iki kök (Y2)", None, "ÖLÇÜLEMEDİ", {"SK_SUNUCU_WORKTREE": "Server", "CHW_SERVER": "@TMP"}),
    ("M12 ayrıştırılamayan dosya", m12, "KIRMIZI", {}),
]
BEKLENEN_RC = {"YEŞİL": 0, "KIRMIZI": 1, "ÖLÇÜLEMEDİ": 2}


def main() -> int:
    if not NOBET.is_file():
        print(f"🔴 ÖLÇÜLEMEDİ: nöbet yok ({NOBET})")
        return 2
    hata = 0
    for ad, bozucu, beklenen, ek in VAKALAR:
        with tempfile.TemporaryDirectory(prefix="sunucu-koku-mut-") as tmp:
            tools = Path(tmp) / "tools"
            if bozucu == "bos":
                (tools / "ortak").mkdir(parents=True)
                shutil.copy2(KOK / "tools/ortak/sunucu_kok.py", tools / "ortak/sunucu_kok.py")
                iz = None
            else:
                kopya_kur(Path(tmp))
                iz = bozucu(tools) if bozucu else None
            ek = {k: (tmp if v == "@TMP" else v) for k, v in ek.items()}
            rc, cikti = kos(tools, **ek)
        tamam = rc == BEKLENEN_RC[beklenen] and (not iz or iz in cikti)
        ilk = next((l for l in cikti.splitlines() if l.startswith(("✅", "🔴", "  ✕"))), cikti[:80])
        print(f"  {'✅' if tamam else '🔴'} {ad:34} beklenen {beklenen:10} rc={rc}  {ilk[:90]}")
        if not tamam:
            hata += 1
    if hata:
        print(f"🔴 SUNUCU KÖKÜ MUTASYONU: {hata}/{len(VAKALAR)} vaka beklendiği gibi DEĞİL — nöbet kör")
        return 1
    print(f"✅ SUNUCU KÖKÜ MUTASYONU: {len(VAKALAR)}/{len(VAKALAR)} vaka beklendiği gibi")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
