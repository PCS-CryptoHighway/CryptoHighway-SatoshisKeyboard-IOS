#!/usr/bin/env python3
"""
KALDIRAÇ UYARISI NÖBETİ — iOS Blok 253 (236 bulgusu; KARAR 52 · 81 · 92)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Blok 236 strings_doctor C10'u genişletince LeverageWarningSheet:51 «This is
 a game on live market data with virtual money» ham EN literal çıktı. Aynı
 rolün öbür satırı daha sinsiydi: `warningRow(text: String)` metni
 `Text(String)` ile basar — `Text(String)` ÇEVİRMEZ. :47 «You are acting
 outside the analysis on the Streak page» TR tablosunda anahtar olarak
 duruyordu (C10 kural 1 onu "çevrili" saydı) ama TR cihazda yine İngilizce
 basıyordu. Tablo satırı var diye ekran Türkçe değildir; çağrı yolu da
 tablodan geçmeli.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  L1 ÇAĞRI — LeverageWarningSheet'te her `warningRow(text:` argümanı
     `AppLocale.t(` ile başlar; ham literal 0 (satır sarılı olsa da).
  L2 ANAHTAR — `market.leverage.liveVirtual` EN «This is a game on live
     market data with virtual money» (eski literal bayt bayt) ve TR
     BEKLENEN değerle iki tabloda.
  L3 DEFTER — TR onay 13 (A) satırı ONAYLADI (DENETIM-TR-ONAY-13-2026-10-15):
     `kaldirac253_onaysiz_tr.txt` artık boş kalır; onaylı satır deftere
     DÖNERSE ya da deftere başka satır girerse 🔴 (onaylı değer L2'de sabit).
  V1 VAKUM — warningRow çağrısı ≥ 3.
"""
from __future__ import annotations
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
SAYFA = UYG / "Components" / "Market" / "LeverageWarningSheet.swift"
LOC = UYG / "Localization"
DEFTER = KOK / "tools" / "i18n" / "kaldirac253_onaysiz_tr.txt"

ANAHTAR = "market.leverage.liveVirtual"
EN = "This is a game on live market data with virtual money"
TR = "Bu oyun canlı piyasa verisi ve sanal parayla oynanır"

SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;\s*$')
CAGRI = re.compile(r"warningRow\(\s*text:\s*(\S)", re.S)


def tablo(p: pathlib.Path) -> dict[str, str]:
    d: dict[str, str] = {}
    for s in p.read_text(encoding="utf-8").splitlines():
        m = SATIR.match(s)
        if m:
            d[m.group(1)] = m.group(2)
    return d


def main() -> int:
    bulgu: list[str] = []
    kaynak = SAYFA.read_text(encoding="utf-8")
    govde = kaynak.split("private func warningRow", 1)[0]
    cagrilar = list(CAGRI.finditer(govde))
    for m in cagrilar:
        satir = govde[: m.start()].count("\n") + 1
        if not govde.startswith("AppLocale.t(", m.start(1)):
            ham = govde[m.start(1): govde.find("\n", m.start(1))].strip()
            bulgu.append(f"L1 :{satir} warningRow ham metin {ham[:70]} — Text(String) çevirmez")

    en = tablo(LOC / "en.lproj" / "Localizable.strings")
    tr = tablo(LOC / "tr.lproj" / "Localizable.strings")
    if en.get(ANAHTAR) != EN:
        bulgu.append(f"L2 EN {ANAHTAR} «{en.get(ANAHTAR)}» ≠ «{EN}»")
    if tr.get(ANAHTAR) != TR:
        bulgu.append(f"L2 TR {ANAHTAR} «{tr.get(ANAHTAR)}» ≠ «{TR}»")
    if f'AppLocale.t("{ANAHTAR}")' not in govde:
        bulgu.append(f"L2 {ANAHTAR} sayfada okunmuyor")

    defter: set[str] = set()
    if DEFTER.exists():
        for s in DEFTER.read_text(encoding="utf-8").splitlines():
            s = s.split("#", 1)[0].strip()
            if s:
                defter.add(s)
    if ANAHTAR in defter:
        bulgu.append(f"L3 {ANAHTAR} onaylı (TR onay 13 A) ama onaysız defterde ({DEFTER.name})")
    for a in sorted(defter - {ANAHTAR}):
        bulgu.append(f"L3 defterde beklenmeyen satır {a}")

    if len(cagrilar) < 3:
        bulgu.append(f"V1 VAKUM warningRow çağrısı {len(cagrilar)} < 3")

    if bulgu:
        print(f"🔴 kaldirac_uyari_guard: {len(bulgu)} bulgu [warningRow {len(cagrilar)}]")
        for b in bulgu:
            print("   ·", b)
        return 1
    print(f"✅ kaldirac_uyari_guard: kaldıraç uyarısı satırları tablodan okunuyor "
          f"[warningRow {len(cagrilar)} · {ANAHTAR} EN+TR · TR onaylı (onay 13 A), defter boş]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
