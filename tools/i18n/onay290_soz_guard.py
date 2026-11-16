#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — Onay 290 · iOS söz dilimi (2026-11-16, dal sk-x340-sayi-sayac)

Kaynak: `DENETIM-TR-ONAY-290.md` «Kesin baytlar» + «Uygulama» (2) · (3b) · (4) iOS sütunu + NOT-5 · NOT-9.

  B  BAYT — anahtarın EN ve TR değeri okurun kesin baytı (sha256[:12]); EN yedek tablosu olan tabloda
     yedek ≡ EN tablo.
  C  CARAVAN (2 · X339): resmi raf kartının rozeti sunucu kodunu (`ResmiHat` = EQUIPMENT | DOCTRINE) ham
     basmaz — `SKCaravanOfficial.hatRozeti` iki kodu `SKCoin` anahtarına eşler, bilinmeyen kodda ham değer;
     kart rozeti `hatRozeti(satir.line)`. Yan bulgu (NOT-11 (5)): `SK/**`'da «OFFLINE» rozeti anahtarsız
     literal değil — var olan `sk.rozet.cevrimdisi` (TR «ÇEVRİMDIŞI»).
  V  VAKUM — kaynaklar okunur; okunamayan = 🔴 (bakamadım ≠ temiz).

Koşum: python3 tools/i18n/onay290_soz_guard.py · Mutasyon: `onay290_soz_mutasyon.py` (SK_ONAY290_KOK=<kopya>).
"""
from __future__ import annotations

import hashlib
import os
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import strings_kayitlari  # noqa: E402

KOK = Path(os.environ.get("SK_ONAY290_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
LOC = UYG / "Localization"

# (kalem, tablo, anahtar, EN sha256[:12], TR sha256[:12], EN yedek dosyası | None)
BAYTLAR = [
    ("2-E", "SKCoin", "caravan.resmi.hat.ekipman", "9c1bc9516ab0", "b1182bda74c7", "SK/Coin/SKCoinMetin.swift"),
    ("2-D", "SKCoin", "caravan.resmi.hat.doktrin", "8282ffeb8bb2", "38812f4880c4", "SK/Coin/SKCoinMetin.swift"),
]

CARAVAN = UYG / "SK" / "Ekranlar" / "SKCaravanOfficial.swift"


def sha(s: str) -> str:
    return hashlib.sha256(s.encode("utf-8")).hexdigest()[:12]


def kod(src: str) -> str:
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    return "\n".join(s if s.find("//") < 0 else s[: s.find("//")] for s in src.split("\n"))


def main() -> int:
    yasa: dict[str, list[str]] = {"B": [], "C": [], "V": []}

    def oku(p: Path) -> str:
        try:
            return p.read_text(encoding="utf-8")
        except OSError as e:
            yasa["V"].append(f"okunamadı: {p.relative_to(KOK) if p.is_relative_to(KOK) else p} ({e})")
            return ""

    tablolar: dict = {}

    def tablo(dil: str, ad: str) -> dict:
        if (dil, ad) not in tablolar:
            t = oku(LOC / f"{dil}.lproj" / f"{ad}.strings")
            tablolar[(dil, ad)] = strings_kayitlari(t) if t else {}
        return tablolar[(dil, ad)]

    # ── B · kesin baytlar ────────────────────────────────────────────────
    for kalem, ad, anahtar, en_sha, tr_sha, yedek in BAYTLAR:
        en, tr = tablo("en", ad).get(anahtar), tablo("tr", ad).get(anahtar)
        if en is None or tr is None:
            yasa["B"].append(f"({kalem}) {ad}.{anahtar}: EN/TR tabloda yok")
            continue
        if sha(en) != en_sha:
            yasa["B"].append(f"({kalem}) {anahtar} EN «{en}» sha {sha(en)} ≠ {en_sha}")
        if sha(tr) != tr_sha:
            yasa["B"].append(f"({kalem}) {anahtar} TR «{tr}» sha {sha(tr)} ≠ {tr_sha}")
        if yedek:
            y = oku(UYG / yedek)
            m = re.search(r'"' + re.escape(anahtar) + r'":\s*"((?:[^"\\]|\\.)*)"', y)
            if not m:
                yasa["B"].append(f"({kalem}) {anahtar}: EN yedekte ({yedek}) yok")
            elif m.group(1) != en:
                yasa["B"].append(f"({kalem}) {anahtar}: EN yedek «{m.group(1)}» ≠ EN tablo «{en}»")

    # ── C · Caravan resmi raf rozeti ──────────────────────────────────────
    c = kod(oku(CARAVAN))
    fn = re.search(r"static func hatRozeti\(_ line: String\) -> String \{(.*?)\n    \}", c, re.S)
    if not fn:
        yasa["C"].append("SKCaravanOfficial.hatRozeti yok (raf kodu ham basılıyor)")
    else:
        g = fn.group(1)
        for kodu, anahtar in (("EQUIPMENT", "caravan.resmi.hat.ekipman"), ("DOCTRINE", "caravan.resmi.hat.doktrin")):
            if not re.search(rf'case "{kodu}":\s*return SKCoinMetin\.t\("{re.escape(anahtar)}"\)', g):
                yasa["C"].append(f"hatRozeti {kodu} → {anahtar} eşlemesi yok")
        if not re.search(r"default:\s*return line\b", g):
            yasa["C"].append("hatRozeti bilinmeyen kodda ham değeri döndürmüyor")
    if "SKRozet(metin: Self.hatRozeti(satir.line)" not in c:
        yasa["C"].append("resmi raf kartının rozeti hatRozeti(satir.line) değil")
    if re.search(r"SKRozet\(metin:\s*satir\.line\b", c):
        yasa["C"].append("resmi raf rozeti yine ham `satir.line`")
    sk_dosya = sorted((UYG / "SK").rglob("*.swift"))
    if len(sk_dosya) < 200:
        yasa["V"].append(f"SK Swift dosyası {len(sk_dosya)} < 200")
    literal = []
    for p in sk_dosya:
        for m in re.finditer(r'SKRozet\(metin:\s*"OFFLINE"', kod(p.read_text(encoding="utf-8", errors="ignore"))):
            literal.append(str(p.relative_to(UYG)))
    if literal:
        yasa["C"].append("«OFFLINE» rozeti anahtarsız literal (sk.rozet.cevrimdisi kullan): " + ", ".join(literal))
    if tablo("tr", "Localizable").get("sk.rozet.cevrimdisi") != "ÇEVRİMDIŞI":
        yasa["C"].append("sk.rozet.cevrimdisi TR «ÇEVRİMDIŞI» değil")

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        for k, v in kirmizi.items():
            for s in v:
                print(f"{k} {s}")
        print(f"🔴 onay290_soz: {sum(len(v) for v in kirmizi.values())} ihlal")
        return 1
    print(f"✅ onay290_soz: B {len(BAYTLAR)} kesin bayt (EN+TR+yedek) · C rozet EQUIPMENT/DOCTRINE → TEÇHİZAT/DOKTRİN, OFFLINE literali 0 ({len(sk_dosya)} SK dosyası)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
