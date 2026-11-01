#!/usr/bin/env python3
"""
strings_doctor — CryptoHighway dil hattı denetçisi (plan Y-03).

Sıfır bağımlılık. Depo kökünden çalıştır:

    python3 tools/i18n/strings_doctor.py            # rapor
    python3 tools/i18n/strings_doctor.py --strict   # bloklayıcı sınıf varsa exit 1

NEDEN VAR
─────────
Dil hattının kırıkları GÖZLE bulunuyordu ve her tur yeniden bulunuyordu.
2026-08-12 SE karne turunda görülen kırık bunun canlı örneğiydi: anahtar iki
tabloda da vardı, Türkçesi doğruydu, ekranda İngilizce basılıyordu — çünkü
çağrı `NSLocalizedString` idi ve o CİHAZIN dilini okur, uygulamanınkini değil.
Böyle bir hatayı bir insanın her turda yeniden yakalaması beklenemez.

SINIFLAR
────────
  C1  MÜKERRER      bir tabloda aynı anahtar iki kez            [BLOKLAYICI]
  C2  ÇELİŞEN       aynı anahtar, aynı tabloda FARKLI değerle   [BLOKLAYICI]
  C3  ÖLÜ           tabloda var, kodda hiç çağrılmıyor (YALNIZ nokta-anahtar)
  C20 YETİM CÜMLE    C3'ün KÖR NOKTASI: cümle-anahtar tabloda var, Swift'te
                     hiç geçmiyor. C3 `DOT_KEY` eşleşmeyeni ATLAR; ölçüldü
                     (2026-09-07) 749 cümle-anahtarın 362'si (%48) yetim ve
                     10'u EMEKLİ AD taşıyordu.                    [CIRCIR]
  C4  CÜMLE-ANAHTAR anahtarın kendisi bir cümle (nokta.yok)     [CIRCIR]
  C5  KÜME FARKI    bir tabloda olup diğerinde olmayan anahtar
  C6  KARIŞIK DİL   tek dizede TR diakritiği + İngilizce kelime [BLOKLAYICI]
  C7  YASAK ÇAĞRI   `NSLocalizedString` (F3.3 tuzağı)           [BLOKLAYICI]
  C9  ÇEVİRİSİZ     ham nesir, TR tablosunda karşılığı YOK      [CIRCIR]

C3 ve C5 bilgilendiricidir: tarihsel borç büyüktür, tek turda kapanmaz —
ama SAYISI HER BUILD'DE AZALMALIDIR. C4 de öyle: mevcut cümle-anahtarlar
tarihsel; yenisi eklenmemelidir.
"""

import bisect
import json
import os
import re
import subprocess
import sys
from collections import defaultdict
from datetime import date

# ── SÜİTTE SALT-OKUR (2026-11-01, KUYRUK) ──────────────────────────────────
# `nobetler.sh` bu dosyayı nöbet olarak ÇIPLAK koşar; mandal ve tohumlama taban dosyalarını
# süit içinde yazıyordu (ağaç kirlenir, yazım kimin commit'ine düşeceği belli olmaz). Kural:
# yazım YALNIZ `--yaz` ile. Bayraksız koşuda bu modülün yazma kipindeki her `open`ı `/dev/null`a
# gider ve BEKLEYEN_YAZIM'a düşer; koşu sonunda 🔴 (kazanç kayıt dışı kalmasın: `--yaz` + commit).
# Tek kapı bilerek modül düzeyinde: 12 tohumlama + mandal yazımı tek tek kapılanırsa yenisi unutulur.
import builtins

YAZ = "--yaz" in sys.argv
BEKLEYEN_YAZIM: list[str] = []


def open(file, mode="r", *args, **kwargs):  # noqa: A001 — bilerek gölgeler (salt-okur kapısı)
    if not YAZ and any(c in mode for c in "wax+"):
        BEKLEYEN_YAZIM.append(os.path.basename(str(file)).split(".tmp")[0])
        return builtins.open(os.devnull, "w", *args, **kwargs)
    return builtins.open(file, mode, *args, **kwargs)

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "CryptoHighway")
TABLES = {
    "en": os.path.join(SRC, "Localization", "en.lproj", "Localizable.strings"),
    "tr": os.path.join(SRC, "Localization", "tr.lproj", "Localizable.strings"),
}

LINE = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;\s*$')
TR_DIACRITICS = set("çğışöüÇĞİŞÖÜ")
# KARIŞIK DİL NASIL ANLAŞILIR (ilk sezgi YANLIŞTI, 2026-08-12)
# ────────────────────────────────────────────────────────────
# İlk deneme "diakritikli dizede sözlükte olmayan uzun kelime" arıyordu ve
# TÜRKÇE kelimeleri İngilizce sandı: "karakter", "harf", "kontrol" hepsi
# `[a-z]{3,}` kalıbına uyuyor. 171 yanlış alarm üretti.
#
# Gürültülü bir BLOKLAYICI kapı, kapı olmamaktan kötüdür: ilk turda
# görmezden gelinmeye başlanır ve gerçek bulgu da onunla birlikte gömülür.
#
# Doğru ayraç İngilizce İŞLEV KELİMELERİDİR: Türkçeyle çakışmazlar ve bir
# cümlede varlarsa o cümlede İngilizce vardır. Tespit için tek bir işlev
# kelimesi yeter; ama tek kelime tesadüf olabilir (marka adı, alıntı) →
# eşik İKİ.
EN_STOPWORDS = {
    "the", "and", "your", "you", "with", "for", "this", "that", "from",
    "will", "have", "has", "are", "was", "not", "can", "but", "all", "any",
    "when", "what", "here", "there", "they", "their", "them", "our", "its",
    "into", "than", "then", "once", "only", "each", "every", "before",
    "after", "again", "still", "does", "did", "been", "being", "would",
    "could", "should", "must", "may", "might", "shall", "please",
}
EN_WORD = re.compile(r"\b[a-z]{2,}\b")
# GERÇEK nokta-anahtar şekli. `"0.0009%."` de nokta içerir ama anahtar
# değil, bir CÜMLE-anahtardır (C4'ün işi). C3/C4 ayrımı bu kalıpla yapılır;
# yoksa "ölü anahtar" sayısı yanlış çıkar — ve rapordaki yanlış sayı,
# düzeltmeye çalıştığı hatanın aynı sınıfıdır.
# Kesim içinde tire anahtar parçasıdır (Server i18n `paket:oran.scroll.copy-1`,
# DERSLER KARAR 82; iOS Blok 117) — boşluk/büyük harf/noktalama hâlâ cümle.
DOT_KEY = re.compile(r"^[a-z][a-zA-Z0-9_]*(?:\.[a-zA-Z0-9_]+(?:-[a-zA-Z0-9_]+)*)+$")


def parse(path):
    """→ {key: [(satır_no, değer), …]} — mükerrerler korunur."""
    out = defaultdict(list)
    if not os.path.exists(path):
        return out
    with open(path, encoding="utf-8") as f:
        for i, line in enumerate(f, 1):
            m = LINE.match(line)
            if m:
                out[m.group(1)].append((i, m.group(2)))
    return out



# Muafiyetin TEK geçerli işareti. Serbest metinde geçen "[K]" YETMEZ —
# ilk yazımda öyleydi ve hemen yanlış muafiyet üretti: `SideMenuView:237`
# "SEALED" etiketi, sekiz satır yukarıdaki "satır adları [K] olarak toast
# gövdesinde yaşar" cümlesi yüzünden muaf tutuldu. Oysa planın kendisi
# "Sealed." → "Mühürlü." çevirisini veriyor. Bir muafiyet ancak TARTIŞMASIZ
# ise muafiyettir; bu yüzden ayrı, greplenebilir bir işaret kullanılır.
MUAFIYET_ISARETI = "i18n:[K]"


def kasitli_K(satirlar, idx, pencere=8):
    """Bulgunun ÜSTÜNDEKİ `pencere` satırda `[K]` mührü var mı.

    NEDEN VAR (2026-08-16, aletin DÖRDÜNCÜ düzeltmesi): C10/C11/C12 sayaçları
    BİLEREK çevrilmemiş kalemleri de sayıyordu — MantraVault ve
    SetCompletionHost'un "— The Reader" imzalı satırları, dōjō koç havuzu
    (K4), doktrin sesleri, `ComboTier.label`, tören damga seti, mühürlü
    FightArena. Yani kapı DOĞRU KODU borç sayıyordu; böyle bir kapı önce
    güvenilmez, sonra kapatılır (C8'in kendi dersi).

    Muafiyetin bedeli var ve bilerek öyle: karar KODA YAZILMAK zorunda.
    `[K]` mührü taşımayan hiçbir satır muaf değildir; mühür de bir yorumdur,
    yani denetlenebilir ve tarihlidir.
    """
    bas = max(0, idx - pencere)
    for l in satirlar[bas:idx]:
        st = l.lstrip()
        if st.startswith("//") or st.startswith("*") or st.startswith("///"):
            if MUAFIYET_ISARETI in l:
                return True
    return False


BLOK_K_ISARETI = "i18n:[K-BLOK]"


def bloklu_K(satirlar):
    """`[K-BLOK]` mührünün kapsadığı satır numaraları (1-tabanlı).

    NEDEN VAR (2026-08-16): `kasitli_K` yalnız 8 satır YUKARI bakar. Bu, tek
    bir literal için doğru ama ÇOK KALEMLİ bir bildirim için yetmez —
    `MantraVault.earnable` bunun canlı örneğiydi: mühür dizinin hemen
    üstündeydi, dizinin ilk kalemi muaf sayıldı, sonraki ÜÇÜ sayılmadı.
    Yani muafiyet mesafeye göre veriliyordu, KARARA göre değil.

    `[K-BLOK]`, mühürden sonra açılan ilk bildirimin TAMAMINI kapsar
    (parantez derinliği sıfıra dönene kadar). Kapsam koda yazılıdır ve
    dosyanın kendi yapısıyla sınırlıdır — "her yeri muaf tut" diye
    kullanılamaz.
    """
    kapsam, i = set(), 0
    while i < len(satirlar):
        st = satirlar[i].lstrip()
        if (st.startswith("//") or st.startswith("*") or st.startswith("///")) \
                and BLOK_K_ISARETI in satirlar[i]:
            # ⚠ YORUM SATIRLARI SAYILMAZ. İlk yazımda sayılıyordu ve mühür
            # KENDİ İŞARETİNİ yedi: `i18n:[K-BLOK]` metnindeki `[` `]` çifti
            # derinliği 0'a döndürüyor, blok mühür satırında kapanıyordu.
            # Sonuç ölçüldü: muafiyet daralmak yerine TAMAMEN kayboldu
            # (MantraVault 3 → 4). Sayaç yalnız KODU okur.
            derinlik, basladi, j = 0, False, i
            while j < len(satirlar):
                st_j = satirlar[j].lstrip()
                if not (st_j.startswith("//") or st_j.startswith("*")
                        or st_j.startswith("///")):
                    for ch in satirlar[j]:
                        if ch in "{[(":
                            derinlik += 1
                            basladi = True
                        elif ch in "}])":
                            derinlik -= 1
                    if basladi and derinlik <= 0:
                        break
                j += 1
            kapsam.update(range(i + 1, j + 2))
            i = j + 1
        else:
            i += 1
    return kapsam


"""Ölü yüzey mührü. `[K]` ile AYNI sözleşme: tarihli, gerekçeli, greplenebilir.
Fark: `[K]` "çevrilmeyecek KANONİK ad" der, bu ise "oyuncuya ULAŞMAYAN yüzey"."""
OLU_ISARETI = "i18n:[ÖLÜ]"
PREVIEW_BAS = re.compile(
    r'^\s*(?:@available[^\n]*\)\s*)?(?:#Preview\b'
    r'|struct\s+\w*_?Preview[sS]?\s*:\s*(?:\w+\.)?PreviewProvider)')


def gorunmez_satirlar(satirlar):
    """Dil cırcırlarının GÖRMEYECEĞİ satır numaraları (1-tabanlı küme).

    İki mekanizma; ikisi de 2026-08-16'da ÖLÇÜMLE doğdu, tahminle değil:

    1. `#Preview` / `PreviewProvider` blokları. Bu kod yalnız Xcode tuvalinde
       canlanır; oyuncu o dizeyi HİÇBİR koşulda okumaz. Ölçüldü: C10'un 121
       kaleminin **18'i**, C11'in 38'inin 1'i preview içindeydi — yani kapı,
       çevrilmesi anlamsız olan kodu borç sayıyordu. Bu, C8'in kendi dersinin
       tersten hâli: yanlış sayan kapı önce güvenilmez, sonra kapatılır.

    2. `i18n:[ÖLÜ]` mührü taşıyan dosya (mühür ilk 40 satırda, yorumda).
       Rotayla ulaşılamayan yüzey SİLİNMEZ ([[feedback-transform-dont-delete]])
       ama çevrilmez de: ölü yüzeyin çevirisi, sürüme giren `.strings`
       tablosunu hiç okunmayacak satırlarla şişirir ve gerçek borcu gizler.

    Muafiyet BEDAVA DEĞİL: mühür koda yazılır, tarihlidir, denetlenebilir.
    """
    for l in satirlar[:40]:
        st = l.lstrip()
        if (st.startswith("//") or st.startswith("*") or st.startswith("///")) \
                and OLU_ISARETI in l:
            return set(range(1, len(satirlar) + 2))   # dosyanın tamamı
    atla, i = set(), 0
    while i < len(satirlar):
        if PREVIEW_BAS.match(satirlar[i]):
            derinlik, basladi, j = 0, False, i
            while j < len(satirlar):
                derinlik += satirlar[j].count("{") - satirlar[j].count("}")
                if "{" in satirlar[j]:
                    basladi = True
                if basladi and derinlik <= 0:
                    break
                j += 1
            atla.update(range(i + 1, j + 2))
            i = j + 1
        else:
            i += 1
    return atla


def swift_sources():
    for dirpath, dirnames, filenames in os.walk(SRC):
        dirnames[:] = [d for d in dirnames if d not in {".build", "Pods", "DerivedData"}]
        for fn in filenames:
            if fn.endswith(".swift"):
                yield os.path.join(dirpath, fn)


# ═══ TABAN MANDALI · ULAŞILABİLİR YÜZEY · SON KULLANMA (2026-08-22) ═══
#
# KUSUR NEYDİ — üç tane, hepsi aynı yerde ve hepsi SESSİZ:
#
#  1. ÇIRÇIR TEK YÖNLÜ DEĞİLDİ. `cX_now < cX_base` dalı yalnız bir ÖĞÜT
#     basıyordu: "tabanı güncelle: tools/i18n/c8_baseline.txt". Yani kazanç
#     ELLE kilitleniyordu — ve elle yapılan hiçbir şey her turda yapılmaz.
#     Nasıl görünüyordu: sayı 133'ten 131'e iner, kimse taban dosyasını
#     açmaz, ertesi gün sayı yeniden 133 olur ve kapı YEŞİL kalır (taban hâlâ
#     eski, daha yüksek sayıda). Cırcır BÜYÜMEYİ engelliyordu ama KAZANIMI
#     KİLİTLEMİYORDU: mandalın dişi yoktu, çarkı geri dönüyordu.
#
#  2. HER İSABET AYNI AĞIRLIKTAYDI. Ölçüldü (2026-08-22): C8'in 131 ham
#     nesrinin **57'si** oyuncunun gerçekten AÇTIĞI bir yüzeyde yaşıyor
#     (yuzeyler.json — koddan ölçülmüş 131 yüzey), kalanı değil. Kapı ikisini
#     ayırmadığı için "131" tek bir bulanık sayıydı; hangi 57'nin TR cihazda
#     bugün İngilizce bastığı okunamıyordu.
#
#  3. TABANIN SON KULLANMA TARİHİ YOKTU. 131 sonsuza kadar 131 kalabilirdi ve
#     kapı bunu BAŞARI olarak basardı ("taban 131 ile eşit", exit 0). Donan
#     borç, eriyen borç değildir; takvimsiz taban bir hedef değil bir rafttır.
#
# ⚠ NEDEN ULAŞILABİLİR İSABET *BLOKLAYICI SINIFA* KONMADI
#   Plan adımı "yuzeyler.json'da olan isabet BLOKLAYICI sınıfa girsin"
#   diyordu. ÖNCE ÖLÇÜLDÜ (planın kendi risk notunun emri): ulaşılabilir alt
#   küme C8'de 57, C11'de 1, C12'de 0 — toplam 58. 58 kalemi bir anda
#   bloklayıcı yapmak `--strict`i BUGÜN kırar ve bu aletin kendi dersi şudur:
#   "gürültülü bir bloklayıcı kapı, kapı olmamaktan kötüdür" — ilk turda
#   devre dışı bırakılır, gerçek bulgu da onunla birlikte gömülür.
#   Onun yerine ulaşılabilir alt küme KENDİ cırcırını alır: ARTARSA kırmızı,
#   DÜŞERSE anında kilitlenir. Yani "131 içinde 57" artık ayrı ölçülür ve
#   uzaktaki bir isabeti düzeltip yakındakini eklemek NET SIFIR görünmez.
#   Zorlayan yarı bloklama değil, 3. mekanizmadır: SON KULLANMA TARİHİ.
def interp_sil(lit, yerine=""):
    r"""`\(…)` enterpolasyonlarını PARANTEZ DENGELİ sil.

    🔴 KUSUR NEYDİ (2026-08-22): C11/C12/C13 kalan-metni `re.sub(r"\\\([^)]*\)")`
    ile çıkarıyordu. `[^)]*` İLK kapanışta durur; iç içe çağrıda erken kapanır
    ve KODUN ARTIĞI oyuncu metni sanılır:
        Text("min \(Int(displayMinFps.rounded()))")  → kalan "min ))"   → 2 kelime
        Text("\(cat.displayName) · \(…ZeroLaw.toTarget(catTotal))")
                                                     → kalan "· /\" : ZeroLaw.toTarget(catTotal))"
    Yani eşiği geçiren şey CÜMLE değil, kapanmamış parantez ve sızmış Swift
    tanımlayıcısıydı. Kapı bir HUD sayacını ("min") ve saf bir `·` ayıracını
    çevrilmemiş nesir sayıyordu.
    NASIL GÖRÜNÜYORDU: `FpsCounterOverlay.swift` bugün `FPSCounterHUD.swift`
    olarak yeniden adlandırıldı; C11'in satır-kapsamlı muafiyeti (`FPSCounter`
    deseni) o satıra ulaşamadı ve sayı sessiz bir artışla 7 → 8 oldu — kod
    değişmeden, YALNIZ dosya adı değişerek. Ölçüm dosya adına bağlıysa ölçüm
    değildir.
    NEDEN BU ÇÖZÜM: muafiyet listesini uzatmak (yeni dosya adını SKIP'e
    eklemek) kusuru bir kez daha erteler — aynı artık başka bir dosyada yine
    kelime sayılır. Dengeli silme sınıfı KAPATIR: enterpolasyonun içi kod
    olduğu için tamamı çıkar, geriye yalnız yazarın yazdığı metin kalır.
    """
    out, i = [], 0
    while i < len(lit):
        if lit.startswith("\\(", i):
            derinlik, j = 0, i + 1
            while j < len(lit):
                if lit[j] == "(":
                    derinlik += 1
                elif lit[j] == ")":
                    derinlik -= 1
                    if derinlik == 0:
                        break
                j += 1
            out.append(yerine)
            i = j + 1                    # kapanış bulunamazsa j = len → döngü biter
        else:
            out.append(lit[i])
            i += 1
    return "".join(out)


