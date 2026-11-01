#!/usr/bin/env python3
"""ALT ŞERİT BORCU — MANDAL. Tek ölçüyü kullanan ekran sayısı GERİ GİDEMEZ.

═══ NİYE VAR — BİR GÜNDE BEŞ KEZ AYNI KUSUR ═══════════════════════════════
Yüzen sekme şeridi içeriğin ÜSTÜNDE durur ve yer AYIRMAZ. Bu yüzden her ekran
kendi alt payını EL YORDAMIYLA yazmış — ve 2026-09-12'de açılan ekranların
BEŞİNDE DE o sayı yetersizdi:

  · GÜN DEFTERİ   70 → kapanış paragrafı kesildi
  · KAYIT SALONU  70 → kapanış paragrafı kesildi
  · CÜZDAN        32 → eşya kartı kesildi
  · GÜNLÜK GÖREV  40 → 🔴 GÜNÜN ANA DÜĞMESİ kesildi
  · KERVAN         — → kaydırma bağlamı hiç yoktu (ayrı kusur, aynı dip)

Ölçülen örtü ~84pt. Tek ölçü `AltSeritAcikligi.pay` ile çakıldı.

═══ NİYE KIRMIZI BİR YASA DEĞİL, BİR MANDAL ═══════════════════════════════
"Elle yazılmış her alt pay kırmızıdır" diyen bir yasa YANLIŞ ALARM MAKİNESİ
olurdu: bir dosyadaki `.padding(.bottom, …)` çağrılarının çoğu iç bileşenlere
aittir ve kaydırma KUYRUĞU değildir. Statik tarama ikisini ayıramaz — ayıran
tek şey KAREDİR (`scripts/alt-kare.sh`).

⇒ Bu yüzden yasa şudur: **tek ölçüyü kullanan hedef sayısı ASLA AZALMAZ.**
  Borç görünür, tek yönlü erir, ve eriyen her kalem bir KAREYLE doğrulanmış
  olur. Sessizce geri gidemez.

Y1 · `AltSeritAcikligi` kullanan hedef sayısı ≥ TABAN.
Y2 · VAKUM — yönlendiriciden en az `EN_AZ_HEDEF` hedef çıkarılmalı.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
ROUTER = KOK / "CryptoHighway/Routing/MainFlowRouter.swift"
TABAN_DOSYASI = Path(__file__).with_name("alt_serit_taban.txt")

EN_AZ_HEDEF = 50


def kod(metin: str) -> str:
    return "\n".join(satir.split("//")[0] for satir in metin.splitlines())


# Mandal/taban yazımı yalnız `--yaz` ile; `--ilk-olcum` yalnız olmayan tabanı kurar — süit salt-okur (tools/ortak/yazim_kapisi.py, 2026-11-01).
import os as _os, sys as _sys  # noqa: E401,E402
_sys.path.insert(0, _os.path.join(_os.path.dirname(_os.path.abspath(__file__)), "..", "ortak"))
import yazim_kapisi  # noqa: E402
yazim_kapisi.kur()


def main() -> int:
    if not ROUTER.exists():
        print(f"🔴 Y2 · VAKUM: yönlendirici yok ({ROUTER})")
        return 1

    router = ROUTER.read_text(encoding="utf-8")
    adlar = {
        m.group(1)
        for m in re.finditer(r"^\s*case \.[A-Za-z]+(?:\([^)]*\))?:\s*([A-Z][A-Za-z0-9_]*)\s*\(",
                             router, re.M)
    }
    if len(adlar) < EN_AZ_HEDEF:
        print(f"🔴 Y2 · VAKUM: {len(adlar)} hedef çıkarıldı (en az {EN_AZ_HEDEF}) — tarama KÖR.")
        return 1

    swiftler = {p.stem: p for p in (KOK / "CryptoHighway").rglob("*.swift")}
    kullanan, borclu = [], []
    for ad in sorted(adlar):
        p = swiftler.get(ad)
        if p is None:
            continue
        (kullanan if "AltSeritAcikligi" in kod(p.read_text(encoding="utf-8")) else borclu).append(ad)

    taban = int(TABAN_DOSYASI.read_text(encoding="utf-8").strip()) if TABAN_DOSYASI.exists() else 0

    if len(kullanan) < taban:
        print(f"🔴 ALT ŞERİT MANDALI KIRILDI — tek ölçüyü kullanan hedef {len(kullanan)} < "
              f"taban {taban}. Bir ekran tek ölçüden KOPARILMIŞ.")
        return 1

    if len(kullanan) > taban:
        TABAN_DOSYASI.write_text(f"{len(kullanan)}\n", encoding="utf-8")
        print(f"✅ ALT ŞERİT MANDALI — borç eridi: {taban} → {len(kullanan)}, taban kilitlendi "
              f"({len(borclu)} hedef hâlâ elle pay taşıyor)")
        return 0

    print(f"✅ ALT ŞERİT MANDALI TUTUYOR — {len(kullanan)} hedef tek ölçüde = taban {taban}; "
          f"{len(borclu)} hedef hâlâ elle pay taşıyor (borç DONUK, erimesi BACKLOG)")
    return 0


sys.exit(main())
