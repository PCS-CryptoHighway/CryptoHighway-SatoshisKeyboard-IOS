#!/usr/bin/env python3
"""
X405 · `.strings` AYRIŞMA NÖBETİ — Apple'ın okuduğu tablo = yazılan tablo (2026-11-17)

NEDEN VAR
  `730861266` (Onay 288 G10) `{en,tr}.lproj/DayLedger.strings` içindeki bir blok
  yorumun İÇİNE `/* [K] */` yazdı. Blok yorum iç içe GİRMEZ: yorum içteki `*/`de
  kapandı, kalan metin çöp oldu ve Apple'ın ayrıştırıcısı (`plutil`, uygulamanın
  `Bundle` okuyuşu da aynı biçim) 42 kaydın yalnız **2**'sini okudu. Oyuncu Gün
  Defteri'nde 40 satırı ham anahtar / varsayılan olarak gördü.
  Filo yeşildi, çünkü bütün nöbetler tabloyu `tools/ortak/kaynak.py`
  `strings_kayitlari` ile okur: o desen SATIR BAŞINA çıpalıdır ve yorum
  durumunu bilmez — 42'nin 42'sini "canlı" saydı. Hiçbir nöbet Apple'a sormadı.

YASALAR (her dosya için)
  A1  APPLE = SATIR — `plutil -convert json` anahtar kümesi, satır başındaki
      (`/* … */` mühür öneki serbest) `"anahtar" =` satırlarının kümesine EŞİT ve
      satır sayısı = Apple sayısı (mükerrer satır da kırmızı). plutil okuyamazsa 🔴.
  A2  İÇ İÇE YORUM YOK — açık bir blok yorumun içinde `/*` geçmez (dize ve `//`
      satır yorumu ayrıştırılarak). İçteki `/*` bugün zararsız olsa bile içine bir
      `*/` girdiği gün A1 kusuru doğar.
  A3  TABLO BOŞ DEĞİL — her Localization tablosu en az 1 anahtar okutur.
KAPSAM
  `CryptoHighway/Localization/*.lproj/*.strings` (gemideki tablolar) +
  `ContentPacks/**/*.strings` ve `ContentPacks/**/*.strings.pending` (tabloların
  kaynak blokları). `reports/` arşiv karnedir, kapsam dışı. `.`-dizinler atlanır.
VAKUM (ölçüldü 2026-11-17, 7f7de24c + X405)
  V1 Localization tablosu ≥ 58 (EN 29 · TR 29) ve iki dilin tablo adları EŞİT
  V2 Localization anahtar toplamı (Apple) ≥ 13000 (ölçüm 13278)
  V3 ContentPacks dosyası ≥ 40 (ölçüm 40)
  V4 `DayLedger` iki dilde ≥ 42 anahtar (ölçüm 42 / 42)
  K0 ALET SINAVI — plutil gerçekten koşar: düz örnek 2 anahtar, iç içe yorumlu
     örnek < 2 anahtar okutmalı. Alet yoksa / körse sonuç ÖLÇÜLEMEDİ = 🔴.

Kullanım: python3 tools/numbers/x405_strings_ayrisma_guard.py [--kok <depo kökü>]
"""
from __future__ import annotations

import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

PLUTIL = "plutil"
KOK = Path(__file__).resolve().parents[2]
if "--kok" in sys.argv:
    KOK = Path(sys.argv[sys.argv.index("--kok") + 1]).resolve()

SATIR = re.compile(r'^(?:/\*[^\n]*?\*/[ \t]*)?"((?:[^"\\]|\\.)*)"[ \t]*=', re.M)
KACIS = {"n": "\n", "t": "\t", "r": "\r", '"': '"', "\\": "\\"}

V1_EN_AZ, V2_EN_AZ, V3_EN_AZ, V4_EN_AZ = 58, 13000, 40, 42


def coz(s: str) -> str:
    def f(m):
        g = m.group(1)
        if g[0] == "U" and len(g) == 5:
            return chr(int(g[1:], 16))
        return KACIS.get(g, g)
    return re.sub(r"\\(U[0-9a-fA-F]{4}|.)", f, s)


def satir_anahtarlari(metin: str) -> list[str]:
    return [coz(m.group(1)) for m in SATIR.finditer(metin)]


def apple(yol: Path):
    """→ (anahtar kümesi | None, hata). plutil okuyamazsa None."""
    try:
        r = subprocess.run([PLUTIL, "-convert", "json", "-o", "-", str(yol)],
                           capture_output=True, text=True, timeout=60)
    except (OSError, subprocess.SubprocessError) as e:
        return None, f"{type(e).__name__}: {e}"
    if r.returncode != 0:
        return None, (r.stderr or r.stdout).strip()[:160]
    try:
        d = json.loads(r.stdout)
    except ValueError as e:
        return None, f"JSON değil: {e}"
    if not isinstance(d, dict):
        return None, "sözlük değil"
    return d, ""


