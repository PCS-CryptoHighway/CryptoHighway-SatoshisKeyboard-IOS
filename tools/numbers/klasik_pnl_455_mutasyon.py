#!/usr/bin/env python3
"""klasik_pnl_455_guard MUTASYON SINAVI (iOS Blok 455-b, Classic net PnL).

Her bilinçli bozma beklenen YASA adıyla 🔴, kontroller ✅. iOS dosyaları bayt
bayt geri yazılır; Server dosyaları ASLA yazılmaz: dört Server kaynağı geçici
kopyaya alınır ve nöbet o kopyaya `CHW_SERVER` ile bakar.
Kullanım: python3 tools/numbers/klasik_pnl_455_mutasyon.py
"""
from __future__ import annotations

import os
import pathlib
import shutil
import subprocess
import sys
import tempfile

KOK = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

NOBET = KOK / "tools" / "numbers" / "klasik_pnl_455_guard.py"
VEKTOR = KOK / "tools" / "numbers" / "klasik_pnl_455_vektor.json"
UYG = KOK / "CryptoHighway"
KURAL = UYG / "ViewModel" / "KlasikPnlKurali.swift"
VM = UYG / "ViewModel" / "PositionsViewModel.swift"
POZ = UYG / "Model" / "Position.swift"
SINYAL = UYG / "ViewModel" / "SignalViewModel.swift"
RTS = UYG / "Service" / "RealTime" / "RealTimeService.swift"
SRV_DOSYALAR = ("src/features/leverage/activeMission/activeMission.service.ts",
                "src/features/leverage/activeMission/activeMission.controller.ts",
                "src/workers/activeMission.worker.ts", "src/utils/p1xelScore.ts")
SRV_SERVIS, SRV_KONTROL, SRV_WORKER, SRV_SKOR = SRV_DOSYALAR

# (ad, hedef, eski, yeni, beklenen yasa ya da None = yeşil). hedef: Path (iOS) ya da "srv:<göreli>".
MUTASYON = [
    ("M1 SK_1 satırı da brütle ezilir (kural sürümü yok sayılır)", KURAL,
     '        guard pos.rulesVersion != "SK_1" else { return nil }\n', "", "K2"),
    ("M2 harvest edilmiş kâr düşülmez (settledP1x yok sayılır)", KURAL,
     "fark * boyut - odenmis", "fark * boyut", "K3"),
    ("M3 yön ters çözülür", KURAL,
     "            ? giris - fiyat\n            : fiyat - giris", "            ? fiyat - giris\n            : giris - fiyat", "K3"),
    ("M4 boyut kaldıraçsız", KURAL,
     "let boyut = teminat * kaldirac / giris", "let boyut = teminat / giris", "K3"),
    ("M5 Position rulesVersion çözmez", POZ,
     "    var rulesVersion: String? = nil\n", "", "K1"),
    ("M6 Position settledP1x zorunlu (eski sunucu satırı çözülmez)", POZ,
     "    var settledP1x: String? = nil\n", "    let settledP1x: String\n", "K1"),
    ("M7 VM kuralı atlayıp brütü yazar", VM,
     "            guard let newPnlStr = KlasikPnlKurali.canliPnl(pos, fiyat: currentPrice) else { continue }\n",
     "            let entry = Double(pos.entryPrice) ?? 1\n            let margin = Double(pos.marginUsd) ?? 0\n"
     "            let leverage = Double(pos.leverage ?? 1)\n"
     "            let newPnlStr = String(format: \"%.2f\", (currentPrice - entry) / entry * margin * leverage)\n", "R1"),
    ("M8 başka bir VM'de istemci ezmesi doğar (rol taraması)", SINYAL,
     "    func applyPnL(update: PnlUpdate) {\n",
     "    func yerelPnl(_ i: Int) { signalPositions[i].pnlUsd = \"0\" }\n\n    func applyPnL(update: PnlUpdate) {\n", "R2"),
    ("M9 vektör beklentisi sapar (probe gerçekten koşuyor)", VEKTOR,
     '"beklenen": "30.00"', '"beklenen": "50.00"', "K3"),
    ("M10 vektör SK_1 durumu azalır (vakum)", VEKTOR,
     '"rulesVersion": "SK_1", "side": "LONG", "direction": "SHORT"', '"rulesVersion": "CH_13", "side": "LONG", "direction": "SHORT"', "V1"),
    ("M11 Server worker SK_1'i de yükler", f"srv:{SRV_WORKER}",
     "where: { status: 'OPEN', rulesVersion: 'CH_13' }", "where: { status: 'OPEN' }", "S1"),
    ("M12 Server payablePnl settled düşmez", f"srv:{SRV_SERVIS}",
     "): Decimal => grossPnl.minus(pos.settledP1x ?? new Decimal(0));", "): Decimal => grossPnl;", "S1"),
    ("M13 Server listesi SK_1 netini yazmaz", f"srv:{SRV_SERVIS}",
     "sk1NetP1x(p, f.price, now)", "Number(p.craftedP1x)", "S1"),
    ("M14 Server sanitize settledP1x'i siler", f"srv:{SRV_KONTROL}",
     "  'filledPrice',\n", "  'filledPrice',\n  'settledP1x',\n", "S1"),
    ("M15 Server calculatePnL boyutu değişir", f"srv:{SRV_SKOR}",
     "pos.baseEnergy.times(pos.powerMultiplier).div(pos.deploymentIndex)", "pos.baseEnergy.div(pos.deploymentIndex)", "S1"),
    # K4 KAPI (DERSLER KARAR 156 a · X185): CH_13 / etiketsiz kare satırı yazmaz, SK_1 yazar — derlenebilir bozmalar.
    ("M16 kapı kalkar (CH_13 worker karesi satırı yazar)", RTS, '), env.payload.rulesVersion == "SK_1" {', ") {", "K4"),
    ("M17 kapı yalnız açık CH_13'ü dışlar (etiketsiz kare yazar)", RTS, '), env.payload.rulesVersion == "SK_1" {', '), env.payload.rulesVersion != "CH_13" {', "K4"),
    ("M18 kapı etiketin varlığına bakar (CH_13 etiketi yazar)", RTS, '), env.payload.rulesVersion == "SK_1" {', "), env.payload.rulesVersion != nil {", "K4"),
    ("M19 kapı harf büyüklüğünü yok sayar", RTS, '), env.payload.rulesVersion == "SK_1" {', '), env.payload.rulesVersion?.uppercased() == "SK_1" {', "K4"),
    ("M20 SK_1 karesi yazılmaz (yazma yolu kalkar)", RTS, "                    pnlUpdates.send(upd)\n", "", "K4"),
    ("M21 yük 1.3 alanını ister (`pnl`; SK_1 karesi düşer)", RTS, "    let pcs: String\n", "    let pnl: String\n    var pcs: String { pnl }\n", "K4"),
    ("K1 kural yorumu değişir (kontrol)", KURAL,
     "//  Nöbet: `tools/numbers/klasik_pnl_455_guard.py`", "//  Nöbet (kontrol): `tools/numbers/klasik_pnl_455_guard.py`", None),
    ("K2 vektör kaynak notu değişir (kontrol)", VEKTOR,
     '"kaynak": "Server origin/sk:', '"kaynak": "Server (kontrol) origin/sk:', None),
]


