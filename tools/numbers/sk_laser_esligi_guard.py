#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — LASER EŞLİĞİ (istemci motoru ≡ sunucu replay'i) · M4 · I5-a (2026-10-01)

═══ NEDEN VAR ══════════════════════════════════════════════════════════════
LASER'da skoru istemci vermez (M4 notu §9 D2): oyuncunun vuruş defteri
`POST /sk/lfk/laser/finish`e gider, sunucu koşuyu tohumdan YENİDEN OYNAR
(`Server/src/features/sk-lfk/laser-replay.rules.ts`). Defterdeki tek bir
vuruş sunucunun çizelgesinde sönmüş bir hedefe düşerse koşu VOID olur ve
oyuncu ekranda "koşu doğrulanamadı" okur — dürüst olmayan istemci yüzünden.
İstemcinin motoru (`CryptoHighway/SK/Lfk/SKLaserMotoru.swift`) o çizelgenin
birebir portudur; bu nöbet "birebir"i ÖLÇER.

═══ YASALAR ════════════════════════════════════════════════════════════════
  E1  Swift motoru tohumlu sentetik oyuncularla (`tools/sk-cekirdek/
      laser-esligi/main.swift`, 300 koşu) defter yazar; sunucunun SAF kural
      dosyası (kaynak değişmeden, node) her defteri yeniden oynar
      (`esle.mjs`). Her koşu `ok:true` (VOID yok) ve puan · isabet · sönen ·
      yanlış · en iyi kombo · doğan · ort. tepki · kalite · not · gold ·
      drop'ların her alanı Swift önizlemesiyle AYNI olmalı.
  E2  ÇIPA: ilk vuruşlu koşunun bir vuruşu 5 s kaydırılır → sunucu
      `DEAD_TARGET` demeli. Demezse karşılaştırma kör (KIRMIZI).

═══ VAKUM ══════════════════════════════════════════════════════════════════
  V1  ≥ 300 koşu · ≥ TABAN_ALAN karşılaştırılan alan.
  V2  Kapsam: dört notun (S/A/B/C) her biri ≥ 1 koşu · eşya drop'u ≥ 1 ·
      güç ateşi ≥ 1 · sönme anının TAM üstüne basış ≥ 1 · aynı ms'ye ikinci
      basış ≥ 1 ·
      GEÇ TESLİM (damgası motorun işlediği andan önce) dokunuş ≥ 1. "Fark yok" bunlar olmadan bir şey söylemez.

⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: node, swiftc ya da sunucu kökü yoksa çıkış 2.
⚠ NE ÖLÇMEZ: ağ, ekran, gerçek parmak. Mutasyon sınavı
  `tools/numbers/sk_laser_esligi_mutasyon.py` (motorun GEÇİCİ kopyasını bozar).

Koşum:
    python3 tools/numbers/sk_laser_esligi_guard.py [--motor <yol>]