def yorum_maskele(src):
    r"""Yorumların İÇİNİ boşlukla doldur; UZUNLUĞU ve satır sonlarını KORU.

    🔴 KUSUR NEYDİ (bu deponun kayıtlı dersi, 2026-08-22): "BİR YORUM, KODU
    TAKLİT EDEBİLİR." Bir nöbet sınırını HAM METİNDE arıyordu ve bir yorumun
    içindeki `app.use(authenticator)` metni sınırı 47 satır kaydırdı.
    NASIL GÖRÜNÜR: `foo()   // eskiden Text(item.name) idi` satırı, satır
    başı `//` OLMADIĞI için mevcut `stripped.startswith("//")` süzgecinden
    geçer ve SİLİNMİŞ bir çağrı canlı sayılır. Ölçüm yorumu ayıklamıyorsa
    ölçüm değildir.
    NEDEN MASKELEME, SİLME DEĞİL: satır numaraları ve offsetler AYNEN kalmalı
    — `gorunmez_satirlar` / `bloklu_K` / `kasitli_K` hepsi 1-tabanlı satır
    numarasıyla çalışır. Silmek onların kapsamını kaydırırdı.
    Dize farkındalığı ZORUNLU: `Text("a // b")` içindeki `//` yorum DEĞİLDİR.
    """
    out = list(src)
    i, n = 0, len(src)
    while i < n:
        c = src[i]
        if c == '"':                              # dize — dokunulmaz, atla
            i += 1
            while i < n:
                if src[i] == "\\":
                    i += 2
                    continue
                if src[i] == '"' or src[i] == "\n":
                    break
                i += 1
            i += 1
        elif c == "/" and i + 1 < n and src[i + 1] == "/":
            while i < n and src[i] != "\n":
                out[i] = " "
                i += 1
        elif c == "/" and i + 1 < n and src[i + 1] == "*":
            derin = 1                             # Swift'te blok yorum İÇ İÇE olabilir
            out[i] = out[i + 1] = " "
            i += 2
            while i < n and derin:
                if src.startswith("/*", i):
                    derin += 1
                    out[i] = out[i + 1] = " "
                    i += 2
                    continue
                if src.startswith("*/", i):
                    derin -= 1
                    out[i] = out[i + 1] = " "
                    i += 2
                    continue
                if src[i] != "\n":
                    out[i] = " "
                i += 1
        else:
            i += 1
    return "".join(out)


TEXT_CAGRI = re.compile(r'(?<![\w.$])Text\(')


def dengeli_arg(src, start):
    """`Text(` sonrasındaki argümanı PARANTEZ DENGELİ çıkar. → str | None.

    🔴 NEDEN DOSYA GENELİ, SATIR SATIR DEĞİL: satır bazlı çıkarım, `Text(`
    çağrısı bir SONRAKİ satırda kapanınca argümanı bulamaz ve o isabet
    SESSİZCE kaybolur. Ölçüldü (2026-08-22, C14 doğmadan önce): satır bazlı
    tarayıcı 56 çağrıyı "çözülemedi" kovasına atıyordu — kapsamın ~%4'ü, tek
    bir uyarı üretmeden. Kaybolan isabet, hiç olmayan isabetle aynı şekle
    sahiptir; bu, aletin kendi 1 numaralı dersinin (vakum) tam örneğidir.
    Dosya geneli dengeli tarama o kovayı 0'a indirdi.
    Dize içi parantezler SAYILMAZ: `Text(f("a)b"))` erken kapanmamalıdır.
    """
    derinlik, i, n, tirnak = 1, start, len(src), False
    while i < n:
        c = src[i]
        if tirnak:
            if c == "\\":
                i += 2
                continue
            if c == '"':
                tirnak = False
        elif c == '"':
            tirnak = True
        elif c in "([{":
            derinlik += 1
        elif c in ")]}":
            derinlik -= 1
            if derinlik == 0:
                return src[start:i]
        i += 1
    return None


TABAN_SAYI_RE = re.compile(r"^\s*(\d+)\s*$")
ULASILABILIR_RE = re.compile(r"^\s*#\s*ulasilabilir:\s*(\d+)\s*$")
HEDEF_RE = re.compile(r"^\s*#\s*hedef:\s*(\d+)\s*·\s*tarih:\s*(\d{4}-\d{2}-\d{2})\s*$")

# Yüzey haritası: oyuncunun GERÇEKTEN açabildiği ekranlar, koddan ölçülmüş.
# `CH_YUZEYLER` ile başka bir dosyaya çevrilebilir — bu bir BYPASS DEĞİLDİR:
# gösterilen dosya okunamaz/boşsa alet exit 2 ile durur (aşağıya bak), yani
# geçersiz bir yol kapıyı gevşetmez, KAPATIR.
YUZEY_HARITASI = os.environ.get(
    "CH_YUZEYLER",
    os.path.join(os.path.expanduser("~"), ".claude", "plans", "piksel", "yuzeyler.json"))


def taban_meta(path):
    """Taban dosyasından `# ulasilabilir:` ve `# hedef: N · tarih: …` oku.

    → (ulasilabilir | None, hedef | None, tarih | None). Satır yoksa None;
    yokluk bir HATA değildir (sınıfın o mekanizması henüz açılmamıştır) ama
    raporda GÖRÜNÜR — sessiz eksik, ölçülmemiş eksiktir.
    """
    ula = hedef = tarih = None
    if not os.path.exists(path):
        return ula, hedef, tarih
    with open(path, encoding="utf-8") as f:
        for l in f:
            m = ULASILABILIR_RE.match(l)
            if m and ula is None:
                ula = int(m.group(1))
                continue
            m = HEDEF_RE.match(l)
            if m and hedef is None:
                hedef, tarih = int(m.group(1)), m.group(2)
    return ula, hedef, tarih


def taban_guncelle(path, yeni_sayi=None, yeni_ulasilabilir=None, not_satiri=None):
    """Taban dosyasının SAYI satırını (ve `# ulasilabilir:` satırını) YERİNDE
    günceller. → True: dosya değişti.

    İKİ ŞEY BİLEREK BÖYLE:

    1. GEREKÇE GÖVDESİ KORUNUR. Taban dosyaları bu deponun kaydıdır —
       c8_baseline.txt'nin 2026-08-16/17 notları tabanın NEDEN düştüğünü
       anlatır ve o metin sayının kendisinden değerlidir. Mevcut tohumlama
       kodu `f.write(f"{n}\\n# …")` ile dosyayı YENİDEN yazıyor; mandal aynı
       şeyi yapsaydı her düşüşte tarihi silerdi.
    2. YAZIM ATOMİK (tmp + os.replace). Bu depoda aynı anda ondan fazla ajan
       koşuyor; yarım yazılmış bir taban dosyası, ölçtüğü hatanın ta kendisi
       olurdu (sayı satırı kaybolur → taban "yok" sayılır → borç yeniden
       tohumlanır ve kazanç kaybolur).
    """
    if not os.path.exists(path):
        return False
    with open(path, encoding="utf-8") as f:
        satirlar = f.read().split("\n")
    degisti = False
    sayi_idx = next((i for i, l in enumerate(satirlar) if TABAN_SAYI_RE.match(l)), None)
    if sayi_idx is None:
        return False                      # sayı satırı yok → dosya bozuk, DOKUNMA
    if yeni_sayi is not None and satirlar[sayi_idx].strip() != str(yeni_sayi):
        satirlar[sayi_idx] = str(yeni_sayi)
        degisti = True
    if yeni_ulasilabilir is not None:
        ula_idx = next((i for i, l in enumerate(satirlar) if ULASILABILIR_RE.match(l)), None)
        yeni_satir = f"# ulasilabilir: {yeni_ulasilabilir}"
        if ula_idx is None:
            satirlar.insert(sayi_idx + 1, yeni_satir)
            degisti = True
        elif satirlar[ula_idx].strip() != yeni_satir:
            satirlar[ula_idx] = yeni_satir
            degisti = True
    if not degisti:
        return False
    if not_satiri:
        while satirlar and satirlar[-1] == "":
            satirlar.pop()
        satirlar.append(not_satiri)
        satirlar.append("")
    tmp = f"{path}.tmp{os.getpid()}"
    try:
        with open(tmp, "w", encoding="utf-8") as f:
            f.write("\n".join(satirlar))
        os.replace(tmp, path)
    except OSError:
        # YAZAMAMAK SESSİZ GEÇMEZ: çağıran False'u bir HATA olarak raporlar.
        # "Kilitlendi" diye basılıp aslında kilitlenmemiş bir kazanç, bu
        # aletin ölçmeye çalıştığı hatanın ta kendisidir.
        if os.path.exists(tmp):
            os.unlink(tmp)
        return False
    return True


# ── MANDALIN GERİ ALINABİLİRLİĞİ ───────────────────────────────────────
#
# 🔴 KUSUR NEYDİ (2026-08-23, canlı yakalandı): mandal "düşüş ANINDA
# kilitlenir, geri dönemez" diyordu ve ölçtüğü ANIN kalıcı olduğunu
# VARSAYIYORDU. Ama bu depoda ölçüm, çalışma ağacı geçici bir hâldeyken de
# koşar — en sık da MUTASYON TESTİ sırasında: bir ajan `Text(x.rawValue)`
# düzeltmesini geri alıp kapının kırmızı yandığını KANITLARKEN C8 bir an
# için düştü, mandal o düşüşü kalıcı sandı ve tabanı 131 → 130 kilitledi.
# Mutasyon geri alındı, sayı 131'e döndü, taban 130'da kaldı → kapı
# **kendi ölçtüğü koda karşı** kırmızı yandı. Yani mandal, korumak için
# kurulduğu şeyi bozdu: yanlış pozitif kırmızı, kapatılan kapıdır.
#
# ÇÖZÜM: mandal kilitlemeye DEVAM eder (kazancı korumak doğru), ama artık
# kilidin yanına KALICILIK DAMGASI yazar. Ağaç kirliyken alınan bir kilit
# "belki geçici" damgası taşır; sayı sonradan geri çıkarsa alet bunu bir
# REGRESYON değil KENDİ SAHTE KİLİDİ olarak tanır, tabanı sessizce geri
# alır ve uyarır. Ağaç temizken alınan kilit (kazanç commit'te) eskisi
# gibi TEK YÖNLÜDÜR ve geri alınamaz.
#
# Neden "kirli ağaçta hiç kilitleme" DEĞİL: bu depoda nöbetler commit'ten
# ÖNCE koşar, yani ağaç neredeyse hep kirlidir — o kural mandalı tamamen
# öldürürdü. Damga, kilidi korur ve yalnız YANILDIĞINDA geri alır.
MANDAL_DAMGA_RE = re.compile(
    r"·\s*MANDAL:\s*taban\s+(\d+)\s*→\s*(\d+)\b.*?\[agac:\s*(kirli|temiz)\]")


def agac_kirli_mi() -> bool:
    """Ölçülen Swift ağacında commit EDİLMEMİŞ değişiklik var mı?

    ⚠ ÖLÇÜLEMEZSE **KİRLİ** SAYILIR. Sebep: bu fonksiyonun tek işi
    "bu kazanç kalıcı mı" sorusuna cevap vermek; cevabı bilmiyorsak
    kalıcılık İDDİA EDİLEMEZ. Tersini yapmak (bilmiyorken temiz saymak)
    tam da yukarıdaki kusuru üretir.
    """
    try:
        r = subprocess.run(
            ["git", "-C", ROOT, "diff", "--quiet", "HEAD", "--", "CryptoHighway"],
            capture_output=True, timeout=30)
        return r.returncode != 0
    except Exception:
        return True


def sahte_kilit_geri_al(path, simdi):
    """Taban `simdi`nin ALTINDAysa: bu düşüş kirli ağaçta mı kilitlenmişti?

    → (geri_alindi, eski_taban). Geri alınırsa taban dosyası ESKİ değere
    döner ve çağıran kırmızı vermez.

    Yalnız SON mandal damgası okunur ve üç şart birden aranır:
      1. damga `[agac: kirli]` — kilit geçici bir hâlde alınmış
      2. damganın `→` hedefi bugünkü tabana EŞİT — yani şu anki tabanı
         gerçekten O kilit yazmış (araya elle bir karar girdiyse dokunma)
      3. damganın kaynağı `simdi`ye EŞİT — sayı tam olarak kilitten
         önceki yerine dönmüş; DAHA YUKARI çıktıysa bu gerçek bir
         regresyondur ve gizlenmez.
    """
    if not os.path.exists(path):
        return False, None
    try:
        with open(path, encoding="utf-8") as f:
            satirlar = f.read().split("\n")
    except OSError:
        return False, None
    son = None
    for l in satirlar:
        m = MANDAL_DAMGA_RE.search(l)
        if m:
            son = m
    if not son:
        return False, None
    onceki, hedef, agac = int(son.group(1)), int(son.group(2)), son.group(3)
    if agac != "kirli" or onceki != simdi:
        return False, None
    mevcut = next((int(TABAN_SAYI_RE.match(l).group(1))
                   for l in satirlar if TABAN_SAYI_RE.match(l)), None)
    if mevcut != hedef:
        return False, None
    if taban_guncelle(
            path, yeni_sayi=onceki,
            not_satiri=f"# {date.today().isoformat()} · SAHTE KİLİT GERİ ALINDI: "
                       f"{hedef} → {onceki}. Düşüş kirli ağaçta ölçülmüştü "
                       f"(mutasyon/yarım iş) ve sayı tam kilitten önceki "
                       f"değerine döndü — regresyon DEĞİL."):
        return True, onceki
    return False, None


ULA_DAMGA_RE = re.compile(
    r"·\s*MANDAL:\s*ulasilabilir\s+(\d+)\s*→\s*(\d+)\s*kilitlendi\s*\[agac:\s*(kirli|temiz)\]")


def ula_sahte_kilit_geri_al(path, simdi):
    """`sahte_kilit_geri_al`ın ULAŞILABİLİR ikizi — aynı üç şart.

    Ayrı fonksiyon çünkü damga biçimi ve yazılan alan farklı
    (`yeni_ulasilabilir`, `# ulasilabilir:` satırı). Ortak gövdeye
    çekilmedi: iki regex ve iki alan adı dışında paylaşılan mantık üç
    satır, ve tek bir soyutlama iki damga biçimini gizlerdi.
    """
    if not os.path.exists(path):
        return False
    try:
        with open(path, encoding="utf-8") as f:
            satirlar = f.read().split("\n")
    except OSError:
        return False
    son = None
    for l in satirlar:
        m = ULA_DAMGA_RE.search(l)
        if m:
            son = m
    if not son:
        return False
    onceki, hedef, agac = int(son.group(1)), int(son.group(2)), son.group(3)
    if agac != "kirli" or onceki != simdi:
        return False
    mevcut = next((int(ULASILABILIR_RE.match(l).group(1))
                   for l in satirlar if ULASILABILIR_RE.match(l)), None)
    if mevcut != hedef:
        return False
    return taban_guncelle(
        path, yeni_ulasilabilir=onceki,
        not_satiri=f"# {date.today().isoformat()} · ULAŞILABİLİR SAHTE KİLİT "
                   f"GERİ ALINDI: {hedef} → {onceki} (kirli ağaçta ölçülmüştü).")


# ── C19 ÇOĞUL-KAÇAK — ALTINCI KÖR NOKTA ────────────────────────────────
#
# 🔴 KUSUR NEYDİ (2026-08-22 ölçümü): bu depoda `.stringsdict` SIFIR
# (`find . -name '*.stringsdict'` → boş). Yani çoğul, Foundation'ın CLDR
# tablosuna hiç sorulmuyor; ELLE dallanıyor. Nasıl görünüyor:
#
#     CaravanSection.swift:837
#       AppLocale.t(days == 1 ? "caravan.expiry.day" : "caravan.expiry.days", days)
#     SubscriptionStatus.swift:257
#       AppLocale.t(snap.tenureDays == 1 ? "subs.tenure.day" : "subs.tenure.days", …)
#
# Yani `.strings` tablosunda TEK cümle İKİ anahtar olarak yaşıyor ve hangi
# anahtarın okunacağına Swift'teki bir `== 1` karar veriyor. Bu, İngilizcenin
# çoğul biçimini KODA ÇAKMAKTIR; İngilizce dışındaki her dil o dallanmayı
# miras alır. TR'de kanıtı birebir okunuyor — iki anahtarın Türkçesi
# BAYT BAYT AYNI:
#
#     "caravan.expiry.day"  = "%d gün kaldı";
#     "caravan.expiry.days" = "%d gün kaldı";
#
# Türkçede sayıdan sonra isim çekimlenmez, o yüzden ikizi taşımak boşuna;
# ama tablo İngilizce'nin şeklini taşıdığı için ikiz orada duruyor. Yarın
# Lehçe/Rusça (`one/few/many/other`) eklenirse `== 1` dallanması O DİLLERİ
# YANLIŞ ÇEKİMLER ve hata `.strings` dosyasında DEĞİL Swift'te olduğu için
# çevirmen onu göremez.
#
# ÇÖZÜM NEDEN BU KALIP: yeni bir eşik/kalıp icat edilmedi — C4/C8/C11'in
# birebir emsali kuruldu (aynı taban dosyası biçimi, aynı üç dal, aynı
# mesaj sözlüğü). Sınıf CIRCIRDIR, bloklayıcı değil: bugün 2 kalem borç var
# ve borcu bloklayan bir kapı ilk turda kapatılır (C8'in kendi dersi).
#
# ⚠ KAPSAM DIŞI — ÖLÇÜLEREK KARAR VERİLDİ, unutularak değil:
#
#   (a) `Text("\(n) ISIM")` biçimi (C11'in ≥2-kelime eşiğinin ALTI, yani
#       gerçek bir kör nokta). Bugün 4 isabet ölçüldü ve DÖRDÜ DE çoğul
#       DEĞİL: `"\(uses) TRADES"` — Trade KANONİK AD, çevrilmez/çoğullanmaz;
#       `"Slot \(slot)"` ×3 — "Slot" sayıdan ÖNCE gelen etiket, sayı ona
#       uyum sağlamaz. Bu kovayı açmak 4 yanlış alarmla başlardı ve
#       "gürültülü bir kapı, kapı olmamaktan kötüdür".
#
#   (b) KANONİK ADLAR çoğul kuralına GİRMEZ: Gold · P1X · Streak · Quest ·
#       Trade · Core · Store · Forge · LFA · VIP · Highway Pass · Omegatsu ·
#       Onegetsu · Keyboard. `"+\(gold) Gold"` bir çoğul kaçağı DEĞİLDİR.
COGUL_SONEKLERI = [
    ("day", "days"), ("hour", "hours"), ("minute", "minutes"),
    ("second", "seconds"), ("week", "weeks"), ("month", "months"),
    ("year", "years"), ("item", "items"), ("time", "times"),
    ("member", "members"), ("mantra", "mantras"), ("chain", "chains"),
    ("point", "points"), ("level", "levels"), ("slot", "slots"),
    ("step", "steps"), ("win", "wins"), ("round", "rounds"),
    ("reward", "rewards"), ("card", "cards"), ("order", "orders"),
    ("singular", "plural"), ("one", "many"), ("one", "other"),
    ("tekil", "cogul"),
]
# Biçim belirteçleri (`%d`, `%1$@`, `%.2f`, `%lld`) tek bir jetona indirgenir:
# çoğul dallanmasında DEĞİŞEN şey isim, argüman değildir.
BICIM_BELIRTEC = re.compile(r"%(?:\d+\$)?[-+ #0]*[\d.]*l{0,2}h{0,2}[@dioufFeEgGxXcsp]")


