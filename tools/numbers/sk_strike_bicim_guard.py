#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
STRIKE SAYI BİÇİMİ NÖBETİ — "$0.00" kırmızı giymez, "−$0.00" doğmaz
(orkestra denetimi 7 · 2026-09-26)

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
Strike kartları sayıyı `SKStrikeBicim` ile yazar, rengi ise ham değerden
okuyordu: −0,004 ekranda "$0.00" yazıyor ama kayıp kırmızısıyla çiziliyordu.
Kural: değer önce BASAMAĞA yuvarlanır; işaret ve renk yuvarlanmış değerden.
Kod okumak ölçüm değildir — tablo GERÇEKTEN koşar.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  B1 TABLO — `SKStrikeBicim.swift` + kaynaktan kesilen `SKUyanisFiyat` +
     `sk_strike_bicim_probe.swift` swiftc ile derlenir ve KOŞAR (≥ 20 iddia,
     0 düşen): −0,004 → "$0.00" · −0,005 → "−$0.01" · 0,0049 → "$0.00" ·
     −0,0 → "$0.00"; yüzde ve işaretli dolar aynı kural. Dolar KARAR 52'den
     beri `SKSanalDolar`a devreder (ASCII "-$0.01", sıfırda "+$0.00", TR satırı).
  B2 RENK YUVARLANMIŞTAN — strike sahnesindeki `skPnlRengi` `SKStrikeBicim.yuvarla(`
     okur (ham `n >= 0` karşılaştırması yok); sonuç kartının "düz" kararı da
     `yuvarla(` ile verilir (ham `< 0.005` eşiği yok).
  B3 ARAYÜZSÜZ — `SKStrikeBicim.swift` SwiftUI/UIKit import etmez (aksi hâlde
     swiftc tablosu derlenemez ve "ölçülemedi" doğar).

⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: swiftc yoksa ya da kaynak dosya bulunamazsa 2 döner.
Mutasyon (elle, DURUM.md C5h): `yuvarla`daki `y == 0 ? 0 : y` kaldırılınca
−0,0 satırı, `.rounded()` kaldırılınca −0,004 satırı KIRMIZI (ölçüldü).
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
BICIM = KAYNAK / "SK/Uyanis/SKStrikeBicim.swift"
FIYAT_DOSYASI = KAYNAK / "SK/Uyanis/SKUyanisRoot.swift"
SAHNE = KAYNAK / "SK/Uyanis/SKUyanisStrikeSahnesi.swift"
PROBE = Path(__file__).resolve().parent / "sk_strike_bicim_probe.swift"
# KARAR 52 · I1 (2026-10-03): `dolar`/`isaretliDolar` tek biçimleyiciye devreder;
# tablo onu da derler (SymbolFormatting `buyukHarf(.kod)` için BuyukHarf).
# K6 · I-K6-1: dilli yüzde/kaldıraç/bps ve `SKUyanisFiyat.metin(_:dil:)` `SKSayi`ye devreder.
SANAL_DOLAR = [KAYNAK / "SK/Cekirdek/SKSanalDolar.swift", KAYNAK / "SK/Cekirdek/SKSayi.swift",
               KAYNAK / "Extensions&Enums/SymbolFormatting.swift", KAYNAK / "Utils/BuyukHarf.swift"]
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def fiyat_kes(t: str) -> str | None:
    """`enum SKUyanisFiyat { … }` bloğu — kaynağın KENDİSİ, kopya değil."""
    m = re.search(r"\nenum SKUyanisFiyat \{.*?\n\}\n", t, flags=re.S)
    return m.group(0) if m else None


def fikstur_kos(fiyat: str) -> tuple[bool, str]:
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-bicim-") as d:
        fiyat_dosyasi = Path(d) / "SKUyanisFiyatKesit.swift"
        fiyat_dosyasi.write_text("import Foundation\n" + fiyat, encoding="utf-8")
        cikti = Path(d) / "probe"
        derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(BICIM), str(fiyat_dosyasi),
                                *map(str, SANAL_DOLAR), str(PROBE), "-o", str(cikti)], capture_output=True, text=True,
                               env=env, timeout=240)
        if derle.returncode != 0:
            return False, "derlenmedi: " + ((derle.stderr.strip().splitlines() or ["?"])[-1])
        kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=60)
    m = re.search(r"IDDIA (\d+) DUSEN (\d+)", kos.stdout)
    if kos.returncode != 0 or not m or m.group(2) != "0" or int(m.group(1)) < 20:
        dusen = [l.strip() for l in kos.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"fikstür düştü (çıkış {kos.returncode}): " + ("; ".join(dusen[:3]) or kos.stdout[-200:])
    return True, f"{m.group(1)} iddia"


def main() -> int:
    for p in (BICIM, FIYAT_DOSYASI, SAHNE, PROBE, *SANAL_DOLAR):
        if not p.is_file():
            print(f"🔴 ÖLÇÜLEMEDİ: {p.relative_to(KOK)} yok")
            return 2
    kirmizi: list[str] = []
    bicim_t = BICIM.read_text(encoding="utf-8")
    if re.search(r"^\s*import (SwiftUI|UIKit)\b", yorumsuz(bicim_t), flags=re.M):
        kirmizi.append("B3 ARAYÜZLÜ: `SKStrikeBicim.swift` SwiftUI/UIKit import ediyor — tablo derlenemez")
    fiyat = fiyat_kes(yorumsuz(FIYAT_DOSYASI.read_text(encoding="utf-8")))
    if not fiyat:
        print(f"🔴 ÖLÇÜLEMEDİ: `enum SKUyanisFiyat` {FIYAT_DOSYASI.name} içinde bulunamadı")
        return 2
    sahne = yorumsuz(SAHNE.read_text(encoding="utf-8"))
    renk = re.search(r"func skPnlRengi\([^{]*\{(.*?)\n\}", sahne, flags=re.S)
    if not renk or "SKStrikeBicim.yuvarla(" not in renk.group(1) or re.search(r"\bn\s*>=\s*0\b", renk.group(1)):
        kirmizi.append("B2 RENK HAM DEĞERDEN: `skPnlRengi` `SKStrikeBicim.yuvarla(` okumuyor (ya da ham `n >= 0`)")
    duz = re.search(r"let duz = (.*)", sahne)
    if not duz or "SKStrikeBicim.yuvarla(" not in duz.group(1) or "0.005" in duz.group(1):
        kirmizi.append("B2 DÜZ HAM EŞİKTEN: sonuç kartının `duz` kararı `yuvarla(` ile verilmiyor")
    ok, fikstur = fikstur_kos(fiyat)
    if not ok:
        kirmizi.append(f"B1 TABLO: {fikstur}")
    if kirmizi:
        print(f"🔴 STRIKE BİÇİMİ: {len(kirmizi)} ihlal")
        for k in kirmizi:
            print(f"   ✕ {k}")
        return 1
    print(f"✅ STRIKE BİÇİMİ: tablo {fikstur} · renk ve düz kararı yuvarlanmıştan · dosya arayüzsüz")
    return 0


if __name__ == "__main__":
    sys.exit(main())
