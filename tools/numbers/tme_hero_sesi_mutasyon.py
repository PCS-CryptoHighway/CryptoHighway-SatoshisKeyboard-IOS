#!/usr/bin/env python3
"""
TME HERO SESİ — mutasyon koşusu (anayasa 'VoiceOver hero' kuralı, 2026-09-10) · tools/numbers/tme_hero_sesi_guard.py

  MT1 · `voiceLine` borç olgusunu okumaz (borç satırı silinir)         → Y2
  MT2 · TR `tme.voice.closes` satırı silinir                            → Y3
  MT3 · karttan `.accessibilityLabel(TrueMind.voiceLine(h))` kalkar    → Y1
  MT4 · ATTACK düğmesi hero a11y grubunun içine alınır                  → Y4
  KONTROL · TrueMindCard'da yorum değişir                               → YEŞİL
Yedek DİSKTE (`.orijinal`); SHA karşılaştırması. Kaynağı DEĞİŞTİRİR — nobetler.sh ile eşzamanlı koşulmaz.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
CARD = IOS / "CryptoHighway/Components/TrueMind/TrueMindCard.swift"
MODEL = IOS / "CryptoHighway/Model/TrueMind.swift"
TR = IOS / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
NOBET = IOS / "tools/numbers/tme_hero_sesi_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-tme-hero-sesi"
YEDEK.mkdir(parents=True, exist_ok=True)
HEDEF = {CARD: YEDEK / "TrueMindCard.swift.orijinal", MODEL: YEDEK / "TrueMind.swift.orijinal", TR: YEDEK / "tr.strings.orijinal"}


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
    print("M0 (temiz)                                       exit=%d  %s" % (kod, cikti.splitlines()[0][:100]))
    if kod != 0:
        print("🔴 M0 yeşil değil"); print(cikti); return 1
    sonuc = []

    def adim(ad, imza, uygula):
        geri(); uygula()
        kod, cikti = nobet(); geri()
        bekle = 0 if imza is None else 1
        ok = kod == bekle and (imza is None or imza in cikti)
        print("%s %-50s exit=%d (beklenen %d)" % ("✅" if ok else "🔴", ad, kod, bekle))
        for l in cikti.splitlines():
            if l.strip().startswith("✕") or l.startswith("🔴"):
                print("      " + l.strip()[:150])
        sonuc.append(ok)

    adim("MT1 · voiceLine borcu okumaz", "Y2", lambda: degis(
        MODEL, "        let borc = showsCount(h.debt.amount)\n            ? AppLocale.t(\"tme.voice.debt\", h.debt.amount)\n            : AppLocale.t(\"tme.voice.noDebt\")\n",
        "        let borc = AppLocale.t(\"tme.voice.noDebt\")\n"))
    adim("MT2 · TR tme.voice.closes silinir", "Y3", lambda: degis(TR, '"tme.voice.closes" = "gün %@ saatinde kapanır";\n', ""))
    adim("MT3 · accessibilityLabel kalkar", "Y1", lambda: degis(
        CARD, "                .accessibilityElement(children: .ignore)\n                .accessibilityLabel(TrueMind.voiceLine(h))\n", ""))
    adim("MT4 · ATTACK hero grubuna gömülür", "Y4", lambda: degis(
        CARD, "                    borcSatiri(h)      // 0'da kendini gizler\n                }\n",
        "                    borcSatiri(h)      // 0'da kendini gizler\n                    attackButonu(h)\n                }\n"))
    adim("KONTROL · yorum değişir", None, lambda: degis(
        CARD, "// HERO TEK CÜMLE (anayasa 'VoiceOver hero' kuralı, 2026-09-10):", "// HERO TEK CUMLE (kontrol):"))

    geri()
    kod, _ = nobet()
    ayni = all(sha(c) == ilk[c] for c in HEDEF)
    print("\nGERİ → M0 exit=%d · üç dosya bire bir: %s" % (kod, ayni))
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ Nöbet keşif deseni (exit çağrısı doğrudan main üstünde) TEK PARÇA yazılmaz —
#   yorumda bile: nobetler.sh metne bakar (odul_seridi emsali — yorum kodu taklit eder).
# Elle koşum:  python3 tools/numbers/tme_hero_sesi_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
