#!/usr/bin/env python3
"""HAM SEMBOL EKRANDA YOK NÖBETİ — `USDT` eki oyuncuya çıkmaz (X153, 2026-11-13)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 X133-b tur başlığını kısa ada bağladı («ROUND 1 / 1 BTC»); başlık olmayan liste hücreleri hâlâ sunucunun ham sembolünü
 (`BTCUSDT`) basıyordu: P02 sinyal satırları · P03 çağrı · tpSlTur defteri · P08 «son» satırı ve pozisyon başlığı · P07
 karnesi · Events soru başlığı. Rol kuralı: aynı rol (coin adı) tek söz — her yerde kısa ad (`BTC`), tek kaynak
 `SKDefterSunum.kisaAd`. Terminal ve Coin zaten kısa adla doğar (`SKPazarListesi.semboller` · `coinSymbol`).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  K1 ROL — `CryptoHighway/SK/**/*.swift` içinde her ekran yolunun (`Text(` · `String(format:` · `AppLocale.t(` ·
     `SKCoinMetin.t(` · `accessibilityLabel(` · `accessibilityValue(` ·
     `metin:` çağrı etiketi — tanım/tip değil) argüman kapsamında geçen sembol alanı (`sembol` · `sym` ·
     `symbol`, etiket olarak değil değer olarak) bir kısaltıcının (`kisaAd(` · `kisa(` · `temizle(` · `tabanSembol(`)
     içindedir — ya da aşağıdaki ONAYLI listede gerekçesiyle durur. Kapsam parantez dengesiyle satır aşar; dize içi
     `\\(…)` değerleri de sayılır. ONAYLI'daki her giriş en az bir isabetle eşleşir (bayat istisna kırmızı).
  D1 DAVRANIŞ — `SKDefterSunum.kisaAd` kaynaktan kesilir, swiftc ile derlenip koşar: `BTCUSDT → BTC` · `1000PEPEUSDT →
     1000PEPE` · `USDT → USDT` · `BTC → BTC` · `"" → ""` · `ETHBTC → ETHBTC` (yalnız sondaki USDT düşer).
  V1 VAKUM — taranan dosya ≥ ASGARI_DOSYA · ekran yolu ≥ ASGARI_YOL · sembol değeri taşıyan yol ≥ ASGARI_SEMBOLLU ·
     kısaltıcıdan geçen ≥ ASGARI_KISA; işlev ya da derleyici yoksa kırmızı (ölçülemedi ≠ yeşil).

═══ NASIL YANILIR ═════════════════════════════════════════════════════════
 · Sembol önce başka adlı bir değişkene alınıp (`let ad = t.sembol`) sonra basılırsa K1 görmez; bugün böyle yol yok
   (X153 taraması: `let … = ….sembol` atamaları ekrana gitmiyor). Sunucu ders metinlerindeki (`train.json`) `BTCUSDT`
   sözcüğü bu nöbetin dışındadır (veri kaynağının adı; onaylı metin).
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parent.parent
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("K1", "D1", "V1")
ASGARI_DOSYA = 300
ASGARI_YOL = 3000
ASGARI_SEMBOLLU = 25
ASGARI_KISA = 15

KISALTICI = re.compile(r"\b(?:kisaAd|kisa|temizle|tabanSembol)\(")
SEMBOL = re.compile(r"(?<![A-Za-z0-9_])(?:sembol|sym|symbol)(?![A-Za-z0-9_])(?!\s*:)")
YOL = re.compile(r"\bText\(|\bString\(format:|\bAppLocale\.t\(|\bSKCoinMetin\.t\(|\.accessibilityLabel\(|\.accessibilityValue\("
                 r"|(?<!let )(?<!var )\bmetin:\s*(?![A-Z][A-Za-z]*[?!]?\s*[,)=\n])")

# (dosya sonu, isabet satırında geçen alt dize, gerekçe) — kısa adla DOĞAN değerler.
ONAYLI: list[tuple[str, str, str]] = [
    ("Terminal/SKPazarListesi.swift", "Text(verbatim: sembol)", "pazar sembolü `SKPazarListesi.semboller` = BTC · ETH · SOL · JUP"),
    ("Terminal/SKPazarListesi.swift", '"\\(ad) \\(sembol)"', "aynı pazar kartının erişilebilirlik etiketi"),
    ("Terminal/SKTerminalKoku.swift", '"sk.terminal.grafik.baslik", sembol', "terminal `sembol` = pazar kısa adı"),
    ("Terminal/SKJetonKarti.swift", '"sk.terminal.jeton.baslik", durum.sembol', "`SKTerminalDurumu.sembol` kısa ad («BTC»)"),
    ("Terminal/SKEmirPaneli.swift", "durum.sembol))", "`SKTerminalDurumu.sembol` kısa ad"),
    ("Terminal/SKAjanDurumu.swift", '"sk.ajan.okumaYok", sembol', "ajan `SKPazarListesi.semboller` üstünde döner"),
    ("Terminal/SKAjanDurumu.swift", '"sk.ajan.okuma", sembol', "ajan `SKPazarListesi.semboller` üstünde döner"),
    ("Terminal/SKAjanDurumu.swift", '"sk.ajan.okumaKisa", sembol', "ajan `SKPazarListesi.semboller` üstünde döner"),
    ("Coin/SKCoinsGovdesi.swift", "Text(verbatim: sembol)", "coin satırı `cift.coinSymbol` (COIN_BTC → BTC)"),
    ("Coin/SKCoinsGovdesi.swift", "SKCoinKumesi.adlar[sembol]", "sözlük anahtarı; ekrana coin ADI çıkar"),
    ("Coin/SKCoinsGovdesi.swift", '" " + sembol', "coin satırı adet + `coinSymbol`"),
    ("Coin/SKKasaSayfasi.swift", "SKRozet(metin: hedef.sembol", "kasa hedefi `coinSymbol`"),
    ("Coin/SKKasaSayfasi.swift", "Text(verbatim: hedef.sembol)", "kasa hedefi `coinSymbol`"),
    ("Coin/SKKasaSayfasi.swift", "adet, hedef.sembol)", "kasa hedefi `coinSymbol`"),
    ("Train/SKP14Kosu.swift", "Text(verbatim: [sembol, SKSanalDolar", "yerel `sembol` = `SKTerminalBeslemeSaati.temizle(g.plan.sembol)`"),
    ("Train/SKP14Kosu.swift", '"LIVE %@"), sembol)', "yerel `sembol` = `temizle(…)`"),
    ("Train/Kalip/SKKalipZamanaYayma.swift", "Text(verbatim: [sembol, SKSanalDolar", "yerel `sembol` = `temizle(g.plan.sembol)`"),
    ("Train/Kalip/SKKalipZamanaYayma.swift", '"LIVE %@"), sembol)', "yerel `sembol` = `temizle(…)`"),
    ("Train/Kalip/SKKalipAkis.swift", "SKP18Sunum.pencereSozu(W:", "`SKP18Sunum.pencereSozu` içeride `kisa(sym)` (iki yer)"),
]


def uyg() -> Path:
    o = os.environ.get("SK_TRAIN_KOK")
    return Path(o) / "CryptoHighway" if o else KOK / "CryptoHighway"


def yorumsuz(kod: str) -> str:
    """Satır yorumlarını (dize dışındaki `//…`) ve blok yorumlarını boşlukla örter; satır numaraları korunur."""
    out, i, n, dize = [], 0, len(kod), False
    while i < n:
        c = kod[i]
        if dize:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(kod[i + 1]); i += 2; continue
            if c == '"':
                dize = False
            i += 1; continue
        if c == '"':
            dize = True; out.append(c); i += 1; continue
        if kod.startswith("//", i):
            j = kod.find("\n", i)
            j = n if j < 0 else j
            out.append(" " * (j - i)); i = j; continue
        if kod.startswith("/*", i):
            j = kod.find("*/", i + 2)
            j = n if j < 0 else j + 2
            out.append("".join("\n" if ch == "\n" else " " for ch in kod[i:j])); i = j; continue
        out.append(c); i += 1
    return "".join(out)


def dizeleri_sil(kod: str) -> str:
    """Dize gövdesini boşlukla örter, `\\(…)` değerlerini bırakır (dize içi değer de ekrana çıkar)."""
    out, i, n = [], 0, len(kod)
    while i < n:
        if kod[i] != '"':
            out.append(kod[i]); i += 1; continue
        out.append(" "); i += 1
        while i < n and kod[i] != '"':
            if kod.startswith("\\(", i):
                d, j = 0, i + 1
                while j < n:
                    if kod[j] == "(":
                        d += 1
                    elif kod[j] == ")":
                        d -= 1
                        if d == 0:
                            break
                    j += 1
                out.append("  " + kod[i + 2:j] + " "); i = j + 1; continue
            if kod[i] == "\\" and i + 1 < n:
                out.append("  "); i += 2; continue
            out.append("\n" if kod[i] == "\n" else " "); i += 1
        out.append(" "); i += 1
    return "".join(out)


def kapsam(kod: str, bas: int, parantezli: bool) -> int:
    """Ekran yolunun argüman kapsamının sonu: `(`'in eşi; `metin:` için derinlik 0'daki ilk `,` ya da kapanış."""
    d = 1 if parantezli else 0
    for k in range(bas, len(kod)):
        c = kod[k]
        if c in "([{":
            d += 1
        elif c in ")]}":
            d -= 1
            if d < 0 or (parantezli and d == 0):
                return k
        elif c == "," and d == 0 and not parantezli:
            return k
    return len(kod)


def kisaltilmis_alanlar(parca: str) -> list[tuple[int, int]]:
    alanlar = []
    for m in KISALTICI.finditer(parca):
        alanlar.append((m.start(), kapsam(parca, m.end(), True)))
    return alanlar


def k1(yasa: dict[str, list[str]], kok: Path) -> tuple[int, int, int, int]:
    dosyalar = sorted((kok / "SK").rglob("*.swift"))
    n_yol = n_sembollu = n_kisa = 0
    isabetler: dict[tuple[str, int], str] = {}
    for f in dosyalar:
        ham = f.read_text(encoding="utf-8")
        kod = dizeleri_sil(yorumsuz(ham))
        satirlar = ham.split("\n")
        for m in YOL.finditer(kod):
            n_yol += 1
            son = kapsam(kod, m.end(), m.group(0).endswith("("))
            parca = kod[m.end():son]
            alanlar = kisaltilmis_alanlar(parca)
            sembol_var = False
            for s in SEMBOL.finditer(parca):
                sembol_var = True
                if any(a <= s.start() < b for a, b in alanlar):
                    n_kisa += 1
                    continue
                satir_no = kod.count("\n", 0, m.end() + s.start()) + 1
                rel = str(f.relative_to(kok / "SK"))
                isabetler[(rel, satir_no)] = satirlar[satir_no - 1].strip()
            n_sembollu += sembol_var
    kullanilan = set()
    for (rel, no), metin in sorted(isabetler.items()):
        uyan = [i for i, (d, alt, _) in enumerate(ONAYLI) if rel.endswith(d) and alt in metin]
        if uyan:
            kullanilan.update(uyan)
            continue
        yasa["K1"].append(f"ham sembol ekranda: {rel}:{no} `{metin[:140]}` → `SKDefterSunum.kisaAd(…)`")
    for i, (d, alt, neden) in enumerate(ONAYLI):
        if i not in kullanilan:
            yasa["K1"].append(f"bayat istisna: {d} `{alt}` ({neden}) — isabet yok, listeden çıkar ya da yolu düzelt")
    if len(dosyalar) < ASGARI_DOSYA:
        yasa["V1"].append(f"{len(dosyalar)} dosya < {ASGARI_DOSYA} (vakum)")
    if n_yol < ASGARI_YOL:
        yasa["V1"].append(f"{n_yol} ekran yolu < {ASGARI_YOL} (vakum)")
    if n_sembollu < ASGARI_SEMBOLLU:
        yasa["V1"].append(f"{n_sembollu} sembollü yol < {ASGARI_SEMBOLLU} (vakum)")
    if n_kisa < ASGARI_KISA:
        yasa["V1"].append(f"{n_kisa} kısaltılmış değer < {ASGARI_KISA} (vakum)")
    return len(dosyalar), n_yol, n_sembollu, n_kisa


VEKTORLER = [("BTCUSDT", "BTC"), ("1000PEPEUSDT", "1000PEPE"), ("USDT", "USDT"), ("BTC", "BTC"), ("", ""), ("ETHBTC", "ETHBTC")]


def d1(yasa: dict[str, list[str]], kok: Path) -> int:
    kaynak = (kok / "SK/Train/SKDefterSunum.swift").read_text(encoding="utf-8")
    imza = "static func kisaAd(_ sembol: String) -> String {"
    if kaynak.count(imza) != 1:
        yasa["D1"].append("`SKDefterSunum.kisaAd` imzası yok (ölçülemedi)")
        return 0
    i = kaynak.index(imza)
    d, j = 0, kaynak.index("{", i)
    for k in range(j, len(kaynak)):
        if kaynak[k] == "{":
            d += 1
        elif kaynak[k] == "}":
            d -= 1
            if d == 0:
                govde = kaynak[i:k + 1]
                break
    else:
        yasa["D1"].append("`kisaAd` gövdesi kapanmıyor (ölçülemedi)")
        return 0
    satirlar = "\n".join(f'print(K.kisaAd("{g}") == "{b}" ? "OK" : "KIRMIZI {g} → \\(K.kisaAd("{g}")) (beklenen {b})")'
                         for g, b in VEKTORLER)
    probe = f"enum K {{\n    {govde}\n}}\n{satirlar}\n"
    with tempfile.TemporaryDirectory() as t:
        src, exe = Path(t) / "main.swift", Path(t) / "p"
        src.write_text(probe, encoding="utf-8")
        env = {**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR}
        r = subprocess.run(["xcrun", "swiftc", str(src), "-o", str(exe)], capture_output=True, text=True, env=env)
        if r.returncode != 0:
            yasa["D1"].append("probe derlenmedi (ölçülemedi): " + r.stderr.strip()[:300])
            return 0
        cikti = subprocess.run([str(exe)], capture_output=True, text=True).stdout.split("\n")
    ok = [c for c in cikti if c == "OK"]
    for c in cikti:
        if c.startswith("KIRMIZI"):
            yasa["D1"].append(c)
    if len(ok) + sum(c.startswith("KIRMIZI") for c in cikti) != len(VEKTORLER):
        yasa["D1"].append(f"probe {len(VEKTORLER)} vektör yerine {len(cikti)} satır yazdı (ölçülemedi)")
    return len(ok)


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    kok = uyg()
    if not (kok / "SK").is_dir():
        print(f"🔴 sk_ham_sembol_x153_guard: {kok}/SK yok (ölçülemedi)")
        return 1
    n_dosya, n_yol, n_sembollu, n_kisa = k1(yasa, kok)
    n_vektor = d1(yasa, kok)
    kirmizi = sum(len(v) for v in yasa.values())
    if kirmizi:
        print(f"🔴 sk_ham_sembol_x153_guard: {kirmizi} bulgu")
        for k in YASALAR:
            for satir in yasa[k]:
                print(f"  {k} {satir}")
        return 1
    print(f"✅ sk_ham_sembol_x153_guard: {len(YASALAR)} yasa yeşil · {n_dosya} dosya · {n_yol} ekran yolu · "
          f"{n_sembollu} sembollü · {n_kisa} kısaltılmış · {len(ONAYLI)} onaylı kısa kaynak · kisaAd {n_vektor} vektör")
    return 0


if __name__ == "__main__":
    sys.exit(main())
