#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — işaretsiz yüzde TEK biçimleyici (P08 KUYRUK #5 · DENETIM-INIS-IP08b Z4)

`%`ın dile göre yeri (EN sonda · TR önde, CLDR) yalnız `SKSayi.yuzdeYeri`nde yazılır; işaretsiz yüzde yalnız
`SKSayi.yuzdeIsaretsiz` ile basılır. 1db707b2'de aynı üç satır on yerde elle kopyalanmıştı.

  A  TEK YER    — `CryptoHighway/**.swift`ta `? "%" + x : x + "%"` üçlüsü (ya da aynı satırda iki ayrı `"%"` literali)
                  yalnız `SK/Cekirdek/SKSayi.swift`te; ikinci kopya kırmızı.
  B  KABLO      — on eski kopyanın yerinde tek biçimleyici çağrısı, hane/girdi 1db707b2 ile AYNI (P03 `magnitude`,
                  TP/SL `4 : 2`, sinyal `0...1`, P05 `0`, cümle `h`, KB `2`).
  C  BAYT       — probe (swiftc, gerçek `SKSayi.swift`) 9 çağrı biçimi × 15 girdi × EN/TR = 270 satır = fikstür.
                  3456f975'te fikstür 1db707b2 kopyalarının gövdesiyle (`-D ONCE`) üretildi (bayt değişmedi);
                  sk-yuzde-isaret'te yalnız TR negatif 10 satır bilerek değişti (`%-1,20` → `-%1,20`, DURUM).
                  X368'de yalnız sonlu olmayan girdinin 32 satırı bilerek değişti (`—%` / `%—` → `—`; bilinmeyen yüzde birimsiz).
  D  TR EKSİ    — kanonik TR negatif yüzde `-%1,60` (Server `yuzdeMetni` · pilot `CK.yuzde` · `SKSayi.yuzde`/`bps`):
                  probe TR çıktısında ve TR `Localizable.strings` değerlerinde `%-` dizisi yok; `yuzdeYeri` eksiyi öne alır.
  V  VAKUM      — dosyalar okunur, swiftc koşar; yoksa ÖLÇÜLEMEDİ (2).
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = Path(os.environ.get("SK_TRAIN_KOK") or BURASI.parents[1])
UYG = KOK / "CryptoHighway"
EV = UYG / "SK/Cekirdek/SKSayi.swift"
PROBE = BURASI / "sk_yuzde_tek_probe.swift"
FIKSTUR = BURASI / "sk_yuzde_tek_fikstur.txt"
CEKIRDEK = [EV, UYG / "SK/Cekirdek/SKSanalDolar.swift", UYG / "SK/Cekirdek/SKKlavyeMerdiveni.swift",
            UYG / "SK/Uyanis/SKStrikeBicim.swift", UYG / "Extensions&Enums/SymbolFormatting.swift", UYG / "Utils/BuyukHarf.swift"]
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
TR_STR = UYG / "Localization/tr.lproj/Localizable.strings"

# (dosya, fonksiyon başı, gövdede ZORUNLU alt dize)
KABLO = [
    ("SK/Train/SKP08Karnesi.swift", "static func yuzde(_ p: Double, _ hane: Int, _ dil: SKParaDili) -> String {",
     "SKSayi.yuzdeIsaretsiz(p, dil: dil, hane: hane)"),
    ("SK/Train/SKKalipKarnesi.swift", "static func yuzde(_ p: Double) -> String {", "SKSayi.yuzdeIsaretsiz(p, dil: dil, hane: 2)"),
    ("SK/Train/SKP07Karnesi.swift", "static func yuzde(_ p: Double, _ hane: Int, _ dil: SKParaDili) -> String {",
     "SKSayi.yuzdeIsaretsiz(p, dil: dil, hane: hane)"),
    ("SK/Train/SKKarne.swift", 'case "yuzde":', "SKSayi.yuzdeIsaretsiz(n, dil: dil, hane: h)"),
    ("SK/Train/SKP03Parcalari.swift", "static func yuzde(_ p: Double, hane: Int, dil: SKParaDili) -> String {",
     "SKSayi.yuzdeIsaretsiz(p.magnitude, dil: dil, hane: hane)"),
    ("SK/Train/SKP05Parcalari.swift", "case .yuzde(let p):", "SKSayi.yuzdeIsaretsiz(p, dil: dil, hane: 0)"),
    ("SK/Train/SKDefterSunum.swift", "static func yuzde(_ sayiMetni: String, dil: SKParaDili) -> String {",
     "SKSayi.yuzdeYeri(sayiMetni, dil: dil)"),
    ("SK/Train/Kalip/SKKalipSinyal.swift", "private static func yuzde(_ r: Double) -> String {",
     "SKSayi.yuzdeIsaretsiz(r, dil: AppLocale.paraDili, hane: 0...1)"),
    ("Components/CryptoMarket/TpSlPosition.swift", "private func roomText(_ band: TpSlBand) -> String {",
     "SKSayi.yuzdeIsaretsiz(pct, dil: AppLocale.paraDili, hane: pct < 0.01 ? 4 : 2)"),
    ("Components/Proving/ProvingLedgerView.swift", "private func oranYazisi(_ ham: String) -> String {",
     'SKSayi.yuzdeYeri(dil == .tr ? s.replacingOccurrences(of: ".", with: ",") : s, dil: dil)'),
]
# P03: sonlu değilse «—» (kopyanın guard'ı) korunur.
P03_GUARD = 'guard p.isFinite else { return "—" }'
UCLU = re.compile(r'\?\s*"%"\s*\+[^\n]*:[^\n]*\+\s*"%"')
IKI = re.compile(r'"%"\s*\+.*\+\s*"%"')   # iki ayrı `"%"` literali (KanonikYuzde'nin tek TR dalı değil)


