#!/usr/bin/env python3
"""
ONBOARDING YEMİNİ NÖBETİ — yeminde grant yok, brandGold yok, kilit EARN mührüyle (anayasa onboarding kuralı, 2026-09-10)

═══ ÖLÇÜLEN DURUM ═══════════════════════════════════════════════════════════
`Onboarding.swift § doctrineBand`: doktrin hattı kilidi `Image(systemName:
"lock.fill")` + `onboarding.s4.locked.a11y` etiketiyle, rengi `set.accent`
(brandGold DEĞİL), grant/ödül çağrısı yok. `Text("EARN")` 2026-08-21'de
BİLEREK silindi (ham İngilizce + tekrar): EARN mührünü aynı sayfanın eyebrow'u
taşıyor — `onboarding.s4.eyebrow` = "THREE PATHS · EARN ONE" / "ÜÇ YOL ·
BİRİNİ KAZAN". 08-25 denetimi: kod doğru, KAPI YOK. Bu dosya o kapıdır.

═══ YASALAR ═════════════════════════════════════════════════════════════════
  Y1  `doctrineBand` gövdesinde `lock.fill` + `onboarding.s4.locked.a11y` VAR.
  Y2  `doctrineBand` gövdesinde `brandGold` YOK (kazanılmamış statüye yaldız yok).
  Y3  `Onboarding.swift` (yorumsuz) hiçbir grant/ödül çağrısı yapmaz:
      `grant(` · `deposit(` · `claimReward` · `applyMutation` · `addGold` → 0.
  Y4  EARN mührü iki dilde: `onboarding.s4.eyebrow` EN'de `EARN`, TR'de `KAZAN` taşır.
  VAKUM: dosya/gövde çözülemezse exit 2.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
ONB = KOK / "CryptoHighway/View/Onboarding/Onboarding.swift"
TABLOLAR = {
    "en": KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
STRINGS = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
GRANT = re.compile(r"\bgrant\(|\bdeposit\(|claimReward|applyMutation|addGold|awardP1x|grantP1x")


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


def deger(p: Path, anahtar: str):
    for satir in p.read_text(encoding="utf-8").splitlines():
        m = STRINGS.match(satir)
        if m and m.group(1) == anahtar:
            return m.group(2)
    return None


def main() -> int:
    if not ONB.exists():
        print("🔴 VAKUM: Onboarding.swift yok"); return 2
    kod = yorumsuz(ONB.read_text(encoding="utf-8"))
    band = govde(kod, "func doctrineBand(")
    if not band:
        print("🔴 VAKUM: `doctrineBand` gövdesi çözülemedi"); return 2
    ihlal = []
    if "lock.fill" not in band or "onboarding.s4.locked.a11y" not in band:
        ihlal.append("Y1 doktrin kilidi `lock.fill` + `onboarding.s4.locked.a11y` taşımıyor")
    if "brandGold" in band:
        ihlal.append("Y2 `doctrineBand` brandGold kullanıyor — kazanılmamış statüye yaldız")
    for m in GRANT.finditer(kod):
        ihlal.append("Y3 Onboarding grant/ödül çağrısı: `%s`" % m.group(0))
    en, tr = deger(TABLOLAR["en"], "onboarding.s4.eyebrow"), deger(TABLOLAR["tr"], "onboarding.s4.eyebrow")
    if not en or "EARN" not in en:
        ihlal.append("Y4 `onboarding.s4.eyebrow` EN 'EARN' taşımıyor")
    if not tr or "KAZAN" not in tr:
        ihlal.append("Y4 `onboarding.s4.eyebrow` TR 'KAZAN' taşımıyor")
    if ihlal:
        print("🔴 ONBOARDING YEMİNİ: %d ihlal" % len(ihlal))
        for s in ihlal:
            print("   ✕ %s" % s)
        return 1
    print("✅ ONBOARDING YEMİNİ TEMİZ — kilit lock.fill+a11y · brandGold 0 · grant çağrısı 0 · eyebrow EARN/KAZAN")
    return 0


sys.exit(main())
