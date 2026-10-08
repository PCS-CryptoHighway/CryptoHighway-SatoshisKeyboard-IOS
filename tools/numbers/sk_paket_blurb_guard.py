#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
PAKET AÇIKLAMASI NÖBETİ — Packs kartının açıklaması dil kataloğundan
(2026-10-08 Blok 102, orkestra local_78b23f53)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
Server Blok 101 (`sk-tr-info-3` 75524aee) paket açıklamalarını i18n kataloğuna
koydu (`paket.json` `blurb.<id>`; EN = `PACKS` blurb'ı bayt bayt, TR onaylı
metinden) ve iOS aynası `sk.paket.blurb.scroll` / `.cosmetic` olarak getirdi.
`SKPaketKarti` ise açıklamayı sunucu DTO'sunun yalnız-EN `blurb` alanından
basıyordu: TR oyuncu İngilizce satır görüyordu.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  B1 · OKUMA    — `SK/Paket` görünümleri açıklamayı `SKPaketDTO.aciklama`dan
                  basar; `Text(verbatim: <x>.blurb)` 0.
  B2 · ANAHTAR  — `aciklama` Server'ın her paket kimliğini (`packs.rules.ts`
                  `PackDef.id`) sabit `"sk.paket.blurb.<id>"` anahtarına bağlar
                  (dinamik anahtar yok); bilinmeyen kimlikte sunucunun `blurb`ı.
  B3 · DİL      — her `sk.paket.blurb.<id>` EN + TR katalogda; EN değeri Server
                  `PACKS` blurb'ıyla bayt bayt aynı.
  B4 · KOPYA    — Swift kaynağında açıklama metninin yerel kopyası 0.
VAKUM: Server `packs.rules.ts` yoksa YEŞİL DEMEZ (2); paket kimliği 0 ise KIRMIZI.
Mutasyon: `python3 tools/numbers/sk_paket_blurb_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

UYG = KOK / "CryptoHighway"
PAKET = UYG / "SK/Paket"
SERVIS = PAKET / "SKPaketServisi.swift"
EN_LOC = UYG / "Localization/en.lproj/Localizable.strings"
TR_LOC = UYG / "Localization/tr.lproj/Localizable.strings"
STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def tablo(yol: Path) -> dict[str, str]:
    t: dict[str, str] = {}
    for s in yol.read_text(encoding="utf-8").splitlines():
        m = STRINGS_SATIR.match(s)
        if m:
            t[m.group(1)] = m.group(2)
    return t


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
            return t[j:k + 1]
    return ""


def main() -> int:
    sunucu = ortak_kok("ev")
    paketler = sunucu / "src/features/sk-klavye/packs.rules.ts"
    if not paketler.exists():
        print(f"🔴 VAKUM: Server packs.rules.ts yok ({sunucu}) — ÖLÇÜLEMEDİ")
        return 2
    for p in (SERVIS, EN_LOC, TR_LOC):
        if not p.exists():
            print(f"🔴 VAKUM: {p.relative_to(KOK)} yok — ölçülemedi")
            return 2
    ps = paketler.read_text(encoding="utf-8")
    sunucu_blurb = dict(re.findall(r"id:\s*'([a-z]+)',\s*\n\s*name:[^\n]*\n\s*blurb:\s*'([^']*)'", ps))

    k: list[str] = []
    if not sunucu_blurb:
        k.append("B2 Server `PACKS` içinde paket kimliği/blurb okunamadı (0)")

    swift = {p: yorumsuz(p.read_text(encoding="utf-8")) for p in sorted(PAKET.rglob("*.swift"))}
    # ── B1 okuma ───────────────────────────────────────────────────────────
    for p, t in swift.items():
        if re.search(r"Text\(\s*verbatim:\s*\w+\.blurb\s*\)", t):
            k.append(f"B1 {p.relative_to(KOK)} açıklamayı sunucunun yalnız-EN `blurb`ından basıyor")
    if not any(".aciklama" in t for p, t in swift.items() if p != SERVIS):
        k.append("B1 hiçbir paket görünümü `.aciklama` okumuyor")

    # ── B2 anahtar ─────────────────────────────────────────────────────────
    servis = swift.get(SERVIS, "")
    acik = govde(servis, "var aciklama: String")
    if not acik:
        k.append("B2 `SKPaketDTO.aciklama` yok")
    if re.search(r'"sk\.paket\.blurb\.\\\(', acik):
        k.append("B2 `aciklama` dinamik anahtar kuruyor (sabit anahtar olmalı)")
    for pid in sunucu_blurb:
        if not re.search(rf'case\s+"{pid}"\s*:\s*return\s+AppLocale\.t\(\s*"sk\.paket\.blurb\.{pid}"\s*,\s*value:\s*blurb\s*\)', acik):
            k.append(f"B2 `aciklama` `{pid}` → `sk.paket.blurb.{pid}` (yedek `blurb`) bağlamıyor")
    if not re.search(r"default\s*:\s*return\s+blurb\b", acik):
        k.append("B2 bilinmeyen kimlikte sunucunun `blurb`ına düşmüyor")

    # ── B3 dil ─────────────────────────────────────────────────────────────
    en, tr = tablo(EN_LOC), tablo(TR_LOC)
    for pid, metin in sunucu_blurb.items():
        a = f"sk.paket.blurb.{pid}"
        if a not in en:
            k.append(f"B3 EN `{a}` yok")
        elif en[a] != metin:
            k.append(f"B3 EN `{a}` «{en[a]}» ≠ Server PACKS «{metin}»")
        if a not in tr:
            k.append(f"B3 TR `{a}` yok")

    # ── B4 yerel kopya ─────────────────────────────────────────────────────
    tum_swift = "\n".join(yorumsuz(p.read_text(encoding="utf-8")) for p in sorted(UYG.rglob("*.swift")))
    for pid, metin in sunucu_blurb.items():
        if metin and metin in tum_swift:
            k.append(f"B4 `{pid}` açıklamasının yerel kopyası Swift'te")
        trm = tr.get(f"sk.paket.blurb.{pid}")
        if trm and trm in tum_swift:
            k.append(f"B4 `{pid}` TR açıklamasının yerel kopyası Swift'te")

    if k:
        for x in k:
            print(f"🔴 {x}")
        print(f"🔴 PAKET AÇIKLAMASI: {len(k)} ihlal")
        return 1
    print(f"✅ PAKET AÇIKLAMASI: {len(sunucu_blurb)} paket · `sk.paket.blurb.<id>` EN+TR · EN = Server PACKS · "
          f"yerel kopya 0 · Server {sunucu.name}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
