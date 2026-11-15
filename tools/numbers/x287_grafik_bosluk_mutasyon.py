#!/usr/bin/env python3
"""X287 GRAFİK BOŞLUK SONRASI MUM (B102) — mutasyon koşusu (2026-11-15) · tools/numbers/x287_grafik_bosluk_guard.py

`CryptoHighway` Swift dosyalarının GEÇİCİ kopyası bozulur; nöbet `SK_X287_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu
`raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x287_grafik_bosluk_guard.py"
F = "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift"
T = "CryptoHighway/SK/Train/SKTrainGrafigi.swift"
C = "CryptoHighway/NewComponents/Crypto/TradingChart.swift"

ETKIN = "            .onChange(of: etkin) { _, e in if e { etkinlesme = Date().timeIntervalSince1970 } }\n"
BAGLAN = "                if baglandi { etkinlesme = Date().timeIntervalSince1970 }\n"
UYAN = "                if etkin { uyandirma += 1 }\n"
UYU = "                if bekle > 0 { try? await Task.sleep(for: .seconds(bekle)) }\n"
KARSI = "SKTrainGrafikSunum.duzeltmeKarsilandi(duzeltme, yanitAcilislari: yeni.map(\\.openTime))"
T_KUR = "            if let d = SKTrainGrafikSunum.boslukDuzeltmesi(yeniMum: m.acilis, etkinlesme: etkinlesme, aralikSn: aralikSn) {\n"
F_KUR = "            if kaynak == .mum, let d = SKTrainGrafikSunum.boslukDuzeltmesi(yeniMum: m.acilis, etkinlesme: etkinlesme,\n"

MUTANTLAR = [
    # S1 · saf kural
    ("M1 kesintisiz akışta da düzeltme", T, "aralikSn > 0, acilis < etkinlesme else { return nil }",
     "aralikSn > 0 else { return nil }", "S1"),
    ("M2 önbellek beklenmez", T, "Duzeltme(mum: acilis, an: acilis + aralikSn / 2 + 1)", "Duzeltme(mum: acilis, an: acilis)", "S1"),
    ("M3 karşılanma hep doğru", T, "        return yanitAcilislari.contains(d.mum)\n", "        return true\n", "S1"),
    ("M4 karşılanma hep yanlış", T, "        return yanitAcilislari.contains(d.mum)\n", "        return yanitAcilislari.isEmpty\n", "S1"),
    ("M5 etkinleşmede de düzeltme", T, "acilis < etkinlesme else", "acilis <= etkinlesme else", "S1"),
    # B1 · Terminal
    ("M6 Terminal etkinleşme yazmaz", F, ETKIN, "", "B1"),
    ("M7 Terminal bağlanış yazmaz", F, BAGLAN, "", "B1"),
    ("M8 Terminal görünmezken de okur", F, UYAN, "                uyandirma += 1\n", "B1"),
    ("M9 Terminal hemen okur", F, UYU, "", "B1"),
    ("M10 Terminal yanıtla düşürmez", F, "if yukluSembol != sembol || " + KARSI + " {", "if yukluSembol != sembol {", "B1"),
    ("M11 Terminal alan serisinde de kurar", F, F_KUR, F_KUR.replace("kaynak == .mum, ", ""), "B1"),
    ("M12 Terminal düzeltme kurmaz", F, "                duzeltme = d\n", "", "B1"),
    # B2 · Train
    ("M13 Train etkinleşme yazmaz", T, ETKIN, "", "B2"),
    ("M14 Train bağlanış yazmaz", T, BAGLAN, "", "B2"),
    ("M15 Train görünmezken de okur", T, UYAN, "                uyandirma += 1\n", "B2"),
    ("M16 Train yeni anahtarda düşürmez", T, "if yukluAnahtar != anahtar || " + KARSI + " {", "if " + KARSI + " {", "B2"),
    ("M17 Train düzeltme kurmaz", T, T_KUR, "            if false, let d = SKTrainGrafikSunum.boslukDuzeltmesi(yeniMum: m.acilis, etkinlesme: etkinlesme, aralikSn: aralikSn) {\n", "B2"),
    # K1 · koruma
    ("M18 X267 kilidi gider", C, "lockVisibleTimeRangeOnResize", "lockVisibleRangeX", "K1"),
    ("M19 Train X272 satırı gider", T, "            .onChange(of: etkin) { _, e in if e, canliTikUygulandi { canliTikUygulandi = false } }\n", "", "K1"),
    # P1 · perf
    ("M20 düzeltmede döngü", F, UYU, "                while !Task.isCancelled { try? await Task.sleep(for: .seconds(bekle)) }\n", "P1"),
    ("M21 gecikmeli yazım", T, "                duzeltme = d\n", "                DispatchQueue.main.asyncAfter(deadline: .now() + 31) { duzeltme = d }\n", "P1"),
    # V1
    ("M22 Train dosyası yok", T, None, None, "V1"),
    ("M23 tikUygula adı değişir", T, "private func tikUygula(", "private func tikiUygula(", "V1"),
]

KONTROLLER = [
    ("K1 yorumda asyncAfter", F, "    @State private var etkinlesme: Double = 0\n",
     "    @State private var etkinlesme: Double = 0\n    // eski: asyncAfter ile değil\n"),
]


def kos(kok: Path) -> int:
    env = dict(os.environ, SK_X287_KOK=str(kok))
    return subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=900).returncode


def kopya(hedef: Path) -> None:
    for p in (KOK / "CryptoHighway").rglob("*.swift"):
        q = hedef / p.relative_to(KOK)
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, q)


def bozul(kok: Path, dosya: str, eski, yeni) -> bool:
    p = kok / dosya
    if eski is None:
        p.unlink()
        return True
    if eski == "":
        if p.exists():
            return False
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(yeni, encoding="utf-8")
        return True
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    ok, toplam = 0, len(MUTANTLAR) + len(KONTROLLER) + 1
    with tempfile.TemporaryDirectory(prefix="x287-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc = kos(temiz)
        print(f"  {'✓' if rc == 0 else '✕'} K0 temiz kopya yeşil (rc={rc})", flush=True)
        ok += rc == 0
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc = kos(d)
            istenen = 2 if beklenen == "V1" else 1
            print(f"  {'✓' if rc == istenen else '✕'} {ad} → {beklenen} (rc={rc}, beklenen {istenen})", flush=True)
            ok += rc == istenen
            shutil.rmtree(d, ignore_errors=True)
        for ad, dosya, eski, yeni in KONTROLLER:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc = kos(d)
            print(f"  {'✓' if rc == 0 else '✕'} {ad} yeşil kalır (rc={rc})", flush=True)
            ok += rc == 0
            shutil.rmtree(d, ignore_errors=True)
    print(f"MUTASYON {ok}/{toplam}")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
