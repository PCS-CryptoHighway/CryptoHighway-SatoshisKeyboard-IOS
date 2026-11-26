#!/usr/bin/env python3
"""X494 PANEL AÇILIŞ YARIŞI — mutasyon koşusu (2026-11-26) · tools/numbers/x494_panel_acik_guard.py

Nöbetin okuduğu dosyaların GEÇİCİ kopyası bozulur; nöbet `SK_X494_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı. KONTROL'ler yeşil kalır. M0 düzeltmenin GERİ ALINMIŞ hâlidir (üç panel
`TABAN`daki çıplak `.task`, `git show` ile). Depoya YAZILMAZ. Bu dosya nöbet değildir.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x494_panel_acik_guard.py"
KULVAR = "CryptoHighway/SK/Terminal/SKKulvarPaneli.swift"
AKIS = "CryptoHighway/SK/Terminal/SKAkisPaneli.swift"
TAHTA = "CryptoHighway/SK/Terminal/SKTahtaPaneli.swift"
SERVIS = "CryptoHighway/SK/Terminal/SKTerminalServisi.swift"
API = "CryptoHighway/Service/Core/APIClient.swift"
AJAN = "CryptoHighway/SK/Terminal/SKAjanDunyasi.swift"
PANELLER = [KULVAR, AKIS, TAHTA]
TABAN = "b7dbbc400"
ID = ".task(id: servis.acik) {"

MUTANTLAR = [
    ("M1 kulvar görevi çıplak", KULVAR, ID, ".task {", "A1"),
    ("M2 akış görevi çıplak", AKIS, ID, ".task {", "A1"),
    ("M3 tahta görevi çıplak", TAHTA, ID, ".task {", "A1"),
    ("M4 kulvar kimliği başka değer", KULVAR, ID, ".task(id: servis.kulvar == nil) {", "A1"),
    ("M5 kulvar ikinci çıplak görev", KULVAR, "        .sheet(isPresented: $ajanAcik) {",
     "        .task { await servis.kulvarYukle() }\n        .sheet(isPresented: $ajanAcik) {", "A1"),
    ("M6 başka görünümde çıplak yükleyici görevi", AJAN, ".task { await servis.yukle() }",
     ".task { await servis.yukle(); await servis.akisYukle() }", "A2"),
    ("M7 kadans 5 sn", KULVAR, "Task.sleep(for: .seconds(60))", "Task.sleep(for: .seconds(5))", "A3"),
    ("M8 döngü kaldırıldı", TAHTA, "            while !Task.isCancelled {\n                await servis.tahtaYukle()",
     "            do {\n                await servis.tahtaYukle()", "A3"),
    ("M9 boş dal neden okumuyor", KULVAR, "servis.kulvarHatasi?.metinAnahtari ?? servis.neden?.metinAnahtari\n",
     "servis.kulvarHatasi?.metinAnahtari\n", "A4"),
    ("M10 servis kapısı kalktı", SERVIS, "    func kulvarYukle() async {\n        guard acik == true else { return }\n",
     "    func kulvarYukle() async {\n", "A4"),
    ("M11 istek süresi 60 sn", API, "static let timeout: TimeInterval = 15", "static let timeout: TimeInterval = 60", "A5"),
    ("M12 kulvar paneli okunamaz", KULVAR, None, None, "V1"),
]

KONTROLLER = [
    ("K1 çıplak görev yalnız yorumda", KULVAR, ID, "// eski: .task { await servis.kulvarYukle() }\n        " + ID),
    ("K2 istek süresi kısaldı", API, "static let timeout: TimeInterval = 15", "static let timeout: TimeInterval = 10"),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X494_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=120)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    # A2 bütün `CryptoHighway/` ağacını tarar: ağaç APFS klonuyla (cp -c) kopyalanır.
    hedef.mkdir(parents=True, exist_ok=True)
    subprocess.run(["cp", "-cR", str(KOK / "CryptoHighway"), str(hedef / "CryptoHighway")], check=True, timeout=300)


def bozul(kok: Path, dosya: str, eski: str | None, yeni: str | None) -> bool:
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
    sonuc = []
    with tempfile.TemporaryDirectory(prefix="x494-mut-") as t:
        d = Path(t) / "k"
        kopya(d)
        yedek = {f: (d / f).read_text(encoding="utf-8") for f in PANELLER + [SERVIS, API, AJAN]}

        def geri() -> None:
            for f, s in yedek.items():
                (d / f).write_text(s, encoding="utf-8")

        rc, _ = kos(d)
        sonuc.append(("K0 temiz kopya yeşil", rc == 0, f"rc={rc}"))

        try:
            for f in PANELLER:
                eski = subprocess.run(["git", "-C", str(KOK), "show", f"{TABAN}:{f}"], capture_output=True,
                                      text=True, timeout=30, check=True).stdout
                (d / f).write_text(eski, encoding="utf-8")
            rc, out = kos(d)
            sonuc.append(("M0 düzeltme geri alındı (taban çıplak görev)",
                          rc == 1 and "🔴 A1" in out and "🔴 A2" in out, f"rc={rc}"))
        except (subprocess.SubprocessError, OSError) as e:
            sonuc.append(("M0 düzeltme geri alındı (taban çıplak görev)", False, f"taban okunamadı: {e}"))
        geri()

        for ad, dosya, eski_, yeni, beklenen in MUTANTLAR:
            if not bozul(d, dosya, eski_, yeni):
                sonuc.append((ad, False, "çapa bulunamadı"))
                geri()
                continue
            rc, out = kos(d)
            isaret = "⚪ V1" if beklenen == "V1" else f"🔴 {beklenen}"
            hedef_rc = 2 if beklenen == "V1" else 1
            sonuc.append((ad, rc == hedef_rc and isaret in out, f"rc={rc}"))
            geri()

        for ad, dosya, eski_, yeni in KONTROLLER:
            if not bozul(d, dosya, eski_, yeni):
                sonuc.append((ad, False, "çapa bulunamadı"))
                geri()
                continue
            rc, _ = kos(d)
            sonuc.append((ad, rc == 0, f"rc={rc}"))
            geri()

    ok = sum(1 for _, b, _ in sonuc if b)
    for ad, b, n in sonuc:
        print(f"  {'✓' if b else '✕'} {ad} ({n})", flush=True)
    print(f"X494 mutasyon: {ok}/{len(sonuc)}")
    return 0 if ok == len(sonuc) else 1


# Nöbet keşif desenini taşımaz (kuyruk iki satır; emsal odul_seridi_mutasyon.py).
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
