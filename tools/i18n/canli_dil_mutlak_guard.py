#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""CANLI DİL — MUTLAK (dil-rol dilimi, 2026-10-06).

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
Reader 2026-10-06: *"Live Data - Virtual $ yazacaktı, bayat fiyat ne dostum
simülasyondan daha iğrenç bir kelime · canlı ve gerçek dünyada olduklarını
hissetmeleri gerekiyor."* Plan §0.3 "Canlı dil" + KARAR 52: oyuncuya görünen
metinde simulated / simülasyon / simüle / demo / stale / bayat / replayed
kalmaz; ne olduğu söylenir (Live Data · Virtual $ · IN-GAME · OFFLINE).
`tools/numbers/canli_dil_guard.py` bir MANDALDI (taban 10, yalnız simulated
ailesi). Bu nöbet MUTLAKTIR: hukuki metin dışında SIFIR.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  M1 · SWIFT — yorum dışı "…" literalinde aile yok (katalog anahtarı ve
       tanımlayıcı sayılmaz); tek başına "SIM" rozeti de yok.
  M2 · KATALOG — `.strings` / `.stringsdict` DEĞER tarafında aile yok
       (en + tr, bütün tablolar).
  M3 · İSTİSNA YALNIZ HUKUKİ METİN — `HUKUKI` dosyaları (Terms · Privacy).
       Yeni cümle Reader onayıyla; o dosyalar yoksa VAKUM. İlk açılış
       disclaimer'ı istisna DEĞİL: Server `sk-canli-dil` metnine eşitlendi
       (`disclaimer_ayna_guard` bayt aynası).
  M4 · SLOGAN BİREBİR (orkestra 10-07; Server + RN sk-canli-dil ile aynı) —
       slogan rolündeki her anahtar EN "Live Data · Virtual Money · Real
       Discipline" / TR "Canlı Veri · Sanal Para · Gerçek Disiplin"; eski
       "Real prices. Virtual money. Real discipline." biçimi hiçbir yerde yok.
