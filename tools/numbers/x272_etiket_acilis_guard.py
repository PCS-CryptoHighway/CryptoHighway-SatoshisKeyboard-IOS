#!/usr/bin/env python3
"""X272 GRAFİK AÇILIŞINDA SON DEĞER ETİKETİ (2026-11-15) · mutasyon: x272_etiket_acilis_mutasyon.py

Kök (TF 2017 ara doğrulama 9e5a3dcf, `TF-2017-kanit/ara-dogrulama-9e5a3dcf/RAPOR.md` Q8, kareler 33 · 36): Pro grafiği açılınca
son değer etiketi birkaç saniye sunucu geçmişinin son kapanışını (yaşı bilinmeyen eski sayı) PARLAK yazıyordu — 1G
64.312,21 ↔ başlıktaki canlı 64.376,41; «Tümü» 64.330,01 ↔ 64.465,63. `MarketViewModel` yanıtı `candles`a aynen yazar
(son nokta geçmiş), başlık `lastPrice` zaten canlıdır ve tik yalnız fiyat DEĞİŞİNCE (`price != lastPrice`) son mumu
ezer; ilk tike dek LWC etiketi eski kapanışta. KARAR 97: ekranda yaşı bilinmeyen eski sayı canlı gibi durmaz. Emsal
X267 (`SKTrainGrafikSunum.sonDegerSoluk`) · X249 (`TradingChart.sonDegerSolukHex`). Aynı rol: canlı tikle beslenen her
`TradingChart` — Pro (`CryptoView`, SK + Classic), Pro coin ayrıntısı (`CoinDetailView`), SK Terminal + Arena + LSA
(`SKFiyatGrafigi`), Train (`SKTrainGrafigi`).

  A1 PRO MODELİ — `MarketViewModel.canliTikUygulandi` (`@Published private(set)`, `false` doğar); `start` mumları
     boşaltınca ve yanıt mumları yazmadan önce `false`; `applyTickToCandles` son mumu yazmadan önce `true`.
  A2 PRO ÇAĞRISI — `CryptoView` ve `CoinDetailView` `TradingChart`ı
     `sonDegerSolukHex: marketVM.canliTikUygulandi ? nil : SKGrafikCanlilikKatmani.solukRenk` ile kurar.
  R1 ROL TARAMASI — `CryptoHighway` içindeki HER `TradingChart(` çağrısı `sonDegerSolukHex:` verir (yeni yüzey
     etiket kuralını unutamaz).
  B1 SK SARMALAYICILARI — `SKFiyatGrafigi` ve `SKTrainGrafigi`: `@State canliTikUygulandi = false`; görünür + önde olunca
     (`onChange(of: etkin)`) ve piyasanın / anahtarın ilk yüklemesinde `false`; tik kararı `.yok` değilse `true`;
     `SKTrainGrafikSunum.sonDegerSoluk(… canliTikUygulandi: canliTikUygulandi)` ile çağrılır (Terminal `perp: false`).
  S1 SAF KURAL (swiftc) — `sonDegerSoluk` 32 vakalık doğruluk tablosu: OFFLINE → `false` (seri zaten soluk); değilse
     `sonIslem || !canliTikUygulandi || (perp && canliMark == nil)`.
  P1 PERF — değişen dosyalarda yeni `Timer` / `.publish(every` / `asyncAfter` / `TimelineView` yok (yeni yoklama yok).
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, gövdeler bulunur, swiftc koşar; değilse ⚪ (çıkış 2).

Kök: `SK_X272_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X272_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
MODEL = UYG / "ViewModel" / "MarketViewModel.swift"
PRO = UYG / "View" / "Main" / "Terminal" / "CryptoView.swift"
DETAY = UYG / "View" / "Main" / "Pro" / "CoinDetailView.swift"
FIYAT = UYG / "SK" / "Terminal" / "SKFiyatGrafigi.swift"
TRAIN = UYG / "SK" / "Train" / "SKTrainGrafigi.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("A1", "A2", "R1", "B1", "S1", "P1", "V1")
PRO_SOLUK = "sonDegerSolukHex: marketVM.canliTikUygulandi ? nil : SKGrafikCanlilikKatmani.solukRenk"

PROBE = r"""
@main struct Probe {
    static func main() {
        var r: [String] = []
        for c in [false, true] { for s in [false, true] { for p in [false, true] { for m in [false, true] { for t in [false, true] {
            let v = SKTrainGrafikSunum.sonDegerSoluk(sonIslem: s, cevrimdisi: c, perp: p, canliMark: m ? 64000.5 : nil,
                                                     canliTikUygulandi: t)
            r.append(v ? "1" : "0")
        } } } } }
        print(r.joined())
    }
}
"""


def beklenen() -> str:
    r = []
    for c in (False, True):
        for s in (False, True):
            for p in (False, True):
                for m in (False, True):
                    for t in (False, True):
                        r.append("1" if (not c and (s or not t or (p and not m))) else "0")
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


def cagrilar(s: str, ad: str) -> list[str]:
    """`ad(` çağrılarının dengeli parantez içi (yorumsuz metinde)."""
    sonuc = []
    for m in re.finditer(rf"(?<![\w.]){ad}\(", s):
        d = 0
        for k in range(m.end() - 1, len(s)):
            if s[k] == "(":
                d += 1
            elif s[k] == ")":
                d -= 1
                if d == 0:
                    sonuc.append(s[m.end():k])
                    break
    return sonuc


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError:
        yasa["V1"].append(f"{p.name} okunamadı")
        return ""


def model(yasa: dict[str, list[str]], m: str) -> None:
    if not re.search(r"@Published private\(set\) var canliTikUygulandi = false\n", m):
        yasa["A1"].append("`canliTikUygulandi` yok ya da `false` doğmuyor")
    st = govde(m, "func start(")
    tik = govde(m, "private func applyTickToCandles(")
    if st is None or tik is None:
        yasa["V1"].append("MarketViewModel: `start` / `applyTickToCandles` gövdesi yok")
        return
    st, tik = yorumsuz(st), yorumsuz(tik)
    if not re.search(r"self\.candles = \[\]\n\s*if canliTikUygulandi \{ canliTikUygulandi = false \}\n", st):
        yasa["A1"].append("`start` mumları boşaltınca bayrağı düşürmüyor")
    i = st.find("self.candles = response.data.map")
    j = st.find("if self.canliTikUygulandi { self.canliTikUygulandi = false }")
    if i < 0:
        yasa["V1"].append("MarketViewModel: yanıt yazımı (`self.candles = response.data.map`) yok")
    elif j < 0 or j > i:
        yasa["A1"].append("yanıt mumları yazılırken bayrak düşmüyor (eski kapanış parlak kalır)")
    g = tik.find("guard let lastIndex = self.candles.indices.last")
    t = tik.find("if !canliTikUygulandi { canliTikUygulandi = true }")
    w = min([k for k in (tik.find("self.candles.append("), tik.find("self.candles[lastIndex] =")) if k >= 0] or [-1])
    if g < 0 or w < 0:
        yasa["V1"].append("MarketViewModel: `applyTickToCandles` çapaları yok")
    elif not (g < t < w):
        yasa["A1"].append("tik son mumu yazarken bayrak `true` olmuyor (etiket soluk kalır) ya da mum yokken de oluyor")
    if re.search(r"canliTikUygulandi = true", yorumsuz(m).replace(tik, "")):
        yasa["A1"].append("bayrak tik dışında bir yerde `true` oluyor")


def pro(yasa: dict[str, list[str]], ad: str, s: str) -> None:
    c = [x for x in cagrilar(yorumsuz(s), "TradingChart") if "marketVM.candles" in x]
    if len(c) != 1:
        yasa["V1"].append(f"{ad}: `TradingChart(candles: marketVM.candles …)` çağrısı {len(c)} (beklenen 1)")
        return
    if PRO_SOLUK not in c[0]:
        yasa["A2"].append(f"{ad}: son değer etiketi açılışta canlı tik yokken soluk değil")


def rol(yasa: dict[str, list[str]]) -> None:
    n = 0
    for p in sorted(UYG.rglob("*.swift")):
        if p.name == "TradingChart.swift":
            continue
        try:
            s = yorumsuz(p.read_text(encoding="utf-8"))
        except OSError:
            continue
        for c in cagrilar(s, "TradingChart"):
            n += 1
            if "sonDegerSolukHex:" not in c:
                yasa["R1"].append(f"{p.relative_to(KOK)}: `TradingChart(` `sonDegerSolukHex:` vermiyor")
    if n == 0:
        yasa["V1"].append("hiç `TradingChart(` çağrısı bulunamadı")


def sarmalayici(yasa: dict[str, list[str]], ad: str, s: str, anahtar: str, tik_fn: str, cagri: str) -> None:
    y = yorumsuz(s)
    if "@State private var canliTikUygulandi = false\n" not in y:
        yasa["B1"].append(f"{ad}: `@State canliTikUygulandi = false` yok")
    if ".onChange(of: etkin) { _, e in if e, canliTikUygulandi { canliTikUygulandi = false } }" not in y:
        yasa["B1"].append(f"{ad}: görünür + önde olunca açılış yeniden sayılmıyor")
    yk = govde(y, "private func yukle() async")
    tf = govde(y, f"private func {tik_fn}(")
    if yk is None or tf is None:
        yasa["V1"].append(f"{ad}: `yukle` / `{tik_fn}` gövdesi yok")
        return
    if not re.search(rf"if {anahtar}, canliTikUygulandi \{{ canliTikUygulandi = false \}}\n\s*if {anahtar} \{{", yk):
        yasa["B1"].append(f"{ad}: ilk yüklemede bayrak düşmüyor")
    if not re.search(r"if karar != \.yok, !canliTikUygulandi \{ canliTikUygulandi = true \}\n\s*switch karar \{", tf):
        yasa["B1"].append(f"{ad}: tik uygulanınca bayrak `true` olmuyor")
    if len(re.findall(r"canliTikUygulandi = true", y)) != 1:
        yasa["B1"].append(f"{ad}: bayrak tik dışında da `true` oluyor")
    if cagri not in y:
        yasa["B1"].append(f"{ad}: `sonDegerSoluk` çağrısı bayrağı vermiyor")


def saf(yasa: dict[str, list[str]], tr: str) -> None:
    m = re.search(r"// TRAIN-GRAFIK-SAF:BAS\n(.*?)// TRAIN-GRAFIK-SAF:SON", tr, re.S)
    if not m:
        yasa["V1"].append("SKTrainGrafigi: TRAIN-GRAFIK-SAF bloğu yok")
        return
    kesim = "import Foundation\n" + m.group(1)
    ozet = hashlib.sha256((kesim + PROBE).encode()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-x272-{ozet}"
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-x272-") as d:
        if not onbellek.is_file():
            (Path(d) / "saf.swift").write_text(kesim, encoding="utf-8")
            (Path(d) / "probe.swift").write_text(PROBE, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(Path(d) / "saf.swift"),
                                    str(Path(d) / "probe.swift"), "-o", str(cikti)],
                                   capture_output=True, text=True, env=env, timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return
            if r.returncode != 0:
                h = [l for l in r.stderr.splitlines() if "error:" in l] or r.stderr.strip().splitlines() or ["?"]
                yasa["S1"].append(f"probe derlenmedi: {h[0][-220:]}")
                return
            cikti.replace(onbellek)
        try:
            k = subprocess.run([str(onbellek)], capture_output=True, text=True, timeout=60)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"probe koşmadı: {e}")
            return
    if k.returncode != 0:
        yasa["S1"].append(f"probe çöktü ({k.returncode})")
        return
    cikan, bek = k.stdout.strip(), beklenen()
    if cikan != bek:
        yanlis = [i for i, (a, b) in enumerate(zip(cikan, bek)) if a != b]
        yasa["S1"].append(f"doğruluk tablosu: {len(yanlis) or 'uzunluk'} vaka yanlış (ilk {yanlis[:4]})")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    m, p, dt, fg, tr = (oku(x, yasa) for x in (MODEL, PRO, DETAY, FIYAT, TRAIN))
    if yasa["V1"]:
        return rapor(yasa)
    model(yasa, m)
    pro(yasa, "CryptoView", p)
    pro(yasa, "CoinDetailView", dt)
    rol(yasa)
    sarmalayici(yasa, "SKFiyatGrafigi", fg, r"yukluSembol != sembol", "sonMumuGuncelle",
                "perp: false, canliMark: nil,\n"
                "                                                                            canliTikUygulandi: canliTikUygulandi)")
    sarmalayici(yasa, "SKTrainGrafigi", tr, r"yukluAnahtar != anahtar", "tikUygula",
                "perp: kaynak.perp, canliMark: kaynak.canliMark,\n"
                "                                                                            canliTikUygulandi: canliTikUygulandi)")
    saf(yasa, tr)
    for x, s in ((MODEL, m), (PRO, p), (DETAY, dt), (FIYAT, fg), (TRAIN, tr)):
        for desen in (r"\bTimer\.", r"\.publish\(every", r"asyncAfter", r"TimelineView"):
            if re.search(desen, yorumsuz(s)):
                yasa["P1"].append(f"{x.name}: {desen} (yeni periyodik iş)")
    return rapor(yasa)


def rapor(yasa: dict[str, list[str]]) -> int:
    print("X272 GRAFİK AÇILIŞINDA SON DEĞER ETİKETİ")
    for k in YASALAR:
        print(f"  {'✅' if not yasa[k] else ('⚪' if k == 'V1' else '🔴')} {k}" + ("" if not yasa[k] else ": " + " · ".join(yasa[k])))
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ")
        return 2
    if any(yasa[k] for k in YASALAR):
        print("🔴 KIRMIZI")
        return 1
    print("✅ YEŞİL · S1 swiftc 32 vaka · R1 her TradingChart çağrısı")
    return 0


if __name__ == "__main__":
    sys.exit(main())
