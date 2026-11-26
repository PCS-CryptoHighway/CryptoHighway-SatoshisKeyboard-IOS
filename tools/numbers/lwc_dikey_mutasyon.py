#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — lwc_dikey_guard.py (sk-lwc-dikey d1, 2026-10-30)

Nöbetin YEDİ YASASINI birer ya da birkaç mutasyonla sınar. M1 fd8e1f2c hâlinin
(handleScale yok = Train dahil her yerde eksen sürüklemesi açık), M2 ilk
düzeltmenin (her yerde kapalı = CH 1.3 eksiltmesi, denetim NOT 1) yeniden
üretimidir.

  M1  L1  · `handleScale` ataması tümden söküldü (fd8e1f2c)
  M2  L1  · `price: fiyatEkseniOlceklenir` → `price: false` (her yerde kapalı)
  M3  L1  · `price:` → `true` (Train da açık)
  M4  L1 sökücü · atama YORUMA taşındı
  M5  L1  · özelliğin varsayılanı `true` → `false` (CH 1.3 ekranları kapanır)
  M6  L1b · SKFiyatGrafigi köprüsü bayrağı TradingChart'a geçirmiyor
  M7  L6  · Train tp-sl-tur `SKTrainGrafigi(`e bayrak veriyor (Blok 544: sarmalayıcı hep kapalı)
  M8  L6  · `SKTrainGrafigi`nin `TradingChart(`ı `false` → `true`
  M9  L6  · Train sarmalayıcısı Train dışında çağrılıyor
  M10 L6  · SK Terminal bayrağı `false` veriyor (CH 1.3 eksiltmesi)
  M11 L6  · Arena düello bayrağı açıkça `true` (Train dışı bayrak vermez)
  M12 L2  · yeni ekran kendi LWC'sini kuruyor (CryptoView'e ikinci kurucu)
  M13 L3  · başka dosyada `applyOptions(… handleScale …)`
  M14 L3  · TradingChart içinde ikinci `handleScale` yazımı
  M15 L4  · sağ fiyat ölçeği `autoScale: false`
  M16 L5  · başka dosyada `PriceScaleOptions(autoScale: false)` kaçışı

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
SARMAL = KAYNAK / "SK" / "Terminal" / "SKFiyatGrafigi.swift"
CRYPTO = KAYNAK / "View" / "Main" / "Terminal" / "CryptoView.swift"
TPSL = KAYNAK / "SK" / "Train" / "Kalip" / "SKKalipTpSlTur.swift"
CAGRI = KAYNAK / "SK" / "Train" / "Kalip" / "SKKalipCagri.swift"
BOLGE = KAYNAK / "SK" / "Train" / "Kalip" / "SKKalipBolge.swift"
TRAIN_GRAFIK = KAYNAK / "SK" / "Train" / "SKTrainGrafigi.swift"
TERMINAL = KAYNAK / "SK" / "Terminal" / "SKTerminalKoku.swift"
DUELLO = KAYNAK / "SK" / "Arena" / "SKArenaDuelEkrani.swift"

ATAMA = ("        options.handleScale = .options(HandleScaleOptions(\n"
         "            axisPressedMouseMove: .options(AxisPressedMouseMoveOptions(time: true, price: fiyatEkseniOlceklenir))\n"
         "        ))\n")
FIYAT = "AxisPressedMouseMoveOptions(time: true, price: fiyatEkseniOlceklenir)"
CRYPTO_CAPA = "import SwiftUI\n"

