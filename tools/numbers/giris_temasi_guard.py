#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""giris_temasi_guard — X130: giriş zinciri oyuncunun temasını giyer, Classic kabuğu Pro kalır.

Giriş zinciri (karşılama · Sign in · hesap açma · şifre) hiçbir kabuğun içinde değildir, SK kabuğundan önce açılır.
`etkinTema` Classic kapsamında hep Pro döndüğü ve açılış kapsamı çoğu cihazda Classic olduğu için giriş her temada
Pro çiziliyordu (X95 T3 ölçümü). Çözüm tek bayrak: `TemaYonetici.girisAkisi`.

  G1  `etkinTema` giriş akışında `tema`yı döndürür (seçim → varsayılan Default); akış kapalıyken eski kural.
  G2  `AppCoordinator.startAuthFlow` bayrağı açar; `startMainFlow` ilk satırında kapatır (uyanış erken dönüşünden önce).
  G3  Bayrağı yalnız `AppCoordinator` yazar; `girisAkisi` `private(set)`.
  G4  `classicTema` `.pro` (Classic kabuğu girişten sonra yine bugünkü CH).
  G0  VAKUM: dosya ya da fonksiyon bulunamazsa KIRMIZI.
Mutasyon: `tools/numbers/giris_temasi_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
C = KOK / "CryptoHighway"
YON = C / "Extensions&Enums/TemaYonetici.swift"
KOOR = C / "Coordinators/AppCoordinator.swift"


def kod(p: Path) -> str:
    return "\n".join(re.sub(r"\s*//.*$", "", s) for s in p.read_text(encoding="utf-8").split("\n"))


def govde(metin: str, imza: str) -> str | None:
    i = metin.find(imza)
    if i < 0:
        return None
    j = metin.find("{", i)
    d, k = 0, j
    while k < len(metin):
        d += {"{": 1, "}": -1}.get(metin[k], 0)
        if d == 0:
            return metin[j + 1:k]
        k += 1
    return None


def main() -> int:
    if not YON.is_file() or not KOOR.is_file():
        print("🔴 G0 VAKUM — TemaYonetici ya da AppCoordinator yok.")
        return 1
    yon, koor = kod(YON), kod(KOOR)
    hata = []
    m = re.search(r"var etkinTema: SKTema \{([^}]*)\}", yon)
    if not m:
        print("🔴 G0 VAKUM — `etkinTema` okunamadı.")
        return 1
    if not re.fullmatch(r"\s*!girisAkisi && kapsam == \.classic \? Self\.classicTema : tema\s*", m.group(1)):
        hata.append(f"G1 `etkinTema` giriş akışını okumuyor: `{m.group(1).strip()}`")
    if not re.search(r"@Published private\(set\) var girisAkisi\b", yon):
        hata.append("G3 `girisAkisi` `@Published private(set)` değil")
    if not re.search(r"static let classicTema: SKTema = \.pro\b", yon):
        hata.append("G4 `classicTema` `.pro` değil — Classic kabuğu bugünkü CH'yi giymeli")
    auth, ana = govde(koor, "private func startAuthFlow("), govde(koor, "private func startMainFlow(")
    if auth is None or ana is None:
        print("🔴 G0 VAKUM — startAuthFlow / startMainFlow bulunamadı.")
        return 1
    if "TemaYonetici.ortak.girisAkisiSec(true)" not in auth:
        hata.append("G2 startAuthFlow giriş akışı bayrağını açmıyor — giriş Classic kapsamında Pro çizilir")
    ilk = next((s.strip() for s in ana.split("\n") if s.strip()), "")
    if ilk != "TemaYonetici.ortak.girisAkisiSec(false)":
        hata.append(f"G2 startMainFlow ilk satırı bayrağı kapatmıyor (`{ilk[:60]}`) — kabuk giriş temasında kalır")
    taranan = 0
    for p in C.rglob("*.swift"):
        taranan += 1
        if p in (YON, KOOR):
            continue
        if "girisAkisiSec(" in kod(p):
            hata.append(f"G3 {p.relative_to(KOK)} giriş akışı bayrağını yazıyor — yalnız AppCoordinator")
    if hata:
        for h in hata:
            print(f"  🔴 {h}")
        print(f"🔴 GİRİŞ TEMASI KIRILDI — {len(hata)} ihlal.")
        return 1
    print(f"✅ GİRİŞ TEMASI TUTUYOR — giriş zinciri oyuncunun temasını giyer · Classic kabuğu Pro · bayrak 2 noktada "
          f"(aç/kapa), tek yazar · {taranan} Swift dosyası tarandı")
    return 0


sys.exit(main())