VAKUM: Swift < 500 ya da katalog yoksa YEŞİL DEMEZ (2).
Mutasyon: `python3 tools/i18n/canli_dil_mutlak_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
LOC = UYG / "Localization"
# İstisna KALKTI (orkestra 10-07): Server `sk-canli-dil` c0b28586 Gizlilik +
# Şartlar'ı canlı dile aldı (policy v6); iOS sayfaları aynı sözlere geçti.
# Mekanizma boş sözlük olarak kalır — yeni istisna = yeni karar.
HUKUKI: dict[str, str] = {}
# "replay" tek başına başka anlam taşır (rehberi yeniden oynat · sunucu koşuyu
# doğrulamak için yeniden oynatır); yasak olan "replayed" veri/fiyat sözüdür.
# Düzeltme turu 2 (orkestra 10-07): "GAMEPLAY ONLY / YALNIZCA OYUN" rozeti de aile —
# "sadece oyun" oyuncuya canlı olmadığını söyler. Amaç cümlesi "for gameplay only"
# (Server feragat aynası, `disclaimer_ayna`) bu kalıba girmez.
AILE = re.compile(r"simulat|simülas|simüle|\bstale\b|bayat|\breplayed\b|tekrar oynatılmış|\bdemo\b"
                  r"|(?<!for )gameplay only|yalnızca oyun\b(?![\s-]+i[çc]i)|sadece oyun\b(?![\s-]+i[çc]i)|only a game|just a game", re.I)
# "yalnızca oyun İÇİNDE kazanılır" yer söyler (EN "only in play"), rozet değil.
# Blok 480: kısa çizgili «yalnızca oyun-içi para birimiyle» (Server TERMS_TR §3/§4) da yer sözüdür.
TEK_SIM = re.compile(r"^\s*SIM\s*$")
ANAHTAR = re.compile(r"^[A-Za-z0-9_]+(?:\.[A-Za-z0-9_]+)+$")
LITERAL = re.compile(r'"((?:[^"\\]|\\.)*)"')
STRINGS_DEGER = re.compile(r'^\s*"(?:[^"\\]|\\.)*"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)
DICT_DEGER = re.compile(r"<string>([^<]*)</string>")
STRINGS_ANAHTARLI = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", lambda m: "\n" * m.group(0).count("\n"), t, flags=re.S)
    out = []
    for s in t.splitlines():
        son = s.rfind('"')
        y = s.find("//", son + 1 if son >= 0 else 0)
        if s.lstrip().startswith("//"):
            y = s.find("//")
        out.append(s[:y] if y >= 0 else s)
    return "\n".join(out)


def main() -> int:
    swiftler = sorted(UYG.rglob("*.swift"))
    kataloglar = sorted(LOC.glob("*.lproj/*.strings")) + sorted(LOC.glob("*.lproj/*.stringsdict"))
    if len(swiftler) < 500 or len(kataloglar) < 10:
        print(f"🔴 VAKUM: Swift {len(swiftler)} · katalog {len(kataloglar)}")
        return 2
    for h in HUKUKI:
        if not (UYG / h).is_file():
            print(f"🔴 VAKUM: hukuki istisna dosyası {h} yok — istisna listesi bayat")
            return 2
    for h in ("NewComponents/Sheets/TermsOfUseSheet.swift", "NewComponents/Sheets/PrivacyPolicySheet.swift"):
        if not (UYG / h).is_file():
            print(f"🔴 VAKUM: hukuki sayfa {h} yok — tarama kör")
            return 2
    kirmizi: list[str] = []
    istisna = 0
    for p in swiftler:
        goreli = str(p.relative_to(UYG))
        for no, s in enumerate(yorumsuz(p.read_text(encoding="utf-8", errors="replace")).splitlines(), 1):
            for m in LITERAL.finditer(s):
                v = m.group(1)
                if ANAHTAR.match(v):
                    continue
                if AILE.search(v) or TEK_SIM.match(v):
                    if goreli in HUKUKI:
                        istisna += 1
                        continue
                    kirmizi.append(f"M1 SWIFT: {goreli}:{no} «{v[:70]}»")
    for p in kataloglar:
        s = p.read_text(encoding="utf-8")
        rx = DICT_DEGER if p.suffix == ".stringsdict" else STRINGS_DEGER
        for m in rx.finditer(s):
            if AILE.search(m.group(1)) or TEK_SIM.match(m.group(1)):
                kirmizi.append(f"M2 KATALOG: {p.relative_to(UYG)}:{s[:m.start()].count(chr(10)) + 1} "
                               f"«{m.group(1)[:70]}»")
    # M4 · slogan
    SLOGAN = {"en": "Live Data · Virtual Money · Real Discipline", "tr": "Canlı Veri · Sanal Para · Gerçek Disiplin"}
    SLOGAN_ANAHTARLARI = {"Localizable": ("onboarding.s1.position", "wallet.barbell.positioning"),
                          "SKUyanis": ("esik.slogan",)}
    for dil, beklenen in SLOGAN.items():
        for tablo, anahtarlar in SLOGAN_ANAHTARLARI.items():
            deger = dict(STRINGS_ANAHTARLI.findall((LOC / f"{dil}.lproj/{tablo}.strings").read_text(encoding="utf-8")))
            for k in anahtarlar:
                if deger.get(k) != beklenen:
                    kirmizi.append(f"M4 SLOGAN: {dil}/{tablo}:{k} «{deger.get(k)}» ≠ «{beklenen}»")
    for p in kataloglar:
        if re.search(r"Real prices\. (?:Virtual|Fake) money\. Real discipline|Gerçek fiyatlar\. (?:Sanal|Sahte) para\. Gerçek disiplin",
                     p.read_text(encoding="utf-8"), re.I):
            kirmizi.append(f"M4 SLOGAN: {p.relative_to(UYG)} eski slogan biçimi")

    if kirmizi:
        for k in kirmizi:
            print(f"🔴 {k}")
        print("   Plan §0.3: Live Data · Virtual $ / Canlı veri · Sanal $ · IN-GAME · OFFLINE — ne olduğunu söyle.")
        return 1
    print(f"✅ CANLI DİL MUTLAK: {len(swiftler)} Swift + {len(kataloglar)} katalogda simulated/simüle/stale/"
          f"bayat/replay/demo/SIM 0 · hukuki istisna {istisna} satır ({len(HUKUKI)} dosya, Reader)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