def cogul_normalize(deger):
    """Bir dize değerini 'çoğuldan arınmış iskelet'e indirger.

    NEDEN GEREKLİ: sonek çifti TEK BAŞINA yetmez. `pass.claim.one` /
    `pass.claim.many` sonek olarak ("one","many") çiftine UYAR ama çoğul
    çifti DEĞİLDİR — değerleri iki AYRI cümledir:
        one  = "Tier %d Claimed"      (argüman: tier numarası)
        many = "%d Rewards Claimed"   (argüman: ödül sayısı)
    Bunu çoğul dallanması saymak yanlış alarmdır ve kapıyı çöpe çıkarır.
    O yüzden hüküm DEĞERE bakar: iki değer, çoğul çekimi silindiğinde AYNI
    cümleye inmelidir. Sondaki `s` her kelimeden düşürülür — "has"→"ha" gibi
    bozulmalar İKİ TARAFA DA aynı uygulandığı için eşitliği bozmaz.
    """
    v = BICIM_BELIRTEC.sub("%@", deger).lower()
    return " ".join(re.sub(r"([a-z]{2,})s$", r"\1", w) for w in v.split())


def cogul_ciftleri(tbl_en, tbl_tr):
    """→ [bulgu metni] — `.strings` tablosunda ELLE dallanmış çoğul çiftleri.

    Bulgu bir ANAHTAR ÇİFTİDİR (dosya:satır değil), o yüzden bu sınıfta
    ULAŞILABİLİR alt-kümesi izlenmez — C4'le aynı gerekçe.
    """
    bulgular = []
    for tekil_ek, cogul_ek in COGUL_SONEKLERI:
        for key in tbl_en:
            if not key.endswith("." + tekil_ek):
                continue
            kok = key[: -len(tekil_ek)]
            esi = kok + cogul_ek
            if esi not in tbl_en:
                continue
            en_t, en_c = tbl_en[key][0][1], tbl_en[esi][0][1]
            if cogul_normalize(en_t) != cogul_normalize(en_c):
                continue                  # ayrı cümleler → çoğul çifti DEĞİL
            if en_t == en_c:
                continue                  # birebir aynı → çoğul değil, mükerrer (C1'in işi)
            tr_t = tbl_tr.get(key, [(0, "")])[0][1]
            tr_c = tbl_tr.get(esi, [(0, "")])[0][1]
            # TR'nin İKİZ olması hükmün en güçlü kanıtı: dallanma İngilizce
            # şeklinden geliyor, hedef dilin ihtiyacından değil.
            iz = " · TR İKİZ (dallanma İngilizceden miras)" if tr_t and tr_t == tr_c else ""
            bulgular.append(f'"{kok}{tekil_ek}" / "{kok}{cogul_ek}" — EN: "{en_t[:40]}"{iz}')
    return sorted(bulgular)


def stringsdict_envanteri():
    """→ (yollar, {lang: anahtar kümesi}, hatalar) — `.stringsdict` sağlığı.

    İKİ HÜKÜM BURADA ÖLÇÜLÜR:
      1. EN+TR LOCK-STEP — iki dosyanın anahtar KÜMELERİ eşit olmalı
         (C5'in `.strings` için yaptığının `.stringsdict` karşılığı).
         Tek dilde açılan bir çoğul, diğer dilde tekil kalır.
      2. CLDR BİÇİM SAĞLIĞI — her kayıtta `NSStringLocalizedFormatKey` ve
         her değişkende `other` dalı bulunmalı. `other` CLDR'de ZORUNLUDUR;
         eksikse Foundation kaydı sessizce atlar ve oyuncu ham `%#@…@`
         jetonunu görür — yani dosya VAR ama ANLAMLI DEĞİL.
    """
    import plistlib
    yollar, kumeler, hatalar = {}, {}, []
    for lang in ("en", "tr"):
        p = os.path.join(SRC, "Localization", f"{lang}.lproj", "Localizable.stringsdict")
        if not os.path.exists(p):
            continue
        yollar[lang] = p
        try:
            with open(p, "rb") as f:
                data = plistlib.load(f)
        except Exception as e:
            hatalar.append(f"{lang}.lproj/Localizable.stringsdict OKUNAMADI: {type(e).__name__}: {e}")
            kumeler[lang] = set()
            continue
        kumeler[lang] = set(data)
        for key, kayit in data.items():
            if not isinstance(kayit, dict) or "NSStringLocalizedFormatKey" not in kayit:
                hatalar.append(f'{lang}: "{key}" — NSStringLocalizedFormatKey YOK')
                continue
            for alt, deger in kayit.items():
                if alt == "NSStringLocalizedFormatKey":
                    continue
                if not isinstance(deger, dict) or "other" not in deger:
                    hatalar.append(f'{lang}: "{key}" → "{alt}" — CLDR `other` dalı YOK')
    if len(kumeler) == 2:
        for k in sorted(kumeler["en"] - kumeler["tr"]):
            hatalar.append(f'LOCK-STEP KIRIK — TR EKSİK: "{k}"')
        for k in sorted(kumeler["tr"] - kumeler["en"]):
            hatalar.append(f'LOCK-STEP KIRIK — EN EKSİK: "{k}"')
    elif len(kumeler) == 1:
        var = next(iter(kumeler))
        yok = "tr" if var == "en" else "en"
        hatalar.append(f"LOCK-STEP KIRIK — {var}.lproj/Localizable.stringsdict VAR, "
                       f"{yok}.lproj/Localizable.stringsdict YOK")
    return yollar, kumeler, hatalar


# 🔴 VAKUM ÇAPASI — SENTETİK, GÜNÜN DURUMUNA BAĞLI DEĞİL.
#
# Bu deponun 1 numaralı dersi: "aracın BAŞARISIZLIĞI başarısıyla aynı şekle
# sahip olabilir" (boş liste · exit 0). C19 için tuzak iki katmanlı:
#   · çift dedektörü bozulursa 0 bulgu döner ve "çoğul temiz" gibi okunur;
#   · `.stringsdict` bugün SIFIR olduğu için lock-step kapısının GİRDİSİ boş —
#     yani o kapı, ölü olsa bile bugün yeşil görünür.
# Her iki kapı da bu yüzden GÜNÜN VERİSİYLE değil, aşağıdaki SENTETİK
# girdiyle sınanır. Sınama düşerse alet exit 2 ile DURUR: ölçemeyen bir alet
# yeşil geçemez.
_C19_SENTETIK_EN = {
    "sentetik.kalan.day":  [(1, "%d day left")],
    "sentetik.kalan.days": [(2, "%d days left")],      # ← EKİLİ ÇİFT: bulunmalı
    "sentetik.claim.one":  [(3, "Tier %d Claimed")],
    "sentetik.claim.many": [(4, "%d Rewards Claimed")],  # ← YEM: bulunmamalı
    "sentetik.yalniz.day": [(5, "%d day left")],       # eşsiz: bulunmamalı
}


def c19_oz_sinama():
    """→ (tamam, mesaj). Dedektörün HÂLÂ tespit edebildiğinin kanıtı."""
    bulgular = cogul_ciftleri(_C19_SENTETIK_EN, {})
    if len(bulgular) != 1 or not bulgular[0].startswith('"sentetik.kalan.day"'):
        return False, (f"çift dedektörü sentetik girdide 1 çift bulmalıydı, "
                       f"{len(bulgular)} buldu: {bulgular}")
    # `one/many` YEMİ ayrı ayrı da doğrulanır: yukarıdaki sayı tesadüfen
    # tutabilir, bu dal hükmün SEBEBİNİ sınar.
    if cogul_normalize("Tier %d Claimed") == cogul_normalize("%d Rewards Claimed"):
        return False, "normalize() iki AYRI cümleyi aynı iskelete indirdi — yem geçti"
    if cogul_normalize("%d day left") != cogul_normalize("%d days left"):
        return False, "normalize() gerçek çoğul çiftini AYIRDI — ekili çift kaçtı"
    # Lock-step karşılaştırıcısı: girdisi bugün BOŞ olduğu için sentetik sınanır.
    if not (({"a", "b"} - {"a"}) and not ({"a", "b"} - {"a", "b"})):
        return False, "lock-step küme farkı karşılaştırıcısı ölü"
    return True, ""


def ulasilabilir_dosyalar():
    """Oyuncunun GERÇEKTEN açabildiği yüzeylerin dosya kümesi (ROOT-göreli).

    🔴 VAKUM KORUMASI — bu deponun 1 numaralı dersi ("aracın BAŞARISIZLIĞI
    başarısıyla aynı şekle sahip olabilir"). Boş küme "ulaşılabilir isabet
    YOK" demek DEĞİLDİR, "ölçüm YAPILAMADI" demektir. Korumasız hâlde tuzak
    şudur: harita okunamaz → küme boş → kesişim 0 → mandal "0 < 57, düştü!"
    der ve tabanı 0'a KİLİTLER; kapı hem yeşil geçer hem de bir daha asla
    bulgu üretemez. Bu yüzden burada küme döndürülmez, İSTİSNA atılır ve
    çağıran exit 2 ile durur.
    """
    with open(YUZEY_HARITASI, encoding="utf-8") as f:
        d = json.load(f)
    ys = d.get("yuzeyler") if isinstance(d, dict) else d
    if not isinstance(ys, list) or not ys:
        raise ValueError(f"yüzey listesi BOŞ ya da dizi değil: {YUZEY_HARITASI}")
    out = {os.path.relpath(os.path.join(SRC, y["dosya"]), ROOT)
           for y in ys if isinstance(y, dict) and y.get("dosya")}
    if not out:
        raise ValueError(f"yüzeylerde `dosya` alanı YOK: {YUZEY_HARITASI}")
    return out


