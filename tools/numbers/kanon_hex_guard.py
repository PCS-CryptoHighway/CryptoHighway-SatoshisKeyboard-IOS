#!/usr/bin/env python3
"""
KANON HEX NÖBETİ — palet token'ının hex'i Color.swift DIŞINDA ham yaşamaz (13.2, 2026-09-10)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`#2DD4A8` (marka camgöbeği) ÜÇ mekanizmayla çiziliyordu: `.brand` asset colorset ·
`.brandCyan` token · ham `"2DD4A8"` dizesi (21 dosya: tutorial/onboarding/rozet
verileri). Ölçüldü (2026-09-10): 25 palet token'ının 16'sının hex'i kaynakta
115 kez HAM kopyalanmıştı (F59E0B 13 · 8B5CF6 12 · FFD700 12 · EF4444 11 …).
Token evi TEK, kopyası çok — RDL "renk token'dan gelir" yasası kâğıtta kalıyordu.
Göç: `Color(hex: "X")` → `Color.<token>` · veri dizesi `"X"` → `Color.<token>Hex`.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  Y1  Color.swift'te `Color(hex: "X")` ya da `<ad>Hex = "X"` ile tanımlı her X
      için, Color.swift DIŞINDA (yorum dışı) `"X"`/`"#X"` literali sayısı
      MANDALDIR: taban `kanon_hex_taban.txt`, yalnız DÜŞER (hedef 0).
  Y2  VAKUM: token sayısı < 10 → ölçüm yok.
Yorumlar sökülerek ölçülür.
"""
import os
import re
import sys

IOS = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KAYNAK = os.path.join(IOS, "CryptoHighway")
COLOR = os.path.join(KAYNAK, "Extensions&Enums", "Color.swift")
TABAN = os.path.join(os.path.dirname(os.path.abspath(__file__)), "kanon_hex_taban.txt")


def yorumsuz(s):
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def main() -> int:
    if not os.path.isfile(COLOR):
        print("🔴 VAKUM: Color.swift yok"); return 1
    cs = open(COLOR, encoding="utf-8").read()
    hexler = {}
    for ad, hx in re.findall(r'static let (\w+)\s*=\s*Color\(hex: "([0-9A-Fa-f]{6})"\)', cs):
        hexler.setdefault(hx.upper(), ad)
    for ad, hx in re.findall(r'static let (\w+Hex)\s*=\s*"([0-9A-Fa-f]{6})"', cs):
        hexler.setdefault(hx.upper(), ad)
    if len(hexler) < 10:
        print("🔴 VAKUM: yalnız %d palet hex'i bulundu — ölçüm yok" % len(hexler)); return 1
    ham = []
    for kok, _, ds in os.walk(KAYNAK):
        for d in ds:
            if not d.endswith(".swift"):
                continue
            p = os.path.join(kok, d)
            if os.path.abspath(p) == os.path.abspath(COLOR):
                continue
            for i, l in enumerate(yorumsuz(open(p, encoding="utf-8", errors="replace").read()).split("\n"), 1):
                for hx, ad in hexler.items():
                    if re.search(r'"#?%s"' % hx, l, flags=re.I):
                        ham.append("%s:%d %s (%s)" % (os.path.relpath(p, KAYNAK), i, hx, ad))
    taban = None
    if os.path.isfile(TABAN):
        for l in open(TABAN, encoding="utf-8"):
            l = l.strip()
            if l and not l.startswith("#"):
                taban = int(l.split()[0]); break
    if taban is None:
        open(TABAN, "w", encoding="utf-8").write(
            "# KANON HEX MANDALI — palet hex'inin Color.swift dışı ham kopyası. İlk ölçüm 2026-09-10.\n"
            "# Yalnız DÜŞER; düşünce aynı commit'te buraya işlenir. Hedef 0.\n%d\n" % len(ham))
        print("ⓘ taban yazıldı: %d ham kopya (ilk ölçüm)" % len(ham)); taban = len(ham)
    if len(ham) > taban:
        print("🔴 KANON HEX: ham kopya ARTTI %d > taban %d — renk token'dan gelir" % (len(ham), taban))
        for h in ham[-8:]:
            print("   ✕ %s" % h)
        return 1
    if len(ham) < taban:
        open(TABAN, "w", encoding="utf-8").write(
            "# KANON HEX MANDALI — palet hex'inin Color.swift dışı ham kopyası.\n"
            "# Yalnız DÜŞER; düşünce aynı commit'te buraya işlenir. Hedef 0.\n%d\n" % len(ham))
        print("✅ TABAN DÜŞÜRÜLDÜ: %d → %d [kanon_hex_taban.txt kilitlendi]" % (taban, len(ham)))
    print("✅ KANON HEX — %d palet hex'i · ham kopya %d (taban %d)" % (len(hexler), len(ham), taban))
    return 0


sys.exit(main())
