#!/usr/bin/env python3
"""
SK UYANIŞ KAPISI NÖBETİ — kapı TEK noktada, kaynağı CANLI (M1-C, 2026-09-24)
══════════════════════════════════════════════════════════════════════════════

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
Uyanış kapısı (`SKUyanisKapisi.acik`) "yeni oyuncu"yu Classic'in KENDİ
işaretinden okur: `RootView` Onboarding bitişinde `welcomeCarouselPending =
true` yazar. O ekran değişir ya da yazım silinirse kapı SESSİZCE hiç açılmaz —
derleme geçer, hiçbir ekran kırılmaz, uyanış kimseye çıkmaz (orkestra
denetimi 2026-09-24). Ayrıca kapı kuralı Reader kararında AÇIK: cihaz işareti
mi, hesap başına sunucu kaydı mı (`GET /sk/onboarding`). Karar gelene kadar
kural TEK noktada durmalı ki değiştiği gün tek yerde değişsin.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  U1 KAYNAK CANLI — `SK/Uyanis` DIŞINDA en az bir yer `welcomeCarouselPending`
     anahtarına `true` yazar. Sıfır = kapının yeni-oyuncu kaynağı öldü.
  U2 TEK SORU — `SKUyanisKapisi.acik` uygulamada TEK yerden sorulur
     (`AppCoordinator`). İkinci soran kapı kuralını ikiye böler.
  U3 TEK ANAHTAR — `"sk_uyanis"` dizesi yalnız `SKUyanisKapisi.swift`te ve
     `HesapKapsami.swift`in sınıflandırmasında geçer.

⚠ ÖLÇMEDİĞİ: kapının DOĞRU kişiye açıldığını (o bir Reader kararı ve bir
  kare işi). Yalnız kuralın tek noktada ve kaynağının yaşıyor olduğunu.
⚠ VAKUM: kapı dosyası ya da `AppCoordinator` yoksa 1 (bakılamayan temiz değil).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
KAPI = KAYNAK / "SK/Uyanis/SKUyanisKapisi.swift"
KOORDINATOR = KAYNAK / "Coordinators/AppCoordinator.swift"
HESAP = KAYNAK / "Service/HesapKapsami.swift"
UYANIS = KAYNAK / "SK/Uyanis"

YAZIM = re.compile(r'set\(\s*true\s*,\s*forKey:\s*"welcomeCarouselPending"\s*\)')
SORU = re.compile(r"\bSKUyanisKapisi\.acik\b")
ANAHTAR = re.compile(r'"sk_uyanis"')


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def main() -> int:
    for p in (KAPI, KOORDINATOR, HESAP):
        if not p.is_file():
            print(f"🔴 VAKUM: {p.relative_to(KOK)} yok — bakılamayan kapı temiz sayılmaz.")
            return 1
    yazanlar, soranlar, anahtarlar = [], [], []
    for p in sorted(KAYNAK.rglob("*.swift")):
        t = yorumsuz(p.read_text(encoding="utf-8", errors="replace"))
        rel = str(p.relative_to(KOK))
        if UYANIS not in p.parents and YAZIM.search(t):
            yazanlar.append(rel)
        if p != KAPI:
            soranlar += [rel] * len(SORU.findall(t))
        if ANAHTAR.search(t):
            anahtarlar.append(rel)

    kirmizi = []
    if not yazanlar:
        kirmizi.append("U1 KAYNAK ÖLDÜ: `welcomeCarouselPending = true` yazan yer yok — "
                       "uyanış kapısı hiç açılmaz (Classic Onboarding değişti mi?)")
    if soranlar != [str(KOORDINATOR.relative_to(KOK))]:
        kirmizi.append(f"U2 TEK SORU BOZUK: `SKUyanisKapisi.acik` soranlar {soranlar} "
                       "(beklenen yalnız AppCoordinator)")
    izinli = {str(KAPI.relative_to(KOK)), str(HESAP.relative_to(KOK))}
    fazla = sorted(set(anahtarlar) - izinli)
    if fazla or str(KAPI.relative_to(KOK)) not in anahtarlar:
        kirmizi.append(f"U3 TEK ANAHTAR BOZUK: `\"sk_uyanis\"` şurada: {sorted(set(anahtarlar))}")

    yayinda = re.search(r"static let yayinda\s*=\s*(true|false)", KAPI.read_text(encoding="utf-8"))
    print(f"ⓘ UYANIŞ KAPISI: kaynak yazımı {len(yazanlar)} ({', '.join(yazanlar) or '—'}) · "
          f"soran {len(soranlar)} · anahtar dosyası {len(set(anahtarlar))} · "
          f"yayinda={yayinda.group(1) if yayinda else '?'}")
    if kirmizi:
        print(f"🔴 UYANIŞ KAPISI: {len(kirmizi)} ihlal")
        for k in kirmizi:
            print(f"   ✕ {k}")
        return 1
    print(f"✅ UYANIŞ KAPISI: {len(soranlar)} soru noktası · {len(yazanlar)} canlı "
          f"yeni-oyuncu kaynağı · anahtar {len(set(anahtarlar))} dosyada")
    return 0


if __name__ == "__main__":
    sys.exit(main())
