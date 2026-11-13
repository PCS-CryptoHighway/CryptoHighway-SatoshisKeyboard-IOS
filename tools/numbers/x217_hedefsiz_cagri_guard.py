#!/usr/bin/env python3
"""X217 HEDEFSİZ POZİSYON ÇAĞRISI YOK (2026-11-13) · mutasyon: x217_hedefsiz_cagri_mutasyon.py

Kök: `PositionsViewModel.refreshPositions` / `loadMorePositions` ilk satırda
`guard let status = targetStatus else { return }` ile döner. `targetStatus`suz
çağrı HİÇBİR ŞEY yüklemez — ama okuyana «liste tazelendi» der. İki yer
doğduğundan beri böyleydi (Activity `.task` · Market hasat sonrası); ikisi de
kalktı, tazeleme gerçek yollarından gelir.

H1 HEDEFSİZ ÇAĞRI YOK. Uygulama kaynağında (yorumlar ve dizeler hariç)
   `refreshPositions(` / `loadMorePositions(` ÇAĞRISININ argüman listesi
   `targetStatus:` taşır. Çok satırlı çağrı parantez eşlenerek okunur.
H2 HASAT SONRASI TAZELEME YOLU DURUR. `postHarvestProfits` başarıda
   `.gameActionPerformed` yayar ve `PositionsViewModel`in o yayını dinleyen
   sink'i önbelleği boşaltıp OPEN + CLOSED'ı yeniden çeker. (Eksiltme yasağı:
   ölü çağrı kalktı, hasat sonrası liste tazelemesi bu yoldan yaşar.)
V1 ÖLÇÜLEBİLİRLİK. İki fonksiyon tanımı okunur ve kökün `guard`ı hâlâ
   oradadır (değilse kural yeniden düşünülmeli → ÖLÇÜLEMEDİ); taranan çağrı
   sayısı ≥ 10. Eksikse ⚪ ÖLÇÜLEMEDİ (çıkış 2), yeşil sayılmaz.

Kök: `SK_X217_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X217_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
POZ = UYG / "ViewModel" / "PositionsViewModel.swift"
FONKSIYONLAR = ("refreshPositions", "loadMorePositions")
EN_AZ_CAGRI = 10
YASALAR = ("H1", "H2", "V1")


def maskele(s: str, dize: bool = True) -> str:
    """Swift yorumlarını (ve `dize` ise dize içeriklerini) boşlukla örter; satır sonları kalır."""
    out = []
    i, n = 0, len(s)
    while i < n:
        if s.startswith("//", i):
            j = s.find("\n", i)
            j = n if j < 0 else j
            out.append(" " * (j - i)); i = j
        elif s.startswith("/*", i):
            j = s.find("*/", i + 2)
            j = n if j < 0 else j + 2
            out.append(re.sub(r"[^\n]", " ", s[i:j])); i = j
        elif not dize and s[i] == '"':
            j = i + 1
            while j < n and s[j] != '"' and s[j] != "\n":
                j += 2 if s[j] == "\\" else 1
            j = min(j + 1, n)
            out.append(s[i:j]); i = j
        elif s.startswith('"""', i):
            j = s.find('"""', i + 3)
            j = n if j < 0 else j + 3
            out.append('"' + re.sub(r"[^\n]", " ", s[i + 1:j - 1]) + '"'); i = j
        elif s[i] == '"':
            j = i + 1
            while j < n and s[j] != '"' and s[j] != "\n":
                j += 2 if s[j] == "\\" else 1
            j = min(j + 1, n)
            out.append('"' + " " * max(0, j - i - 2) + '"'); i = j
        else:
            out.append(s[i]); i += 1
    return "".join(out)


def arguman(s: str, ac: int) -> str | None:
    """`(` konumundan eşleşen `)`ye kadar argüman metni."""
    d = 0
    for k in range(ac, len(s)):
        if s[k] == "(":
            d += 1
        elif s[k] == ")":
            d -= 1
            if d == 0:
                return s[ac + 1:k]
    return None


