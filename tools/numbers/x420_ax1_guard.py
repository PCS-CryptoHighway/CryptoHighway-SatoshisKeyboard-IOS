#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X420: TF 2017 son tarama 4 (aday bbadec94) AX1 ✗Y1 · ✗Y2 (#259, 2026-11-19)

Kanıt `TF-2017-kanit/son-tarama-bbadec94/RAPOR.md:38-39`; kareler `TF-2017-kanit/x420-ax1/`.

  Y1 COIN SEÇ İPUCU — Pro › Coin Seç sayfasının ipucu AX1'de «… BTC · ETH · S...» diye kesiliyordu (`.lineLimit(1)` +
     `.minimumScaleFactor(0.85)`). İpucu sığmazsa SARAR, küçülmez: `Text(AppLocale.t("pro.coinSelect.tip"))` zincirinde
     `.fixedSize(horizontal: false, vertical: true)` var, `.lineLimit(` ve `.minimumScaleFactor(` yok. Söz baytı aynı
     (TR + EN, `Localizable.strings`).
  Y2 PRO TUTARI — fiyat kartında 24 saat değişim tutarının («-$1.072,69») son hanesi bir karede kesikti: tutarın eni
     rakama göre değişir (orantılı rakam), tick'te çerçeve eski enden yeniye yürürken kendi katmanı (`drawingGroup`)
     yeni rakamı eski ende kırpıyordu.
       Y2a katman TEMSİLÎ enle kurulur: `.frame(minWidth: tutarDogal …, alignment: .leading)` geçiş animasyonundan SONRA,
           `.skKendiKatmani()`dan ÖNCE.
       Y2b ölçü kopyası (X417 kalıbı): `Text(Self.olcuDizgesi(tutarMetni))` + çizimle AYNI yazı (`Self.tutarYazisi`, tek
           site) + `.monospacedDigit()` + `.fixedSize()` + `.hidden()` + `onGeometryChange` → `tutarDogal`. Canlı metin
           (`Text(tutarMetni)`) ölçülmez.
       Y2c tick'te ölçüm YOK (swiftc): `olcuDizgesi` KOŞAR — aynı biçimli tutarlar (TR «-$1.072,69» · «-$1.051,12» ·
           «-$1.111,11» · «-$1.999,99»; EN «-$1,072.69» …) TEK dizge verir (ölçülen metin değişmez → `onGeometryChange`
           tetiklenmez); hane / işaret / «—» değişince dizge değişir (ölçü yenilenir). Dizgede rakam yalnız «0».
  V1 VAKUM — dosyalar okunur, swiftc koşar; okunamayan = 🔴.

