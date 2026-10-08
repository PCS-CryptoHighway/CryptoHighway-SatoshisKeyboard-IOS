#!/usr/bin/env python3
"""
TR KUŞAN NÖBETİ — Türkçe ekranda equip/worn rolü "kuşan" ailesi, "tak" değil
(DERSLER KARAR 59 "equip = kuşan" · 2026-10-08 `sk-kunye-kusan`)

═══ NEDEN ═════════════════════════════════════════════════════════════════
KARAR 59: her EN rol her TR yüzeyde tek söz; equip = **kuşan**. Uygulama
TR'de çoğunlukla kuşan diyordu (kuşan, kuşanılı, kuşandığın … ~90 yer) ama
Künye "Takılıyken", LFK "TAK / TAKILI", yaldız/sicil/kanıt "takılıyken",
boş envanter "Takılacak", kapı "LFA eşyası tak" CH 1.3 mirası "tak"
taşıyordu → aynı eylem iki söz. EN'de bu yerler equip · equipped · worn ·
wear; hepsi aynı rol (parça yuvada, oyuncunun üstünde).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  T1 TR TABLO — `Localization/tr.lproj/*.strings{,dict}` DEĞERİNDE "tak"
     ailesi (tak · takar · takarken · takıp · takmak · takılı · takılıyken ·
     takılır · takılmaz · takılacak · takılan · takılabilir; büyük harf
     TAKILI dahil) → 🔴. Anahtar bakılmaz. takım · takip · takas ·
     takıldı (takılıp kalmak) bu ailede değil.
  T2 İÇERİK PAKETİ TR — `ContentPacks/**/*.tr.strings{,.pending}` değeri.
  T3 TR ⓘ AYNASI — `SK/Bilgi/icerik-tr/*.json` metin değeri; istisna yalnız
     tablodaki satır.
  T4 SWIFT TR DİZESİ — `CryptoHighway/**/*.swift` dize sabitinde (yorum
     dışı) Türkçe harf (çğıöşüÇĞİÖŞÜ) VE "tak" ailesi birlikte → 🔴.
  T5 İSTİSNA TABLOSU CANLI — her istisna değeri kendi dosyasında BİREBİR.
  T6 VAKUM — tr.lproj tablo ≥ 20 · Swift ≥ 500 · ⓘ TR json ≥ 30 · paket TR
     ≥ 2 · TR değerlerinde "kuşan" ailesi ≥ 60 (karşı söz yaşıyor mu).

Sınır (ölçülemeyen): T4 Türkçe harf taşımayan ASCII TR dizeyi ("Tak") görmez;
TR tabloları T1–T3 tümüyle kapsar.
"""
import json
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
TR_LPROJ = UYG / "Localization" / "tr.lproj"
PAKET = KOK / "ContentPacks"
BILGI_TR = UYG / "SK" / "Bilgi" / "icerik-tr"

TAK_AILESI = {
    "tak", "takar", "takarken", "takıp", "takmak", "takılı", "takılıyken",
    "takılır", "takılmaz", "takılacak", "takılan", "takılabilir",
}
KELIME = re.compile(r"[A-Za-zÇĞİÖŞÜçğıöşüÂâÎîÛû]+")
KUSAN = re.compile(r"kuşan", re.IGNORECASE)
TR_HARF = re.compile(r"[çğıöşüÇĞİÖŞÜ]")
DIZE = re.compile(r'"(?:[^"\\]|\\.)*"')
STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')

# İstisna tablosu: (dosya [KOK'a göre], değer — dosyada birebir, gerekçe).
ISTISNA = [
    ("CryptoHighway/SK/Bilgi/icerik-tr/terminal.icerik.tr.json",
     "pil takılı değilse",
     "EN 'battery loaded' — yükleme rolü, equip değil (Server ⓘ aynası; pil→batarya ayrı bulgu, KARAR 59)"),
    ("CryptoHighway/SK/Bilgi/icerik-tr/terminal.icerik.tr.json",
     "takılı pilleri korur",
     "EN 'keeps loaded batteries' — yükleme rolü, equip değil (Server ⓘ aynası)"),
]


