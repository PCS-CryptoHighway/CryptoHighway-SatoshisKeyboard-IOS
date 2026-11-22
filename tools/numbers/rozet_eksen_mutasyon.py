#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — rozet_eksen_guard.py (sk-grafik-eksen, 2026-10-08)

Nöbetin ÜÇ YASASINI ve sökücüsünü birer mutasyonla sınar. M1 ve M5 kabul
turunun GERÇEK bulgularının (59799879 `tr/30`, `tr/04`) yeniden üretimidir.

  M1 R2 · market rozeti `skTekSatir()`siz (TR "● CANLI VERİ · SANAL $" kırılır)
  M2 R2 · üst satırdan `ViewThatFits` söküldü (tek düzen, sığmazsa kırılır)
  M3 R1 · Classic abonelik şeridi (`ribbon`) kapsülü tek satırdan çıktı
  M4 R1 sökücü · `skTekSatir()` YORUMA taşındı — yorum kod sayılırsa sahte yeşil
  M5 R3 · `fixRightEdge` kalktı (sağ uç etiketi fiyat ekseni altında kesilir)
  M6 R3 · `fixLeftEdge` false (sol uç "35:59" kesilir)

Her mutasyon: kaynağı geçici değiştir → nöbeti koş → çıkış 1 + beklenen
yasanın satırı → `finally` içinde BAYT BAYT geri yaz. Sonunda nöbet yeşil,
`git status --porcelain` başlangıçtakiyle aynı.

⚠ Bu dosya nöbet DEĞİLDİR: kaynağı YAZAR, süite paralel giremez; koşucunun
  keşif deseni bilerek tek parça yazılmaz (emsal metin_sigma_mutasyon).
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("rozet_eksen_guard.py")
KAYNAK = KOK / "CryptoHighway"

MARKET = KAYNAK / "NewComponents" / "Activity" / "CryptoMarketActivityCard.swift"
SERIT = KAYNAK / "View" / "Main" / "Purchase" / "PurchaseScreen.swift"
GRAFIK = KAYNAK / "NewComponents" / "Crypto" / "TradingChart.swift"

# (ad, beklenen yasa etiketi, dosya, eski, yeni)
MUTASYONLAR = [
    # #470: rozet artık küçülmeyen `skSatirSarar(dogalEn: true)` taşır; mutasyon onu söker.
    ("M1 R2 market rozeti tek satır sözleşmesiz", "R2 MARKET", MARKET,
     "            .rdlYazi(.satir)\n            .skSatirSarar(dogalEn: true)   // #470: rozet doğal eninde — küçülmez, kesilmez, sözcük bölünmez\n            .padding(.horizontal, normalizeWidth(6))\n",
     "            .rdlYazi(.satir)\n            .padding(.horizontal, normalizeWidth(6))\n"),
    ("M2 R2 ViewThatFits söküldü", "R2 MARKET", MARKET,
     "        ViewThatFits(in: .horizontal) {",
     "        Group {"),
    ("M3 R1 abonelik şeridi kapsülü", "R1 KAPSÜL", SERIT,
     "                    .offset(y: -normalizeHeight(9))\n                    .skTekSatir()\n",
     "                    .offset(y: -normalizeHeight(9))\n"),
    ("M4 R1 sökücü: skTekSatir() yoruma", "R1 KAPSÜL", SERIT,
     "                    .offset(y: -normalizeHeight(9))\n                    .skTekSatir()\n",
     "                    .offset(y: -normalizeHeight(9))\n                    // .skTekSatir()\n"),
    ("M5 R3 fixRightEdge kalktı", "R3 EKSEN", GRAFIK,
     "LCTimeScaleOpts(fixLeftEdge: true, fixRightEdge: true,",
     "LCTimeScaleOpts(fixLeftEdge: true,"),
    ("M6 R3 fixLeftEdge false", "R3 EKSEN", GRAFIK,
     "LCTimeScaleOpts(fixLeftEdge: true, fixRightEdge: true,",
     "LCTimeScaleOpts(fixLeftEdge: false, fixRightEdge: true,"),
    ("M7 R3 zaman aralığı kilidi kalktı (X267)", "R3 EKSEN", GRAFIK,
     "fixRightEdge: true, lockVisibleTimeRangeOnResize: true,",
     "fixRightEdge: true,"),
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
                        f"{son.splitlines()[-1] if son else ''}")
        if kod != 0:
            gecen = -1
    finally:
        for dosya, bayt in asil.items():
            if dosya.read_bytes() != bayt:
                dosya.write_bytes(bayt)

    geri = all(d.read_bytes() == b for d, b in asil.items())
    git_temiz = git_durumu() == git_once
    print("═══ MUTASYON KARNESİ — rozet_eksen_guard ═══\n")
    print("\n".join(satirlar))
    print(f"\n{max(gecen, 0)}/{len(MUTASYONLAR)} mutasyon kırmızı yaktı · "
          f"kaynak bayt bayt geri: {'✅' if geri else '🔴'} · "
          f"git status değişmedi: {'✅' if git_temiz else '🔴'}")
    return 0 if (gecen == len(MUTASYONLAR) and geri and git_temiz) else 1


# ⚠ Koşucunun keşif deseni bilerek tek parça yazılmaz: bu betik kaynağı
# YAZAR, paralel süite giremez. Emsal activity_kart_envanteri_mutasyon.py.
# Elle koşum:  python3 tools/numbers/metin_sigma_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
