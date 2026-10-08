#!/usr/bin/env python3
"""
YATIRILAN TUTAR + NADİRLİK SÖZÜ NÖBETİ — iki rol, her yüzeyde tek söz
(DERSLER KARAR 59 k · KARAR 59 "her EN rol her TR yüzeyde tek söz" ·
2026-10-08 birlesim-6 tur 16, orkestra local_fc0343a3)

═══ NEDEN ═════════════════════════════════════════════════════════════════
(B) KARAR 59 (k): Arena/LFK/Royale'ye konan $1.000 stake rolüdür; EN
"bankroll" → **stake**, TR **yatırılan tutar**; "bankrol" ve "sermaye" 0.
iOS LSA odak seansı "Bakiyenden bankrol" / "Seans için %@ bankrol gerekir",
Arena/Royale iade satırları "bankrol" yazıyordu; web Blok 85 (`w-tr-lfk-odul`
95233a9) aynı satırı "Bakiyenden yatırılan" yaptı → aynı rolde iki söz.
(N) Nadirlik TR'de iki söz taşıyordu: Packs (`sk.paket.nadirlik.*`, Server
`paket.json` aynası) Sıradan · Nadir · Destansı · Kalıntı; LFK / Merge Fall
/ Arena kozmetik "Yaygın · Epik". LFK ⓘ Server'ın sözünü kullanır → Server
`src/content/sk/i18n/{en,tr}/paket.json` `nadirlik.*` tek kaynaktır.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  B1 TR — `tr.lproj/*.strings{,dict}` değeri · ⓘ TR json · içerik paketi TR ·
     Swift dize sabiti (Türkçe harfli): "bankrol" ailesi ya da "sermaye"
     ailesi ("öz sermaye" = equity, ayrı rol, sayılmaz) → 🔴.
  B2 EN — `en.lproj` değeri · ⓘ EN json · `SKM4Metin` EN yedeği: "bankroll"
     → 🔴 (59 k: EN stake).
  B3 LSA stake satırı web ile aynı söz: TR `lsa.stake` = "Bakiyenden
     yatırılan", EN = "Stake from your balance"; TR `lsa.error.funds`
     "yatır" taşır.
  N1 Nadirlik aileleri (`lfk.rarity.` · `mf.rarity.` · `arena.rarity.` ·
     `sk.paket.nadirlik.`) × Server `nadirlik.{common,rare,epic,relic}`:
     TR değer = Server TR, EN değer = Server EN, `SKM4Metin` EN yedeği =
     Server EN. Server'da olmayan kademe (arena `legendary`) N1 dışı.
  N2 TR'de eski nadirlik sözü "Yaygın"/"Epik" (kelime, büyük/küçük) —
     tr.lproj değeri · ⓘ TR json · Swift TR dizesi → 🔴.
  N3 VAKUM — Server paket.json iki dilde 4 kademe · her aile TR+EN'de 4
     anahtar · tr.lproj tablo ≥ 20 · ⓘ TR json ≥ 30 · "yatırılan" TR ≥ 3.
     Server dosyası yoksa ÖLÇÜLEMEDİ = kırmızı.

Sınır (ölçülemeyen): B1/N2'nin Swift dalı Türkçe harfsiz TR dizeyi
("Epik") görmez; TR tabloları tümüyle kapsanır.
"""
import json
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = pathlib.Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
LOC = UYG / "Localization"
TR_LPROJ = LOC / "tr.lproj"
EN_LPROJ = LOC / "en.lproj"
PAKET = KOK / "ContentPacks"
BILGI_TR = UYG / "SK" / "Bilgi" / "icerik-tr"
BILGI_EN = UYG / "SK" / "Bilgi" / "icerik"
M4 = UYG / "SK" / "Bilesen" / "SKM4Metin.swift"
SUNUCU_PAKET = "src/content/sk/i18n/{dil}/paket.json"

KADEMELER = ("common", "rare", "epic", "relic")
AILELER = ("lfk.rarity.", "mf.rarity.", "arena.rarity.", "sk.paket.nadirlik.")

KELIME = re.compile(r"[A-Za-zÇĞİÖŞÜçğıöşüÂâÎîÛû]+")
TR_HARF = re.compile(r"[çğıöşüÇĞİÖŞÜ]")
DIZE = re.compile(r'"(?:[^"\\]|\\.)*"')
STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
M4_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*:\s*"((?:[^"\\]|\\.)*)"\s*,?\s*$')
OZ_SERMAYE = re.compile(r"öz\s+sermaye", re.IGNORECASE)


def tr_kucuk(s: str) -> str:
    return s.replace("I", "ı").replace("İ", "i").lower()