Koşum: python3 tools/numbers/x420_ax1_guard.py · Mutasyon: `x420_ax1_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
U = KOK / "CryptoHighway"
PRO = U / "View/Main/Terminal/CryptoView.swift"
KART = U / "NewComponents/Crypto/CoinValue.swift"
TR = U / "Localization/tr.lproj/Localizable.strings"
EN = U / "Localization/en.lproj/Localizable.strings"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

SOZ = {
    TR: '"pro.coinSelect.tip" = "İpucu: Pro sekmesine tekrar dokun — BTC · ETH · SOL döner";',
    EN: '"pro.coinSelect.tip" = "Tip: tap Pro tab again to cycle BTC · ETH · SOL";',
}

# Aynı biçim → tek dizge (tick ölçüm tetiklemez)
AYNI = [
    ["-$1.072,69", "-$1.051,12", "-$1.111,11", "-$1.999,99", "-$1.000,00"],
    ["-$1,072.69", "-$1,051.12", "-$1,111.11"],
    ["+$312,40", "+$111,11", "+$999,99"],
    ["$0,00", "$9,99"],
]
# Biçim değişir → dizge değişir (ölçü yenilenir)
FARKLI = [("-$1.072,69", "-$999,99"), ("-$1.072,69", "+$1.072,69"), ("-$1.072,69", "—"), ("$9,99", "$10,00"),
          ("-$1.072,69", "-$1,072.69")]


def yorumsuz(t: str) -> str:
    return "\n".join(s.split("//", 1)[0] for s in t.splitlines())


def davranis(yasa, kart: str) -> None:
    m = re.search(r"static func olcuDizgesi\(_ s: String\) -> String \{[^\n]*\}", kart)
    if not m:
        yasa["V1"].append("CoinValue: `olcuDizgesi` tek satır gövdesiyle bulunamadı")
        return
    tum = [s for g in AYNI for s in g] + [s for a, b in FARKLI for s in (a, b)]
    satirlar = "\n".join(f'    print("{i}|" + S.olcuDizgesi("{s}"))' for i, s in enumerate(tum))
    kaynak = f"enum S {{\n    {m.group(0)}\n}}\n@main struct P {{ static func main() {{\n{satirlar}\n}} }}\n"
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="x420-") as d:
        (Path(d) / "p.swift").write_text(kaynak, encoding="utf-8")
        try:
            r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(Path(d) / "p.swift"), "-o", str(Path(d) / "p")],
                               capture_output=True, text=True, env=env, timeout=600)
            if r.returncode != 0:
                yasa["V1"].append(f"swiftc derlemedi: {r.stderr.strip()[:300]}")
                return
            c = subprocess.run([str(Path(d) / "p")], capture_output=True, text=True, timeout=60)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşmadı: {e}")
            return
    cikti = {}
    for s in c.stdout.splitlines():
        if "|" in s:
            i, v = s.split("|", 1)
            cikti[int(i)] = v
    if len(cikti) != len(tum):
        yasa["V1"].append(f"probe {len(cikti)}/{len(tum)} satır bastı")
        return
    dizge = dict(zip(tum, (cikti[i] for i in range(len(tum)))))
    for g in AYNI:
        if len({dizge[s] for s in g}) != 1:
            yasa["Y2c"].append(f"aynı biçimli tutarlar ayrı dizge veriyor (tick'te yeniden ölçülür): {g} → {[dizge[s] for s in g]}")
    for a, b in FARKLI:
        if dizge[a] == dizge[b]:
            yasa["Y2c"].append(f"biçimi farklı tutarlar aynı dizge veriyor (ölçü yenilenmez): {a} · {b} → {dizge[a]}")
    for s, v in dizge.items():
        if re.search(r"[1-9]", v) or len(v) != len(s):
            yasa["Y2c"].append(f"dizge temsilî değil (rakam «0» olmalı, boy aynı): {s} → {v}")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("Y1", "Y2a", "Y2b", "Y2c", "V1")}
    try:
        pro = yorumsuz(PRO.read_text(encoding="utf-8"))
        kart = yorumsuz(KART.read_text(encoding="utf-8"))
        soz = {p: p.read_text(encoding="utf-8") for p in SOZ}
    except OSError as e:
        print(f"🔴 x420_ax1: V1 · dosya okunamadı: {e}")
        return 1

    # Y1 — ipucu sarar
    i = pro.find('Text(AppLocale.t("pro.coinSelect.tip"))')
    j = pro.find("Spacer()", i)
    if i < 0 or j < 0 or pro.count('AppLocale.t("pro.coinSelect.tip")') != 1:
        yasa["V1"].append("CryptoView: ipucu metni tek yerde bulunamadı")
    else:
        zincir = pro[i:j]
        if ".fixedSize(horizontal: false, vertical: true)" not in zincir:
            yasa["Y1"].append("ipucu sarmıyor (`.fixedSize(horizontal: false, vertical: true)` yok)")
        if ".lineLimit(" in zincir or ".skTekSatir()" in zincir:
            yasa["Y1"].append("ipucu satır sınırı taşıyor (AX1'de kesilir)")
        if ".minimumScaleFactor(" in zincir:
            yasa["Y1"].append("ipucu küçülüyor (`.minimumScaleFactor`) — sığmazsa sarar, küçülmez")
        if ".multilineTextAlignment(.leading)" not in zincir:
            yasa["Y1"].append("ipucu sarınca sola yaslı değil")
    for p, satir in SOZ.items():
        if soz[p].count(satir) != 1:
            yasa["Y1"].append(f"{p.parent.name}: `pro.coinSelect.tip` sözü değişmiş (bayt aynı kalmalı)")

    # Y2 — tutar
    a = kart.find("Text(tutarMetni)")
    b = kart.find("Text(yuzdeMetni)", a)
    if kart.count("Text(tutarMetni)") > 1:
        yasa["Y2b"].append("canlı tutar metni birden çok yerde (ölçü kopyası canlı metni ölçmemeli: tick'te ölçüm)")
    elif a < 0 or b < 0:
        yasa["V1"].append("CoinValue: tutar metni bulunamadı")
    else:
        z = kart[a:b]
        cerceve = ".frame(minWidth: tutarDogal > 0 ? tutarDogal : nil, alignment: .leading)"
        ic, ik, ia = z.find(cerceve), z.find(".skKendiKatmani()"), z.find(".animation(.easeInOut(duration: 0.3), value: change)")
        if ic < 0:
            yasa["Y2a"].append("tutar katmanı temsilî enle kurulmuyor (`.frame(minWidth: tutarDogal …)` yok)")
        elif not (0 <= ia < ic < ik):
            yasa["Y2a"].append("temsilî en çerçevesi geçiş animasyonundan sonra ve `.skKendiKatmani()`dan önce olmalı")
        if z.count(".skKendiKatmani()") != 1:
            yasa["Y2a"].append("tutar tek katmanda değil")
        if not z.startswith("Text(tutarMetni)\n                        .font(Self.tutarYazisi)"):
            yasa["Y2b"].append("tutarın çizim yazısı `Self.tutarYazisi` değil (ölçü kopyasıyla tek site)")
        if not re.search(r"\.background\(alignment: \.leading\) \{\s*Text\(Self\.olcuDizgesi\(tutarMetni\)\)\s*"
                         r"\.font\(Self\.tutarYazisi\)\s*\.monospacedDigit\(\)\s*\.fixedSize\(\)\s*\.hidden\(\)\s*"
                         r"\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.size\.width \} action: \{ tutarDogal = \$0 \}\s*\}", z):
            yasa["Y2b"].append("ölçü kopyası kalıbı bozuk (temsilî dizge · aynı yazı · eş genişlikli rakam · kısıtsız · gizli · `tutarDogal`)")
        if z.count("onGeometryChange") != 1:
            yasa["Y2b"].append("tutar bloğunda tek ölçüm olmalı (canlı metin ölçülmez)")
    if kart.count("private static var tutarYazisi: Font { .inter(normalize(13), weight: .regular) }") != 1:
        yasa["Y2b"].append("`tutarYazisi` tek site değil ya da yazı değişti (13 pt regular)")
    if kart.count("tutarDogal = ") != 1 or "@State private var tutarDogal: CGFloat = 0" not in kart:
        yasa["Y2b"].append("`tutarDogal` tek yerden yazılmalı (ölçü kopyası)")

    davranis(yasa, kart)

    kirmizi = [(h, m) for h, l in yasa.items() for m in l]
    if kirmizi:
        print("🔴 x420_ax1")
        for h, m in kirmizi:
            print(f"  {h} · {m}")
        return 1
    n = sum(len(g) for g in AYNI) + 2 * len(FARKLI)
    print(f"✅ x420_ax1: Y1 ipucu sarar, küçülmez, söz baytı aynı (TR + EN) · Y2a katman temsilî enle · Y2b ölçü kopyası "
          f"kalıbı · Y2c swiftc {n} dizge: tick'te ölçüm yok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
