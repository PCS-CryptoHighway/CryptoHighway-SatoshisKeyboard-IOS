#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — HAREKET DİLİ (zamanın alfabesi + töreni + üç duyusu)

═══ NEDEN VAR ══════════════════════════════════════════════════════════════
Biçim alfabesi ölçülmüştü (yarıçap · punto · boşluk · harf aralığı ·
kalınlık). ZAMAN ölçülmemişti. 2026-09-14 ölçümü (indeks:21.195):

    135 kanonik RDLMotion çağrısı  ·  383 HAM withAnimation(.easeXxx)
    → hareketin %74'ü tek hareket sistemini ATLIYOR

    46 ayrı SÜRE · 69 ayrı GECİKME · 7 eğri · 16 yay yanıtı
    → LFAPlayView tek başına 14 süre + 4 eğri taşıyor

⚠ Oyuncu 0.25s ile 0.28s'yi TEK BAŞINA ayırt edemez. Ama AYNI EKRANDA
  yan yana duran iki şey farklı sürede varıyorsa, birlikte hareket
  etmemelerini HİSSEDER. Ölçü "oyunda kaç süre var" değil, "tek ekranda
  kaç tempo çarpışıyor"dur.

⚠ VE BU BİR SÜPÜRGE DEĞİL BİR MANDALDIR. 383 ham çağrının hepsi kusur
  değil; hangisinin hangi token'a gideceği GÖRSEL bir karardır. Mandal
  yalnız BÜYÜMEYİ engeller — küçülünce kendini kilitler.

═══ YASALAR ════════════════════════════════════════════════════════════════
  H1  HAM withAnimation ARTMAZ.          (mandal)
  H2  AYRI SÜRE SAYISI ARTMAZ.           (mandal)
  H3  ELLE KURULMUŞ İKİNCİ VURUŞ ARTMAZ. (mandal — asyncAfter→withAnimation)
  H4  BİR SÜRE TEK YAZIMLA YAŞAR.        (sıfır — 0.30 ve 0.3 aynı anda olamaz)
  H5  KUŞANMA/ÇIKARMA ÜÇ DUYULUDUR.      (sıfır — ses + titreşim + damga)
  H6  TÖREN KENDİ SAYISINI UYDURMAZ.     (sıfır — TorenVurusu RDLMotion okur)

═══ VAKUM ══════════════════════════════════════════════════════════════════
  V1  Taranan swift dosyası `DOSYA_TABANI`nın altına düşerse tarama
      DARALMIŞTIR — daraltılmış bir tarama TEMİZ bir taramaya benzer.
  V2  Kanonik RDLMotion çağrısı `KANON_TABANI`nın altına düşerse kanon
      sökülüyordur; mandalların düşmesi o zaman İYİ HABER DEĞİLDİR.
  V3  Ayrı süre sayısı `SURE_DIBI`nın altına düşerse desen artık
      eşleşmiyordur (araç kör kalmıştır), alfabe küçülmüş değildir.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
TABAN_DOSYA = Path(__file__).with_name("hareket_dili_taban.txt")

# ── MANDALLAR (2026-09-14 ölçümü) ────────────────────────────────────────
HAM_TABAN = 383
SURE_TABAN = 46
IKINCI_VURUS_TABAN = 48

# ── VAKUM ZEMİNLERİ — bir kapı SIFIR değil TABAN olmalıdır ───────────────
DOSYA_TABANI = 400
KANON_TABANI = 120
SURE_DIBI = 25

# RDLMotion kendi tanımıdır; kendi süresini sayarsak alfabe şişer.
MUAF = {"Extensions&Enums/RDLMotion.swift"}

HAM = re.compile(
    r"withAnimation\(\s*\.(?:easeIn|easeOut|easeInOut|linear|spring|bouncy|snappy|smooth)"
)
SURE = re.compile(r"duration:\s*([0-9]*\.?[0-9]+)")
KANON = re.compile(r"RDLMotion\.|\bhonest\(|\bakici\(")
IKINCI = re.compile(r"asyncAfter\([^\n]*\n[^}]{0,200}?withAnimation")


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
                a, b, c = s.split()
                return int(a), int(b), int(c)
            except ValueError:
                return None
    return None


