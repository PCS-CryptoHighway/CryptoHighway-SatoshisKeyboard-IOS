#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — tr_zaman_birimi_guard.py (iOS KUYRUK-549, 2026-11-02)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). `yasa=None` olanlar yeşil kalmalı (izinli gold eki,
EN değeri).

⚠ Nöbet DEĞİLDİR (kaynağı yazar). Koşarken aynı ağaçta düzenleme yapma.
"""
import hashlib
import os
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("tr_zaman_birimi_guard.py")
L_TR = KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
L_EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
ARENA_TR = KOK / "CryptoHighway/Localization/tr.lproj/SKArena.strings"
TUS = KOK / "CryptoHighway/Components/CryptoMarket/TimeButtons.swift"

MUTASYONLAR = [
    # 2026-11-02 · Server e59fa696 yazdı, SERVER_BEKLIYOR boşaldı: eski tek harf geri gelirse kırmızı.
    ("M1 çip eski «1S»e döner", "Z1", L_TR,
     '"sk.m3.piyasa.grafik.1sa" = "1SA";', '"sk.m3.piyasa.grafik.1sa" = "1S";'),
    ("M1b çip «1H»", "Z1", L_TR,
     '"sk.m3.piyasa.grafik.1sa" = "1SA";', '"sk.m3.piyasa.grafik.1sa" = "1H";'),
    ("M2 7gün → 7g", "Z1", L_TR, '"7d" = "7gün";', '"7d" = "7g";'),
    ("M3 kata satırı %d SN → %ds", "Z1", L_TR,
     '"fight.dojo.kataLine" = "%d VURUŞ · %d SN";', '"fight.dojo.kataLine" = "%d VURUŞ · %ds";'),
    ("M4 iki plan eski «%1$@g»ye döner", "Z1", L_TR,
     '"sk.train.ikiplan.gun" = "%1$@ gün %2$@";', '"sk.train.ikiplan.gun" = "%1$@g %2$@";'),
    ("M5 arena 60 sn → 60 s", "Z1", ARENA_TR, '"arena.result.void" = "60 sn canlı', '"arena.result.void" = "60 s canlı'),
    ("M6 gold izni bayatlar (+%dg → +%d gold)", "Z1", L_TR,
     '"quest.claimGold" = "+%dg TOPLA";', '"quest.claimGold" = "+%d gold TOPLA";'),
    ("M7 tuş TR saat birimi SA → S", "Z2", TUS, 'case "h": return "\\(n)SA"', 'case "h": return "\\(n)S"'),
    ("M8 tuş TR 7D → ham 1W", "Z2", TUS, 'if interval == "7D" { return "7GÜN" }', 'if interval == "7D" { return "1W" }'),
    ("M9 tuş EN değişir (1h → 1H)", "Z2", TUS,
     '            default: return interval\n            }\n        }\n        if interval',
     '            default: return interval.uppercased()\n            }\n        }\n        if interval'),
    ("M10 tuş dilsiz (hep EN)", "Z3", TUS,
     "GrafikAraligiEtiketi.displayLabel(for: interval, tr: AppLocale.paraDili == .tr)",
     "GrafikAraligiEtiketi.displayLabel(for: interval, tr: false)"),
    ("M11 5DK çipi 5D", "Z1", L_TR, '"sk.m3.piyasa.grafik.5dk" = "5DK";', '"sk.m3.piyasa.grafik.5dk" = "5D";'),
    ("K1 EN değeri serbest (7d EN)", None, L_EN, '"7d" = "7d";', '"7d" = "7 d";'),
]


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=os.environ.copy())
    return r.returncode, r.stdout


def main():
    rc, cikti = kos()
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız\n" + cikti)
        return 1
    kotu = 0
    for ad, yasa, yol, eski, yeni in MUTASYONLAR:
        once = sha(yol)
        ham = yol.read_text(encoding="utf-8")
        if ham.count(eski) != 1:
            print(f"⚪ {ad}: çapa bulunamadı ({ham.count(eski)})")
            kotu += 1
            continue
        try:
            yol.write_text(ham.replace(eski, yeni), encoding="utf-8")
            rc, cikti = kos()
        finally:
            yol.write_text(ham, encoding="utf-8")
        assert sha(yol) == once, f"geri konmadı: {yol}"
        tamam = rc == 0 if yasa is None else (rc == 1 and f"· {yasa} " in cikti)
        print(f"{'✅' if tamam else '🟢 KAÇTI'} · {ad} ({yasa or 'yeşil kalmalı'})")
        if not tamam:
            print("   " + cikti.strip()[:500])
        kotu += 0 if tamam else 1
    if kos()[0] != 0:
        print("🔴 son ağaç yeşil değil")
        kotu += 1
    print(f"{len(MUTASYONLAR) - kotu}/{len(MUTASYONLAR)} mutasyon tuttu")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
