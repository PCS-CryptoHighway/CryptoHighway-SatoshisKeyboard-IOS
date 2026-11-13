#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — Blok 578 (X148 + X150) nöbeti gerçekten görüyor mu

Her mutant bir kuralı bozar ya da ESKİ hâli (c5b8db01: `mumlar = yeni`, `min(son.closeTime, şimdi)`, iki yönlü kayıt)
geri getirir; `sk_train_grafik_578_guard` onunla ölmek zorundadır (çıkış 1). Davranış mutantı DERLENMELİ: «probe
derlenmedi» ile ölen mutant sayılmaz (ölçü değil, derleyici). İki dosyanın GEÇİCİ kopyası bozulur, nöbet
`SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ. (Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_train_grafik_578_guard.py"
GRA = "CryptoHighway/SK/Train/SKTrainGrafigi.swift"
TER = "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift"

MUTANTLAR = [
    # ── G · sarmalayıcı ──
    ("M1 eski hâl: dolu yanıt hep yazılır", GRA,
     "            if yukluAnahtar != anahtar { mumlar = yeni }\n",
     "            if !yeni.isEmpty || yukluAnahtar != anahtar { mumlar = yeni }\n            if false {}\n"),
    ("M2 aynı anahtarda birleştirme yok", GRA,
     "                mumlar = SKTrainGrafikSunum.gecmisBirlestir(yerel: mumlar.map(Self.sunumMumu), yeni: yeni.map(Self.sunumMumu),\n"
     "                                                            n: mumSayisi).map(Self.grafikMumu)\n",
     "                mumlar = yeni\n"),
    ("M3 eski hâl: son görülen oluşan mumdan + şimdi", GRA,
     "SKGrafikSonNokta.ortak.yaz(sembol, fiyat: g.fiyat, an: g.an)",
     "SKGrafikSonNokta.ortak.yaz(sembol, fiyat: yeni.last!.close, an: min(yeni.last!.closeTime, Date().timeIntervalSince1970))"),
    ("M3b son görülen tiki görmez", GRA, "SKTrainGrafikSunum.sonGorulen(tik: tik,", "SKTrainGrafikSunum.sonGorulen(tik: nil,"),
    ("M3c son görülen birleşik diziden (RN 573 M55)", GRA, "sonGorulen(tik: tik, mumlar: yeni.map(Self.sunumMumu),",
     "sonGorulen(tik: tik, mumlar: mumlar.map(Self.sunumMumu),"),
    ("M4 yeni aralıkta geçmiş yeniden istenmez", GRA,
     "            // Kapanan mum sunucunun kesin değerine otursun (hacim dahil).\n            uyandirma += 1\n", ""),
    # ── D · davranış ──
    ("M5 yerel yeni mum eklenmez", GRA, "        birlesik += ek\n", ""),
    ("M6 pencere kırpılmaz", GRA, "        return birlesik.count > n ? Array(birlesik.suffix(n)) : birlesik\n",
     "        return birlesik\n"),
    ("M7 bayat son mum birleşmez", GRA, "        if let y = yerel.last(where: { $0.acilis == sonYeni.acilis }) {",
     "        if let y = yerel.last(where: { $0.acilis == sonYeni.acilis }), false {"),
    ("M8 kapanış yanıtın (geri sıçrar)", GRA, "low: min(sonYeni.low, y.low), close: y.close,",
     "low: min(sonYeni.low, y.low), close: sonYeni.close,"),
    ("M9 fitil birleşmez", GRA, "high: max(sonYeni.high, y.high),", "high: sonYeni.high,"),
    ("M10 hacim yerelin", GRA, "hacim: max(sonYeni.hacim, y.hacim)", "hacim: y.hacim"),
    ("M10b hacim yanıtın (RN 573 M52)", GRA, "hacim: max(sonYeni.hacim, y.hacim)", "hacim: sonYeni.hacim"),
    ("M11 eşit açılış da ek sayılır", GRA, "let ek = yerel.filter { $0.acilis > sonYeni.acilis }",
     "let ek = yerel.filter { $0.acilis >= sonYeni.acilis }"),
    ("M12 güncel yanıt da birleşir", GRA, "        guard !ek.isEmpty else { return yeni }\n", ""),
    ("M13 oluşan mum kullanılır", GRA, "mumlar.dropLast().last(where: { $0.kapanis <= simdi })", "mumlar.last"),
    ("M13b yanıtın son mumu da kaynak (bayat önbellek)", GRA, "mumlar.dropLast().last(where:", "mumlar.last(where:"),
    ("M14 tik hep ezilir", GRA, "        return tik.an >= mum.an ? tik : mum\n", "        return mum\n"),
    ("M15 eşit anda mum", GRA, "        return tik.an >= mum.an ? tik : mum\n", "        return tik.an > mum.an ? tik : mum\n"),
    ("M15b kapanış anı = şimdi oluşan sayılır", GRA, "mumlar.dropLast().last(where: { $0.kapanis <= simdi })",
     "mumlar.dropLast().last(where: { $0.kapanis < simdi })"),
    ("M15c mum yokken tik düşer", GRA, "        guard let mum else { return tik }\n", "        guard let mum else { return nil }\n"),
    ("M15d perp mark spot kayda yazılır", GRA, "            if !kaynak.perp {\n                // X150", "            if true {\n                // X150"),
    # ── K · kayıt ──
    ("M16 eski hâl: kayıt iki yönlü", TER, "        if let eski = noktalar[sembol], an < eski.an { return }\n", ""),
    ("M17 kayıt ters yönlü", TER, "        if let eski = noktalar[sembol], an < eski.an { return }\n",
     "        if let eski = noktalar[sembol], an > eski.an { return }\n"),
]


def kos(td: Path) -> tuple[int, str]:
    env = {**os.environ, "SK_TRAIN_KOK": str(td)}
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env)
    return r.returncode, r.stdout


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        for rel in (GRA, TER):
            (td / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / rel, td / rel)
        r, _ = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, dosya, eski, yeni in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                print(f"🔴 {ad}: ÇAPA {asil.count(eski)} (1 olmalı)")
                kotu += 1
                continue
            try:
                p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
                r, cikti = kos(td)
            finally:
                p.write_text(asil, encoding="utf-8")
            if "probe derlenmedi" in cikti:
                print(f"🔴 {ad}: mutant DERLENMEDİ (ölü sayılmaz)")
                kotu += 1
                continue
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
