#!/usr/bin/env python3
"""X321 · Y1 GRAFİK İSTEK KİMLİĞİ — mutasyon koşusu (2026-11-16) · tools/numbers/x321_grafik_istek_guard.py

Üç kaynağın GEÇİCİ kopyası bozulur; nöbet `SK_X321G_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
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
NOBET = KOK / "tools/numbers/x321_grafik_istek_guard.py"
V = "CryptoHighway/ViewModel/MarketViewModel.swift"
C = "CryptoHighway/View/Main/Terminal/CryptoView.swift"
B = "CryptoHighway/Components/Market/MarketChartSection.swift"

DEGER = "                guard self.grafikIstekNo == istekNo else { return }\n"
BITIS = "                guard let self, self.grafikIstekNo == istekNo else { return }\n                self.isLoading = false\n"

MUTANTLAR = [
    ("M1 eski hâl: değer kapanışı kimliğe bakmaz", V, DEGER, "", "S"),
    ("M2 bitiş eski isteği kesmez", V, BITIS, "                self?.isLoading = false\n", "S"),
    ("M3 sayaç artmaz", V, "        grafikIstekNo += 1\n", "", "S"),
    ("M4 kimlik istekten sonra yakalanır", V, "        let istekNo = grafikIstekNo\n", "",
     "S"),
    ("M5 kimlik kontrolü mum yazımından sonra", V, DEGER, "", "S", "                self.candles = response.data.map { point in\n"),
    ("M6 sayaç yok", V, "    private var grafikIstekNo = 0\n", "    private var grafikIstekNo = 0 // x\n", "S"),
    ("M7 sembol koruması kalkar", V, "                guard self.symbol == cleanSymbol else { return }\n                // X272",
     "                // X272", "O"),
    ("M8 Pro çipi yeniden çekmez", C, ".onChange(of: selectedInterval) { _, _ in\n                    marketVM.start(",
     ".onChange(of: selectedInterval) { _, _ in\n                    marketVM.stop(); _ = (", "O"),
    ("M9 Piyasa task kimliği aralıksız", B, '.task(id: "\\(selectedSymbol)|\\(selectedTime)")',
     '.task(id: "\\(selectedSymbol)")', "O"),
    ("KONTROL yorum satırı", V, "        grafikIstekNo += 1\n", "        grafikIstekNo += 1\n        // kontrol\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X321G_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x321g-mut-") as d:
        kopya = Path(d)
        for f in (V, C, B):
            (kopya / f).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / f, kopya / f)
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen, *sonra in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if eski not in t or (sonra and sonra[0] not in t):
                print(f"🔴 {ad}: çapa yok ({dosya})")
                continue
            m = t.replace(eski, yeni, 1)
            if sonra:  # taşıma: silinen satır `sonra` çapasının ARKASINA konur
                m = m.replace(sonra[0], sonra[0] + eski, 1)
            p.write_text(m, encoding="utf-8")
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


if __name__ == "__main__":
    raise SystemExit(main())
