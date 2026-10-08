#!/usr/bin/env python3
"""
MUTASYON SINAVI — `tr_tablo_adi_guard.py` (sk-tr-terim-buyuk, 2026-10-08)

  M1 · TR `lsa.board.title` yine "BUGÜNÜN LFK KURULU"           → T1 (orkestra bulgusu)
  M2 · TR `witness.period.daily` yine "GÜNLÜK TAHTA"           → T1
  M3 · TR `page.leaderboard` yine "Leaderboard"                → T1
  M4 · TR `sicil.line.rank` yine "SIRALAMA" (EN LEADERBOARD)   → T2
  M5 · istisna anahtarı EN tablodan silinir (ölü istisna)       → T3
  M6 · EN board deseni körleşir                                 → VAKUM
  KONTROL · Clash oyun alanı "Tahta okunuyor…" (istisna) dokunulmaz → yeşil

Her mutasyon dosyayı GERÇEKTEN değiştirmeli; her koşudan sonra bayt bayt geri konur.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/i18n/tr_tablo_adi_guard.py"
TR = KOK / "CryptoHighway/Localization/tr.lproj"
EN = KOK / "CryptoHighway/Localization/en.lproj"
LFK, LOC, SICIL = TR / "SKLfk.strings", TR / "Localizable.strings", TR / "Sicil.strings"
EN_LOC = EN / "Localizable.strings"
KORUNAN = [NOBET, LFK, LOC, SICIL, EN_LOC]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK))
    return r.returncode, (r.stdout + r.stderr)


def degis(p, eski, yeni):
    t = p.read_text(encoding="utf-8")
    assert eski in t, f"çıpa yok ({p.name}): {eski[:60]}"
    p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")


MUT = [
    ("M1 LFK KURULU", LFK, '"BUGÜNÜN LFK TABLOSU"', '"BUGÜNÜN LFK KURULU"', "lsa.board.title"),
    ("M2 GÜNLÜK TAHTA", LOC, '"witness.period.daily" = "GÜNLÜK TABLO"', '"witness.period.daily" = "GÜNLÜK TAHTA"',
     "witness.period.daily"),
    ("M3 Leaderboard", LOC, '"page.leaderboard" = "Liderlik Tablosu"', '"page.leaderboard" = "Leaderboard"',
     "page.leaderboard"),
    ("M4 SIRALAMA", SICIL, '"sicil.line.rank" = "LİDERLİK TABLOSU"', '"sicil.line.rank" = "SIRALAMA"', "T2"),
    ("M5 ölü istisna", EN_LOC, '"clash.match.loading" = "Reading the board…"', '"clash.match.loading" = "Reading…"',
     "T3"),
    ("M6 vakum", NOBET, 'EN_BOARD = re.compile(r"\\bboards?\\b', 'EN_BOARD = re.compile(r"\\bASLA_boards?\\b', "VAKUM"),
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
            ok = rc != 0 and iz in cikti
            sonuc.append(ok)
            print(f"{'✓' if ok else '✕'} {ad}: rc={rc} {'GÖRDÜ' if ok else 'KAÇTI'}")
            geri()
        rc, _ = kos()
        sonuc.append(rc == 0)
        print(f"{'✓' if rc == 0 else '✕'} KONTROL (istisna + geri konmuş ağaç): rc={rc}")
    finally:
        geri()
    print(f"MUTASYON {sum(sonuc)}/{len(sonuc)}")
    return 0 if all(sonuc) else 1


# ⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz
# (emsal: tools/numbers/odul_seridi_mutasyon.py kuyruğu).
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