def taban_yaz(ham, sure, ikinci, not_=""):
    TABAN_DOSYA.write_text(
        "# HAREKET DİLİ MANDALI — ham · ayrı süre · elle ikinci vuruş\n"
        f"# {not_}\n{ham} {sure} {ikinci}\n",
        encoding="utf-8",
    )


def olc():
    ham = 0
    kanon = 0
    ikinci = 0
    dosya = 0
    sureler = {}
    yazimlar = {}
    ham_yeri = {}
    for p in sorted(KAYNAK.rglob("*.swift")):
        try:
            ham_metin = p.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            continue
        dosya += 1
        ad = str(p.relative_to(KAYNAK))
        t = suz(ham_metin)
        kanon += len(KANON.findall(t))
        if ad in MUAF:
            continue
        n = len(HAM.findall(t))
        ham += n
        if n:
            ham_yeri[ad] = n
        ikinci += len(IKINCI.findall(t))
        for m in SURE.finditer(t):
            yazim = m.group(1)
            deger = float(yazim)
            sureler[deger] = sureler.get(deger, 0) + 1
            yazimlar.setdefault(deger, set()).add(yazim)
    return ham, kanon, ikinci, dosya, sureler, yazimlar, ham_yeri


def uc_duyu():
    """H5 — LFA kuşanma/çıkarma başarısında ses + titreşim + damga."""
    p = KAYNAK / "ViewModel/LFAViewModel.swift"
    t = suz(p.read_text(encoding="utf-8"))
    eksik = []
    # `equipItem` ve `unequipItem` gövdelerini paren/brace saymadan,
    # fonksiyon başlığından bir SONRAKİ `func`a kadar keserek al.
    for ad, sesler in (
        ("func equipItem(", (r"playEquip\(",)),
        ("func unequipItem(", (r"ActionSound\.unequip", r"SFX\.unequip")),
    ):
        i = t.find(ad)
        if i < 0:
            eksik.append(f"{ad} BULUNAMADI — nöbet kör")
            continue
        j = t.find("\n    func ", i + 1)
        govde = t[i : j if j > 0 else len(t)]
        if not any(re.search(s, govde) for s in sesler):
            eksik.append(f"{ad} → SES yok")
        if not re.search(r"HapticManager\.fire\(|SFXManager\.shared\.haptic\(", govde):
            eksik.append(f"{ad} → TİTREŞİM yok")
        if "kusanmaDamgala(" not in govde:
            eksik.append(f"{ad} → GÖRÜNTÜ damgası yok")
    return eksik


def toren_sayisi():
    """H6 — tören süreleri RDLMotion'dan gelir, elle yazılmaz."""
    p = KAYNAK / "Components/Common/TorenVurusu.swift"
    if not p.exists():
        return ["TorenVurusu.swift YOK — oyunun tek çok-vuruşlu töreni sökülmüş"]
    t = suz(p.read_text(encoding="utf-8"))
    kotu = re.findall(r"duration:\s*(?!RDLMotion\.)[0-9]", t)
    n = len(re.findall(r"RDLMotion\.vurus", t))
    hata = []
    if kotu:
        hata.append(f"{len(kotu)} tören süresi ELLE yazılmış (RDLMotion.vurus… olmalı)")
    if n < 6:
        hata.append(f"tören yalnız {n} yerde RDLMotion okuyor — üç vuruş × iki iz = 6")
    return hata


# Mandal/taban yazımı yalnız `--yaz` ile; `--ilk-olcum` yalnız olmayan tabanı kurar — süit salt-okur (tools/ortak/yazim_kapisi.py, 2026-11-01).
import os as _os, sys as _sys  # noqa: E401,E402
_sys.path.insert(0, _os.path.join(_os.path.dirname(_os.path.abspath(__file__)), "..", "ortak"))
import yazim_kapisi  # noqa: E402
yazim_kapisi.kur()


