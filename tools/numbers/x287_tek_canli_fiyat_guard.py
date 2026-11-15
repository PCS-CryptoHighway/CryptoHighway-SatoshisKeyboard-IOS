#!/usr/bin/env python3
"""X287 TRAIN'DE TEK CANLI FİYAT (2026-11-15, KARAR 161 f · B113) · mutasyon: x287_tek_canli_fiyat_mutasyon.py

Kök (`TF-2017-kanit/AYRISTIRMA-SAHIPSIZ-KABUK-TRAIN-2026-11-15.md` § B113): P01 tur yokken kalıp başlığındaki büyük fiyat
Server önizlemesinin `canli.fiyat`ından 5 sn'de bir (`SKKalipTpSlTur.swift` `p01CanliFiyat`), grafiğin son değer etiketi
istemcinin soketinden 0,25 sn'de bir okunuyordu → iki canlı sayı ($0,01–$8,77 fark). Pilot P01 tek `S.price`. KARAR 161 (f):
tur yokken başlık etiketle AYNI tiki gösterir; GİRİŞ çizgisi ve önizlemenin öteki alanları sunucunun; canlı tik yokken
(ilk tike dek / akış kesikken) başlık sunucunun değeri. Aynı rol: önizlemeyi başlıkta basan bütün kalıplar (P01 · P12
`p01CanliFiyat` · P17 `fiyatSatiri`).

  S1 SAF KURAL (swiftc) — `canliEtiket` (tik uygulandı · OFFLINE · perp · son değer) ve `baslikFiyati` vaka tablosu.
  G1 GRAFİK YAYINI — `SKTrainGrafigi` etiketin canlı değerini (`gorunenMumlar.last?.close`, X272 bayrağı, OFFLINE, perp)
     `SKTrainGrafikEtiketi`ne yazar; ekrandan çıkınca düşürür; perp grafiği yazmaz.
  H1 P01 / P12 BAŞLIĞI — `p01CanliFiyat` `SKTrainEtiketOkuyucu(… acik: surenTur == nil)` içinde
     `baslikFiyati(etiket: etiket, sunucu: sunucu)`; sunucu ifadesi bugünkü (süren tur → önizleme → P12 önizleme).
  H2 P17 BAŞLIĞI — `fiyatSatiri` aynı yaprakla, sunucu `canliFiyat`; OFFLINE'da «—».
  K1 KORUMA — GİRİŞ çizgisi önizlemenin `canli.fiyat`ı · önizleme yoklaması 5 sn · P17 çizim çizgisi `canliFiyat`.
  R1 ROL TARAMASI — `SK/Train/Kalip/*.swift`ta sunucu önizlemesinin canlı fiyatı (`onizleme?.canli?.fiyat`,
     `canliFiyat.map`) doğrudan bir `Text(verbatim:`e akmaz (yeni başlık ikinci canlı sayı doğuramaz).
  P1 PERF — etiket yalnız yaprakta okunur (kalıp gövdesi `SKTrainGrafikEtiketi` okumaz); yeni `Timer` / `.publish(every`
     / `asyncAfter` / `TimelineView` yok.
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, gövdeler bulunur, swiftc koşar; değilse ⚪ (çıkış 2).

Kök: `SK_X287F_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import hashlib
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X287F_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TRAIN = UYG / "SK" / "Train" / "SKTrainGrafigi.swift"
KALIP = UYG / "SK" / "Train" / "Kalip"
TPSL = KALIP / "SKKalipTpSlTur.swift"
P17 = KALIP / "SKKalipKabulRet.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("S1", "G1", "H1", "H2", "K1", "R1", "P1", "V1")

PROBE = r"""
@main struct Probe {
    static func y(_ x: Double?) -> String { x.map { String($0) } ?? "nil" }
    static func main() {
        let S = SKTrainGrafikSunum.self
        var r: [String] = []
        for son in [64000.5, nil, 0, Double.nan] as [Double?] { for t in [false, true] { for c in [false, true] { for p in [false, true] {
            r.append(y(S.canliEtiket(son: son, canliTikUygulandi: t, cevrimdisi: c, perp: p)))
        } } } }
        for e in [64010.25, nil, 0, -1, Double.infinity] as [Double?] { for s in [63990.0, nil] as [Double?] {
            r.append(y(S.baslikFiyati(etiket: e, sunucu: s)))
        } }
        print(r.joined(separator: ","))
    }
}
"""


def beklenen() -> str:
    r = []
    for son in (64000.5, None, 0.0, float("nan")):
        for t in (False, True):
            for c in (False, True):
                for p in (False, True):
                    ok = t and not c and not p and son is not None and son == son and son > 0
                    r.append(str(son) if ok else "nil")
    for e in (64010.25, None, 0.0, -1.0, float("inf")):
        for s in (63990.0, None):
            if e is not None and e == e and e not in (float("inf"),) and e > 0:
                r.append(str(e))
            else:
                r.append(str(s) if s is not None else "nil")
    return ",".join(r)


def yorumsuz(s: str) -> str:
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


def grafik(yasa: dict[str, list[str]], s: str) -> None:
    y = yorumsuz(s)
    for c, ne in (
        ("SKTrainGrafikSunum.canliEtiket(son: gorunenMumlar.last?.close, canliTikUygulandi: canliTikUygulandi,\n"
         "                                       cevrimdisi: cevrimdisi, perp: kaynak.perp)", "etiket değeri (son mum · X272 · OFFLINE · perp)"),
        (".onChange(of: canliEtiketDegeri, initial: true) { _, f in if !kaynak.perp { SKTrainGrafikEtiketi.ortak.yaz(sembol, f) } }",
         "yayın"),
        (".onDisappear { if !kaynak.perp { SKTrainGrafikEtiketi.ortak.yaz(sembol, nil) } }", "ekrandan çıkınca düşürme"),
    ):
        if y.count(c) != 1:
            yasa["G1"].append(f"SKTrainGrafigi: {ne} yok")
    dep = govde(y, "final class SKTrainGrafikEtiketi")
    if dep is None or "func yaz(_ sembol: String, _ fiyat: Double?)" not in dep or "SKTerminalBeslemeSaati.temizle(sembol)" not in dep:
        yasa["G1"].append("SKTrainGrafikEtiketi deposu yok ya da sembolü temizlemiyor")
    oku_ = govde(y, "struct SKTrainEtiketOkuyucu")
    if oku_ is None or "icerik(acik ? sembol.flatMap { SKTrainGrafikEtiketi.ortak.oku($0) } : nil)" not in oku_:
        yasa["G1"].append("SKTrainEtiketOkuyucu tur sürerken etiketi kapatmıyor")
    if len(re.findall(r"SKTrainGrafikEtiketi\.ortak\.yaz\(", y)) != 2:
        yasa["G1"].append("etiket deposuna yayın + düşürme dışında yazılıyor")


def p01(yasa: dict[str, list[str]], s: str) -> None:
    y = yorumsuz(s)
    g = govde(y, "private var p01CanliFiyat: some View")
    if g is None:
        yasa["V1"].append("SKKalipTpSlTur: `p01CanliFiyat` gövdesi yok")
        return
    for c, ne in (
        ("let sunucu = surenTur.flatMap { SKTrainTpSlGorunurDurumu($0.gorunurDurum)?.canli?.fiyat }\n"
         "            ?? (surenTur == nil ? onizleme?.canli?.fiyat ?? p12Onizleme?.canli?.fiyat : nil)", "sunucu değeri (bugünkü sıra)"),
        ("SKTrainEtiketOkuyucu(sembol: grafikSembolu.map(SKTerminalBeslemeSaati.temizle), acik: surenTur == nil) { etiket in",
         "yaprak (grafiğin sembolü · yalnız tur yokken)"),
        ("let f = SKTrainGrafikSunum.baslikFiyati(etiket: etiket, sunucu: sunucu)", "etiket önce, sunucu yedek"),
        ("Text(verbatim: f.map { SKSanalDolar.fiyat($0, dil: AppLocale.paraDili) } ?? \"—\")", "başlık f'yi basar"),
    ):
        if c not in g:
            yasa["H1"].append(f"P01/P12 başlığı: {ne} yok")


def p17(yasa: dict[str, list[str]], s: str) -> None:
    y = yorumsuz(s)
    g = govde(y, "private var fiyatSatiri: some View")
    if g is None:
        yasa["V1"].append("SKKalipKabulRet: `fiyatSatiri` gövdesi yok")
        return
    for c, ne in (
        ("SKTrainEtiketOkuyucu(sembol: sembol.map(SKTerminalBeslemeSaati.temizle), acik: surenTur == nil) { etiket in", "yaprak"),
        ("let f = SKTrainGrafikSunum.baslikFiyati(etiket: etiket, sunucu: canliFiyat)", "etiket önce, sunucu yedek"),
        ("Text(verbatim: cevrimdisi ? \"—\" : (f.map { SKSanalDolar.fiyat($0, dil: dil) } ?? \"—\"))", "OFFLINE «—» · f"),
    ):
        if c not in g:
            yasa["H2"].append(f"P17 başlığı: {ne} yok")
    if "private var canliFiyat: Double? { gorunur?.canli?.fiyat ?? onizleme?.canli?.fiyat }" not in y:
        yasa["K1"].append("P17: sunucu `canliFiyat` değişti")
    if "if let f = canliFiyat { canliY = await cevirici.y(f) } else { canliY = nil }" not in y:
        yasa["K1"].append("P17: çizim çizgisi sunucunun `canliFiyat`ında değil")


def koruma(yasa: dict[str, list[str]], tp: str) -> None:
    y = yorumsuz(tp)
    if "if let f = o.canli?.fiyat { c.append(R.seviyeCizgisi(.giris, f)) }" not in y:
        yasa["K1"].append("P01: GİRİŞ çizgisi önizlemenin `canli.fiyat`ı değil")
    if "static let onizlemeAraligi: TimeInterval = 5\n" not in y:
        yasa["K1"].append("P01: önizleme yoklaması 5 sn değil")


def rol(yasa: dict[str, list[str]], tr: str, kodlar: dict[str, str]) -> None:
    n = 0
    for ad, s in kodlar.items():
        n += 1
        y = yorumsuz(s)
        for m in re.finditer(r"Text\(verbatim:[^\n]*(onizleme\??\.canli\??\.fiyat|canliFiyat\.map)", y):
            satir = y.count("\n", 0, m.start()) + 1
            yasa["R1"].append(f"{ad}:{satir} sunucu önizlemesinin canlı fiyatı doğrudan metinde")
        if "SKTrainGrafikEtiketi." in y:
            yasa["P1"].append(f"{ad}: kalıp gövdesi etiketi okuyor (yaprak dışı, 4 Hz gövde çizimi)")
        for desen in (r"\bTimer\.", r"\.publish\(every", r"asyncAfter"):
            if ad in ("SKKalipTpSlTur.swift", "SKKalipKabulRet.swift") and re.search(desen, y):
                yasa["P1"].append(f"{ad}: {desen}")
    if n < 10:
        yasa["V1"].append(f"Kalip dosyası {n} (< 10) — tarama kör")
    for desen in (r"\bTimer\.", r"\.publish\(every", r"asyncAfter", r"TimelineView"):
        if re.search(desen, yorumsuz(tr)):
            yasa["P1"].append(f"SKTrainGrafigi: {desen}")


def saf(yasa: dict[str, list[str]], tr: str) -> None:
    m = re.search(r"// TRAIN-GRAFIK-SAF:BAS\n(.*?)// TRAIN-GRAFIK-SAF:SON", tr, re.S)
    if not m:
        yasa["V1"].append("SKTrainGrafigi: TRAIN-GRAFIK-SAF bloğu yok")
        return
    kesim = "import Foundation\n" + m.group(1)
    ozet = hashlib.sha256((kesim + PROBE).encode()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-x287f-{ozet}"
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-x287f-") as d:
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
    c, b = k.stdout.strip().split(","), beklenen().split(",")
    if c != b:
        yanlis = [f"#{i} {x}≠{y}" for i, (x, y) in enumerate(zip(c, b)) if x != y] or [f"uzunluk {len(c)}≠{len(b)}"]
        yasa["S1"].append("vaka: " + " · ".join(yanlis[:4]))


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    tr, tp, pk = (oku(x, yasa) for x in (TRAIN, TPSL, P17))
    kodlar = {}
    for p in sorted(KALIP.glob("*.swift")):
        try:
            kodlar[p.name] = p.read_text(encoding="utf-8")
        except OSError:
            yasa["V1"].append(f"{p.name} okunamadı")
    if yasa["V1"]:
        return rapor(yasa)
    grafik(yasa, tr)
    p01(yasa, tp)
    p17(yasa, pk)
    koruma(yasa, tp)
    rol(yasa, tr, kodlar)
    saf(yasa, tr)
    return rapor(yasa)


def rapor(yasa: dict[str, list[str]]) -> int:
    print("X287 TRAIN'DE TEK CANLI FİYAT (KARAR 161 f)")
    for k in YASALAR:
        print(f"  {'✅' if not yasa[k] else ('⚪' if k == 'V1' else '🔴')} {k}" + ("" if not yasa[k] else ": " + " · ".join(yasa[k])))
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ")
        return 2
    if any(yasa[k] for k in YASALAR):
        print("🔴 KIRMIZI")
        return 1
    print(f"✅ YEŞİL · S1 swiftc {len(beklenen().split(','))} vaka · P01 + P12 + P17 başlığı · rol taraması")
    return 0


if __name__ == "__main__":
    sys.exit(main())
