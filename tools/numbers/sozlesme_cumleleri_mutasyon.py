#!/usr/bin/env python3
"""
SÖZLEŞME CÜMLELERİ — mutasyon koşusu (anayasa 'sıralama satılmaz' kuralı · anayasa 'sözleşme TR + coachmark dışı' kuralı, 2026-09-10) · tools/numbers/sozlesme_cumleleri_guard.py

  MS1 · TR `trade.leverage.contract` satırı silinir                  → Y1
  MS2 · TR `vip.guardrail` değeri EN ile aynı yapılır (çeviri yok)    → Y1
  MS3 · VIPStatusView'daki `vip.guardrail` çağrısı yorum olur          → Y2
  MS4 · LongShortSheet'teki `trade.leverage.contract` çağrısı silinir  → Y2
  KONTROL · LeaderBoardListView'da yorum değişir                       → YEŞİL
Yedek DİSKTE (`.orijinal`); SHA karşılaştırması. Kaynağı DEĞİŞTİRİR — nobetler.sh ile eşzamanlı koşulmaz.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
TR = IOS / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
VIP = IOS / "CryptoHighway/View/Main/VIP/VIPStatusView.swift"
LSS = IOS / "CryptoHighway/NewComponents/Terminal/LongShortSheet/LongShortSheet.swift"
LBL = IOS / "CryptoHighway/Components/LeaderBoard/LeaderBoardListView.swift"
NOBET = IOS / "tools/numbers/sozlesme_cumleleri_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-sozlesme-cumleleri"
YEDEK.mkdir(parents=True, exist_ok=True)
HEDEF = {p: YEDEK / (p.name + ".orijinal") for p in (TR, VIP, LSS, LBL)}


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
    print("M0 (temiz)                                          exit=%d  %s" % (kod, cikti.splitlines()[0][:100]))
    if kod != 0:
        print("🔴 M0 yeşil değil"); print(cikti); return 1
    sonuc = []

    def adim(ad, imza, uygula):
        geri(); uygula()
        kod, cikti = nobet(); geri()
        bekle = 0 if imza is None else 1
        ok = kod == bekle and (imza is None or imza in cikti)
        print("%s %-52s exit=%d (beklenen %d)" % ("✅" if ok else "🔴", ad, kod, bekle))
        for l in cikti.splitlines():
            if l.strip().startswith("✕") or l.startswith("🔴"):
                print("      " + l.strip()[:150])
        sonuc.append(ok)

    adim("MS1 · TR leverage.contract silinir", "Y1", lambda: degis(
        TR, '"trade.leverage.contract" = "Pozisyon açmak için Crypto yuvasına bir Keyboard kuşan. Kaldıraç = Keyboard seviyesi + 1 (seviye 0 = 1x).";\n', ""))
    adim("MS2 · TR vip.guardrail = EN", "Y1", lambda: degis(
        TR, '"vip.guardrail" = "VIP kozmetik ve konfordur',
        '"vip.guardrail" = "VIP is cosmetic & comfort — never pay-to-win. Leaderboard scores are raw taps: earned in play, never bought.";\n"vip.guardrail.eski" = "VIP kozmetik ve konfordur'))
    adim("MS3 · VIPStatusView çağrısı yorum olur", "Y2", lambda: degis(
        VIP, '        Text(AppLocale.t("vip.guardrail"))', '        // Text(AppLocale.t("vip.guardrail"))\n        Text("")'))
    adim("MS4 · LongShortSheet leverage.contract çağrısı", "Y2", lambda: degis(
        LSS, '            Text(AppLocale.t("trade.leverage.contract"))', '            Text("")'))
    adim("KONTROL · LeaderBoardListView yorumu", None, lambda: degis(
        LBL, 'govde: AppLocale.t("leaderboard.self.unlisted.body")', 'govde: AppLocale.t("leaderboard.self.unlisted.body") // kontrol'))

    geri()
    kod, _ = nobet()
    ayni = all(sha(c) == ilk[c] for c in HEDEF)
    print("\nGERİ → M0 exit=%d · dört dosya bire bir: %s" % (kod, ayni))
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ Nöbet keşif deseni (exit çağrısı doğrudan main üstünde) TEK PARÇA yazılmaz —
#   yorumda bile: nobetler.sh metne bakar (odul_seridi emsali — yorum kodu taklit eder).
# Elle koşum:  python3 tools/numbers/sozlesme_cumleleri_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
