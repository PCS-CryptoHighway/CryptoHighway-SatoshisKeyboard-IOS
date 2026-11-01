#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — acilis_perf_guard.py

Kum havuzu: repo ağacının ilgili dosyaları geçici bir kopyaya alınır, nöbet
o kopyada koşturulur; GERÇEK AĞACA DOKUNULMAZ. Her mutasyon kendi yasasını
kırmalı (çıkış 1 + yasa kodu çıktıda).

⚠ Bu dosya nöbet DEĞİLDİR (kuyruk `_kod = main()`).
"""
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("acilis_perf_guard.py")
DOSYALAR = [
    "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift",
    "scripts/acilis-olc.sh",
    "scripts/acilis-trace-oku.py",
]
GR, OLC, OKU = DOSYALAR

MUTASYONLAR = [
    ("M1 grafik gövdeye geri döner (body TradingChart kurar)", "Y1", GR,
     "        grafik\n            .frame(height: normalize(240))",
     "        TradingChart(candles: mumlar, symbol: sembol, interval: \"1m\",\n"
     "                     tintHex: SKTemaHex.veri, fiyatCizgileri: cizgiler)\n"
     "            .frame(height: normalize(240))"),
    ("M2 koşul düşer (grafik hep kurulur)", "Y1", GR,
     "    @ViewBuilder private var grafik: some View {\n        if grafikHazir {",
     "    @ViewBuilder private var grafik: some View {\n        if true {"),
    ("M3 bayrak true doğar", "Y2", GR,
     "@State private var grafikHazir = false", "@State private var grafikHazir = true"),
    ("M4 aynı turda true (async düşer)", "Y2", GR,
     "DispatchQueue.main.async { grafikHazir = true }", "grafikHazir = true"),
    ("M5 kalıp onAppear dışına çıkar", "Y2", GR,
     "            .onAppear {\n                gorunur = true\n                if !grafikHazir { DispatchQueue.main.async { grafikHazir = true } }\n            }",
     "            .onAppear { gorunur = true }\n            .task { DispatchQueue.main.async { grafikHazir = true } }"),
    ("M6 yer tutucu yüksekliği değişir", "Y3", GR,
     "        grafik\n            .frame(height: normalize(240))",
     "        grafik\n            .frame(height: normalize(200))"),
    ("M7 yer tutucu piksel çizer", "Y4", GR,
     "            Color.clear\n", "            ProgressView()\n"),
    ("M8 ölçüm betiği alarm'sız koşar", "Y5", OLC,
     "perl -e 'alarm shift; exec @ARGV' $((SURE + 60)) \\\n    ", ""),
    ("M9 okuyucu hangs tablosunu bırakır", "Y5", OKU,
     '"potential-hangs"', '"potential-hang-list"'),
]


def kum_havuzu(kok: Path):
    """Nöbetin beklediği göreli yerleşimi geçici kökte kurar."""
    for d in DOSYALAR:
        hedef = kok / d
        hedef.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / d, hedef)
    nobet = kok / "tools" / "perf" / NOBET.name
    nobet.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(NOBET, nobet)
    return nobet


def kos(nobet: Path, kok: Path):
    r = subprocess.run([sys.executable, str(nobet)], capture_output=True, text=True, cwd=kok)
    return r.returncode, r.stdout + r.stderr


def main():
    gercek_once = {d: (KOK / d).read_bytes() for d in DOSYALAR}
    with tempfile.TemporaryDirectory(prefix="acilis-perf-mut-") as tmp:
        kok = Path(tmp)
        nobet = kum_havuzu(kok)
        rc, cikti = kos(nobet, kok)
        if rc != 0:
            print("🔴 KONTROL: nöbet mutasyonsuz kopyada yeşil değil —\n" + cikti)
            return 1
        gecen = 0
        for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
            p = kok / dosya
            metin = p.read_text(encoding="utf-8")
            if eski not in metin:
                print("🔴 %s: bozulacak metin kaynakta YOK — sınav bayat." % ad)
                continue
            p.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos(nobet, kok)
            p.write_text(metin, encoding="utf-8")
            if rc == 1 and (yasa + " ") in cikti:
                gecen += 1
                print("✅ %s → KIRMIZI (%s)" % (ad, yasa))
            else:
                print("🔴 %s → nöbet %s yasasını YAKALAMADI (rc=%d)\n%s" % (ad, yasa, rc, cikti))
        # Vakum: dosya yoksa kırmızı.
        (kok / GR).unlink()
        rc, cikti = kos(nobet, kok)
        vakum = rc == 1 and "Y0" in cikti
        print("%s V1 dosya yok → %s" % ("✅" if vakum else "🔴", "KIRMIZI (Y0)" if vakum else "yeşil kaldı"))
        shutil.copy2(KOK / GR, kok / GR)
        rc, _ = kos(nobet, kok)
    gercek_sonra = {d: (KOK / d).read_bytes() for d in DOSYALAR}
    dokunulmadi = gercek_once == gercek_sonra
    print("── %d/%d mutasyon kırmızı · vakum %s · geri yüklemede nöbet %s · gerçek ağaç %s"
          % (gecen, len(MUTASYONLAR), "✅" if vakum else "🔴",
             "YEŞİL" if rc == 0 else "KIRMIZI", "dokunulmadı ✅" if dokunulmadi else "DEĞİŞTİ 🔴"))
    return 0 if gecen == len(MUTASYONLAR) and vakum and rc == 0 and dokunulmadi else 1


_kod = main()
sys.exit(_kod)
