#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""THE TOLL AHEAD — kavsak-sinavi iOS içerik nöbeti (2026-09-11 · hat 21.6).

═══ NİYE VAR ═══════════════════════════════════════════════════════════════
Bu hat bir İLERLEME KAPISI yazıyor ve tam da bu yüzden sömürüye açıktır:
kavşak parayla açılabilir, deneme hakkı satılabilir, eşik uydurulabilir,
sayı bir hile tavanından kopyalanabilir, kart LFA sahasının üstüne çizilip
tap zone'a sokulabilir, ölçülmemiş bir efekt "muhtemelen ucuz" diye eklenebilir.
Altısı da bu deponun YASAK listesinde ve altısının da nöbeti buradadır.

Kural SUNUCUDA durur (`src/content/kavsak-sinavi/esik-olcegi.ts` — 43 test ·
9 mutasyon + 1 kontrol, `tools/nobet/kavsak-esik-mutasyon-karnesi.txt`).
Bu nöbet onun İKİZİ DEĞİLDİR: iOS'a inen AYNAYI ve iOS'un KENDİ
sözleşmelerini (sahne · hareket · UX · saf çekirdek · ikiz cümle yasağı)
çiviler. Ayna kaynağın peşinden gider; ters yönde yazım YASAK.

Denetlediği yüzey:
  ContentPacks/kavsak-sinavi/kavsak-sinavi-icerik.json        (iOS tek kaynak)
  ContentPacks/kavsak-sinavi/TollAhead.{en,tr}.strings.pending
  CryptoHighway/Components/LFAGame/TollTrial/*.swift           (saf çekirdek)
  tools/kavsak-sinavi/toll_ahead_cekirdek_sinav.swift          (ÇALIŞAN sınav)
  CryptoHighway/**/*.swift                                     (dış çağrı · kaçak)
  CryptoHighway/Extensions&Enums/Color.swift                   (token GERÇEKTEN var mı)
  ContentPacks/kavsak-haritasi/*                               (kardeş hat — ikiz yasağı)
  karne/perf-taban-2026-08-22/OLCUM.md                         (hareket kapısının dayanağı)
  <sunucu>/src/content/kavsak-sinavi/esik-olcegi.ts            (TEK GERÇEK KAYNAK)
  <sunucu>/src/features/season/*.ts · src/features/lfa/lfa.redis.ts · src/app.ts

═══ ON BEŞ YASA + VAKUM ════════════════════════════════════════════════════
 K1  KANALSIZ İÇERİK YOK — her metin kalemi bir kanal taşır; kanal kümesi
     sunucunun `KANALLAR` dizisiyle BİREBİR.
 K2  KANAL CANLI — her çapa ROLÜYLE bulunur (tanım/çağrı), varlıkla değil;
     yorumlar ayıklanır. Sunucu deposu bulunamazsa KIRMIZI (bakılmayan yer
     yeşil sayılmaz).
 K3  AYNA ≡ SUNUCU — `olculer[]` sunucunun `OLCEKLER`i ile birebir (kod · adEN ·
     adTR · sıfırlanma · ölçekTürü · sayiKabulEder · kanıt cümleleri); Swift
     `TollOlcu.sayiKabulEder` de aynı hükmü verir.
 K4  İKİZ CÜMLE YOK — kardeş hattın cümlesi yeniden YAZILMAZ, anahtarıyla
     çağrılır; devralınan her cümle SAHİBİNDE birebir bulunur.
 K5  LFA DONUK · SAHA ÜSTÜNDE KART YOK — çekirdek `.sirasinda`da yapısal
     olarak nil; SwiftUI/Timer/TimelineView/Canvas/repeatForever/Gesture YOK.
 K6  EŞİK UYDURULMAZ — metinlerde ÇIPLAK eşik sayısı yok; 35/140 bir BAŞARI
     eşiği olarak yazılmaz; hile tavanı aynası sunucuyla birebir.
 K7  ÖLÜ VARIŞ YOK — uç yokken çekirdek klasörü dışından ÇAĞRILMAZ; `kalan`
     bunu yazılı söyler.
 K8  KAZANILAN ≠ SATIN ALINAN — brandGold YALNIZ geçilmiş hâlde; tierPremium
     bu hattın hiçbir yüzeyinde YOK; iki token Color.swift'te GERÇEKTEN tanımlı.
 K9  SATILMAZ — fiyat · para birimi · SKU · pushPurchase · "buy/satın al" YOK.
K10  SAHTE ACİLİYET YOK — geri sayım / "son şans" / "yalnız bugün" sözlüğü.
K11  SAKİNLEŞTİRME YOK — "merak etme / acelesi yok / kolay olacak" sözlüğü.
K12  DİL PARİTESİ + [K] + BİÇİM JETONLARI — EN/TR anahtar kümeleri eşit,
     mantra iki dilde AYNEN aynı, her anahtarın jeton çoklu-kümesi eşit.
K13  HAREKET DÜRÜST — PARK-OLCUM ⇒ taban dosyası VAR ve KIRMIZI; kare bütçesi
     null + gerekçe; doğrudan withAnimation kaçağı YOK; repeatForever yoksa
     onDisappear İDDİA EDİLMEZ.
K14  UX SÖZLEŞMESİ — 44pt · VoiceOver DÜĞME · boş durum anahtarı dizelerde
     GERÇEKTEN var · geri sayım/yaklaşma bildirimi kapalı.
K15  SAF ÇEKİRDEK ÇALIŞIR — çekirdek + sınav `swiftc` ile DERLENİR ve
     ÇALIŞTIRILIR; çıkış 0 değilse KIRMIZI. Derlenmeyen çekirdek kanıt değildir.
VAKUM  hiçbir kalem/dize/çapa taranmadıysa yeşil ANLAMSIZDIR ⇒ KIRMIZI.
"""

from __future__ import annotations

import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import Optional
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(__file__).resolve().parents[2]
PAKET = KOK / "ContentPacks/kavsak-sinavi"
ICERIK = PAKET / "kavsak-sinavi-icerik.json"
EN = PAKET / "TollAhead.en.strings.pending"
TR = PAKET / "TollAhead.tr.strings.pending"
CEKIRDEK_DIZIN = KOK / "CryptoHighway/Components/LFAGame/TollTrial"
CEKIRDEK = CEKIRDEK_DIZIN / "TollAheadCekirdegi.swift"
SINAV = KOK / "tools/kavsak-sinavi/toll_ahead_cekirdek_sinav.swift"
RENK = KOK / "CryptoHighway/Extensions&Enums/Color.swift"
PERF = KOK / "karne/perf-taban-2026-08-22/OLCUM.md"
KARDES_EN = KOK / "ContentPacks/kavsak-haritasi/Interchange.en.strings.pending"

SUNUCU_ADAYLARI = ortak_adaylar("ev")

ihlaller = []
sayac = {"kalem": 0, "dize": 0, "capa": 0, "olcu": 0, "swift_iddia": 0}


def ihlal(yasa: str, detay: str) -> None:
    ihlaller.append(f"{yasa} — {detay}")


def oku(p: Path) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError:
        return ""


def yorumsuz(kaynak: str) -> str:
    """Blok + satır yorumlarını BOŞLUKLA değiştir (jetonlar birleşmesin).

    ⚠ Bu depoda yorumlar kusurun metnini ALINTILAR; yorumu saymak bir
    metin nöbetini süse çevirir ([[feedback_yorum_kodu_taklit_eder]]).
    """
    kaynak = re.sub(r"/\*.*?\*/", lambda m: " " * len(m.group(0)), kaynak, flags=re.S)
    kaynak = re.sub(r"//[^\n]*", lambda m: " " * len(m.group(0)), kaynak)
    return kaynak


