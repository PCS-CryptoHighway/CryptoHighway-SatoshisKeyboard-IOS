#!/usr/bin/env python3
"""
MUTASYON SINAVI — `x394_soz_guard.py` (Onay 293 kalem 3, 2026-11-17)

  M1 · TR `activity.market.openCount.none` söz önce «%@ AÇIK»            → H1
  M2 · TR `signal.xp.none` ayraçsız «XP %@»                              → H1
  M3 · EN `signal.xp.none` çevrilir «XP · %@»                            → H1
  M4 · Activity hapı sıfır dalı çıplak ZeroLaw sözüne döner              → H2
  M5 · Activity hapı sıfır dalı satır rolünü kaybeder                    → H2
  M6 · XP hapı eski «"\\(ZeroLaw.notYet) XP"» kalıbına döner              → H3 + H4
  M7 · başka dosyaya bitişik «"AÇIK \\(ZeroLaw.notYet)"» literali girer   → H4
  M8 · tarama deseni körleşir                                            → VAKUM
  KONTROL · ayraçlı kalıp «"\\(ZeroLaw.notYet) / \\(x)"» eklenir           → yeşil

Her mutasyon dosyayı GERÇEKTEN değiştirmeli; her koşudan sonra bayt bayt geri konur.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
U = KOK / "CryptoHighway"
NOBET = KOK / "tools/i18n/x394_soz_guard.py"
EN = U / "Localization/en.lproj/Localizable.strings"
TR = U / "Localization/tr.lproj/Localizable.strings"
KART = U / "NewComponents/Activity/CryptoMarketActivityCard.swift"
SERIT = U / "Components/Signal/SignalStreakBar.swift"
DC = U / "View/Main/DailyChallenge/DailyChallengeView.swift"
KORUNAN = [NOBET, EN, TR, KART, SERIT, DC]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK), timeout=120)
    return r.returncode, (r.stdout + r.stderr)


def degis(p, eski, yeni):
    t = p.read_text(encoding="utf-8")
    assert t.count(eski) == 1, f"çıpa tek değil ({p.name}): {eski[:60]}"
    p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")


MUT = [
    ("M1 TR söz önce", TR, '"activity.market.openCount.none" = "AÇIK · %@";',
     '"activity.market.openCount.none" = "%@ AÇIK";', "H1"),
    ("M2 TR ayraçsız XP", TR, '"signal.xp.none" = "XP · %@";', '"signal.xp.none" = "XP %@";', "H1"),
    ("M3 EN çevrilir", EN, '"signal.xp.none" = "%@ XP";', '"signal.xp.none" = "XP · %@";', "H1"),
    ("M4 Activity çıplak söz", KART,
     'Text(AppLocale.t("activity.market.openCount.none", ZeroLaw.notYet))',
     'Text(ZeroLaw.notYet)', "H2"),
    ("M5 Activity satır rolü yok", KART,
     'Text(AppLocale.t("activity.market.openCount.none", ZeroLaw.notYet))\n'
     '                    .foregroundStyle(Color.rdlMetin.opacity(0.5))\n'
     '                    .rdlYazi(.satir)',
     'Text(AppLocale.t("activity.market.openCount.none", ZeroLaw.notYet))\n'
     '                    .foregroundStyle(Color.rdlMetin)\n'
     '                    .rdlYazi(.satir)', "H2"),
    ("M6 XP eski kalıp", SERIT, 'AppLocale.t("signal.xp.none", ZeroLaw.notYet))',
     '"\\(ZeroLaw.notYet) XP")', "H3"),
    ("M7 bitişik literal", DC, ': "\\(ZeroLaw.notYet) / \\(s.targetChain)")',
     ': "AÇIK \\(ZeroLaw.notYet)")', "H4"),
    ("M8 vakum", NOBET, 'if "ZeroLaw.notYet" not in metin:', 'if "ZeroLaw.ASLA" not in metin:', "VAKUM"),
]


def main():
    yedek = {p: p.read_bytes() for p in KORUNAN}

    def geri():
        for p, b in yedek.items():
            p.write_bytes(b)

    sonuc = []
    try:
        rc, cikti = kos()
        print(f"TABAN rc={rc} {'🟢' if rc == 0 else '🔴 taban kırmızı — mutasyon anlamsız'}")
        if rc != 0:
            print(cikti)
            return 1
        for ad, p, eski, yeni, iz in MUT:
            once = p.read_bytes()
            degis(p, eski, yeni)
            if p.read_bytes() == once:
                print(f"✕ {ad}: KOŞUCU HATASI — dosya değişmedi")
                sonuc.append(False)
                continue
            rc, cikti = kos()
            geri()
            yakaladi = rc != 0 and iz in cikti
            print(f"{'✓' if yakaladi else '✕'} {ad}: rc={rc} iz={iz} {'yakalandı' if yakaladi else 'KAÇTI'}")
            sonuc.append(yakaladi)
        degis(DC, ': "\\(ZeroLaw.notYet) / \\(s.targetChain)")', ': "\\(ZeroLaw.notYet) — \\(s.targetChain)")')
        rc, _ = kos()
        geri()
        print(f"{'✓' if rc == 0 else '✕'} KONTROL ayraçlı kalıp: rc={rc} {'yeşil kaldı' if rc == 0 else 'YANLIŞ ALARM'}")
        sonuc.append(rc == 0)
    finally:
        geri()
    print(f"{'✅' if all(sonuc) else '🔴'} X394 SÖZ MUTASYON {sum(sonuc)}/{len(sonuc)}")
    return 0 if all(sonuc) else 1


if __name__ == "__main__":
    raise SystemExit(main())
