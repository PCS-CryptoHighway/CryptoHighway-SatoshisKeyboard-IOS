#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #447: TF 2017 son tarama 8 (aday cbad2db57) Classic LFA ray hapları (2026-11-20)

Kanıt `TF-2017-kanit/son-tarama-8-cbad2db5/` (tr/t5-L-lfa-oturum-ulti-isigi-dokun-hapina-tasiyor · en/t3-AX1-classic-lfa-ray);
M0 `M0/m0/ch-sk-m0.html` `.lfab` (yatay kapsül, `border-radius: 999px`, alt yazı `<small>`).
Kök: #443 hapları ESNEK yaptı (`.frame(minHeight: …, maxHeight: .infinity)` + rayda `.fixedSize(horizontal: false,
vertical: true)`): AX1'de üç hap ≈ 96 × 96 daire; LFA oturumunda ULTI'nin seçim ışığı (matchedGeometry kapsülü) komşu
hapa taştı. Onarım: ray SABİT geometri, yazı tavanlı ölçekle büyür.

  G1 SABİT HAP — üç hap `.frame(width: normalizeWidth(Self.rayHapGenislik), height: normalizeWidth(Self.rayHapBoyu))`;
     LFAPlayView'da `maxHeight: .infinity` ve `minHeight: normalizeWidth(Self.rayHapYuksekligi)` YOK; ray `HStack`inde
     dikey `fixedSize` YOK; `rayHapYuksekligi` 56 (L aynı), `rayHapGenislik` 94.
  G2 KAPSÜL — `rayHapBoyu`: L ve altında 56; büyürken `min(max(56, boy), rayHapGenislik * 0.8)` → hap hiçbir boyda
     daireye dönmez (yükseklik ≤ genişliğin %80'i).
  O1 TAVANLI ÖLÇEK — `rayTavani` `.extraLarge`; `rayOlcegi` = tavanlı / uygulama ölçeği, `min(1, …)`; adlar
     `.environment(\\.skYaziOlcegi, Self.rayOlcegi)` (rayda, tek yer), alt yazı puntosu ve aralığı `* Self.rayOlcegi`.
  D1 DÜZEN — büyüyen boyda ikon adın yanında: üç hapta `Self.rayUstDuzen {` (ikon + ad), `rayUstDuzen` L ve altında
     `VStackLayout`, büyüyünce `HStackLayout`; hap boyu `max(rayIkonKutusu, satir) + 2 + satir * 2 + 6` (≤ %80 sınırı G2).
  I1 IŞIK HAPTA KALIR — üç hapın arka plan `ZStack`i (seçim kapsülü `matchedGeometryEffect` + parıltı) `.clipShape(Capsule())`
     ile kendi hapına kırpılır: kayarken ya da hâl hızla değişirken ışık komşu hapa taşamaz (tarama 8 ✗1).
  A1 ALT YAZI — kesilmez, küçülmez: `minimumScaleFactor` yok, `.lineLimit(2)`, ortalı, dikey `fixedSize`.
  V1 VAKUM — dosya okunur, çıpalar bulunur.

Koşum: python3 tools/numbers/x447_lfa_ray_guard.py · Mutasyon: `x447_lfa_ray_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
LFA = KOK / "CryptoHighway/View/Main/Game/LFAPlayView.swift"
CERCEVE = ".frame(width: normalizeWidth(Self.rayHapGenislik), height: normalizeWidth(Self.rayHapBoyu))"


def yorumsuz(t: str) -> str:
    return "\n".join(s.split("//", 1)[0] for s in t.splitlines())


def blok(t: str, bas: str, son: str) -> str | None:
    i = t.find(bas)
    j = t.find(son, i + 1) if i >= 0 else -1
    return t[i:j] if 0 <= i < j else None


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("G1", "G2", "O1", "D1", "I1", "A1", "V1")}
    try:
        ham = LFA.read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 x447_lfa_ray: V1 · dosya okunamadı: {e}")
        return 1
    t = yorumsuz(ham)

    # G1
    n_cerceve = t.count(CERCEVE)
    if n_cerceve != 3:
        yasa["G1"].append(f"üç hap sabit çerçeve almıyor ({n_cerceve}/3 `{CERCEVE}`)")
    ray = yorumsuz(blok(ham, "MARK: - Action Buttons", "MARK: - Pump Animation") or "")
    if not ray:
        yasa["V1"].append("ray bölgesi (Action Buttons … Pump Animation) bulunamadı")
    if "maxHeight: .infinity" in ray:
        yasa["G1"].append("rayda esnek yükseklik (`maxHeight: .infinity`) — hap içeriğe göre uzar, ışık taşar")
    if "minHeight:" in ray:
        yasa["G1"].append("hap `minHeight` ile esnek (sabit `rayHapBoyu` olmalı)")
    rb = blok(t, "private var actionButtons: some View", ".padding(.horizontal, normalizeWidth(Self.rayPlakaKenari))")
    if rb is None:
        yasa["V1"].append("actionButtons bulunamadı")
    elif ".fixedSize(" in rb:
        yasa["G1"].append("ray `HStack`i `fixedSize` taşıyor (esnek hap boyu)")
    if "static let rayHapYuksekligi: CGFloat = 56" not in t or "static let rayHapGenislik: CGFloat = 94" not in t:
        yasa["G1"].append("hap L ölçüsü değişti (94 × 56, M0 kapsülü)")

    # G2 + O1
    o = blok(ham, "// LFA-RAY-OLCEGI:BAS", "// LFA-RAY-OLCEGI:SON")
    if o is None:
        yasa["V1"].append("LFA-RAY-OLCEGI bloğu yok")
    else:
        g = yorumsuz(o)
        if "static let rayTavani: UIContentSizeCategory = .extraLarge" not in g:
            yasa["O1"].append("ray tavanı `.extraLarge` değil")
        if "return min(1, tavanli / uygulama)" not in g or "min(kategori, rayTavani)" not in g:
            yasa["O1"].append("`rayOlcegi` tavanlı/uygulama oranı (≤ 1) değil")
        if "guard oran > 1.001 else { return rayHapYuksekligi }" not in g:
            yasa["G2"].append("L ve altında hap 56 değil")
        if "return min(max(rayHapYuksekligi, boy), rayHapGenislik * 0.8)" not in g:
            yasa["G2"].append("hap yüksekliği genişliğin %80'iyle sınırlı değil (daireye döner)")
    if rb is not None and rb.count(".environment(\\.skYaziOlcegi, Self.rayOlcegi)") != 1:
        yasa["O1"].append("ray adları tavanlı ölçeği almıyor (`skYaziOlcegi` rayda tek yer)")

    # D1
    if ray.count("Self.rayUstDuzen {") != 3:
        yasa["D1"].append(f"üç hapta ikon + ad uyarlanır düzende değil ({ray.count('Self.rayUstDuzen {')}/3)")
    if o is not None:
        g = yorumsuz(o)
        if not re.search(r"\? AnyLayout\(HStackLayout\(spacing: normalizeWidth\(4\)\)\)\s*: AnyLayout\(VStackLayout\(spacing: normalizeHeight\(2\)\)\)", g):
            yasa["D1"].append("`rayUstDuzen`: büyüyünce yan yana, L'de alt alta değil")
        if "let boy = max(rayIkonKutusu, satir) + 2 + satir * 2 + 6" not in g:
            yasa["D1"].append("hap boyu yan yana düzenin ölçüsünden hesaplanmıyor")

    # I1
    n_kirp = len(re.findall(r"\.background\(\s*ZStack \{.*?\n                \}\s*\.clipShape\(Capsule\(\)\)\s*\)", ray, re.S))
    n_isik = ray.count('.matchedGeometryEffect(id: "lfaNavIndicator", in: lfaNavSpace)')
    if n_isik != 3 or n_kirp != 3:
        yasa["I1"].append(f"seçim ışığı hapına kırpılmıyor ({n_kirp}/3 arka plan `.clipShape(Capsule())`, ışık {n_isik})")

    # A1
    ab = blok(t, "private func actionSubLabelBody(", "static let rayHapGenislik")
    if ab is None:
        yasa["V1"].append("actionSubLabelBody bulunamadı")
    else:
        if ".minimumScaleFactor(" in ab:
            yasa["A1"].append("alt yazı küçülüyor (`minimumScaleFactor`)")
        if ".lineLimit(2)" not in ab or ab.count(".lineLimit(") != 1:
            yasa["A1"].append("alt yazı en çok iki satır değil (`.lineLimit(2)`)")
        if ".fixedSize(horizontal: false, vertical: true)" not in ab or ".multilineTextAlignment(.center)" not in ab:
            yasa["A1"].append("alt yazı ortalı sarmıyor")
        if "normalize(rol.punto) * Self.rayOlcegi" not in ab or ".tracking(rol.araliki * Self.rayOlcegi)" not in ab:
            yasa["O1"].append("alt yazı tavanlı ölçeği almıyor (punto + aralık)")

    kirmizi = [(h, m) for h, l in yasa.items() for m in l]
    if kirmizi:
        print("🔴 x447_lfa_ray")
        for h, m in kirmizi:
            print(f"  {h} · {m}")
        return 1
    print(f"✅ x447_lfa_ray: {n_cerceve} hap sabit çerçeve · {len(yasa)} yasa · G1 esnek boy yok · G2 kapsül (≤ %80) · "
          f"O1 tavan XL, adlar + alt yazı aynı oran · D1 büyüyünce ikon adın yanında · I1 ışık hapında · A1 alt yazı ≤ 2 satır, küçülmez")
    return 0


if __name__ == "__main__":
    sys.exit(main())