def govde(metin: str, bas: str, satir: int = 10) -> str:
    i = metin.find(bas)
    return "" if i < 0 else "\n".join(metin[i:].split("\n")[:satir])


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in "ABCDV"}
    for p in [*CEKIRDEK, PROBE, FIKSTUR, TR_STR]:
        if not p.is_file():
            yasa["V"].append(f"yok: {p}")

    # A — tek yer
    for p in sorted(UYG.rglob("*.swift")):
        if p == EV:
            continue
        for n, s in enumerate(p.read_text(encoding="utf-8", errors="replace").split("\n"), 1):
            if s.lstrip().startswith("//"):
                continue
            if UCLU.search(s) or IKI.search(s):
                yasa["A"].append(f"{p.relative_to(UYG)}:{n} `%` yeri elle (tek yer SKSayi.yuzdeYeri): {s.strip()}")
    if EV.is_file():
        ev = EV.read_text(encoding="utf-8")
        g = govde(ev, "public static func yuzdeYeri(_ govde: String, dil: SKParaDili) -> String {", 4)
        if 'dil == .tr ? "%" + govde : govde + "%"' not in g:
            yasa["A"].append("SKSayi.yuzdeYeri gövdesi değişmiş / yok")
        if 'if govde == "—" { return govde }' not in g:   # X368: bilinmeyen gövde `%` almaz
            yasa["A"].append("SKSayi.yuzdeYeri bilinmeyen gövdeye («—») `%` ekliyor (X368)")
        g = govde(ev, "public static func yuzdeIsaretsiz(_ p: Double, dil: SKParaDili, hane: ClosedRange<Int>) -> String {", 3)
        if "yuzdeYeri(sayi(p, hane: hane, dil: dil), dil: dil)" not in g:
            yasa["A"].append("SKSayi.yuzdeIsaretsiz(hane: ClosedRange) gövdesi değişmiş / yok")
        g = govde(ev, "public static func yuzdeYeri(_ govde: String, dil: SKParaDili) -> String {", 3)
        if 'if govde.hasPrefix("-") { return "-" + yuzdeYeri(String(govde.dropFirst()), dil: dil) }' not in g:
            yasa["D"].append("SKSayi.yuzdeYeri eksiyi `%`ın önüne almıyor")
    if TR_STR.is_file():
        for n, s in enumerate(TR_STR.read_text(encoding="utf-8").split("\n"), 1):
            d = s.split("=", 1)
            if len(d) == 2 and "%-" in d[1].replace("%%", "%"):
                yasa["D"].append(f"tr Localizable.strings:{n} TR değerinde `%-` (kanonik `-%`): {s.strip()[:120]}")

    # B — kablo
    for rel, bas, ister in KABLO:
        p = UYG / rel
        if not p.is_file():
            yasa["V"].append(f"yok: {rel}")
            continue
        g = govde(p.read_text(encoding="utf-8"), bas)
        if not g:
            yasa["V"].append(f"{rel}: `{bas}` bulunamadı")
        elif ister not in g:
            yasa["B"].append(f"{rel}: `{bas}` tek biçimleyiciye bağlı değil / hane değişti (`{ister}` yok)")
        elif rel.endswith("SKP03Parcalari.swift") and P03_GUARD not in g:
            yasa["B"].append(f"{rel}: sonlu olmayan girdi «—» guard'ı düştü")

    # C — bayt
    if not yasa["V"]:
        with tempfile.TemporaryDirectory() as d:
            cikti = Path(d) / "probe"
            try:
                r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", *map(str, CEKIRDEK), str(PROBE), "-o", str(cikti)],
                                   capture_output=True, text=True, env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR}, timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V"].append(f"swiftc koşmadı: {e}")
                r = None
            if r is not None and r.returncode != 0:
                yasa["C"].append("probe derlenmedi: " + "\n".join(l for l in r.stderr.split("\n") if "error" in l)[:600])
            elif r is not None:
                gercek = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=60).stdout.split("\n")
                bek = FIKSTUR.read_text(encoding="utf-8").split("\n")
                if len([x for x in bek if x]) != 270:
                    yasa["V"].append(f"fikstür satırı {len([x for x in bek if x])} (270 olmalı)")
                for b in gercek:
                    if b.split("|")[1:2] == ["tr"] and "%-" in b:
                        yasa["D"].append(f"TR çıktısında `%-`: `{b}`")
                for a, b in zip(bek, gercek):
                    if a != b:
                        yasa["C"].append(f"bayt değişti: önce `{a}` · sonra `{b}`")
                if len(bek) != len(gercek):
                    yasa["C"].append(f"satır sayısı: önce {len(bek)} · sonra {len(gercek)}")

    if yasa["V"]:
        print("⚠️ sk_yuzde_tek ÖLÇÜLEMEDİ:\n  " + "\n  ".join(yasa["V"]))
        return 2
    kirmizi = [f"{k}: {m}" for k in "ABCD" for m in yasa[k]]
    if kirmizi:
        print("🔴 sk_yuzde_tek:\n  " + "\n  ".join(kirmizi[:20]))
        return 1
    print(f"✅ sk_yuzde_tek: A `%` yeri tek (SKSayi.yuzdeYeri) · B kablo {len(KABLO)} yer · C bayt 270/270 = fikstür · D TR eksi `-%` (`%-` 0)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