def main():
    strict = "--strict" in sys.argv
    # ⚠ `--tam`: listeler varsayılan olarak 10-15 satırda kesilir; bu, KAPI için
    # doğru (build çıktısı kısa olmalı) ama BORÇ KAPATMAK için körlüktür —
    # 121 kalemin 111'i görünmeden hangi dosyaya gidileceği bilinemez.
    # (2026-08-16: C10 turuna başlarken tam liste alınamadığı için eklendi.)
    KES = 10**9 if "--tam" in sys.argv else None
    tables = {lang: parse(p) for lang, p in TABLES.items()}
    findings = defaultdict(list)

    # ── C1 / C2 ────────────────────────────────────────────────────────
    for lang, tbl in tables.items():
        for key, entries in tbl.items():
            if len(entries) > 1:
                values = {v for _, v in entries}
                cls = "C2" if len(values) > 1 else "C1"
                lines = ", ".join(str(n) for n, _ in entries)
                findings[cls].append(f"{lang}: \"{key}\" — satır {lines}")

    # ── C5 küme farkı ──────────────────────────────────────────────────
    en_keys, tr_keys = set(tables["en"]), set(tables["tr"])
    for key in sorted(en_keys - tr_keys):
        findings["C5"].append(f'TR EKSİK: "{key}"')
    for key in sorted(tr_keys - en_keys):
        findings["C5"].append(f'EN EKSİK: "{key}"')

    # ── C4 cümle-anahtar ───────────────────────────────────────────────
    for key in sorted(en_keys | tr_keys):
        if not DOT_KEY.match(key):
            findings["C4"].append(f'"{key}"')

    # ── C6 karışık dil (yalnız TR tablosu) ─────────────────────────────
    for key, entries in tables["tr"].items():
        for lineno, value in entries:
            if not any(ch in TR_DIACRITICS for ch in value):
                continue
            hits = sorted({w for w in EN_WORD.findall(value.lower()) if w in EN_STOPWORDS})
            if len(hits) >= 2:
                findings["C6"].append(f'tr:{lineno} "{key[:48]}" → {hits[:6]}')

    # ── C3 ölü anahtar + C7 yasak çağrı ───────────────────────────────
    used = set()
    # 🔴 AYRI KÜME — `used` NOKTA-anahtar toplar (aşağıdaki regex nokta
    # zorunlu kılar), cümle-anahtar oraya HİÇ girmez. C20 onu kullansaydı
    # C4 ile aynı sayıyı verir ve "ölçüyormuş gibi" görünürdü — ilk yazımda
    # tam bu oldu (749 = 749). Bu küme Swift'teki DÜZ DİZE literalleridir.
    duz_literaller = set()
    dinamik_onekler = set()
    for path in swift_sources():
        rel = os.path.relpath(path, ROOT)
        with open(path, encoding="utf-8") as f:
            for i, line in enumerate(f, 1):
                if "NSLocalizedString(" in line and "AppLocale.swift" not in rel:
                    findings["C7"].append(f"{rel}:{i}")
                for m in re.finditer(r'"([a-zA-Z0-9_]+(?:\.[a-zA-Z0-9_]+)+)"', line):
                    used.add(m.group(1))
                # Kaçışlar HAM hâlde tutulur: tablo anahtarı da ham okunuyor,
                # iki taraf aynı biçimde karşılaştırılmalı.
                for m in re.finditer(r'"((?:[^"\\]|\\.)*)"', line):
                    duz_literaller.add(m.group(1))
                # ⚠ DİNAMİK KURULAN ANAHTAR (2026-08-16): kod anahtarı
                # `"settings.graphics.preset.d.\(ad).\($0)"` gibi kurabilir.
                # Düz arama bunu göremez ve 23 CANLI anahtarı "ölü" ilan eder —
                # ölçüldü. Sonuç yalnız gürültü değil TEHLİKELİ: bir sonraki
                # temizlik turu o anahtarları siler ve ekran boş basar.
                # Çözüm: enterpolasyondan ÖNCEKİ statik önek kaydedilir.
                # İki kuruluş biçimi de sayılır:
                #   enterpolasyon  "…preset.d.\(ad).\($0)"
                #   birleştirme    "subsTut." + k
                for rx in (r'"([a-zA-Z0-9_]+(?:\.[a-zA-Z0-9_]+)*\.)\\\(',
                           r'"([a-zA-Z0-9_]+(?:\.[a-zA-Z0-9_]+)*\.)"\s*\+'):
                    for m in re.finditer(rx, line):
                        onek = m.group(1)
                        if len(onek) >= 8:  # "a.b." gibi her şeyi yutan önek olamaz
                            dinamik_onekler.add(onek)
    for key in sorted(en_keys | tr_keys):
        if not DOT_KEY.match(key) or key in used:
            continue
        if any(key.startswith(o) for o in dinamik_onekler):
            continue
        findings["C3"].append(f'"{key}"')

    # ── C20 YETİM CÜMLE-ANAHTAR — C3'ÜN KÖR NOKTASI ────────────────────
    #
    # KUSUR NEYDİ (ölçüldü 2026-09-07): C3 yukarıda `DOT_KEY` eşleşmeyen HER
    # anahtarı ATLAR. Yani 749 CÜMLE-anahtarın hiçbirine "ölü mü" diye
    # sorulmuyordu. Ölçüm: 749'un **362'si (%48) Swift'te HİÇ geçmiyor.**
    # O küme üç kapının da dışındaydı:
    #   · C3  bakmıyor (kalıp uymuyor)
    #   · C4  yalnız SAYIYI mandallıyor, KİMLİĞİ sormuyor
    #   · ad nöbetleri değere bakıyor, yetimliğe değil
    # Ve orada yaşayan metin zararsız değil: bugün o kümede 10 anahtar
    # EMEKLİ ADI ("Forge") taşıyordu. Bir gün biri o literali `Text()` içine
    # yazar ve emekli ad ekrana çıkar — kapı hiçbir şey demez.
    #
    # ⚠ NİYE SİLMİYORUZ, SAYIYORUZ: 362 satırı topluca silmek TEHLİKELİDİR
    # (dinamik kuruluş, `.stringsdict`, gelecekteki yüzey). C3'ün kendi
    # tarihçesi bunu yazıyor: düz arama 23 CANLI anahtarı "ölü" ilan etmişti.
    # Cırcır doğru araçtır: sayı ARTAMAZ, düşürmek teşvik edilir.
    for key in sorted(en_keys | tr_keys):
        if DOT_KEY.match(key) or key in duz_literaller:
            continue
        if any(key.startswith(o) for o in dinamik_onekler):
            continue
        findings["C20"].append(f'"{key}"')

    # 🔴 VAKUM — kümenin KENDİSİ dolu mu ve sınıf C4'ten AYRIŞIYOR mu.
    # İlk yazımda C20, `used` (nokta-anahtar) kümesini kullandı ve C4 ile
    # BİREBİR aynı sayıyı verdi: bir sınıfın ölçmemesi, ölçmesiyle aynı
    # şekle sahipti ([[feedback_vakum_basari]]).
    #
    # ⚠ VE BU SATIRLAR BİR KEZ DAHA DÜZELTİLDİ: uyarıyı `findings`e EKLEMEK
    #   onu 750. sıraya koyuyordu ve rapor yalnız ilk 10'u basıyor — yani
    #   vakum uyarısı GÖRÜNMÜYORDU. Mutasyon kırmızı yanıyordu ama cırcırdan,
    #   vakumdan değil: kapı doğru sebeple değil yanlış sebeple düşüyordu
    #   ([[feedback_kapi_kanit_imha]] — düşen kapı SEBEBİNİ basmalı).
    #   Artık liste dışına, KENDİ satırına basılıyor.
    C20_VAKUM = []
    if len(duz_literaller) < 1000:
        C20_VAKUM.append(
            f'Swift düz-dize kümesi yalnız {len(duz_literaller)} — tarama kırık')
    if len(findings["C20"]) == len(findings["C4"]) and findings["C4"]:
        C20_VAKUM.append(
            'C20 == C4 (hiçbir cümle-anahtar KULLANILMIŞ sayılmadı) — '
            'kullanım kümesi yanlış beslendi')
    findings["C20_VAKUM"] = C20_VAKUM

    BLOCKING = {"C1", "C2", "C6", "C7"}
    LABEL = {
        "C1": "MÜKERRER", "C2": "ÇELİŞEN", "C3": "ÖLÜ",
        "C4": "CÜMLE-ANAHTAR — CIRCIR",
        "C20": "YETİM CÜMLE-ANAHTAR (C3'ün kör noktası) — CIRCIR",
        "C5": "KÜME FARKI", "C6": "KARIŞIK DİL",
        "C7": "YASAK ÇAĞRI (NSLocalizedString)",
        "C8": "HAM Text(\"nesir\") — CIRCIR",
        "C9": "ÇEVİRİSİZ NESİR — TR'de karşılığı YOK — CIRCIR",
        "C10": "GÖRÜNÜR PARAMETREDE ÇEVİRİSİZ NESİR — CIRCIR",
        "C11": "ENTERPOLASYONLU HAM NESİR — CIRCIR",
        "C12": "DÖNDÜRÜLEN HAM CÜMLE (≥4 kelime) — CIRCIR",
        "C13": "ARGÜMAN/ATAMA POZİSYONUNDA ENTERPOLASYONLU NESİR — CIRCIR",
        "C14": "Text(<MODEL ÜYE ERİŞİMİ>) — ÇEVRİLMEYEN MODEL METNİ — CIRCIR",
        "C19": "ÇOĞUL-KAÇAK (elle dallanmış anahtar çifti) — CIRCIR",
    }

    # ── C8 ham Text("nesir") — CIRCIR KAPISI ───────────────────────────
    #
    # Neden ayrı bir sınıf: `Text("literal")` çevrilebilir görünür ama anahtarı
    # cümlenin kendisidir; anahtar bir gün değişirse çeviri sessizce düşer.
    # Plan bunu Y-01/Y-04 olarak SwiftLint'e havale ediyordu — ama swiftlint bu
    # makinede kurulu DEĞİL ve yeni bağımlılık MONEY IN kuralına aykırı.
    # Aynı kapı burada sıfır bağımlılıkla kuruluyor.
    #
    # Neden BLOKLAYICI DEĞİL, CIRCIR: tarihsel borç büyük (yüzlerce). Hepsini
    # bloklayan bir kapı her build'i kırar ve kapatılır — "gürültülü bir
    # bloklayıcı kapı, kapı olmamaktan kötüdür". Bunun yerine sayı bir taban
    # dosyasına yazılır; kapı yalnız sayı ARTARSA kırılır. Borç donar, sonra
    # erir. Tabanı düşürmek serbest, yükseltmek bilinçli bir karar olmalıdır.
    #
    # Kapsam: yalnız NESİR. Tek kelimelik etiketler, sayı/sembol dizeleri,
    # SF Symbol adları, `verbatim:` ve zaten anahtarlı olanlar sayılmaz.
    PROSE = re.compile(r'(?<![\w.])Text\(\s*"([^"\\]{6,})"\s*\)')
    # 🔴 İKİ KÖR NOKTA KAPATILDI (sk-dil-2, 2026-09-30). TR karesinde
    # Activity'nin Pro kartı "Live-data leverage. Virtual coins." diye
    # İngilizce basıyordu ve C8 90'ı sayarken onu SAYMIYORDU:
    #   1. KAÇIŞLI literal — `[^"\\]` ters bölüyü dışlıyordu; `\n` taşıyan
    #      her çok satırlı cümle (5 saha) C8'in dışındaydı.
    #   2. TERNARY dalı — `Text(x ? "Show Less" : "Read More")` (11 saha,
    #      8'inin TR karşılığı HİÇ yoktu) kalıba uymuyordu.
    # İkisi de aynı listeye aynı ölçütle (≥ 6 harf, boşluk, harf) girer.
    # Enterpolasyon (`\(`) C11'in işidir, burada dışarıda kalır. Kendi TR
    # sözlüğünü taşıyan dosya (CoachmarkEngine sınıfı, C10'daki ölçüt) muaf.
    PROSE_KACIS = re.compile(r'(?<![\w.])Text\(\s*"((?:[^"\\]|\\[^(])*\\[^(](?:[^"\\]|\\[^(])*)"\s*\)')
    PROSE_UCLU = re.compile(r'(?<![\w.])Text\([^")]*\?\s*"((?:[^"\\]|\\[^(])*)"\s*:\s*"((?:[^"\\]|\\[^(])*)"\s*\)')
    C8_TR_CHARS = re.compile(r'[çğıöşüÇĞİÖŞÜ]')
    # 🔴 C9'UN KÖR NOKTASI BURADA DOĞUYORDU (onarıldı 2026-08-17).
    # C8 kaydını `lit[:56]` ile KIRPIYOR — bu bir RAPORLAMA biçimidir (uzun
    # satır terminali taşırır), veri sınırı DEĞİL. Ama C9 üyelik testini o
    # kırpılmış kayıttan okuyordu ve karar veremediği için `len >= 56` olan
    # HER literali atlıyordu. Sonuç: en uzun dizeler — compliance paragrafları,
    # hukuki bildirimler, anlatım nesri — C9'un HİÇ göremediği kümeydi ve kapı
    # "çevirisiz nesir: 0" damgası basıyordu.
    # Çözüm: tam literal AYRI bir listede taşınır; C8'in görüntü kaydı aynen
    # kırpılı kalır (taban dosyası biçimi bozulmaz).
    # 🔴 YORUM KÖRLÜĞÜ KAPATILDI (2026-08-23). Eski süzgeç yalnız SATIR BAŞI
    # `//` eliyordu; `foo()  // eskiden Text("bir cümle") idi` biçimindeki bir
    # SATIR-İÇİ yorum C8'e KOD olarak giriyordu. Bu deponun kayıtlı dersi:
    # "BİR YORUM, KODU TAKLİT EDEBİLİR" — aynı sınıf bir guard'ın sınırını
    # 47 satır kaydırmıştı. `yorum_maskele` bu iş için zaten vardı ama C8
    # onu KULLANMIYORDU: alet kendi çözümünü taşıyıp uygulamıyordu.
    #
    # ⚠ ÖLÇÜLDÜ: bugün bu düzeltmenin etkisi **0 isabet** — yani taban
    # DEĞİŞMEZ. Sayıyı düşürmek için değil, sahte bir ARTIŞI önlemek için
    # yapıldı: bir gerekçe yorumuna `Text("…")` yazan ilk kişi cırcırı
    # kıracak ve düzeltmesi kodda olmayan bir kusuru arayacaktı.
    # Maskeleme SATIR SAYISINI ve OFFSETLERİ korur (yorumun içi boşlukla
    # dolar), yani `gorunmez_satirlar`/`bloklu_K` kapsamları kaymaz.
    c8_full: list[tuple[str, str]] = []
    for path in swift_sources():
        rel = os.path.relpath(path, ROOT)
        with open(path, encoding="utf-8") as f:
            _ham = f.read()
        satirlar = yorum_maskele(_ham).split("\n")
        gizli = gorunmez_satirlar(_ham.split("\n")) | bloklu_K(_ham.split("\n"))
        kendi_tr = ("isTR" in _ham or "isTurkish" in _ham) and len(C8_TR_CHARS.findall(_ham)) > 40
        for i, line in enumerate(satirlar, 1):
                stripped = line.lstrip()
                if stripped.startswith("//") or i in gizli:
                    continue
                adaylar = [m.group(1) for m in PROSE.finditer(line)]
                adaylar += [m.group(1) for m in PROSE_KACIS.finditer(line)]
                if not kendi_tr:
                    for m in PROSE_UCLU.finditer(line):
                        adaylar += [m.group(1), m.group(2)]
                for lit in adaylar:
                    if len(lit) < 6:
                        continue
                    if " " not in lit:            # tek kelime → etiket, nesir değil
                        continue
                    if not re.search(r"[A-Za-zÇĞİÖŞÜçğıöşü]{3,}", lit):
                        continue                   # sayı/sembol dizesi
                    kayit = f'{rel}:{i} "{lit[:56]}"'
                    findings["C8"].append(kayit)
                    c8_full.append((kayit, lit))

    BASELINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "c8_baseline.txt")
    # ── C9 ÇEVİRİSİZ NESİR — KAPININ EKSİK YARISI ──────────────────────
    #
    # 🔴 BU SINIF BİR DENETİM BULGUSUYLA DOĞDU (2026-08-13, hasım doğrulama).
    #
    # C8 ham nesri SAYIYOR ama "TR'de karşılığı var mı" diye BAKMIYOR.
    # Planın Y-03 kaleminin açıkça istediği denetim buydu ve hiç kurulmamıştı.
    # Ölçülen sonuç: C8'in işaretlediği literal'lerin YARIDAN FAZLASININ TR
    # tablosunda karşılığı yok — yani TR cihazda İngilizce basan yüzler,
    # kapıdan "sorun yok" damgasıyla geçiyordu.
    #
    # Ayrım neden önemli: `Text("Play")` gibi bir literal TR tablosunda ANAHTAR
    # olarak duruyorsa SwiftUI onu çevirir (cümle-anahtar; C4'ün konusu, borç
    # ama çalışır). Durmuyorsa çeviri YOKTUR ve ekran İngilizce basar.
    # C8 ikisini ayırmıyordu; C9 tam olarak ikincisini sayar.
    #
    # Cırcır, bloklayıcı değil — C8 ile aynı gerekçe: borç büyük, önce donar
    # sonra erir. Ama artık GÖRÜNÜR ve sayısı artarsa build kırılır.
    tr_keyset = set(tables.get('tr', {}).keys())
    # 🔴 UZUNLUK DIŞLAMASI KALDIRILDI (2026-08-17). Eskiden burada
    # `if len(lit) >= 56: continue` vardı: C8'in KIRPILMIŞ kaydından üyelik
    # kararı verilemediği için uzun literaller sessizce muaf tutuluyordu —
    # yani kapının kör noktası tam olarak EN KRİTİK metinlerdi.
    # Artık tam literal `c8_full`dan okunuyor; muafiyet YOK.
    for kayit, lit in c8_full:
        if lit not in tr_keyset:
            findings["C9"].append(kayit)

    # ── C5 TABANI — BİR MUTASYON BULDU (2026-09-07) ────────────────────
    #
    # KUSUR NEYDİ: `Onboarding` anahtarlamasının mutasyon sınavında bir TR
    # satırı SİLİNDİ. Rapor doğru şeyi yazdı — `⚠ C5 KÜME FARKI: 1` — ama
    # `--strict` ÇIKIŞ 0 VERDİ: yani bir çeviri tablodan sessizce düşebilir
    # ve hiçbir kapı durdurmaz. Tam olarak "söylenmeden kaybedilen" sınıfı.
    #
    # NİYE ŞİMDİ CIRCIR OLABİLİYOR: C5 bugün **0**. Başlıktaki "C3 ve C5
    # bilgilendiricidir: tarihsel borç büyüktür" notu C5 için ARTIK GEÇERLİ
    # DEĞİL — borç kapanmış, ama kapı kapanmamış. Sıfırdaki bir sınıfı
    # mandallamak bedava ve deliği kapatır (C9/C10 tam bu gerekçeyle
    # mandallı ve ikisi de 0).
    C5_BASELINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "c5_baseline.txt")
    c5_now = len(findings["C5"])
    c5_base = None
    if os.path.exists(C5_BASELINE):
        try:
            c5_base = int(open(C5_BASELINE, encoding="utf-8").read().strip().split()[0])
        except (ValueError, IndexError):
            c5_base = None
    if c5_base is None:
        c5_base = c5_now
        with open(C5_BASELINE, "w", encoding="utf-8") as f:
            f.write(f"{c5_now}\n# strings_doctor C5 tabanı — EN/TR KÜME FARKI.\n"
                    f"# Bir anahtar bir tabloda var, ötekinde YOK. Yani bir çeviri\n"
                    f"# sessizce düşmüş ya da hiç doğmamış demektir.\n"
                    f"# ARTAMAZ; bugün 0 ve 0 kalmalı.\n")

    c9_now = len(findings["C9"])
    C9_BASELINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "c9_baseline.txt")
    c9_base = None
    if os.path.exists(C9_BASELINE):
        try:
            c9_base = int(open(C9_BASELINE).read().strip().split()[0])
        except Exception:
            c9_base = None
    if c9_base is None:
        c9_base = c9_now
        with open(C9_BASELINE, "w", encoding="utf-8") as f:
            f.write(f"{c9_now}\n# strings_doctor C9 tabanı — TR karşılığı OLMAYAN ham nesir sayısı.\n"
                    f"# Bu sayı ARTAMAZ. Düşürmek serbest ve teşvik edilir.\n")

    # ── C10 GÖRÜNÜR PARAMETREDE ÇEVİRİSİZ NESİR — C8'İN KÖR NOKTASI ────
    #
    # 🔴 BU SINIF BİR ÖLÇÜM HATASIYLA DOĞDU (2026-08-16).
    #
    # StreakTutorialSheet'in TAMAMI ham İngilizceydi: 34 dize, sıfır çeviri.
    # Anahtarlandığında C8 yalnız **3** düştü. Sebep: C8 `Text("...")` arıyor,
    # ama o 34 dizenin 31'i tuple/dizi içinde taşınıp `Text(String)`e
    # gidiyordu. Yani ekranda İngilizce basan bir sayfa, kapıdan "sorun yok"
    # damgasıyla geçti — üstelik C9 da 0 diyordu.
    #
    # Ders: kapı, metnin NEREDE YAZILDIĞINA değil NEREYE GİTTİĞİNE bakmalı.
    # C10 bunu görünür-parametre adlarından türetir (title/label/body/hint/
    # bullets/message/…): bu adlarla taşınan çok kelimeli bir literal, ekrana
    # gitmek üzere yazılmıştır.
    #
    # ÜÇ YANLIŞ POZİTİF SINIFI BİLEREK DIŞARIDA (gürültülü kapı, kapı
    # olmamaktan kötüdür — C8'in kendi dersi):
    #   1. `tr.lproj`de anahtar olarak duran literal → ÇEVRİLİ; o C4'ün işi
    #      (cümle-anahtar borcu), C10'un değil.
    #   2. Literalin kendisi Türkçe → EN+TR fallback çiftinin TR yarısı
    #      (Disclaimer deseni), eksik değil.
    #   3. Dosya KENDİ TR tablosunu taşıyor (`isTR` dalı + yoğun Türkçe) →
    #      CoachmarkEngine sınıfı; çeviri .strings'te değil Swift sözlüğünde
    #      yaşıyor ve lock-step'i planın ALTIN EMSALİ. Ceza kesilmez.
    #
    # Cırcır, bloklayıcı değil (C8/C9 ile aynı gerekçe).
    DISPLAY_ARG = (r'(?:title|label|subtitle|message|text|body|hint|caption'
                   r'|placeholder|description|desc|cta|bullets|actionTitle'
                   r'|prompt|header|footer'
                   # `detail` KÖR NOKTAYDI (2026-08-16): GraphicsSettingsView'ın
                   # yedi efekt satırı `detail:` ile taşınıyordu — hepsi ekranda,
                   # hiçbiri sayaçta. Kapı, metnin NEREYE GİTTİĞİNE bakar.
                   r'|detail|detailText|body2|sub|note'
                   # 🔴 SON-EK KURALI (2026-08-17): ad ad saymak BAYATLAR —
                   # `detail` 2026-08-16'da tam böyle bulundu, ve bu turda
                   # ONBİR kalem daha aynı kör noktada çıktı (`chanceNote` ·
                   # `extrasNote` · `headerLabel` · `ctaLabel`). Beyaz liste
                   # her yeni parametre adında yeniden delinir; SON-EK kuralı
                   # sınıfı kapatır: `*Note` / `*Label` / `*Line` / `*Blurb` /
                   # `*Copy` ile taşınan çok kelimeli literal EKRANA gider.
                   # ÖLÇÜLDÜ: C12 değişmedi (5→5) → yan etki YOK.
                   r'|[a-zA-Z]*(?:Note|Label|Line|Blurb|Copy))')
    # 🔴 KAÇIŞ KÖR NOKTASI (Blok 236, 2026-10-15): literal gövdesi `[^"\\]`
    # idi — İÇİNDE TEK BİR `\` OLAN dize hiç eşleşmiyordu. Satır sonu `\n`,
    # kesme `\'` ve tırnak `\"` taşıyan EN cümleler kapıdan "0" damgasıyla
    # geçti. NASIL GÖRÜNÜYORDU: ProSearchView:135 `description: "This will
    # remove your listing from the market.\n You can't undo this action."`
    # TR cihazda İngilizce basıyordu, C10 0 diyordu (Blok 218 gözle buldu).
    # Gövde artık kaçışları da yürür (`\\.`). Enterpolasyon `\(` BİLEREK
    # dışarıda: o sınıf C11/C13'ün (ölçüldü: içeri alınca 6 telemetri/sayı
    # gürültüsü geliyordu — `message: "funnel \(…)"`, `"\(…) Gold"`).
    C10_LIT = r'"((?:[^"\\]|\\.){6,})"'
    C10_PARAM = re.compile(rf'\b{DISPLAY_ARG}\s*:\s*' + C10_LIT)
    C10_TUPLE = re.compile(r'\(\s*"(?:[^"\\]|\\.){1,3}"\s*,\s*' + C10_LIT + r'\s*\)')
    C10_SKIP = re.compile(r'AppLocale\.t\(|LocalizedStringKey\(|NSLocalizedString\('
                          r'|verbatim:|logger\.|print\(|Analytics|track\('
                          # `@available(…, message: "…")` derleyici uyarısıdır,
                          # oyuncu okumaz (K6 · I-K6-9 deprecated imzaları).
                          r'|@available\(')
    C10_SARILI = re.compile(rf'\b{DISPLAY_ARG}\s*:\s*$')
    TR_CHARS = re.compile(r'[çğıöşüÇĞİÖŞÜ]')
    for path in swift_sources():
        rel = os.path.relpath(path, ROOT)
        with open(path, encoding="utf-8") as f:
            src = f.read()
        kendi_tr = ("isTR" in src or "isTurkish" in src) and len(TR_CHARS.findall(src)) > 40
        if kendi_tr:
            continue
        satirlar = src.split("\n")
        gizli = gorunmez_satirlar(satirlar) | bloklu_K(satirlar)
        for i, line in enumerate(satirlar, 1):
            if i in gizli or kasitli_K(satirlar, i - 1):
                continue
            if line.lstrip().startswith("//") or C10_SKIP.search(line):
                continue
            # 🔴 ALT SATIR KÖR NOKTASI (Blok 236): `text:` satır sonunda, literal
            # BİR ALT satırda (swift-format sarması) — desen tek satıra bakıyordu.
            # Ölçüldü: 4 site; LeverageWarningSheet:51 TR'siz (yeni bulgu),
            # Trade:185 + Friends:373 + Leverage:47 TR tablosunda anahtar (C4
            # borcu, C10 değil — kural 1). Parametre satırı alt
            # satıra eklenir; bulgu literalin satırına yazılır.
            onceki = satirlar[i - 2] if i >= 2 else ""
            if C10_SARILI.search(onceki) and not onceki.lstrip().startswith("//"):
                line = onceki.strip() + " " + line.strip()
            for rx in (C10_PARAM, C10_TUPLE):
                hit = False
                for m in rx.finditer(line):
                    lit = m.group(1)
                    if "\\(" in lit:
                        continue
                    if " " not in lit.replace("\\n", " ").replace("\\t", " "):
                        continue
                    if not re.search(r"[A-Za-zÇĞİÖŞÜçğıöşü]{3,}", lit):
                        continue
                    if TR_CHARS.search(lit) or lit in tr_keys:
                        continue
                    findings["C10"].append(f'{rel}:{i} "{lit[:56]}"')
                    hit = True
                    break
                if hit:
                    break

    # ── C10 GENİŞLEMESİ — CÜMLE-ANAHTAR YOLU (sk-dil-3, 2026-10-01) ───────
    #
    # 🔴 KÖR NOKTA NEYDİ: yukarıdaki dışlama 1 ("`tr.lproj`de anahtar olarak
    # duran literal → ÇEVRİLİ; C4'ün işi") C4'ün SAYISINI doğru bırakıyordu
    # ama YOLUNU göstermiyordu. sk-dil-2 C8'i 90 → 0 indirdiğinde 23
    # cümle-anahtar SİLİNEMEDİ: aynı literal `Button("OK")`, `title: "Delete
    # Account"`, `.alert("Barbell Strategy")`, `Text(x ?? "Select Pair")`
    # yollarıyla hâlâ ekrana gidiyordu ve hiçbir sınıf bunu SAYMIYORDU. Ölçüm
    # (bu dal): aynı sınıf 23 değil **118 yer / 94 cümle-anahtar** — ve
    # bunların bir kısmı çevrili bile değildi: `Text(String)` çizen bileşen
    # (`ActivitySectionLabel` · `TabItem` · `HoloFrame` · `costColumn` …)
    # cümle-anahtarı tabloya HİÇ sormaz, TR'de İngilizce basar.
    #
    # KURAL: görünür bir KONUMDA (görünür parametre · `Button/TextField/…`
    # kurucusu · `.alert/.navigationTitle/.accessibilityLabel` niteleyicisi ·
    # sayfa başlığı · `Text(… ? "a" : "b")` / `Text(x ?? "a")` dalı) duran
    # literal bir CÜMLE-ANAHTARSA (TR tablosunda nokta-anahtar olmayan
    # anahtar) bulgudur — kelime/uzunluk eşiği YOK: anahtarın tabloda durması
    # literalin ekran metni olduğunun kanıtıdır. Çare `AppLocale.t("nokta.anahtar")`.
    #
    # GEREKÇELİ İKİ KİMLİK (ölçüldü; ekran metni DEĞİL, eşleşme anahtarı):
    #   · `CollapsibleMenuSection(title:)` — başlık bölüm KİMLİĞİDİR
    #     (`initialSection == "Daily"`), ekrana `buyukHarf(.kod)` ile türeyen
    #     ayrı anahtar ("DAILY") gider.
    #   · `pageTitle = "…"` değeri `ChainNesting.surface` tablosunda (büyük
    #     harfle) duruyorsa zincir eşleşme anahtarıdır; ekrana ASCII zincir
    #     notasyonu gider. Tablo HeaderView.swift'ten OKUNUR (elle yazılmaz):
    #     okunamazsa VAKUM.
    # Kendi TR sözlüğünü taşıyan dosya (CoachmarkEngine) C10 ile aynı ölçütle muaf.
    c4_kumesi = {k for k in tr_keys if not DOT_KEY.match(k)}
    C10K_LIT = r'"((?:[^"\\]|\\.)+)"'
    # Her tür bir KONUM öneki + literal. Önek ayrı tutulur: vakum, argümanı
    # literal OLMAYAN konumları da sayar (düzeltilen yer `AppLocale.t(…)`
    # taşır; literal nüfusu düştükçe "tarayıcı kör" sanılmasın).
    C10K_ONEKLER = (
        ("parametre", rf'\b{DISPLAY_ARG}\s*:\s*'),
        ("demet", r'\(\s*"[^"\\]{1,3}"\s*,\s*'),
        ("kurucu", r'(?<![\w.])(?:Button|Label|Toggle|TextField|SecureField'
                   r'|Link|Menu|Section|Picker|Stepper)\(\s*'),
        ("niteleyici", r'\.(?:navigationTitle|alert|confirmationDialog|help'
                       r'|accessibilityLabel|accessibilityHint|accessibilityValue)\(\s*'),
        ("sayfa-basligi", r'(?:\bpageTitle\s*=\s*|\.pageTitle\(\s*)'),
    )
    C10K_KALIPLAR = tuple((t, re.compile(o), re.compile(o + C10K_LIT)) for t, o in C10K_ONEKLER)
    C10K_SKIP = re.compile(r'logger\.|print\(|Analytics|track\(')
    C10K_KIMLIK_CAGRI = "CollapsibleMenuSection("
    # Bir SORGUNUN argümanı olan literal konum değildir: anahtar
    # (`AppLocale.t("k")`) ya da yedek değer (`SKPiyasaMetin.t("k", "BUY")`,
    # `value: "…"`). Ölçüldü: ilk yazımda yalnız hemen önceki öneke bakılıyordu
    # ve `SKLaunchDetayi`deki yedek "BUY"/"SELL" yanlış alarm verdi — kapanmamış
    # HER parantezin sahibine bakılır.
    C10K_SORGU = re.compile(r'(?:AppLocale\.t|LocalizedStringKey|\w+Metin\.t|NSLocalizedString)\s*$')

    def c10k_sorguda(onek):
        acik, tirnak, j = [], False, 0
        while j < len(onek):
            ch = onek[j]
            if tirnak:
                if ch == "\\":
                    j += 2
                    continue
                if ch == '"':
                    tirnak = False
            elif ch == '"':
                tirnak = True
            elif ch == "(":
                acik.append(j)
            elif ch == ")" and acik:
                acik.pop()
            j += 1
        if re.search(r'value:\s*$', onek):
            return True
        return any(C10K_SORGU.search(onek[:k]) for k in acik)
    zincir_anahtarlari = set()
    _hv = os.path.join(SRC, "NewComponents", "Activity", "HeaderView.swift")
    if os.path.exists(_hv):
        _hsrc = open(_hv, encoding="utf-8").read()
        _i = _hsrc.find("static func surface(for")
        _g = _hsrc[_i:_hsrc.find("default:", _i)] if _i >= 0 else ""
        for _c in re.finditer(r'\bcase\s+((?:"[^"]+"\s*,?\s*)+):', _g):
            zincir_anahtarlari |= set(re.findall(r'"([^"]+)"', _c.group(1)))
    c10k_nufus = defaultdict(int)
    for path in swift_sources():
        rel = os.path.relpath(path, ROOT)
        with open(path, encoding="utf-8") as f:
            src = f.read()
        if ("isTR" in src or "isTurkish" in src) and len(TR_CHARS.findall(src)) > 40:
            continue
        ham = src.split("\n")
        maskeli = yorum_maskele(src)
        satirlar = maskeli.split("\n")
        gizli = gorunmez_satirlar(ham) | bloklu_K(ham)
        adaylar = []   # (satır, tür, literal)
        for i, line in enumerate(satirlar, 1):
            if i in gizli or kasitli_K(ham, i - 1) or C10K_SKIP.search(line):
                continue
            for tur, onek, rx in C10K_KALIPLAR:
                c10k_nufus[tur] += len(onek.findall(line))
                for m in rx.finditer(line):
                    if tur == "parametre" and any(
                            C10K_KIMLIK_CAGRI in satirlar[j] for j in range(max(0, i - 3), i)):
                        continue
                    if tur == "sayfa-basligi" and m.group(1).upper() in zincir_anahtarlari:
                        continue
                    adaylar.append((i, tur, m.group(1)))
        # `Text(` dalları dosya geneli + parantez dengeli (çok satırlı dal kaçmasın)
        satir_basi = [0]
        for line in satirlar:
            satir_basi.append(satir_basi[-1] + len(line) + 1)
        for m in TEXT_CAGRI.finditer(maskeli):
            arg = dengeli_arg(maskeli, m.end())
            if not arg or "?" not in arg:
                continue
            c10k_nufus["text-dal"] += 1
            for lm in re.finditer(C10K_LIT, arg):
                if c10k_sorguda(arg[:lm.start()]):
                    continue
                i = bisect.bisect_right(satir_basi, m.end() + lm.start())
                if i in gizli or kasitli_K(ham, i - 1) or C10K_SKIP.search(satirlar[i - 1]):
                    continue
                adaylar.append((i, "text-dal", lm.group(1)))
        gorulen_c10k = set()
        for i, tur, lit in adaylar:
            if lit in c4_kumesi and (i, lit) not in gorulen_c10k:
                gorulen_c10k.add((i, lit))
                findings["C10"].append(f'{rel}:{i} [cümle-anahtar · {tur}] "{lit[:48]}"')
    # 🔴 VAKUM — iki ayrı iddia, ikisi de YAPISAL (günün borcuna bağlı değil):
    #   1. KONUM nüfusu (argüman biçiminden bağımsız) eşiğin altına düşerse
    #      önekler çürümüştür. Eşik = 2026-10-01 ölçümünün ~yarısı: C10K_NUFUS_OLCUM.
    #   2. SENTETİK ÇAPA — her tür, bilinen bir cümle-anahtar literalini
    #      YAKALAMALI. Literal yakalayıcı çürürse (önek sağlam, grup kırık)
    #      1. iddia yeşil kalırdı; çapa onu ayrıca sınar.
    C10K_NUFUS_OLCUM = "parametre 2918 · demet 23 · kurucu 142 · niteleyici 199 · sayfa-basligi 57 · text-dal 266 · zincir 12"
    C10K_ESIK = {"parametre": 1400, "demet": 10, "kurucu": 70, "niteleyici": 100,
                 "sayfa-basligi": 25, "text-dal": 130}
    c10k_vakum = [f"{t} konum nüfusu {c10k_nufus[t]} < {e} (ölçüm: {C10K_NUFUS_OLCUM})"
                  for t, e in C10K_ESIK.items() if c10k_nufus[t] < e]
    C10K_CAPA = {"parametre": 'title: "Delete Account",', "demet": '("·", "Delete Account")',
                 "kurucu": 'Button("Delete Account") {', "niteleyici": '.alert("Delete Account", isPresented: $x)',
                 "sayfa-basligi": 'router.pageTitle = "Delete Account"'}
    for t, _o, rx in C10K_KALIPLAR:
        m = rx.search(C10K_CAPA[t])
        if not m or m.group(1) != "Delete Account":
            c10k_vakum.append(f"sentetik çapa ({t}) yakalanmadı: {C10K_CAPA[t]!r}")
    _capa_td = 'Text(x ?? "Delete Account")'
    _a = dengeli_arg(_capa_td, len("Text("))
    if not _a or not [m for m in re.finditer(C10K_LIT, _a) if not c10k_sorguda(_a[:m.start()])]:
        c10k_vakum.append(f"sentetik çapa (text-dal) yakalanmadı: {_capa_td!r}")
    if len(zincir_anahtarlari) < 8:
        c10k_vakum.append(f"ChainNesting.surface tablosundan {len(zincir_anahtarlari)} "
                          "anahtar okundu (< 8) — sayfa başlığı kimlik ayrımı KÖR")
    if c10k_vakum:
        print("🔴 C10 VAKUM (cümle-anahtar yolu) — tarama ÇALIŞMADI:")
        for v in c10k_vakum:
            print(f"      {v}")
        print("      Boş sonuç 'cümle-anahtar ekrana gitmiyor' demek DEĞİLDİR.")
        return 2

    C10_BASELINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "c10_baseline.txt")
    c10_now = len(findings["C10"])
    c10_base = None
    if os.path.exists(C10_BASELINE):
        try:
            c10_base = int(open(C10_BASELINE).read().strip().split()[0])
        except (ValueError, IndexError):
            c10_base = None
    if c10_base is None:
        c10_base = c10_now
        with open(C10_BASELINE, "w", encoding="utf-8") as f:
            f.write(f"{c10_now}\n# strings_doctor C10 tabanı — görünür parametrede\n"
                    f"# TR karşılığı OLMAYAN nesir sayısı. ARTAMAZ; düşürmek teşvik edilir.\n")

    # ── C11 ENTERPOLASYONLU HAM NESİR — ÜÇÜNCÜ KÖR NOKTA ──────────────
    #
    # 🔴 BU SINIF DA BİR ÖLÇÜM HATASIYLA DOĞDU (2026-08-16, aynı gün).
    #
    # PurchaseScreen'den ~40 ham İngilizce dize sökülüp anahtarlandı ve
    # C8/C10 sayaçları **hiç kımıldamadı**. Sebep: o dizelerin çoğu
    # `Text("… \(x) …")` biçimindeydi. C8'in kalıbı `[^"\\]` backslash'i
    # dışlar, enterpolasyon `\(` backslash İÇERİR → hiç eşleşmez. C10 de
    # göremez, çünkü ortada `title:`/`label:` gibi bir parametre adı yok.
    #
    # Yani oyunun en canlı cümleleri — sayı, isim, fiyat taşıyan satırlar,
    # ki bunlar tam olarak oyuncuya BİR ŞEY SÖYLEYEN cümlelerdir — üç
    # sınıfın da altından geçiyordu.
    #
    # Kapsam: enterpolasyon DIŞINDAKİ metinde en az iki kelime ve en az bir
    # üç-harfli Latin kelime. `"\(a) / \(b)"` gibi saf birleştirmeler
    # nesir değildir, sayılmaz.
    INTERP = re.compile(r'(?<![\w.])Text\(\s*"((?:[^"\\]|\\\()*\\\((?:[^"\\]|\\\()*[^"]*)"\s*\)')
    # 🔴 DÖRDÜNCÜ KÖR NOKTA (2026-08-17): İÇ İÇE DİZE.
    #
    # Yukarıdaki kalıbın karakter sınıfı `"` görünce durur. Ama enterpolasyonun
    # İÇİNDE bir dize olabilir — `\(s.tierLabel ?? "top-tier")` gibi — ve o
    # iç tırnak kalıbı kırar. Ölçüldü: `LongShortSheet:480` HİÇBİR sınıfta
    # rapor edilmiyordu (grep = 0) ve o satır bir COMPLIANCE cümlesi taşıyor:
    # "… Simulated — virtual currency only."
    # Sekiz kalem bu boşluktaydı; ikisi gerçek nesir, kalanı enterpolasyonlu
    # etiket (C11'in kendi kelime eşiği onları zaten ayıklar).
    #
    # Çözüm: iç içe tırnağa İZİN VEREN ikinci bir kalıp; sonuç kümesi
    # birleştirilir ve (dosya, satır, literal) ile tekilleştirilir.
    INTERP_NESTED = re.compile(r'(?<![\w.])Text\(\s*"([^"]*\\\([^)]*"[^"]*"[^)]*\)[^"]*)"\s*\)')
    INTERP_SKIP = re.compile(r'AppLocale\.t\(|LocalizedStringKey\(|NSLocalizedString\('
                             r'|verbatim:|logger\.|print\('
                             # ÖLÇÜM ARACININ KENDİ OKUMASI ÇEVRİLMEZ (2026-08-17).
                             # `FpsCounterOverlay` bir GELİŞTİRİCİ HUD'udur
                             # (`FpsDebug.on` kapısı) ve "118 FPS · H 2.1" onun
                             # ölçüm çıktısıdır — oyuncu kopyası değil. Bir aletin
                             # kendi göstergesini çevirmek, ölçümü okunmaz yapar.
                             r'|tracker\.fps|FpsDebug|FPSCounter')
    for path in swift_sources():
        rel = os.path.relpath(path, ROOT)
        with open(path, encoding="utf-8") as f:
            satirlar = f.read().split("\n")
        gizli = gorunmez_satirlar(satirlar) | bloklu_K(satirlar)
        for i, line in enumerate(satirlar, 1):
                if i in gizli or line.lstrip().startswith("//") or INTERP_SKIP.search(line):
                    continue
                if kasitli_K(satirlar, i - 1):
                    continue
                gorulen_c11 = set()
                for m in list(INTERP.finditer(line)) + list(INTERP_NESTED.finditer(line)):
                    if m.group(1) in gorulen_c11:
                        continue
                    gorulen_c11.add(m.group(1))
                    lit = m.group(1)
                    kalan = interp_sil(lit).strip()   # dengeli silme — bkz. interp_sil
                    if len(kalan.split()) < 2:
                        continue
                    if not re.search(r"\b[A-Za-z]{3,}\b", kalan):
                        continue
                    findings["C11"].append(f'{rel}:{i} "{lit[:56]}"')

    C11_BASELINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "c11_baseline.txt")
    c11_now = len(findings["C11"])
    c11_base = None
    if os.path.exists(C11_BASELINE):
        try:
            c11_base = int(open(C11_BASELINE).read().strip().split()[0])
        except (ValueError, IndexError):
            c11_base = None
    if c11_base is None:
        c11_base = c11_now
        with open(C11_BASELINE, "w", encoding="utf-8") as f:
            f.write(f"{c11_now}\n# strings_doctor C11 tabanı — enterpolasyonlu ham nesir.\n"
                    f"# ARTAMAZ; düşürmek teşvik edilir.\n")

    # ── C4 TABANI — SAYILIYORDU AMA ÖLÇÜLMÜYORDU (2026-08-22) ──────────
    #
    # KUSUR NEYDİ: C4 bulguları en baştan toplanıyordu (`DOT_KEY` eşleşmeyen
    # her anahtar), ama sonuç YALNIZ jenerik döngüde `⚠ C4 CÜMLE-ANAHTAR: 760`
    # olarak basılıyordu. Karşılaştırılacak taban YOKTU → sayı yarın 780 olsa
    # da `--strict` exit 0 verirdi. Yani sınıfın hükmü iki yarımdır — "mevcut
    # borç tarihseldir" (raporlanır) ve "YENİSİ EKLENMEMELİDİR" (dosyanın en
    # üstündeki SINIFLAR bloğu bunu yazıyor) — ve ikinci yarısı ölçülmüyordu.
    # C8/C9/C10/C11/C12/C13'ün altısında da taban dosyası vardı; C4'ünki yoktu.
    #
    # ÇÖZÜM NEDEN BU: yeni bir kalıp/eşik icat edilmedi — sınıf zaten doğru
    # sayıyordu. Eksik olan tek şey CIRCIRDI, o yüzden C11 bloğunun birebir
    # emsali kuruldu (aynı dosya biçimi, aynı üç dal, aynı mesaj sözlüğü).
    # Böylece C4 raporu jenerik döngüden çıkar ve kendi cırcır satırına geçer.
    C4_BASELINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "c4_baseline.txt")
    c4_now = len(findings["C4"])
    c4_base = None
    if os.path.exists(C4_BASELINE):
        try:
            c4_base = int(open(C4_BASELINE, encoding="utf-8").read().strip().split()[0])
        except (ValueError, IndexError):
            c4_base = None
    if c4_base is None:
        c4_base = c4_now
        with open(C4_BASELINE, "w", encoding="utf-8") as f:
            f.write(f"{c4_now}\n# strings_doctor C4 tabanı — cümle-anahtar sayısı.\n"
                    f"# ARTAMAZ; düşürmek teşvik edilir.\n")

    # ── C20 TABANI — C4'ün birebir emsali (yeni eşik/kalıp İCAT EDİLMEDİ) ──
    C20_BASELINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "c20_baseline.txt")
    c20_now = len(findings["C20"])
    c20_base = None
    if os.path.exists(C20_BASELINE):
        try:
            c20_base = int(open(C20_BASELINE, encoding="utf-8").read().strip().split()[0])
        except (ValueError, IndexError):
            c20_base = None
    if c20_base is None:
        c20_base = c20_now
        with open(C20_BASELINE, "w", encoding="utf-8") as f:
            f.write(f"{c20_now}\n# strings_doctor C20 tabanı — YETİM cümle-anahtar.\n"
                    f"# Tabloda var, Swift'te HİÇ çağrılmıyor. C3 bunlara bakmaz\n"
                    f"# (DOT_KEY kalıbı tutmuyor) — bu sınıf tam o kör noktadır.\n"
                    f"# ARTAMAZ; düşürmek teşvik edilir.\n")

    # ── C12 `return "cümle"` — DÖRDÜNCÜ KÖR NOKTA ──────────────────────
    #
    # Highway Pass turunda (2026-08-16) ~50 dize söküldü, C11 KIMILDAMADI:
    # o dosyanın nesri `Text("…")` içinde değil, `-> String` dönen yardımcı
    # fonksiyonların `return`ünde yaşıyordu. Metin ekrana bir DEĞİŞKEN
    # üzerinden gidiyor; kapı değişkeni izleyemez ama DOĞDUĞU yeri görebilir.
    #
    # EŞİK NEDEN 4 KELİME: ham `return "…"` 172 aday verir ve çoğu KANONİK
    # ADdır ("Laser Focus Again", "STILL HAND", "the Stormborn") — yani
    # DOĞRU olan şeyler; onlara ceza kesmek bozmaya çağrı olurdu. Kanonik ad
    # 1-3 kelimedir, CÜMLE 4+. Eşik ölçümle seçildi: 2→172, 3→108, 4→79,
    # 5→66; 4'te örneklerin tamamı gerçek nesir çıktı (Forge hata metinleri:
    # "Not enough Gold — buy a Gold pack…").
    # "Gürültülü bir kapı, kapı olmamaktan kötüdür" — C8'in kendi dersi.
    C12_RE = re.compile(r'return\s+"((?:[^"\\]|\\\()*)"')
    C12_SKIP = re.compile(r'AppLocale\.t\(|LocalizedStringKey\(|NSLocalizedString\('
                          r'|logger\.|print\(')
    TR_CHARS12 = re.compile(r'[çğıöşüÇĞİÖŞÜ]')
    for path in swift_sources():
        rel = os.path.relpath(path, ROOT)
        with open(path, encoding="utf-8") as f:
            satirlar = f.read().split("\n")
        gizli = gorunmez_satirlar(satirlar) | bloklu_K(satirlar)
        for i, line in enumerate(satirlar, 1):
                if i in gizli or line.lstrip().startswith("//") or C12_SKIP.search(line):
                    continue
                if kasitli_K(satirlar, i - 1):
                    continue
                for m in C12_RE.finditer(line):
                    lit = m.group(1)
                    if TR_CHARS12.search(lit):
                        continue
                    kalan = interp_sil(lit).strip()   # dengeli silme — bkz. interp_sil
                    if len(kalan.split()) < 4:
                        continue
                    if not re.search(r"\b[A-Za-z]{3,}\b", kalan):
                        continue
                    findings["C12"].append(f'{rel}:{i} "{lit[:56]}"')

    C12_BASELINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "c12_baseline.txt")
    # ── C13 ARGÜMAN/ATAMA POZİSYONUNDA ENTERPOLASYONLU NESİR ───────────
    #
    # 🔴 DÖRDÜNCÜ KÖR NOKTA — VE ÖNCEKİ ÜÇÜNÜN ARASINDAKİ BOŞLUK (2026-08-17).
    #
    # C11 yalnız `Text("… \(x) …")` biçimini görür (literal, Text içinde).
    # C12 yalnız `return "… \(x) …"` biçimini görür (döndürülen).
    # Ama enterpolasyonlu nesir ÜÇÜNCÜ bir pozisyonda da yaşar: bir
    # fonksiyona ARGÜMAN olarak, bir değişkene ATANARAK, ya da bir TERNARY
    # dalında. O pozisyonda ne `Text("` var ne `return ` — üç sınıfın da
    # altından geçer.
    #
    # NASIL BULUNDU: `MarketProvenanceLine:174` (`let stamp = ternary ?
    # "KEYBOARD \(rung) RAISED" : …`) C12 listesinde YOKTU ama komşusu :175
    # vardı. Tek satır farkı bir POZİSYON farkıydı. Tarandı ve 16 kalem çıktı;
    # içlerinde bir COMPLIANCE cümlesi ("Simulated — virtual currency only.")
    # ve 19/14 kelimelik iki ticaret açıklaması var.
    #
    # EŞİK NEDEN ≥6 KELİME (ölçüldü, tahmin değil):
    #   ≥5 → 23 isabet ama gürültü giriyor (idempotency anahtarları, HUD
    #        parçaları, debug print'leri)
    #   ≥6 → 16 isabet, örneklerin tamamı oyuncu metni
    #   ≥8 →  6 isabet: GERÇEK kalemler düşüyor (toast'lar, order satırları)
    # "Gürültülü bir kapı, kapı olmamaktan kötüdür" (C8'in kendi dersi) —
    # eşik o yüzden ölçümle seçildi.
    #
    # POZİSYON AYRIMI: aynı satırda `Text("` varsa C11'in, satır `return `
    # ile başlıyorsa C12'nin işidir → ÇİFTE SAYIM YOK.
    C13_LIT = re.compile(r'"((?:[^"\\]|\\\()*\\\([^"]*)"')
    C13_SKIP = re.compile(r'AppLocale\.t\(|LocalizedStringKey\(|NSLocalizedString\('
                          r'|verbatim:|logger\.|print\(|Analytics|track\(|http|URL\('
                          r'|idempotency|idempotencyKey'
                          # HASSASİYET (2026-08-17): `logger.` yetmiyordu —
                          # `IAPManager` kendi kanalını `iapLog.error/.info`
                          # diye adlandırıyor ve ÜÇ geliştirici log satırı
                          # oyuncu metni sayılıyordu. Kalıp isim yerine BİÇİM
                          # yakalar: `<bir şey>Log.` / `<bir şey>Logger.`
                          r'|\w*[Ll]og(?:ger)?\.')
    for path in swift_sources():
        rel = os.path.relpath(path, ROOT)
        with open(path, encoding="utf-8") as f:
            src = f.read()
        if ("isTR" in src or "isTurkish" in src) and len(TR_CHARS.findall(src)) > 40:
            continue
        satirlar = src.split("\n")
        gizli = gorunmez_satirlar(satirlar) | bloklu_K(satirlar)
        for i, line in enumerate(satirlar, 1):
            if i in gizli or kasitli_K(satirlar, i - 1):
                continue
            st = line.lstrip()
            if st.startswith("//") or st.startswith("*") or st.startswith("///"):
                continue
            if C13_SKIP.search(line):
                continue
            if 'Text("' in line or st.startswith("return "):
                continue                      # C11 / C12 alanı — çifte sayım yok
            for m in C13_LIT.finditer(line):
                lit = m.group(1)
                duz = interp_sil(lit, " ")        # dengeli silme — bkz. interp_sil
                kelime = re.findall(r"[A-Za-z]{3,}", duz)
                if len(kelime) < 6:
                    continue
                if TR_CHARS.search(duz):
                    continue                  # zaten TR
                findings["C13"].append(f'{rel}:{i} "{lit[:56]}"')

    # ── C14 Text(<MODEL ÜYE ERİŞİMİ>) — BEŞİNCİ KÖR NOKTA ──────────────
    #
    # 🔴 KUSUR NEYDİ: dil hattının BÜTÜN kapıları bir LİTERAL ya da bir
    # ENTERPOLASYON arıyor. C8'in deseni `Text\(\s*"([^"\\]{6,})"\s*\)`
    # (literal), C11/C13'ünki `\\(` (enterpolasyon). Hiçbiri
    # `Text(item.displayName)` biçimini GÖRMEZ — orada ne tırnak vardır ne
    # `\(`. Yani model/sunucu metni `Text(` içine ÇIPLAK giriyor ve dil
    # hattının hiçbir sayacı ona dokunmuyor.
    # NASIL GÖRÜNÜYOR: TR cihazda `item.displayName` sunucudan geldiği gibi
    # İngilizce basar. Katalogda ne anahtarı vardır, ne de eksikliği
    # raporlanır — C5 "KÜME FARKI: 0", C9 "ÇEVİRİSİZ: 0" der ve kapı yeşil
    # geçer. Sessiz, çünkü SAYILMIYOR.
    #
    # ⚠ HAM SAYI YANILTIR — sınıf DOĞMADAN ÖNCE ölçüldü (2026-08-22):
    #     Text( çağrısı, argümanı LİTERAL DEĞİL .............. 1434
    #       (i)   `verbatim:` ................................   28  MEŞRU
    #       (ii)  yerel çağrı · biçimlendirici · çıplak param . 1231  MEŞRU
    #       (iii) MODEL ÜYE ERİŞİMİ ..........................  175  ← C14
    # Ham 1434'ü tabana çakmak nöbeti İLK GÜNDEN anlamsız yapardı: 1231'i
    # zaten `AppLocale.t(…)`, `String(format:…)` ya da çağıranın localize
    # ettiği bir bileşen parametresidir. (iii) kasten DAR tutuldu ve sınırı
    # ölçüm çizdi: `a.b` / `a?.b.c` biçimi — yani bir MODELİN alanı.
    # `Text(title)` gibi çıplak parametre (ii)'dedir çünkü içeriğinden
    # ÇAĞIRAN sorumludur; onu ihlal saymak 566 kalemlik bir gürültü üretirdi
    # ve "gürültülü bir kapı, kapı olmamaktan kötüdür" (C8'in kendi dersi).
    #
    # ÜÇ KOVA DA HER KOŞUDA BASILIR — rapor süsü değil: sınıflandırma bir
    # daha ELLE yapılmasın diye. Elle yapılan hiçbir şey her turda yapılmaz
    # (mandalın kendi dersi, yukarıda).
    #
    # 🔴 `.swiftlint.yml` + `no_raw_text_string` YOLU REDDEDİLDİ — DÖRT ÖLÇÜM.
    # (Plan adımı onu istiyordu; karar tahminle değil ölçümle verildi,
    #  2026-08-22. Bir daha önerilmesin diye gerekçe BURAYA yazılıyor.)
    #
    #  1. ARAÇ YOK. `which swiftlint` → bulunamadı; `/opt/homebrew/bin` ve
    #     `/usr/local/bin` boş; `xcrun --find swiftlint` hata. Kural doğduğu
    #     gün KOŞMAZ — ve koşmayan bir kapı, olmayan kapıyla aynı şekle
    #     sahiptir. Üstelik kapı VARMIŞ hissi verir: vakum başarısının tam
    #     tarifi. Kurmak da çözüm değil (bkz. 4).
    #  2. İKİZ OLURDU. `Text\("` deseni bu dosyanın `PROSE` desenini AYNEN
    #     tekrar eder, ama BAŞKA bir eşikle: ham `Text("` 488 isabet (28'i
    #     `verbatim:`) ↔ C8'in NESİR süzgecinden geçen 131. İki dedektör, iki
    #     sayı, iki gerçek — "dört kopya kaçınılmaz olarak dört farklı
    #     gerçeğe ayrışır". Ve ayrışınca hangisinin borç olduğu okunamaz.
    #  3. "DOĞUŞTA ENGELLEME" KANALI ZATEN AÇILDI. Plan adımının dayandığı
    #     "commit anında koşum YOK" öncülü BAYAT: `.git/hooks/pre-push` bugün
    #     `tools/hooks/pre-push`e symlink ve `tools/nobetler.sh`i koşuyor;
    #     koşucu da `sys.exit(main())` taşıyan her nöbeti diskten keşfedip
    #     `--strict` ile çağırıyor — bu dosya dahil. Yani C14 elle çağrılmayı
    #     beklemez, PUSH'U REDDEDER. İkinci bir kanal eklemek engellemeyi
    #     artırmaz, yalnız ikinci bir bakım yükü doğurur.
    #  4. Bu dosyanın `PROSE` bloğu aynı kararı zaten kayda geçirmişti:
    #     "swiftlint bu makinede kurulu DEĞİL ve yeni bağımlılık MONEY IN
    #     kuralına aykırı. Aynı kapı burada sıfır bağımlılıkla kuruluyor."
    # C14, o kapının EKSİK YARISIDIR — ikinci bir kopyası değil: C8 literali
    # sayar, C14 literal OLMAYANI. Örtüşmezler, tamamlarlar.
    #
    # ÇIKIŞ YOLU: ihlal `Text(verbatim: item.name)` yapılarak kapatılır —
    # "bu bir VERİDİR, çevrilecek nesir değildir" beyanı KODA yazılır.
    # `[K]` mührü gibi greplenebilir ve tarihlidir: susturma değil, KARAR.
    C14_YEREL = re.compile(r'AppLocale\.t\(|LocalizedStringKey\(|NSLocalizedString\('
                           r'|String\(localized:')
    # (ii)'nin ikinci yarısı: sayı/para/tarih ÜRETEN her imza. Rakam ya da `%`
    # taşıyan bir ifade zaten biçimlendirmedir; ayrı bir liste tutmaya gerek yok.
    C14_BICIM = re.compile(r'String\(format:|formatted|formatTo|P1XSymbol\.mark\('
                           r'|\.rounded\(|\bInt\(|\bDouble\(|\bFloat\(|\bString\('
                           r'|\babs\(|\bmax\(|\bmin\(|Formatter|\bDate\('
                           r'|\.timeString|[0-9]|%')
    # (iii)'ün sınırı: bir MODELİN alanına erişim. Sondaki kozmetik çağrılar
    # (`.uppercased()`) ihlali kapatmaz — büyük harfe çevrilmiş model metni de
    # çevrilmemiş model metnidir.
    C14_UYE = re.compile(r'^[A-Za-z_]\w*(?:\??\.[A-Za-z_]\w*)+'
                         r'(?:\.(?:uppercased|lowercased|capitalized)\(\)|\.buyukHarf\(\.\w+\))?$')
    c14_ham = c14_i = c14_ii = 0
    for path in swift_sources():
        rel = os.path.relpath(path, ROOT)
        with open(path, encoding="utf-8") as f:
            ham_src = f.read()
        # ERKEN ÇIKIŞ — ölçülmüş bir bütçe kararı, kestirme değil.
        # `yorum_maskele` karakter karakter yürür: 5 MB Swift üzerinde 0,46s.
        # Pre-push kancası 30s bütçeyle koşuyor ve kendi notu şunu söylüyor:
        # "yavaş kapı, atlanan kapıya dönüşür" — yani maliyet bir konfor
        # meselesi değil, kapının HAYATTA KALMA meselesidir.
        # GÜVENLİ: maskeleme yalnız karakterleri BOŞLUKLA değiştirir, asla
        # yeni metin üretmez; ham metinde `Text(` yoksa maskelenmişte de olamaz.
        if "Text(" not in ham_src:
            continue
        satirlar = ham_src.split("\n")            # mühür/preview taraması HAM metni okur
        gizli = gorunmez_satirlar(satirlar) | bloklu_K(satirlar)
        src = yorum_maskele(ham_src)              # tarama YORUMSUZ metni okur
        offs, acc = [], 0
        for l in satirlar:
            offs.append(acc)
            acc += len(l) + 1
        for m in TEXT_CAGRI.finditer(src):
            i = bisect.bisect_right(offs, m.start())          # 1-tabanlı satır no
            if i in gizli or kasitli_K(satirlar, i - 1):
                continue
            arg = dengeli_arg(src, m.end())
            if arg is None:
                continue                          # kapanmayan parantez → Swift derlemez
            a = " ".join(arg.split())
            if a.startswith('"'):
                continue                          # C8/C11'in alanı — ÇİFTE SAYIM YOK
            c14_ham += 1
            if a.startswith("verbatim:"):
                c14_i += 1
            elif C14_YEREL.search(a) or C14_BICIM.search(a) or not C14_UYE.match(a):
                c14_ii += 1
            else:
                findings["C14"].append(f'{rel}:{i} Text({a[:56]})')

    c14_now = len(findings["C14"])
    # 🔴 VAKUM KORUMASI — ÇAPASI GÜNÜN DURUMU DEĞİL, SAYIM TUTARLILIĞI.
    # Bu deponun 1 numaralı dersi: "aracın BAŞARISIZLIĞI başarısıyla aynı
    # şekle sahip olabilir." Tarayıcı bozulursa (kök yolu kayar, regex
    # çürür, dengeli çıkarım erken kapanır) sonuç BOŞ LİSTE olur ve boş
    # liste "temiz" gibi görünür. İki iddia bunu imkânsız kılar:
    #   1. üç kova toplamı 0  → hiçbir Text( görülmedi; ÖLÇÜM YAPILAMADI
    #   2. toplam ≠ ham kapsam → bir isabet hiçbir kovaya düşmedi; KAÇAK var
    # İkisi de sentetik değil YAPISALDIR: dedektörün ÇALIŞTIĞINI kanıtlar,
    # bugünkü sayının ne olduğunu değil. `--strict` beklemeden exit 2 —
    # ölçülememek bir borç değil, bir ARIZADIR (yüzey haritası ile aynı ilke).
    c14_toplam = c14_i + c14_ii + c14_now
    if c14_toplam == 0:
        print("🔴 C14 VAKUM — hiçbir `Text(` çağrısı görülemedi; tarama ÇALIŞMADI.")
        print(f"      kök: {SRC}")
        print("      Boş sonuç 'ham model metni YOK' demek DEĞİLDİR.")
        return 2
    if c14_toplam != c14_ham:
        print(f"🔴 C14 KAÇAK — ham kapsam {c14_ham}, kovalara düşen {c14_toplam}.")
        print("      Sınıflandırıcı bir isabeti sessizce yuttu; sayı güvenilmez.")
        return 2

    C14_BASELINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "c14_baseline.txt")
    c14_base = None
    if os.path.exists(C14_BASELINE):
        for l in open(C14_BASELINE, encoding="utf-8"):
            l = l.strip()
            if l.isdigit():
                c14_base = int(l)
                break
    if c14_base is None:
        # Taban ERKEN tohumlanır (C8/C12 gibi, C13 gibi geç değil): mandal
        # `# ulasilabilir:` satırını ancak taban VARSA doğurabiliyor; geç
        # tohumlama ulaşılabilir izlemeyi bir tur geciktirirdi.
        with open(C14_BASELINE, "w", encoding="utf-8") as f:
            f.write(
                "%d\n"
                "# strings_doctor C14 tabanı — Text(<MODEL ÜYE ERİŞİMİ>) sayısı.\n"
                "# KAPSAM: argümanı literal OLMAYAN Text( çağrıları arasında,\n"
                "# bir modelin alanına çıplak erişenler (`item.name`,\n"
                "# `cat.displayName`). `verbatim:`, yerelleştirilmiş çağrı,\n"
                "# biçimlendirici ve çıplak bileşen parametresi KAPSAM DIŞI.\n"
                "# ARTAMAZ. Düşürme yolu: `Text(verbatim: x.name)` — yani\n"
                "# \"bu veri, çevrilecek nesir değil\" beyanını koda yaz.\n"
                "# hedef: %d · tarih: 2026-12-31\n" % (c14_now, int(c14_now * 0.8)))
        c14_base = c14_now

    # ── C19 ÇOĞUL-KAÇAK ────────────────────────────────────────────────
    # Sınıfın gerekçesi ve KAPSAM DIŞI kararları `cogul_ciftleri` başlığında.
    # VAKUM ÖNCE KOŞAR: ölçemeyen alet yeşil geçemez.
    c19_ok, c19_mesaj = c19_oz_sinama()
    if not c19_ok:
        print("🔴 C19 VAKUM SINAMASI DÜŞTÜ — çoğul dedektörü ÖLÇMÜYOR.")
        print(f"      {c19_mesaj}")
        print("      Bu hâlde '0 çoğul kaçağı' bir ölçüm değil, aletin sessizliğidir.")
        return 2
    findings["C19"] = cogul_ciftleri(tables["en"], tables["tr"])
    sd_yollar, _sd_kumeler, sd_hatalar = stringsdict_envanteri()
    c19_now = len(findings["C19"])
    C19_BASELINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "c19_baseline.txt")
    c19_base = None
    if os.path.exists(C19_BASELINE):
        for l in open(C19_BASELINE, encoding="utf-8"):
            l = l.strip()
            if l.isdigit():
                c19_base = int(l)
                break
    if c19_base is None:
        c19_base = c19_now
        with open(C19_BASELINE, "w", encoding="utf-8") as f:
            f.write("%d\n"
                    "# strings_doctor C19 tabanı — elle dallanmış çoğul anahtar çifti.\n"
                    "# ARTAMAZ. Düşürme yolu: çifti `.stringsdict` kaydına taşı.\n"
                    "# hedef: 0 · tarih: 2026-12-31\n" % c19_now)

    c13_now = len(findings["C13"])
    C13_BASELINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "c13_baseline.txt")
    c13_base = None
    if os.path.exists(C13_BASELINE):
        for l in open(C13_BASELINE, encoding="utf-8"):
            l = l.strip()
            if l.isdigit():
                c13_base = int(l)
                break

    c12_now = len(findings["C12"])
    c12_base = None
    if os.path.exists(C12_BASELINE):
        try:
            c12_base = int(open(C12_BASELINE).read().strip().split()[0])
        except (ValueError, IndexError):
            c12_base = None
    if c12_base is None:
        c12_base = c12_now
        with open(C12_BASELINE, "w", encoding="utf-8") as f:
            f.write("%d\n# strings_doctor C12 tabanı — döndürülen ham cümle (≥4 kelime).\n"
                    "# ARTAMAZ; düşürmek teşvik edilir.\n" % c12_now)

    c8_now = len(findings["C8"])
    c8_base = None
    if os.path.exists(BASELINE):
        try:
            c8_base = int(open(BASELINE).read().strip().split()[0])
        except (ValueError, IndexError):
            c8_base = None
    if c8_base is None:
        with open(BASELINE, "w") as f:
            f.write(f"{c8_now}\n# strings_doctor C8 tabanı — ham Text(\"nesir\") sayısı.\n"
                    f"# Bu sayı ARTAMAZ. Düşürmek serbest ve teşvik edilir: yeni sayıyı buraya yaz.\n")
        c8_base = c8_now

    # ── MANDAL PASI ────────────────────────────────────────────────────
    # Sıra ÖNEMLİ: bu pas, sınıf raporları BASILMADAN önce koşar. Böylece bir
    # düşüş tespit edilip taban kilitlendiğinde aşağıdaki satır zaten
    # "[taban N ile eşit]" basar — rapor kendi içinde tutarlı kalır ve
    # "tabanı ELLE güncelle" öğüdü artık gerçek olmayan bir iş önermez.
    try:
        yuzey_dosyalari = ulasilabilir_dosyalar()
    except Exception as e:
        print("🔴 YÜZEY HARİTASI OKUNAMADI — ULAŞILABİLİRLİK ÖLÇÜLEMEDİ.")
        print(f"      {type(e).__name__}: {e}")
        print(f"      {YUZEY_HARITASI}")
        print("      Boş/okunamayan harita 'ulaşılabilir isabet YOK' anlamına GELMEZ.")
        print("      Alet o yüzden yeşil geçmez, exit 2 ile DURUR.")
        return 2
    bayat = sorted(p for p in yuzey_dosyalari if not os.path.exists(os.path.join(ROOT, p)))
    if len(bayat) * 2 > len(yuzey_dosyalari):
        # Yarısı diskte olmayan bir harita ölçmez, GİZLER: kesişim küçülür,
        # ulaşılabilir sayı sahte biçimde düşer ve mandal o sahte düşüşü
        # kilitler. Bu da vakum başarısının bir biçimidir.
        print(f"🔴 YÜZEY HARİTASI BAYAT: {len(bayat)}/{len(yuzey_dosyalari)} dosya diskte YOK.")
        print(f"      {YUZEY_HARITASI} yeniden üretilmeli.")
        return 2

    # ULAŞILABİLİR izleme yalnız C8/C11/C12'de AÇIK, ve sebebi kapsam değil
    # ÖLÇÜLEBİLİRLİK: C4'ün bulgusu bir ANAHTARdır (dosyası yok, kesişim
    # tanımsız); C9/C10/C13 bugün 0'dır (izlenecek alt küme yok, taban da
    # sıfırın altına inemez). Üçü de sayı büyüdüğü an kendi taban dosyasına
    # `# ulasilabilir:` satırı ister — mekanizma zaten okuyor, açmak tek satır.
    MANDAL = [
        ("C4", c4_now, c4_base, C4_BASELINE, False),
        # C20'nin bulgusu da bir ANAHTARdır (dosyası yok) ⇒ ULAŞILABİLİR
        # izleme KAPALI, C4'le aynı gerekçe.
        ("C20", c20_now, c20_base, C20_BASELINE, False),
        ("C8", c8_now, c8_base, BASELINE, True),
        # C5: bulgusu bir ANAHTARdır ⇒ ULAŞILABİLİR izleme kapalı (C4 gerekçesi).
        ("C5", c5_now, c5_base, C5_BASELINE, False),
        ("C9", c9_now, c9_base, C9_BASELINE, False),
        ("C10", c10_now, c10_base, C10_BASELINE, False),
        ("C11", c11_now, c11_base, C11_BASELINE, True),
        ("C12", c12_now, c12_base, C12_BASELINE, True),
        ("C13", c13_now, c13_base, C13_BASELINE, False),
        # C14 ULAŞILABİLİR AÇIK: bulgusu `dosya:satır` biçiminde olduğu için
        # kesişim ÖLÇÜLEBİLİR (C4'ün bulgusu bir anahtardır, ölçülemez;
        # C9/C10/C13 bugün 0'dır, izlenecek alt küme yoktur). Açık olması
        # şunu yakalar: uzaktaki bir `Text(x.name)` düzeltilip oyuncunun
        # AÇTIĞI bir ekrana yenisi eklenirse toplam cırcır NET SIFIR görür.
        ("C14", c14_now, c14_base, C14_BASELINE, True),
        # C19 ULAŞILABİLİR KAPALI: bulgusu bir ANAHTAR ÇİFTİdir, dosyası yok →
        # yüzey haritasıyla kesişim TANIMSIZ (C4'le birebir aynı gerekçe).
        ("C19", c19_now, c19_base, C19_BASELINE, False),
    ]
    BUGUN = date.today().isoformat()
    mandal_satirlari, hedefsiz, yeni_taban = [], [], {}
    mandal_kirdi = False
    if bayat:
        mandal_satirlari.append(
            f"⚠ yüzey haritası {len(bayat)}/{len(yuzey_dosyalari)} kalem bayat "
            f"(ilki: {bayat[0]}) — kesişim o kadar dar ölçer")
    for cls, now, base, path, ulasilabilir_izle in MANDAL:
        if base is None:
            continue                      # taban henüz doğmadı; aşağıda tohumlanır

        # 0. SAHTE KİLİT GERİ ALMA — mandal kendi yanılgısını tanır.
        #    Sayı tabanın ÜSTÜNDEyse, önce şunu sor: bu tabanı ben mi
        #    kirli bir ağaçta kilitledim ve sayı tam o kilitten önceki
        #    yerine mi döndü? Öyleyse bu bir regresyon değil, benim sahte
        #    kilidimdir — geri alınır ve kırmızı YANMAZ. (Gerçek regresyon
        #    bu süzgeçten geçmez: şartlar `sahte_kilit_geri_al`da.)
        if now > base:
            geri, eski = sahte_kilit_geri_al(path, now)
            if geri:
                mandal_satirlari.append(
                    f"↩ {cls} SAHTE KİLİT GERİ ALINDI: {base} → {eski} "
                    f"(düşüş kirli ağaçta ölçülmüştü — mutasyon/yarım iş)")
                base = eski
                yeni_taban[cls] = eski

        # 0b. 🔴 ARTIŞ BURADA DA KIRMIZI YAKAR (2026-09-07 — bir mutasyon buldu).
        #
        # KUSUR NEYDİ: bu döngü tabanı KİLİTLİYOR ama artışta hiçbir şey
        # yapmıyordu; kırmızıyı her sınıfın KENDİ rapor bloğu yakıyordu.
        # C5 (EN/TR küme farkı) MANDAL'a eklendi ama rapor bloğu YOKTU —
        # sonuç: bir TR satırı silindiğinde rapor doğru şeyi yazdı
        # (`⚠ C5 KÜME FARKI: 1`) ama `--strict` ÇIKIŞ 0 verdi. Yani bir
        # çeviri sessizce düşebiliyordu ve kapı durdurmuyordu.
        #
        # ⇒ Düzeltme "C5 için de bir blok yaz" DEĞİL — o, kuralı İKİNCİ kez
        #   hatırlamaya bırakırdı ([[feedback_hatirlamak_mekanizma_degil]]).
        #   Hüküm MANDAL'ın KENDİSİNE taşındı: listeye giren her sınıf,
        #   kendi rapor bloğu olsun olmasın, ARTIŞTA kırmızı yakar.
        #   (Bloğu olan sınıflar iki satır basar — gürültü, körlük değil.)
        if now > base:
            mandal_satirlari.append(
                f"🔴 {cls} CIRCIR KIRILDI — taban {base}, şimdi {now} (+{now - base})")
            for it in findings[cls][:5]:
                mandal_satirlari.append(f"      {it}")
            mandal_kirdi = True

        # 1. MANDAL — düşüş kilitlenir. Temiz ağaçta TEK YÖNLÜ (kazanç
        #    commit'te, geri dönemez); kirli ağaçta damgalı (yanılırsa
        #    yukarıdaki 0. adım geri alır).
        if now < base:
            _kirli = agac_kirli_mi()
            if taban_guncelle(
                    path, yeni_sayi=now,
                    not_satiri=f"# {BUGUN} · MANDAL: taban {base} → {now} — strings_doctor"
                               f" otomatik kilitledi"
                               f" [agac: {'kirli' if _kirli else 'temiz'}]."):
                mandal_satirlari.append(
                    f"✅ TABAN DÜŞÜRÜLDÜ: {cls} {base} → {now} "
                    f"[{os.path.basename(path)} kilitlendi]")
                base = now
                yeni_taban[cls] = now
            else:
                # Yazma BAŞARISIZ (dosya salt-okunur, sayı satırı bozuk…).
                # Bu dal sessiz kalsaydı mandal tam da engellemek için
                # kurulduğu şeyi yapardı: kazanç kilitlenmemişken kilitlenmiş
                # görünmek. O yüzden kırmızı, ve `--strict` altında build durur.
                mandal_satirlari.append(
                    f"🔴 {cls} TABANI KİLİTLENEMEDİ — {os.path.basename(path)} "
                    f"{'yazılamadı' if YAZ else 'salt-okur koşu (--yaz yok)'};"
                    f" {base} → {now} kazancı KAYIT DIŞI kaldı")
                mandal_kirdi = True

        # 2. ULAŞILABİLİR ALT KÜME — kendi cırcırı.
        if ulasilabilir_izle:
            ula_now = sum(1 for it in findings[cls]
                          if it.split(":")[0] in yuzey_dosyalari)
            ula_base = taban_meta(path)[0]
            if ula_base is None:
                taban_guncelle(path, yeni_ulasilabilir=ula_now,
                               not_satiri=f"# {BUGUN} · ULAŞILABİLİR tabanı doğdu: {ula_now}")
                mandal_satirlari.append(
                    f"· {cls} ULAŞILABİLİR tabanı DOĞDU: {ula_now}/{now}")
            elif ula_now < ula_base:
                _ukirli = agac_kirli_mi()
                taban_guncelle(path, yeni_ulasilabilir=ula_now,
                               not_satiri=f"# {BUGUN} · MANDAL: ulasilabilir {ula_base}"
                                          f" → {ula_now} kilitlendi"
                                          f" [agac: {'kirli' if _ukirli else 'temiz'}].")
                mandal_satirlari.append(
                    f"✅ ULAŞILABİLİR DÜŞTÜ: {cls} {ula_base} → {ula_now} [kilitlendi]")
            elif ula_now > ula_base and ula_sahte_kilit_geri_al(path, ula_now):
                # SAHTE KİLİT — toplam mandalın birebir ikizi (aynı kusur, aynı
                # çözüm). Ölçüldü 2026-08-23: mutasyon testi C8'i 131→130
                # düşürünce ULAŞILABİLİR de 57→56 kilitlendi; toplam geri
                # alındığında bu sayı geride kaldı ve kapı yine kendi ölçtüğü
                # koda karşı kırmızı yandı. İkiz kusur, ikiz onarım
                # ([[feedback-ikiz-ekran]]: tek yerde kapatılan kusur ikizinde
                # yaşar — bu satır o dersin kendisiyle bulundu).
                mandal_satirlari.append(
                    f"↩ {cls} ULAŞILABİLİR SAHTE KİLİT GERİ ALINDI: {ula_base} → {ula_now}"
                    f" (düşüş kirli ağaçta ölçülmüştü)")
            elif ula_now > ula_base:
                # Toplam sabit kalırken bu sayı artabilir: uzaktaki bir isabet
                # düzeltilip oyuncunun açtığı bir ekrana yenisi eklenirse
                # toplam cırcır NET SIFIR görür. Bu dal tam olarak onu yakalar.
                mandal_satirlari.append(
                    f"🔴 {cls} ULAŞILABİLİR CIRCIR KIRILDI — taban {ula_base}, şimdi {ula_now}"
                    f" (toplam {now}; oyuncunun AÇTIĞI yüzeyde ham nesir arttı)")
                for it in findings[cls]:
                    if it.split(":")[0] in yuzey_dosyalari:
                        mandal_satirlari.append(f"      {it}")
                mandal_kirdi = True
            else:
                mandal_satirlari.append(
                    f"· {cls} ULAŞILABİLİR: {ula_now}/{now} [taban {ula_base} ile eşit]")

        # 3. SON KULLANMA — taban bir raf değil, bir HEDEFTİR.
        hedef, tarih = taban_meta(path)[1:]
        if hedef is None:
            hedefsiz.append(cls)
        elif now <= hedef:
            mandal_satirlari.append(f"· {cls} hedefi TUTTU: {now} ≤ {hedef} (tarih {tarih})")
        elif BUGUN > tarih:
            mandal_satirlari.append(
                f"🔴 {cls} TABANI SON KULLANMAYI GEÇTİ — hedef {hedef} · tarih {tarih}"
                f" · bugün {now}. Taban donmuş borç değil, ERİYEN borç olmalıydı.")
            mandal_kirdi = True
        else:
            kalan = (date.fromisoformat(tarih) - date.fromisoformat(BUGUN)).days
            # Kapı ISIRMADAN ÖNCE kendini duyurur: sürprizle kırılan bir build
            # kapatılan bir kapıdır (C8'in kendi dersi, tersten).
            mandal_satirlari.append(
                f"{'⚠' if kalan <= 14 else '·'} {cls} hedefi: {now} → {hedef}"
                f" · son {tarih} ({kalan} gün)")

    c4_base = yeni_taban.get("C4", c4_base)
    c8_base = yeni_taban.get("C8", c8_base)
    c9_base = yeni_taban.get("C9", c9_base)
    c10_base = yeni_taban.get("C10", c10_base)
    c11_base = yeni_taban.get("C11", c11_base)
    c12_base = yeni_taban.get("C12", c12_base)
    c13_base = yeni_taban.get("C13", c13_base)
    c14_base = yeni_taban.get("C14", c14_base)
    c19_base = yeni_taban.get("C19", c19_base)

    failed = False
    print(f"strings_doctor — EN {len(en_keys)} anahtar · TR {len(tr_keys)} anahtar\n")
    # ⚠ C4 BU DÖNGÜDEN ÇIKARILDI (2026-08-22): jenerik döngü yalnız SAYI basar,
    # tabanla karşılaştırmaz. C4 artık kendi cırcır satırında raporlanır
    # (aşağıda, C8'den hemen önce). Buraya geri eklenirse sınıf iki kez basılır
    # ve cırcır dalı gölgede kalır.
    for cls in ("C1", "C2", "C7", "C6", "C5", "C3"):
        items = findings[cls]
        mark = "🔴" if (cls in BLOCKING and items) else ("·" if not items else "⚠")
        blocking = " [BLOKLAYICI]" if cls in BLOCKING else ""
        print(f"{mark} {cls} {LABEL[cls]}{blocking}: {len(items)}")
        for it in items[:(KES or 15)]:
            print(f"      {it}")
        if len(items) > (KES or 15):
            print(f"      … +{len(items) - (KES or 15)} daha")
        if cls in BLOCKING and items:
            failed = True

    # C4 cırcır raporu — "yeni cümle-anahtar AÇILAMAZ" hükmünün ölçüsü
    c4_items = findings["C4"]
    if c4_now > c4_base:
        mark4, note4 = "🔴", f" [CIRCIR KIRILDI — taban {c4_base}, +{c4_now - c4_base}]"
        failed = True
    elif c4_now < c4_base:
        mark4, note4 = "✅", f" [taban {c4_base} → {c4_now}; tabanı güncelle: tools/i18n/c4_baseline.txt]"
    else:
        mark4, note4 = "·", f" [taban {c4_base} ile eşit]"
    print(f"{mark4} C4 {LABEL['C4']}: {c4_now}{note4}")
    for it in c4_items[:(KES or 10)]:
        print(f"      {it}")
    if len(c4_items) > (KES or 10):
        print(f"      … +{len(c4_items) - (KES or 10)} daha")

    # C20 cırcır raporu — C3'ün kör noktası SAYIYA çevrildi
    c20_items = findings["C20"]
    if c20_now > c20_base:
        mark20, note20 = "🔴", f" [CIRCIR KIRILDI — taban {c20_base}, +{c20_now - c20_base}]"
        failed = True
    elif c20_now < c20_base:
        mark20, note20 = "✅", (f" [taban {c20_base} → {c20_now}; tabanı güncelle: "
                               f"tools/i18n/c20_baseline.txt]")
    else:
        mark20, note20 = "·", f" [taban {c20_base} ile eşit]"
    for v in findings.get("C20_VAKUM", []):
        print(f"🔴 C20 VAKUM: {v}")
        failed = True
    print(f"{mark20} C20 {LABEL['C20']}: {c20_now}{note20}")
    for it in c20_items[:(KES or 10)]:
        print(f"      {it}")
    if len(c20_items) > (KES or 10):
        print(f"      … +{len(c20_items) - (KES or 10)} daha")

    # C8 cırcır raporu
    c8_items = findings["C8"]
    if c8_now > c8_base:
        mark, note = "🔴", f" [CIRCIR KIRILDI — taban {c8_base}, +{c8_now - c8_base}]"
        failed = True
    elif c8_now < c8_base:
        mark, note = "✅", f" [taban {c8_base} → {c8_now}; tabanı güncelle: tools/i18n/c8_baseline.txt]"
    else:
        mark, note = "·", f" [taban {c8_base} ile eşit]"
    print(f"{mark} C8 {LABEL['C8']}: {c8_now}{note}")
    for it in c8_items[:(KES or 10)]:
        print(f"      {it}")
    if len(c8_items) > (KES or 10):
        print(f"      … +{len(c8_items) - (KES or 10)} daha")

    # C9 cırcır raporu
    c9_items = findings["C9"]
    if c9_now > c9_base:
        mark9, note9 = "🔴", f" [CIRCIR KIRILDI — taban {c9_base}, +{c9_now - c9_base}]"
        failed = True
    elif c9_now < c9_base:
        mark9, note9 = "✅", f" [taban {c9_base} → {c9_now}; tabanı güncelle: tools/i18n/c9_baseline.txt]"
    else:
        mark9, note9 = "·", f" [taban {c9_base} ile eşit]"
    print(f"{mark9} C9 {LABEL['C9']}: {c9_now}{note9}")
    for it in c9_items[:(KES or 10)]:
        print(f"      {it}")
    if len(c9_items) > (KES or 10):
        print(f"      … +{len(c9_items) - (KES or 10)} daha")

    # C10 cırcır raporu
    c10_items = findings["C10"]
    if c10_now > c10_base:
        mark10, note10 = "🔴", f" [CIRCIR KIRILDI — taban {c10_base}, +{c10_now - c10_base}]"
        failed = True
    elif c10_now < c10_base:
        mark10, note10 = "✅", f" [taban {c10_base} → {c10_now}; tabanı güncelle: tools/i18n/c10_baseline.txt]"
    else:
        mark10, note10 = "·", f" [taban {c10_base} ile eşit]"
    print(f"{mark10} C10 {LABEL['C10']}: {c10_now}{note10}")
    for it in c10_items[:(KES or 10)]:
        print(f"      {it}")
    if len(c10_items) > (KES or 10):
        print(f"      … +{len(c10_items) - (KES or 10)} daha")

    # C11 cırcır raporu
    c11_items = findings["C11"]
    if c11_now > c11_base:
        mark11, note11 = "🔴", f" [CIRCIR KIRILDI — taban {c11_base}, +{c11_now - c11_base}]"
        failed = True
    elif c11_now < c11_base:
        mark11, note11 = "✅", f" [taban {c11_base} → {c11_now}; tabanı güncelle: tools/i18n/c11_baseline.txt]"
    else:
        mark11, note11 = "·", f" [taban {c11_base} ile eşit]"
    print(f"{mark11} C11 {LABEL['C11']}: {c11_now}{note11}")
    for it in c11_items[:(KES or 10)]:
        print(f"      {it}")
    if len(c11_items) > (KES or 10):
        print(f"      … +{len(c11_items) - (KES or 10)} daha")

    # C12 cırcır raporu
    c12_items = findings["C12"]
    if c12_now > c12_base:
        mark12, note12 = "🔴", f" [CIRCIR KIRILDI — taban {c12_base}, +{c12_now - c12_base}]"
        failed = True
    elif c12_now < c12_base:
        mark12, note12 = "✅", f" [taban {c12_base} → {c12_now}; tabanı güncelle: tools/i18n/c12_baseline.txt]"
    else:
        mark12, note12 = "·", f" [taban {c12_base} ile eşit]"
    print(f"{mark12} C12 {LABEL['C12']}: {c12_now}{note12}")
    for it in c12_items[:(KES or 10)]:
        print(f"      {it}")
    if len(c12_items) > (KES or 10):
        print(f"      … +{len(c12_items) - (KES or 10)} daha")

    # C13 cırcır raporu — C11/C12 arasındaki POZİSYON boşluğu
    if c13_base is None:
        c13_base = c13_now
        with open(C13_BASELINE, "w", encoding="utf-8") as f:
            f.write("%d\n# strings_doctor C13 tabanı — argüman/atama/ternary\n"
                    "# pozisyonunda enterpolasyonlu nesir (≥6 kelime).\n"
                    "# ARTAMAZ; düşürmek teşvik edilir.\n" % c13_now)
    c13_items = findings["C13"]
    if c13_now > c13_base:
        mark13, note13 = "🔴", f" [CIRCIR KIRILDI — taban {c13_base}, +{c13_now - c13_base}]"
        failed = True
    elif c13_now < c13_base:
        mark13, note13 = "✅", f" [taban {c13_base} → {c13_now}; tabanı güncelle: tools/i18n/c13_baseline.txt]"
    else:
        mark13, note13 = "·", f" [taban {c13_base} ile eşit]"
    print(f"{mark13} C13 {LABEL['C13']}: {c13_now}{note13}")
    for it in c13_items[:(KES or 10)]:
        print(f"      {it}")
    if len(c13_items) > (KES or 10):
        print(f"      … +{len(c13_items) - (KES or 10)} daha")

    # C14 cırcır raporu — ÜÇ KOVA DA BASILIR
    c14_items = findings["C14"]
    if c14_now > c14_base:
        mark14, note14 = "🔴", f" [CIRCIR KIRILDI — taban {c14_base}, +{c14_now - c14_base}]"
        failed = True
    elif c14_now < c14_base:
        mark14, note14 = "✅", f" [taban {c14_base} → {c14_now}; tabanı güncelle: tools/i18n/c14_baseline.txt]"
    else:
        mark14, note14 = "·", f" [taban {c14_base} ile eşit]"
    print(f"{mark14} C14 {LABEL['C14']}: {c14_now}{note14}")
    # SINIFLANDIRMA HER KOŞUDA GÖRÜNÜR. Sebebi: bu üç sayı bir kez ELLE
    # çıkarıldı (2026-08-22) ve elle yapılan hiçbir şey her turda yapılmaz.
    # Kovalar basılmazsa "1434 ham isabet" bir daha bulanık tek sayı olur ve
    # tabanın NEYİ ölçtüğü okunamaz hâle gelir.
    print(f"      kovalar: ham {c14_ham} = (i) verbatim {c14_i}"
          f" + (ii) meşru {c14_ii} + (iii) MODEL {c14_now}")
    for it in c14_items[:(KES or 10)]:
        print(f"      {it}")
    if len(c14_items) > (KES or 10):
        print(f"      … +{len(c14_items) - (KES or 10)} daha")

    # C19 cırcır raporu — C11'DEN AYRI BASILIR.
    # İki sınıf birbirini GİZLEMEMELİ: C11 Swift'teki `Text("… \(x) …")`
    # literallerini sayar, C19 `.strings` TABLOSUNDAKİ anahtar çiftlerini.
    # Girdileri farklı, düzeltme yolları farklı; tek sayıya toplanırlarsa
    # birinin düşüşü diğerinin artışını yutar (C14'ün kova dersi).
    c19_items = findings["C19"]
    if c19_now > c19_base:
        mark19, note19 = "🔴", f" [CIRCIR KIRILDI — taban {c19_base}, +{c19_now - c19_base}]"
        failed = True
    elif c19_now < c19_base:
        mark19, note19 = "✅", f" [taban {c19_base} → {c19_now}; tabanı güncelle: tools/i18n/c19_baseline.txt]"
    else:
        mark19, note19 = "·", f" [taban {c19_base} ile eşit]"
    print(f"{mark19} C19 {LABEL['C19']}: {c19_now}{note19}")
    # ALTYAPI SATIRI HER KOŞUDA BASILIR — SIFIRIN ANLAMI BURADA OKUNUR.
    # "0 çoğul kaçağı" ile "çoğul altyapısı YOK" aynı ekrana yazılmazsa,
    # sayı sıfıra indiği gün rapor "çoğul temiz" diye okunur. Oysa
    # `.stringsdict` yokken hiçbir dil CLDR çoğulu ALAMAZ; temizlik değil,
    # sorulmamış bir sorudur. (Depo dersi: "Var Olmak Anlamlı Olmak Değildir".)
    if not sd_yollar:
        # 🔴 BU SATIRIN İKİNCİ YARISI YANLIŞTI, 2026-09-08'DE ÖLÇÜLDÜ.
        # Eskiden şöyle diyordu: *"`AppLocale.t(key, args…)` locale'siz
        # `String(format:)` kullanır ve `%#@…@` jetonunu ÇÖZEMEZ;
        # `.stringsdict` açılmadan ÖNCE locale'li bir çözücü
        # (`String.localizedStringWithFormat`) gerekir."*
        # Derlenmiş `.app`in kendi `.lproj`unda ölçüldü: locale'SİZ çağrı da
        # doğru çözdü ("5 days left"), ve EN tablosu `kural=tr`/`kural=ru`
        # ile de "1 day left" verdi. Foundation çoğul kural kümesini dizenin
        # GELDİĞİ `.lproj`ten okuyor — locale argümanından değil.
        # ⇒ Taşıyıcı şart LOCALE değil BUNDLE'dır. Bir alette duran yanlış
        #   iddia, onu okuyan herkesi yanlış tamire gönderir.
        print("      ⚠ ALTYAPI YOK: `.stringsdict` = 0 dosya — CLDR çoğulu HİÇ sorulmuyor.")
        print("        Şart: çözücü dizeyi UYGULAMANIN SEÇİLİ dil bundle'ından"
              " okumalı (`AppLocale.plural` → `bundle(for: code)`);")
        print("        `Bundle.main` cihazın diline kilitlenir ve oyuncunun"
              " seçimini görmez. 🔒 tools/i18n/cogul_kapisi.py")
    else:
        print(f"      altyapı: `.stringsdict` {len(sd_yollar)}/2 dil"
              f" ({', '.join(sorted(sd_yollar))})")
    for it in c19_items[:(KES or 10)]:
        print(f"      {it}")
    if len(c19_items) > (KES or 10):
        print(f"      … +{len(c19_items) - (KES or 10)} daha")
    # LOCK-STEP + CLDR BİÇİM: cırcır DEĞİL, BLOKLAYICI. Gerekçe: bunlar
    # tarihsel borç değil, YENİ yazılan bir dosyanın yarım kalmasıdır —
    # tek dilde açılan çoğul, diğer dilde tekil kalır ve oyuncu bunu
    # ham `%#@…@` jetonu olarak görür. Borç birikmez, o yüzden mandal gereksiz.
    for h in sd_hatalar:
        print(f"🔴 C19 {h}")
    if sd_hatalar:
        failed = True

    # ── MANDAL RAPORU ──────────────────────────────────────────────────
    # Yazma işi yukarıda BİTTİ; burası yalnız SONUCU basar. Ayrı bir başlık
    # altında, çünkü bu satırlar sınıfın SAYISINI değil tabanın SAĞLIĞINI
    # anlatır: kilitlendi mi, ulaşılabilir yarısı ne durumda, takvimi var mı.
    print(f"\n── TABAN SAĞLIĞI (mandal · ulaşılabilir yüzey · son kullanma) "
          f"— yüzey haritası {len(yuzey_dosyalari)} dosya")
    for s in mandal_satirlari:
        print(s if s.startswith("      ") else f"  {s}")
    if hedefsiz:
        # SESSİZ EKSİK, ÖLÇÜLMEMİŞ EKSİKTİR: takvimi olmayan sınıf raporda
        # görünür ki "hedef koymayı unuttuk" bir daha kimseye fark edilmesin
        # diye beklemesin. Satır bilgilendirici, kapıyı kırmaz.
        print(f"  · SON KULLANMASI OLMAYAN SINIF: {', '.join(hedefsiz)}"
              f" — taban dosyasına `# hedef: N · tarih: YYYY-AA-GG` satırı eklenmeli")
    # ═══ KIRILMIŞ MANDAL `--strict` BEKLEMEZ ═════════════════════════════
    #
    # 🔴 KUSUR NEYDİ (2026-09-08, PK-doktrin-30 turunda bir mutasyonla
    # bulundu): `showcase.limit.full` anahtarını EN tablosundan sildim ve bu
    # araç doğru şeyi YAZDI — `🔴 C5 CIRCIR KIRILDI — taban 0, şimdi 1` — ama
    # **ÇIKIŞ 0 verdi**, çünkü tek çıkış dalı `strict and failed` idi.
    # Yani mandal, `--strict` geçmeyen HER çağıran için yalnız bir YORUMDU.
    #
    # Kapsam ölçüldü: `scripts/testflight.sh` ve `scripts/device-deploy.sh`
    # `--strict` geçiyor (teslim yolu korunuyordu), ama `tools/nobetler.sh`
    # her `tools/**/*.py`yi ÇIPLAK koşuyor — ve o koşucunun "175 nöbet,
    # kırmızı yok" satırı arşiv kapısının kendisi. Yani düşmüş bir çeviri
    # "hepsi geçti" diye raporlanabilirdi ([[feedback_vakum_basari]]:
    # aracın başarısızlığı başarısıyla aynı şekle sahip).
    #
    # ⇒ AYRIM: `failed` bir RAPOR eşiğidir (bloklayıcı sınıfta bulgu var).
    #   `mandal_kirdi` ise bir SÖZÜN BOZULMASIDIR — kilitlenmiş bir sayı
    #   yükseldi. Söz, bayrak beklemez.
    if BEKLEYEN_YAZIM:
        print(f"\n🔴 SALT-OKUR KOŞU — {len(BEKLEYEN_YAZIM)} taban yazımı bekliyor: "
              f"{', '.join(sorted(set(BEKLEYEN_YAZIM)))}. `python3 tools/i18n/strings_doctor.py --strict --yaz` "
              f"ile kilitle, commit et.")
        return 1
    if mandal_kirdi:
        print("\n🔴 CIRCIR KIRILDI — kilitlenmiş bir sayı YÜKSELDİ. "
              "Bu dal `--strict` beklemez: mandal bir rapor değil bir SÖZDÜR.")
        return 1

    if strict and failed:
        print("\n🔴 Bloklayıcı sınıf var — build durur.")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