def ic_ice_yorumlar(metin: str) -> list[int]:
    """Açık blok yorumun içinde geçen `/*`lerin satır numaraları."""
    i, durum, L, bulunan = 0, 0, len(metin), []
    while i < L:
        c, c2 = metin[i], metin[i:i + 2]
        if durum == 0:              # kod
            if c == '"':
                durum = 1
            elif c2 == "/*":
                durum, i = 2, i + 1
            elif c2 == "//":
                durum, i = 3, i + 1
        elif durum == 1:            # dize
            if c == "\\":
                i += 1
            elif c == '"':
                durum = 0
        elif durum == 2:            # blok yorum
            if c2 == "*/":
                durum, i = 0, i + 1
            elif c2 == "/*":
                bulunan.append(metin.count("\n", 0, i) + 1)
                i += 1
        elif c == "\n":             # satır yorumu
            durum = 0
        i += 1
    return bulunan


def alet_sinavi() -> str:
    with tempfile.TemporaryDirectory() as td:
        duz, kirik = Path(td, "duz.strings"), Path(td, "kirik.strings")
        duz.write_text('/* a */\n"x" = "1";\n"y" = "2";\n', encoding="utf-8")
        kirik.write_text('/* a /* b */ c */\n"x" = "1";\n"y" = "2";\n', encoding="utf-8")
        d1, h1 = apple(duz)
        d2, _ = apple(kirik)
        if d1 is None:
            return f"plutil düz örneği okuyamadı ({h1})"
        if len(d1) != 2:
            return f"plutil düz örnekte {len(d1)} anahtar okudu (2 beklenir)"
        if d2 is not None and len(d2) >= 2:
            return "plutil iç içe yorumlu örneği tam okudu — alet kusuru göremiyor"
    return ""


def kapsam() -> tuple[list[Path], list[Path]]:
    def gizli(p: Path) -> bool:
        return any(par.startswith(".") for par in p.relative_to(KOK).parts)
    yer = sorted(p for p in (KOK / "CryptoHighway/Localization").glob("*.lproj/*.strings") if not gizli(p))
    paket = sorted(p for p in (KOK / "ContentPacks").rglob("*")
                   if p.is_file() and (p.name.endswith(".strings") or p.name.endswith(".strings.pending"))
                   and not gizli(p))
    return yer, paket


def main() -> int:
    ihlal: list[str] = []
    k0 = alet_sinavi()
    if k0:
        print(f"🔴 X405 STRINGS AYRIŞMA — ÖLÇÜLEMEDİ: K0 {k0}")
        return 1

    yer, paket = kapsam()
    yer_toplam, dayledger = 0, {}
    for p in yer + paket:
        ad = p.relative_to(KOK)
        metin = p.read_text(encoding="utf-8")
        satirlar = satir_anahtarlari(metin)
        for no in ic_ice_yorumlar(metin):   # A2, Apple okuyamasa da sorulur
            ihlal.append(f"A2 {ad}:{no}: blok yorumun içinde `/*` (iç içe yorum)")
        d, hata = apple(p)
        if d is None:
            ihlal.append(f"A1 {ad}: plutil OKUYAMADI ({hata})")
            continue
        if len(d) != len(satirlar) or set(d) != set(satirlar):
            eksik = sorted(set(satirlar) - set(d))[:3]
            fazla = sorted(set(d) - set(satirlar))[:3]
            ihlal.append(f"A1 {ad}: Apple {len(d)} anahtar okuyor, dosyada {len(satirlar)} satır "
                         f"(Apple'da yok: {eksik} · satırda yok: {fazla})")
        if p in yer:
            yer_toplam += len(d)
            if not d:
                ihlal.append(f"A3 {ad}: tablo BOŞ okunuyor")
            if p.name == "DayLedger.strings":
                dayledger[p.parent.name] = len(d)

    en = {p.name for p in yer if p.parent.name == "en.lproj"}
    tr = {p.name for p in yer if p.parent.name == "tr.lproj"}
    if len(yer) < V1_EN_AZ or en != tr:
        ihlal.append(f"V1 VAKUM: Localization {len(yer)} tablo (≥ {V1_EN_AZ}) · EN {len(en)} · TR {len(tr)} "
                     f"· yalnız EN {sorted(en - tr)[:3]} · yalnız TR {sorted(tr - en)[:3]}")
    if yer_toplam < V2_EN_AZ:
        ihlal.append(f"V2 VAKUM: Localization anahtar toplamı {yer_toplam} (≥ {V2_EN_AZ})")
    if len(paket) < V3_EN_AZ:
        ihlal.append(f"V3 VAKUM: ContentPacks {len(paket)} dosya (≥ {V3_EN_AZ})")
    for dil in ("en.lproj", "tr.lproj"):
        if dayledger.get(dil, 0) < V4_EN_AZ:
            ihlal.append(f"V4 VAKUM: {dil}/DayLedger.strings {dayledger.get(dil, 0)} anahtar (≥ {V4_EN_AZ})")

    if ihlal:
        print(f"🔴 X405 STRINGS AYRIŞMA KIRIK: {len(ihlal)} ihlal")
        for x in ihlal:
            print("   ✕ " + x)
        return 1
    print(f"✅ X405 STRINGS AYRIŞMA: {len(yer)} tablo + {len(paket)} kaynak blok · Apple = satır · "
          f"iç içe yorum 0 · Localization {yer_toplam} anahtar · DayLedger "
          f"{dayledger.get('en.lproj')}/{dayledger.get('tr.lproj')}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