def tr_ihlal(metin: str) -> list[str]:
    """B1: bankrol / sermaye ailesi (öz sermaye hariç)."""
    metin = OZ_SERMAYE.sub("", metin)
    return [k for k in KELIME.findall(metin)
            if tr_kucuk(k).startswith("bankrol") or tr_kucuk(k).startswith("sermaye")]


def en_ihlal(metin: str) -> list[str]:
    return [k for k in KELIME.findall(metin) if k.lower().startswith("bankroll")]


def eski_nadirlik(metin: str) -> list[str]:
    return [k for k in KELIME.findall(metin) if tr_kucuk(k) in ("yaygın", "epik")]


def strings_degerleri(yol: pathlib.Path):
    metin = yol.read_text(encoding="utf-8")
    if yol.suffix == ".stringsdict":
        for i, s in enumerate(metin.splitlines(), 1):
            m = re.search(r"<string>(.*?)</string>", s)
            if m:
                yield i, None, m.group(1)
        return
    for i, s in enumerate(metin.splitlines(), 1):
        m = STRINGS_SATIR.match(s)
        if m:
            yield i, m.group(1), m.group(2)


def tablo(dizin: pathlib.Path) -> dict[str, str]:
    t: dict[str, str] = {}
    for y in sorted(dizin.glob("*.strings")):
        for _, k, v in strings_degerleri(y):
            t[k] = v
    return t


def json_metinleri(o, yol=""):
    if isinstance(o, str):
        yield yol, o
    elif isinstance(o, dict):
        for k, v in o.items():
            yield from json_metinleri(v, f"{yol}.{k}" if yol else k)
    elif isinstance(o, list):
        for i, v in enumerate(o):
            yield from json_metinleri(v, f"{yol}[{i}]")


def yorumsuz(satir: str) -> str:
    """`//` yorumunu dize dışındaysa keser."""
    dizede = False
    i = 0
    while i < len(satir):
        c = satir[i]
        if c == "\\" and dizede:
            i += 2
            continue
        if c == '"':
            dizede = not dizede
        elif not dizede and satir.startswith("//", i):
            return satir[:i]
        i += 1
    return satir


def swift_dizeleri(s: pathlib.Path):
    blok_yorum = False
    for n, satir in enumerate(s.read_text(encoding="utf-8").splitlines(), 1):
        duz = satir.strip()
        if blok_yorum:
            if "*/" in duz:
                blok_yorum = False
            continue
        if duz.startswith("/*") and "*/" not in duz:
            blok_yorum = True
            continue
        if duz.startswith("//") or duz.startswith("*"):
            continue
        for d in DIZE.findall(yorumsuz(satir)):
            yield n, d


