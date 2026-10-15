#!/usr/bin/env python3
"""TR KESME NÖBETİ — iOS Blok 317 (KARAR 91; DENETIM-TR-ONAY-18 D-6)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 KARAR 91: kesme işareti EN ve TR'de tek karakter, düz ' (U+0027); kıvrık ’
 (U+2019) kesme olarak hiçbir katalogda yazılmaz. `tr_onay4_guard` K1 yalnız
 `*.lproj` tablolarına bakıyordu; ContentPacks TR aynaları (`*.tr.strings`,
 `*.tr.strings.pending`, `*-icerik.json` TR alanları) taranmıyordu. Onay 18
 D-6 TR değerlerde 9 kıvrık ’ saydı: 8'i Server içerik aynası
 (DayLedger · Sefer), 1'i hukuki onay cümlesi.

 Ölçüm (Blok 317, Server-kunye-ucu-313 = 7e0b755d ve Server origin/sk):
 Server kaynağı `src/content/gun-defteri/gun-defteri.icerik.ts` ve
 `src/features/sefer/sefer.icerik.ts` aynı dört TR değerde hâlâ ’ taşıyor.
 iOS'ta yalnız aynayı değiştirmek `gun_defteri_icerik_guard` (YASA-12 AYNA) ve
 `sefer_icerik_guard` (Y3 AYNA ≡ SUNUCU) nöbetlerini kırar → Server dilimi
 gerekir. O güne dek bu değerler ADIYLA geçici istisnadır ve istisna
 KENDİLİĞİNDEN KAPANIR: Server düzeltince (kaynakta ’ yerine ') ya da iOS
 değeri değişince nöbet kırmızı yanar ve istisnanın silinmesini ister.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  K1 TABLO — `tr.lproj/*.strings` ve `*.stringsdict` DEĞERLERİNDE kıvrık ’ 0.
     Anahtar metni sayılmaz (Swift'in aradığı EN cümle; değişirse çağrı kopar).
  K2 CONTENTPACKS TABLO — `ContentPacks/**/*.tr.strings[.pending]` değerlerinde ’ 0.
  K3 CONTENTPACKS JSON — `ContentPacks/**/*-icerik*.json` TR alanlarında
     (anahtar `TR` · `tr<Büyük>` · `…_TR…`) ’ 0. Tasarım notu alanları
     (parkSebebi · niye · olculenHal) katalog değildir, taranmaz.
  İ1 İSTİSNA — yalnız ISTISNA'da, adıyla: (a) hukuki (Reader) · (b) Server
     aynası (geçici). Bayatlayan istisna 🔴 (iOS değeri artık ’ taşımıyor).
  İ2 SERVER AYNASI ÖLÇÜLÜR — (b) sınıfı her istisnada iOS değeri Server
     kaynağında ’'li hâliyle TAM literal olarak (tırnaktan tırnağa) durmalı. Server düz ' yazdıysa 🔴 «Server
     dilimi indi: aynayı yeniden üret, istisnayı sil»; ikisi de yoksa 🔴 ayrışma.
  V1 VAKUM — tr tablo ≥ 20 · ContentPacks TR tablo ≥ 15 · JSON TR alanı ≥ 300 ·
     taranan TR değer ≥ 3000.

 Tırnak çifti ‘…’ kesme değildir (KARAR 91 tırnak ve tireyi dışarıda bırakır):
 eşleşen ‘ ’ çifti sayımdan önce çıkarılır.
"""
from __future__ import annotations

import json
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
LOC = KOK / "CryptoHighway" / "Localization"
PAKET = KOK / "ContentPacks"
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

GUN = "src/content/gun-defteri/gun-defteri.icerik.ts"
SEFER = "src/features/sefer/sefer.icerik.ts"
HUKUKI = "hukuki"

