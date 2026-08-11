#!/usr/bin/env python3
"""
strings_doctor — EN/TR dil dosyalarının sağlık kapısı.

NEDEN VAR (2026-08-11 uzlaştırma turu, §7.4/Y-02):
`tr.lproj` içinde **58 mükerrer** anahtar vardı ve bunların **40'ı ÇELİŞİYORDU**
(aynı anahtara iki farklı Türkçe). Çalışma zamanında sessizce SONUNCUSU kazanır —
yani dosya ekranda görüneni yalanlıyordu ve iki ayrı çeviri turu birbirinin
üstüne yazdığını fark etmemişti. Kök sebep: kalemlerin **cümle-anahtarla**
eklenmesi ve hiçbir kapının olmaması.

Teslim sözleşmesi (bağlayıcı): her yeni dil kalemi ÜÇ PARÇA birden gelir —
`nokta.anahtar` + EN dizesi + TR dizesi.

Kontroller:
  C1  MÜKERRER anahtar (aynı dosyada iki kez)            → BLOKLAYICI
  C2  ÇELİŞEN mükerrer (iki farklı değer)                → BLOKLAYICI
  C3  EN'de olup TR'de olmayan anahtar                   → uyarı (sayı basılır)
  C4  TR'de olup EN'de olmayan anahtar (ölü)             → uyarı
  C5  Biçim belirteci uyuşmazlığı (%@ %d %lld sayısı)    → BLOKLAYICI
  C6  Aynı TR dizesinde diakritik VAR ama İngilizce
      kelime de var (yarım çeviri şüphesi)               → uyarı

Kullanım:
    python3 tools/i18n/strings_doctor.py            # rapor
    python3 tools/i18n/strings_doctor.py --strict   # bloklayıcı varsa exit 1
"""
import collections
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
EN = ROOT / "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = ROOT / "CryptoHighway/Localization/tr.lproj/Localizable.strings"

KEY = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
FMT = re.compile(r"%(?:\d+\$)?[@dfsu]|%lld|%%")
DIACRITIC = re.compile(r"[çğıöşüÇĞİÖŞÜ]")
# Türkçe cümlede İngilizce kalmış olma ihtimali yüksek kelimeler (yarım çeviri avı).
EN_WORDS = re.compile(
    r"\b(the|your|you|and|with|from|this|that|earned|reward|complete|continue|"
    r"settings|profile|loading|error|failed|success|please|again|tap|swipe)\b",
    re.IGNORECASE,
)
# Kanonik adlar — TR dizesinde geçmeleri NORMALDİR, yarım çeviri sayılmaz.
PROTECTED = {
    "lfa", "p1x", "gold", "omegatsu", "onegetsu", "mugetsu", "master", "combo",
    "forge", "quantum", "streak", "trade", "leaderboard", "core", "store", "pro",
    "orders", "keyboard", "primal", "ancient", "paragon", "standard", "codex",
    "long", "short", "pnl", "tp", "sl", "dojo", "dōjō", "cryptohighway", "drop",
}
# Korunan ÖZEL AD ÖBEKLERİ — TR dizesinde aynen geçerler; kelime taramasından
# önce çıkarılırlar, yoksa "Laser Focus Again" içindeki "again" yarım-çeviri
# sanılır (yanlış alarm en pahalı denetim hatasıdır).
PROTECTED_PHRASES = [
    "laser focus again", "the reader", "the true power chain", "cryptohighway",
    "highway pass", "real world",
]


def parse(path: Path):
    rows = []
    for n, line in enumerate(path.read_text(encoding="utf-8").split("\n"), 1):
        m = KEY.match(line)
        if m:
            rows.append((n, m.group(1), m.group(2)))
    return rows


def dup_report(name, rows):
    blocking = []
    counts = collections.Counter(k for _, k, _ in rows)
    for key, cnt in counts.items():
        if cnt < 2:
            continue
        occurrences = [(n, v) for n, k, v in rows if k == key]
        values = {v for _, v in occurrences}
        kind = "C2 ÇELİŞEN" if len(values) > 1 else "C1 MÜKERRER"
        blocking.append(
            f"  [{kind}] {name} :{','.join(str(n) for n, _ in occurrences)}  {key[:70]}"
        )
    return blocking


def main() -> int:
    strict = "--strict" in sys.argv
    en_rows, tr_rows = parse(EN), parse(TR)
    en_map = {k: v for _, k, v in en_rows}
    tr_map = {k: v for _, k, v in tr_rows}

    blocking, warnings = [], []
    blocking += dup_report("en", en_rows)
    blocking += dup_report("tr", tr_rows)

    missing_tr = [k for k in en_map if k not in tr_map]
    dead_tr = [k for k in tr_map if k not in en_map]

    for key, en_val in en_map.items():
        tr_val = tr_map.get(key)
        if tr_val is None:
            continue
        if sorted(FMT.findall(en_val)) != sorted(FMT.findall(tr_val)):
            blocking.append(f"  [C5 BİÇİM] {key[:60]}  EN={en_val[:40]!r} TR={tr_val[:40]!r}")

    for key, tr_val in tr_map.items():
        if not DIACRITIC.search(tr_val):
            continue
        scan = tr_val.lower()
        for phrase in PROTECTED_PHRASES:
            scan = scan.replace(phrase, " ")
        leftovers = {
            w.lower() for w in EN_WORDS.findall(scan) if w.lower() not in PROTECTED
        }
        if leftovers:
            warnings.append(f"  [C6 YARIM] {key[:55]}  → {tr_val[:60]!r}  ({','.join(sorted(leftovers))})")

    print(f"en girdi={len(en_rows)} benzersiz={len(en_map)}")
    print(f"tr girdi={len(tr_rows)} benzersiz={len(tr_map)}")
    print(f"C3 TR'de eksik : {len(missing_tr)}")
    print(f"C4 ölü TR anahtarı : {len(dead_tr)}")
    print(f"C6 yarım çeviri şüphesi : {len(warnings)}")

    out = ROOT / "tools/i18n/missing.tsv"
    out.write_text(
        "\n".join(f"MISSING_TR\t{k}\t{en_map[k]}" for k in sorted(missing_tr))
        + "\n"
        + "\n".join(f"DEAD_TR\t{k}\t{tr_map[k]}" for k in sorted(dead_tr))
        + "\n",
        encoding="utf-8",
    )
    print(f"→ {out.relative_to(ROOT)} yazıldı ({len(missing_tr) + len(dead_tr)} satır)")

    if warnings:
        print("\nC6 örnekleri (ilk 10):")
        for w in warnings[:10]:
            print(w)

    if blocking:
        print(f"\n🔴 BLOKLAYICI {len(blocking)}:")
        for b in blocking[:40]:
            print(b)
        if strict:
            return 1
    else:
        print("\n✅ Bloklayıcı yok (C1/C2/C5 temiz).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
