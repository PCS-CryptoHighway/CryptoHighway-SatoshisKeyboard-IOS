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
  P  PİYASA BAŞI TOPLANMIŞ AÇILIR (✗1 · alfa kararı 11-19 «B1») — AX1'de sabit alt blok ekranın alt yarısını tutar; baş açıkken
     grafik ≈ 80 pt görünüyor, Pozisyonlar satırı ve Kapat düğmeleri ekran dışında kalıyordu.
       P1 kural (swiftc): `Market.basToplanir` KOŞAR — baş açıkken asgari grafik + sekme pencereye sığmıyorsa toplanır;
          sığıyorsa (sınır dahil) ve herhangi bir ölçü 0 iken toplanmaz.
       P2 bağ: `acilistaBasToplanir` yalnız `basUzanir` (SK · iOS 18+), klavye kapalı ve kuruluş bitmişken; sayılar
          grafik boyu hesabıyla AYNI (boşluk 6 · asgari 180).
       P3 uygulayıcı `PiyasaBasToplayici`: oyuncu dokunana dek (`dokunuldu`), içerik hedef kadar kayabilecekken, animasyonsuz
          (`konum.scrollTo(y: h)`), iOS 17'de hiçbir şey; kaba `PiyasaBasOkuyucu`dan sonra takılır.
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
PIYASA = U / "View/Main/Market/Market.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

# (pencere, grafikTepesi, sekme, bas, bosluk, asgari, beklenen)
TOPLANMA = [
    (392, 300, 44, 160, 6, 180, True),     # AX1: kalan 42 < 180
    (546, 260, 40, 150, 6, 180, False),    # L: kalan 240
    (486, 260, 40, 150, 6, 180, False),    # sınır: kalan tam 180 → sığar
    (485, 260, 40, 150, 6, 180, True),     # sınırın 1 pt altı
    (0, 300, 44, 160, 6, 180, False),      # pencere ölçülmedi
    (392, 0, 44, 160, 6, 180, False),      # grafik tepesi ölçülmedi
    (392, 300, 0, 160, 6, 180, False),     # sekme ölçülmedi
    (392, 300, 44, 0, 6, 180, False),      # baş ölçülmedi
    (392, 300, 44, 160, 6, 0, False),      # asgari yok
]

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


def swift_kos(yasa, kaynak: str) -> dict | None:
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="x420-") as d:
        (Path(d) / "p.swift").write_text(kaynak, encoding="utf-8")
        try:
            r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(Path(d) / "p.swift"), "-o", str(Path(d) / "p")],
                               capture_output=True, text=True, env=env, timeout=600)
            if r.returncode != 0:
                yasa["V1"].append(f"swiftc derlemedi: {r.stderr.strip()[:300]}")
                return None
            c = subprocess.run([str(Path(d) / "p")], capture_output=True, text=True, timeout=60)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşmadı: {e}")
            return None
    return dict(s.split("|", 1) for s in c.stdout.splitlines() if "|" in s)


