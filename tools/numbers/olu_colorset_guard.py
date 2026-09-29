#!/usr/bin/env python3
"""
ÖLÜ COLORSET NÖBETİ — 27 colorset ↔ kod hizası (13.5, 2026-09-10)

═══ ÖLÇÜM ════════════════════════════════════════════════════════════════════
27 colorset'in 24'ü kodda anılıyordu (asset sembolü camelCase: `color-text-dark`
→ `.colorTextDark`, 1.236 kez). Anılmayan üç: `AccentColor` (sistemin okuduğu
kök renk — muaf) · `new-primary` · `new-primary-disabled` (kod/storyboard/plist
0 isabet → ÖLÜ, silindi). Bu nöbet o hizayı ÇİVİLER: pakete giren her colorset
bir yerde istenir; istenmeyen colorset eklenemez.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  Y1  Her `*.colorset` (muaf küme dışı) kodda `Color("ad")` ya da `.camelAd` ile
      EN AZ BİR kez anılır; anılmayan colorset ÖLÜDÜR → kırmızı.
  Y2  VAKUM: colorset sayısı < 15 ya da hiç anılan yok → ölçüm yok.
Yorumlar sökülerek ölçülür. Muaf küme SAYILIR ve basılır (AccentColor).
"""
import os
import re
import sys

IOS = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KAYNAK = os.path.join(IOS, "CryptoHighway")
MUAF = {"AccentColor"}


def camel(ad):
    p = re.split(r"[-_ ]", ad)
    return p[0] + "".join(x[:1].upper() + x[1:] for x in p[1:])


def main() -> int:
    colorsets = sorted({d[:-9] for _, ds, _ in os.walk(KAYNAK) for d in ds if d.endswith(".colorset")})
    kod = []
    for k, _, fs in os.walk(KAYNAK):
        for f in fs:
            if f.endswith(".swift"):
                kod.append(open(os.path.join(k, f), encoding="utf-8", errors="replace").read())
    metin = "\n".join(kod)
    # 🔴 SIRA TERSİYDİ VE NÖBETİ KÖRLEŞTİRİYORDU (2026-09-13).
    #    Blok yorum ayıklayıcısı ÖNCE koşuyordu. Bir `//` SATIR yorumunun
    #    içinde geçen `/*` dizisi — örneğin bir yol deseni yazarken
    #    `karne/probe/*.png` — sahte bir blok açıyor ve `.*?` bir sonraki
    #    `*/`e kadar her şeyi yutuyordu. Ölçüldü: **2.88 MB kaynak** siliniyor,
    #    yani neredeyse tüm depo. Sonuç: canlı colorset'ler (`lfaFirstBlue`,
    #    `colorBorder`) "kodda hiç anılmıyor" diye ÖLÜ raporlanıyordu —
    #    aracın başarısızlığı başarısıyla aynı şekle sahipti.
    #    ⇒ ÖNCE satır yorumu, SONRA blok. Satır yorumu silinince içindeki
    #      `/*` de gider ve sahte blok hiç doğmaz.
    metin = re.sub(r"^[^\S\n]*//.*$", "", metin, flags=re.M)
    metin = re.sub(r"/\*.*?\*/", "", metin, flags=re.S)
    if len(colorsets) < 15:
        print("🔴 VAKUM: yalnız %d colorset — ölçüm yok" % len(colorsets)); return 1
    olu, anilan = [], 0
    for c in colorsets:
        if c in MUAF:
            continue
        cc = camel(c)
        n = len(re.findall(r'Color\(\s*"%s"\s*\)' % re.escape(c), metin))
        # `Color.colorX` (açık tip) de bir anmadır — M1-E E1-8'de ölçüldü: yalnız
        # örtük `.colorX` sayılıyordu, `Color.colorSurfaceDark3` görünmüyordu.
        n += len(re.findall(r'(?<![A-Za-z0-9_])(?:Color)?\.%s\b' % re.escape(cc), metin))
        if n:
            anilan += 1
        else:
            olu.append(c)
    if anilan == 0:
        print("🔴 VAKUM: hiçbir colorset anılmıyor görünüyor — eşleştirme kırık"); return 1
    if olu:
        print("🔴 ÖLÜ COLORSET: %d — kodda hiç anılmıyor: %s" % (len(olu), ", ".join(olu)))
        return 1
    print("✅ ÖLÜ COLORSET YOK — %d colorset · %d anılıyor · muaf %s" % (len(colorsets), anilan, ",".join(sorted(MUAF))))
    return 0


sys.exit(main())
