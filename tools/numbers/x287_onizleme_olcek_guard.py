#!/usr/bin/env python3
"""X287 GEÇERSİZ ÖNİZLEME ÇİZGİSİ ÖLÇEĞİ AÇMAZ (2026-11-15, TF 2017 B108 karesi) · mutasyon: x287_onizleme_olcek_mutasyon.py

Kök (kare `TF-2017-kanit/x286-kare/sonra/sonra-tr-b108-ret-8sn.png`): LONG formunda kâr al «1» (sunucunun reddettiği,
fiyatın yanlış tarafındaki değer) önizleme çizgisi olarak 544-b ölçek kapsamına giriyordu (`olcegeGirer` varsayılan
`true`, X269 yalnız pozisyon çizgilerini çıkardı) → ölçek 1 dolara uzanıyor, mumlar düz çizgiye iniyordu. Prototip
`PriceChart.tsx` çizgiyi `createPriceLine` ile çizer, ölçeğe katmaz; form önizlemesi hiç yoktur. Kural: sunucunun
reddedeceği önizleme (`terminal.rules.ts` `tetikSorunu`: TP long'da fiyatın üstü, short'ta altı; SL tersi; ≤ 0) ölçeğe
girmez, yine çizilir (aralık dışındaysa kırpılır). Geçerli çizgiler AYNEN.

  S1 SAF KURAL (swiftc) — `SKFiyatGrafikSunum.olcegeGirer` vaka tablosu (bayrak · taraf · canlı fiyat · çizgi fiyatı).
  B1 GRAFİK — `SKFiyatGrafigi` `TradingChart`a `olcekliCizgiler` verir; kural son mumun kapanışıyla (canlı fiyat) uygulanır.
  B2 FORM — `SKTerminalCizgiler.onizleme`: `form.tp` LONG'da `.ustunde` / SHORT'ta `.altinda`; `form.sl` tersi.
  K1 KORUMA — pozisyon çizgileri `olcegeGirer: false` (X269), kuralsız; `TradingChart` ölçeği yalnız `olcegeGirer`
     çizgilerle kapsar; Train çizgileri kural taşımaz.
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, bloklar bulunur, swiftc koşar; değilse ⚪ (çıkış 2).

Kök: `SK_X287O_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import hashlib
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X287O_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
FIYAT = UYG / "SK" / "Terminal" / "SKFiyatGrafigi.swift"
TRAIN = UYG / "SK" / "Train" / "SKTrainGrafigi.swift"
KOKU = UYG / "SK" / "Terminal" / "SKTerminalKoku.swift"
CHART = UYG / "NewComponents" / "Crypto" / "TradingChart.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("S1", "B1", "B2", "K1", "V1")

PROBE = r"""
@main struct Probe {
    static func main() {
        let S = SKFiyatGrafikSunum.self
        var r: [String] = []
        let taraflar: [SKFiyatGrafikSunum.Taraf?] = [nil, .ustunde, .altinda]
        for b in [true, false] { for t in taraflar { for c in [64700.0, nil, 0, Double.nan] as [Double?] {
            for f in [1.0, 64000.0, 64700.0, 65400.0, 0, -5, Double.infinity] {
                r.append(S.olcegeGirer(fiyat: f, bayrak: b, taraf: t, canli: c) ? "1" : "0")
            }
        } } }
        print(r.joined())
    }
}
"""


def beklenen() -> str:
    r = []
    inf, nan = float("inf"), float("nan")
    for b in (True, False):
        for t in (None, "ust", "alt"):
            for c in (64700.0, None, 0.0, nan):
                for f in (1.0, 64000.0, 64700.0, 65400.0, 0.0, -5.0, inf):
                    if not b or t is None or c is None or c != c or not (c > 0):
                        v = b
                    elif not (f == f and f not in (inf,) and f > 0):
                        v = False
                    else:
                        v = f > c if t == "ust" else f < c
                    r.append("1" if v else "0")
    return "".join(r)


def yorumsuz(s: str) -> str:
    """`//` ve `/* */` yorumlarını boşlukla örter; dize içi korunur; satır yapısı korunur."""
    out, i, n, dize = [], 0, len(s), False
    while i < n:
        c = s[i]
        if dize:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(s[i + 1]); i += 2; continue
            if c in '"\n':
                dize = False
            i += 1
        elif c == '"':
            dize = True; out.append(c); i += 1
        elif s.startswith("//", i):
            j = s.find("\n", i); j = n if j < 0 else j
            out.append(" " * (j - i)); i = j
        elif s.startswith("/*", i):
            j = s.find("*/", i + 2); j = n if j < 0 else j + 2
            out.append(re.sub(r"[^\n]", " ", s[i:j])); i = j
        else:
            out.append(c); i += 1
    return "".join(out)


def govde(s: str, bas: str) -> str | None:
    """`bas` ile başlayan bildirimin `{ … }` gövdesi (süslü sayımı)."""
    i = s.find(bas)
    if i < 0:
        return None
    j = s.find("{", i)
    if j < 0:
        return None
    d = 0
    for k in range(j, len(s)):
        if s[k] == "{":
            d += 1
        elif s[k] == "}":
            d -= 1
            if d == 0:
                return s[j:k + 1]
    return None


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError:
        yasa["V1"].append(f"{p.name} okunamadı")
        return ""




def grafik(yasa, fg: str) -> None:
    y = yorumsuz(fg)
    if "fiyatCizgileri: olcekliCizgiler," not in y or "fiyatCizgileri: cizgiler" in y:
        yasa["B1"].append("SKFiyatGrafigi: TradingChart'a kurallı çizgiler gitmiyor")
    g = govde(y, "private var olcekliCizgiler: [SKFiyatCizgisi]")
    if g is None or "let canli = mumlar.last?.close" not in g or \
            "SKFiyatGrafikSunum.olcegeGirer(fiyat: c.fiyat, bayrak: c.olcegeGirer, taraf: c.gecerliTaraf, canli: canli)" not in g:
        yasa["B1"].append("SKFiyatGrafigi: kural canlı fiyatla (son mum kapanışı) uygulanmıyor")


def form(yasa, ko: str) -> None:
    y = yorumsuz(ko)
    g = govde(y, "static func onizleme(")
    if g is None:
        yasa["V1"].append("SKTerminalKoku: `onizleme` gövdesi yok"); return
    for kim, kural in (('id: "form.tp"', "gecerliTaraf: d.secilenYon == .long ? .ustunde : .altinda"),
                       ('id: "form.sl"', "gecerliTaraf: d.secilenYon == .long ? .altinda : .ustunde")):
        i = g.find(kim)
        if i < 0:
            yasa["V1"].append(f"SKTerminalKoku: {kim} yok"); continue
        if kural not in g[i:i + 300]:
            yasa["B2"].append(f"{kim}: geçerli taraf (sunucu tetikSorunu) yok ya da ters")
    poz = g[:g.find("guard d.formSembolu")]
    if poz.count("olcegeGirer: false") != 5 or "gecerliTaraf" in poz:
        yasa["K1"].append("pozisyon çizgileri X269 kuralından çıktı")


def koruma(yasa, ch: str, tr: str) -> None:
    y = yorumsuz(ch)
    if "olcegiKapsa(istenen.filter(\\.olcegeGirer).map(\\.fiyat))" not in y:
        yasa["K1"].append("TradingChart: ölçek yalnız olcegeGirer çizgilerle kapsanmıyor")
    if "var gecerliTaraf: SKFiyatGrafikSunum.Taraf? = nil\n" not in y:
        yasa["K1"].append("SKFiyatCizgisi: gecerliTaraf yok ya da varsayılanı nil değil")
    if "gecerliTaraf" in yorumsuz(tr):
        yasa["K1"].append("Train çizgisi önizleme kuralı taşıyor")


def saf(yasa, fg: str, tr: str) -> None:
    a = re.search(r"// TRAIN-GRAFIK-SAF:BAS\n(.*?)// TRAIN-GRAFIK-SAF:SON", tr, re.S)
    b = re.search(r"// TERMINAL-GRAFIK-SAF:BAS\n(.*?)// TERMINAL-GRAFIK-SAF:SON", fg, re.S)
    if not a or not b:
        yasa["V1"].append("saf bloklar yok"); return
    kesim = "import Foundation\n" + a.group(1) + b.group(1)
    ozet = hashlib.sha256((kesim + PROBE).encode()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-x287o-{ozet}"
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-x287o-") as d:
        if not onbellek.is_file():
            (Path(d) / "saf.swift").write_text(kesim, encoding="utf-8")
            (Path(d) / "probe.swift").write_text(PROBE, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(Path(d) / "saf.swift"),
                                    str(Path(d) / "probe.swift"), "-o", str(cikti)],
                                   capture_output=True, text=True, env=env, timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}"); return
            if r.returncode != 0:
                h = [l for l in r.stderr.splitlines() if "error:" in l] or r.stderr.strip().splitlines() or ["?"]
                yasa["S1"].append(f"probe derlenmedi: {h[0][-220:]}"); return
            cikti.replace(onbellek)
        try:
            k = subprocess.run([str(onbellek)], capture_output=True, text=True, timeout=60)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"probe koşmadı: {e}"); return
    if k.returncode != 0:
        yasa["S1"].append(f"probe çöktü ({k.returncode})"); return
    c, bk = k.stdout.strip(), beklenen()
    if c != bk:
        yanlis = [i for i, (x, z) in enumerate(zip(c, bk)) if x != z]
        yasa["S1"].append(f"tablo: {len(yanlis) or 'uzunluk'} vaka yanlış (ilk {yanlis[:4]})")


def main() -> int:
    yasa = {k: [] for k in YASALAR}
    fg, tr, ko, ch = (oku(x, yasa) for x in (FIYAT, TRAIN, KOKU, CHART))
    if yasa["V1"]:
        return rapor(yasa)
    grafik(yasa, fg)
    form(yasa, ko)
    koruma(yasa, ch, tr)
    saf(yasa, fg, tr)
    return rapor(yasa)


def rapor(yasa) -> int:
    print("X287 GEÇERSİZ ÖNİZLEME ÇİZGİSİ ÖLÇEĞİ AÇMAZ")
    for k in YASALAR:
        print(f"  {'✅' if not yasa[k] else ('⚪' if k == 'V1' else '🔴')} {k}" + ("" if not yasa[k] else ": " + " · ".join(yasa[k])))
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ"); return 2
    if any(yasa[k] for k in YASALAR):
        print("🔴 KIRMIZI"); return 1
    print(f"✅ YEŞİL · S1 swiftc {len(beklenen())} vaka · form TP/SL tarafı · pozisyon çizgileri X269")
    return 0


if __name__ == "__main__":
    sys.exit(main())
