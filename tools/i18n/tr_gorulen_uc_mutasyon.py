#!/usr/bin/env python3
"""
MUTASYON SINAVI — `tr_gorulen_uc_guard.py` (sk-k6-birlesim-6, 2026-10-08)

  M1 · TR `streak.hero.sub.days` yine "günlük Streak"              → S1 (StreakHub görüleni)
  M2 · TR `purchase.path.dayStreak` yine "GÜNLÜK STREAK"           → S1
  M3 · Leaderboard başlığı yine `Text(verbatim: "USERNAME")`       → L1
  M4 · TR `leaderboard.col.score` "PUAN" (puan yalnız points)       → L2
  M5 · SKAkisSatiri yine yatay kaydırma                            → A1
  M6 · `a11y.days.has` sayısız kalıba döner (istisna ölü)           → S3
  M7 · sayılı ölçü deseni körleşir                                 → VAKUM
  M8 · TR `a11y.noun.dayStreak` yine "günlük Streak" (sıfır cümlesi) → S4
  M9 · daysVoice sayılı dal adı okur (ölçü yerine)                  → S4
  M10 · Swift literaline "Günlük Streak" girer                      → S5
  M11 · EN `streak.hero.sub.days` yine "day streak" (Onay 293)       → S6
  M12 · EN `purchase.path.dayStreak` yine "DAY STREAK"               → S6
  M13 · EN `omegatsu.result.dailyStreakBonus` yine küçük              → S6
  M14 · EN `a11y.noun.dayStreak` yine "day streak"                   → S6
  M15 · EN `streak.hero.sub.days` "Daily Streak" (büyük saklanmaz)   → S6
  KONTROL · TR `ach.streak_3.desc` "3 günlük Streak sürdür." (sayılı) dokunulmaz → yeşil

Her mutasyon dosyayı GERÇEKTEN değiştirmeli; her koşudan sonra bayt bayt geri konur.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/i18n/tr_gorulen_uc_guard.py"
TR = KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
LB = KOK / "CryptoHighway/Components/LeaderBoard/LeaderBoardListView.swift"
AJAN = KOK / "CryptoHighway/SK/Terminal/SKAjanPaneli.swift"
ZL = KOK / "CryptoHighway/Extensions&Enums/ZeroLaw.swift"
KORUNAN = [NOBET, TR, EN, LB, AJAN, ZL]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK))
    return r.returncode, (r.stdout + r.stderr)


def degis(p, eski, yeni):
    t = p.read_text(encoding="utf-8")
    assert eski in t, f"çıpa yok ({p.name}): {eski[:60]}"
    p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")


MUT = [
    ("M1 hero günlük Streak", TR, '"streak.hero.sub.days" = "Daily Streak"', '"streak.hero.sub.days" = "günlük Streak"',
     "S1"),
    ("M2 yol GÜNLÜK STREAK", TR, '"purchase.path.dayStreak" = "DAILY STREAK"',
     '"purchase.path.dayStreak" = "GÜNLÜK STREAK"', "S1"),
    ("M3 verbatim USERNAME", LB, 'Text(AppLocale.t("leaderboard.col.username"))', 'Text(verbatim: "USERNAME")', "L1"),
    ("M4 SKOR → PUAN", TR, '"leaderboard.col.score" = "SKOR"', '"leaderboard.col.score" = "PUAN"', "L2"),
    ("M5 yatay kaydırma", AJAN, "SKAkisDuzeni(aralik: bosluk, satirAraligi: bosluk) { icerik() }",
     "ScrollView(.horizontal, showsIndicators: false) { HStack(spacing: bosluk) { icerik() } }", "A1"),
    ("M6 ölü istisna", TR, '"a11y.days.has" = "%1$d %2$@"', '"a11y.days.has" = "%2$@: %1$d"', "S3"),
    ("M8 a11y sıfır adı", TR, '"a11y.noun.dayStreak" = "Daily Streak"', '"a11y.noun.dayStreak" = "günlük Streak"', "S4"),
    ("M9 sayılı dal adı okur", ZL, 'AppLocale.t("a11y.days.has"), value, olcu)', 'AppLocale.t("a11y.days.has"), value, ad)',
     "S4"),
    ("M10 Swift literal", AJAN, "    private var kademe: SKKademe?",
     '    private let x = "Günlük Streak"\n    private var kademe: SKKademe?', "S5"),
    ("M11 EN hero day streak", EN, '"streak.hero.sub.days" = "DAILY STREAK"', '"streak.hero.sub.days" = "day streak"', "S6"),
    ("M12 EN yol DAY STREAK", EN, '"purchase.path.dayStreak" = "DAILY STREAK"', '"purchase.path.dayStreak" = "DAY STREAK"',
     "S6"),
    ("M13 EN omegatsu küçük", EN, '"omegatsu.result.dailyStreakBonus" = "Daily Streak bonus"',
     '"omegatsu.result.dailyStreakBonus" = "daily streak bonus"', "S6"),
    ("M14 EN a11y ad", EN, '"a11y.noun.dayStreak" = "Daily Streak"', '"a11y.noun.dayStreak" = "day streak"', "S6"),
    ("M15 EN hero küçük harfli ad", EN, '"streak.hero.sub.days" = "DAILY STREAK"',
     '"streak.hero.sub.days" = "Daily Streak"', "S6"),
    ("M7 vakum", NOBET, 'SAYILI = re.compile(r"(', 'SAYILI = re.compile(r"ASLA(', "VAKUM"),
]


def main():
    yedek = {p: p.read_bytes() for p in KORUNAN}

    def geri():
        for p, b in yedek.items():
            p.write_bytes(b)

    sonuc = []
    try:
        rc, _ = kos()
        print(f"TABAN rc={rc} {'🟢' if rc == 0 else '🔴 taban kırmızı — mutasyon anlamsız'}")
        if rc != 0:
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
        degis(TR, '"ach.streak_3.desc" = "3 günlük Streak sürdür."', '"ach.streak_3.desc" = "3 günlük Streak sürdür!"')
        rc, cikti = kos()
        geri()
        print(f"{'✓' if rc == 0 else '✕'} KONTROL sayılı ölçü: rc={rc} {'yeşil kaldı' if rc == 0 else 'YANLIŞ ALARM'}")
        sonuc.append(rc == 0)
    finally:
        geri()
    n = sum(sonuc)
    print(f"{'✅' if all(sonuc) else '🔴'} TR GÖRÜLEN ÜÇ MUTASYON {n}/{len(sonuc)}")
    return 0 if all(sonuc) else 1


if __name__ == "__main__":
    raise SystemExit(main())
