#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #513 (denetci-3 RET, alfa 2026-11-26): `rdlYazi(_:punto:)` İZİN LİSTESİ.

`rdlYazi(_:punto:)` rolün puntosunu yüzeye özel değiştirir (ağırlık · aralık · kasa rolden). Rol kuralını delen bir kapı
olmasın diye depo genelinde yalnız İZİNLİ yerlerde kullanılır. Bugün: Classic LFA rayının üç hap başlığı
(`LFAPlayView.swift`, resmi CH 1.3 `LFAPlayView.swift:643,688,765` 9 pt; SK kabuğu `eylem` 10).

  P1 İZİN — her `rdlYazi(… punto: …)` çağrısı `IZIN` listesindeki (dosya, satır metni) çiftine uyar; listede olmayan
     dosya ya da metin (ör. çıplak sayı `punto: 8`) KIRMIZI. Yeni kullanım = gerekçeli issue + bu listeye satır.
  P2 SAYI — izinli her çiftin sayısı listedekiyle aynı (rayda dördüncü bir başlık da kırmızı).
  V1 VAKUM — tanım (`func rdlYazi(_ rol: RDLYaziRolu, punto: CGFloat)`) bulunur; Swift dosyası taranır.

Satır numarası yerine satırın METNİ izinlidir: 2000 satırlık dosyada her düzenleme numarayı kaydırır; rapor dosya:satır basar.
Koşum: python3 tools/numbers/x513_punto_izin_guard.py · Mutasyon: `x513_punto_izin_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
TANIM = "func rdlYazi(_ rol: RDLYaziRolu, punto: CGFloat)"
CAGRI = re.compile(r"\.rdlYazi\([^()\n]*\bpunto:")

# (dosya, satırın kırpılmış metni) → izinli sayı
IZIN: dict[tuple[str, str], int] = {
    ("CryptoHighway/View/Main/Game/LFAPlayView.swift", ".rdlYazi(.eylem, punto: rayBaslikPuntosu)"): 3,
}


def main() -> int:
    yasa: dict[str, list[str]] = {"P1": [], "P2": [], "V1": []}
    sayim: dict[tuple[str, str], list[str]] = {}
    tanim_var = False
    n_dosya = 0
    for p in sorted(KAYNAK.rglob("*.swift")):
        n_dosya += 1
        try:
            satirlar = p.read_text(encoding="utf-8").splitlines()
        except OSError as e:
            yasa["V1"].append(f"{p} okunamadı: {e}")
            continue
        rel = p.relative_to(KOK).as_posix()
        for i, s in enumerate(satirlar, 1):
            kod = s.split("//", 1)[0]
            if TANIM in kod:
                tanim_var = True
                continue
            if not CAGRI.search(kod):
                continue
            anahtar = (rel, kod.strip())
            if anahtar not in IZIN:
                yasa["P1"].append(f"{rel}:{i} izinsiz `rdlYazi(…, punto:)` — `{kod.strip()}`")
            sayim.setdefault(anahtar, []).append(f"{rel}:{i}")
    if n_dosya < 100:
        yasa["V1"].append(f"yalnız {n_dosya} Swift dosyası tarandı")
    if not tanim_var:
        yasa["V1"].append("`rdlYazi(_:punto:)` tanımı bulunamadı (çapa)")
    for anahtar, n in IZIN.items():
        bulunan = sayim.get(anahtar, [])
        if len(bulunan) != n:
            yasa["P2"].append(f"{anahtar[0]} `{anahtar[1]}` {len(bulunan)} kez, izin {n}")
    kirmizi = [(h, m) for h, l in yasa.items() for m in l]
    if kirmizi:
        print("🔴 x513_punto_izin")
        for h, m in kirmizi:
            print(f"  {h} · {m}")
        return 1
    yerler = " · ".join(y for l in sayim.values() for y in l)
    print(f"✅ x513_punto_izin: {n_dosya} Swift dosyası · `rdlYazi(…, punto:)` yalnız izinli yerlerde ({yerler})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
