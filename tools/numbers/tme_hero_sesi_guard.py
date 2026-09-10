#!/usr/bin/env python3
"""
TME HERO SESİ NÖBETİ — VoiceOver durumu TEK CÜMLEDE duyar (anayasa 'VoiceOver hero' kuralı, 2026-09-10)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`TrueMindCard` hero'su (lig · kalan · pip · borç) dört ayrı görsel satırdı ve
HİÇBİR `accessibilityLabel` taşımıyordu: VoiceOver "TRUE MIND", "THE WANTING",
"18", "TO GO", "DEBT", "3" parçalarını ayrı ayrı okuyor, oyuncu durumu kendi
birleştiriyordu; kapanış saati hiç okunmuyordu. 08-25 denetimi kapıyı KAPISIZ
buldu (o gün yüzey de yoktu; F05 ile indi).

═══ YASALAR ═════════════════════════════════════════════════════════════════
  Y1  `TrueMindCard` hero grubunda `.accessibilityElement(children: .ignore)`
      + `.accessibilityLabel(TrueMind.voiceLine(` VAR (yorumsuz).
  Y2  `TrueMind.voiceLine` gövdesi BEŞ olguyu okur: `league` · `mindScore` ·
      `remaining` · `debt` · `localResetClock` — biri düşerse cümle eksik, kırmızı.
  Y3  `tme.voice.*` anahtarları EN ve TR'de VAR, boş değil, en az 8.
  Y4  ATTACK düğmesi hero grubunun DIŞINDA kalır (`attackButonu(h)` a11y
      grubunun kapanışından SONRA gelir) — düğme gömülmez.
  VAKUM: dosya yoksa / `voiceLine` çözülemezse exit 2.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
CARD = KOK / "CryptoHighway/Components/TrueMind/TrueMindCard.swift"
MODEL = KOK / "CryptoHighway/Model/TrueMind.swift"
TABLOLAR = {
    "en": KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
STRINGS = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
OLGULAR = ("league", "mindScore", "remaining", "debt", "localResetClock")


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def govde(kaynak: str, imza: str) -> str:
    i = kaynak.find(imza)
    if i < 0:
        return ""
    j = kaynak.find("{", i)
    d = 0
    for k in range(j, len(kaynak)):
        if kaynak[k] == "{":
            d += 1
        elif kaynak[k] == "}":
            d -= 1
            if d == 0:
                return kaynak[j:k + 1]
    return ""


def tablo(p: Path) -> dict:
    t = {}
    for satir in p.read_text(encoding="utf-8").splitlines():
        m = STRINGS.match(satir)
        if m:
            t[m.group(1)] = m.group(2)
    return t


def main() -> int:
    for p in (CARD, MODEL, *TABLOLAR.values()):
        if not p.exists():
            print("🔴 VAKUM: dosya yok — %s" % p.name); return 2
    kart = yorumsuz(CARD.read_text(encoding="utf-8"))
    model = yorumsuz(MODEL.read_text(encoding="utf-8"))
    vl = govde(model, "static func voiceLine(")
    if not vl:
        print("🔴 VAKUM: `TrueMind.voiceLine` çözülemedi"); return 2
    ihlal = []
    m = re.search(r"\.accessibilityElement\(children:\s*\.ignore\)\s*\.accessibilityLabel\(TrueMind\.voiceLine\(", kart)
    if not m:
        ihlal.append("Y1 hero grubunda `.accessibilityElement(children: .ignore)` + `.accessibilityLabel(TrueMind.voiceLine(` yok — VoiceOver parça parça okur")
    else:
        ab = kart.find("attackButonu(h)")
        if ab < 0 or ab < m.start():
            ihlal.append("Y4 ATTACK düğmesi hero a11y grubunun İÇİNDE/önünde — düğme gömülür ya da bulunamadı")
    for o in OLGULAR:
        if o not in vl:
            ihlal.append("Y2 `voiceLine` `%s` olgusunu okumuyor — cümle eksik" % o)
    t = {dil: tablo(p) for dil, p in TABLOLAR.items()}
    en_keys = sorted(k for k in t["en"] if k.startswith("tme.voice."))
    if len(en_keys) < 8:
        ihlal.append("Y3 EN `tme.voice.*` %d (< 8)" % len(en_keys))
    for k in en_keys:
        if not (t["tr"].get(k) or "").strip():
            ihlal.append("Y3 `%s` TR'de yok/boş" % k)
    if ihlal:
        print("🔴 TME HERO SESİ: %d ihlal" % len(ihlal))
        for s in ihlal:
            print("   ✕ %s" % s)
        return 1
    print("✅ TME HERO SESİ TEK CÜMLE — beş olgu (%s) · %d anahtar EN+TR · ATTACK ayrı öğe" % ("·".join(OLGULAR), len(en_keys)))
    return 0


sys.exit(main())
