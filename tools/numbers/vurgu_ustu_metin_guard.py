#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""vurgu_ustu_metin_guard — X127-1 (X95 siyah rol notu, orkestra kabulü): `rdlVurgu` dolgusunun üstündeki yazı TEMA ROLÜDÜR.

Önce: dört yer vurgu dolgusunun üstüne sabit siyah yazıyordu (`.colorBlack` / `Color.black`). Simple/Focus'ta vurgu #111111 →
CoinDetail «Trade» CTA 1,11:1 (siyah üstüne siyah). TruePosition «Execute» ve Ayarlar › Grafik seçili hapı zemin olarak `.brand`
asset'ini (temaya bağsız #2DD4A8) kullanıyordu: yazı tek başına `vurguUstu`ya göçseydi beyaz-camgöbeği 1,89:1 olurdu → ÇİFT birlikte.
Pro birebir: `rdlVurguUstuMetin` Pro'da varlık kataloğunun `colorBlack`'i (`kartZemini` emsali); kare farkı 0 piksel (X127-547-kare).
Dayanak (KARAR 16): AI Automation L260 [00:25:10] eski renk sızıntısı taranır · L243 [01:03:11] stil tarifi tek dosyada.

  V1  `Color.rdlVurguUstuMetin`: Pro → `.colorBlack`, öteki temalar → `inkOnAccent` (palet `vurguUstu`).
  V2  Dört yer token'la yazar: CoinDetail `tradeDugmesi` (+ gövde onu çağırır) · TruePosition «Execute» yazı + kilit · ▶ şablon ·
      Ayarlar › Grafik seçili hap yazısı.
  V3  Çift: vurgu üstü yazının ZEMİNİ `rdlVurgu` (TruePosition «Execute» kapsülü · Grafik seçili hap dolgu + kenar); bu yerlerde
      `.brand` asset'i ve sabit siyah yazı (`foregroundStyle(… .colorBlack`/`Color.black`) yok. Dosyanın öteki `.brand`
      kullanımları başka rol (vurgu ikonu, tint) — bu nöbetin konusu değil (X95 notu takip).
  V4  AA: her temanın palet `vurguUstu` × `vurgu` kontrastı ≥ 4,5 (Pro: #000000 × vurgu).
  V5  Vitrin (`SKTusVitrini`, YALNIZ DEBUG) CTA'yı gerçek kurucudan çizer: `CoinDetailView.tradeDugmesi`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
C = KOK / "CryptoHighway"
RENK = C / "Extensions&Enums/Color.swift"
TEMA = C / "Extensions&Enums/SKTema.swift"
COIN = C / "View/Main/Pro/CoinDetailView.swift"
TRUE = C / "Components/Signal/TruePositionCard.swift"
GRAF = C / "Components/Settings/GraphicsSettingsView.swift"
VITR = C / "SK/Bilesen/SKTusVitrini.swift"
ESIK = 4.5


def kod(p: Path) -> str:
    return "\n".join(re.sub(r"\s*//.*$", "", s) for s in p.read_text(encoding="utf-8").split("\n"))


def parlaklik(h: str) -> float:
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    c = [x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c]
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]


def kontrast(a: str, b: str) -> float:
    x, y = sorted((parlaklik(a), parlaklik(b)), reverse=True)
    return (x + 0.05) / (y + 0.05)


