#!/usr/bin/env python3
"""
RENK ROLÜ NÖBETİ — kâr/zarar, hata ve yıkıcı eylem tek dilden konuşur (13.1 · 13.3, 2026-09-10)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Ölçüldü: aynı anlam üç paralel sistemden çiziliyordu — (1) SwiftUI sistem
`.red`/`.green` (16 yer; 14'ü hata metni, 2'si "engelle", 1'i OTP başarı),
(2) market/PnL çifti `.colorError`(#FF3B30) / `.colorPrimary1`(#32D77E) işaret
rengi olarak (8 site), (3) RDL token'ları `brandRed`/`brandGreen`. Beş kırmızı:
FF3B30 · EF4444 · F87171 · FF0033 · FB2C36; dört yeşil: 10B981 · 34D399 · 32D77E ·
2DD4A8. RDL sözlüğü kanondur: brandGreen = buy/long/profit, brandRed =
sell/short/loss; hata metni/dolgusu = colorError; tier = tier token'ı.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  Y1  Sistem rengi YASAK: `.red`/`.green` bir renk konumunda (foregroundStyle ·
      foregroundColor · fill · tint · background · textColor: · color: · `return .red`)
      → 0. (`case .red:` enum eşleşmeleri sayılmaz.)
  Y2  İŞARET RENGİ KANONDUR: `< 0` · `hasPrefix("-")` · `isLoss` · `isShort`
      koşuluyla aynı satırda `.colorError`/`.colorPrimary1` → 0 (zarar/kâr
      hata rengiyle çizilmez).
  Y3  Ham kırmızı/yeşil hex (Color.swift dışı, ton ailesine göre) MANDALDIR:
      `renk_rolu_taban.txt`, yalnız düşer.
  Y4  VAKUM: tarama < 100 dosya → ölçüm yok.
Yorumlar sökülerek ölçülür.
"""
import colorsys
import os
import re
import sys

IOS = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KAYNAK = os.path.join(IOS, "CryptoHighway")
COLOR = os.path.join(KAYNAK, "Extensions&Enums", "Color.swift")
TABAN = os.path.join(os.path.dirname(os.path.abspath(__file__)), "renk_rolu_taban.txt")
SISTEM = re.compile(r"(?:foregroundStyle|foregroundColor|fill|tint|background|stroke)\(\s*\.(red|green)\b"
                    r"|(?:textColor|color|accent|tint):\s*\.(red|green)\b"
                    r"|return \.(red|green)\b")
ISARET = re.compile(r'(<\s*0|hasPrefix\("-"\)|isLoss|isShort|isNegative)')
YANLIS_ISARET = re.compile(r"\.(colorError|colorPrimary1)\b")
HEX = re.compile(r'Color\(hex:\s*"#?([0-9A-Fa-f]{6})"\)')


def aile(hx):
    r, g, b = (int(hx[i:i + 2], 16) / 255 for i in (0, 2, 4))
    h, s, v = colorsys.rgb_to_hsv(r, g, b)
    h *= 360
    if s < 0.25 or v < 0.2:
        return None
    if 75 <= h <= 175:
        return "YEŞİL"
    if h <= 15 or h >= 340:
        return "KIRMIZI"
    return None


def yorumsuz(s):
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


# Mandal/taban yazımı yalnız `--yaz` ile; `--ilk-olcum` yalnız olmayan tabanı kurar — süit salt-okur (tools/ortak/yazim_kapisi.py, 2026-11-01).
import os as _os, sys as _sys  # noqa: E401,E402
_sys.path.insert(0, _os.path.join(_os.path.dirname(_os.path.abspath(__file__)), "..", "ortak"))
import yazim_kapisi  # noqa: E402
yazim_kapisi.kur()


def main() -> int:
    ihlal, ham, dosya_sayisi = [], [], 0
    for kok, _, ds in os.walk(KAYNAK):
        for d in ds:
            if not d.endswith(".swift"):
                continue
            p = os.path.join(kok, d)
            rel = os.path.relpath(p, KAYNAK)
            dosya_sayisi += 1
            for i, l in enumerate(yorumsuz(open(p, encoding="utf-8", errors="replace").read()).split("\n"), 1):
                if SISTEM.search(l):
                    ihlal.append("Y1 sistem rengi `.red/.green` — %s:%d" % (rel, i))
                if ISARET.search(l) and YANLIS_ISARET.search(l):
                    ihlal.append("Y2 kâr/zarar HATA rengiyle çizilmiş — %s:%d" % (rel, i))
                if os.path.abspath(p) != os.path.abspath(COLOR):
                    for m in HEX.finditer(l):
                        if aile(m.group(1).upper()):
                            ham.append("%s:%d %s" % (rel, i, m.group(1).upper()))
    if dosya_sayisi < 100:
        print("🔴 VAKUM: yalnız %d dosya tarandı" % dosya_sayisi); return 1
    taban = None
    if os.path.isfile(TABAN):
        for l in open(TABAN, encoding="utf-8"):
            l = l.strip()
            if l and not l.startswith("#"):
                taban = int(l.split()[0]); break
    if taban is None:
        # DENETIM-M1B #41 (M1-E · E-0): taban yoksa YEŞİL DÖNMEZ. Dosya kaybolursa
        # nöbet kendi tabanını yazıp "temiz" diyordu — ölçülemeyen şey geçmiş sayılmaz.
        # İlk ölçüm yalnız açık bayrakla yazılır.
        if "--ilk-olcum" not in sys.argv:
            print("🔴 VAKUM: taban dosyası yok — 'taban yok' yeşil sayılmaz. "
                  "İlk ölçüm yalnız açık bayrakla: python3 tools/numbers/renk_rolu_guard.py --ilk-olcum")
            return 1
        open(TABAN, "w", encoding="utf-8").write(
            "# RENK ROLÜ MANDALI — Color.swift dışı ham kırmızı/yeşil hex sayısı. İlk ölçüm 2026-09-10.\n"
            "# Yalnız DÜŞER; düşünce aynı commit'te buraya işlenir.\n%d\n" % len(ham))
        print("ⓘ taban yazıldı: %d ham kırmızı/yeşil (ilk ölçüm)" % len(ham)); taban = len(ham)
    if len(ham) > taban:
        ihlal.append("Y3 ham kırmızı/yeşil hex ARTTI: %d > taban %d" % (len(ham), taban))
        for h in ham[-6:]:
            ihlal.append("   ↳ %s" % h)
    elif len(ham) < taban:
        open(TABAN, "w", encoding="utf-8").write(
            "# RENK ROLÜ MANDALI — Color.swift dışı ham kırmızı/yeşil hex sayısı.\n"
            "# Yalnız DÜŞER; düşünce aynı commit'te buraya işlenir.\n%d\n" % len(ham))
        print("✅ TABAN DÜŞÜRÜLDÜ: %d → %d [renk_rolu_taban.txt kilitlendi]" % (taban, len(ham)))
    if ihlal:
        print("🔴 RENK ROLÜ: %d ihlal" % len(ihlal))
        for s in ihlal:
            print("   ✕ %s" % s)
        return 1
    print("✅ RENK ROLÜ — sistem .red/.green 0 · işaret rengi kanon · ham kırmızı/yeşil %d (taban %d) · %d dosya"
          % (len(ham), taban, dosya_sayisi))
    return 0


sys.exit(main())
