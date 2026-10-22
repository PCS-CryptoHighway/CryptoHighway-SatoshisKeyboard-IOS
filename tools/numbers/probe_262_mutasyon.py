#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — iOS Blok 262: `probe_gorunur_yigin_guard` P1–P7

Her mutasyon bu dalın ONARDIĞI bir kusuru kaynağa GERİ KOYAR ve nöbetin onu
ADIYLA söylediğini gösterir (exit ≠ 0 + beklenen iz). M0 = mutasyonsuz yeşil.

⚠ Her koşudan sonra dokunulan bütün dosyalar bayt bayt geri konur.
⚠ Bu bir KOŞUCUdur, nöbet değil (nobetler.sh keşfi yalnız *_guard.py alır).
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/probe_gorunur_yigin_guard.py"
CH = KOK / "CryptoHighway"
SK_KOK = CH / "SK/Kabuk/SKKokKabuk.swift"
TAB = CH / "View/MainTabView.swift"
MARKET = CH / "View/Main/Market/Market.swift"
ROUTER = CH / "Routing/MainFlowRouter.swift"
KORUNAN = [SK_KOK, TAB, MARKET, ROUTER]


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK))
    return r.returncode, r.stdout + r.stderr


def degistir(dosya: Path, eski: str, yeni: str) -> None:
    t = dosya.read_text(encoding="utf-8")
    assert t.count(eski) == 1, f"çıpa tek değil ({dosya.name}): {eski[:60]}"
    dosya.write_text(t.replace(eski, yeni, 1), encoding="utf-8")


# (ad, dosya, eski, yeni, yasa, beklenen iz)
MUTASYONLAR = [
    ("p1-sk-cagri-yok", SK_KOK, "            Self.uiProbeArgumaniyla(router)\n", "",
     "P1 — 253/262 kusuru geri: SK -uiProbe okunmaz", "P1 SKKokKabuk açılışı"),
    ("p2-dayledger-eslemesi", SK_KOK, '"dayledger": .dayLedger, ', "",
     "P2 — gün defteri eşlemesi düşer", "P2 uiProbeYollari dayledger"),
    ("p2-sefer-yanlis-hedef", SK_KOK, '"sefer": .sefer,', '"sefer": .huntLedger,',
     "P2 — sefer başka ekrana gider", "P2 uiProbeYollari sefer"),
    ("p3-sessiz-bilinmeyen", SK_KOK, "🔴 SK KABUĞUNDA BU ROTA YOK", "SK rota yok",
     "P3 — bilinmeyen ad sessiz", "P3 SK'de bilinmeyen"),
    ("p4-sk-eylem-yok", SK_KOK,
     'ProbeActions.sonraCalistir("market.leverage.interaction", gecikme: 4.0, iz: ad)', "_ = ad",
     "P4 — SK leverage yalnız Market'i iter", "P4 SK leverage dalı"),
    ("p4-classic-rota-yok", TAB, 'case "leverage":', 'case "leverage-yok":',
     "P4 — Classic leverage rotasız (253 bulgusu)", 'P4 MainTabView -uiProbe switch'),
    ("p4-classic-eylem-yok", TAB,
     'ProbeActions.sonraCalistir("market.leverage.interaction", gecikme: 4.0, iz: probe)', "_ = probe",
     "P4 — Classic leverage sheet'i açmaz", "P4 Classic leverage kaldıraç eylemini"),
    ("p5-kopya-govde", MARKET, '.probeEylem("market.leverage.interaction", vm.checkLeverageWarning)',
     '.probeEylem("market.leverage.interaction") { vm.showLeverageWarning = true }',
     "P5 — kayıt gerçek yolu atlar (30 gün kapısı dahil)", "P5 Market market.leverage.interaction"),
    ("p5-uretim-ayristi", MARKET, "onLeverageInteraction: {\n                            vm.checkLeverageWarning()",
     "onLeverageInteraction: {\n                            vm.showLeverageWarning = true",
     "P5 — üretim eylemi değişti, kayıt eskide kaldı", "P5 onLeverageInteraction artık"),
    ("p6-debug-disinda", SK_KOK, "    #if DEBUG\n    static let uiProbeYollari", "    static let uiProbeYollari",
     "P6 — eşleme tablosu Release'e sızar", "P6 uiProbeYollari #if DEBUG dışında"),
    ("p7-iz-2sn", TAB, 'probeTrace("+10sn")', 'probeTrace("+2sn ")',
     "P7 — iz kare anına varmaz", "P7 Classic probe izi"),
]


def main() -> int:
    yedek = {p: p.read_bytes() for p in KORUNAN}

    def geri_koy() -> None:
        for p, b in yedek.items():
            p.write_bytes(b)

    satirlar: list[str] = []
    gorulen = 0
    try:
        k0, c0 = kos()
        m0 = k0 == 0
        satirlar.append(f"M0 (mutasyonsuz)          → exit {k0}  {'🟢' if m0 else '🔴 M0 YEŞİL DEĞİL'}")
        if not m0:
            satirlar.append("   " + c0.strip()[-400:])
        for ad, dosya, eski, yeni, yasa, iz in MUTASYONLAR:
            geri_koy()
            oncesi = dosya.read_bytes()
            degistir(dosya, eski, yeni)
            if dosya.read_bytes() == oncesi:
                satirlar.append(f"{ad:<26} → 🔴 KOŞUCU HATASI: {dosya.name} HİÇ DEĞİŞMEDİ — kanıt değil")
                continue
            kod, cikti = kos()
            gordu = kod != 0 and iz in cikti
            gorulen += 1 if gordu else 0
            satirlar.append(f"{ad:<26} → exit {kod}  {'🔴 GÖRDÜ' if gordu else '🟢 KAÇTI'}  [{yasa}]")
            if not gordu:
                satirlar.append(f"   ⚠ beklenen iz yok: {iz!r}")
                satirlar.append("   " + cikti.strip().replace("\n", "\n   ")[:600])
    finally:
        geri_koy()

    satirlar.append(f"\nKARNE: {gorulen}/{len(MUTASYONLAR)} mutasyon görüldü")
    print("\n".join(satirlar))
    return 0 if gorulen == len(MUTASYONLAR) and m0 else 1



# ⚠ KEŞİF DESENİ BİLEREK YAZILMADI: bu betik kaynak dosyaları DEĞİŞTİRİR;
#   nöbet suitinde (paralel) koşarsa öteki nöbetlerin ağacını oyar.
#   Emsal: tools/numbers/odul_seridi_mutasyon.py.
# Elle koşum:  python3 tools/numbers/probe_262_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
