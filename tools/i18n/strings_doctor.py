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
  C3  ÖLÜ           tabloda var, kodda hiç çağrılmıyor
  C4  CÜMLE-ANAHTAR anahtarın kendisi bir cümle (nokta.yok)     [CIRCIR]
  C5  KÜME FARKI    bir tabloda olup diğerinde olmayan anahtar
  C6  KARIŞIK DİL   tek dizede TR diakritiği + İngilizce kelime [BLOKLAYICI]
  C7  YASAK ÇAĞRI   `NSLocalizedString` (F3.3 tuzağı)           [BLOKLAYICI]
  C9  ÇEVİRİSİZ     ham nesir, TR tablosunda karşılığı YOK      [CIRCIR]

C3 ve C5 bilgilendiricidir: tarihsel borç büyüktür, tek turda kapanmaz —
ama SAYISI HER BUILD'DE AZALMALIDIR. C4 de öyle: mevcut cümle-anahtarlar
tarihsel; yenisi eklenmemelidir.
"""

import os
import re
import sys
from collections import defaultdict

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
DOT_KEY = re.compile(r"^[a-z][a-zA-Z0-9_]*(?:\.[a-zA-Z0-9_]+)+$")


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
    dinamik_onekler = set()
    for path in swift_sources():
        rel = os.path.relpath(path, ROOT)
        with open(path, encoding="utf-8") as f:
            for i, line in enumerate(f, 1):
                if "NSLocalizedString(" in line and "AppLocale.swift" not in rel:
                    findings["C7"].append(f"{rel}:{i}")
                for m in re.finditer(r'"([a-zA-Z0-9_]+(?:\.[a-zA-Z0-9_]+)+)"', line):
                    used.add(m.group(1))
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

    BLOCKING = {"C1", "C2", "C6", "C7"}
    LABEL = {
        "C1": "MÜKERRER", "C2": "ÇELİŞEN", "C3": "ÖLÜ",
        "C4": "CÜMLE-ANAHTAR — CIRCIR", "C5": "KÜME FARKI", "C6": "KARIŞIK DİL",
        "C7": "YASAK ÇAĞRI (NSLocalizedString)",
        "C8": "HAM Text(\"nesir\") — CIRCIR",
        "C9": "ÇEVİRİSİZ NESİR — TR'de karşılığı YOK — CIRCIR",
        "C10": "GÖRÜNÜR PARAMETREDE ÇEVİRİSİZ NESİR — CIRCIR",
        "C11": "ENTERPOLASYONLU HAM NESİR — CIRCIR",
        "C12": "DÖNDÜRÜLEN HAM CÜMLE (≥4 kelime) — CIRCIR",
        "C13": "ARGÜMAN/ATAMA POZİSYONUNDA ENTERPOLASYONLU NESİR — CIRCIR",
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
    # 🔴 C9'UN KÖR NOKTASI BURADA DOĞUYORDU (onarıldı 2026-08-17).
    # C8 kaydını `lit[:56]` ile KIRPIYOR — bu bir RAPORLAMA biçimidir (uzun
    # satır terminali taşırır), veri sınırı DEĞİL. Ama C9 üyelik testini o
    # kırpılmış kayıttan okuyordu ve karar veremediği için `len >= 56` olan
    # HER literali atlıyordu. Sonuç: en uzun dizeler — compliance paragrafları,
    # hukuki bildirimler, anlatım nesri — C9'un HİÇ göremediği kümeydi ve kapı
    # "çevirisiz nesir: 0" damgası basıyordu.
    # Çözüm: tam literal AYRI bir listede taşınır; C8'in görüntü kaydı aynen
    # kırpılı kalır (taban dosyası biçimi bozulmaz).
    c8_full: list[tuple[str, str]] = []
    for path in swift_sources():
        rel = os.path.relpath(path, ROOT)
        with open(path, encoding="utf-8") as f:
            satirlar = f.read().split("\n")
        gizli = gorunmez_satirlar(satirlar) | bloklu_K(satirlar)
        for i, line in enumerate(satirlar, 1):
                stripped = line.lstrip()
                if stripped.startswith("//") or i in gizli:
                    continue
                for m in PROSE.finditer(line):
                    lit = m.group(1)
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
    C10_PARAM = re.compile(rf'\b{DISPLAY_ARG}\s*:\s*"([^"\\]{{6,}})"')
    C10_TUPLE = re.compile(r'\(\s*"[^"\\]{1,3}"\s*,\s*"([^"\\]{6,})"\s*\)')
    C10_SKIP = re.compile(r'AppLocale\.t\(|LocalizedStringKey\(|NSLocalizedString\('
                          r'|verbatim:|logger\.|print\(|Analytics|track\(')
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
            for rx in (C10_PARAM, C10_TUPLE):
                hit = False
                for m in rx.finditer(line):
                    lit = m.group(1)
                    if " " not in lit:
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
                    kalan = re.sub(r"\\\([^)]*\)", "", lit).strip()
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
                    kalan = re.sub(r"\\\([^)]*\)", "", lit).strip()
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
                duz = re.sub(r'\\\([^)]*\)', ' ', lit)
                kelime = re.findall(r"[A-Za-z]{3,}", duz)
                if len(kelime) < 6:
                    continue
                if TR_CHARS.search(duz):
                    continue                  # zaten TR
                findings["C13"].append(f'{rel}:{i} "{lit[:56]}"')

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

    if strict and failed:
        print("\n🔴 Bloklayıcı sınıf ya da kırılmış cırcır var — build durur.")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
