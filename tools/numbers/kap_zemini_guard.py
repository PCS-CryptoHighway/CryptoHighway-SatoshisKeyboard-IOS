#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — KAP ZEMİNİ (kap dilinin ikinci ayağı: DOLGU/ZEMİN)

═══ KARDEŞ NÖBETİN YAZILI KÖR NOKTASI ══════════════════════════════════════
`kap_dili_guard` kendi başlığında şunu itiraf ediyor:
    "Bu nöbet YARIÇAPI sayar; DOLGU ve ZEMİN ÖLÇÜLMEZ.
     Kap dilinin üç ayağı var, bu araç birini tutuyor."
Bu nöbet o ikinci ayağı tutar. Kardeşinin yerine geçmez, yanına durur.

═══ NEDEN ŞİMDİ ════════════════════════════════════════════════════════════
Reader FOOTING kartını işaret etti: *"gri background ... bir sürü saçma sapan
renk uyumsuzluğu ... bizim tasarımdan kopuk"* — ve ekledi: *"verdiğim örneği
bir AÇI olarak gör, istediğim tek şey olarak değil."*

Planın OKUMA YASASI (`continue-nifty-pnueli.md`) da aynısını söylüyor:
    "verdiği her detay bir ÖRNEKTİR, kapsamın kendisi değil ... bu sınıftaki
     yaklaşımı OYUNUN HER YERİNE uygularım. Kapsam parça değil TOPOLOJİDİR.
     Bir promptu dar yorumlayıp geçiştirmek bu planın ihlalidir."

⇒ FOOTING düzeltilmedi; SINIF ölçüldü:
    679 kap çizimi · 141 AYRI kart malzemesi · 175 kap çizen yüzey dosyası
    kanonik kabuk (`cardStyle`) bunların 15'inde (%9)

⚠ ASIL BULGU: FOOTING kanonu KULLANAN 15 yüzeyden biriydi. Yabancı
  görünmesinin sebebi yama olması değil, KANONUN VARSAYILANIYDI —
  `.colorSurfaceDark` (opak gri, 14 kullanım); oyunun fiilî kartı ise
  `.colorBlack.opacity(0.2)` (şeffaf, 28 kullanım). Sefer · Hunt · DayLedger ·
  KeyNetwork · Footing — eklediğimiz HER yeni yüzey o griyi miras aldı.
  **Bir kanonu kimse benimsemiyorsa, kanon YANLIŞTIR.** Malzeme ölçümle
  seçildi ve `Color.kartZemini` olarak ADLANDIRILDI.

═══ YASALAR ════════════════════════════════════════════════════════════════
  Z1  KART MALZEMESİ ARTMAZ.            (mandal — ayrı dolgu sayısı)
  Z2  KANONİK KABUK GERİLEMEZ.          (mandal + zemin — `cardStyle` çağrısı)
  Z3  KANONUN VARSAYILANI ADLANDIRILMIŞ. `fill` varsayılanı TOKEN olmalı;
      adsız varsayılan, herkesin kendi rengini seçmesinin başlangıcıdır.
  Z4  TEK EKRAN TEK MALZEME (numune). `LFAGame` kendi kabuğunu kurmaz.

═══ VAKUM ══════════════════════════════════════════════════════════════════
  V1  Kap çizimi `KAP_TABANI`nın altına düşerse tarama DARALMIŞTIR.
      ⚠ Bu nöbetin İLK ölçümü tam bu tuzağa düştü: desen `.fill(`in bitişik
        olmasını istiyordu ve 679 kabın 23'ünü gördü. Daraltılmış bir tarama
        TEMİZ bir taramaya benzer.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
RENK = KAYNAK / "Extensions&Enums/Color.swift"
OYUN = KAYNAK / "View/Main/Game/LFAGame.swift"
TABAN_DOSYA = Path(__file__).with_name("kap_zemini_taban.txt")

KAP_TABANI = 500
KANON_ZEMINI = 20

KAP = re.compile(r"RoundedRectangle\s*\(")
FILL = re.compile(r"\.fill\(\s*([^\n]+?)\s*\)")


def suz(t: str) -> str:
    t = re.sub(r"^[^\S\n]*//.*$", "", t, flags=re.M)
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)


def taban_oku():
    if not TABAN_DOSYA.exists():
        return None
    for s in TABAN_DOSYA.read_text(encoding="utf-8").splitlines():
        s = s.strip()
        if s and not s.startswith("#"):
            try:
                a, b = s.split()
                return int(a), int(b)
            except ValueError:
                return None
    return None


BASLIK = "# KAP ZEMİNİ MANDALI — ayrı kart malzemesi · kanonik kabuk çağrısı"


def taban_yaz(malzeme, kanon, not_=""):
    # #458 (denetci-3 RET, üçüncü kez): `--yaz` eskiden dosyayı baştan yazıp YÜKSELTME / DÜŞÜŞ / SIKILMA tarihçesini
    # siliyordu. Şimdi yalnız başlık + son «# MANDAL:» satırı + değer yenilenir; öteki yorum satırları sırasıyla kalır.
    tarihce = []
    if TABAN_DOSYA.exists():
        for s in TABAN_DOSYA.read_text(encoding="utf-8").splitlines():
            if s.startswith("#") and s != BASLIK and not s.startswith("# MANDAL:"):
                tarihce.append(s)
    satirlar = [BASLIK] + ([f"# {not_}"] if not_ else []) + tarihce + [f"{malzeme} {kanon}"]
    TABAN_DOSYA.write_text("\n".join(satirlar) + "\n", encoding="utf-8")


