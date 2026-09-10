#!/usr/bin/env python3
"""
HEX GEÇERLİLİK NÖBETİ — `Color(hex:)` sessizce siyaha DÜŞMEZ (13.6, 2026-09-10)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`init(hex:)` `Scanner` hatasını yutuyordu: "", "#GGG", "abc" ya da 8 haneli RGBA
sessizce SİYAH oluyordu. Ölçüldü: 173 dize literali 6 haneli ve geçerli; 67 çağrı
VERİ GÜDÜMLÜ (sunucu/config dizesi) — sessiz siyah orada oyuncuya değer.
Gövde artık 6/8 hane ister; bozuk girdide DEBUG'da assert, Release'de log + siyah.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  Y1  Kaynaktaki her `Color(hex: "…")` DİZE LİTERALİ `#?[0-9A-Fa-f]{6}` ya da
      `{8}` biçimindedir — bozuk literal derleme zamanında yakalanır.
  Y2  `init(hex:)` gövdesi SESLİ düşüşü taşır: `guard (s.count == 6 || s.count == 8)`
      + `assertionFailure(` — biri sökülürse sessiz siyah geri gelir → kırmızı.
  Y3  VAKUM: literal sayısı < 50 → ölçüm yok (tarama yola çıkmamış).
Yorumlar sökülerek ölçülür.
"""
import os
import re
import sys

IOS = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KAYNAK = os.path.join(IOS, "CryptoHighway")
COLOR = os.path.join(KAYNAK, "Extensions&Enums", "Color.swift")
LIT = re.compile(r'Color\(hex:\s*"([^"]*)"')
GECERLI = re.compile(r"^#?[0-9A-Fa-f]{6}([0-9A-Fa-f]{2})?$")


def yorumsuz(s):
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def main() -> int:
    if not os.path.isfile(COLOR):
        print("🔴 VAKUM: Color.swift yok"); return 1
    ihlal, toplam = [], 0
    for kok, _, ds in os.walk(KAYNAK):
        for d in ds:
            if not d.endswith(".swift"):
                continue
            p = os.path.join(kok, d)
            s = yorumsuz(open(p, encoding="utf-8", errors="replace").read())
            for i, l in enumerate(s.split("\n"), 1):
                for m in LIT.finditer(l):
                    toplam += 1
                    if not GECERLI.match(m.group(1)):
                        ihlal.append("Y1 bozuk hex literali `%s` — %s:%d" % (m.group(1), os.path.relpath(p, KAYNAK), i))
    if toplam < 50:
        print("🔴 VAKUM: yalnız %d hex literali bulundu — ölçüm yok" % toplam); return 1
    govde = yorumsuz(open(COLOR, encoding="utf-8").read())
    m = re.search(r"init\(hex: String\) \{(.*?)\n    \}", govde, flags=re.S)
    if not m:
        ihlal.append("Y2 `init(hex: String)` bulunamadı")
    else:
        g = m.group(1)
        # ROL, ad değil: hangi yerel adla olursa olsun. Ama KOŞULUN ŞEKLİ tam olmalı —
        # ilk yazımım yalnız jetonu arıyordu ve `|| true` eklenmiş kapıdan geçiyordu
        # (mutasyon MX3 yeşil kaldı): kapı `guard (<ad>.count == 6 || <ad>.count == 8),
        # let <rgb> = UInt64(<ad>, radix: 16) else {` şeklinde, araya kaçış girmeden.
        if not re.search(r"guard \((\w+)\.count == 6 \|\| \1\.count == 8\), let \w+ = UInt64\(\1, radix: 16\) else \{", g):
            ihlal.append("Y2 `init(hex:)` hane kapısı (6/8) tam şekilde yok — bozuk girdi sessiz kalır")
        if "assertionFailure(" not in g:
            ihlal.append("Y2 `init(hex:)` bozuk girdide SESSİZ — `assertionFailure` yok")
    if ihlal:
        print("🔴 HEX GEÇERLİLİK: %d ihlal" % len(ihlal))
        for s in ihlal:
            print("   ✕ %s" % s)
        return 1
    print("✅ HEX GEÇERLİLİK — %d literal geçerli · init(hex:) sesli düşüyor (6/8 hane + assert)" % toplam)
    return 0


sys.exit(main())
