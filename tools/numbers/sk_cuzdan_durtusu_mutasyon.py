#!/usr/bin/env python3
"""
`sk:wallet` DÜRTÜSÜ — MUTASYON KOŞUCUSU (M4 · I5-d eki, 2026-10-01)

⚠ BU BİR NÖBET DEĞİLDİR, KOŞUCUDUR (emsal `ws_geri_cekilme_mutasyon.py`).
⚠ CANLI AĞACA DOKUNULMAZ: mutasyon tek dosyanın GEÇİCİ gölgesine uygulanır,
nöbet `--kural/--bag/--servis` ile o kopyayı ölçer. Değişmeyen mutasyon
UYGULANMADI sayılır ve başarısızdır.

Kullanım:  SK_SUNUCU_WORKTREE=<kardeş> python3 tools/numbers/sk_cuzdan_durtusu_mutasyon.py
"""
from __future__ import annotations

import subprocess
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
GUARD = BURASI / "sk_cuzdan_durtusu_guard.py"
K = BURASI.parents[1] / "CryptoHighway/Service/RealTime"
HEDEF = {"kural": (K / "SKCuzdanDurtusu.swift", "--kural"), "bag": (K / "SKCuzdanDurtusuBagi.swift", "--bag"),
         "servis": (K / "RealTimeService.swift", "--servis")}

MUTASYONLAR = [
    ("M1", "servis", 'case "sk:wallet":', 'case "sk:wallet-eski":', "C1", "kare tanınmaz — iOS 09-30'daki hâl"),
    ("M2", "servis", "        SKCuzdanDurtusu.bagla(service.skWalletNudges)\n", "", "C2", "dürtü yayınlanır ama kimse dinlemez"),
    ("M3", "bag", "                    userVM.fetchGoldItem(forceRefresh: true)\n", "", "C3", "gold çipi eski sayıda kalır"),
    ("M4", "kural", '        "topup",\n', "", "C4", "sunucunun bir sebebi aynada yok"),
    ("M5", "kural", 'json["type"] as? String == "sk:wallet"', 'json["type"] != nil', "C5", "her kare dürtü sayılır"),
    ("M6", "kural", 'return payload?["reason"] as? String ?? ""', 'return (payload?["p1x"] as? Int).map(String.init) ?? ""',
     "C5", "payload'dan sayı okunur"),
]
KONTROL = ("K1", "kural", "//  Yoklama eklenmez", "//  Yoklama eklenmez [kontrol]", None, "yorum — YEŞİL kalmalı")


def kos(hedef: str, eski: str, yeni: str):
    kaynak, bayrak = HEDEF[hedef]
    metin = kaynak.read_text(encoding="utf-8")
    yeni_metin = metin.replace(eski, yeni, 1)
    if yeni_metin == metin:
        return None, "UYGULANMADI"
    with tempfile.TemporaryDirectory(prefix="sk-cuzdan-golge-") as d:
        g = Path(d) / kaynak.name
        g.write_text(yeni_metin, encoding="utf-8")
        r = subprocess.run(["python3", str(GUARD), bayrak, str(g)], capture_output=True, text=True, timeout=600)
    return r.returncode, r.stdout


def main() -> int:
    basarisiz = 0
    for ad, hedef, eski, yeni, yasa, anlam in [KONTROL, *MUTASYONLAR]:
        kod, cikti = kos(hedef, eski, yeni)
        if kod is None:
            print(f"✕ {ad} UYGULANMADI — {anlam}")
            basarisiz += 1
            continue
        ok = (kod == 0) if yasa is None else (kod == 1 and f"{yasa} " in cikti)
        print(f"{'✓' if ok else '✕'} {ad} {yasa or 'kontrol'} çıkış {kod} — {anlam}")
        if not ok:
            basarisiz += 1
            print("   " + cikti.strip()[:300])
    toplam = len(MUTASYONLAR) + 1
    print(f"KARNE {toplam - basarisiz}/{toplam}")
    return 1 if basarisiz else 0


raise SystemExit(main())
