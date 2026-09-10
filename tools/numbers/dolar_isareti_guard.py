#!/usr/bin/env python3
r"""
DOLAR İŞARETİ NÖBETİ — "$" yalnız fiyatın olduğu yerde; P1X kendi işaretiyle (anayasa para-işareti kuralı, 2026-09-10)

═══ ÖLÇÜLEN DURUM ═══════════════════════════════════════════════════════════
`P1XSymbol.swift` yasayı başlıkta yazıyor ve tek geçit API sunuyor
(`P1XSymbol.mark/money/amount/plain/spoken`, `symbol = "X\u{20D2}"`) — ama
hiçbir şey `Text("$\\(p1x)")` yazmayı engellemiyordu (08-25 denetimi: 43 `"$`
literali, ayıran denetim yok). Ölçüm (2026-09-10, yorumlar sökülünce): kod
literalleri piyasa kotasyonu/fiyat bileşenlerinde (CoinValue · PositionsCard ·
TradesCard · LongShortSheet · LiveFeed · CoinStats · ProCoinCard · CaravanCardBase
· karakter dizileri MatrixRain/SymbolFormatting); P1X'in yanında `$` YOK.

═══ YASALAR ═════════════════════════════════════════════════════════════════
  Y1  `$` ile `P1X` aynı dizede buluşamaz — Swift literalleri ve EN/TR değerleri
      (`\\$\\s*[\\d.,K M]*\\s*P1X` · `P1X\\s*\\$`) → 0.
  Y2  `"$` taşıyan Swift dosyası `dolar_isareti_allow.txt` listesindedir
      (gerekçeli beyaz liste: fiyat/kotasyon bileşenleri); listede olmayan dosyaya
      `"$` giremez. Liste yalnız DARALIR.
  Y3  VAKUM: Swift < 300 dosya ya da beyaz liste boş → ölçüm yok.
Yorumlar sökülerek ölçülür.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
ALLOW = Path(__file__).resolve().parent / "dolar_isareti_allow.txt"
TABLOLAR = {
    "en": KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
STRINGS = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
P1X_DOLAR = re.compile(r"\$\s*[\d.,KkMm]*\s*P1X|P1X\s*\$")
DOLAR_LIT = re.compile(r'"\$')


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def allow() -> dict:
    out = {}
    if not ALLOW.exists():
        return out
    for satir in ALLOW.read_text(encoding="utf-8").splitlines():
        s = satir.strip()
        if not s or s.startswith("#"):
            continue
        parca = s.split("|", 1)
        out[parca[0].strip()] = parca[1].strip() if len(parca) > 1 else ""
    return out


def main() -> int:
    beyaz = allow()
    if not beyaz:
        print("🔴 VAKUM: dolar_isareti_allow.txt boş/yok"); return 2
    ihlal, tarama, dolarli = [], 0, set()
    for f in KAYNAK.rglob("*.swift"):
        if any(part.startswith(".") for part in f.parts):
            continue
        tarama += 1
        s = yorumsuz(f.read_text(encoding="utf-8", errors="replace"))
        rel = str(f.relative_to(KAYNAK))
        for m in P1X_DOLAR.finditer(s):
            ihlal.append("Y1 %s `%s` — P1X dolarla gösterilemez" % (rel, m.group(0)))
        if DOLAR_LIT.search(s):
            dolarli.add(rel)
            if rel not in beyaz:
                ihlal.append("Y2 %s `\"$` literali — beyaz listede değil (fiyat mı P1X mi?)" % rel)
    if tarama < 300:
        print("🔴 VAKUM: %d Swift dosyası (< 300)" % tarama); return 2
    for dil, p in TABLOLAR.items():
        for satir in p.read_text(encoding="utf-8").splitlines():
            m = STRINGS.match(satir)
            if m and P1X_DOLAR.search(m.group(2)):
                ihlal.append("Y1 %s `%s`: %s" % (dil, m.group(1), m.group(2)[:60]))
    if ihlal:
        print("🔴 DOLAR İŞARETİ: %d ihlal" % len(ihlal))
        for s in ihlal[:20]:
            print("   ✕ %s" % s)
        return 1
    print("✅ DOLAR İŞARETİ YERİNDE — P1X yanında $ 0 · `\"$` taşıyan %d dosya, hepsi beyaz listede (%d kayıt) · %d dosya"
          % (len(dolarli), len(beyaz), tarama))
    return 0


sys.exit(main())
