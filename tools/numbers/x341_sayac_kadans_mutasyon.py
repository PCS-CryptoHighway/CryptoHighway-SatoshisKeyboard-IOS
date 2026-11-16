"""X341 SAYAÇ KADANSI — mutasyon koşusu (2026-11-16) · tools/numbers/x341_sayac_kadans_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X341_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x341_sayac_kadans_guard.py"
KADANS = "CryptoHighway/Utils/CountdownCadence.swift"
ETIKET = "CryptoHighway/Components/Common/TimeWindowLabel.swift"
GUNLUK = "CryptoHighway/View/Main/DailyChallenge/DailyChallengeView.swift"
REJIM = "CryptoHighway/SK/Train/Kalip/SKKalipRejim.swift"
P09 = "CryptoHighway/SK/Train/SKP09Parcalari.swift"

MUTANTLAR = [
    ("M1 step çözünürlüğü yok sayıyor (kök geri)", KADANS, "        return min(adim, max(fine, cozunurluk))", "        return adim", "S"),
    ("M2 varsayılan çözünürlük dakika", KADANS, "var cozunurluk: TimeInterval = CountdownCadence.fine",
     "var cozunurluk: TimeInterval = CountdownCadence.coarse", "Ç"),
    ("M3 takvim çözünürlüğü kaybediyor (literal yerinde)", KADANS, "        let cozunurluk = self.cozunurluk\n",
     "        let cozunurluk = CountdownCadence.coarse\n", "S"),
    ("M4 TimeWindowLabel her biçimde kaba", ETIKET, "cozunurluk: format == .ledger ? CountdownCadence.coarse : CountdownCadence.fine",
     "cozunurluk: CountdownCadence.coarse", "Ç"),
    ("M5 Günlük Operasyon sayacı açıkça kaba", GUNLUK, "TimelineView(.countdown(deadline: resetDeadline)) { _ in",
     "TimelineView(.countdown(deadline: resetDeadline, cozunurluk: CountdownCadence.coarse)) { _ in", "Ç"),
    ("M6 P09 SPACE sayacı yine kurulumda donan kadans", REJIM,
     "TimelineView(CountdownSchedule(deadline: Date(timeIntervalSince1970: hedef / 1_000))) { t in",
     "TimelineView(.periodic(from: .now, by: CountdownCadence.interval(remaining: (hedef / 1_000) - Date().timeIntervalSince1970))) { t in", "P"),
    ("M7 izinli P09 satırı kapandı ama izin duruyor", P09,
     "TimelineView(.periodic(from: .now, by: CountdownCadence.interval(remaining: (okuma.winStart / 1_000) - Date().timeIntervalSince1970))) { t in",
     "TimelineView(CountdownSchedule(deadline: Date(timeIntervalSince1970: okuma.winStart / 1_000))) { t in", "P"),
    ("KONTROL yorum satırı", KADANS, "enum CountdownCadence {", "// kontrol\nenum CountdownCadence {", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X341_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x341-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf", "*.mp3", "*.wav", "*.m4a", "*.mp4", "*.strings", "*.stringsdict"))
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if eski not in t:
                print(f"🔴 {ad}: çapa yok ({dosya})")
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            if beklenen is None:
                ok = k == 0
            else:
                ok = k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines())
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


raise SystemExit(main())
