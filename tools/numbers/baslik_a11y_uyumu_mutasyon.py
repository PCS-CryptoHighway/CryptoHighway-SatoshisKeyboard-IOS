#!/usr/bin/env python3
"""
BAŞLIK A11Y UYUMU — mutasyon koşusu (anayasa 'a11y etiketi ≠ görünen metin' kuralı, 2026-09-10) · tools/numbers/baslik_a11y_uyumu_guard.py

  MA1 · a11y etiketi iki dala geri döner (linking dalı kalkar)    → Y1
  MA2 · TR `a11y.header.linking` satırı silinir                   → Y2
  MA3 · göz DÖRDÜNCÜ bir hâl kazanır, kulak kazanmaz               → Y1
  KONTROL · HeaderView'da yorum değişir                            → YEŞİL
Yedek DİSKTE (`.orijinal`); SHA karşılaştırması. Kaynağı DEĞİŞTİRİR — nobetler.sh ile eşzamanlı koşulmaz.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
H = IOS / "CryptoHighway/NewComponents/Activity/HeaderView.swift"
TR = IOS / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
NOBET = IOS / "tools/numbers/baslik_a11y_uyumu_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-baslik-a11y"
YEDEK.mkdir(parents=True, exist_ok=True)
HEDEF = {H: YEDEK / "HeaderView.swift.orijinal", TR: YEDEK / "tr.strings.orijinal"}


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
    print("M0 (temiz)                                        exit=%d  %s" % (kod, cikti.splitlines()[0][:100]))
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

    adim("MA1 · a11y iki dala döner", "Y1", lambda: degis(
        H, '(online > 0 ? AppLocale.t("a11y.header.online", "\\(online)") : AppLocale.t("a11y.header.linking"))',
        'AppLocale.t("a11y.header.online", "\\(online)")'))
    adim("MA2 · TR a11y.header.linking silinir", "Y2", lambda: degis(TR, '"a11y.header.linking" = "eşleniyor";\n', ""))
    adim("MA3 · göz dördüncü hâl kazanır", "Y1", lambda: degis(
        H, ': AppLocale.t("activity.live.reconnecting")\n',
        ': (online < 0 ? AppLocale.t("activity.live.stale") : AppLocale.t("activity.live.reconnecting"))\n'))
    adim("KONTROL · yorum değişir", None, lambda: degis(
        H, "// 🔴 A11Y UYUMU (anayasa 'a11y etiketi ≠ görünen metin' kuralı, 2026-09-10) — N-08 İKİNCİ dalı kapatmış", "// 🔴 A11Y UYUMU (kontrol) — N-08 IKINCI dali kapatmis"))

    geri()
    kod, _ = nobet()
    ayni = all(sha(c) == ilk[c] for c in HEDEF)
    print("\nGERİ → M0 exit=%d · iki dosya bire bir: %s" % (kod, ayni))
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ Nöbet keşif deseni (exit çağrısı doğrudan main üstünde) TEK PARÇA yazılmaz —
#   yorumda bile: nobetler.sh metne bakar (odul_seridi emsali — yorum kodu taklit eder).
# Elle koşum:  python3 tools/numbers/baslik_a11y_uyumu_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
