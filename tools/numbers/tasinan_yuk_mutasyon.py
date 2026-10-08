#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — tasinan_yuk_guard.py

Bu şerit bir İDDİA taşıyor: *"PLAY'e bastığında motorun yüklediği şey bu."*
Sınavın işi o iddianın hangi yollardan SESSİZCE yalana dönebileceğini tek
tek denemektir — zincir kopar, şerit sökülür, çıplaklık sayıya döner,
başlık kapsam iddia eder, diller ayrışır.
"""
import hashlib
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
NOBET = Path(__file__).with_name("tasinan_yuk_guard.py")

SERIT = KAYNAK / "Components/LFAGame/Loadout/TasinanYuk.swift"
METIN = KAYNAK / "Components/LFAGame/Loadout/YukMetin.swift"
YUVA = KAYNAK / "Components/LFAGame/LFAItemEquipSection.swift"
TUS = KAYNAK / "Components/Signal/LFAButton.swift"
TR = KAYNAK / "Localization/tr.lproj/Loadout.strings"

MUTASYONLAR = [
    ("M1 zincir koptu (motor okumuyor)", "L1", TUS,
     "cpsMaxLimit: lfaVM.cpsMaxLimit,", "cpsMaxLimit: 5,"),

    ("M2 şerit motordan koptu", "L2", YUVA,
     "tapTavani: lfaVM.cpsMaxLimit,", "tapTavani: 11010,"),

    ("M3 şerit sökküldü (tanımlı ama çizilmiyor)", "L3", YUVA,
     "            TasinanYuk(", "            EmptyView(); _ = TasinanYukSOKULDU("),

    ("M4 çıplaklık sayıya döndü (ZERO LAW)", "L4", SERIT,
     "             (atesYigini ?? 0) > 0 ? TrueScale.exactAmount(atesYigini ?? 0, dil: AppLocale.paraDili) : nil,\n"
     "             (atesYigini ?? 0) <= 0),",
     "             atesYigini.map { TrueScale.exactAmount($0, dil: AppLocale.paraDili) },\n"
     "             atesYigini == nil),"),

    ("M5 tavan çıplaklığı tabandan koptu", "L4", SERIT,
     "             tapTavani <= Self.tapCiplak),", "             false),"),

    ("M6 başlık kapsam iddia etti", "L5", METIN,
     '"loadout.title": "WHAT PLAY LOADS",', '"loadout.title": "TOTAL GEAR EFFECT",'),

    ("M7 diller ayrıştı", "L6", TR,
     '"loadout.bare" = "ÇIPLAK";', '"loadout.ciplak" = "ÇIPLAK";'),
]


def sag(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()[:12] if p.exists() else "YOK"


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, (r.stdout + r.stderr).strip()


def main() -> int:
    kasa = Path(tempfile.mkdtemp(prefix="yuk-mutasyon-"))
    satir = []

    kod, cikti = kos()
    if kod != 0:
        print("🔴 M0 ZATEN KIRMIZI.\n" + cikti)
        return 1
    satir.append("M0  temiz ağaç                            → 🟢 yeşil")

    gecen = 0
    for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
        yedek = kasa / (dosya.name + "." + ad.split()[0])
        shutil.copy2(dosya, yedek)
        once = sag(dosya)
        t = dosya.read_text(encoding="utf-8")
        if eski not in t:
            satir.append(f"{ad:42s} ⚠ ÇAPA ÇÜRÜDÜ ({yasa})")
            shutil.copy2(yedek, dosya)
            continue
        dosya.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
        if sag(dosya) == once:
            satir.append(f"{ad:42s} ⚠ DOSYA DEĞİŞMEDİ — koşucu hatası ({yasa})")
            shutil.copy2(yedek, dosya)
            continue
        kod, c = kos()
        shutil.copy2(yedek, dosya)
        if kod != 0:
            ilk = next((s for s in c.splitlines() if s.startswith("🔴")), "")
            satir.append(f"{ad:42s} → 🔴 {yasa}  {ilk[:44]}")
            gecen += 1
        else:
            satir.append(f"{ad:42s} → 🟢 YEŞİL KALDI — {yasa} KÖRlük!")

    # ── KONTROLLER ───────────────────────────────────────────────────────
    kod, _ = kos()
    satir.append(f"K1  geri yükleme                          → {'🟢 yeşil' if kod == 0 else '🔴 ağaç bozuk'}")

    yedek = kasa / "K2"
    shutil.copy2(SERIT, yedek)
    SERIT.write_text(SERIT.read_text(encoding="utf-8") + "\n// zararsız yorum\n", encoding="utf-8")
    kod, _ = kos()
    shutil.copy2(yedek, SERIT)
    satir.append(f"K2  zararsız yorum                        → {'🟢 yeşil (doğru)' if kod == 0 else '🔴 yanlış alarm'}")

    # K3 — VAKUM: dosya yoksa "ihlal yok" DEME
    yedek = kasa / "K3"
    shutil.copy2(SERIT, yedek)
    SERIT.unlink()
    kod, c = kos()
    shutil.copy2(yedek, SERIT)
    vakum = kod != 0 and "V1" in c
    satir.append(f"K3  dosya YOK → vakum konuşuyor mu        → {'🟢 V1 yandı' if vakum else '🔴 sessiz kaldı — aramadım=temiz'}")

    kod, son = kos()
    satir.append(f"K4  kapanış                               → {'🟢' if kod == 0 else '🔴'} {son.splitlines()[0][:60] if son else ''}")

    print("═══ MUTASYON KARNESİ — tasinan_yuk_guard ═══\n")
    print("\n".join(satir))
    print(f"\n{gecen}/{len(MUTASYONLAR)} mutasyon kendi yasasını kırdı.")
    shutil.rmtree(kasa, ignore_errors=True)
    return 0 if gecen == len(MUTASYONLAR) and vakum else 1


_kod = main()
sys.exit(_kod)