def kos(kopya: pathlib.Path) -> tuple[int, str]:
    env = {k: v for k, v in os.environ.items() if k != "SK_SUNUCU_WORKTREE"}
    env["CHW_SERVER"] = str(kopya)
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True)
    return r.returncode, r.stdout


def main() -> int:
    kaynak = ortak_kok("ev")
    with tempfile.TemporaryDirectory() as d:
        kopya = pathlib.Path(d)
        for g in SRV_DOSYALAR:
            (kopya / g).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(kaynak / g, kopya / g)
        if kos(kopya)[0]:
            print("🔴 taban kırmızı — mutasyon koşulmaz")
            return 1
        hata, gecen = [], 0
        for ad, hedef, eski, yeni, yasa in MUTASYON:
            dosya = kopya / hedef[4:] if isinstance(hedef, str) else hedef
            asil = dosya.read_bytes()
            metin = asil.decode("utf-8")
            if metin.count(eski) != 1:
                hata.append(f"{ad}: çapa {metin.count(eski)} kez (1 olmalı)")
                continue
            try:
                dosya.write_text(metin.replace(eski, yeni), encoding="utf-8")
                kod, cikti = kos(kopya)
            finally:
                dosya.write_bytes(asil)
            if yasa is None:
                tuttu = kod == 0
            else:
                tuttu = kod == 1 and any(l.strip().startswith(yasa + " ") for l in cikti.splitlines())
            if tuttu:
                gecen += 1
                print(f"  ✓ {ad} → {'✅' if yasa is None else '🔴 ' + yasa}")
            else:
                hata.append(f"{ad}: beklenen {'✅' if yasa is None else '🔴 ' + yasa}, çıkan kod {kod}: "
                            + " | ".join(cikti.strip().splitlines()[:3]))
        if kos(kopya)[0]:
            hata.append("geri alma sonrası nöbet kırmızı")
    kirmizi_n = sum(1 for m in MUTASYON if m[4])
    if hata:
        print(f"🔴 klasik_pnl_455 mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ klasik_pnl_455 mutasyon {gecen}/{len(MUTASYON)} "
          f"({kirmizi_n} kırmızı yasasıyla + {len(MUTASYON) - kirmizi_n} kontrol yeşil; geri alma sonrası ✅)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
