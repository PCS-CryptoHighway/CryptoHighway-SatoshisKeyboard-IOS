#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""UYANIŞ · AYNI ROL TEK SÖZ, TEK KAYNAK — KARAR 88 (iOS Blok 143, 2026-10-09).

Uyanış'ın iki yüzeyi aynı rolü kendi literaliyle söylüyordu:
  · Arcade tur sonucu "Bitcoin went Up." (SKUyanis.strings) ↔ onaylı katalog
    `sk.arcade.gitti` "Price went UP." (Server i18n aynası, Localizable.strings);
    yön sözü "Up/Yukarı" ↔ katalog etiketi "UP/YUKARI".
  · First Strike tablosunun kendi satırı hep "You/Sen" — hesap bağlı olsa da;
    iOS'un öteki tablo satırları (`sk.arcade.sen` · `sk.m3.piyasa.board.sen`
    · `etiket.you`) "YOU/SEN".

Yasalar:
  U1 TEK KAYNAK — `uyanis.arcade.gitti` · `gitti.kucuk` · `up` · `down`
     SKUyanis.strings (en+tr) ve `SKUyanisMetin.enYedek`te YOK; Swift'te
     bu anahtarların adı geçmez.
  U2 KATALOG — Arcade sonucu `AppLocale.t("sk.arcade.gitti")` /
     `"sk.arcade.gitti.kucuk"`i okur; yön sözü `SKArcadeYon.ad` (katalog
     `sk.arcade.up/down`). Katalog satırları EN+TR'de var.
  U3 KENDİ SATIRI — Strike tablosunda `uyanis.tablo.sen` yalnız YEDEK:
     aynı gövdede hesap bağlılığı (`linked`/`connected`) ve oyuncu adı
     (`username`) okunur; TR "SEN", EN "YOU".
  U4 ZAMAN — tablo başlığı sunucunun `windowHours`unu basar; uyanış
     tablolarında "this minute" / "bu dakika" 0.
  U5 VAKUM — dosyalar okunur, anahtar tabloları boş değil.
  U6 ÇOĞUL (Blok 143 kare turu: EN "1 players live") — tablo canlı sayacı
     `SKUyanis.stringsdict`ten (`SKUyanisMetin.cogul`, seçili dil bundle'ı):
     EN one "player" · other "players"; TR tek biçim; `.strings`te ve
     `enYedek`te düz çoğul satırı kalmaz.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
LOC = UYG / "Localization"
UY_EN = LOC / "en.lproj" / "SKUyanis.strings"
UY_TR = LOC / "tr.lproj" / "SKUyanis.strings"
LO_EN = LOC / "en.lproj" / "Localizable.strings"
LO_TR = LOC / "tr.lproj" / "Localizable.strings"
METIN = UYG / "SK" / "Uyanis" / "SKUyanisMetin.swift"
ARCADE = UYG / "SK" / "Uyanis" / "SKUyanisArcadeSahnesi.swift"
STRIKE = UYG / "SK" / "Uyanis" / "SKUyanisStrikeSahnesi.swift"

KALKAN = ("uyanis.arcade.gitti", "uyanis.arcade.gitti.kucuk", "uyanis.arcade.up", "uyanis.arcade.down")
KATALOG = ("sk.arcade.gitti", "sk.arcade.gitti.kucuk", "sk.arcade.up", "sk.arcade.down")
SATIR = re.compile(r'^\s*"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)


def tablo(p: Path) -> dict[str, str]:
    return dict(SATIR.findall(p.read_text(encoding="utf-8"))) if p.is_file() else {}


def yorumsuz(kod: str) -> str:
    kod = re.sub(r"/\*.*?\*/", "", kod, flags=re.S)
    return "\n".join(re.sub(r"//.*$", "", s) for s in kod.splitlines())


def govde(kod: str, imza: str) -> str | None:
    m = re.search(imza, kod)
    if not m:
        return None
    bas = kod.find("{", m.end())
    if bas == -1:
        return None
    d = 0
    for j in range(bas, len(kod)):
        if kod[j] == "{":
            d += 1
        elif kod[j] == "}":
            d -= 1
            if d == 0:
                return kod[bas:j + 1]
    return None


def main() -> int:
    ihlal: list[str] = []
    dosyalar = (UY_EN, UY_TR, LO_EN, LO_TR, METIN, ARCADE, STRIKE)
    eksik = [str(p.relative_to(KOK)) for p in dosyalar if not p.is_file()]
    if eksik:
        print(f"🔴 UYANIŞ TEK KAYNAK — U5 VAKUM: dosya yok {eksik}")
        return 1
    uy_en, uy_tr, lo_en, lo_tr = tablo(UY_EN), tablo(UY_TR), tablo(LO_EN), tablo(LO_TR)
    if min(len(uy_en), len(uy_tr), len(lo_en), len(lo_tr)) < 20:
        print("🔴 UYANIŞ TEK KAYNAK — U5 VAKUM: tablo boş ya da okunamadı")
        return 1
    metin = METIN.read_text(encoding="utf-8")
    arcade = yorumsuz(ARCADE.read_text(encoding="utf-8"))
    strike = yorumsuz(STRIKE.read_text(encoding="utf-8"))

    # U1 — uyanışın kendi literali kalktı
    for k in KALKAN:
        for ad, t in (("SKUyanis en", uy_en), ("SKUyanis tr", uy_tr)):
            if k in t:
                ihlal.append(f"U1 {ad} hâlâ `{k}` taşıyor — cümlenin evi katalog (KARAR 88 a)")
        if f'"{k}"' in metin:
            ihlal.append(f"U1 SKUyanisMetin.enYedek hâlâ `{k}` taşıyor")
        for ad, kod in (("ArcadeSahnesi", arcade), ("StrikeSahnesi", strike)):
            if f'"{k}"' in kod:
                ihlal.append(f"U1 {ad} `{k}` okuyor — katalog `sk.arcade.*` okunmalı")

    # U2 — katalog okunur, katalog satırı EN+TR'de var
    for k in KATALOG:
        if k not in lo_en or k not in lo_tr:
            ihlal.append(f"U2 katalog satırı EN/TR'de yok: {k}")
    aciklama = govde(arcade, r"func\s+aciklama\s*\(") or ""
    if 'AppLocale.t("sk.arcade.gitti' not in aciklama or '"sk.arcade.gitti.kucuk"' not in aciklama:
        ihlal.append("U2 Arcade sonucu (`aciklama`) `sk.arcade.gitti` / `gitti.kucuk` katalogunu okumuyor")
    yon = govde(arcade, r"func\s+skTarafMetni\s*\(") or ""
    if "SKArcadeYon.ad(" not in yon:
        ihlal.append("U2 yön sözü (`skTarafMetni`) katalog etiketi `SKArcadeYon.ad` değil")

    # U3 — kendi satırı: hesap bağlıysa ad, değilse SEN/YOU
    if uy_tr.get("uyanis.tablo.sen") != "SEN":
        ihlal.append(f"U3 TR `uyanis.tablo.sen` «{uy_tr.get('uyanis.tablo.sen')}» — aynı rol «SEN» (sk.arcade.sen)")
    if uy_en.get("uyanis.tablo.sen") != "YOU":
        ihlal.append(f"U3 EN `uyanis.tablo.sen` «{uy_en.get('uyanis.tablo.sen')}» — aynı rol «YOU»")
    if '"uyanis.tablo.sen": "YOU"' not in metin:
        ihlal.append("U3 SKUyanisMetin.enYedek `uyanis.tablo.sen` «YOU» değil (yedek EN ≡ tablo)")
    ad_govde = govde(strike, r"func\s+kendiAdi\s*\(") or ""
    if not ad_govde:
        ihlal.append("U3 Strike tablosunda `kendiAdi(...)` yok — kendi satırı hep yedek sözü basıyor")
    else:
        if not re.search(r"\.(linked|connected)\b", ad_govde):
            ihlal.append("U3 `kendiAdi` hesap bağlılığını okumuyor (`account.linked` / `connected`)")
        if '"uyanis.tablo.sen"' not in ad_govde:
            ihlal.append("U3 `kendiAdi` yedeği `uyanis.tablo.sen` değil")
    if strike.count('"uyanis.tablo.sen"') != 1 or '"uyanis.tablo.sen"' not in ad_govde:
        ihlal.append("U3 `uyanis.tablo.sen` `kendiAdi` dışında okunuyor — tablo satırı adı atlıyor")
    if "kendiAdi(" not in strike.replace("func kendiAdi(", ""):
        ihlal.append("U3 tablo satırı `kendiAdi(...)` çağırmıyor")

    # U4 — zaman sözü sunucunun penceresi
    if "uyanis.tablo.baslik" not in uy_en or "%@" not in uy_en.get("uyanis.tablo.baslik", ""):
        ihlal.append("U4 EN `uyanis.tablo.baslik` pencere yer tutucusu taşımıyor")
    if not re.search(r'"uyanis\.tablo\.baslik"\)\s*,\s*SKStrikeSaatBicimi\.metin\(alan\.windowHours', strike):
        ihlal.append("U4 tablo başlığı sunucunun `windowHours`unu basmıyor")
    for ad, t in (("SKUyanis en", uy_en), ("SKUyanis tr", uy_tr)):
        for k, v in t.items():
            if re.search(r"this minute|bu dakika", v, re.I):
                ihlal.append(f"U4 {ad} `{k}` «{v}» — sunucu penceresi 24 saat, 'bu dakika' yanlış ad")

    # U6 — canlı oyuncu sayacı tekil/çoğul
    import plistlib
    sd = {}
    for dil in ("en", "tr"):
        yol = LOC / f"{dil}.lproj" / "SKUyanis.stringsdict"
        try:
            sd[dil] = plistlib.loads(yol.read_bytes()).get("uyanis.tablo.canli", {})
        except (OSError, ValueError):
            ihlal.append(f"U6 {dil} `SKUyanis.stringsdict` okunamadı")
    if len(sd) == 2:
        def kural(g: dict) -> dict:
            alt = [v for v in g.values() if isinstance(v, dict)]
            return alt[0] if alt else {}
        e, t = kural(sd["en"]), kural(sd["tr"])
        if "players" in e.get("one", "players") or "players" not in e.get("other", ""):
            ihlal.append(f"U6 EN tekil/çoğul yanlış (one «{e.get('one')}» · other «{e.get('other')}») — '1 players live'")
        if not t.get("other") or t.get("other") == e.get("other"):
            ihlal.append("U6 TR `uyanis.tablo.canli` yok ya da EN kopyası")
    for ad, tb in (("SKUyanis en", uy_en), ("SKUyanis tr", uy_tr)):
        if "uyanis.tablo.canli" in tb:
            ihlal.append(f"U6 {ad} düz `uyanis.tablo.canli` taşıyor — çoğul stringsdict'te")
    if '"uyanis.tablo.canli":' in metin:
        ihlal.append("U6 `enYedek` düz `uyanis.tablo.canli` taşıyor")
    if 'SKUyanisMetin.cogul("uyanis.tablo.canli"' not in strike:
        ihlal.append("U6 tablo canlı sayacı `SKUyanisMetin.cogul` ile kurulmuyor")
    cg = govde(metin, r"static\s+func\s+cogul\s*\(") or ""
    if "bundle(for: AppLocale.code)" not in cg or "table: tablo" not in cg:
        ihlal.append("U6 `SKUyanisMetin.cogul` seçili dilin `SKUyanis` tablosunu okumuyor")

    if ihlal:
        print(f"🔴 UYANIŞ TEK KAYNAK — {len(ihlal)} ihlal (KARAR 88)")
        for s in ihlal:
            print("   · " + s)
        return 1
    print(f"✅ UYANIŞ TEK KAYNAK — Arcade sonucu katalogdan · yön etiketi katalogdan · "
          f"kendi satırı ad/SEN · pencere sunucudan ({len(uy_en)} + {len(uy_tr)} satır)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