def sunucu_kokunu_sec() -> Optional[Path]:
    """En çok çapayı ÇÖZEN kökü seç — 'ilk var olan' değil.

    Kardeş nöbetin dersi: dosya yalnız worktree'de duruyorsa 'ilk var olan'
    kök yanlış alarm verir.
    """
    en_iyi, en_iyi_skor = None, -1
    beklenen = [
        "src/content/kavsak-sinavi/esik-olcegi.ts",
        "src/features/season/season.service.ts",
        "src/features/season/season.config.ts",
        "src/features/lfa/lfa.redis.ts",
        "src/app.ts",
    ]
    for aday in SUNUCU_ADAYLARI:
        skor = sum(1 for d in beklenen if (aday / d).is_file())
        if skor > en_iyi_skor:
            en_iyi, en_iyi_skor = aday, skor
    return en_iyi if en_iyi_skor >= len(beklenen) else None


def dize_tablosu(metin: str) -> dict[str, str]:
    return dict(re.findall(r'^"([^"]+)"\s*=\s*"(.*)";\s*$', metin, flags=re.M))


def jetonlar(s: str) -> list[str]:
    return sorted(re.findall(r"%(?:\d+\$)?[@ddfs]|%%", s))


def olcekleri_ayikla(kaynak: str) -> list[dict]:
    """Sunucunun OLCEKLER dizisini alan alan çöz."""
    blok = re.search(r"export const OLCEKLER[^=]*=\s*\[(.*?)\n\] as const;", kaynak, flags=re.S)
    if not blok:
        return []
    govde = blok.group(1)
    parcalar = re.split(r"\n  \{\n", govde)
    cikti = []
    for p in parcalar:
        if "olcu:" not in p:
            continue
        kayit = {}
        for alan in ("olcu", "adEN", "adTR", "sifirlanma", "olcekTuru", "kanitEN", "kanitTR"):
            m = re.search(rf"{alan}:\s*(['\"])(.*?)\1", p, flags=re.S)
            if m:
                kayit[alan] = m.group(2).replace("\\'", "'")
        m = re.search(r"sayiKabulEder:\s*(true|false)", p)
        if m:
            kayit["sayiKabulEder"] = m.group(1) == "true"
        if "olcu" in kayit:
            cikti.append(kayit)
    return cikti