# Mandal/taban yazımı yalnız `--yaz` ile; `--ilk-olcum` yalnız olmayan tabanı kurar — süit salt-okur (tools/ortak/yazim_kapisi.py, 2026-11-01).
import os as _os, sys as _sys  # noqa: E401,E402
_sys.path.insert(0, _os.path.join(_os.path.dirname(_os.path.abspath(__file__)), "..", "ortak"))
import yazim_kapisi  # noqa: E402
yazim_kapisi.kur()


def main() -> int:
    kap = 0
    malzeme = set()
    kanon = 0
    for p in sorted(KAYNAK.rglob("*.swift")):
        try:
            t = suz(p.read_text(encoding="utf-8"))
        except (OSError, UnicodeDecodeError):
            continue
        # M1-E §4: `SKYuzeyKarti` kanonik kabuğun SK sarmalayıcısıdır (içinde
        # `cardStyle` çağırır); ona inen bir kart kanondan DÜŞMEZ, kanona girer.
        kanon += len(re.findall(r"\.cardStyle\s*\(|\bSKYuzeyKarti\s*[({]", t))
        for k in KAP.finditer(t):
            kap += 1
            m = FILL.search(t[k.end():k.end() + 260])
            if m:
                malzeme.add(m.group(1).strip().replace("Color.", "."))

    n = len(malzeme)
    print(f"ⓘ {kap} kap çizimi · {n} ayrı malzeme · {kanon} kanonik kabuk çağrısı")

    if kap < KAP_TABANI:
        print(f"🔴 V1 TARAMA DARALDI: {kap} kap < {KAP_TABANI}")
        print("   Daraltılmış bir tarama TEMİZ bir taramaya benzer.")
        return 1

    hata = 0
    renk = suz(RENK.read_text(encoding="utf-8"))
    # M1-B1 (2026-09-21): malzeme temaya bağlandı (`static var kartZemini:
    # Color { … }`) — Pro'da bugünkü değer (siyah α0,2), açık temalarda opak
    # panel. Aranan şey ADIN VARLIĞI; şekli `let` ya da `var` olabilir.
    if not re.search(r"static (?:let|var) kartZemini\b", renk):
        print("🔴 Z3 MALZEMENİN ADI YOK — `Color.kartZemini` sökülmüş.")
        hata = 1
    if not re.search(r"fill:\s*Color\s*=\s*\.kartZemini", renk):
        print("🔴 Z3 KANONUN VARSAYILANI ADSIZ: `cardStyle` `fill` varsayılanı")
        print("   bir TOKEN değil. Adsız varsayılan, 141 malzemenin başlangıcıdır.")
        hata = 1

    oyun = suz(OYUN.read_text(encoding="utf-8"))
    if ".cardStyle()" not in oyun:
        print("🔴 Z4 NUMUNE BOZULDU: `LFAGame` kanonik kabuğu çağırmıyor.")
        hata = 1
    if re.search(r"func cardWrap[\s\S]{0,400}?RoundedRectangle[\s\S]{0,140}?\.fill\(", oyun):
        print("🔴 Z4 YEREL KABUK GERİ GELDİ: `cardWrap` kendi dolgusunu kuruyor.")
        print("   Aynı ekranda iki kart malzemesi = Reader'ın gördüğü 'gri'.")
        hata = 1

    taban = taban_oku()
    if taban is None:
        # DENETIM-M1B #41 (M1-E · E-0): taban yoksa YEŞİL DÖNMEZ. Dosya kaybolursa
        # nöbet kendi tabanını yazıp "temiz" diyordu — ölçülemeyen şey geçmiş sayılmaz.
        # İlk ölçüm yalnız açık bayrakla yazılır.
        if "--ilk-olcum" not in sys.argv:
            print("🔴 VAKUM: taban dosyası yok — 'taban yok' yeşil sayılmaz. "
                  "İlk ölçüm yalnız açık bayrakla: python3 tools/numbers/kap_zemini_guard.py --ilk-olcum")
            return 1
        taban_yaz(n, kanon, "İlk ölçüm 2026-09-15.")
        print(f"ⓘ taban yazıldı: {n} malzeme · {kanon} kanon")
        return hata
    t_malzeme, t_kanon = taban

    if n > t_malzeme:
        print(f"🔴 Z1 KART MALZEMESİ ARTTI: {n} > taban {t_malzeme}")
        print("   Her yeni malzeme, oyunun diline eklenmiş bir LEHÇEDİR.")
        hata = 1
    if kanon < t_kanon:
        print(f"🔴 Z2 KANONİK KABUK GERİLEDİ: {kanon} < taban {t_kanon}")
        hata = 1
    if kanon < KANON_ZEMINI:
        print(f"🔴 Z2 KANON ZEMİNİ: {kanon} < {KANON_ZEMINI} — kabuk ölüyor.")
        hata = 1

    if not hata and (n < t_malzeme or kanon > t_kanon):
        taban_yaz(n, kanon, f"MANDAL: {t_malzeme}/{t_kanon} → {n}/{kanon}")
        print(f"🟢 MANDAL SIKILDI: {t_malzeme}/{t_kanon} → {n}/{kanon}")
    return hata


sys.exit(main())