# İ1 · (göreli yol, anahtar) → (sınıf, Server dosyası ya da neden). Boşaltmak serbest; eklemek karar.
ISTISNA: dict[tuple[str, str], tuple[str, str]] = {
    ("CryptoHighway/Localization/tr.lproj/Localizable.strings", "accept_terms_and_privacy"):
        (HUKUKI, "hukuki onay cümlesi (Kullanım Koşulları · Gizlilik Sözleşmesi) — Reader"),
    # Server aynası — Server dilimi gerekir (Blok 317 raporu); Server düzeltince İ2 kırmızı yanar.
    ("CryptoHighway/Localization/tr.lproj/DayLedger.strings", "dayLedger.clock.day"): ("server", GUN),
    ("CryptoHighway/Localization/tr.lproj/DayLedger.strings", "dayLedger.clock.week"): ("server", GUN),
    ("CryptoHighway/Localization/tr.lproj/DayLedger.strings", "dayLedger.day.capFull.hxp"): ("server", GUN),
    ("CryptoHighway/Localization/tr.lproj/Sefer.strings", "sefer.empty"): ("server", SEFER),
    ("ContentPacks/gun-defteri/DayLedger.tr.strings.pending", "dayLedger.clock.day"): ("server", GUN),
    ("ContentPacks/gun-defteri/DayLedger.tr.strings.pending", "dayLedger.clock.week"): ("server", GUN),
    ("ContentPacks/gun-defteri/DayLedger.tr.strings.pending", "dayLedger.day.capFull.hxp"): ("server", GUN),
    ("ContentPacks/sefer/Sefer.tr.strings.pending", "sefer.empty"): ("server", SEFER),
    ("ContentPacks/gun-defteri/gun-defteri-icerik.json", "ritimler/0/trSaat"): ("server", GUN),
    ("ContentPacks/gun-defteri/gun-defteri-icerik.json", "ritimler/1/trSaat"): ("server", GUN),
    ("ContentPacks/gun-defteri/gun-defteri-icerik.json", "metinler/5/trMetin"): ("server", GUN),
}

STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
DICT_DEGER = re.compile(r"<string>(.*?)</string>", re.S)
TR_ALAN = re.compile(r"(^tr[A-Z])|(^TR$)|(_TR(_|$))")
TIRNAK_CIFTI = re.compile(r"‘[^‘’]*’")
TS_BITISIK = re.compile(r"['\"`]\s*\+\s*\n\s*['\"`]")


def literal(metin: str, s: str) -> bool:
    """`s` Server kaynağında TAM bir dize literali olarak duruyor mu (alt dize yetmez:
    «00:00 UTC’de döner.» «Pazartesi 00:00 UTC’de döner.»nin içinde de geçer)."""
    tirnak = ("'", '"', "`")
    return any(a + s + b in metin for a in tirnak for b in tirnak)


def kivrik(v: str) -> bool:
    return "’" in TIRNAK_CIFTI.sub("", v)


def coz(v: str) -> str:
    return v.replace('\\"', '"').replace("\\n", "\n").replace("\\\\", "\\")


def tablo(yol: pathlib.Path) -> list[tuple[str, str]]:
    cikti = []
    for s in yol.read_text(encoding="utf-8").splitlines():
        m = STRINGS_SATIR.match(s)
        if m:
            cikti.append((m.group(1), coz(m.group(2))))
    return cikti


def json_tr(o, yol: list, cikti: list) -> None:
    if isinstance(o, dict):
        for k, v in o.items():
            if isinstance(v, str) and TR_ALAN.search(k):
                cikti.append(("/".join(map(str, yol + [k])), v))
            else:
                json_tr(v, yol + [k], cikti)
    elif isinstance(o, list):
        for i, v in enumerate(o):
            json_tr(v, yol + [i], cikti)


