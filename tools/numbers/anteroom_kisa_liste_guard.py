#!/usr/bin/env python3
"""
THE ANTEROOM ② — KISA LİSTE FİKSTÜR NÖBETİ: süzgecin kural mantığı DERLENİR ve
KOŞAR (2026-09-10, üçüncü dalga).

═══ NİYE VAR ═══════════════════════════════════════════════════════════════
`anteroom_icerik_guard.py` METİN nöbetidir (kanal · token · sözlük · mühür).
Süzgecin KENDİSİNİ — tür icat ediyor mu, aynı birimde mi sıralıyor, nil
süzgeç kimlik mi, boş liste üretebiliyor mu — metin ölçemez. İkinci dalga
süzgeci canlıya indirdi ama DERLEYEMEDİ: tam build başka bir hattın dosyasında
öldü (karne/anteroom/build-2026-09-10.log → KanitRafiView.swift:176).
"Derlenmeyen kanıt kanıt değildir." Bu nöbet o kanıttır:
  GERÇEK  CryptoHighway/Model/LFAEquipment.swift              (ItemBlueprint, UserGameItem)
  GERÇEK  CryptoHighway/Components/LFAGame/Anteroom/AnteroomShortlist.swift
  STUB    tools/numbers/anteroom_kisa_liste_probe_stub.swift  (dış uçlar)
  FİKSTÜR tools/numbers/anteroom_kisa_liste_probe.swift       (iddialar)
`swiftc`ye birlikte verilir, ikili KOŞTURULUR, iddialar sayılır. 0 iddia vakumdur.

═══ KAPSAM (dürüstçe) ══════════════════════════════════════════════════════
Stub, iki gerçek dosyanın uygulamanın geri kalanına uzanan uçlarını taşır
(SFXManager · normalize · LFAPressStyle · Color token'ları · AppLocale · TrueScale
· TierDisplayInfo · formatItemName). Gerçek uygulamada bir uç ad değiştirirse
bunu yakalayan katman `xcodebuild`dir ([[feedback_arac_kapsami]]). Bu nöbetin
kapsamı KURAL MANTIĞIDIR. LFA mekaniğine (computeStat) DOKUNMAZ, yalnız okur.

⚠ AnteroomShortlist.swift bugün (2026-09-10) git'te UNTRACKED — ana oturum
commit'lemezse bu nöbet "dosya YOK" ile kırmızı yanar. Bu doğru sinyaldir.

═══ KOMUTLAR ═══════════════════════════════════════════════════════════════
  python3 tools/numbers/anteroom_kisa_liste_guard.py
  python3 tools/numbers/anteroom_kisa_liste_guard.py --shortlist DOSYA   # gölge kopya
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
SHORTLIST = KOK / "CryptoHighway/Components/LFAGame/Anteroom/AnteroomShortlist.swift"
EQUIPMENT = KOK / "CryptoHighway/Model/LFAEquipment.swift"
STUB = BURASI / "anteroom_kisa_liste_probe_stub.swift"
PROBE = BURASI / "anteroom_kisa_liste_probe.swift"
# Büyük harf yardımcısı (sk-dil-tarama): çekirdek `buyukHarf(.kod)` çağırır; tek başına derlemede yanına alınır.
BUYUK_HARF = KOK / "CryptoHighway/Utils/BuyukHarf.swift"

# VAKUM TABANI — fikstür bundan az iddia koşarsa kördür (2026-09-10 ölçümü: 29).
TABAN_IDDIA = 26


def derle_ve_kos(shortlist: Path) -> tuple[str, int, str]:
    """→ (aşama, rc, çıktı). aşama ∈ {"DERLENMEDI", "KOSTU"}."""
    dev = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
    with tempfile.TemporaryDirectory(prefix="chw-anteroom-kisa-liste-") as d:
        ikili = Path(d) / "probe"
        derle = subprocess.run(
            ["xcrun", "swiftc", "-O", "-parse-as-library",
             str(EQUIPMENT), str(shortlist), str(BUYUK_HARF), str(STUB), str(PROBE), "-o", str(ikili)],
            capture_output=True, text=True,
            env={**os.environ, "DEVELOPER_DIR": dev}, timeout=600,
        )
        if derle.returncode != 0:
            return "DERLENMEDI", derle.returncode, (derle.stderr or derle.stdout)[-2000:]
        kos = subprocess.run([str(ikili)], capture_output=True, text=True, timeout=120)
        return "KOSTU", kos.returncode, kos.stdout + kos.stderr


def iddia_say(cikti: str) -> tuple[int, int]:
    return cikti.count("  ✓ "), cikti.count("  ✕ ")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--shortlist", default=str(SHORTLIST))
    a = ap.parse_args()
    shortlist = Path(a.shortlist).resolve()

    hata: list[str] = []
    for etiket, yol in (("shortlist", shortlist), ("equipment", EQUIPMENT), ("stub", STUB), ("probe", PROBE)):
        if not yol.is_file():
            hata.append(f"VAKUM · {etiket} dosyası YOK: {yol}")
    if hata:
        for h in hata:
            print(f"  🔴 {h}")
        print("✕ ANTEROOM KISA LİSTE FİKSTÜRÜ — ölçülecek gövde yok (vakum)")
        return 1

    asama, rc, cikti = derle_ve_kos(shortlist)
    if asama == "DERLENMEDI":
        print("  🔴 fikstür DERLENMEDİ (derlenmeyen kanıt kanıt değildir):")
        print(cikti)
        print("✕ ANTEROOM KISA LİSTE FİKSTÜRÜ — derlenmedi")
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
        print("✕ ANTEROOM KISA LİSTE FİKSTÜRÜ — kırmızı")
        return 1
    print(f"✅ ANTEROOM KISA LİSTE FİKSTÜR NÖBETİ — {yesil} iddia derlendi ve koştu, hepsi ayakta")
    return 0


if __name__ == "__main__":
    sys.exit(main())
