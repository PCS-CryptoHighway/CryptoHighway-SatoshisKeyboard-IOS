#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — lwc_dikey_guard.py (sk-lwc-dikey, 2026-10-30)

Nöbetin DÖRT YASASINI birer ya da ikişer mutasyonla sınar. M1 ve M2 bulgunun
GERÇEK yeniden üretimidir (fd8e1f2c'de `handleScale` hiç yoktu = LWC
varsayılanı, eksen sürüklemesi açık).

  M1 L1 · `handleScale` ataması tümden söküldü (fd8e1f2c hâli)
  M2 L1 · `price: false` → `price: true`
  M3 L1 sökücü · atama YORUMA taşındı — yorum kod sayılırsa sahte yeşil
  M4 L1 · `price:` alanı düştü (yalnız `time: true` → LWC varsayılanı açık)
  M5 L2 · yeni ekran kendi LWC'sini kuruyor (CryptoView'e ikinci kurucu)
  M6 L3 · başka dosyada `applyOptions(… handleScale …)` yeniden açıyor
  M7 L3 · TradingChart içinde ikinci `handleScale` yazımı (applyOptions)
  M8 L4 · sağ fiyat ölçeği `autoScale: false`

Her mutasyon: kaynağı geçici değiştir → nöbeti koş → çıkış 1 + beklenen
yasanın satırı → `finally` içinde BAYT BAYT geri yaz. Sonunda nöbet yeşil,
`git status --porcelain` başlangıçtakiyle aynı.

⚠ Bu dosya nöbet DEĞİLDİR: kaynağı YAZAR, süite paralel giremez; koşucunun
  keşif deseni bilerek tek parça yazılmaz (emsal rozet_eksen_mutasyon).
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("lwc_dikey_guard.py")
KAYNAK = KOK / "CryptoHighway"

GRAFIK = KAYNAK / "NewComponents" / "Crypto" / "TradingChart.swift"
CRYPTO = KAYNAK / "View" / "Main" / "Terminal" / "CryptoView.swift"

ATAMA = ("        options.handleScale = .options(HandleScaleOptions(\n"
         "            axisPressedMouseMove: .options(AxisPressedMouseMoveOptions(time: true, price: false))\n"
         "        ))\n")
CRYPTO_CAPA = "import SwiftUI\n"

# (ad, beklenen yasa etiketi, dosya, eski, yeni)
MUTASYONLAR = [
    ("M1 L1 handleScale söküldü (fd8e1f2c)", "L1 EKSEN", GRAFIK, ATAMA, ""),
    ("M2 L1 price: true", "L1 EKSEN", GRAFIK,
     "AxisPressedMouseMoveOptions(time: true, price: false)",
     "AxisPressedMouseMoveOptions(time: true, price: true)"),
    ("M3 L1 sökücü: atama yoruma", "L1 EKSEN", GRAFIK, ATAMA,
     "".join("        // " + s.lstrip() + "\n" for s in ATAMA.splitlines())),
    ("M4 L1 price alanı düştü", "L1 EKSEN", GRAFIK,
     "AxisPressedMouseMoveOptions(time: true, price: false)",
     "AxisPressedMouseMoveOptions(time: true)"),
    ("M5 L2 ikinci LWC kurucusu", "L2 TEK KURUCU", CRYPTO, CRYPTO_CAPA,
     CRYPTO_CAPA + "import LightweightCharts\n"
     "private func _lwcIkinci() -> LightweightCharts { LightweightCharts(options: ChartOptions()) }\n"),
    ("M6 L3 başka dosyada handleScale", "L3 YENİDEN AÇAN", CRYPTO, CRYPTO_CAPA,
     CRYPTO_CAPA + "import LightweightCharts\n"
     "private func _lwcAc(_ c: LightweightCharts) { c.applyOptions(options: ChartOptions(handleScale: .enabled(true))) }\n"),
    ("M7 L3 TradingChart'ta ikinci yazım", "L3 YENİDEN AÇAN", GRAFIK,
     "            eksen = (hane, dil)\n",
     "            eksen = (hane, dil)\n"
     "            chartRef.applyOptions(options: LCChartOptions(handleScale: .enabled(true)))\n"),
    ("M8 L4 autoScale: false", "L4 OTOMATİK", GRAFIK,
     "            autoScale: true,\n            mode: .logarithmic,",
     "            autoScale: false,\n            mode: .logarithmic,"),
]


def git_durumu() -> str:
    return subprocess.run(["git", "status", "--porcelain"], cwd=KOK,
                          capture_output=True, text=True).stdout


def koş() -> tuple[int, str]:
    p = subprocess.run([sys.executable, str(NOBET)], cwd=KOK,
                       capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    git_once = git_durumu()
    asil = {m[2]: m[2].read_bytes() for m in MUTASYONLAR}
    satirlar, gecen = [], 0
    try:
        kod, cikti = koş()
        if kod != 0:
            print(f"🔴 ÖN KOŞUL — nöbet mutasyondan ÖNCE yeşil değil (çıkış {kod}).\n"
                  + cikti[:400])
            return 2
        for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
            metin = asil[dosya].decode("utf-8")
            if metin.count(eski) != 1:
                satirlar.append(f"🔴 {ad:38s} → İDDİA TUTMADI ({metin.count(eski)} eşleşme)")
                continue
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            try:
                kod, cikti = koş()
            finally:
                dosya.write_bytes(asil[dosya])
            ilk = next((s.strip() for s in cikti.splitlines() if yasa in s), "")
            if kod == 1 and ilk:
                gecen += 1
                satirlar.append(f"🟢 {ad:38s} → KIRMIZI  {ilk[:70]}")
            else:
                satirlar.append(f"🔴 {ad:38s} → NÖBET KÖR (çıkış {kod}, `{yasa}` yok)")
        kod, son = koş()
        satirlar.append(f"ⓘ  kapanış ölçümü{' ' * 24}→ {'🟢' if kod == 0 else '🔴'} "
                        f"{son.splitlines()[0] if son else ''}")
        if kod != 0:
            gecen = -1
    finally:
        for dosya, bayt in asil.items():
            if dosya.read_bytes() != bayt:
                dosya.write_bytes(bayt)

    geri = all(d.read_bytes() == b for d, b in asil.items())
    git_temiz = git_durumu() == git_once
    print("═══ MUTASYON KARNESİ — lwc_dikey_guard ═══\n")
    print("\n".join(satirlar))
    print(f"\n{max(gecen, 0)}/{len(MUTASYONLAR)} mutasyon kırmızı yaktı · "
          f"kaynak bayt bayt geri: {'✅' if geri else '🔴'} · "
          f"git status değişmedi: {'✅' if git_temiz else '🔴'}")
    return 0 if (gecen == len(MUTASYONLAR) and geri and git_temiz) else 1


# ⚠ Koşucunun keşif deseni bilerek tek parça yazılmaz: bu betik kaynağı
# YAZAR, paralel süite giremez. Emsal rozet_eksen_mutasyon.py.
# Elle koşum:  python3 tools/numbers/lwc_dikey_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
