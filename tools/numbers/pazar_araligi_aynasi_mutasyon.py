#!/usr/bin/env python3
"""
PAZAR ARALIĞI AYNASI — mutasyon karnesi (2026-09-15).

⚠ Bu dosya nöbet keşif desenini KULLANMAZ (koşucu nöbet değildir).
⚠ SUNUCU DEPOSUNA YAZMAZ. Sunucu tarafı yalnız OKUNUR; ayna mutasyonları
  iOS tarafında ve nöbetin kendi gövdesinde yapılır.
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/pazar_araligi_aynasi_guard.py"
KAYNAK = KOK / "CryptoHighway/Extensions&Enums/MarketIntervals.swift"
TUKETICI = KOK / "CryptoHighway/View/Main/Market/MarketScreenViewModel.swift"


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr


# (ad, dosya, eski, yeni, beklenen, sınanan yasa)
MUTASYONLAR = [
    # ── Y1 · tick aynası ────────────────────────────────────────────────
    ("Y1-tick-bozul", KAYNAK,
     'static let tick: [String] = ["1s", "1m", "1h"]',
     'static let tick: [String] = ["1s", "1m", "5m", "1h"]',
     "KIRMIZI", "Y1 sunucunun tick kümesinden sapma"),

    ("Y1-sira-bozul", KAYNAK,
     'static let tick: [String] = ["1s", "1m", "1h"]',
     'static let tick: [String] = ["1h", "1m", "1s"]',
     "KIRMIZI", "Y1 SIRA da aynanın parçası"),

    # ── Y2 · uzun küme ──────────────────────────────────────────────────
    ("Y2-karsiliksiz-uzun", KAYNAK,
     'static let uzun: [String] = ["1D", "7D", "1M", "3M", "ALL"]',
     'static let uzun: [String] = ["1D", "7D", "1M", "3M", "6M", "ALL"]',
     "KIRMIZI", "Y2 sunucunun bilmediği uzun aralık ekranda"),

    # ── Y5 · 1Y yasağı ──────────────────────────────────────────────────
    ("Y5-1Y-geri-gel", KAYNAK,
     'static let uzun: [String] = ["1D", "7D", "1M", "3M", "ALL"]',
     'static let uzun: [String] = ["1D", "7D", "1M", "3M", "1Y", "ALL"]',
     "KIRMIZI", "Y5 `1Y` ile `ALL` aynı veriyi döner — biri yalandır"),

    # ── Y3 · varsayılan ─────────────────────────────────────────────────
    ("Y3-varsayilan-kacak", KAYNAK,
     'static let varsayilan: Set<String> = ["1s", "1m", "1h", "1D", "7D"]',
     'static let varsayilan: Set<String> = ["1s", "1m", "4h", "1D", "7D"]',
     "KIRMIZI", "Y3 açılış seçiminde karşılıksız aralık"),

    # ── Y4 · elle yazma ─────────────────────────────────────────────────
    ("Y4-elle-liste", TUKETICI,
     "@Published var selectedIntervals: Set<String> = MarketIntervals.varsayilan",
     '@Published var selectedIntervals: Set<String> = ["1s", "1m", "5m", "30m"]',
     "KIRMIZI", "Y4 tüketici tek kaynağı bırakıp elle liste yazıyor"),

    # ── VAKUM · sunucu okuması ──────────────────────────────────────────
    # ⚠ `hepsi=True` — ADAYLARIN HEPSİ kırılmalı. İlk yazımda yalnız ilk
    #   yolu bozuyordum ve mutasyon KAÇTI: bu makinede sunucu defterinin
    #   İKİ kopyası var (ana kasa + kusak-0 worktree'si), nöbet ikincisini
    #   buldu. Nöbet kör değildi, MUTASYON EKSİKTİ — bugün üçüncü kez aynı
    #   ders. (Aynı ölçüm nöbete yeni bir yasa da kazandırdı: iki defter
    #   ayrışırsa sessizce birini seçmek yasak.)
    ("vakum-sunucu-yolu", NOBET,
     'src/features/market/market.service.ts"',
     'src/features/market/YOK.ts"',
     "KIRMIZI", "vakum: sunucu defteri yoksa 'karşılaştıramadım' başarı değil",
     True),

    ("vakum-kalip-curu", NOBET,
     'dizi_oku(sg, "const TICK_INTERVALS")',
     'dizi_oku(sg, "const ZZZ_INTERVALS")',
     "KIRMIZI", "vakum: sunucudan aralık okunamazsa kalıp çürümüştür"),

    # ── KONTROL · masum değişiklikler ───────────────────────────────────
    ("k:etiket-degis", KOK / "CryptoHighway/Components/CryptoMarket/TimeButtons.swift",
     'case "7D": return "1W"',
     'case "7D": return "7G"',
     "YESIL", "KONTROL: `displayLabel` ETİKET üretir, aralık değil"),

    ("k:uzun-daralt", KAYNAK,
     'static let uzun: [String] = ["1D", "7D", "1M", "3M", "ALL"]',
     'static let uzun: [String] = ["1D", "7D", "ALL"]',
     "YESIL", "KONTROL: alt küme daralması ihlal değil — az söylemek yalan değil"),
]


def main() -> int:
    kod0, _ = kos()
    print("═══ PAZAR ARALIĞI AYNASI — MUTASYON KARNESİ ═══")
    print()
    print(f"M0 (dokunulmamış ağaç) : {'🟢 yeşil' if kod0 == 0 else '🔴 KIRMIZI'}")
    if kod0 != 0:
        print("   M0 yeşil değil — mutasyon kanıtı anlamsız.")
        return 1
    print()

    tuttu = toplam = 0
    for kayit in MUTASYONLAR:
        ad, dosya, eski, yeni, beklenen, yasa = kayit[:6]
        hepsi = len(kayit) > 6 and kayit[6]
        toplam += 1
        ham = dosya.read_text(encoding="utf-8")
        if eski not in ham:
            print(f"  ✕ {ad:22} ÇIPA YOK — uygulanamadı")
            continue
        dosya.write_text(ham.replace(eski, yeni) if hepsi
                         else ham.replace(eski, yeni, 1), encoding="utf-8")
        try:
            kod, _ = kos()
        finally:
            dosya.write_text(ham, encoding="utf-8")
        oldu = (kod != 0) if beklenen == "KIRMIZI" else (kod == 0)
        tuttu += oldu
        print(f"  {'✓' if oldu else '✕'} {ad:22} {beklenen:8} → "
              f"{'tuttu' if oldu else 'KAÇTI':6} ({yasa})")

    print()
    print(f"SONUÇ: {tuttu}/{toplam}")
    kod1, _ = kos()
    print(f"Geri alma doğrulaması  : {'🟢 ağaç eski hâlinde' if kod1 == 0 else '🔴 AĞAÇ BOZUK'}")
    return 0 if (tuttu == toplam and kod1 == 0) else 1


_kod = main()
sys.exit(_kod)