YASAK_ACILIYET = [
    "last chance", "son şans", "hurry", "acele", "expires", "süre doluyor",
    "countdown", "geri sayım", "only today", "yalnız bugün", "limited time",
]
YASAK_SAKINLESTIRME = [
    "don't worry", "do not worry", "merak etme", "no pressure", "baskı yok",
    "take it easy", "acelesi yok", "relax", "rahat ol", "it will be easy",
    "kolay olacak",
]
# ⚠ FİYAT BİR SÖZCÜK DEĞİL, BİR SAYI + BİRİMDİR (2026-09-11 ölçümü).
#   İlk koşum "$" ve "price"ı yakaladı ve İKİSİ DE YANLIŞ ALARMDI: "$" biçim
#   jetonundan geliyordu (`%1$@`), "price" ise fiyatı REDDEDEN cümleden
#   ("NOTHING IS CLOSED BEHIND A PRICE"). Bir yasağın sözcüğünü yasaklamak,
#   yasağı yazamamak demektir. Bu yüzden iki ayrı kapı:
#     (a) SATIN ALMA EYLEMİ — CTA/uç adları (şekil olarak tek anlamlı)
#     (b) FİYAT — para glifi ya da birim, SAYIYA YAPIŞIK
YASAK_SATIS_EYLEMI = [
    "buy now", "satın al", "pushpurchase", "storekit", "sku:", "iap",
    "abonelik satın", "in-app purchase",
]
FIYAT_DESENI = re.compile(r"(?<!%\d)\$\s*\d|₺\s*\d|\d+[.,]\d\d\s*(usd|eur|try|tl)\b", re.I)


