#!/usr/bin/env python3
"""X321 · Y2 PİYASA ŞERİDİ — mutasyon koşusu (2026-11-16) · tools/numbers/x321_piyasa_serit_guard.py

Üç kaynağın GEÇİCİ kopyası bozulur; nöbet `SK_X321P_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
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
NOBET = KOK / "tools/numbers/x321_piyasa_serit_guard.py"
M = "CryptoHighway/View/Main/Market/Market.swift"
B = "CryptoHighway/Components/Market/MarketChartSection.swift"
P = "CryptoHighway/View/Main/Pro/ProView.swift"
G = "CryptoHighway/Components/CryptoMarket/CandleStickGraph.swift"

MUTANTLAR = [
    ("M1 eski hâl: Piyasa boy vermez", M, "selectedTime: vm.selectedTime,\n                    yukseklik: piyasaGrafikBoyu,\n",
     "selectedTime: vm.selectedTime,\n", "S1"),
    ("M2 üst pay düşülmez", M, "piyasaGrafikTepesi - normalizeHeight(6)", "piyasaGrafikTepesi", "S1"),
    ("M3 alt sınır kalkar", M, "max(normalizeHeight(180), sigan)", "sigan", "S1"),
    # X420 (11-19): çapa pencere ölçümüne bağlandı — aynı kalıp dosyada dört kez geçiyor, ilk eşleşme başka bir ölçümdü (kaçıyordu).
    ("M4 şerit iki kez düşülür (11-16 ölçülen hata)", M, "{ $0.size.height } action: { h in\n            guard keyboard.height == 0 else { return }\n            guard abs(h - piyasaPencereBoyu)",
     "{ $0.size.height - $0.safeAreaInsets.bottom } action: { h in\n            guard keyboard.height == 0 else { return }\n            guard abs(h - piyasaPencereBoyu)", "S1"),
    ("M15 sekme başlığı düşülmez", M, "normalizeHeight(6) - piyasaSekmeBoyu", "normalizeHeight(6)", "S1"),
    ("M16 sekme boyu ölçülmez", M, "\n                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { h in\n"
     "                        guard piyasaSekmeBoyu == 0 else { return }   // X365: bir kez (yukarıdaki tepe notu)\n"
     "                        piyasaSekmeBoyu = h\n                    })",
     ")", "S1"),
    ("M5 klavyede donmaz", M, "            guard keyboard.height == 0 else { return }\n", "", "S1"),
    ("M6 tepe kaydırma koordinatında", M, "$0.frame(in: .named(Self.icerikAlani)).minY", "$0.frame(in: .scrollView).minY", "S1"),
    ("M7 koordinat kaydırmanın dışında", M, "            }\n            .coordinateSpace(.named(Self.icerikAlani))\n            .frame(minHeight:",
     "            }\n            .frame(minHeight: 1)\n        }\n        .coordinateSpace(.named(Self.icerikAlani))\n        .frame(minHeight:", "S1"),
    ("M8 bir hâl sabit 250", B, "Color.clear.frame(height: boy)", "Color.clear.frame(height: normalizeHeight(250))", "S2"),
    ("M9 bölüm boyu parametreyi yok sayar", B, "yukseklik ?? normalizeHeight(250)", "normalizeHeight(250)", "S2"),
    ("M12 çizim bölümün boyunu almaz", B, "interval: selectedTime,\n                    yukseklik: yukseklik\n",
     "interval: selectedTime\n", "S2"),
    ("M13 çizim sabit 260 (eski hâl)", G, ".frame(width: normalizeWidth(360), height: cizimBoyu)",
     ".frame(width: normalizeWidth(360), height: normalizeHeight(260))", "S2"),
    ("M14 çizim boyu parametreyi yok sayar", G, "yukseklik ?? normalizeHeight(260)", "normalizeHeight(260)", "S2"),
    ("M10 şerit zemini sökülür", M, "                            .background(Color.rdlDerinlik)\n", "", "O"),
    ("M11 ProView de küçülür", P, "MarketChartSection(", "MarketChartSection(yukseklik: 1, ", "O"),
    ("KONTROL yorum satırı", M, "    private var piyasaGrafikBoyu: CGFloat {\n",
     "    private var piyasaGrafikBoyu: CGFloat {\n        // kontrol\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X321P_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x321p-mut-") as d:
        kopya = Path(d)
        for f in (M, B, P, G):
            (kopya / f).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / f, kopya / f)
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


if __name__ == "__main__":
    raise SystemExit(main())