def main() -> int:
    ham, kanon, ikinci, dosya, sureler, yazimlar, ham_yeri = olc()
    ayri = len(sureler)
    print(f"ⓘ {dosya} swift · kanon {kanon} · ham {ham} · ayrı süre {ayri} · elle 2. vuruş {ikinci}")

    # ── VAKUM ────────────────────────────────────────────────────────────
    if dosya < DOSYA_TABANI:
        print(f"🔴 V1 TARAMA DARALDI: {dosya} dosya < {DOSYA_TABANI}")
        return 1
    if kanon < KANON_TABANI:
        print(f"🔴 V2 KANON SÖKÜLÜYOR: RDLMotion {kanon} < {KANON_TABANI}")
        print("   Mandalların düşmesi bu durumda iyi haber DEĞİLDİR.")
        return 1
    if ayri < SURE_DIBI:
        print(f"🔴 V3 DESEN KÖRLEŞTİ: ayrı süre {ayri} < {SURE_DIBI}")
        return 1

    hata = 0

    # ── H4 — bir süre tek yazımla yaşar ──────────────────────────────────
    cift = {d: sorted(y) for d, y in yazimlar.items() if len(y) > 1}
    if cift:
        print(f"🔴 H4 AYNI SÜRE İKİ YAZIMLA: {len(cift)}")
        for d, y in sorted(cift.items()):
            print(f"   {d:g} → {' ve '.join(y)}")
        print("   İki yazım, kimsenin SEÇMEDİĞİNİN kanıtıdır.")
        hata = 1

    # ── H5 — üç duyu ─────────────────────────────────────────────────────
    for e in uc_duyu():
        print(f"🔴 H5 ÜÇ DUYU EKSİK: {e}")
        hata = 1

    # ── H6 — tören kendi sayısını uydurmaz ───────────────────────────────
    for e in toren_sayisi():
        print(f"🔴 H6 TÖREN: {e}")
        hata = 1

    # ── H1/H2/H3 — mandallar ─────────────────────────────────────────────
    taban = taban_oku()
    if taban is None:
        # DENETIM-M1B #41 (M1-E · E-0): taban yoksa YEŞİL DÖNMEZ. Dosya kaybolursa
        # nöbet kendi tabanını yazıp "temiz" diyordu — ölçülemeyen şey geçmiş sayılmaz.
        # İlk ölçüm yalnız açık bayrakla yazılır.
        if "--ilk-olcum" not in sys.argv:
            print("🔴 VAKUM: taban dosyası yok — 'taban yok' yeşil sayılmaz. "
                  "İlk ölçüm yalnız açık bayrakla: python3 tools/numbers/hareket_dili_guard.py --ilk-olcum")
            return 1
        taban_yaz(ham, ayri, ikinci, "İlk ölçüm 2026-09-14.")
        print(f"ⓘ taban yazıldı: {ham} {ayri} {ikinci} (ilk ölçüm)")
        return hata
    t_ham, t_sure, t_ikinci = taban

    if ham > t_ham:
        print(f"🔴 H1 HAM HAREKET ARTTI: {ham} > taban {t_ham}")
        for ad, n in sorted(ham_yeri.items(), key=lambda kv: -kv[1])[:8]:
            print(f"   {n:3d}  {ad}")
        print("   Yeni hareket RDLMotion token'ıyla yazılır; ham süre bir")
        print("   tercih değil, dilin dışına çıkmaktır.")
        hata = 1
    if ayri > t_sure:
        print(f"🔴 H2 ZAMAN ALFABESİ BÜYÜDÜ: {ayri} ayrı süre > taban {t_sure}")
        hata = 1
    if ikinci > t_ikinci:
        print(f"🔴 H3 ELLE İKİNCİ VURUŞ ARTTI: {ikinci} > taban {t_ikinci}")
        print("   İkinci vuruş `asyncAfter` ile değil keyframe ile kurulur")
        print("   (bkz. Components/Common/TorenVurusu.swift) — zamanlayıcıyla")
        print("   kurulan ritmi Reduce Motion kapısı GÖRMEZ.")
        hata = 1

    if not hata and (ham < t_ham or ayri < t_sure or ikinci < t_ikinci):
        taban_yaz(ham, ayri, ikinci,
                  f"MANDAL: {t_ham}/{t_sure}/{t_ikinci} → {ham}/{ayri}/{ikinci}")
        print(f"🟢 MANDAL SIKILDI: {t_ham}/{t_sure}/{t_ikinci} → {ham}/{ayri}/{ikinci}")
    return hata


sys.exit(main())