# (ad, beklenen yasa etiketi, dosya, eski, yeni)
MUTASYONLAR = [
    ("M1 L1 handleScale söküldü (fd8e1f2c)", "L1 EKSEN", GRAFIK, ATAMA, ""),
    ("M2 L1 price: false (her yerde)", "L1 EKSEN", GRAFIK, FIYAT,
     "AxisPressedMouseMoveOptions(time: true, price: false)"),
    ("M3 L1 price: true (Train da açık)", "L1 EKSEN", GRAFIK, FIYAT,
     "AxisPressedMouseMoveOptions(time: true, price: true)"),
    ("M4 L1 sökücü: atama yoruma", "L1 EKSEN", GRAFIK, ATAMA,
     "".join("        // " + s.lstrip() + "\n" for s in ATAMA.splitlines())),
    ("M5 L1 varsayılan false", "L1 EKSEN", GRAFIK,
     "    var fiyatEkseniOlceklenir: Bool = true\n",
     "    var fiyatEkseniOlceklenir: Bool = false\n"),
    ("M6 L1b köprü geçirmiyor", "L1b KÖPRÜ", SARMAL,
     # #518: X231 (bb5be7753) köprü satırının ardına `seriTuru:` geldi (satır `)` değil `,` ile biter) → çapa bugünkü satır.
     "                         cevirici: cevirici,\n                         fiyatEkseniOlceklenir: fiyatEkseniOlceklenir,\n",
     "                         cevirici: cevirici,\n"),
    # Blok 544: Train kalıpları `SKTrainGrafigi(`e geçti — eski M7–M9 çapaları (SKFiyatGrafigi çağrısı) yok.
    ("M7 L6 tp-sl-tur sarmalayıcıya bayrak", "L6 TRAIN", TPSL,
     # 544-c: 546 çağrıyı `dikeyler: p05Dikeyleri)` satırıyla ikiye böldü — çapa kapanış satırı.
     "                               dikeyler: p05Dikeyleri)",
     "                               dikeyler: p05Dikeyleri, fiyatEkseniOlceklenir: false)"),
    ("M8 L6 SKTrainGrafigi false → true", "L6 TRAIN", TRAIN_GRAFIK,
     "fiyatEkseniOlceklenir: false,", "fiyatEkseniOlceklenir: true,"),
    ("M9 L6 Train sarmalayıcısı Train dışında", "L6 TRAIN", TERMINAL,
     "import SwiftUI\n", "import SwiftUI\nprivate let _m9 = SKTrainGrafigi(sembol: \"BTC\", aralik: nil)\n"),
    ("M10 L6 Terminal false (eksiltme)", "L6 CH 1.3", TERMINAL,
     # #518: X231 (bb5be7753) Terminal çağrısı `kaynak: .mum)` ile kapanıyor → bayrak bildirim sırasıyla (kaynak'tan önce) eklenir.
     "pozisyonlar: servis.acikPozisyonlar),\n                                   kaynak: .mum)\n",
     "pozisyonlar: servis.acikPozisyonlar),\n                                   fiyatEkseniOlceklenir: false,\n                                   kaynak: .mum)\n"),
    ("M11 L6 Arena açıkça true", "L6 CH 1.3", DUELLO,
     "SKFiyatGrafigi(sembol: d.market, cizgiler: cizgiler(d))",
     "SKFiyatGrafigi(sembol: d.market, cizgiler: cizgiler(d), fiyatEkseniOlceklenir: true)"),
    ("M12 L2 ikinci LWC kurucusu", "L2 TEK KURUCU", CRYPTO, CRYPTO_CAPA,
     CRYPTO_CAPA + "import LightweightCharts\n"
     "private func _lwcIkinci() -> LightweightCharts { LightweightCharts(options: ChartOptions()) }\n"),
    ("M13 L3 başka dosyada handleScale", "L3 YENİDEN YAZAN", CRYPTO, CRYPTO_CAPA,
     CRYPTO_CAPA + "import LightweightCharts\n"
     "private func _lwcAc(_ c: LightweightCharts) { c.applyOptions(options: ChartOptions(handleScale: .enabled(true))) }\n"),
    ("M14 L3 TradingChart'ta ikinci yazım", "L3 YENİDEN YAZAN", GRAFIK,
     "            eksen = (hane, dil)\n",
     "            eksen = (hane, dil)\n"
     "            chartRef.applyOptions(options: LCChartOptions(handleScale: .enabled(true)))\n"),
    ("M15 L4 autoScale: false", "L4 OTOMATİK", GRAFIK,
     "            autoScale: true,\n            mode: SKEksenJS.logaritmikMi(aralik: interval) ? .logarithmic : .normal,",
     "            autoScale: false,\n            mode: SKEksenJS.logaritmikMi(aralik: interval) ? .logarithmic : .normal,"),
    ("M16 L5 başka dosyada autoScale kapatan", "L5 REPO ÇAPI", CRYPTO, CRYPTO_CAPA,
     CRYPTO_CAPA + "import LightweightCharts\n"
     "private func _olcekKapat(_ c: LightweightCharts) { c.priceScale(priceScaleId: \"right\").applyOptions(options: PriceScaleOptions(autoScale: false)) }\n"),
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
                        f"{son.splitlines()[0][:120] if son else ''}")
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
