#!/usr/bin/env python3
"""
ÖLÜ FONT NÖBETİ — pakete giren her font YÜKLENİR, yüklenen her font DİSKTEDİR (13.7, 2026-09-10)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
DM Sans yedi `.ttf` ile pakete giriyordu (392 KB, Info.plist'te 7 kayıt) ama
kodda hiçbir yer "DMSans" fontunu İSTEMİYORDU: `dmSans()` yardımcısı `inter()`e
delege ediyordu, 431 çağrı yeri var olmayan bir dili çağırıyordu. Font hiç
yüklenmedi, yalnız paketi şişirdi ve "iki dil" izlenimi verdi. Sökülürken 431
çağrı `.inter(`e taşındı, alias kalktı, 7 dosya + 7 plist satırı gitti.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  Y1  Info.plist `UIAppFonts` içindeki her dosya `CryptoHighway/Fonts/**` altında VAR.
  Y2  Her kayıtlı fontun PostScript ailesi kodda `Font.custom("<aile>…")` ile
      EN AZ BİR yerde isteniyor — istenmeyen font ÖLÜDÜR (Inter için `Inter18pt-`).
  Y3  Diskteki her `.ttf/.otf` plist'te kayıtlı (kayıtsız font pakete girer,
      kullanılamaz).
  Y4  `.dmSans(` aliası geri gelmez (0).
  Y5  VAKUM: plist'te < 5 font ya da kodda 0 `Font.custom` → ölçüm yok.
"""
import os
import re
import sys

IOS = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KAYNAK = os.path.join(IOS, "CryptoHighway")
PLIST = os.path.join(KAYNAK, "Info.plist")
FONTS = os.path.join(KAYNAK, "Fonts")


def yorumsuz(s):
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def aile(dosya):
    # "Inter_18pt-Bold.ttf" → PostScript adı "Inter18pt-Bold"; "DMSans-Bold.ttf" → "DMSans-Bold"
    ad = os.path.splitext(dosya)[0].replace("_", "")
    return ad.split("-")[0]


def main() -> int:
    if not os.path.isfile(PLIST):
        print("🔴 VAKUM: Info.plist yok"); return 1
    plist = open(PLIST, encoding="utf-8").read()
    m = re.search(r"<key>UIAppFonts</key>\s*<array>(.*?)</array>", plist, flags=re.S)
    kayitli = re.findall(r"<string>([^<]+)</string>", m.group(1)) if m else []
    diskte = {}
    for kok, _, ds in os.walk(FONTS):
        for d in ds:
            if d.lower().endswith((".ttf", ".otf")):
                diskte[d] = os.path.join(kok, d)
    custom = set()
    alias = 0
    for kok, _, ds in os.walk(KAYNAK):
        for d in ds:
            if not d.endswith(".swift"):
                continue
            s = yorumsuz(open(os.path.join(kok, d), encoding="utf-8").read())
            custom.update(re.findall(r'\.custom\(\s*"([A-Za-z0-9]+)', s))
            alias += len(re.findall(r"\.dmSans\(", s))
    if len(kayitli) < 5 or not custom:
        print("🔴 VAKUM: plist'te %d font · kodda %d Font.custom ailesi — ölçüm yok" % (len(kayitli), len(custom)))
        return 1
    ihlal = []
    for k in kayitli:
        if k not in diskte:
            ihlal.append("Y1 plist'te kayıtlı ama diskte YOK: %s" % k)
        elif not any(c.startswith(aile(k)) for c in custom):
            ihlal.append("Y2 ÖLÜ FONT: %s pakete giriyor, kodda `Font.custom(\"%s…\")` isteyen yok" % (k, aile(k)))
    for d in diskte:
        if d not in kayitli:
            ihlal.append("Y3 diskte var, plist'te kayıtsız (pakete girer, yüklenmez): %s" % d)
    if alias:
        ihlal.append("Y4 `.dmSans(` aliası geri geldi: %d çağrı" % alias)
    if ihlal:
        print("🔴 ÖLÜ FONT: %d ihlal" % len(ihlal))
        for s in ihlal:
            print("   ✕ %s" % s)
        return 1
    print("✅ ÖLÜ FONT — plist %d font · disk %d dosya · kodda istenen aile %s · alias 0"
          % (len(kayitli), len(diskte), ",".join(sorted({aile(k) for k in kayitli}))))
    return 0


sys.exit(main())
