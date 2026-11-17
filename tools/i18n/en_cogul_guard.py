#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""EN TEKİL/ÇOĞUL — sayı + çoğul ad taşıyan her EN şablonun tekil biçimi var
(iOS Blok 156, 2026-10-09).

🔴 KUSUR NEYDİ: Blok 143'ün kare turu First Strike tablosunda "1 players live"
ve Tally'de "1 sigils" gördü. Aynı rolü taşıyan şablonlar (sayı yer tutucusu +
İngilizce çoğul ad, tekil biçimi yok) 14 tabloya yayılmıştı: "1 chains",
"1 days to go", "1 merges · 1 drops", "1 pts". Türkçede ad sayıdan sonra
tekil kalır (tek biçim); İngilizcede `one` ayrı bir biçimdir ve bir `.strings`
satırı onu taşıyamaz.

Ölçüm (Blok 156 başı, 7eba4f03): bu tarayıcının deseni EN `.strings`te
**81 şablon / 16 tablo** buldu (Blok 143 notu "90 / 14" yazıyordu; betiği
yoktu — fark: fiil ("%@ is", "%@ holds" …) ve sıra-sayı ("Tier %d rewards")
yanlış pozitifleri burada desenle ayıklanır; KeyNetwork + SKUyanis 143
listesinde yoktu). 81'in 23'ü yazılı istisna, 58'i `.stringsdict`e.

