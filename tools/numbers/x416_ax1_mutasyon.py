#!/usr/bin/env python3
"""X416 AX1 — mutasyon koşusu (2026-11-17) · tools/numbers/x416_ax1_guard.py

Nöbetin okuduğu dosyaların GEÇİCİ kopyası bozulur; nöbet `SK_X416_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI
(V1 için ÖLÇÜLEMEDİ) olmalı — çıktıda o yasa 🔴/⚪ basılmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ.
Karne: `x416_ax1_karnesi.txt`. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x416_ax1_guard.py"
UYG = KOK / "CryptoHighway"
SA = "View/Main/Terminal/SKKapatOnaySayfasi.swift"
CU = "View/Main/Profile/ProfileSubViews/Wallet.swift"
KA = "Components/Common/SKAsgariBoyKabi.swift"
DOSYALAR = [SA, CU, KA]

MUTANTLAR = [
    # O1 · onay sayfası
    ("M1 ViewThatFits yok (eski sıkışma)", SA,
     "        return ViewThatFits(in: .vertical) {\n            yigin\n            ScrollView(showsIndicators: false) { yigin }\n        }\n",
     "        return yigin\n", "O1"),
    ("M2 kaydırma dalı yok", SA,
     "            yigin\n            ScrollView(showsIndicators: false) { yigin }\n", "            yigin\n", "O1"),
    ("M3 dallar ters (L'de de kayar)", SA,
     "            yigin\n            ScrollView(showsIndicators: false) { yigin }\n",
     "            ScrollView(showsIndicators: false) { yigin }\n            yigin\n", "O1"),
    ("M4 açıklama tek satıra zorlanır", SA,
     "                Text(govde)\n", "                Text(govde)\n                    .lineLimit(1)\n", "O1"),
    ("M5 açıklama küçülür", SA,
     "                Text(govde)\n", "                Text(govde)\n                    .minimumScaleFactor(0.5)\n", "O1"),
    ("M6 üst boşluk yığın dışında", SA,
     "        .padding(.top, normalizeHeight(24))\n\n        return",
     "\n        return", "O1"),
    ("M7 yığın her zaman kayar (içinde ScrollView)", SA,
     "        let yigin = VStack(spacing: normalizeHeight(20)) {\n",
     "        let yigin = VStack(spacing: normalizeHeight(20)) {\n            ScrollView { EmptyView() }\n", "O1"),
    ("M8 açıklama satırı düşer (eksiltme)", SA,
     "            if let govde {\n                Text(govde)\n", "            if let govde {\n                Text(verbatim: govde)\n", "O1"),
    # C1 · cüzdan
    ("M9 kart sabit 240'a döner", CU,
     "        .modifier(SKAsgariBoy(boy: normalizeHeight(240)))\n", "        .frame(height: normalizeHeight(240))\n", "C1"),
    ("M10 kart asgarisiz (minHeight, L'de oynar)", CU,
     "        .modifier(SKAsgariBoy(boy: normalizeHeight(240)))\n", "        .frame(minHeight: normalizeHeight(240))\n", "C1"),
    ("M11 bakiye gövde çapasına döner", CU,
     ".font(.interOlcekli(normalize(32), relativeTo: .largeTitle, weight: .black))",
     ".font(.inter(normalize(32), weight: .black))", "C1"),
    ("M12 bakiye yanlış çapa (.body)", CU,
     ".font(.interOlcekli(normalize(32), relativeTo: .largeTitle, weight: .black))",
     ".font(.interOlcekli(normalize(32), relativeTo: .body, weight: .black))", "C1"),
    ("M13 sabit 240 ek olarak", CU,
     "        .modifier(SKAsgariBoy(boy: normalizeHeight(240)))\n",
     "        .modifier(SKAsgariBoy(boy: normalizeHeight(240)))\n        .frame(height: normalizeHeight(240))\n", "C1"),
    # C2 · kap
    ("M14 ideal önerilen boyla sorulur (yine sıkışır)", KA,
     "s.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil))", "s.sizeThatFits(proposal)", "C2"),
    ("M15 boy asgariye kilitli", KA, "height: max(boy, ideal.height)", "height: boy", "C2"),
    ("M16 çocuk ideal boyla yerleşir (Spacer dolmaz)", KA,
     "proposal: ProposedViewSize(width: bounds.width, height: bounds.height)",
     "proposal: ProposedViewSize(width: bounds.width, height: nil)", "C2"),
    ("M17 sarmalayıcı kabı kurmaz", KA, "SKAsgariBoyKabi(boy: boy) { content }", "content.frame(minHeight: boy)", "C2"),
    # V1
    ("M18 sayfa dosyası yok", SA, None, None, "V1"),
    ("M19 kap dosyası yok", KA, None, None, "V1"),
    ("M20 cüzdan kartı adı değişir", CU, "private var heroBalanceCard: some View {", "private var heroKart: some View {", "V1"),
]

KONTROLLER = [
    ("K1 açıklama yatay payı", SA, "                    .padding(.horizontal, normalizeWidth(32))\n            }\n",
     "                    .padding(.horizontal, normalizeWidth(30))\n            }\n"),
    ("K2 yorum satırında lineLimit", SA, "import SwiftUI\n", "import SwiftUI\n// Text(govde).lineLimit(1) yorumu sayılmaz\n"),
    ("K3 bakiye yatay nefesi", CU,
     "                .minimumScaleFactor(0.5)\n                // Görsel tur 2026-08",
     "                .minimumScaleFactor(0.55)\n                // Görsel tur 2026-08"),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X416_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=600)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    for d in DOSYALAR:
        q = hedef / "CryptoHighway" / d
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(UYG / d, q)


def bozul(kok: Path, dosya: str, eski, yeni) -> bool:
    p = kok / "CryptoHighway" / dosya
    if eski is None:
        p.unlink()
        return True
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    ok, toplam = 0, len(MUTANTLAR) + len(KONTROLLER) + 1
    satirlar = []

    def yaz(s: str) -> None:
        print(s, flush=True)
        satirlar.append(s)

    with tempfile.TemporaryDirectory(prefix="x416-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc, _ = kos(temiz)
        yaz(f"  {'✓' if rc == 0 else '✕'} K0 temiz kopya yeşil (rc={rc})")
        ok += rc == 0
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                yaz(f"  ✕ {ad}: çapa bulunamadı")
                shutil.rmtree(d, ignore_errors=True)
                continue
            rc, out = kos(d)
            istenen = 2 if beklenen == "V1" else 1
            isaret = ("⚪ " if beklenen == "V1" else "🔴 ") + beklenen
            tuttu = rc == istenen and isaret in out
            yaz(f"  {'✓' if tuttu else '✕'} {ad} → {beklenen} (rc={rc}, beklenen {istenen})")
            ok += tuttu
            shutil.rmtree(d, ignore_errors=True)
        for ad, dosya, eski, yeni in KONTROLLER:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                yaz(f"  ✕ {ad}: çapa bulunamadı")
                shutil.rmtree(d, ignore_errors=True)
                continue
            rc, _ = kos(d)
            yaz(f"  {'✓' if rc == 0 else '✕'} {ad} yeşil kalır (rc={rc})")
            ok += rc == 0
            shutil.rmtree(d, ignore_errors=True)
    yaz(f"x416_ax1 mutasyon: {ok}/{toplam}")
    (KOK / "tools/numbers/x416_ax1_karnesi.txt").write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
