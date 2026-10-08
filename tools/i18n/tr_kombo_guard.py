#!/usr/bin/env python3
"""
TR KOMBO NÖBETİ — Türkçe ekranda mekanik söz "kombo", "combo" değil
(DERSLER KARAR 59 d + 59 d′ / KARAR 69 · RC2, 2026-10-08 `sk-ios-kombo`)

═══ NEDEN ═════════════════════════════════════════════════════════════════
KARAR 59 (d): combo TR **kombo** (sayaç, cümle, ⓘ, KOMBO KADEMESİ, Kombo
Merdiveni, "+1 kombo"). SKLfk zaten KOMBO diyordu; LFA el kitabı, Streak,
boş envanter, Künye, Records ve Coachmark TR'de CH 1.3 mirası "combo"
taşıyordu → aynı oyunda iki söz. KARAR 69 (59 d′): Combo Merdiveni'nin on
basamak adı (SPARK · COMBO · HIGH COMBO · … · ABSOLUTE) unvan setidir, iki
dilde EN birebir kalır — bu nöbet o seti ADIYLA istisna tablosunda tutar,
sessiz istisna yok.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  K1 TR TABLO — `Localization/tr.lproj/*.strings{,dict}` DEĞERİNDE "combo"
     (büyük/küçük harf, ek dahil: combo'yu, COMBO'YU, comboları) → 🔴.
     Anahtar bakılmaz (anahtar EN cümle ya da kod adı olabilir).
  K2 İÇERİK PAKETİ TR — `ContentPacks/**/*.tr.strings{,.pending}` değeri,
     aynı kural (paket kaynağı tabloya kopyalanır; ikisi aynı söylemeli).
  K3 TR ⓘ AYNASI — `SK/Bilgi/icerik-tr/*.json` metin değeri (anahtar değil)
     aynı kural; istisna yalnız tablodaki satır.
  K4 SWIFT TR DİZESİ — `CryptoHighway/**/*.swift` dize sabitinde (yorum
     dışı) Türkçe harf (çğıöşüÇĞİÖŞÜ) VE "combo" birlikte → 🔴; istisna
     yalnız tablodaki satır.
  K5 İSTİSNA TABLOSU CANLI — her istisna değeri kendi dosyasında BİREBİR
     bulunur; bulunmazsa 🔴 (ör. `◇  COMBO  ◇`'dan ◇ silinirse: istisna
     çürümüş, unvan biçimi bozulmuş).
  K6 VAKUM — tr.lproj tablo ≥ 20 · Swift ≥ 500 · ⓘ TR json ≥ 30 · paket TR ≥
     10; altı → 🔴 (keşif bozuk, nöbet boş geçmez).

Sınır (ölçülemeyen): K4 Türkçe harf taşımayan ASCII Türkçe dizeyi ("Combo
yok") yakalamaz; TR tabloları K1–K3 tümüyle kapsar.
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

COMBO = re.compile(r"combo", re.IGNORECASE)
TR_HARF = re.compile(r"[çğıöşüÇĞİÖŞÜ]")
DIZE = re.compile(r'"(?:[^"\\]|\\.)*"')
STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')

# İstisna tablosu: (dosya [KOK'a göre], değer — dosyada birebir, KARAR).
# Değer satırda geçiyorsa o satırdaki "combo" yalnız değerin içindeyse sayılmaz.
ISTISNA = [
    ("CryptoHighway/View/Main/Game/LFAPlayView.swift", "◇  COMBO  ◇",
     "59 d′ — Combo Merdiveni unvan seti, iki dilde EN"),
    ("CryptoHighway/View/Main/Game/LFAPlayView.swift", "◇  HIGH COMBO  ◇",
     "59 d′ — Combo Merdiveni unvan seti, iki dilde EN"),
    ("CryptoHighway/SK/Bilgi/icerik-tr/overlay.icerik.tr.json",
     "Kademeler 10'da COMBO'dan HIGH COMBO, MASSIVE",
     "59 d′ + 58 b — ⓘ basamak adlarını ekrandaki unvanla anar (Server ⓘ aynası)"),
    ("ContentPacks/paralel-kulvar/ParallelLanes.tr.strings.pending",
     "%d COMBO",
     "paket başlık biçimi EN kanon sözleşmesi (paralel_kulvar_icerik Y4; ekrana basılmaz — canlı TR tr.lproj %d KOMBO)"),
    ("CryptoHighway/NewComponents/Sheets/PrivacyPolicySheet.swift",
     "en yüksek combo",
     "hukuki metin — değişikliği Reader'da (CLAUDE.md; rapor)"),
]


def istisnasiz(dosya: pathlib.Path, metin: str) -> str:
    """Satırdan bu dosyanın istisna değerlerini çıkarır."""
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

    tablolar = sorted(TR_LPROJ.glob("*.strings")) + sorted(TR_LPROJ.glob("*.stringsdict"))
    for t in tablolar:
        for n, deger in strings_degerleri(t):
            if COMBO.search(istisnasiz(t, deger)):
                bulgu.append(f"K1 {t.relative_to(KOK)}:{n} → {deger[:90]}")

    paketler = sorted(PAKET.rglob("*.tr.strings")) + sorted(PAKET.rglob("*.tr.strings.pending"))
    for p in paketler:
        for n, deger in strings_degerleri(p):
            if COMBO.search(istisnasiz(p, deger)):
                bulgu.append(f"K2 {p.relative_to(KOK)}:{n} → {deger[:90]}")

    bilgiler = sorted(BILGI_TR.glob("*.json"))
    for b in bilgiler:
        for yol, deger in json_metinleri(json.loads(b.read_text(encoding="utf-8"))):
            if COMBO.search(istisnasiz(b, deger)):
                bulgu.append(f"K3 {b.relative_to(KOK)} {yol} → {deger[:90]}")

    swiftler = sorted(UYG.rglob("*.swift"))
    blok_yorum = False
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
                if TR_HARF.search(d) and COMBO.search(d):
                    bulgu.append(f"K4 {s.relative_to(KOK)}:{n} → {d[:90]}")

    for d, deger, karar in ISTISNA:
        yol = KOK / d
        if not yol.exists() or deger not in yol.read_text(encoding="utf-8"):
            bulgu.append(f"K5 istisna çürümüş: {d} «{deger}» ({karar}) dosyada birebir yok")

    vakum = [
        ("tr.lproj tablo", len(tablolar), 20),
        ("Swift", len(swiftler), 500),
        ("ⓘ TR json", len(bilgiler), 30),
        ("paket TR", len(paketler), 10),
    ]
    for ad, sayi, alt in vakum:
        if sayi < alt:
            bulgu.append(f"K6 VAKUM: {ad} {sayi} < {alt}")

    ozet = " · ".join(f"{ad} {sayi}" for ad, sayi, _ in vakum)
    if bulgu:
        print(f"🔴 tr_kombo_guard: TR'de mekanik 'combo' {len(bulgu)} yer (KARAR 59 d; unvan seti 59 d′ istisnası adıyla) [{ozet}]")
        for b in bulgu:
            print("   " + b)
        return 1
    print(f"✅ tr_kombo_guard: TR mekanik söz kombo; istisna {len(ISTISNA)} satır, hepsi canlı [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