"""
from __future__ import annotations

import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
ARAC = KOK / "tools/sk-cekirdek/laser-esligi"
KAYNAKLAR = [KOK / "CryptoHighway/SK/Cekirdek/SKLfk.swift", KOK / "CryptoHighway/SK/Cekirdek/SKHash.swift"]
MOTOR = KOK / "CryptoHighway/SK/Lfk/SKLaserMotoru.swift"
KOPRU = KOK / "tools/ortak/sunucu_koprusu.sh"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

KOSU = 300
# Ölçüm tarihçesi: 10896 (I5-a ilk ölçüm, Server-laser 07838f36), 2026-10-01. Yalnız yukarı.
TABAN_ALAN = 10896


def olculemedi(m: str) -> int:
    print(f"🔴 ÖLÇÜLEMEDİ: {m}")
    return 2


def sunucu_koku() -> str | None:
    p = subprocess.run(["bash", str(KOPRU), "--yol"], capture_output=True, text=True, cwd=KOK,
                       stdin=subprocess.DEVNULL)
    yol = p.stdout.strip()
    return yol if p.returncode == 0 and yol else None


def swiftc() -> str | None:
    s = shutil.which("swiftc")
    if s:
        return s
    p = subprocess.run(["xcrun", "-f", "swiftc"], capture_output=True, text=True,
                       env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
    return p.stdout.strip() if p.returncode == 0 else None


def olc(motor: Path) -> tuple[dict | None, str]:
    kok = sunucu_koku()
    if not kok:
        return None, "sunucu kökü çözülemedi (tools/ortak/sunucu_koprusu.sh --yol)"
    kural = Path(kok) / "src/features/sk-lfk/laser-replay.rules.ts"
    if not kural.is_file():
        return None, f"sunucunun replay kuralı yok: {kural}"
    nd = shutil.which("node")
    sc = swiftc()
    if not nd or not sc:
        return None, "node ya da swiftc yok"
    girdiler = [*KAYNAKLAR, motor, ARAC / "main.swift"]
    if any(not g.is_file() for g in girdiler):
        return None, f"kaynak eksik: {[str(g) for g in girdiler if not g.is_file()]}"
    ozet = hashlib.sha256()
    for g in girdiler:
        ozet.update(g.read_bytes())
    ikili = Path(tempfile.gettempdir()) / f"sk-laser-esligi-{ozet.hexdigest()[:16]}"
    if not ikili.is_file():
        with tempfile.TemporaryDirectory() as td:
            gecici = Path(td) / "b"
            d = subprocess.run([sc, "-O", *map(str, girdiler), "-o", str(gecici)], capture_output=True, text=True,
                               env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
            if d.returncode != 0:
                return None, "swiftc derlemedi: " + (d.stderr.strip().splitlines() or [""])[-1]
            for eski in Path(tempfile.gettempdir()).glob("sk-laser-esligi-*"):
                try:
                    eski.unlink()
                except OSError:
                    pass
            shutil.copy2(gecici, ikili)
            ikili.chmod(0o755)
    r = subprocess.run([str(ikili), str(KOSU)], capture_output=True)
    if r.returncode != 0:
        return None, "motor koşmadı"
    e = subprocess.run([nd, "--no-warnings", str(ARAC / "esle.mjs"), kok], input=r.stdout, capture_output=True)
    try:
        return json.loads(e.stdout.decode()), ""
    except json.JSONDecodeError:
        return None, "esle.mjs çıktısı okunamadı: " + e.stderr.decode().strip()[-200:]


def main() -> int:
    a = sys.argv
    motor = Path(a[a.index("--motor") + 1]) if "--motor" in a else MOTOR
    sonuc, hata = olc(motor)
    if sonuc is None:
        return olculemedi(hata)
    s = sonuc["sayac"]
    kirmizi: list[str] = []
    if s["kosu"] < KOSU or s["alan"] < TABAN_ALAN:
        kirmizi.append(f"V1 VAKUM: {s['kosu']} koşu / {s['alan']} alan (taban {KOSU} / {TABAN_ALAN})")
    eksik = [k for k in ("S", "A", "B", "C", "esyaDususu", "guc", "sinirBasisi", "ayniMs", "gecTeslim") if s.get(k, 0) < 1]
    if eksik:
        kirmizi.append(f"V2 KAPSAM: hiç görülmedi → {', '.join(eksik)}")
    if sonuc["cipa"] != "yeşil":
        kirmizi.append(f"E2 ÇIPA: {sonuc['cipa']}")
    if sonuc["farkSayisi"]:
        kirmizi.append(f"E1 EŞLİK BOZUK: {sonuc['farkSayisi']} fark")
        kirmizi += [f"   ✕ {f}" for f in sonuc["farklar"][:12]]
    if kirmizi:
        print("🔴 LASER EŞLİĞİ (Swift motoru ≠ sunucu replay'i)")
        for k in kirmizi:
            print(f"   {k}")
        return 1
    print(f"✅ LASER EŞLİĞİ: {s['kosu']} koşu · {s['alan']} alan · {s['vurus']} vuruş · {s['dusus']} drop "
          f"({s['esyaDususu']} eşya) · {s['sinirBasisi']} sınır basışı · çıpa yeşil — Swift ≡ sunucu")
    return 0


if __name__ == "__main__":
    sys.exit(main())