def main() -> int:
    bulgu: list[str] = []

    # ── Server nadirlik sözü ──────────────────────────────────────────────
    kok = ortak_kok()
    sunucu: dict[str, dict[str, str]] = {}
    for dil in ("en", "tr"):
        p = kok / SUNUCU_PAKET.format(dil=dil)
        if not p.exists():
            bulgu.append(f"N3 ÖLÇÜLEMEDİ: Server {kok.name}/{SUNUCU_PAKET.format(dil=dil)} yok")
            continue
        d = json.loads(p.read_text(encoding="utf-8"))
        sunucu[dil] = {k: d.get(f"nadirlik.{k}") for k in KADEMELER}
        eksik = [k for k, v in sunucu[dil].items() if not v]
        if eksik:
            bulgu.append(f"N3 VAKUM: Server {dil} paket.json nadirlik.{','.join(eksik)} yok")

    tr = tablo(TR_LPROJ)
    en = tablo(EN_LPROJ)
    m4: dict[str, str] = {}
    for satir in M4.read_text(encoding="utf-8").splitlines():
        m = M4_SATIR.match(satir)
        if m:
            m4[m.group(1)] = m.group(2)

    # ── N1 aileler = Server ───────────────────────────────────────────────
    for aile in AILELER:
        for k in KADEMELER:
            anahtar = aile + k
            for dil, t in (("tr", tr), ("en", en)):
                if anahtar not in t:
                    bulgu.append(f"N3 VAKUM: {dil}.lproj `{anahtar}` yok")
                    continue
                beklenen = sunucu.get(dil, {}).get(k)
                if beklenen and t[anahtar] != beklenen:
                    bulgu.append(f"N1 {dil} `{anahtar}` = «{t[anahtar]}» ≠ Server «{beklenen}»")
            if anahtar in m4 and sunucu.get("en", {}).get(k) and m4[anahtar] != sunucu["en"][k]:
                bulgu.append(f"N1 SKM4Metin `{anahtar}` = «{m4[anahtar]}» ≠ Server «{sunucu['en'][k]}»")

    # ── B1 / N2 TR tabloları ─────────────────────────────────────────────
    yatirilan = 0
    tablolar = sorted(TR_LPROJ.glob("*.strings")) + sorted(TR_LPROJ.glob("*.stringsdict"))
    for t in tablolar:
        for n, _, deger in strings_degerleri(t):
            yatirilan += len(re.findall(r"yatırıl", deger))
            if tr_ihlal(deger):
                bulgu.append(f"B1 {t.relative_to(KOK)}:{n} → {deger[:90]}")
            if eski_nadirlik(deger):
                bulgu.append(f"N2 {t.relative_to(KOK)}:{n} → {deger[:90]}")

    paketler = sorted(PAKET.rglob("*.tr.strings")) + sorted(PAKET.rglob("*.tr.strings.pending"))
    for p in paketler:
        for n, _, deger in strings_degerleri(p):
            if tr_ihlal(deger):
                bulgu.append(f"B1 {p.relative_to(KOK)}:{n} → {deger[:90]}")

    bilgiler = sorted(BILGI_TR.glob("*.json"))
    for b in bilgiler:
        for yol, deger in json_metinleri(json.loads(b.read_text(encoding="utf-8"))):
            if tr_ihlal(deger):
                bulgu.append(f"B1 {b.relative_to(KOK)} {yol} → {deger[:90]}")
            if eski_nadirlik(deger):
                bulgu.append(f"N2 {b.relative_to(KOK)} {yol} → {deger[:90]}")

    swiftler = sorted(UYG.rglob("*.swift"))
    for s in swiftler:
        for n, d in swift_dizeleri(s):
            if TR_HARF.search(d) and tr_ihlal(d):
                bulgu.append(f"B1 {s.relative_to(KOK)}:{n} → {d[:90]}")
            if TR_HARF.search(d) and eski_nadirlik(d):
                bulgu.append(f"N2 {s.relative_to(KOK)}:{n} → {d[:90]}")

    # ── B2 EN ────────────────────────────────────────────────────────────
    for t in sorted(EN_LPROJ.glob("*.strings")) + sorted(EN_LPROJ.glob("*.stringsdict")):
        for n, _, deger in strings_degerleri(t):
            if en_ihlal(deger):
                bulgu.append(f"B2 {t.relative_to(KOK)}:{n} → {deger[:90]}")
    for b in sorted(BILGI_EN.glob("*.json")):
        for yol, deger in json_metinleri(json.loads(b.read_text(encoding="utf-8"))):
            if en_ihlal(deger):
                bulgu.append(f"B2 {b.relative_to(KOK)} {yol} → {deger[:90]}")
    for anahtar, deger in m4.items():
        if en_ihlal(deger):
            bulgu.append(f"B2 SKM4Metin `{anahtar}` → {deger[:90]}")

    # ── B3 LSA stake satırı = web Blok 85 ────────────────────────────────
    if tr.get("lsa.stake") != "Bakiyenden yatırılan":
        bulgu.append(f"B3 tr `lsa.stake` = «{tr.get('lsa.stake')}» ≠ «Bakiyenden yatırılan» (web Blok 85)")
    if en.get("lsa.stake") != "Stake from your balance":
        bulgu.append(f"B3 en `lsa.stake` = «{en.get('lsa.stake')}» ≠ «Stake from your balance»")
    if "yatır" not in tr.get("lsa.error.funds", ""):
        bulgu.append(f"B3 tr `lsa.error.funds` = «{tr.get('lsa.error.funds')}» 'yatır' taşımıyor")

    vakum = [
        ("tr.lproj tablo", len(tablolar), 20),
        ("ⓘ TR json", len(bilgiler), 30),
        ("Swift", len(swiftler), 500),
        ("yatırılan", yatirilan, 3),
    ]
    for ad, sayi, alt in vakum:
        if sayi < alt:
            bulgu.append(f"N3 VAKUM: {ad} {sayi} < {alt}")

    ozet = " · ".join(f"{ad} {sayi}" for ad, sayi, _ in vakum) + f" · kök {kok.name}"
    if bulgu:
        print(f"🔴 tr_yatirilan_nadirlik_guard: stake/nadirlik sözü {len(bulgu)} yerde ayrışıyor (KARAR 59 k · Server paket.json) [{ozet}]")
        for b in bulgu:
            print("   " + b)
        return 1
    print(f"✅ tr_yatirilan_nadirlik_guard: stake TR yatırılan · EN stake · nadirlik {len(AILELER)} aile = Server [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
