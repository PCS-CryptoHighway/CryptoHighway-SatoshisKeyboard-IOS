#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
LİKİDASYON KAYNAK NÖBETİ — aynı pozisyonun likidasyonu tek kaynak, tek biçim (TF 2009 K2, 2026-10-03)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
TF 2009 ön kontrolü: Terminal formu likidasyonu `$254.26` (sunucu teklifi,
`SKSanalDolar.piyasa` iki hane), açık pozisyon kartı `$169.512` (yerel
`SKPerpsKotasyon.isaretle` + `SKSanalDolar.fiyat`) yazdı — TR ve EN. Oyuncu
aynı pozisyon için iki likidasyon fiyatı gördü (rol kuralı).

═══ YASALAR ══════════════════════════════════════════════════════════════════
  L1 · TEK BİÇİM  — `SKSanalDolar.piyasa` yok (tanım da çağrı da); piyasa
                    fiyatının tek biçimleyicisi `SKSanalDolar.fiyat`
                    (hane `fiyatBasamagi`, KARAR 52 (i)).
  L2 · TEK KAYNAK — yerel `likidasyonFiyati` (SKPerpsKotasyon) çekirdek
                    dışında GÖRÜNTÜYE girmez; kart, uyarı ve LSA sunucunun
                    `liqPrice`ını okur.
  L3 · FORM=KART  — form likidasyonu `f(k?.liqPrice)` ve kart likidasyonu
                    `p(pozisyon.liqPrice)`; ikisinin kapanışı da
                    `v.map(SKSanalDolar.fiyat)` ya da dilli
                    `v.map { SKSanalDolar.fiyat($0, dil: AppLocale.paraDili) }`
                    (K6 · I-K6-1; çağrı yeri I-K6-2'de dile geçer).
VAKUM: dosyalar yoksa YEŞİL DEMEZ (2).
Mutasyon: `python3 tools/numbers/sk_likidasyon_kaynak_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
CEKIRDEK = UYG / "SK/Cekirdek"
FORM = UYG / "SK/Terminal/SKEmirPaneli.swift"
KART = UYG / "SK/Terminal/SKPozisyonPaneli.swift"
# K6 · I-K6-1: kapanış dilsiz `v.map(SKSanalDolar.fiyat)` ya da dilli
# `v.map { SKSanalDolar.fiyat($0, dil: AppLocale.paraDili) }` (çağrı yeri I-K6-2).
KAPANIS = re.compile(r"let\s+(\w)\s*=\s*\{\s*\(v:\s*Double\?\)\s*->\s*String\s+in\s+v\.map"
                     r"(?:\(SKSanalDolar\.fiyat\)|\s*\{\s*SKSanalDolar\.fiyat\(\$0,\s*dil:\s*AppLocale\.paraDili\)\s*\})"
                     r"\s*\?\?\s*\"—\"\s*\}")


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def main() -> int:
    for p in (FORM, KART, CEKIRDEK / "SKSanalDolar.swift", CEKIRDEK / "SKPerpsKotasyon.swift"):
        if not p.is_file():
            print(f"🔴 VAKUM: {p.relative_to(KOK)} yok")
            return 2
    kirmizi: list[str] = []
    taranan = 0
    for p in sorted(UYG.rglob("*.swift")):
        t = yorumsuz(p.read_text(encoding="utf-8"))
        taranan += 1
        if re.search(r"SKSanalDolar\.piyasa\b|static\s+func\s+piyasa\s*\(\s*_\s+fiyat", t):
            kirmizi.append(f"L1 TEK BİÇİM: {p.relative_to(UYG)} `SKSanalDolar.piyasa` (iki sabit hane) — `SKSanalDolar.fiyat` gerekir")
        if CEKIRDEK not in p.parents and re.search(r"\.likidasyonFiyati\b", t):
            kirmizi.append(f"L2 TEK KAYNAK: {p.relative_to(UYG)} yerel `likidasyonFiyati` gösteriyor — sunucunun `liqPrice`ı gerekir")

    form = yorumsuz(FORM.read_text(encoding="utf-8"))
    kart = yorumsuz(KART.read_text(encoding="utf-8"))
    fk = {m.group(1) for m in KAPANIS.finditer(form)}
    kk = {m.group(1) for m in KAPANIS.finditer(kart)}
    fm = re.search(r'"sk\.terminal\.k\.liq"[^\n]*deger:\s*(\w)\(k\?\.liqPrice\)', form)
    km = re.search(r'"sk\.terminal\.poz\.liq"[^)]*\)\s*,\s*(?:\n\s*)*deger:\s*(\w)\(pozisyon\.liqPrice\)', kart)
    if not fm or fm.group(1) not in fk:
        kirmizi.append("L3 FORM=KART: form likidasyonu `f(k?.liqPrice)` + `SKSanalDolar.fiyat` kapanışıyla (dilsiz ya da dilli) basılmıyor")
    if not km or km.group(1) not in kk:
        kirmizi.append("L3 FORM=KART: kart likidasyonu `p(pozisyon.liqPrice)` + `SKSanalDolar.fiyat` kapanışıyla (dilsiz ya da dilli) basılmıyor")

    if taranan < 100:
        print(f"🔴 VAKUM: {taranan} Swift dosyası — ağaç okunamadı")
        return 2
    if kirmizi:
        for k in kirmizi:
            print(f"🔴 {k}")
        return 1
    print(f"✅ LİKİDASYON KAYNAĞI: form ve kart sunucunun liqPrice'ı · tek biçimleyici SKSanalDolar.fiyat · "
          f"yerel likidasyon görüntüde yok ({taranan} dosya)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
