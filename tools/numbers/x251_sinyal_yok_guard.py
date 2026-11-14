#!/usr/bin/env python3
"""X251 «SİNYAL YOK» HATA DEĞİLDİR — Signal + Pro › Activity (2026-11-14) · mutasyon: x251_sinyal_yok_mutasyon.py

Kök (TF 2017 elle deneme S22 + S24, `TF-2017-kanit/elle-deneme/AYRISTIRMA-S7-S13-S14-S22.md`): sunucu gerçek sinyal
yokken `/intel/current` için BİLEREK 404 döner (Server X111 «dürüst boş hâl»). iOS bunu «BİLİNMİYOR · İstenen kaynak
bulunamadı · YENİDEN OKU» hata kutusuyla gösteriyor, boş değerleri 0 / «Nötr» / «0,00000000» diye dolduruyordu.

  Y1 ÜÇ HÂL AYRI — `SignalViewModel.sinyalYokMu` yalnız `APIError.server(status: 404…)` için true; `getCurrentSignal`
     hata dalı ÖNCE onu sorar (`signalData = nil`, `signalYok = true`, `signalError` yazılmaz); başka her hata
     `signalYok = false` + `signalError` (ağ yok, 5xx eski hata kutusunda kalır); değer gelince `signalYok = false`.
  Y2 SUNUM — `Signal.swift` yükleniyor dalından sonra `else if signalVM.signalYok` dalı hata dalından ÖNCE; o dal
     mevcut söz `AppLocale.t("No signals yet")` ile `EmptyListView` çizer; `isError: true` / `ZeroLaw.unknown` /
     `retry:` taşımaz.
  Y3 SÖZ MEVCUT — `"No signals yet"` anahtarı EN ve TR `Localizable.strings`te var (yeni söz uydurulmadı).
  Y4 SAYI UYDURULMAZ — `Probabilities`: makro hüküm `makroHukmu(signalVM.signalData?.mtpiValue)`, MTPI / LTPI metni
     `endeksMetni(signalVM.signalData?.{mtpi,ltpi}Value)`; ikisi de `nil`de `veriYok` («—») döner; ekrana giden
     metinde `?? 0` yok.
  Y5 İĞNE UYDURULMAZ — `Signal.swift` `TrendChart(trendValue: signalVM.signalData?.trendValue)` (`?? 0` yok);
     `TrendChart` dolguyu yalnız `if let trendValue` içinde çizer.
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, çıpalar bulunur; değilse ⚪ (çıkış 2).

Kök: `SK_X251_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X251_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
VM = UYG / "ViewModel" / "SignalViewModel.swift"
EKRAN = UYG / "View" / "Main" / "Signal" / "Signal.swift"
OLAS = UYG / "Components" / "Signal" / "Probabilities.swift"
TREND = UYG / "Components" / "Signal" / "TrendChart.swift"
SOZ = {"en": UYG / "Localization" / "en.lproj" / "Localizable.strings",
       "tr": UYG / "Localization" / "tr.lproj" / "Localizable.strings"}
YASALAR = ("Y1", "Y2", "Y3", "Y4", "Y5", "V1")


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


def govde(t: str, imza: str) -> str | None:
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
                return t[j:k + 1]
    return None


def oku(p: Path, yasa: dict) -> str:
    try:
        return yorumsuz(p.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"{p.relative_to(KOK)} okunamadı: {e}")
        return ""


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    vm, ekran, olas, trend = oku(VM, yasa), oku(EKRAN, yasa), oku(OLAS, yasa), oku(TREND, yasa)

    # Y1 — üç hâl ayrı
    if vm:
        k = govde(vm, "static func sinyalYokMu(")
        if k is None:
            yasa["V1"].append("`SignalViewModel.sinyalYokMu` bulunamadı")
        else:
            if not re.search(r"if\s+case\s+APIError\.server\(\s*status:\s*404\s*,", k):
                yasa["Y1"].append("`sinyalYokMu` yalnız `APIError.server(status: 404…)`ı sormuyor")
            if len(re.findall(r"return\s+true", k)) != 1:
                yasa["Y1"].append("`sinyalYokMu` 404 dışında da true dönebiliyor")
        g = govde(vm, "func getCurrentSignal(")
        if g is None:
            yasa["V1"].append("`getCurrentSignal` bulunamadı")
        else:
            m = re.search(r"case\s+\.failure\(let error\):(.*?)\n\s*\}\s*\n\s*\}\s*receiveValue", g, re.S)
            if not m:
                yasa["V1"].append("`getCurrentSignal` hata dalı çıpası yok")
            else:
                hd = m.group(1)
                yok = re.search(r"if\s+Self\.sinyalYokMu\(error\)\s*\{(.*?)\breturn\b", hd, re.S)
                hata = hd.find("self.signalError =")
                if not yok:
                    yasa["Y1"].append("hata dalı «sinyal yok»u (`Self.sinyalYokMu(error)` + `return`) ayırmıyor")
                else:
                    ic = yok.group(1)
                    if "self.signalYok = true" not in ic or "self.signalData = nil" not in ic:
                        yasa["Y1"].append("«sinyal yok» dalı `signalYok = true` + `signalData = nil` yazmıyor")
                    if "signalError" in ic:
                        yasa["Y1"].append("«sinyal yok» dalı `signalError` yazıyor (yine hata kutusu)")
                    if hata < 0 or hata < yok.start():
                        yasa["Y1"].append("gerçek hata `signalError`a «sinyal yok» sorusundan sonra yazılmıyor")
                if not re.search(r"self\.signalYok\s*=\s*false[\s\S]*?self\.signalError\s*=", hd[yok.end() if yok else 0:]):
                    yasa["Y1"].append("gerçek hata dalı `signalYok = false` yazmıyor (iki hâl üst üste kalır)")
            rv = g[g.find("receiveValue"):] if "receiveValue" in g else ""
            if "self?.signalYok = false" not in rv:
                yasa["Y1"].append("değer gelince `signalYok = false` yazılmıyor")

    # Y2 — sunum
    if ekran:
        i_yuk = ekran.find("if signalVM.isSignalLoading {")
        i_yok = ekran.find("} else if signalVM.signalYok {")
        i_hata = ekran.find("title: ZeroLaw.unknown")
        if i_yuk < 0 or i_hata < 0:
            yasa["V1"].append("Signal.swift yükleniyor / hata dalı çıpası yok")
        elif i_yok < 0:
            yasa["Y2"].append("Signal.swift'te `else if signalVM.signalYok` dalı yok")
        elif not (i_yuk < i_yok < i_hata):
            yasa["Y2"].append("«sinyal yok» dalı yükleniyor ile hata dalı arasında değil")
        else:
            dal = ekran[i_yok:ekran.find("} else {", i_yok)]
            if 'AppLocale.t("No signals yet")' not in dal or "EmptyListView(" not in dal:
                yasa["Y2"].append("«sinyal yok» dalı mevcut sözü (`AppLocale.t(\"No signals yet\")`) EmptyListView ile çizmiyor")
            for yasak in ("isError: true", "ZeroLaw.unknown", "retry:"):
                if yasak in dal:
                    yasa["Y2"].append(f"«sinyal yok» dalı `{yasak}` taşıyor (hata gibi görünür)")

    # Y3 — söz mevcut
    for dil, p in SOZ.items():
        try:
            t = p.read_text(encoding="utf-8")
        except OSError as e:
            yasa["V1"].append(f"{dil} Localizable okunamadı: {e}")
            continue
        if not re.search(r'^"No signals yet"\s*=\s*"[^"]+";', t, re.M):
            yasa["Y3"].append(f"{dil}: `\"No signals yet\"` anahtarı yok")

    # Y4 — sayı/hüküm uydurulmaz
    if olas:
        for parca in ("Self.makroHukmu(signalVM.signalData?.mtpiValue)",
                      "Self.endeksMetni(signalVM.signalData?.mtpiValue)",
                      "Self.endeksMetni(signalVM.signalData?.ltpiValue)"):
            if parca not in olas:
                yasa["Y4"].append(f"`{parca}` yok")
        for imza in ("static func makroHukmu(", "static func endeksMetni("):
            g = govde(olas, imza)
            if g is None:
                yasa["V1"].append(f"`{imza}` bulunamadı")
            elif not re.search(r"guard\s+let\s+\w+\s+else\s*\{\s*return\s+veriYok\s*\}", g):
                yasa["Y4"].append(f"`{imza}` nil'de `veriYok` dönmüyor")
        if not re.search(r'static\s+let\s+veriYok\s*=\s*"—"', olas):
            yasa["Y4"].append("`veriYok` «—» değil")
        for m in re.finditer(r"Text\([^\n]*\?\?\s*0", olas):
            yasa["Y4"].append(f"ekrana giden metinde `?? 0`: «{m.group(0)[:60]}»")
        if re.search(r"macroVerdictKey\(signalVM\.signalData\?\.mtpiValue\s*\?\?", olas):
            yasa["Y4"].append("makro hüküm hâlâ `?? 0`dan türüyor («Nötr» iddiası)")

    # Y5 — iğne uydurulmaz
    if ekran:
        if "TrendChart(trendValue: signalVM.signalData?.trendValue)" not in ekran:
            yasa["Y5"].append("Signal.swift TrendChart'a veri yokken değer uyduruyor (`?? 0`)")
    if trend:
        if not re.search(r"var\s+trendValue:\s*Double\?", trend):
            yasa["Y5"].append("TrendChart `trendValue` isteğe bağlı değil")
        m = re.search(r"if\s+let\s+trendValue\s*\{\s*CenterZeroBar\(", trend)
        if not m or trend.count("CenterZeroBar(") != 1:
            yasa["Y5"].append("TrendChart dolguyu `if let trendValue` dışında da çiziyor")

    print("X251 «SİNYAL YOK» HATA DEĞİLDİR (Signal + Pro › Activity)")
    for k in YASALAR:
        print(f"  {'✅' if not yasa[k] else ('⚪' if k == 'V1' else '🔴')} {k}")
        for b in yasa[k]:
            print(f"      · {b}")
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ — yeşil sayılmaz")
        return 2
    if any(yasa[k] for k in YASALAR):
        print("🔴 KIRMIZI")
        return 1
    print("✅ yeşil · üç hâl ayrı, söz mevcut, veri yokken «—»")
    return 0


if __name__ == "__main__":
    sys.exit(main())