def tr_kucuk(s: str) -> str:
    return s.replace("I", "ı").replace("İ", "i").lower()


def tak_var(metin: str) -> list[str]:
    return [k for k in KELIME.findall(metin) if tr_kucuk(k) in TAK_AILESI]


def istisnasiz(dosya: pathlib.Path, metin: str) -> str:
    goreli = str(dosya.relative_to(KOK))
    for d, deger, _ in ISTISNA:
        if d == goreli:
            metin = metin.replace(deger, "")
    return metin


def strings_degerleri(yol: pathlib.Path):
    metin = yol.read_text(encoding="utf-8")
    if yol.suffix == ".stringsdict":
        for i, s in enumerate(metin.splitlines(), 1):
            m = re.search(r"<string>(.*?)</string>", s)
            if m:
                yield i, m.group(1)
        return
    for i, s in enumerate(metin.splitlines(), 1):
        m = STRINGS_SATIR.match(s)
        if m:
            yield i, m.group(2)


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


def main() -> int:
    bulgu: list[str] = []
    kusan = 0

    tablolar = sorted(TR_LPROJ.glob("*.strings")) + sorted(TR_LPROJ.glob("*.stringsdict"))
    for t in tablolar:
        for n, deger in strings_degerleri(t):
            kusan += len(KUSAN.findall(deger))
            if tak_var(istisnasiz(t, deger)):
                bulgu.append(f"T1 {t.relative_to(KOK)}:{n} → {deger[:90]}")

    paketler = sorted(PAKET.rglob("*.tr.strings")) + sorted(PAKET.rglob("*.tr.strings.pending"))
    for p in paketler:
        for n, deger in strings_degerleri(p):
            if tak_var(istisnasiz(p, deger)):
                bulgu.append(f"T2 {p.relative_to(KOK)}:{n} → {deger[:90]}")

    bilgiler = sorted(BILGI_TR.glob("*.json"))
    for b in bilgiler:
        for yol, deger in json_metinleri(json.loads(b.read_text(encoding="utf-8"))):
            kusan += len(KUSAN.findall(deger))
            if tak_var(istisnasiz(b, deger)):
                bulgu.append(f"T3 {b.relative_to(KOK)} {yol} → {deger[:90]}")

    swiftler = sorted(UYG.rglob("*.swift"))
    for s in swiftler:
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
                d = istisnasiz(s, d)
                if TR_HARF.search(d) and tak_var(d):
                    bulgu.append(f"T4 {s.relative_to(KOK)}:{n} → {d[:90]}")

    for d, deger, gerekce in ISTISNA:
        yol = KOK / d
        if not yol.exists() or deger not in yol.read_text(encoding="utf-8"):
            bulgu.append(f"T5 istisna çürümüş: {d} «{deger}» ({gerekce}) dosyada birebir yok")

    vakum = [
        ("tr.lproj tablo", len(tablolar), 20),
        ("Swift", len(swiftler), 500),
        ("ⓘ TR json", len(bilgiler), 30),
        ("paket TR", len(paketler), 2),
        ("kuşan", kusan, 60),
    ]
    for ad, sayi, alt in vakum:
        if sayi < alt:
            bulgu.append(f"T6 VAKUM: {ad} {sayi} < {alt}")

    ozet = " · ".join(f"{ad} {sayi}" for ad, sayi, _ in vakum)
    if bulgu:
        print(f"🔴 tr_kusan_guard: TR'de equip rolü 'tak' {len(bulgu)} yer (KARAR 59 equip = kuşan) [{ozet}]")
        for b in bulgu:
            print("   " + b)
        return 1
    print(f"✅ tr_kusan_guard: TR equip rolü kuşan; istisna {len(ISTISNA)} satır, hepsi canlı [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