def piyasa(yasa, ham: str) -> None:
    m = re.search(r"// PIYASA-BAS-TOPLANMA:BAS\n(.*?)// PIYASA-BAS-TOPLANMA:SON", ham, re.S)
    if not m:
        yasa["V1"].append("Market: PIYASA-BAS-TOPLANMA:BAS…SON bloğu yok")
        return
    satirlar = "\n".join(
        f'    print("{i}|" + String(S.basToplanir(pencere: {a}, grafikTepesi: {b}, sekme: {c}, bas: {d}, bosluk: {e}, asgariGrafik: {f})))'
        for i, (a, b, c, d, e, f, _) in enumerate(TOPLANMA))
    cikti = swift_kos(yasa, f"import CoreGraphics\nenum S {{\n{m.group(1)}\n}}\n@main struct P {{ static func main() {{\n{satirlar}\n}} }}\n")
    if cikti is None:
        return
    for i, v in enumerate(TOPLANMA):
        if cikti.get(str(i)) != ("true" if v[6] else "false"):
            yasa["P1"].append(f"vaka {v[:6]}: beklenen {v[6]}, çıkan {cikti.get(str(i))}")
    y = yorumsuz(ham)
    if not re.search(r"private var acilistaBasToplanir: Bool \{\s*guard basUzanir, keyboard\.height == 0, kademe >= Self\.sonKademe else \{ return false \}\s*"
                     r"return Self\.basToplanir\(pencere: piyasaPencereBoyu, grafikTepesi: piyasaGrafikTepesi, sekme: piyasaSekmeBoyu,\s*"
                     r"bas: piyasaBasBoyu, bosluk: normalizeHeight\(6\), asgariGrafik: normalizeHeight\(180\)\)\s*\}", y):
        yasa["P2"].append("`acilistaBasToplanir` bağı bozuk (basUzanir · klavye kapalı · son kademe · ölçüler · 6 / 180)")
    if "let sigan = piyasaPencereBoyu - piyasaGrafikTepesi - normalizeHeight(6) - piyasaSekmeBoyu" not in y \
            or "return min(tasarim, max(normalizeHeight(180), sigan))" not in y:
        yasa["P2"].append("grafik boyu hesabının sayıları değişti (toplanma kuralıyla aynı 6 / 180 olmalı)")
    if not re.search(r"\.modifier\(PiyasaBasOkuyucu\(kayma: basKayma, etkin: cubukIcerikte\)\)\s*"
                     r"\.modifier\(PiyasaBasToplayici\(toplanir: acilistaBasToplanir, boy: piyasaBasBoyu, tepeBoslugu: normalizeHeight\(32\), asgariIcerik: piyasaAsgariIcerik, kayma: basKayma\)\)", y) \
            or y.count("PiyasaBasToplayici(") != 1:
        yasa["P3"].append("`PiyasaBasToplayici` kaba `PiyasaBasOkuyucu`dan hemen sonra, tek yerde takılmalı")
    i = y.find("struct PiyasaBasToplayici: ViewModifier")
    j = y.find("struct PiyasaBasKaymaEfekti", i)
    g = y[i:j] if 0 <= i < j else ""
    for c, ne in (("if #available(iOS 18.0, *) {\n            content.modifier(Govde(toplanir: toplanir, boy: boy, tepeBoslugu: tepeBoslugu, asgariIcerik: asgariIcerik, kayma: kayma))\n        } else {\n            content\n        }",
                   "iOS 17'de hiçbir şey yapmamalı"),
                  ("if kayma.ofset < h - 1 { konum.scrollTo(y: h) }", "kap hedefin gerisindeyken kaydırmalı (`x420_sart_guard` S3c)"),
                  (".task(id: Tetik(toplanir: toplanir, boy: boy, ust: ust, asgari: asgariIcerik))", "tetik = kural + baş + üst güvenli alan + asgari boy"),
                  (".onScrollPhaseChange { _, yeni in\n                    if yeni == .interacting { dokunuldu = true }\n                }",
                   "oyuncu dokununca toplanma bırakılmalı"),
                  ("guard toplanir, boy > 0 else { return }\n                    for _ in 0..<Self.yoklamaSayisi {\n                        if Task.isCancelled || dokunuldu { return }",
                   "kural doğruyken ve oyuncu dokunmadıysa hedefe kaydırmalı")):
        if g.count(c) != 1:
            yasa["P3"].append(f"`PiyasaBasToplayici`: {ne}")
    if "withAnimation" in g or ".animation(" in g:
        yasa["P3"].append("`PiyasaBasToplayici`: toplanmış açılış animasyonsuz olmalı")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("Y1", "Y2a", "Y2b", "Y2c", "P1", "P2", "P3", "V1")}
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
    try:
        piyasa(yasa, PIYASA.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"Market okunamadı: {e}")

    kirmizi = [(h, m) for h, l in yasa.items() for m in l]
    if kirmizi:
        print("🔴 x420_ax1")
        for h, m in kirmizi:
            print(f"  {h} · {m}")
        return 1
    n = sum(len(g) for g in AYNI) + 2 * len(FARKLI)
    print(f"✅ x420_ax1: Y1 ipucu sarar, küçülmez, söz baytı aynı (TR + EN) · Y2a katman temsilî enle · Y2b ölçü kopyası "
          f"kalıbı · Y2c swiftc {n} dizge: tick'te ölçüm yok · P1 swiftc {len(TOPLANMA)} vaka · P2 bağ · P3 dokunana dek, animasyonsuz")
    return 0


if __name__ == "__main__":
    sys.exit(main())
