#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""perde_metni_guard — X131: sabit siyah perdenin üstündeki yazı temaya bağlanmaz.

Reader yükleme perdesi (`ReaderLoadingView`) ve içindeki Matrix yağmuru her temada SİYAH çizilir (X127
kuralı: perde siyah kalır). Üstündeki başlık `rdlMetin`, not ve Reader figürü `brandCyan` okuyordu; Simple/
Focus'ta ikisi de 111111 → siyah üstünde 1,1:1, yazı görünmüyordu. Yazı perdeye bağlandı: `rdlPerdeMetni`
(her temada `colorTextDark` FFFFFF) · `rdlPerdeVurgu` (her temada `brand` 2DD4A8) — Pro'nun bugünkü değeri.

  P1  `rdlPerdeMetni` / `rdlPerdeVurgu` Color.swift'te TEMADAN BAĞIMSIZ tanımlı (`etkinTema`/`palet` okumaz),
      kaynakları `colorTextDark` ve `brand` asset'i.
  P2  Perde dosyaları siyah zemini korur (`Color.black`) ve tema metin/vurgu rolü okumaz
      (`rdlMetin*`, `rdlSoluk*`, `rdlVurgu`, `brandCyan`); başlık, not, figür ve yağmurun baş harfi perde rolüyle yazılır.
  P3  AA: iki rengin siyah perde üstündeki kontrastı ≥ 4,5 (asset değerinden hesaplanır).
  P0  VAKUM: dosya, tanım ya da asset okunamazsa KIRMIZI.
Mutasyon: `tools/numbers/perde_metni_mutasyon.py`.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
C = KOK / "CryptoHighway"
RENK = C / "Extensions&Enums/Color.swift"
PERDE = C / "NewComponents/Common/ReaderLoadingView.swift"
YAGMUR = C / "View/Main/Pro/MatrixRainView.swift"
ESIK = 4.5
TEMA_ROLU = re.compile(r"\b(rdlMetin\w*|rdlSoluk\w*|rdlVurgu|brandCyan)\b")


def kod(p: Path) -> str:
    return "\n".join(re.sub(r"\s*//.*$", "", s) for s in p.read_text(encoding="utf-8").split("\n"))


def asset_hex(ad: str) -> str | None:
    dosya = re.sub(r"([A-Z])", lambda m: "-" + m.group(1).lower(), ad)   # colorTextDark → color-text-dark
    for d in [*C.rglob(f"{ad}.colorset"), *C.rglob(f"{dosya}.colorset")]:
        r = json.loads((d / "Contents.json").read_text())["colors"][0]["color"]["components"]
        return "".join(f"{int(str(r[k]), 16) if str(r[k]).startswith('0x') else round(float(r[k]) * 255):02X}"
                       for k in ("red", "green", "blue"))
    return None


def isik(h: str) -> float:
    def k(c: float) -> float:
        c /= 255
        return c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4
    r, g, b = (int(h[i:i + 2], 16) for i in (0, 2, 4))
    return 0.2126 * k(r) + 0.7152 * k(g) + 0.0722 * k(b)


def main() -> int:
    if not all(p.is_file() for p in (RENK, PERDE, YAGMUR)):
        print("🔴 P0 VAKUM — Color.swift, ReaderLoadingView ya da MatrixRainView yok.")
        return 1
    hata = []
    renk = kod(RENK)
    tanim = {}
    for ad, asset in (("rdlPerdeMetni", "colorTextDark"), ("rdlPerdeVurgu", "brand")):
        m = re.search(rf"static var {ad}: Color \{{([^}}]*)\}}", renk)
        if not m:
            print(f"🔴 P0 VAKUM — `{ad}` tanımı yok.")
            return 1
        govde = m.group(1)
        if "etkinTema" in govde or "palet" in govde:
            hata.append(f"P1 `{ad}` temaya bağlı — perde siyah kalır, üstündeki yazı da sabit kalmalı")
        if not re.fullmatch(rf"\s*(?:Color)?\.{asset}\s*", govde):
            hata.append(f"P1 `{ad}` kaynağı `{asset}` değil: `{govde.strip()}`")
        tanim[ad] = asset
    perde, yagmur = kod(PERDE), kod(YAGMUR)
    if not re.search(r"^\s*Color\.black\s*$", perde, re.M):
        hata.append("P2 ReaderLoadingView siyah zemini (`Color.black`) yok — perde temaya göçmüş")
    for p, metin in ((PERDE, perde), (YAGMUR, yagmur)):
        for no, s in enumerate(metin.split("\n"), 1):
            m = TEMA_ROLU.search(s)
            if m:
                hata.append(f"P2 {p.name}:{no} `{m.group(1)}` — siyah perde üstünde tema rolü (açık temada görünmez)")
    for beklenen, metin, ad in (("rdlPerdeMetni", perde, "başlık"), ("rdlPerdeVurgu", perde, "not/figür"),
                                ("rdlPerdeMetni", yagmur, "yağmurun baş harfi")):
        if beklenen not in metin:
            hata.append(f"P2 {ad} `{beklenen}` ile yazılmıyor")
    for ad, asset in tanim.items():
        h = asset_hex(asset)
        if not h:
            print(f"🔴 P0 VAKUM — `{asset}` asset'i okunamadı.")
            return 1
        oran = (isik(h) + 0.05) / 0.05
        if oran < ESIK:
            hata.append(f"P3 `{ad}` #{h} siyah perdede {oran:.2f}:1 < {ESIK}")
    if hata:
        for h in hata:
            print(f"  🔴 {h}")
        print(f"🔴 PERDE METNİ KIRILDI — {len(hata)} ihlal.")
        return 1
    oranlar = " · ".join(f"{a} {(isik(asset_hex(b)) + 0.05) / 0.05:.1f}:1" for a, b in tanim.items())
    print(f"✅ PERDE METNİ TUTUYOR — Reader perdesi siyah, üstündeki yazı temadan bağımsız · {oranlar}")
    return 0


sys.exit(main())