Yedi yasa:
  E1 TARAMA   — EN `.strings`te "%d|%@ [+ bir niteleyici] <çoğul ad>" şekli
                ya `.stringsdict`e taşınmıştır ya da İSTİSNA defterindedir.
                (Fiil: "%@ is …", "%@ holds …"; sıra: "Tier %d rewards",
                "Day %d" — desen bunları sayı + çoğul ad saymaz.)
  E2 BİÇİM    — EN `.stringsdict` girişinde her çoğul değişkeni `one` +
                `other` taşır; TR aynı tablonun `.stringsdict`inde AYNI
                anahtarı taşır ve tek biçimdir: `one` yoktur ya da `other`
                ile aynı metindir (eski üç Localizable girişi böyle).
                TEK İSTİSNA (iOS Blok 353 · DERSLER KARAR 114 b): Realize All
                gövdesi `TR_ONE_114` — "tüm/tümünü" sözü yalnız `other`da
                durur, count=1 `one` dalı onu taşımaz (`one` ≠ `other` ZORUNLU;
                `one` düşer ya da `other`a eşitlenirse istisna BAYAT 🔴).
  E3 ÇİFT     — `.stringsdict`e taşınan anahtar aynı tablonun `.strings`inde
                (EN ya da TR) kalmaz: iki kaynak, iki gerçek. TEK İSTİSNA
                (Blok 178): Server aynası çoğul — `AYNA.json › i18n.cogul`
                (`ayna.py --i18n` yazar) ve Sefer `SEFER_COGUL` anahtarları
                (`AYNA_COGUL_SEFER`); Server sözleşmesi `.strings` K = `_other`
                (Server tohumu onu okur), bayt bayt `other` ile aynı olmalı —
                ayrışırsa yine KIRMIZI. Çalışma anında stringsdict kazanır.
                Bu anahtarlar E1 taramasından da düşer (tekil biçim
                stringsdict'te); `ayna_178_guard` girişleri Server'a karşı sınar.
  E4 ÇAĞRI    — `.stringsdict` anahtarını bir çağrının ilk argümanı olarak
                okuyan her Swift satırı bir çoğul yardımcısından geçer
                (`cogul(` / `.plural(`). Ölçüm (Blok 156, swiftc): `t()`/`tf()`
                bugün de doğru çözer, AMA şablona dokunan her ara adım
                (birleştirme, büyük harf, ek düzeltmesi) stringsdict bağını
                koparır ve ekrana ham `%#@…@` basar (`t(k) + ""` →
                "%1$#@m@ · %2$#@d@"). Yardımcı şablonu dokunulmadan biçimler;
                `%@` biçimli sayıda çoğulu seçen `Int` argümanı sona eklenir.
                Anahtarı VERİ olarak taşıyan satır (`anahtar: … "k"`) çağrı
                değildir; dinamik anahtarlı biçimleyiciler (Proving foot,
                WhatRemains sayaç, KeyNetwork `.key`) da `cogul`dan geçer
                ama literal içermediği için bu yasa onları görmez.
  E5 YEDEK    — Swift EN yedek sözlüğünde (`"anahtar": "…"`) `.stringsdict`
                anahtarı kalmaz (yedek tekilsiz eski metindir).
  E6 İSTİSNA  — `en_cogul_istisna.txt`: her satır `anahtar | tablo | tür |
                gerekçe`; tür ∈ {kardes, server, ad, yuzde, sabit}. kardes: adı geçen
                tekil kardeş anahtar EN tablosunda VAR; server: anahtar Server
                aynasıdır (`sk.` öneki ya da Sefer); sabit (2026-11-01, E8
                triyajı): sayı hiç 1 olmaz — gerekçe `Dosya.swift:satır` kanıtı
                anar, dosya ağaçta VAR. Taramada (E1 + E8) artık görünmeyen
                istisna BAYAT = kırmızı.
  E8 BÜYÜK    — (2026-11-01, R3 kapanış ZAYIF #1 «5M CANDLES · 1 ROUNDS») E1
                deseni çoğul ekini yalnız küçük `s` arıyordu; BÜYÜK harfli
                etiketler («%2$@ ROUNDS») hiç taranmıyordu. Aynı şekil büyük
                harfte taranır; bugünkü küme `en_cogul_buyuk_taban.txt`te
                DONDURULMUŞ borçtur (triyaj KUYRUK'ta): tabanda olmayan yeni
                isabet KIRMIZI (tabana eklenmez — stringsdict, kardeş anahtar
                ya da istisna), tabandan eriyen satır da KIRMIZI (sil).
  E9 ÖLÜ 0    — (2026-11-02, KUYRUK-549 «5 dead EN plural keys») E8 tabanında
                CANLI çoğul borcu kalmaz: tabandaki her anahtar ÇİZİLMEYEN
                (ölü) anahtardır — Swift'te çağıranı 0 (tablonun EN yedek
                sözlüğündeki `"anahtar": "…",` satırı çağrı değildir). Bir
                ekran onu okumaya başlarsa KIRMIZI: önce stringsdict (one/other),
                sonra tabandan sil. Böylece taban «1 …S» basan hiçbir yeri
                saklayamaz; silme eksiltme kararı olduğundan anahtarlar durur.
  E7 VAKUM    — tablo okunamaz ya da kapsam (tarama isabeti + çoğul
                `.stringsdict` girişi) tabanın altına düşerse KIRMIZI.

Mutasyon sınavı: `python3 tools/i18n/en_cogul_mutasyon.py`.
"""
import plistlib
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
YEREL = KOK / "CryptoHighway/Localization"
KAYNAK = KOK / "CryptoHighway"
ISTISNA = KOK / "tools/i18n/en_cogul_istisna.txt"
# E8 (2026-11-01, R3 kapanış ZAYIF #1 «1 ROUNDS»): büyük harfli etiket çoğullarının dondurulmuş anahtar listesi.
BUYUK_TABAN = KOK / "tools/i18n/en_cogul_buyuk_taban.txt"
# E2 adlı istisna (KARAR 114 b): TR `one` ≠ `other` yalnız bu girişlerde, gerekçeyle.
TR_ONE_114 = {
    ("Localizable", "positions.closeAll.body", "p"): "count=1 «tüm» taşımaz (KARAR 114 b)",
    ("Localizable", "wallet.realizeAll.body", "positions"): "count=1 «tümünü» taşımaz (KARAR 114 b)",
    ("Localizable", "market.closeSide.body.short", "p"): "count=1 «tümünü» taşımaz (KARAR 114 b · Onay 295)",
    ("Localizable", "market.closeSide.body.long", "p"): "count=1 «tümünü» taşımaz (KARAR 114 b · Onay 295)",
    ("Localizable", "lfa.sensei.daysOnWatch", "n"): "koç havuzu K4 EN-kanonik — TR baytı EN one/other ile birebir (Onay 214 · KARAR 114 b emsali)",
}
AYNA = KOK / "CryptoHighway/SK/Bilgi/icerik/AYNA.json"
AYNA_COGUL_SEFER = {"sefer.returned.body", "sefer.calibration.counter"}   # Server SEFER_COGUL (ayna_178 C3)

# Kapsam tabanı: 81 tarama isabeti + 15 mevcut çoğul girişi (Localizable 13 ·
# Tally 1 · SKUyanis 1) = 96 (Blok 156 başı).
KAPSAM_TABANI = 96
TABLO_TABANI = 14

SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)+)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)
YT = r'%(?:\d+\$)?(?:ll|l)?[d@iu]'
SOZ = r"[A-Za-z][A-Za-z\-]*"
ADAY = re.compile(r'(\b\w+\s+)?' + YT + r'\s+(?:(' + SOZ + r')\s+)?(' + SOZ + r's)\b')
# E8: aynı şekil, BÜYÜK harfli etiket («%2$@ ROUNDS») — ADAY yalnız küçük `s` görür (kör nokta, 2026-11-01).
ADAY_BUYUK = re.compile(r'(\b\w+\s+)?' + YT + r'\s+(?:(' + SOZ + r')\s+)?(' + SOZ + r'S)\b')
FIIL = {"is", "as", "has", "was", "holds", "remains", "opens", "leads",
        "remembers", "returns", "watches", "answers", "caps", "costs", "this", "ms",
        # E8 triyajı (2026-11-01): büyük harf etiketlerde fiil («%@ TAKES/RISKS … GOLD», «RANK %@ LANDS», «%@ WORKS») ve
        # birim kısaltması («%d APS» = actions per second; «1 APS» doğru, `ms` gibi).
        "takes", "risks", "lands", "works", "aps"}
SIRA = {"tier", "day", "rung", "level"}
TURLER = {"kardes", "server", "ad", "yuzde", "sabit"}


def tara(deger):
    """Şablondaki sayı + çoğul ad isabetleri (fiil ve sıra-sayı ayıklanmış)."""
    bulunan = []
    for m in ADAY.finditer(deger):
        once, nitel, ad = m.group(1), m.group(2), m.group(3)
        if once and once.strip().lower() in SIRA:
            continue
        if ad.lower() in FIIL or (nitel and nitel.lower() in FIIL):
            continue
        bulunan.append(ad)
    return bulunan


def tara_buyuk(deger):
    """E8: BÜYÜK harfli çoğul ad isabetleri (ad tümüyle büyük harf; fiil ve sıra-sayı E1 ile aynı ayıklanır)."""
    bulunan = []
    for m in ADAY_BUYUK.finditer(deger):
        once, nitel, ad = m.group(1), m.group(2), m.group(3)
        if not ad.isupper():
            continue
        if once and once.strip().lower() in SIRA:
            continue
        if ad.lower() in FIIL or (nitel and nitel.lower() in FIIL):
            continue
        bulunan.append(ad)
    return bulunan


def buyuk_taban_oku(kirmizi):
    """`tablo | anahtar` satırları (# yorum); dosya yoksa E8 kırmızı."""
    if not BUYUK_TABAN.is_file():
        kirmizi.append(f"E8 taban defteri yok: {BUYUK_TABAN.relative_to(KOK)}")
        return set()
    taban = set()
    for no, ham in enumerate(BUYUK_TABAN.read_text(encoding="utf-8").splitlines(), 1):
        s = ham.strip()
        if not s or s.startswith("#"):
            continue
        p = [x.strip() for x in s.split("|")]
        if len(p) != 2 or not all(p):
            kirmizi.append(f"E8 taban satırı {no} biçimsiz: {s[:80]}")
            continue
        taban.add((p[0], p[1]))
    return taban


def strings_oku(yol):
    return dict(SATIR.findall(yol.read_text(encoding="utf-8"))) if yol.is_file() else {}


def stringsdict_oku(yol):
    if not yol.is_file():
        return {}
    with open(yol, "rb") as f:
        return plistlib.load(f)


def ayna_cogul():
    """Server aynası çoğul anahtarları (E3 istisnası): AYNA.json › i18n.cogul + Sefer."""
    try:
        import json
        liste = json.loads(AYNA.read_text(encoding="utf-8")).get("i18n", {}).get("cogul") or []
    except Exception:
        liste = []
    return {("Localizable", k) for k in liste} | {("Sefer", k) for k in AYNA_COGUL_SEFER}


def tek_bicim(giris):
    """Tek değişkenli ayna girişinin `other` biçimi, konumlu belirteç konumsuza indirilmiş
    (`.strings` K = `_other` karşılaştırması için)."""
    dg = list(degiskenler(giris).values())
    if len(dg) != 1:
        return None
    return re.sub(r"%\d+\$", "%", dg[0].get("other", ""))


def degiskenler(giris):
    return {k: v for k, v in giris.items()
            if isinstance(v, dict) and v.get("NSStringFormatSpecTypeKey") == "NSStringPluralRuleType"}


def main():
    kirmizi = []
    en_dir, tr_dir = YEREL / "en.lproj", YEREL / "tr.lproj"
    tablolar = sorted(p.stem for p in en_dir.glob("*.strings"))
    if len(tablolar) < 20:
        print(f"🔴 VAKUM: EN tablo sayısı {len(tablolar)} (< 20) — yerelleştirme dizini okunamadı")
        return 1

    # İstisna defteri
    istisna = {}
    if not ISTISNA.is_file():
        kirmizi.append(f"E6 istisna defteri yok: {ISTISNA.relative_to(KOK)}")
    else:
        for no, ham in enumerate(ISTISNA.read_text(encoding="utf-8").splitlines(), 1):
            s = ham.strip()
            if not s or s.startswith("#"):
                continue
            p = [x.strip() for x in s.split("|")]
            if len(p) != 4 or p[2] not in TURLER or not p[3]:
                kirmizi.append(f"E6 defter satırı {no} biçimsiz: {s[:80]}")
                continue
            istisna[p[0]] = (p[1], p[2], p[3])

    isabet = {}          # anahtar -> (tablo, adlar)
    sd_kapsam = 0
    sd_tablolar = set()
    en_str = {t: strings_oku(en_dir / f"{t}.strings") for t in tablolar}
    tr_str = {t: strings_oku(tr_dir / f"{t}.strings") for t in tablolar}

    AYNA_COGUL = ayna_cogul()
    for t in tablolar:
        en_sd_t = stringsdict_oku(en_dir / f"{t}.stringsdict")
        for k, v in en_str[t].items():
            adlar = tara(v)
            if adlar and not ((t, k) in AYNA_COGUL and k in en_sd_t):
                isabet[k] = (t, adlar)

    # E8 — büyük harfli etiket çoğulları: bugünkü küme dondurulmuş TABAN; yeni giren ve eriyen kırmızı
    buyuk = {}
    buyuk_ham = {}       # istisna dahil — E6 bayat denetimi büyük harf istisnasını da tanır
    for t in tablolar:
        en_sd_t = stringsdict_oku(en_dir / f"{t}.stringsdict")
        for k, v in en_str[t].items():
            adlar = tara_buyuk(v)
            if adlar and not ((t, k) in AYNA_COGUL and k in en_sd_t):
                buyuk_ham[k] = (t, adlar)
                if k not in istisna:
                    buyuk[(t, k)] = adlar
    buyuk_taban = buyuk_taban_oku(kirmizi)
    for (t, k), adlar in sorted(buyuk.items()):
        if (t, k) not in buyuk_taban:
            kirmizi.append(f"E8 YENİ büyük harf çoğul: {t}.strings {k} [{', '.join(adlar)}] → stringsdict (one/other), "
                           f"kardeş anahtar ya da istisna (tabana EKLENMEZ)")
    for t, k in sorted(buyuk_taban - set(buyuk)):
        kirmizi.append(f"E8 ERİDİ: {t}.strings {k} artık isabet değil — {BUYUK_TABAN.name} satırını sil")

    # E9 — tabanda yalnız ölü anahtar: Swift çağıranı 0 (EN yedek sözlük satırı çağrı değildir)
    swift = [(f, f.read_text(encoding="utf-8")) for f in KAYNAK.rglob("*.swift")]
    olu_olculen = 0
    for t, k in sorted(buyuk_taban):
        yedek = re.compile(r'^\s*"' + re.escape(k) + r'"\s*:\s*"')
        cagri = [f"{f.relative_to(KOK)}:{no}" for f, kod in swift
                 for no, satir in enumerate(kod.splitlines(), 1)
                 if f'"{k}"' in satir and not yedek.match(satir)]
        if cagri:
            kirmizi.append(f"E9 ÖLÜ ANAHTAR CANLANDI: {t} {k} çağrılıyor ({', '.join(cagri[:3])}) — "
                           f"önce {t}.stringsdict (one/other), sonra {BUYUK_TABAN.name} satırını sil")
        else:
            olu_olculen += 1
    if len(swift) < 800:
        kirmizi.append(f"E9 VAKUM: {len(swift)} Swift dosyası — çağıran ölçülemedi")

    # E1
    for k, (t, adlar) in sorted(isabet.items()):
        if k not in istisna:
            kirmizi.append(f"E1 tekil biçimi yok: {t}.strings {k} [{', '.join(adlar)}] → {t}.stringsdict (one/other) ya da istisna")

    # E6 istisna doğrulama (E1 küçük + E8 büyük harf isabetleri)
    isabet_tum = {**buyuk_ham, **isabet}
    for k, (t, tur, gerekce) in sorted(istisna.items()):
        if k not in isabet_tum:
            kirmizi.append(f"E6 BAYAT istisna: {k} taramada yok (artık stringsdict'te ya da metin değişti) — satırı sil")
            continue
        if isabet_tum[k][0] != t:
            kirmizi.append(f"E6 istisna tablosu yanlış: {k} {t} ≠ {isabet_tum[k][0]}")
        if tur == "kardes":
            kardes = re.findall(r"[a-zA-Z][\w]*(?:\.[\w]+)+", gerekce)
            if not kardes or not any(x in en_str[t] and not tara(en_str[t][x]) and not tara_buyuk(en_str[t][x]) for x in kardes):
                kirmizi.append(f"E6 kardes istisnası {k}: gerekçede adı geçen tekil kardeş anahtar {t} EN'de yok")
        if tur == "server" and not (k.startswith("sk.") or t == "Sefer"):
            kirmizi.append(f"E6 server istisnası {k}: Server aynası değil (sk. öneki ya da Sefer tablosu değil)")
        if tur == "sabit":
            # Sayı hiç 1 olmaz: gerekçe kanıtı dosya:satır ile anar ve dosya ağaçta VAR (kanıtsız «olmaz» yok).
            yerler = re.findall(r"([\w+]+\.swift):(\d+)", gerekce)
            if not yerler or not all(any(KAYNAK.rglob(ad)) for ad, _ in yerler):
                kirmizi.append(f"E6 sabit istisnası {k}: gerekçede ağaçta var olan `Dosya.swift:satır` kanıtı yok")

    # E2 / E3 — stringsdict
    sd_anahtarlar = {}
    for yol in sorted(en_dir.glob("*.stringsdict")):
        t = yol.stem
        en_sd = stringsdict_oku(yol)
        tr_sd = stringsdict_oku(tr_dir / f"{t}.stringsdict")
        if not en_sd:
            kirmizi.append(f"E7 okunamadı: en.lproj/{t}.stringsdict")
            continue
        for k, giris in en_sd.items():
            sd_anahtarlar[k] = t
            dg = degiskenler(giris)
            if dg:
                sd_kapsam += 1
                sd_tablolar.add(t)
            for ad, d in dg.items():
                if "one" not in d or "other" not in d:
                    kirmizi.append(f"E2 EN {t}.stringsdict {k}.{ad}: one + other yok")
            if k not in tr_sd:
                kirmizi.append(f"E2 TR {t}.stringsdict {k} yok (TR oyuncusu ham anahtar görür)")
            else:
                for ad, d in degiskenler(tr_sd[k]).items():
                    if (t, k, ad) in TR_ONE_114:
                        if "one" not in d or d["one"] == d.get("other"):
                            kirmizi.append(f"E2 İSTİSNA BAYAT {t}.stringsdict {k}.{ad}: TR `one` yok ya da `other`a eşit "
                                           f"— {TR_ONE_114[(t, k, ad)]}")
                        continue
                    if "one" in d and d["one"] != d.get("other"):
                        kirmizi.append(f"E2 TR {t}.stringsdict {k}.{ad}: TR tek biçim — `one` ≠ `other`")
            if (t, k) in AYNA_COGUL:
                for dil, st, sdd in (("EN", en_str.get(t, {}), en_sd), ("TR", tr_str.get(t, {}), tr_sd)):
                    bek = tek_bicim(sdd.get(k, {}))
                    if k in st and (bek is None or re.sub(r"%\d+\$", "%", st[k]) != bek):
                        kirmizi.append(f"E3 AYNA ÇİFTİ: {dil} {t}.strings {k} «{st[k]}» ≠ stringsdict other «{bek}» "
                                       f"(Server sözleşmesi: .strings K = _other)")
            elif k in en_str.get(t, {}) or k in tr_str.get(t, {}):
                kirmizi.append(f"E3 ÇİFT: {k} hem {t}.stringsdict hem {t}.strings — .strings satırı kalkar")
        for k in tr_sd:
            if k not in en_sd:
                kirmizi.append(f"E2 TR {t}.stringsdict {k} EN'de yok")

    # E4 / E5 — Swift
    swift = []
    for p in KAYNAK.rglob("*.swift"):
        try:
            swift.append((p, p.read_text(encoding="utf-8").splitlines()))
        except (OSError, UnicodeDecodeError):
            kirmizi.append(f"E7 okunamadı: {p.relative_to(KOK)}")
    for k, t in sorted(sd_anahtarlar.items()):
        alinti = f'"{k}"'
        for p, satirlar in swift:
            for no, s in enumerate(satirlar, 1):
                if alinti not in s:
                    continue
                kod = s.split("//", 1)[0] if not s.lstrip().startswith("//") else ""
                if alinti not in kod:
                    continue
                yer = f"{p.relative_to(KOK)}:{no}"
                if re.search(re.escape(alinti) + r'\s*:\s*"', kod):
                    kirmizi.append(f"E5 YEDEK: {yer} EN yedek sözlüğünde {k} (stringsdict'e taşındı; tekilsiz eski metin)")
                elif re.search(r"\(\s*(?:LocalizedStringKey\(\s*)?" + re.escape(alinti), kod) and \
                        "cogul(" not in kod and ".plural(" not in kod:
                    kirmizi.append(f"E4 ÇAĞRI: {yer} {k} çoğul yardımcısından geçmiyor")

    kapsam = len(isabet) + sd_kapsam
    tablo_sayisi = len({t for t, _ in isabet.values()} | sd_tablolar)
    if kapsam < KAPSAM_TABANI or tablo_sayisi < TABLO_TABANI:
        kirmizi.append(f"E7 VAKUM: kapsam {kapsam} (taban {KAPSAM_TABANI}) · tablo {tablo_sayisi} (taban {TABLO_TABANI})")

    ozet = (f"tarama isabeti {len(isabet)} (istisna {len(istisna)}) · çoğul stringsdict girişi {sd_kapsam} · tablo {tablo_sayisi}"
            f" · büyük harf taban {len(buyuk)}/{len(buyuk_taban)} · E9 ölü {olu_olculen}/{len(buyuk_taban)}, canlı 0")
    if kirmizi:
        for x in kirmizi:
            print("🔴 " + x)
        print(f"🔴 en_cogul: {len(kirmizi)} kırmızı · {ozet}")
        return 1
    print(f"✅ en_cogul: {ozet}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
