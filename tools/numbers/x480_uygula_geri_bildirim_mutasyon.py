#!/usr/bin/env python3
"""#480 UYGULA SESSİZ DÜŞMEZ — mutasyon koşusu (2026-11-23) · tools/numbers/x480_uygula_geri_bildirim_guard.py

Dosyaların GEÇİCİ kopyası bozulur; nöbet `SK_X480_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI (V1 için
ÖLÇÜLEMEDİ) olmalı. KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x480_uygula_geri_bildirim_guard.py"
SAYFA = "CryptoHighway/NewComponents/Sheets/ApplySignalSheet.swift"
VM = "CryptoHighway/ViewModel/SignalViewModel.swift"
MODEL = "CryptoHighway/Model/ApplySignalData.swift"
DOSYALAR = (SAYFA, VM, MODEL)

MUTANTLAR = [
    ("M1 sayfa hatayı okumaz", SAYFA, "if let hata = signalVM.executeError, !signalVM.isExecuteLoading {",
     "if let hata = Optional<String>.none, !signalVM.isExecuteLoading {", "Y1"),
    ("M2 sayfa sözü basmaz", SAYFA, "                    Text(hata)\n", "                    Text(\"\")\n", "Y1"),
    ("M3 açılışta eski hata kalır", SAYFA, "            signalVM.executeError = nil\n", "", "Y1"),
    ("M4 başlık anahtarı yok", SAYFA, 'Label(AppLocale.t("signal.execute.failTitle"),', 'Label(AppLocale.t("Error"),', "Y1"),
    ("M5 FAILED sayılmaz", VM, '.filter { $0.status == "FAILED" }', ".filter { _ in false }", "Y2"),
    ("M6 kısmi tost yok", VM, "            if !dusenler.isEmpty {\n                SFXManager",
     "            if false {\n                SFXManager", None),
    ("M7 error yine nesne", MODEL, "        let error: String?", "        let error: [String: String]?", "Y3"),
    ("M8 sayfa dosyası yok", SAYFA, None, None, "V1"),
]
# M6: `if false` gövdeyi yerinde bırakır — statik nöbet görmez; beklenen = YAŞAR (sınır, yazılı). Bu yüzden
# beklenen None: yalnız raporlanır, sayıma girmez.

KONTROLLER = [
    ("K1 yorumda FAILED", VM, "    private func showExecuteToast(for result: ExecuteSignalData) {\n",
     "    private func showExecuteToast(for result: ExecuteSignalData) {\n        // status == \"FAILED\" eski not\n"),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X480_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=120)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    for d in DOSYALAR:
        q = hedef / d
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / d, q)


def bozul(kok: Path, dosya: str, eski, yeni) -> bool:
    p = kok / dosya
    if eski is None:
        p.unlink()
        return True
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    sayilan = [m for m in MUTANTLAR if m[4] is not None]
    ok, toplam = 0, len(sayilan) + len(KONTROLLER) + 1
    with tempfile.TemporaryDirectory(prefix="x480-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc, _ = kos(temiz)
        print(f"  {'✓' if rc == 0 else '✕'} K0 temiz kopya yeşil (rc={rc})", flush=True)
        ok += rc == 0
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc, out = kos(d)
            if beklenen is None:
                print(f"  ⓘ {ad} → statik sınır (rc={rc}; sayılmaz)", flush=True)
                shutil.rmtree(d, ignore_errors=True)
                continue
            istenen = 2 if beklenen == "V1" else 1
            isaret = ("⚪ " if beklenen == "V1" else "🔴 ") + beklenen
            tuttu = rc == istenen and (beklenen == "V1" or isaret in out)
            print(f"  {'✓' if tuttu else '✕'} {ad} → {beklenen} (rc={rc}, beklenen {istenen})", flush=True)
            ok += tuttu
            shutil.rmtree(d, ignore_errors=True)
        for ad, dosya, eski, yeni in KONTROLLER:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc, _ = kos(d)
            print(f"  {'✓' if rc == 0 else '✕'} {ad} yeşil kalır (rc={rc})", flush=True)
            ok += rc == 0
            shutil.rmtree(d, ignore_errors=True)
    print(f"X480 mutasyon: {ok}/{toplam}")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
