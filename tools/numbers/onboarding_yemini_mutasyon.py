#!/usr/bin/env python3
"""
ONBOARDING YEMİNİ — mutasyon koşusu (2026-09-10) · tools/numbers/onboarding_yemini_guard.py

  MO1 · doctrineBand kilidi brandGold'a döner        → Y2
  MO2 · kilit glifi `lock.fill` kalkar                → Y1
  MO3 · Onboarding'e `grant(` çağrısı girer            → Y3
  MO4 · EN eyebrow'dan EARN düşer                      → Y4
  KONTROL · Onboarding'de yorum değişir                → YEŞİL
Yedek DİSKTE (`.orijinal`); SHA karşılaştırması. Kaynağı DEĞİŞTİRİR — nobetler.sh ile eşzamanlı koşulmaz.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
ONB = IOS / "CryptoHighway/View/Onboarding/Onboarding.swift"
EN = IOS / "CryptoHighway/Localization/en.lproj/Localizable.strings"
NOBET = IOS / "tools/numbers/onboarding_yemini_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-onboarding-yemini"
YEDEK.mkdir(parents=True, exist_ok=True)
HEDEF = {ONB: YEDEK / "Onboarding.swift.orijinal", EN: YEDEK / "en.strings.orijinal"}


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def geri():
    for c, y in HEDEF.items():
        shutil.copyfile(y, c)


def nobet():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def degis(p, eski, yeni):
    s = p.read_text(encoding="utf-8")
    assert s.count(eski) >= 1, "çıpa %s: %r" % (p.name, eski[:60])
    p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


def main():
    for c, y in HEDEF.items():
        shutil.copyfile(c, y)
    ilk = {c: sha(c) for c in HEDEF}
    kod, cikti = nobet()
    print("M0 (temiz)                                      exit=%d  %s" % (kod, cikti.splitlines()[0][:100]))
    if kod != 0:
        print("🔴 M0 yeşil değil"); print(cikti); return 1
    sonuc = []

    def adim(ad, imza, uygula):
        geri(); uygula()
        kod, cikti = nobet(); geri()
        bekle = 0 if imza is None else 1
        ok = kod == bekle and (imza is None or imza in cikti)
        print("%s %-48s exit=%d (beklenen %d)" % ("✅" if ok else "🔴", ad, kod, bekle))
        for l in cikti.splitlines():
            if l.strip().startswith("✕") or l.startswith("🔴"):
                print("      " + l.strip()[:150])
        sonuc.append(ok)

    adim("MO1 · kilit brandGold", "Y2", lambda: degis(
        ONB, '                .foregroundStyle(set.accent.opacity(0.75))\n            .padding(.horizontal, normalizeWidth(8))',
        '                .foregroundStyle(Color.brandGold.opacity(0.75))\n            .padding(.horizontal, normalizeWidth(8))'))
    adim("MO2 · lock.fill kalkar", "Y1", lambda: degis(
        ONB, 'Image(systemName: "lock.fill")\n                .font(.system(size: normalize(8)))\n                .accessibilityLabel(AppLocale.t("onboarding.s4.locked.a11y"))',
        'Image(systemName: "circle")\n                .font(.system(size: normalize(8)))'))
    adim("MO3 · grant( çağrısı", "Y3", lambda: degis(
        ONB, "struct Onboarding: View {", "struct Onboarding: View {\n    private func mut() { UserStore.grant(gold: 100) }"))
    adim("MO4 · EN eyebrow EARN düşer", "Y4", lambda: degis(
        EN, '"onboarding.s4.eyebrow" = "THREE PATHS · EARN ONE";', '"onboarding.s4.eyebrow" = "THREE PATHS · PICK ONE";'))
    adim("KONTROL · yorum değişir", None, lambda: degis(
        ONB, "// 🔴 `Text(\"EARN\")` SİLİNDİ (2026-08-21, envanter [150]).", "// 🔴 `Text(\"EARN\")` SILINDI (2026-08-21, envanter [150]) (kontrol)."))

    geri()
    kod, _ = nobet()
    ayni = all(sha(c) == ilk[c] for c in HEDEF)
    print("\nGERİ → M0 exit=%d · iki dosya bire bir: %s" % (kod, ayni))
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ Nöbet keşif deseni (exit çağrısı doğrudan main üstünde) TEK PARÇA yazılmaz —
#   yorumda bile: nobetler.sh metne bakar (odul_seridi emsali — yorum kodu taklit eder).
# Elle koşum:  python3 tools/numbers/onboarding_yemini_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
