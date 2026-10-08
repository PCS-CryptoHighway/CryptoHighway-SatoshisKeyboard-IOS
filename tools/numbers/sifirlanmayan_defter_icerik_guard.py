#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""WHAT REMAINS (sifirlanmayan defter) — icerik nobeti (2026-09-11 · hat 21.6).

NIYE VAR
========
Oyunun bugun canli iki ritmi de SIFIRLANIYOR (`dailyChainCount` gece yarisi
1'e doner, haftalik ray `% 7` ile basa sarar). Omur boyu biriken tek sayac
(`totalExecutions`) hicbir oyuncu yuzeyinde ADIYLA gorunmuyordu ve ustunde
odeyen hicbir dugum yoktu. Bu katman o bosluga gelir.

Bir kazanim katmaninin en kolay bozulma yolu SESSIZ olanidir: esik kayar,
odul egrisi ters doner, rozet dili satin alinana benzer, ya da ayni sayacin
ustune IKINCI bir merdiven kurulur ve oyuncu ayni emek icin iki kez
kutlanir. Bu nobet tam olarak bunlari imkansiz kilar.

Denetledigi yuzey:
  ContentPacks/sifirlanmayan-defter/sifirlanmayan-defter-icerik.json  (iOS tek kaynak)
  ContentPacks/sifirlanmayan-defter/WhatRemains.{en,tr}.strings.pending
  CryptoHighway/Model/RecordsLedger.swift          (komsu merdiven — TETIK cakismasi)
  CryptoHighway/Extensions&Enums/Color.swift       (token gercekten tanimli mi)
  sunucu deposu: src/features/defter/defter.katalogu.ts  (AYNA)

ON ALTI YASA
============
 Y0  VAKUM              sayac/basamak/hareket/dize sayimi 0 ise nobet KIRMIZI.
                        "0/0 yesil" bir basari degil korluktur.
 Y1  KANALSIZ ICERIK    her sayac ve her basamak KAPALI olmayan bir `kanal`
                        adi tasir; sayac ayrica SEMBOL capali kaynak tasir ve
                        o sembol sunucudaki o dosyada GERCEKTEN gecer.
 Y2  AYNA               iOS JSON sunucu katalogunun BIREBIR kopyasi: ad ·
                        mantra · bos durum · sayac kimlikleri/turleri/kaynak
                        alanlari · basamak kodlari/esikleri/odulleri/rozetleri.
                        Ayrisirlarsa iki gercek olur.
 Y3  KAZANILAN != SATIN her basamak `gorselDil=KAZANIM` ve `rozetTokeni=
                        brandGold`; token Color.swift'te TANIMLI; bu yuzeyde
                        satin alinabilir oge sayisi 0 ⇒ notr rozet de yok.
 Y4  SATILMAZ           `satis.satilir=false`; JSON'da fiyat/sku/iap/bedel
                        ANAHTARI hicbir derinlikte dogmaz. Yapisal denetim:
                        olmayan alan doldurulamaz.
 Y5  P1X ASLA           her basamak `odulP1x == 0` ve `odulItemKodlari` BOS.
 Y6  BIRIM ODUL DUSER   Gold/esik KESIN azalir — "uzun oyna, orantisiz kazan"
                        cumlesi kurulamaz; beyan edilen `birimBasinaOdul`
                        hesapla birebir tutar.
 Y7  MERDIVEN + ULASIM  esikler KESIN artar; ilk basamak olculen gunluk
                        tavanin (100 zincir) ALTINDA ⇒ 1. GUNDE acilir.
                        Sifir oyunculu bir oyunda haftalar suren ilk basamak
                        olu vaattir.
 Y8  SAHTE ACILIYET YOK gorunen metinde geri sayim / "son sans" sozlugu YASAK.
 Y9  ERTELEME YOK       streak freeze / telafi jetonu sozlugu YASAK.
 Y10 SAKINLESTIRME YOK  "merak etme / sorun degil / rahat ol" YASAK. Zorluk
                        bir bedel degil bir MULKIYET KANITIDIR.
 Y11 LFA DONUK          `lfa_etkisi` alti alan "yok" + tap_zone "sifir temas".
 Y12 HAREKET KUNYESI    her hareket: durum + reduceMotion + yasamDongusu.
                        URETILDI ⇒ kare butcesi YAZILI. PARK ⇒ park sebebi
                        YAZILI ve butce null. `repeatForever` yok. Ham
                        `withAnimation(` hicbir yerde yok (Reduce Motion
                        kapisi atlanamaz).
 Y13 DIL PARITESI + [K] EN/TR anahtar kumeleri BIREBIR; JSON'un bildirdigi her
                        anahtar iki dosyada da VAR; iki dosyada JSON'un
                        bilmedigi anahtar YOK (oksuz dize); [K] satirlari iki
                        dosyada AYNI; tekrar eden anahtar yok.
 Y14 KOMSU CAKISMASI    komsu FIRST MARKS merdiveni (RecordsLedger `plays`,
                        AYNI `totalExecutions` alani) CANLI dosyadan okunur:
                        beyan edilen komsu esikleri gercekle birebir, ve iki
                        merdivenin ORTAK esikleri JSON'da BEYAN EDILMIS olmak
                        zorunda. Beyansiz cakisma = KIRMIZI. Ayrica kutlama
                        tetigi TOPLAMA'dir: varis kutlamaz ⇒ ayni karede iki
                        seremoni YAPISAL olarak imkansiz.
 Y15 UX                 hedef alani >=44pt; ana yol <=2 dokunus; salt-okunur
                        satir dugme TAKLIDI yapmaz; bos durum satin almaya
                        GOTURMEZ ve rakam degil ZeroLaw KELIMESI basar;
                        toplama dugmesi VoiceOver'a DUGME der.

VAKUM KAPISI
============
Aracin BASARISIZLIGI basarisiyla ayni sekle sahip olamaz. Capa dosyasi
kaybolursa, sunucu katalogu bulunamazsa, komsu merdiven ayristirilamazsa ya
da bir sayim 0 cikarsa bu nobet "ihlal yok" demez — KIRILIR.

MUTASYON KANITI
===============
  tools/numbers/sifirlanmayan_defter_mutasyon.py — her mutasyon KENDI yasasini
  kirar, KONTROL ornekleri yesil kalir; yedek DISKE mutasyondan ONCE yazilir.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(__file__).resolve().parents[2]

PAKET = KOK / "ContentPacks" / "sifirlanmayan-defter"
JSON_YOLU = PAKET / "sifirlanmayan-defter-icerik.json"
EN_YOLU = PAKET / "WhatRemains.en.strings.pending"
TR_YOLU = PAKET / "WhatRemains.tr.strings.pending"

KOMSU_YOLU = KOK / "CryptoHighway" / "Model" / "RecordsLedger.swift"
RENK_YOLU = KOK / "CryptoHighway" / "Extensions&Enums" / "Color.swift"

SUNUCU_ADAYLARI = ortak_adaylar("ev")
KATALOG_YOLU = "src/features/defter/defter.katalogu.ts"

# Olculen gunluk tavan: daily-challenge hedefi 50-100 zincir/gun.
# Ilk basamak bunun ALTINDA olmak zorunda ⇒ 1. GUNDE acilir.
GUNLUK_TAVAN = 100

ihlaller: list[tuple[str, str]] = []


def kir(yasa: str, mesaj: str) -> None:
    ihlaller.append((yasa, mesaj))


class CapaYok(Exception):
    """Bir capa dosyasi ya da icindeki bir capa bulunamadi — vakum."""


# ═══════════════════════════════════════════════════════════════════════════
# Okuyucular
# ═══════════════════════════════════════════════════════════════════════════
def dosya_oku(yol: Path, en_az: int) -> str:
    if not yol.is_file():
        raise CapaYok(f"CAPA DOSYASI YOK: {yol}")
    ham = yol.read_text(encoding="utf-8")
    if len(ham) < en_az:
        raise CapaYok(f"CAPA DOSYASI SUPHELI KISA ({len(ham)} < {en_az}): {yol}")
    return ham


def sunucu_koku() -> Path:
    for aday in SUNUCU_ADAYLARI:
        if (aday / KATALOG_YOLU).is_file():
            return aday
    raise CapaYok("sunucu katalogu bulunamadi: " + " · ".join(str(a / KATALOG_YOLU) for a in SUNUCU_ADAYLARI))


def yorumlari_sok(kaynak: str) -> str:
    """Dize ICINDEKI `//` bir yorum degildir — karakter karakter yurunur."""
    cikti: list[str] = []
    i, n = 0, len(kaynak)
    while i < n:
        c = kaynak[i]
        if c in ("'", '"', "`"):
            tirnak = c
            cikti.append(c)
            i += 1
            while i < n:
                if kaynak[i] == "\\":
                    cikti.append(kaynak[i : i + 2])
                    i += 2
                    continue
                cikti.append(kaynak[i])
                if kaynak[i] == tirnak:
                    i += 1
                    break
                i += 1
            continue
        if c == "/" and i + 1 < n and kaynak[i + 1] == "/":
            while i < n and kaynak[i] != "\n":
                i += 1
            continue
        if c == "/" and i + 1 < n and kaynak[i + 1] == "*":
            i += 2
            while i + 1 < n and not (kaynak[i] == "*" and kaynak[i + 1] == "/"):
                i += 1
            i += 2
            continue
        cikti.append(c)
        i += 1
    return "".join(cikti)


def dizi_blogu(kaynak: str, ad: str) -> str:
    """`export const <ad> ... = [ ... ];` govdesini parantez sayarak cikarir."""
    m = re.search(r"export\s+const\s+" + re.escape(ad) + r"\b[^=]*=\s*\[", kaynak)
    if not m:
        raise CapaYok(f"sunucu katalogunda export bulunamadi: {ad}")
    i = m.end() - 1
    derinlik = 0
    for j in range(i, len(kaynak)):
        if kaynak[j] == "[":
            derinlik += 1
        elif kaynak[j] == "]":
            derinlik -= 1
            if derinlik == 0:
                return kaynak[i + 1 : j]
    raise CapaYok(f"sunucu katalogunda dizi kapanmadi: {ad}")


def nesneler(blok: str) -> list[str]:
    """Derinlik 1'deki `{...}` nesnelerini dondurur."""
    cikti: list[str] = []
    derinlik = 0
    bas = -1
    for i, c in enumerate(blok):
        if c == "{":
            if derinlik == 0:
                bas = i
            derinlik += 1
        elif c == "}":
            derinlik -= 1
            if derinlik == 0 and bas >= 0:
                cikti.append(blok[bas + 1 : i])
                bas = -1
    return cikti


def alan_dize(nesne: str, ad: str) -> str | None:
    m = re.search(re.escape(ad) + r"\s*:\s*(['\"])((?:[^\\]|\\.)*?)\1", nesne, re.DOTALL)
    if not m:
        return None
    return m.group(2).replace("\\'", "'").replace('\\"', '"')


def alan_sayi(nesne: str, ad: str) -> int | None:
    m = re.search(re.escape(ad) + r"\s*:\s*(-?\d+)", nesne)
    return int(m.group(1)) if m else None


def alan_bool(nesne: str, ad: str) -> bool | None:
    m = re.search(re.escape(ad) + r"\s*:\s*(true|false)", nesne)
    return (m.group(1) == "true") if m else None


def sabit_dize(kaynak: str, ad: str) -> str:
    m = re.search(r"export\s+const\s+" + re.escape(ad) + r"\s*=\s*(['\"])(.*?)\1", kaynak, re.DOTALL)
    if not m:
        raise CapaYok(f"sunucu katalogunda sabit bulunamadi: {ad}")
    return m.group(2)


# ═══════════════════════════════════════════════════════════════════════════
# .strings ayristirici — /* [K] */ isareti KORUNUR, yorum bloklari atilir
# ═══════════════════════════════════════════════════════════════════════════
# ÇIPALI: satır başı (yalnız boşluk/tab önde). `// "olu" = "x";` bir
# YORUMDUR ve çıpasız hâli onu canlı sayıyordu — bu depoda EN 8 · TR 8 ölü
# kayıt var. `[K]` mantığı bozulmaz: blok sökücüsü `/* [K] */` yerine boşluk
# bıraktığı için kayıt yine satır başında kalır.
ANAHTAR_KALIBI = re.compile(
    r'^[ \t]*"((?:[^"\\]|\\.)*)"[ \t]*=[ \t]*"((?:[^"\\]|\\.)*)"[ \t]*;',
    re.M)


def dizeleri_oku(yol: Path) -> tuple[dict[str, str], set[str], list[str]]:
    """→ (anahtar→deger, [K] anahtarlari, tekrar eden anahtarlar)"""
    ham = dosya_oku(yol, 500)
    degerler: dict[str, str] = {}
    k_kumesi: set[str] = set()
    tekrarlar: list[str] = []
    blok_icinde = False

    for satir in ham.splitlines():
        kalan = satir
        temiz_parcalar: list[str] = []
        k_isareti = False
        while kalan:
            if blok_icinde:
                kapanis = kalan.find("*/")
                if kapanis == -1:
                    kalan = ""
                    break
                govde = kalan[:kapanis]
                if govde.strip() == "[K]":
                    k_isareti = True
                kalan = kalan[kapanis + 2 :]
                blok_icinde = False
                continue
            acilis = kalan.find("/*")
            if acilis == -1:
                temiz_parcalar.append(kalan)
                break
            temiz_parcalar.append(kalan[:acilis])
            kalan = kalan[acilis + 2 :]
            blok_icinde = True
        temiz = "".join(temiz_parcalar)
        for m in ANAHTAR_KALIBI.finditer(temiz):
            anahtar, deger = m.group(1), m.group(2)
            if anahtar in degerler:
                tekrarlar.append(anahtar)
            degerler[anahtar] = deger
            if k_isareti:
                k_kumesi.add(anahtar)
    return degerler, k_kumesi, tekrarlar


# ═══════════════════════════════════════════════════════════════════════════
# JSON gezgini — anahtar ADLARINI toplar (yapisal satis denetimi icin)
# ═══════════════════════════════════════════════════════════════════════════
def tum_anahtar_adlari(dugum, toplam: set[str]) -> None:
    if isinstance(dugum, dict):
        for k, v in dugum.items():
            toplam.add(k)
            tum_anahtar_adlari(v, toplam)
    elif isinstance(dugum, list):
        for v in dugum:
            tum_anahtar_adlari(v, toplam)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--strict", action="store_true", help="komsu/sunucu capalari zorunlu (varsayilan: zaten zorunlu)")
    ap.parse_args()

    try:
        veri = json.loads(dosya_oku(JSON_YOLU, 3000))
    except CapaYok as e:
        print(f"🔴 VAKUM — {e}")
        return 1
    except json.JSONDecodeError as e:
        print(f"🔴 VAKUM — JSON ayristirilamadi: {e}")
        return 1

    sayaclar = veri.get("sayaclar") or []
    basamaklar = veri.get("basamaklar") or []
    hareketler = veri.get("hareket") or []
    ux = veri.get("ux") or {}
    komsular = veri.get("komsu_siniri") or []
    metinler = veri.get("metinler") or {}
    yasaklar = veri.get("yasak_sozlukler") or {}

    # ── Y0 VAKUM ───────────────────────────────────────────────────────────
    if len(sayaclar) < 4:
        kir("Y0 VAKUM", f"sayac sayisi {len(sayaclar)} < 4")
    if len(basamaklar) < 5:
        kir("Y0 VAKUM", f"basamak sayisi {len(basamaklar)} < 5")
    if len(hareketler) < 2:
        kir("Y0 VAKUM", f"hareket sayisi {len(hareketler)} < 2")
    if len(komsular) < 1:
        kir("Y0 VAKUM", "komsu siniri BEYAN EDILMEMIS — bakilmayan yer yesil sayilmaz")
    if not veri.get("almadigimiz"):
        kir("Y0 VAKUM", "KOPYALANMAYACAKLAR gerekcesi yok")

    try:
        en_degerler, en_k, en_tekrar = dizeleri_oku(EN_YOLU)
        tr_degerler, tr_k, tr_tekrar = dizeleri_oku(TR_YOLU)
    except CapaYok as e:
        print(f"🔴 VAKUM — {e}")
        return 1

    if len(en_degerler) < 20 or len(tr_degerler) < 20:
        kir("Y0 VAKUM", f"dize sayimi supheli dusuk (EN {len(en_degerler)} · TR {len(tr_degerler)})")

    # ── Y1 KANALSIZ ICERIK YOK ─────────────────────────────────────────────
    try:
        skok = sunucu_koku()
        sunucu_ham = (skok / KATALOG_YOLU).read_text(encoding="utf-8")
        sunucu = yorumlari_sok(sunucu_ham)
    except (CapaYok, OSError) as e:
        print(f"🔴 VAKUM — {e}")
        return 1

    for s in sayaclar:
        if not (s.get("kanal") or "").strip():
            kir("Y1 KANALSIZ ICERIK", f"{s.get('kod')}: kanal adi YOK")
        kdosya = s.get("kaynakDosyasi") or ""
        ksembol = s.get("kaynakSembolu") or ""
        if not kdosya.startswith("src/"):
            kir("Y1 KANALSIZ ICERIK", f"{s.get('kod')}: kaynak sunucu degil ({kdosya})")
            continue
        tam = skok / kdosya
        if not tam.is_file():
            kir("Y1 KANALSIZ ICERIK", f"{s.get('kod')}: kaynak dosyasi sunucuda YOK ({kdosya})")
            continue
        govde = tam.read_text(encoding="utf-8")
        if ksembol and ksembol not in govde:
            kir("Y1 KANALSIZ ICERIK", f"{s.get('kod')}: kaynak sembolu o dosyada gecmiyor ({ksembol})")
    for b in basamaklar:
        if not (b.get("kanal") or "").strip():
            kir("Y1 KANALSIZ ICERIK", f"{b.get('kod')}: kanal adi YOK")

    # ── Y2 AYNA ────────────────────────────────────────────────────────────
    try:
        s_ad = sabit_dize(sunucu, "DEFTER_ADI")
        s_mantra = sabit_dize(sunucu, "DEFTER_MANTRA")
        s_sayac_blok = dizi_blogu(sunucu, "DEFTER_SAYACLARI")
        s_basamak_blok = dizi_blogu(sunucu, "DEFTER_BASAMAKLARI")
    except CapaYok as e:
        print(f"🔴 VAKUM — AYNA capasi yok: {e}")
        return 1

    if veri.get("ad_EN") != s_ad:
        kir("Y2 AYNA", f"ad ayristi: iOS '{veri.get('ad_EN')}' ≠ sunucu '{s_ad}'")
    if (metinler.get("mantra") or {}).get("en") != s_mantra:
        kir("Y2 AYNA", "mantra ayristi (iOS ≠ sunucu)")

    s_sayaclar = {}
    for n in nesneler(s_sayac_blok):
        kod = alan_dize(n, "kod")
        if kod:
            s_sayaclar[kod] = n
    if len(s_sayaclar) < 4:
        print(f"🔴 VAKUM — sunucu sayaclari ayristirilamadi ({len(s_sayaclar)})")
        return 1

    if set(s_sayaclar) != {s.get("kod") for s in sayaclar}:
        kir("Y2 AYNA", f"sayac kimlik kumesi ayristi: sunucu {sorted(s_sayaclar)} ≠ iOS {sorted(s.get('kod') for s in sayaclar)}")
    for s in sayaclar:
        n = s_sayaclar.get(s.get("kod"))
        if n is None:
            continue
        for alan in ("adEn", "adTr", "tur", "kaynakAlani"):
            if alan_dize(n, alan) != s.get(alan):
                kir("Y2 AYNA", f"{s.get('kod')}.{alan} ayristi: sunucu '{alan_dize(n, alan)}' ≠ iOS '{s.get(alan)}'")
        if alan_bool(n, "merdiveniVar") != s.get("merdiveniVar"):
            kir("Y2 AYNA", f"{s.get('kod')}.merdiveniVar ayristi")
        if alan_bool(n, "sifirlanir") is not False:
            kir("Y2 AYNA", f"{s.get('kod')}: sunucuda sifirlanir != false")

    s_basamaklar = {}
    for n in nesneler(s_basamak_blok):
        kod = alan_dize(n, "kod")
        if kod:
            s_basamaklar[kod] = n
    if len(s_basamaklar) < 5:
        print(f"🔴 VAKUM — sunucu basamaklari ayristirilamadi ({len(s_basamaklar)})")
        return 1

    if set(s_basamaklar) != {b.get("kod") for b in basamaklar}:
        kir("Y2 AYNA", "basamak kimlik kumesi ayristi (sunucu ≠ iOS)")
    for b in basamaklar:
        n = s_basamaklar.get(b.get("kod"))
        if n is None:
            continue
        if alan_sayi(n, "esik") != b.get("esik"):
            kir("Y2 AYNA", f"{b.get('kod')}.esik ayristi: sunucu {alan_sayi(n, 'esik')} ≠ iOS {b.get('esik')}")
        if alan_sayi(n, "odulGold") != b.get("odulGold"):
            kir("Y2 AYNA", f"{b.get('kod')}.odulGold ayristi: sunucu {alan_sayi(n, 'odulGold')} ≠ iOS {b.get('odulGold')}")
        for alan in ("adEn", "satirEn", "satirTr", "rozetTokeni"):
            if alan_dize(n, alan) != b.get(alan):
                kir("Y2 AYNA", f"{b.get('kod')}.{alan} ayristi")

    # ── Y3 KAZANILAN != SATIN ALINAN ───────────────────────────────────────
    try:
        renk_ham = dosya_oku(RENK_YOLU, 1000)
    except CapaYok as e:
        print(f"🔴 VAKUM — {e}")
        return 1
    for b in basamaklar:
        if b.get("gorselDil") != "KAZANIM":
            kir("Y3 KAZANILAN!=SATIN", f"{b.get('kod')}: gorselDil KAZANIM degil")
        if b.get("rozetTokeni") != "brandGold":
            kir("Y3 KAZANILAN!=SATIN", f"{b.get('kod')}: rozet brandGold degil ({b.get('rozetTokeni')})")
    for tok in veri.get("kazanim_tokenlari") or []:
        if not re.search(r"static\s+let\s+" + re.escape(tok) + r"\b", renk_ham):
            kir("Y3 KAZANILAN!=SATIN", f"kazanim tokeni Color.swift'te TANIMLI DEGIL: {tok}")
    if ux.get("satinAlinabilirOgeSayisi") != 0:
        kir("Y3 KAZANILAN!=SATIN", "bu yuzeyde satin alinabilir oge sayisi 0 olmali")
    if veri.get("satin_alim_tokenlari"):
        kir("Y3 KAZANILAN!=SATIN", "satin alim tokeni beyan edilmis — bu yuzeyde satilabilir uc YOK")

    # ── Y4 SATILMAZ (yapisal) ──────────────────────────────────────────────
    if (veri.get("satis") or {}).get("satilir") is not False:
        kir("Y4 SATILMAZ", "satis.satilir false degil")
    if (veri.get("satis") or {}).get("fiyatAlaniVar") is not False:
        kir("Y4 SATILMAZ", "satis.fiyatAlaniVar false degil")
    anahtar_adlari: set[str] = set()
    tum_anahtar_adlari(veri, anahtar_adlari)
    for yasak in yasaklar.get("satis_yapisal") or []:
        for ad in anahtar_adlari:
            if ad.lower() == yasak.lower():
                kir("Y4 SATILMAZ", f"JSON'da satis ANAHTARI dogmus: '{ad}' — olmayan alan doldurulamaz")

    # ── Y5 P1X ASLA ────────────────────────────────────────────────────────
    for b in basamaklar:
        if b.get("odulP1x") != 0:
            kir("Y5 P1X ASLA", f"{b.get('kod')}: odulP1x != 0")
        if b.get("odulItemKodlari"):
            kir("Y5 P1X ASLA", f"{b.get('kod')}: item odulu var — scroll ekonomisi ayri bir hattin altinda")

    # ── Y6 BIRIM ODUL DUSER ────────────────────────────────────────────────
    onceki = None
    for b in basamaklar:
        esik, gold = b.get("esik") or 0, b.get("odulGold") or 0
        if esik <= 0:
            kir("Y6 BIRIM ODUL DUSER", f"{b.get('kod')}: esik pozitif degil")
            continue
        if gold <= 0:
            kir("Y6 BIRIM ODUL DUSER", f"{b.get('kod')}: odul 0 — odemeyen basamak bir vaat degildir")
        birim = gold / esik
        beyan = b.get("birimBasinaOdul")
        if beyan is None or abs(float(beyan) - birim) > 1e-9:
            kir("Y6 BIRIM ODUL DUSER", f"{b.get('kod')}: beyan edilen birim odul ({beyan}) hesapla tutmuyor ({birim})")
        if onceki is not None and birim >= onceki:
            kir("Y6 BIRIM ODUL DUSER", f"{b.get('kod')}: birim odul dusmuyor ({onceki} → {birim})")
        onceki = birim

    # ── Y7 MERDIVEN + ULASIM ───────────────────────────────────────────────
    esikler = [b.get("esik") or 0 for b in basamaklar]
    for a, b_ in zip(esikler, esikler[1:]):
        if b_ <= a:
            kir("Y7 MERDIVEN", f"esikler kesin artmiyor: {a} → {b_}")
    if esikler and esikler[0] > GUNLUK_TAVAN:
        kir("Y7 MERDIVEN", f"ilk basamak {esikler[0]} > gunluk tavan {GUNLUK_TAVAN} — 1. gunde acilmiyor, olu vaat")
    for b in basamaklar:
        beklenen = f"CHAINS_{b.get('esik')}"
        if b.get("kod") != beklenen:
            kir("Y7 MERDIVEN", f"kod esikten turemiyor: {b.get('kod')} ≠ {beklenen} — odenmis basamak anlam degistirebilir")

    # ── Y8/Y9/Y10 YASAK SOZLUKLER (yalniz GORUNEN metin) ───────────────────
    gorunen: list[tuple[str, str]] = []
    for anahtar, deger in list(en_degerler.items()) + list(tr_degerler.items()):
        gorunen.append((anahtar, deger))
    for s in sayaclar:
        gorunen.append((s.get("kod", "?"), f"{s.get('adEn')} {s.get('adTr')}"))
    for b in basamaklar:
        gorunen.append((b.get("kod", "?"), f"{b.get('adEn')} {b.get('satirEn')} {b.get('satirTr')}"))
    bos = metinler.get("bosDurum") or {}
    gorunen.append(("bosDurum", f"{bos.get('en', '')} {bos.get('tr', '')}"))
    for i, satir in enumerate(((metinler.get("lore") or {}).get("satirlar") or [])):
        gorunen.append((f"lore.{i + 1}", satir))

    # 🔴 SOZLUK AYNASI — bos sozluk kadar tehlikeli olan SESSIZCE BUDANMIS
    #    sozluktur. Mutasyon sinavi bunu yakaladi: bir yasak sozcugu cop bir
    #    sozcukle degistirmek listeyi "dolu" birakir ve nobet YESIL kalir.
    #    Bu yuzden iki sozluk sunucu nobetinin kanonuna CIVILENIR: iki kapi
    #    ayni sozlugu tasimazsa biri yesil oteki kirmizi olur.
    sunucu_nobeti = skok / "tests/defter/sifirlanmayan-defter.test.ts"
    if not sunucu_nobeti.is_file():
        print(f"🔴 VAKUM — sunucu nobeti (sozluk kanonu) bulunamadi: {sunucu_nobeti}")
        return 1
    nobet_ham = sunucu_nobeti.read_text(encoding="utf-8")
    for alan, sabit_ad in (("sahte_aciliyet", "ACELE_SOZLUGU"), ("erteleme_kolayligi", "ERTELEME_SOZLUGU")):
        m_s = re.search(r"const\s+" + sabit_ad + r"\s*=\s*\[(.*?)\]", nobet_ham, re.DOTALL)
        if not m_s:
            print(f"🔴 VAKUM — sunucu sozluk kanonu ayristirilamadi: {sabit_ad}")
            return 1
        kanon = re.findall(r"(['\"])((?:[^\\]|\\.)*?)\1", m_s.group(1))
        kanon_kumesi = {k[1] for k in kanon}
        if not kanon_kumesi:
            print(f"🔴 VAKUM — sunucu sozlugu BOS okundu: {sabit_ad}")
            return 1
        ios_kumesi = set(yasaklar.get(alan) or [])
        if ios_kumesi != kanon_kumesi:
            kir("Y8/Y9 SOZLUK AYNASI",
                f"{alan} sunucu kanonundan ({sabit_ad}) ayristi: "
                f"fazla {sorted(ios_kumesi - kanon_kumesi)} · eksik {sorted(kanon_kumesi - ios_kumesi)}")

    for yasa, alan in (("Y8 SAHTE ACILIYET", "sahte_aciliyet"),
                       ("Y9 ERTELEME YOK", "erteleme_kolayligi"),
                       ("Y10 SAKINLESTIRME YOK", "sakinlestirme")):
        sozluk = yasaklar.get(alan) or []
        if not sozluk:
            kir("Y0 VAKUM", f"{alan} sozlugu BOS — bos sozluk her metni yesil gosterir")
        for anahtar, deger in gorunen:
            dusuk = deger.lower()
            for kelime in sozluk:
                if kelime.lower() in dusuk:
                    kir(yasa, f"{anahtar}: yasak sozcuk '{kelime}'")
    if ux.get("gerisayimVar") is not False:
        kir("Y8 SAHTE ACILIYET", "ux.gerisayimVar false degil")

    # ── Y11 LFA DONUK ──────────────────────────────────────────────────────
    lfa = veri.get("lfa_etkisi") or {}
    for alan in ("combo", "drop", "tier", "siralama", "quantum", "pasif"):
        if lfa.get(alan) != "yok":
            kir("Y11 LFA DONUK", f"lfa_etkisi.{alan} != 'yok' ({lfa.get(alan)})")
    if lfa.get("tap_zone") != "sıfır temas":
        kir("Y11 LFA DONUK", f"tap_zone 'sıfır temas' degil ({lfa.get('tap_zone')})")

    # ── Y12 HAREKET KUNYESI ────────────────────────────────────────────────
    for h in hareketler:
        kimlik = h.get("kimlik", "?")
        if not (h.get("reduceMotion") or "").strip():
            kir("Y12 HAREKET KUNYESI", f"{kimlik}: Reduce Motion hali YAZILI DEGIL")
        if not (h.get("yasamDongusu") or "").strip():
            kir("Y12 HAREKET KUNYESI", f"{kimlik}: yasam dongusu YAZILI DEGIL")
        durum = h.get("durum")
        if durum == "URETILDI":
            if not (h.get("kareButcesi") or "").strip():
                kir("Y12 HAREKET KUNYESI", f"{kimlik}: URETILDI ama kare butcesi YOK — olculmemis maliyet eklenmez")
        elif durum == "PARK-OLCUM":
            if not (h.get("parkSebebi") or "").strip():
                kir("Y12 HAREKET KUNYESI", f"{kimlik}: PARK ama sebep YAZILI DEGIL")
            if h.get("kareButcesi") is not None:
                kir("Y12 HAREKET KUNYESI", f"{kimlik}: PARK ama kare butcesi dolu — park edilen sey olculmus gorunuyor")
        else:
            kir("Y12 HAREKET KUNYESI", f"{kimlik}: bilinmeyen durum '{durum}'")
        if h.get("repeatForever") is not False:
            kir("Y12 HAREKET KUNYESI", f"{kimlik}: repeatForever true — bu yuzeyde surekli surucu YOK")
        if h.get("disablesAnimations") is not True:
            kir("Y12 HAREKET KUNYESI", f"{kimlik}: disablesAnimations true degil — snap garantisi yok")
    ham_json = JSON_YOLU.read_text(encoding="utf-8")
    if re.search(r"withAnimation\s*\(", ham_json):
        kir("Y12 HAREKET KUNYESI", "ham withAnimation( kacagi — Reduce Motion kapisi atlanir")

    # ── Y13 DIL PARITESI + [K] ─────────────────────────────────────────────
    beklenen: set[str] = set()
    for s in sayaclar:
        beklenen.add(s.get("anahtar"))
        beklenen.add(s.get("a11yAnahtar"))
    for b in basamaklar:
        beklenen.add(b.get("anahtarAd"))
        beklenen.add(b.get("anahtarSatir"))
    beklenen.add((ux.get("bosDurum") or {}).get("anahtar"))
    for v in ux.get("voiceOver") or []:
        beklenen.add(v.get("anahtar"))
    for d in ux.get("durumlar") or []:
        beklenen.add(d.get("anahtar"))
    beklenen.add((metinler.get("mantra") or {}).get("anahtar"))
    lore = metinler.get("lore") or {}
    for i in range(1, int(lore.get("satirSayisi") or 0) + 1):
        beklenen.add(f"{lore.get('anahtarOneki')}{i}")
    dizeler_meta = veri.get("ios_dizeler") or {}
    for ek in dizeler_meta.get("ek_anahtarlar") or []:
        beklenen.add(ek)
    beklenen.discard(None)

    if not beklenen:
        kir("Y0 VAKUM", "beklenen anahtar kumesi BOS — bos kume her dizeyi yesil gosterir")

    for anahtar in sorted(beklenen):
        if anahtar not in en_degerler:
            kir("Y13 DIL PARITESI", f"EN dizede YOK: {anahtar}")
        if anahtar not in tr_degerler:
            kir("Y13 DIL PARITESI", f"TR dizede YOK: {anahtar}")
    for anahtar in sorted(set(en_degerler) | set(tr_degerler)):
        if anahtar not in beklenen:
            kir("Y13 DIL PARITESI", f"OKSUZ dize (JSON bilmiyor): {anahtar}")
    if set(en_degerler) != set(tr_degerler):
        kir("Y13 DIL PARITESI", "EN/TR anahtar kumeleri birebir degil")
    for t in set(en_tekrar) | set(tr_tekrar):
        kir("Y13 DIL PARITESI", f"tekrar eden anahtar: {t}")

    k_beyan = set(dizeler_meta.get("K_anahtarlari") or [])
    if not k_beyan:
        kir("Y0 VAKUM", "[K] anahtar beyani BOS")
    if en_k != k_beyan:
        kir("Y13 DIL PARITESI", f"EN [K] isaretleri beyanla tutmuyor: fazla {sorted(en_k - k_beyan)} · eksik {sorted(k_beyan - en_k)}")
    if tr_k != k_beyan:
        kir("Y13 DIL PARITESI", f"TR [K] isaretleri beyanla tutmuyor: fazla {sorted(tr_k - k_beyan)} · eksik {sorted(k_beyan - tr_k)}")
    for anahtar in sorted(k_beyan):
        if en_degerler.get(anahtar) != tr_degerler.get(anahtar):
            kir("Y13 DIL PARITESI", f"[K] satiri cevrilmis: {anahtar}")
    # 🔴 BASAMAK CUMLESI ARTIK SUNUCUNUN (2026-09-11). iOS tablosunda ikinci
    #    bir kopyasi vardi; `kirilma_karti_guard` onu yakaladi ve kopya
    #    soküldü. Parite bu yuzden KANONUN KENDI alanlarinda olculur
    #    (`satirEn` / `satirTr`) — o alanlar sunucu katalogunun aynasidir.
    #
    # ⚠ ESKI HALI VAKUMDU: `anahtarSatir` yoksa karsilastirma
    #   `None == None` olur ve HER basamak icin kirmizi yanardi. Olmayan bir
    #   anahtarin iki dilde de olmamasi bir parite ihlali DEGILDIR.
    for b in basamaklar:
        anahtar = b.get("anahtarSatir")
        if anahtar:
            if en_degerler.get(anahtar) == tr_degerler.get(anahtar):
                kir("Y13 DIL PARITESI", f"{b.get('kod')}: TR satiri EN ile AYNI — parite yok")
        elif b.get("satirEn") == b.get("satirTr"):
            kir("Y13 DIL PARITESI",
                f"{b.get('kod')}: kanonda satirTr == satirEn — sunucu aynasi bayat ya da ceviri yok")

    # ── Y14 KOMSU CAKISMASI ────────────────────────────────────────────────
    try:
        komsu_ham = dosya_oku(KOMSU_YOLU, 1000)
    except CapaYok as e:
        print(f"🔴 VAKUM — {e}")
        return 1
    m = re.search(r'Metric\(\s*key:\s*"plays".*?rungs:\s*\[([^\]]+)\]', komsu_ham, re.DOTALL)
    if not m:
        print("🔴 VAKUM — komsu merdiven (RecordsLedger `plays` rungs) AYRISTIRILAMADI; cakisma olculemez")
        return 1
    komsu_esikleri = [int(x.strip()) for x in m.group(1).split(",") if x.strip()]
    if not komsu_esikleri:
        print("🔴 VAKUM — komsu merdiven bos okundu")
        return 1

    first_marks = next((k for k in komsular if "RecordsLedger" in (k.get("dosya") or "")), None)
    if first_marks is None:
        kir("Y14 KOMSU CAKISMASI", "FIRST MARKS (RecordsLedger) komsusu BEYAN EDILMEMIS")
    else:
        if first_marks.get("komsuEsikleri") != komsu_esikleri:
            kir("Y14 KOMSU CAKISMASI",
                f"beyan edilen komsu esikleri gercekle tutmuyor: beyan {first_marks.get('komsuEsikleri')} ≠ canli {komsu_esikleri}")
        gercek_ortak = sorted(set(esikler) & set(komsu_esikleri))
        beyan_ortak = sorted(first_marks.get("ortakEsikler") or [])
        if gercek_ortak != beyan_ortak:
            kir("Y14 KOMSU CAKISMASI",
                f"BEYANSIZ CAKISMA: gercek ortak esikler {gercek_ortak} ≠ beyan {beyan_ortak}")
    if veri.get("kutlama_tetigi") != "TOPLAMA":
        kir("Y14 KOMSU CAKISMASI",
            f"kutlama tetigi TOPLAMA degil ({veri.get('kutlama_tetigi')}) — varis kutlarsa komsuyla ayni karede iki seremoni olur")
    if not (veri.get("kutlama_tetigi_yasasi") or "").strip():
        kir("Y14 KOMSU CAKISMASI", "tetik yasasi YAZILI DEGIL")
    for k in komsular:
        if k.get("yeniEkranMi") is not False:
            kir("Y14 KOMSU CAKISMASI", f"{k.get('komsu')}: yeni ekran aciliyor — ayni gercek iki yerde anlatilir")

    # ── Y15 UX ─────────────────────────────────────────────────────────────
    if (ux.get("minHedefPt") or 0) < 44:
        kir("Y15 UX", f"hedef alani {ux.get('minHedefPt')}pt < 44pt")
    if (ux.get("dokunusSayisi") or 99) > 2:
        kir("Y15 UX", f"ana yol {ux.get('dokunusSayisi')} dokunus > 2")
    if ux.get("saltOkunurDugmeTaklidiYapar") is not False:
        kir("Y15 UX", "salt-okunur satir dugme TAKLIDI yapiyor")
    if ux.get("yeniEkranAcilirMi") is not False:
        kir("Y15 UX", "yeni ekran aciliyor — komsu Day Ledger yuzeyinin ikizi dogar")
    if bos_d := (ux.get("bosDurum") or {}):
        if bos_d.get("zeroLawKelimesi") != "NOT YET":
            kir("Y15 UX", "bos durum ZeroLaw kelimesi 'NOT YET' degil")
        if bos_d.get("satinAlmayaGoturur") is not False:
            kir("Y15 UX", "bos durum satin almaya GOTURUYOR")
        deger = en_degerler.get(bos_d.get("anahtar"), "")
        if not deger.startswith("NOT YET"):
            kir("Y15 UX", "bos durum dizesi ZeroLaw KELIMESIYLE baslamiyor — rakamla duvar kurulmus olabilir")
    dugme_rolleri = {v.get("kimlik"): v.get("rol") for v in ux.get("voiceOver") or []}
    for d in ux.get("dugmeSayanlar") or []:
        if dugme_rolleri.get(d) != "DÜĞME":
            kir("Y15 UX", f"{d}: VoiceOver rolu DÜĞME degil ({dugme_rolleri.get(d)})")
    for v in ux.get("voiceOver") or []:
        if v.get("kimlik") not in (ux.get("dugmeSayanlar") or []) and v.get("rol") == "DÜĞME":
            kir("Y15 UX", f"{v.get('kimlik')}: salt-okunur oge DÜĞME rolu tasiyor")
    hazir = next((d for d in ux.get("durumlar") or [] if d.get("kimlik") == "ULASILDI"), None)
    if hazir is None or hazir.get("dugmeVar") is not True:
        kir("Y15 UX", "ULASILDI durumunda toplama dugmesi YOK — odeyen dugum vaat edilip verilmemis")
    for d in ux.get("durumlar") or []:
        if d.get("kimlik") != "ULASILDI" and d.get("dugmeVar") is True:
            kir("Y15 UX", f"{d.get('kimlik')}: ulasilmamis/alinmis basamakta dugme var")

    # ── KARNE ──────────────────────────────────────────────────────────────
    if ihlaller:
        print(f"🔴 SIFIRLANMAYAN DEFTER — {len(ihlaller)} ihlal")
        for yasa, mesaj in ihlaller:
            print(f"  ✕ {yasa}: {mesaj}")
        return 1

    print(
        f"✅ SIFIRLANMAYAN DEFTER — {len(sayaclar)} sayac · {len(basamaklar)} basamak · "
        f"{len(hareketler)} hareket · {len(en_degerler)} dize (EN=TR) · {len(k_beyan)} [K] · "
        f"komsu ortak esik {sorted(set(esikler) & set(komsu_esikleri))} BEYANLI · 16 yasa"
    )
    return 0


sys.exit(main())
