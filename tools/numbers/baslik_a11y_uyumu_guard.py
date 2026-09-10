#!/usr/bin/env python3
"""
BAŞLIK A11Y UYUMU NÖBETİ — göz kaç hâl görüyorsa kulak o kadar duyar (anayasa 'a11y etiketi ≠ görünen metin' kuralı, 2026-09-10)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`HeaderView` canlılık dilimi ÜÇ hâl basıyor (`activity.live.online` ·
`activity.live.linking` · `activity.live.reconnecting`); `accessibilityLabel`
İKİ dallıydı (`a11y.header.online` · `a11y.header.reconnecting`). Bağlıyken
sayaç 0 iken göz "LINKING" görüyor, VoiceOver "0 online" diyordu — ekranın
kendisi (C-02) "0 ONLINE basmak yalan" demişti. N-08 (08-11) ikinci dalı
kapatmış, üçüncüsünü kaçırmıştı; hiçbir kapı söylemedi (denetim 08-25 KAPISIZ).

═══ YASALAR ═════════════════════════════════════════════════════════════════
  Y1  `liveSegment` ifadesinin kullandığı `activity.live.*` anahtar SAYISI ==
      `accessibilityLabel` ifadesinin kullandığı `a11y.header.*` anahtar sayısı
      (bugün 3 = 3). Göz bir hâl kazanır, kulak kazanmazsa → kırmızı.
  Y2  Her `a11y.header.*` anahtarı EN ve TR'de VAR ve boş değil.
  Y3  VAKUM: iki ifade de çözülemezse ya da dal sayısı < 3 ise ölçüm yok.
Yorumlar sökülerek ölçülür (yorumlar eski iki-dallı hâli anıyor).
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
H = KOK / "CryptoHighway/NewComponents/Activity/HeaderView.swift"
TABLOLAR = {
    "en": KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
STRINGS = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def ifade(kaynak: str, baslangic: str, bitis_regex: str) -> str:
    i = kaynak.find(baslangic)
    if i < 0:
        return ""
    m = re.compile(bitis_regex).search(kaynak, i + len(baslangic))
    return kaynak[i:m.end()] if m else ""


def tablo(p: Path) -> dict:
    t = {}
    for satir in p.read_text(encoding="utf-8").splitlines():
        m = STRINGS.match(satir)
        if m:
            t[m.group(1)] = m.group(2)
    return t


def main() -> int:
    if not H.exists():
        print("🔴 VAKUM: HeaderView.swift yok"); return 2
    kod = yorumsuz(H.read_text(encoding="utf-8"))
    goz = ifade(kod, "let liveSegment =", r"\n\n")
    kulak = ifade(kod, ".accessibilityLabel(", r"\n\s*\)\n")
    if not goz or not kulak:
        print("🔴 VAKUM: liveSegment ya da accessibilityLabel ifadesi çözülemedi"); return 2
    goz_anahtar = sorted(set(re.findall(r'"(activity\.live\.[a-z]+)"', goz)))
    kulak_anahtar = sorted(set(re.findall(r'"(a11y\.header\.[a-z]+)"', kulak)))
    if len(goz_anahtar) < 3:
        print("🔴 VAKUM: göz dalı %d (< 3) — hâller anahtardan çözülemiyor" % len(goz_anahtar)); return 2
    ihlal = []
    if len(goz_anahtar) != len(kulak_anahtar):
        ihlal.append("Y1 göz %d hâl (%s) · kulak %d dal (%s) — VoiceOver bir hâlde ekrandan farklı şey duyar"
                     % (len(goz_anahtar), ",".join(goz_anahtar), len(kulak_anahtar), ",".join(kulak_anahtar)))
    t = {dil: tablo(p) for dil, p in TABLOLAR.items()}
    for k in kulak_anahtar:
        for dil in ("en", "tr"):
            if not (t[dil].get(k) or "").strip():
                ihlal.append("Y2 `%s` %s tablosunda yok/boş" % (k, dil))
    if ihlal:
        print("🔴 BAŞLIK A11Y UYUMU: %d ihlal" % len(ihlal))
        for s in ihlal:
            print("   ✕ %s" % s)
        return 1
    print("✅ BAŞLIK A11Y UYUMU — göz %d hâl = kulak %d dal (%s) · anahtarlar EN+TR"
          % (len(goz_anahtar), len(kulak_anahtar), ", ".join(k.split(".")[-1] for k in kulak_anahtar)))
    return 0


sys.exit(main())