def main() -> int:
    strict = "--strict" in sys.argv

    # ── Dosya varlığı ───────────────────────────────────────────────────────
    for p in (ICERIK, EN, TR, CEKIRDEK, SINAV, RENK, KARDES_EN):
        if not p.is_file():
            ihlal("VAKUM", f"dosya YOK: {p.relative_to(KOK)}")
    if ihlaller:
        for i in ihlaller:
            print(f"🔴 {i}")
        return 1

    d = json.loads(oku(ICERIK))
    en_tablo = dize_tablosu(oku(EN))
    tr_tablo = dize_tablosu(oku(TR))
    cekirdek_ham = oku(CEKIRDEK)
    cekirdek = yorumsuz(cekirdek_ham)
    sayac["dize"] = len(en_tablo)

    sunucu = sunucu_kokunu_sec()
    if sunucu is None:
        ihlal("K2", "SUNUCU DEPOSU BULUNAMADI — bakılmayan yer yeşil sayılmaz")
        for i in ihlaller:
            print(f"🔴 {i}")
        return 1
    esik_olcegi_ham = oku(sunucu / "src/content/kavsak-sinavi/esik-olcegi.ts")
    esik_olcegi = yorumsuz(esik_olcegi_ham)

    # ── K1 · KANALSIZ İÇERİK YOK ────────────────────────────────────────────
    kanal_kumesi = set(d.get("_kanal_kumesi", []))
    m = re.search(r"export const KANALLAR[^=]*=\s*\[(.*?)\]\s*as const;", esik_olcegi, flags=re.S)
    sunucu_kanallari = set(re.findall(r"'([A-Z_]+)'", m.group(1))) if m else set()
    if not sunucu_kanallari:
        ihlal("K1", "sunucunun KANALLAR dizisi okunamadı")
    elif kanal_kumesi != sunucu_kanallari:
        ihlal("K1", f"kanal kümesi sunucuyla AYRIŞIK: fazla={sorted(kanal_kumesi - sunucu_kanallari)} eksik={sorted(sunucu_kanallari - kanal_kumesi)}")
    for kalem in d.get("metinler", []):
        sayac["kalem"] += 1
        k = kalem.get("kanal")
        if not k:
            ihlal("K1", f"{kalem.get('kimlik')} KANALSIZ")
        elif k not in kanal_kumesi:
            ihlal("K1", f"{kalem.get('kimlik')} kanalı küme dışı: {k}")
    for olcu in d.get("olculer", []):
        if olcu.get("kanal") not in kanal_kumesi:
            ihlal("K1", f"ölçü {olcu.get('kod')} kanalı küme dışı: {olcu.get('kanal')}")

    # ── K2 · KANAL CANLI (rol ile, varlıkla değil) ──────────────────────────
    for capa in d.get("_kanit", {}).get("capalar", []):
        sayac["capa"] += 1
        kok = sunucu if capa["depo"] == "sunucu" else KOK
        yol = kok / capa["dosya"]
        if not yol.is_file():
            ihlal("K2", f"çapa dosyası YOK: {capa['depo']}:{capa['dosya']}")
            continue
        govde = yorumsuz(oku(yol))
        sembol = re.escape(capa["sembol"])
        if capa["rol"] == "tanim":
            # ⚠ TS'te tanım dört şekilde yazılır ve DÖRDÜ DE tanımdır:
            #   `export const X` · `export async function X` · `function X` ·
            #   Swift'te `enum/struct/func/let/var X`. İlk koşum bunların
            #   ikisini kaçırdı (`async function` · niteleyicisiz `function`)
            #   ve YANLIŞ ALARM verdi — desen ölçümle genişletildi.
            desen = (
                rf"(export\s+(default\s+)?(async\s+)?(const|function|interface|type|enum|class)\s+{sembol}\b"
                rf"|^\s*(export\s+)?(async\s+)?function\s+{sembol}\b"
                rf"|\b(enum|struct|func|let|var|class)\s+{sembol}\b"
                rf"|^\s*(private\s+|static\s+)*func\s+{sembol}\b"
                rf"|^\s*{sembol}\s*[:=])"
            )
        else:
            # ⚠ KULLANIM ≠ YALNIZ `X(`. `app.use('/season', seasonRouter)` bir
            #   ÇAĞRIDIR ama parantezi kendi adının yanında değildir. Rol
            #   "kullanım"dır: sembol, kendi import satırı DIŞINDA, yorumsuz
            #   gövdede geçer.
            kullanim = [
                satir for satir in govde.splitlines()
                if re.search(rf"\b{sembol}\b", satir) and not satir.strip().startswith("import")
            ]
            desen = None
            if not kullanim:
                ihlal("K2", f"{capa['dosya']} içinde {capa['sembol']} KULLANIMI yok (import dışı 0 satır)")
        if desen is not None and not re.search(desen, govde, flags=re.M):
            ihlal("K2", f"{capa['dosya']} içinde {capa['sembol']} ROLÜYLE ({capa['rol']}) bulunamadı")

    # ── K3 · AYNA ≡ SUNUCU ──────────────────────────────────────────────────
    sunucu_olcekleri = {o["olcu"]: o for o in olcekleri_ayikla(esik_olcegi_ham)}
    if len(sunucu_olcekleri) != 4:
        ihlal("K3", f"sunucu OLCEKLER 4 değil {len(sunucu_olcekleri)} çözüldü — ayrıştırıcı bayat")
    for olcu in d.get("olculer", []):
        sayac["olcu"] += 1
        kod = olcu["kod"]
        s = sunucu_olcekleri.get(kod)
        if s is None:
            ihlal("K3", f"aynada sahipsiz ölçü: {kod}")
            continue
        for iosAlan, sunucuAlan in (("adEN", "adEN"), ("adTR", "adTR"),
                                    ("sifirlanma", "sifirlanma"), ("olcekTuru", "olcekTuru"),
                                    ("kanitEN", "kanitEN"), ("kanitTR", "kanitTR")):
            if olcu.get(iosAlan) != s.get(sunucuAlan):
                ihlal("K3", f"{kod}.{iosAlan} AYRIŞIK: ios={olcu.get(iosAlan)!r} sunucu={s.get(sunucuAlan)!r}")
        if olcu.get("sayiKabulEder") != s.get("sayiKabulEder"):
            ihlal("K3", f"{kod}.sayiKabulEder AYRIŞIK: ios={olcu.get('sayiKabulEder')} sunucu={s.get('sayiKabulEder')}")
    for kod in sunucu_olcekleri:
        if kod not in {o["kod"] for o in d.get("olculer", [])}:
            ihlal("K3", f"sunucuda olan ölçü aynada YOK: {kod}")
    # Swift çekirdeği de aynı hükmü vermeli
    for kod, s in sunucu_olcekleri.items():
        mm = re.search(rf"case \.{kod}:\s*return (true|false)", cekirdek)
        if mm is None:
            ihlal("K3", f"çekirdek {kod} için sayiKabulEder hükmü vermiyor")
        elif (mm.group(1) == "true") != bool(s.get("sayiKabulEder")):
            ihlal("K3", f"çekirdek {kod}.sayiKabulEder sunucudan AYRIŞIK")

    # ── K4 · İKİZ CÜMLE YOK ─────────────────────────────────────────────────
    kardes_metinler = set(dize_tablosu(oku(KARDES_EN)).values())
    kardes_metinler |= set(re.findall(r"enMetin:\s*\n?\s*'(.*?)',", esik_olcegi_ham, flags=re.S))
    kardes_metinler |= set(re.findall(r"enMetin:\s*'([^']*)'", esik_olcegi_ham))
    benim = {kalem["kimlik"]: kalem["enMetin"] for kalem in d.get("metinler", [])}
    for kimlik, metin in benim.items():
        if len(metin) >= 25 and metin in kardes_metinler:
            ihlal("K4", f"{kimlik} kardeş hattın cümlesini YENİDEN YAZIYOR: {metin[:60]!r}")
    devralinan = d.get("_ikiz_degil", {}).get("devralinan_anahtarlar", [])
    if len(devralinan) < 3:
        ihlal("K4", "devralınan anahtar listesi boş/eksik — ikiz yasağı yazılı değil")
    sahip_govdeleri = oku(KARDES_EN) + esik_olcegi_ham
    for miras in devralinan:
        if miras["cumle_EN"] not in sahip_govdeleri:
            ihlal("K4", f"devralınan cümle SAHİBİNDE bulunamadı: {miras['anahtar']}")
        if miras["anahtar"] in en_tablo:
            ihlal("K4", f"{miras['anahtar']} devralınmış ama BU pakette yeniden tanımlı")
        if miras["anahtar"] not in cekirdek:
            continue
    for anahtar in ("interchange.rule.toll", "olcek.park.bos"):
        if anahtar not in cekirdek:
            ihlal("K4", f"çekirdek devralınan anahtarı ÇAĞIRMIYOR: {anahtar}")

    # ── K5 · LFA DONUK · SAHA ÜSTÜNDE KART YOK ──────────────────────────────
    if not re.search(r"if sahne\.sahaUstu \{ return nil \}", cekirdek):
        ihlal("K5", "çekirdekte SAHNE KAPISI yapısal değil (sahaUstu ⇒ nil satırı yok)")
    for yasak in ("import SwiftUI", "Timer", "TimelineView", "Canvas(", "repeatForever",
                  "Gesture", "onTapGesture", "DragGesture", "Combine", "@State", "ObservableObject"):
        if yasak in cekirdek:
            ihlal("K5", f"çekirdekte YASAK sembol: {yasak}")
    for sahne in d.get("sahneler", []):
        if sahne["kod"] == "SIRASINDA" and sahne.get("kart_gorunur") is not False:
            ihlal("K5", "bildirimde SIRASINDA sahnesi kart GÖSTERİYOR")

    # ── K6 · EŞİK UYDURULMAZ ────────────────────────────────────────────────
    tum_oyuncu_metni = list(benim.values()) + [v for v in en_tablo.values()] + [v for v in tr_tablo.values()]
    for metin in tum_oyuncu_metni:
        if re.search(r"\b(35|140|30 APS|10 sn)\b", metin):
            ihlal("K6", f"oyuncu metninde ÇIPLAK eşik/hile sayısı: {metin[:60]!r}")
    tavan = d.get("yasak_esikler", {})
    if tavan.get("biyolojik_tavan_tek_parmak") != 35 or tavan.get("hile_tavani") != 140:
        ihlal("K6", "hile tavanı aynası sunucudan AYRIŞIK (35 / 140)")
    redis = yorumsuz(oku(sunucu / "src/features/lfa/lfa.redis.ts"))
    if "BIYOLOJIK_TAVAN_TEK_PARMAK = 35" not in redis:
        ihlal("K6", "sunucuda BIYOLOJIK_TAVAN_TEK_PARMAK = 35 bulunamadı — ayna bayat")
    if "static let tekParmak: Int = 35" not in cekirdek:
        ihlal("K6", "çekirdek tek-parmak tavanını 35 olarak taşımıyor")
    if not re.search(r"olcu == \.bestPeakAps, esik >= TollHileTavani\.tekParmak", cekirdek):
        ihlal("K6", "çekirdekte HİLE BANDI kapısı yok")
    for olcu in d.get("olculer", []):
        if olcu.get("olcekTuru") == "PARK" and olcu.get("merdiven_basamaklari_kaynaktan"):
            ihlal("K6", f"{olcu['kod']} PARK ama basamak sayısı taşıyor")

    # ── K7 · ÖLÜ VARIŞ YOK ──────────────────────────────────────────────────
    dis_cagri = []
    for sw in (KOK / "CryptoHighway").rglob("*.swift"):
        if CEKIRDEK_DIZIN in sw.parents:
            continue
        if re.search(r"\bTollAheadCekirdegi\b|\bTollSahne\b|\bTollOkuma\b", yorumsuz(oku(sw))):
            dis_cagri.append(str(sw.relative_to(KOK)))
    uc_parkta = any("PARK-UC" in (k.get("niye", "") + k.get("kalem", "") + k.get("recete", ""))
                    or "Sunucu ucu" in k.get("kalem", "") for k in d.get("kalan", []))
    if dis_cagri and uc_parkta:
        ihlal("K7", f"uç PARK'ta ama çekirdek dışarıdan çağrılıyor: {dis_cagri}")
    if not uc_parkta and not dis_cagri:
        ihlal("K7", "uç park değil ama çekirdek hiçbir yerden çağrılmıyor — ölü varış")

    # ── K8 · KAZANILAN ≠ SATIN ALINAN ───────────────────────────────────────
    renk = oku(RENK)
    for token in ("brandGold", "tierPremium"):
        if not re.search(rf"static let {token}\b", renk):
            ihlal("K8", f"token Color.swift'te TANIMLI DEĞİL: {token}")
    if "tierPremium" in cekirdek:
        ihlal("K8", "çekirdekte tierPremium geçiyor — premium şerit kavşağın parçası değil")
    for kalem in d.get("metinler", []):
        if kalem.get("token") == "brandGold" and kalem["kimlik"] not in ("toll.ahead.cleared", "toll.mantra"):
            ihlal("K8", f"{kalem['kimlik']} altın giyiyor ama kazanılmış hâl değil")
    if not re.search(r'if case \.gecildi = hal \{ token = kazanimTokeni \}', cekirdek):
        ihlal("K8", "çekirdekte altın TEK YERDEN kurulmuyor")
    if d.get("ux", {}).get("satin_alim_tokeni") != "tierPremium":
        ihlal("K8", "UX bildirimi satın-alım token'ını adlandırmıyor")

    # ── K9 · SATILMAZ ───────────────────────────────────────────────────────
    satis_yuzeyi = (cekirdek + " " + " ".join(tum_oyuncu_metni)).lower()
    for kelime in YASAK_SATIS_EYLEMI:
        if kelime in satis_yuzeyi:
            ihlal("K9", f"satın alma eylemi izi: {kelime!r}")
    # Biçim jetonları ($ taşır) fiyat taramasından ÖNCE ayıklanır.
    fiyatsiz = re.sub(r"%\d+\$", " ", satis_yuzeyi)
    vurus = FIYAT_DESENI.search(fiyatsiz)
    if vurus:
        ihlal("K9", f"FİYAT izi (sayı + birim): {vurus.group(0)!r}")
    if d.get("satis", {}).get("satilir_mi") is not False:
        ihlal("K9", "bildirim satışı REDDETMİYOR")
    for alan, beklenen in (("sinav_bedeli", "YOK"), ("deneme_sayisi", "SINIRSIZ")):
        if d.get("satis", {}).get(alan) != beklenen:
            ihlal("K9", f"satis.{alan} != {beklenen}")

    # ── K10/K11 · SAHTE ACİLİYET + SAKİNLEŞTİRME ────────────────────────────
    dusuk = " ".join(tum_oyuncu_metni).lower()
    for kelime in YASAK_ACILIYET:
        if kelime in dusuk:
            ihlal("K10", f"sahte aciliyet sözcüğü: {kelime!r}")
    for kelime in YASAK_SAKINLESTIRME:
        if kelime in dusuk:
            ihlal("K11", f"sakinleştirme sözcüğü: {kelime!r}")

    # ── K12 · DİL PARİTESİ + [K] + BİÇİM JETONLARI ──────────────────────────
    if set(en_tablo) != set(tr_tablo):
        ihlal("K12", f"anahtar kümeleri AYRIŞIK: yalnız EN={sorted(set(en_tablo) - set(tr_tablo))} yalnız TR={sorted(set(tr_tablo) - set(en_tablo))}")
    for anahtar in set(en_tablo) & set(tr_tablo):
        if jetonlar(en_tablo[anahtar]) != jetonlar(tr_tablo[anahtar]):
            ihlal("K12", f"{anahtar} biçim jetonları AYRIŞIK: EN={jetonlar(en_tablo[anahtar])} TR={jetonlar(tr_tablo[anahtar])}")
    if en_tablo.get("toll.mantra") != tr_tablo.get("toll.mantra"):
        ihlal("K12", "[K] mantra TR'de ÇEVRİLMİŞ — kazanılmış cümle çevrilmez")
    for kalem in d.get("metinler", []):
        kimlik = kalem["kimlik"]
        if kimlik not in en_tablo:
            ihlal("K12", f"bildirimdeki kalem dizede YOK: {kimlik}")
            continue
        if en_tablo[kimlik] != kalem["enMetin"]:
            ihlal("K12", f"{kimlik} EN metni bildirimle AYRIŞIK")
        if kalem.get("trMetin") is not None and tr_tablo.get(kimlik) != kalem["trMetin"]:
            ihlal("K12", f"{kimlik} TR metni bildirimle AYRIŞIK")
    for kimlik in en_tablo:
        if kimlik not in benim:
            ihlal("K12", f"dizede SAHİPSİZ anahtar (bildirimde yok): {kimlik}")

    # ── K13 · HAREKET DÜRÜST ────────────────────────────────────────────────
    hareket = d.get("hareket", {})
    if hareket.get("durum") != "PARK-OLCUM":
        ihlal("K13", "hareket durumu PARK-OLCUM değil — taban kırmızıyken efekt açılamaz")
    if not PERF.is_file():
        ihlal("K13", "PARK-OLCUM iddiası var ama taban ölçüm DOSYASI yok")
    else:
        perf = oku(PERF)
        if "107" not in perf or "14,5" not in perf:
            ihlal("K13", "taban dosyası iddia edilen sayıları taşımıyor (107 fps · 14,5 ms/s)")
    if hareket.get("kare_butcesi_ms") is not None:
        ihlal("K13", "ölçülmemiş kare bütçesi SAYIYLA yazılmış")
    if len(hareket.get("kare_butcesi_gerekce", "")) < 80:
        ihlal("K13", "kare bütçesi park edilmiş ama GEREKÇESİ yazılı değil")
    if hareket.get("repeatForever") is not False:
        ihlal("K13", "repeatForever iddiası açık")
    if hareket.get("repeatForever") is False and hareket.get("onDisappearGerekir") is not False:
        ihlal("K13", "repeatForever yok ama onDisappear İDDİA EDİLİYOR — olmayan döngüyü durdurma taklidi")
    if "withAnimation(.easeInOut(duration:" in cekirdek_ham.replace(" ", "") or \
       re.search(r"withAnimation\(\s*\.(easeInOut|easeOut|linear|spring)", cekirdek):
        ihlal("K13", "çekirdekte doğrudan withAnimation kaçağı — Reduce Motion kapısı atlanıyor")
    for an in hareket.get("tasarlanan", []):
        if not an.get("reduce_motion_hali"):
            ihlal("K13", f"{an.get('an')} için Reduce Motion hâli yazılmamış")
        yol = an.get("rdl_yolu", "")
        if "RDLMotion" not in yol and "host" not in yol.lower():
            ihlal("K13", f"{an.get('an')} RDLMotion'dan geçmiyor: {yol}")

    # ── K14 · UX SÖZLEŞMESİ ─────────────────────────────────────────────────
    ux = d.get("ux", {})
    if ux.get("hedef_alani_pt", 0) < 44:
        ihlal("K14", "hedef alanı 44pt altında")
    if ux.get("voiceover_rolu") != "DÜĞME":
        ihlal("K14", "tap jesti VoiceOver'a DÜĞME demiyor")
    if ux.get("geri_sayim") is not False or ux.get("yaklasma_bildirimi") is not False:
        ihlal("K14", "geri sayım / yaklaşma bildirimi açık")
    for alan in ("bos_durum_kimligi", "park_durum_kimligi"):
        kimlik = ux.get(alan)
        if not kimlik:
            ihlal("K14", f"ux.{alan} yazılmamış")
    bos = ux.get("bos_durum_kimligi")
    if bos and bos not in en_tablo:
        ihlal("K14", f"boş durum anahtarı dizede YOK: {bos}")
    if f'static let hedefAlaniPt: CGFloat = {ux.get("hedef_alani_pt")}' not in cekirdek:
        ihlal("K14", "çekirdek hedef alanını taşımıyor")
    if ux.get("erisim_etiketi") is None and "toll.ahead.a11y" not in cekirdek:
        ihlal("K14", "VoiceOver etiketi çekirdekte adlandırılmamış")

    # ── K15 · SAF ÇEKİRDEK ÇALIŞIR ──────────────────────────────────────────
    sayac["swift_iddia"] = len(re.findall(r"^\s*dogrula\(", oku(SINAV), flags=re.M))
    if sayac["swift_iddia"] < 20:
        ihlal("K15", f"çekirdek sınavı yalnız {sayac['swift_iddia']} iddia taşıyor — kapsam yetersiz")
    with tempfile.TemporaryDirectory() as g:
        ikili = Path(g) / "sinav"
        derle = subprocess.run(
            ["xcrun", "swiftc", "-O", "-o", str(ikili), str(CEKIRDEK), str(SINAV)],
            capture_output=True, text=True,
        )
        if derle.returncode != 0:
            ihlal("K15", f"çekirdek DERLENMİYOR — derlenmeyen mutasyon/çekirdek kanıt değildir: {derle.stderr.strip().splitlines()[:2]}")
        else:
            kos = subprocess.run([str(ikili)], capture_output=True, text=True)
            if kos.returncode != 0:
                dusen = [s for s in kos.stdout.splitlines() if "🔴" in s]
                ihlal("K15", f"çekirdek sınavı DÜŞTÜ: {dusen[:3]}")

    # ── VAKUM ───────────────────────────────────────────────────────────────
    if sayac["kalem"] == 0 or sayac["dize"] == 0 or sayac["capa"] == 0 or sayac["olcu"] == 0:
        print("🔴 VAKUM — hiçbir kalem/dize/çapa/ölçü taranmadı; yeşil bu hâlde anlamsızdır")
        return 1

    if ihlaller:
        for i in ihlaller:
            print(f"🔴 {i}")
        print(f"\n🔴 {len(ihlaller)} İHLAL")
        return 1

    print(f"✅ TEMİZ — on beş yasa tutuyor · {sayac['kalem']} kalem · {sayac['dize']} dize · "
          f"{sayac['capa']} çapa · {sayac['olcu']} ölçü · çekirdek {sayac['swift_iddia']} iddiayla KOŞTU"
          + (" · strict" if strict else ""))
    return 0


if __name__ == "__main__":
    sys.exit(main())
