#!/usr/bin/env python3
"""
GÖRÜNÜM SLOTU — FİKSTÜR NÖBETİ: slotun kural mantığı DERLENİR ve KOŞAR
(indeks:21.6 · 2026-09-10, ikinci tur)

═══ NİYE İKİNCİ BİR NÖBET ══════════════════════════════════════════════════
`gorunum_slotu_guard.py` METİN nöbetidir: dizeler, jetonlar, çağrı yerleri.
Kural mantığının kendisini (3/5 açar mı, nil köken kanıt mı, bırakmak nötre
mi düşer) metin ölçemez. İlk turun kendi cümlesi: *"Elimde kod var, KANIT
yok."* Bu nöbet o kanıttır: `IdentityAppearanceSlot.swift` GERÇEK dosyasıyla,
iki stub'la (`gorunum_slotu_probe_stub.swift`) ve fikstürle
(`gorunum_slotu_probe.swift`) `swiftc`ye verilir, ikili KOŞTURULUR, iddialar
sayılır. Derlenmeyen kanıt kanıt değildir; 0 iddia vakumdur.

🔴 İLK KOŞUSUNDA GERÇEK BİR KUSUR YAKALADI: `otomatikYaz(nil)` anahtarı
SİLİYORDU, `otomatikHat` silinmiş anahtarı "göç günü" sanıp yürürlükten
(= oyuncunun SEÇİMİNDEN) okuyordu ⇒ eşyası çıkarılmış oyuncunun "HÂLİ BIRAK"
komutu sessizce yutuluyor, relic satıp kapanan hâl "otomatik" kılığında
kalıyordu. Düzeltme: "" yazılır, anahtar silinmez. Mutasyon MS6 o kusuru geri
koyar ve fikstür kırmızıya döner.

═══ KAPSAM (dürüstçe) ══════════════════════════════════════════════════════
Stub, `IdentitySet`/`UserItem`in slotun dokunduğu alanlarını taşır. Gerçek
modelde bir alan adı değişirse bunu yakalayan katman `xcodebuild`dir, bu
nöbet değil ([[feedback_arac_kapsami]]). Bu nöbetin kapsamı KURALDIR.

═══ KOMUTLAR ═══════════════════════════════════════════════════════════════
  python3 tools/numbers/gorunum_slotu_fikstur_guard.py
  python3 tools/numbers/gorunum_slotu_fikstur_guard.py --slot DOSYA   # gölge slot
Çıkış kodu: derlenmedi / düştü / vakum → 1.
"""
from __future__ import annotations

import argparse
import os
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
BURASI = Path(__file__).resolve().parent
SLOT = KOK / "CryptoHighway/Components/Identity/IdentityAppearanceSlot.swift"
STUB = BURASI / "gorunum_slotu_probe_stub.swift"
PROBE = BURASI / "gorunum_slotu_probe.swift"

# VAKUM TABANI — fikstür bundan az iddia koşarsa kördür (2026-09-10: 41).
TABAN_IDDIA = 35


def derle_ve_kos(slot: Path) -> tuple[str, int, str]:
    """→ (aşama, rc, çıktı). aşama ∈ {"DERLENMEDI", "KOSTU"}."""
    dev = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
    with tempfile.TemporaryDirectory(prefix="chw-gorunum-fikstur-") as d:
        ikili = Path(d) / "probe"
        derle = subprocess.run(
            ["xcrun", "swiftc", "-O", "-parse-as-library",
             str(slot), str(STUB), str(PROBE), "-o", str(ikili)],
            capture_output=True, text=True,
            env={**os.environ, "DEVELOPER_DIR": dev}, timeout=600,
        )
        if derle.returncode != 0:
            return "DERLENMEDI", derle.returncode, (derle.stderr or derle.stdout)[-1500:]
        kos = subprocess.run([str(ikili)], capture_output=True, text=True, timeout=120)
        return "KOSTU", kos.returncode, kos.stdout + kos.stderr


def iddia_say(cikti: str) -> tuple[int, int]:
    return cikti.count("  ✓ "), cikti.count("  ✕ ")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--slot", default=str(SLOT))
    a = ap.parse_args()
    slot = Path(a.slot).resolve()

    hata: list[str] = []
    for etiket, yol in (("slot", slot), ("stub", STUB), ("probe", PROBE)):
        if not yol.is_file():
            hata.append(f"VAKUM · {etiket} dosyası YOK: {yol}")
    if hata:
        for h in hata:
            print(f"  🔴 {h}")
        print("✕ GÖRÜNÜM SLOTU FİKSTÜRÜ — ölçülecek gövde yok (vakum)")
        return 1

    asama, rc, cikti = derle_ve_kos(slot)
    if asama == "DERLENMEDI":
        print("  🔴 fikstür DERLENMEDİ (derlenmeyen kanıt kanıt değildir):")
        print(cikti)
        print("✕ GÖRÜNÜM SLOTU FİKSTÜRÜ — derlenmedi")
        return 1

    yesil, kirmizi = iddia_say(cikti)
    print(cikti.rstrip())
    if yesil + kirmizi < TABAN_IDDIA:
        hata.append(f"VAKUM · fikstür {yesil + kirmizi} iddia koştu (< {TABAN_IDDIA}) — kör")
    if rc != 0 or kirmizi:
        hata.append(f"fikstür DÜŞTÜ · {kirmizi} iddia kırmızı · rc={rc}")
    if hata:
        for h in hata:
            print(f"  🔴 {h}")
        print("✕ GÖRÜNÜM SLOTU FİKSTÜRÜ — kırmızı")
        return 1
    print(f"✅ GÖRÜNÜM SLOTU FİKSTÜR NÖBETİ — {yesil} iddia derlendi ve koştu, hepsi ayakta")
    return 0


if __name__ == "__main__":
    sys.exit(main())
