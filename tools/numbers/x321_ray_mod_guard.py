#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X321 · Y4: rayın mod anahtarı HER ZAMAN tam, seçili çip kenardan paylı (TF 2017 son doğrulama, 2026-11-16)

Ölçüm (`TF-2017-kanit/son-dogrulama-7629847f/tr/17a4-etkinlikler-temiz`, `17b2-ustalik-dersi-temiz`, `25-keyboard-ust`):
sağdaki çip seçilince (Fun › ETKİNLİKLER, Train › USTALIK DERSİ) soldaki mod anahtarı (RANKED / DÖJÖ / WORKSHOP) yarım,
Keyboard kökünde hiç görünmüyor; seçili çipin hapı ekranın sağ kenarına yapışık, köşesi kesik.
Kök: `SKRaySatiri.body` pil + ⓘ + ayracı çiplerle AYNI yatay `ScrollView`a koyuyordu; X265 / X313'ün seçili çipe en az
kaydırması (`scrollTo(_, anchor: nil)`) pili sola itiyordu. Çipin payı içeriğin `padding`iydi: en az kaydırma onu
görmez, çipi kabın kenarına yapıştırır.

  S  SABİT MOD — `body`de `pil` · `bilgiDugmesi` · `ayrac` `ScrollViewReader { ray in`dan ÖNCE, kaydırma kabının
     İÇİNDE DEĞİL; pil bloğu `.fixedSize(horizontal: true, vertical: false)` (sıkışmaz). Kabın içinde yalnız çipler.
  P  PAY — kaydırma kabı `.contentMargins(.leading, normalizeWidth(2), for: .scrollContent)` +
     `.contentMargins(.trailing, normalizeWidth(12), for: .scrollContent)` taşır (dinlenmede eski yerleşim: ayraç → ilk
     çip 4 + 2, son çip → kenar 12); kabın içindeki yığında `.padding(.horizontal` YOK (en az kaydırmanın görmediği pay).
  D  DOKUNMA 44 — pil bloğu da kabın kalıbıyla aşağı uzar: `.frame(height: Self.satirBoyu)` →
     `.padding(.bottom, Self.hedefTasmasi)` → `.padding(.bottom, -Self.hedefTasmasi)` (X97 · `sk_ray_37` hedefi aynen).
  V1 VAKUM — kaynak okunur; okunamayan = 🔴/ÖLÇÜLEMEDİ.

Koşum: python3 tools/numbers/x321_ray_mod_guard.py · Mutasyon: `x321_ray_mod_mutasyon.py` (SK_X321_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X321_KOK") or Path(__file__).resolve().parents[2])
RAY = KOK / "CryptoHighway" / "SK" / "Kabuk" / "SKRaySatiri.swift"


def yorumsuz(s: str) -> str:
    return "\n".join(re.sub(r"\s*//.*$", "", l) for l in s.split("\n"))


def blok(t: str, imza: str) -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[i:k + 1]
    return None


def main() -> int:
    yasa: dict[str, list[str]] = {"S": [], "P": [], "D": [], "V1": []}
    try:
        r = yorumsuz(RAY.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {RAY.name} ({e})")
        r = ""
    govde = blok(r, "var body: some View {") if r else None
    if r and govde is None:
        yasa["V1"].append("`SKRaySatiri.body` bulunamadı")
    if govde:
        okuyucu = govde.find("ScrollViewReader { ray in")
        kap = blok(govde, "ScrollView(.horizontal, showsIndicators: false)")
        if okuyucu < 0 or kap is None:
            yasa["V1"].append("rayın `ScrollViewReader` / yatay `ScrollView`ı bulunamadı")
        else:
            on = govde[:okuyucu]
            for ad in ("pil", "bilgiDugmesi", "ayrac"):
                if not re.search(rf"^\s*{ad}\s*$", on, re.M):
                    yasa["S"].append(f"`{ad}` kaydırma kabından önce (sabit blokta) değil")
                if re.search(rf"^\s*{ad}\s*$", kap, re.M):
                    yasa["S"].append(f"`{ad}` kaydırma kabının İÇİNDE (çipe kayınca mod anahtarı yarım kalır)")
            if not re.search(r"ayrac\s*\}\s*\.padding\(\.leading, normalizeWidth\(12\)\)\s*\.frame\(height: Self\.satirBoyu\)\s*"
                             r"\.padding\(\.bottom, Self\.hedefTasmasi\)\s*\.padding\(\.bottom, -Self\.hedefTasmasi\)\s*"
                             r"\.fixedSize\(horizontal: true, vertical: false\)", on):
                yasa["D"].append("pil bloğu `satirBoyu` + `hedefTasmasi` kalıbıyla aşağı genişleyip sıkışmaz (`fixedSize`) değil")
            if ".padding(.horizontal" in kap:
                yasa["P"].append("çip payı kabın içindeki yığının `padding`i (en az kaydırma görmez, çip kenara yapışır)")
            sonra = govde[govde.find(kap) + len(kap):]
            for kenar, pay in (("leading", "2"), ("trailing", "12")):
                if not re.match(r"\s*\.padding\(\.bottom, -Self\.hedefTasmasi\)(\s*\.contentMargins\(\.(?:leading|trailing), normalizeWidth\(\d+\), for: \.scrollContent\)){2}", sonra) \
                        or f".contentMargins(.{kenar}, normalizeWidth({pay}), for: .scrollContent)" not in sonra[:400]:
                    yasa["P"].append(f"kaydırma kabı `.contentMargins(.{kenar}, normalizeWidth({pay}), for: .scrollContent)` taşımıyor")
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x321_ray_mod:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    sabit = sum(1 for ad in ("pil", "bilgiDugmesi", "ayrac") if re.search(rf"^\s*{ad}\s*$", govde[:govde.find("ScrollViewReader")], re.M))
    paylar = re.findall(r"\.contentMargins\(\.(leading|trailing), normalizeWidth\((\d+)\)", govde)
    print(f"✅ x321_ray_mod: S {sabit}/3 öğe (pil · ⓘ · ayraç) kaydırma kabının dışında, sabit · P çip payı kabın içerik "
          f"kenar payı ({' · '.join(f'{k} {v}' for k, v in paylar)}) · D pil bloğu 44 dokunma kalıbında · 1 dosya okundu")
    return 0


if __name__ == "__main__":
    sys.exit(main())