def main() -> int:
    bulgu: list[str] = []
    degerler: list[tuple[str, str, str, str]] = []  # (yasa, göreli yol, anahtar, değer)

    tr_tablolar = sorted(LOC.glob("tr.lproj/*.strings"))
    tr_sozluk = sorted(LOC.glob("tr.lproj/*.stringsdict"))
    for p in tr_tablolar:
        degerler += [("K1", str(p.relative_to(KOK)), a, v) for a, v in tablo(p)]
    for p in tr_sozluk:
        for i, v in enumerate(DICT_DEGER.findall(p.read_text(encoding="utf-8"))):
            degerler.append(("K1", str(p.relative_to(KOK)), f"<string #{i}>", v))

    paket_tablolar = sorted({p for p in PAKET.rglob("*.tr.strings*") if p.is_file()}
                            | {p for p in PAKET.rglob("*-strings.tr.strings") if p.is_file()})
    for p in paket_tablolar:
        degerler += [("K2", str(p.relative_to(KOK)), a, v) for a, v in tablo(p)]

    json_dosyalar = sorted(p for p in PAKET.rglob("*-icerik*.json") if p.is_file())
    json_alan = 0
    for p in json_dosyalar:
        try:
            veri = json.loads(p.read_text(encoding="utf-8"))
        except json.JSONDecodeError as e:
            bulgu.append(f"K3 {p.relative_to(KOK)} JSON okunamadı ({e}) — ölçülemedi")
            continue
        alanlar: list = []
        json_tr(veri, [], alanlar)
        json_alan += len(alanlar)
        degerler += [("K3", str(p.relative_to(KOK)), a, v) for a, v in alanlar]

    goruldu: dict[tuple[str, str], str] = {}
    sayac = {"K1": 0, "K2": 0, "K3": 0}
    for yasa, ad, a, v in degerler:
        sayac[yasa] += 1
        if not kivrik(v):
            continue
        if (ad, a) in ISTISNA:
            goruldu[(ad, a)] = v
        else:
            bulgu.append(f"{yasa} {ad} {a} «{v[:70]}» kıvrık kesme ’ (KARAR 91: düz ')")

    # İ1 · İ2
    server_metin: dict[str, str | None] = {}
    sunucu = ortak_kok("ev")
    for (ad, a), (sinif, kaynak) in ISTISNA.items():
        if (ad, a) not in goruldu:
            bulgu.append(f"İ1 İSTİSNA BAYAT: {ad} {a} artık kıvrık kesme taşımıyor — istisnayı sil")
            continue
        if sinif != "server":
            continue
        if kaynak not in server_metin:
            yol = sunucu / kaynak
            server_metin[kaynak] = TS_BITISIK.sub("", yol.read_text(encoding="utf-8")) if yol.is_file() else None
        metin = server_metin[kaynak]
        v = goruldu[(ad, a)]
        if metin is None:
            bulgu.append(f"İ2 Server {kaynak} okunamadı ({sunucu.name}) — istisna ölçülemedi, temiz DEĞİL")
        elif literal(metin, v):
            pass  # Server'da da ’ — geçici istisna geçerli (Server dilimi gerekir)
        elif literal(metin, v.replace("’", "'")) or literal(metin, v.replace("’", "\\'")):
            bulgu.append(f"İ2 SERVER DİLİMİ İNDİ: {ad} {a} — Server {kaynak} düz ' yazıyor; "
                         "iOS aynasını yeniden üret ve istisnayı sil")
        else:
            bulgu.append(f"İ2 AYRIŞMA: {ad} {a} «{v[:50]}» Server {kaynak} içinde yok (ne ’ ne ')")

    # V1
    taranan = sum(sayac.values())
    for ad, sayi, alt in (("tr tablo", len(tr_tablolar), 20), ("ContentPacks TR tablo", len(paket_tablolar), 15),
                          ("JSON TR alanı", json_alan, 300), ("taranan TR değer", taranan, 3000)):
        if sayi < alt:
            bulgu.append(f"V1 VAKUM {ad} {sayi} < {alt}")

    gecici = sum(1 for s, _ in ISTISNA.values() if s == "server")
    ozet = (f"tr tablo {len(tr_tablolar)}+{len(tr_sozluk)} dict · ContentPacks TR tablo {len(paket_tablolar)} · "
            f"JSON TR alanı {json_alan} · taranan K1 {sayac['K1']} K2 {sayac['K2']} K3 {sayac['K3']} · "
            f"istisna {len(ISTISNA)} (hukuki {len(ISTISNA) - gecici} · Server aynası {gecici})")
    if bulgu:
        print(f"🔴 kesme_tr_317_guard: {len(bulgu)} bulgu [{ozet}]")
        for b in bulgu:
            print("   ·", b)
        return 1
    print(f"✅ kesme_tr_317_guard: TR kıvrık kesme 0 (adıyla istisna dışında) [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