def main() -> int:
    eksik = [p.name for p in (RENK, TEMA, COIN, TRUE, GRAF, VITR) if not p.exists()]
    if eksik:
        print("🔴 VAKUM: dosya yok: " + ", ".join(eksik))
        return 1
    r, coin, tru, graf, vit = kod(RENK), kod(COIN), kod(TRUE), kod(GRAF), kod(VITR)
    h: list[str] = []
    if not re.search(r"static var rdlVurguUstuMetin: Color \{\s*TemaYonetici\.ortak\.etkinTema == \.pro \? \.colorBlack : inkOnAccent\s*\}", r):
        h.append("V1 `rdlVurguUstuMetin` Pro'da `.colorBlack`, ötekilerde `inkOnAccent` değil")
    if not re.search(r"static func tradeDugmesi\(.*?\) -> CustomButton \{\s*CustomButton\(title: AppLocale\.t\(\"page\.trade\.cta\"\), bgColor: Color\.rdlVurgu, textColor: Color\.rdlVurguUstuMetin,", coin):
        h.append("V2 CoinDetail `tradeDugmesi` zemin `rdlVurgu` + yazı `rdlVurguUstuMetin` değil")
    if "Self.tradeDugmesi {" not in coin:
        h.append("V2 CoinDetail gövdesi CTA'yı `tradeDugmesi`nden kurmuyor")
    yt = tru.count("Color.rdlVurguUstuMetin")
    if yt < 4:
        h.append(f"V2 TruePosition'da `rdlVurguUstuMetin` {yt} yerde (≥ 4: kilit · yazı ×2 · ▶)")
    if not re.search(r'Image\("Play"\)\s*\.renderingMode\(\.template\)\s*\.resizable\(\)\s*\.foregroundStyle\(Color\.rdlVurguUstuMetin\)', tru):
        h.append("V2 ▶ (`Play`, #000 PDF) şablon değil ya da yazı rolünde boyanmıyor")
    if "on ? Color.rdlVurguUstuMetin" not in graf:
        h.append("V2 Ayarlar › Grafik seçili hap yazısı `rdlVurguUstuMetin` değil")
    if "foregroundStyle(isExecuteBlocked ? Color.rdlVurgu.opacity(0.4) : Color.rdlVurgu)" not in tru:
        h.append("V3 TruePosition «Execute» kapsülü `rdlVurgu` değil (yazının çifti)")
    if ".fill(on ? Color.rdlVurgu :" not in graf or "on ? Color.rdlVurgu : Color.rdlMetin.opacity(0.1)" not in graf:
        h.append("V3 Grafik seçili hap dolgu/kenar `rdlVurgu` değil (yazının çifti)")
    for ad, t in (("CoinDetail", coin), ("TruePosition", tru), ("Grafik", graf)):
        if re.search(r"foregroundStyle\([^\n]*(\.colorBlack|Color\.black)", t) or "textColor: .colorBlack" in t:
            h.append(f"V3 {ad}: sabit siyah YAZI kaldı")
    paletler = re.findall(r'case \.(\w+):\s*return SKPalet\(([^)]*)\)', kod(TEMA), re.S)
    if len(paletler) < 9:
        h.append(f"V4 palet okunamadı ({len(paletler)} tema)")
    en_dusuk = 99.0
    for tema, govde in paletler:
        v = re.search(r'vurgu: "([0-9A-Fa-f]{6})"', govde)
        u = re.search(r'vurguUstu: "([0-9A-Fa-f]{6})"', govde)
        if not v or not u:
            h.append(f"V4 {tema}: vurgu/vurguUstu okunamadı")
            continue
        ust = "000000" if tema == "pro" else u.group(1)
        k = kontrast(ust, v.group(1))
        en_dusuk = min(en_dusuk, k)
        if k < ESIK:
            h.append(f"V4 {tema}: vurgu üstü {ust} / vurgu {v.group(1)} = {k:.2f}:1 < {ESIK}")
    if "CoinDetailView.tradeDugmesi" not in vit:
        h.append("V5 vitrin CTA'yı `CoinDetailView.tradeDugmesi`nden çizmiyor")
    if h:
        print(f"🔴 vurgu_ustu_metin_guard — {len(h)} ihlal")
        for x in h:
            print("  🔴 " + x)
        return 1
    print(f"✅ vurgu_ustu_metin_guard — token Pro birebir · 4 yer + ▶ rolde · çift `rdlVurgu` (3 dosya, sabit siyah 0) · "
          f"{len(paletler)} tema AA en düşük {en_dusuk:.2f}:1 · vitrin gerçek kurucu · 5 yasa")
    return 0


if __name__ == "__main__":
    sys.exit(main())
