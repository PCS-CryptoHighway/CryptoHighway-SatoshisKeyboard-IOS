#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
SK STREAK GÜNLERİ — 28 gün · ilk hafta · tam adım listesi yalnız sunucudan (sk-streak-2, 2026-10-08)

═══ NEDEN DOĞDU ═════════════════════════════════════════════════════════════
Server `sk-streak-gunler` (birlesim-6 791c3827) üç alanı add-only ekledi:
`GET /sk/streak` `days[28] {day, kept: true|false|null}` + `daysSince`,
`GET /sk/path` `week[4] {day, id, title, done: true|false|null}` + `all[]`
(tam adım listesi, `all.length == progress.total`). `null` "ölçülemedi"dir —
"kaçırıldı" ya da "yapılmadı" DEĞİL (Server plan K2, No Emails Found!
[00:00:57–00:01:18]). Eski sunucu bu alanları göndermez → istemci kırılmaz,
blok çizilmez (Kural 3: sahte gün yok). Plan `PLAN-STREAK-2-2026-10-08.md`.

═══ YASALAR ═════════════════════════════════════════════════════════════════
  G1 · DTO      — `SKGunKaydiDTO.kept: Bool?` · `SKHaftaSatiriDTO.done: Bool?` ·
                  `SKSeriDurumuDTO.days: [SKGunKaydiDTO]?` + `daysSince: String?` ·
                  `SKYolDurumuDTO.all: [SKYolAdimiDTO]?` + `week: [SKHaftaSatiriDTO]?`
                  (opsiyonel: eski sunucu decode'u kırmaz).
  G2 · ÜÇ HÂL   — görünüm `kept`/`done`u sabite çevirmez (`?? false|true`,
                  `== true`, `!= false` yok); `gunKutusu` ve `haftaSatiri`
                  `case nil` dalı taşır.
  G3 · TEK YER  — bilinmeyen gün `ZeroLaw.unknownTight` ("—") `gunKutusu`nda;
                  ilk haftanın "sayılmıyor" cümlesi tek çağrı.
  G4 · LİSTE    — `ilkAdimlar` `all ?? … steps` okur (eski sunucuda pencere);
                  görünümde sabit `15` yok; sayaç `progress.done`/`progress.total`.
  G5 · 28 KAPI  — ızgara yalnız `days.count == SKGunKaydiDTO.sayi` iken çizilir;
                  `SKGunKaydiDTO.sayi = 28` (Server `SON_GUN_SAYISI`).
  G6 · METİN    — yeni anahtarlar EN ve TR tabloda.
  VAKUM: dosyalar yoksa çıkış 2.

Kullanım:  python3 tools/numbers/sk_streak_gunler_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
Mutasyon:  python3 tools/numbers/sk_streak_gunler_mutasyon.py
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
GORUNUM = UYG / "SK/Ekranlar/SKStreakKoku.swift"
SERVIS = UYG / "SK/Servis/SKIlerlemeServisi.swift"
EN = UYG / "Localization/en.lproj/SKIlerleme.strings"
TR = UYG / "Localization/tr.lproj/SKIlerleme.strings"

ANAHTARLAR = ["ilerleme.takvim.baslik", "ilerleme.takvim.ozet", "ilerleme.takvim.kapsam",
              "ilerleme.hafta.baslik", "ilerleme.hafta.gun", "ilerleme.hafta.sayilmiyor",
              "ilerleme.adimlar.bitti", "ilerleme.adimlar.yok"]


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def govde(t: str, imza: str) -> str:
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        d += t[k] == "{"
        d -= t[k] == "}"
        if d == 0:
            return t[j + 1:k]
    return ""


def anahtarlar(p: Path) -> set[str]:
    return set(re.findall(r'^"([^"]+)"\s*=', p.read_text(encoding="utf-8"), re.M))


def main() -> int:
    for p in (GORUNUM, SERVIS, EN, TR):
        if not p.is_file():
            print(f"⚪ VAKUM: dosya yok — {p.relative_to(KOK)}")
            return 2
    gor = yorumsuz(GORUNUM.read_text(encoding="utf-8"))
    srv = yorumsuz(SERVIS.read_text(encoding="utf-8"))
    ihlal: list[str] = []

    # G1
    beklenen = [
        ("struct SKGunKaydiDTO", r"let kept:\s*Bool\?"),
        ("struct SKHaftaSatiriDTO", r"let done:\s*Bool\?"),
        ("struct SKSeriDurumuDTO", r"let days:\s*\[SKGunKaydiDTO\]\?"),
        ("struct SKSeriDurumuDTO", r"let daysSince:\s*String\?"),
        ("struct SKYolDurumuDTO", r"let all:\s*\[SKYolAdimiDTO\]\?"),
        ("struct SKYolDurumuDTO", r"let week:\s*\[SKHaftaSatiriDTO\]\?"),
    ]
    for yapi, desen in beklenen:
        g = govde(srv, yapi)
        if not g:
            ihlal.append(f"G1 `{yapi}` yok")
        elif not re.search(desen, g):
            ihlal.append(f"G1 `{yapi}`: `{desen}` yok (alan opsiyonel ve üç hâlli olmalı)")

    # G2
    for m in re.finditer(r"\b(kept|done)\s*(\?\?\s*(true|false)|==\s*true|!=\s*false)", gor):
        ihlal.append(f"G2 `{m.group(0)}` — ölçülmeyen hâl sabite çevriliyor")
    for f in ("private func gunKutusu", "private func haftaSatiri"):
        g = govde(gor, f)
        if not g:
            ihlal.append(f"G2 `{f}` yok")
        elif "case nil" not in g:
            ihlal.append(f"G2 `{f}`: `case nil` (ölçülemedi) dalı yok")

    # G3
    if "ZeroLaw.unknownTight" not in govde(gor, "private func gunKutusu"):
        ihlal.append("G3 `gunKutusu`: bilinmeyen gün `ZeroLaw.unknownTight` ile çizilmiyor")
    n = gor.count('"ilerleme.hafta.sayilmiyor"')
    if n != 1:
        ihlal.append(f"G3 ilk hafta `sayilmiyor` cümlesi {n} yerde (tam 1)")

    # G4
    ia = govde(gor, "private var ilkAdimlar")
    if not re.search(r"\.all\s*\?\?\s*\w+\.steps", ia):
        ihlal.append("G4 `ilkAdimlar` tam listeyi (`all ?? steps`) okumuyor")
    if re.search(r"\b15\b", gor):
        ihlal.append("G4 görünümde sabit `15` — adım sayısı sunucunun `progress.total`ı")
    if "progress.done" not in ia or "progress.total" not in ia:
        ihlal.append("G4 sayaç `progress.done` / `progress.total` değil")

    # G5
    if not re.search(r"static let sayi\s*=\s*28\b", govde(srv, "struct SKGunKaydiDTO")):
        ihlal.append("G5 `SKGunKaydiDTO.sayi = 28` yok")
    if not re.search(r"\.count\s*==\s*SKGunKaydiDTO\.sayi", govde(gor, "private var sonYirmiSekizGun")):
        ihlal.append("G5 ızgara `days.count == SKGunKaydiDTO.sayi` kapısından geçmiyor")

    # G6
    en, tr = anahtarlar(EN), anahtarlar(TR)
    for k in ANAHTARLAR:
        if k not in en or k not in tr:
            ihlal.append(f"G6 `{k}` EN/TR tablosunda yok")

    if ihlal:
        print("🔴 SK STREAK GÜNLERİ — %d ihlal" % len(ihlal))
        for s in ihlal:
            print("   ✗ " + s)
        return 1
    print(f"✅ SK STREAK GÜNLERİ — DTO {len(beklenen)} alan üç hâl · nil dalı · tek '—' · all ?? steps · 28 kapısı · metin {len(ANAHTARLAR)} (G1–G6)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