def govde(s: str, bas: str) -> str:
    i = s.find(bas)
    if i < 0:
        return ""
    j = s.find("{", i)
    d = 0
    for k in range(j, len(s)):
        if s[k] == "{":
            d += 1
        elif s[k] == "}":
            d -= 1
            if d == 0:
                return s[j:k + 1]
    return ""


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    try:
        ham = POZ.read_text(encoding="utf-8")
    except OSError as e:
        ham = ""
        yasa["V1"].append(f"`PositionsViewModel` okunamadı: {e}")
    poz = maskele(ham)
    yorumsuz = maskele(ham, dize=False)   # H2 dize değerlerini ("OPEN") okur
    for f in FONKSIYONLAR:
        g = govde(poz, f"func {f}(")
        if not g:
            yasa["V1"].append(f"`func {f}(` bulunamadı")
        elif not re.search(r"guard let status = targetStatus else \{ return \}", g):
            yasa["V1"].append(f"`{f}` kökü değişti (`guard let status = targetStatus` yok) — kural yeniden düşünülmeli")

    cagri = 0
    for dosya in sorted(UYG.rglob("*.swift")):
        try:
            s = maskele(dosya.read_text(encoding="utf-8", errors="replace"))
        except OSError as e:
            yasa["V1"].append(f"{dosya.relative_to(KOK)} okunamadı: {e}")
            continue
        for m in re.finditer(r"(?<![\w])(func\s+)?(refreshPositions|loadMorePositions)\s*\(", s):
            if m.group(1):
                continue
            arg = arguman(s, m.end() - 1)
            satir = s.count("\n", 0, m.start()) + 1
            yer = f"{dosya.relative_to(KOK)}:{satir}"
            if arg is None:
                yasa["V1"].append(f"{yer}: `{m.group(2)}(` kapanmıyor")
                continue
            cagri += 1
            if not re.search(r"\btargetStatus\s*:", arg):
                yasa["H1"].append(f"{yer}: hedefsiz `{m.group(2)}(…)` — `guard let status = targetStatus` ile hiçbir şey yüklemez")
    if cagri < EN_AZ_CAGRI:
        yasa["V1"].append(f"taranan çağrı {cagri} < {EN_AZ_CAGRI} (kaynak okunmadı mı?)")

    hasat = govde(yorumsuz, "func postHarvestProfits(")
    if not hasat:
        yasa["V1"].append("`func postHarvestProfits(` bulunamadı")
    elif not re.search(r"case \.finished:\s*NotificationCenter\.default\.post\(name: \.gameActionPerformed", hasat):
        yasa["H2"].append("`postHarvestProfits` başarıda `.gameActionPerformed` yaymıyor — hasat sonrası liste tazelenmez")
    dinle = re.search(r"publisher\(for: \.gameActionPerformed\)(.{0,600}?)\.store\(in:", yorumsuz, re.S)
    if not dinle:
        yasa["H2"].append("`PositionsViewModel` `.gameActionPerformed`i dinlemiyor")
    else:
        b = dinle.group(1)
        if "repository.invalidateAll()" not in b:
            yasa["H2"].append("`.gameActionPerformed` sink'i önbelleği boşaltmıyor")
        for st in ("OPEN", "CLOSED"):
            if not re.search(rf'refreshPositions\(targetStatus: "{st}"[^)]*forceRefresh: true\)', b):
                yasa["H2"].append(f"`.gameActionPerformed` sink'i {st} listesini zorla yenilemiyor")

    kirmizi = [(y, m) for y in YASALAR for m in yasa[y]]
    if kirmizi:
        for y, m in kirmizi:
            print(f"  ✕ {y} · {m}")
        vakum = any(y == "V1" for y, _ in kirmizi)
        print(f"{'⚪ ÖLÇÜLEMEDİ' if vakum else '🔴'} x217_hedefsiz_cagri: {len(kirmizi)} ihlal")
        return 2 if vakum else 1
    print(f"✅ x217_hedefsiz_cagri: H1 {cagri} pozisyon çağrısının hepsi hedefli · H2 hasat → `.gameActionPerformed` → OPEN + CLOSED zorla")
    return 0


if __name__ == "__main__":
    sys.exit(main())
