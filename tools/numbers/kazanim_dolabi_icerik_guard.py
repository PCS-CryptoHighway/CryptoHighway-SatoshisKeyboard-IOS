#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""THE PROOF LOCKER — kazanim-dolabi iOS içerik nöbeti (2026-09-11 · hat 21.6).

═══ NİYE VAR ═══════════════════════════════════════════════════════════════
Bu hat bir KOZMETİK DOLAP yazıyor ve kozmetik dolap bu türün en sömürüye açık
yüzeyidir. Referansın kendi dolabı bunu kanıtlıyor: komşu sekme çift sayaçla
kostüm satıyor, "Limit 1/1" tekil kıtlık kuruyor, koleksiyonun büyük kısmı
çekilişten geliyor ve kayıtta "ücretsiz ilerleme yolu görünmüyor" yazıyor.

Bizim dolabımızın sapabileceği yerler tek tek sayılabilir ve hepsinin nöbeti
burada:
  · kilitli karonun yanına bir satın alma kısayolu çizilebilir
  · satın alınan bir karo kazanılmışın altınını giyebilir
  · eşik istemciye yazılıp ÜÇÜNCÜ bir streak merdiveni doğabilir
  · HXP sunucudan değil sabitten okunup vitrin ile sunucu ayrışabilir
  · "son şans" dili girip sahte kıtlık kurulabilir
  · ölçülmemiş bir efekt "muhtemelen ucuz" diye eklenebilir
  · kardeşin cümlesi yeniden yazılıp iki yerde iki gerçek doğabilir
Yedisi de bu deponun YASAK listesinde ve yedisinin de yasası aşağıda.

⚠ BU NÖBET BİR İKİZ DEĞİLDİR. Kural SUNUCUDA durur (season.service.ts ·
orders.service.ts · daily-return.service.ts). Burada denetlenen şey iOS'a inen
AYNA ve iOS'un KENDİ sözleşmeleridir (görsel dil · hareket · UX · saf çekirdek ·
ikiz cümle yasağı). Ayna kaynağın peşinden gider; ters yönde yazım YASAK.

Denetlediği yüzey:
  ContentPacks/kazanim-dolabi/kazanim-dolabi-icerik.json   (iOS tek kaynak)
  ContentPacks/kazanim-dolabi/Locker.{en,tr}.strings.pending
  CryptoHighway/Components/Locker/KazanimDolabiCekirdegi.swift   (saf çekirdek)
  tools/kazanim-dolabi/dolap_cekirdek_sinav.swift               (ÇALIŞAN sınav)
  CryptoHighway/Extensions&Enums/Color.swift        (token GERÇEKTEN var mı)
  CryptoHighway/NewComponents/Common/StreakBadge.swift  (kanonik merdiven)
  CryptoHighway/Localization/{en,tr}.lproj/Localizable.strings  (devralınan ad)
  ContentPacks/kavsak-haritasi/Interchange.en.strings.pending   (kardeş hat)
  karne/perf-taban-2026-08-22/OLCUM.md              (hareket kapısının dayanağı)
  <sunucu>/src/features/{season,orders,daily-return}/*.ts · prisma/schema.prisma

═══ ON ALTI YASA + VAKUM ═══════════════════════════════════════════════════
 D1  KANALSIZ İÇERİK YOK — her ray bir kanal taşır; ray kümesi JSON · çekirdek ·
     `_kanal_kumesi` üçünde BİREBİR. Her metin kaleminin `kanal` alanı VAR ve
     bir rayı adlandırıyorsa o ray GERÇEKTEN tanımlı.
 D2  KANAL CANLI — her çapa ROLÜYLE bulunur (yorumlar ayıklanmış kaynakta),
     varlıkla değil. Sunucu deposu bulunamazsa KIRMIZI: bakılmayan yer yeşil
     sayılmaz.
 D3  ÜÇÜNCÜ MERDİVEN YOK — çekirdek ve dizeler HİÇBİR streak eşiği içermez
     (ne kanonik 7/30/90/365/730/1280, ne rakip 3/100); çekirdek basamakları
     PARAMETRE olarak alır. Kanonik merdiven StreakBadge.swift'te DURUYOR.
 D4  SAYI SUNUCUDAN — çekirdekte xpPerTier sabiti (400/1000) YOK; HXP
     `kademe × xpPerTier` ile türetilir; Gold tier-2 dersi JSON'da yazılı.
 D5  KAZANILAN ≠ SATIN ALINAN — üç hâl üç AYRI TOKEN; brandGold YALNIZ
     kazanılmışta; JSON ↔ çekirdek token'ları birebir; çekirdekte HAM HEX
     YOK (hex'in tek evi Color.swift) ve üç token oradan ÇÖZÜLÜP ayrı
     oldukları DOĞRULANIR.
 D6  SATILMAZ — fiyat · para birimi · SKU · pushPurchase · "buy/satın al" YOK;
     `premiumPurchasable` çekirdekte HİÇ OKUNMAZ; satis.satilir_mi false.
 D7  SAHTE ACİLİYET YOK — geri sayım / "son şans" / "yalnız bugün" / "süresi
     doluyor" sözlüğü iki dilde de taranır.
 D8  SAKİNLEŞTİRME YOK — "merak etme / acelesi yok / kolay olacak" sözlüğü.
     Zorluk bir bedel değil bir MÜLKİYET KANITIDIR.
 D9  DİL PARİTESİ + [K] — EN/TR anahtar kümeleri eşit; [K] damgalı satırlar
     iki dosyada BİREBİR aynı.
D10  BİÇİM JETONLARI — anahtar başına jeton ÇOKLU-KÜMESİ eşit (sıra serbest).
D11  AYNA ≡ ÇEKİRDEK — çekirdeğin ÜRETTİĞİ her anahtar iki dilde de GERÇEKTEN
     var; JSON metin kümesi EN dizeleriyle birebir.
D12  HAREKET DÜRÜST — PARK-OLCUM ⇒ taban dosyası VAR ve KIRMIZI; kare bütçesi
     null + gerekçe; doğrudan withAnimation kaçağı YOK; repeatForever yoksa
     onDisappear İDDİA EDİLMEZ; her tasarlanan an RDLMotion'dan geçer.
D13  UX SÖZLEŞMESİ — 44pt çekirdekte VE JSON'da; VoiceOver DÜĞME; boş durum
     anahtarları dizelerde GERÇEKTEN var; geri sayım/yaklaşma bildirimi kapalı.
D14  LFA DONUK — çekirdekte SwiftUI/Timer/TimelineView/Canvas/repeatForever/
     Gesture YOK; tap_zone_temasi 0.
D15  İKİZ CÜMLE YOK — devralınan anahtar bu hattın dizelerinde YENİDEN
     TANIMLANMAZ; her devralınan cümle SAHİBİNDE birebir bulunur.
D16  SAF ÇEKİRDEK ÇALIŞIR — çekirdek + sınav `swiftc` ile DERLENİR ve
     ÇALIŞTIRILIR; çıkış 0 değilse KIRMIZI. Derlenmeyen çekirdek kanıt değildir.
VAKUM  hiçbir kalem/dize/çapa/hâl/ray taranmadıysa yeşil ANLAMSIZDIR ⇒ KIRMIZI.
"""

from __future__ import annotations

import json
import re
import subprocess
import sys
import tempfile
from collections import Counter
from pathlib import Path
from typing import Optional

# ⚠ `--kok <yol>`: mutasyon sınavı KOPYA bir ağaç üzerinde koşar, canlı ağaçta
# DEĞİL. Bu turda iki hat daha paralel koşuyor; gerçek dosyaları mutasyona
# uğratıp geri yazmak, başka bir ajanın ortasına düşmek demektir. Kopya ağaç
# bu riski YAPISAL olarak kaldırır — kurtarmaya gerek kalmaz çünkü canlı
# dosyaya hiç dokunulmaz.
def _kok_sec() -> Path:
    if "--kok" in sys.argv:
        return Path(sys.argv[sys.argv.index("--kok") + 1]).resolve()
    return Path(__file__).resolve().parents[2]


KOK = _kok_sec()
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from rdl_tokenlari import pro_hex as _pro_hex  # noqa: E402  (M1-B1 · tema-indeksli token çözücüsü)

# 🔴 `.strings` AYRIŞTIRICISI TEK KAYNAKTAN GELİR — kendi regex'imle değil.
#
# İlk hâlim kendi desenini taşıyordu ve `nobet_strings_capasi_guard` onu
# ADIMLA yakaladı: çıpasız desen YORUMLANMIŞ kayıtları CANLI sayar. Canlı
# sözlükte bunun ölçülmüş bedeli var — EN 8 · TR 8 ölü anahtar.
# `strings_kayitlari` satır başına ÇIPALIDIR (`^[ \t]*"key"`), yani
# `// "olu" = "B";` sayılmaz.
#
# ⚠ AMA ÇIPA TEK BAŞINA BU HATTA YANLIŞ CEVAP VERİR: bu paketin doktrin
# damgaları `/* [K] */ "locker.title" = "…";` biçimindedir ve anahtar satır
# başında DEĞİLDİR. Çıpalı desene ham metni vermek üç damgayı SESSİZCE
# düşürürdü — yani kusuru düzeltirken ikincisini doğururdu.
# Çözüm ikisini birden korur: önce `yorumsuz` (blok yorumu AYNI UZUNLUKTA
# boşlukla değiştirir, sütun hizası bozulmaz), sonra çıpalı ayrıştırıcı.
#   `/* [K] */ "a" = "b";`  → `          "a" = "b";`  → SAYILIR  ✅
#   `// "olu" = "B";`       → `                     `  → SAYILMAZ ✅
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import strings_kayitlari, yorumsuz  # noqa: E402

PAKET = KOK / "ContentPacks/kazanim-dolabi"
ICERIK = PAKET / "kazanim-dolabi-icerik.json"
EN = PAKET / "Locker.en.strings.pending"
TR = PAKET / "Locker.tr.strings.pending"
CEKIRDEK = KOK / "CryptoHighway/Components/Locker/KazanimDolabiCekirdegi.swift"
SINAV = KOK / "tools/kazanim-dolabi/dolap_cekirdek_sinav.swift"
RENK = KOK / "CryptoHighway/Extensions&Enums/Color.swift"
MERDIVEN = KOK / "CryptoHighway/NewComponents/Common/StreakBadge.swift"
PERF = KOK / "karne/perf-taban-2026-08-22/OLCUM.md"
CANLI_EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
KARDES_EN = KOK / "ContentPacks/kavsak-haritasi/Interchange.en.strings.pending"

SUNUCU_ADAYLARI = [
    Path.home() / "Documents/CryptoH1/CryptoHighwayServer",
    Path.home() / "Documents/CryptoH1/CryptoHighwayServer",
]

ihlaller: list[str] = []
sayac = {"kalem": 0, "dize": 0, "capa": 0, "hal": 0, "ray": 0}


def ihlal(yasa: str, detay: str) -> None:
    ihlaller.append(f"{yasa} — {detay}")


def oku(p: Path) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError:
        return ""


def dize_coz(metin: str) -> dict[str, str]:
    """CANLI `.strings` kayıtları — yorumlanmış olanlar SAYILMAZ.

    İki aşama ve ikisi de gerekli (gerekçe dosya başında):
      1. `yorumsuz` → yorumlar aynı uzunlukta boşluğa iner (hiza korunur)
      2. `strings_kayitlari` → satır başına ÇIPALI tek-kaynak ayrıştırıcı
    """
    return strings_kayitlari(yorumsuz(metin))


def damgali_satirlar(metin: str) -> dict[str, str]:
    """[K] işaretli satırların anahtar → değer eşlemesi.

    ⚠ İKİNCİ BİR AYRIŞTIRICI YAZMAZ — `dize_coz`u SATIR SATIR çağırır.
    Kendi regex'ini taşısaydı `nobet_strings_capasi_guard` onu yine adıyla
    yakalardı ve haklı olurdu: bir sözlüğün iki ayrıştırıcısı, iki gerçektir.
    """
    d: dict[str, str] = {}
    for satir in metin.splitlines():
        if "[K]" in satir:
            d.update(dize_coz(satir))
    return d


JETON = re.compile(r"%(?:\d+\$)?[@dfs]")


def jetonlar(s: str) -> Counter:
    return Counter(JETON.findall(s))


def boslugu_sik(s: str) -> str:
    """Ardışık boşlukları tek boşluğa indir — çapa araması biçimlendiriciye
    dayanıklı olsun ama LİTERAL kalsın."""
    return re.sub(r"\s+", " ", s).strip()


# 🔴 PARA TARAMASI — İKİ AŞAMA: ÖNCE SINIFLANDIR, SONRA ARA.
#
# İlk hâl çıplak `$` arıyordu ve ÜÇ yerde yanlış kırmızı verdi. İkinci hâl
# `$` + rakam arıyordu ve YİNE iki yerde yanlış kırmızı verdi. Yanılttığı
# şeyler her seferinde AYNI iki sınıftı ve ikisi de para değildi:
#     · Swift kapanış argümanı      `$0`, `$1`
#     · yerelleştirme biçim jetonu  `%1$@`, `%2$d`
# "Ham sayı yanıltır": bir `$` ÖNCE sınıflandırılır, sonra sayılır.
#
# ⚠ VE TARAMA GEVŞETİLMEDİ, DARALTILDI: gerçek bir fiyat ("$4.99") hâlâ
# kırmızıdır — çünkü o bir biçim jetonu da değil bir kapanış argümanı da.
PARA = re.compile(r"[$€₺]\s?\d|\d\s?[$€₺]|\bUSD\b|\bEUR\b|\bTRY\b")


def para_bulgusu(govde: str) -> Optional[str]:
    """Biçim jetonlarını AYIKLADIKTAN sonra para ara."""
    temiz = JETON.sub(" ", govde)
    m = PARA.search(temiz)
    return m.group(0) if m else None


def swift_dize_literalleri(kaynak: str) -> str:
    """Swift kaynağındaki dize literallerini birleştir.

    Kodda para ancak bir DİZE olarak görünür; `$0` bir kapanış argümanıdır ve
    dize değildir. Bu yüzden çekirdekte para yalnız literallerde aranır —
    kapsam daraltması bir muafiyet değil, doğru yere bakmaktır.
    """
    return " ".join(re.findall(r'"((?:[^"\\\n]|\\.)*)"', kaynak))


def sunucu_kokunu_sec(capalar: list[dict]) -> Optional[Path]:
    """En çok çapayı ÇÖZEN kökü seç — 'ilk var olan' değil.

    Dosya yalnız worktree'de duruyorsa "ilk var olan kök" ana depoyu seçer ve
    çapa bulunamaz; nöbet o zaman GERÇEK bir kusuru değil YANLIŞ BİR KÖKÜ
    bildirir. Bu yüzden kökler puanlanır.
    """
    en_iyi, en_iyi_puan = None, -1
    for kok in SUNUCU_ADAYLARI:
        if not kok.exists():
            continue
        puan = sum(1 for c in capalar if c.get("depo") == "sunucu" and (kok / c["dosya"]).exists())
        if puan > en_iyi_puan:
            en_iyi, en_iyi_puan = kok, puan
    return en_iyi if en_iyi_puan > 0 else None


# ══════════════════════════════════════════════════════════════════════════
def main() -> int:
    icerik_ham = oku(ICERIK)
    if not icerik_ham:
        ihlal("D0", f"tek kaynak OKUNAMADI: {ICERIK}")
        return bitir()
    try:
        d = json.loads(icerik_ham)
    except json.JSONDecodeError as e:
        ihlal("D0", f"tek kaynak BOZUK JSON: {e}")
        return bitir()

    en_ham, tr_ham = oku(EN), oku(TR)
    cek_ham = oku(CEKIRDEK)
    cek = yorumsuz(cek_ham)
    en, tr = dize_coz(en_ham), dize_coz(tr_ham)
    sayac["dize"] = len(en) + len(tr)

    raylar = d.get("raylar", [])
    metinler = d.get("metinler", [])
    haller = d.get("haller", [])
    capalar = d.get("_kanit", {}).get("capalar", [])
    sayac["kalem"] = len(metinler)
    sayac["ray"] = len(raylar)
    sayac["hal"] = len(haller)

    # ── D1 KANALSIZ İÇERİK YOK ────────────────────────────────────────────
    ray_kodlari = {r.get("kod") for r in raylar}
    bildirilen = set(d.get("_kanal_kumesi", []))
    if ray_kodlari != bildirilen:
        ihlal("D1", f"ray kümesi ↔ _kanal_kumesi ayrıştı: {sorted(ray_kodlari)} vs {sorted(bildirilen)}")
    # Çekirdeğin kendi enum'u da AYNI kümeyi vermeli.
    cek_raylar = set(re.findall(r"^\s*case (nobet|kavsak|muhur)\s*$", cek, re.M))
    if cek_raylar != ray_kodlari:
        ihlal("D1", f"çekirdek ray kümesi ayrıştı: {sorted(cek_raylar)} vs {sorted(ray_kodlari)}")
    for r in raylar:
        if not r.get("kanalKaynagi"):
            ihlal("D1", f"ray '{r.get('kod')}' KANALSIZ — kanalı olmayan içerik ölü içeriktir")
        if not r.get("rolCapasi"):
            ihlal("D1", f"ray '{r.get('kod')}' rol çapası TAŞIMIYOR (varlık ≠ işlev)")
    for m in metinler:
        if "kanal" not in m:
            ihlal("D1", f"metin '{m.get('kimlik')}' kanal alanı TAŞIMIYOR")
            continue
        k = m["kanal"]
        if k != "—" and k not in ray_kodlari:
            ihlal("D1", f"metin '{m.get('kimlik')}' TANIMSIZ kanal adlandırıyor: {k}")

    # ── D2 KANAL CANLI ────────────────────────────────────────────────────
    sunucu = sunucu_kokunu_sec(capalar)
    if sunucu is None:
        ihlal("D2", "sunucu deposu BULUNAMADI — bakılmayan yer yeşil sayılmaz")
    for c in capalar:
        kok = sunucu if c.get("depo") == "sunucu" else KOK
        if kok is None:
            continue
        yol = kok / c["dosya"]
        sayac["capa"] += 1
        if not yol.exists():
            ihlal("D2", f"kanal kaynağı YOK: {c['dosya']} (ray={c.get('ray')})")
            continue
        govde = yorumsuz(oku(yol))
        # Sembol bir ROL'dür: kaynağın İÇİNDE, yorumda değil.
        #
        # ⚠ TAM LİTERAL ARANIR, İLK JETON DEĞİL. İlk denemede sembol
        # `[({\s]` ile bölünüyordu; `static let milestones` çapası "static"e
        # iniyor ve HER Swift dosyasında bulunuyordu. Bir çapa, her yerde
        # bulunuyorsa çapa değildir. Boşluk normalize edilir (biçimlendirici
        # satırı sarabilir), gerisi BİREBİR.
        if boslugu_sik(c["sembol"]) not in boslugu_sik(govde):
            ihlal("D2", f"çapa ROLÜYLE bulunamadı: '{c['sembol']}' ∉ {c['dosya']}")
    # Rayın kendi rolü de kaynağında bulunmalı.
    for r in raylar:
        if sunucu is None:
            break
        yol = sunucu / r["kanalKaynagi"]
        if not yol.exists():
            ihlal("D2", f"ray '{r['kod']}' kanal dosyası YOK: {r['kanalKaynagi']}")
        elif r["rolCapasi"] not in yorumsuz(oku(yol)):
            ihlal("D2", f"ray '{r['kod']}' rolü kaynağında YOK: '{r['rolCapasi']}'")

    # ── D3 ÜÇÜNCÜ MERDİVEN YOK ────────────────────────────────────────────
    KANONIK = [7, 30, 90, 365, 730, 1280]
    RAKIP = [3, 100]  # AchievementsViewModel'in ikinci merdiveni
    merdiven_ham = oku(MERDIVEN)
    if "static let milestones: [Int] = [7, 30, 90, 365, 730, 1280]" not in merdiven_ham:
        ihlal("D3", "kanonik merdiven StreakBadge.swift'te BULUNAMADI — dayanak kaydı")
    # Çekirdek basamakları PARAMETRE almalı.
    if "basamaklar: [Int]" not in cek:
        ihlal("D3", "çekirdek basamakları PARAMETRE olarak almıyor — eşik içeride doğar")
    for sayi in KANONIK + RAKIP:
        if re.search(rf"(?<![\w.]){sayi}(?![\w.])", cek):
            ihlal("D3", f"çekirdekte ÇIPLAK streak eşiği: {sayi} — üçüncü merdiven tohumu")
    for ad, sozluk in (("EN", en), ("TR", tr)):
        for anahtar, deger in sozluk.items():
            for sayi in KANONIK + RAKIP:
                if re.search(rf"(?<![\w%$]){sayi}(?![\w])", deger):
                    ihlal("D3", f"{ad} dizesinde ÇIPLAK eşik: {anahtar} → {sayi}")

    # ── D4 SAYI SUNUCUDAN ─────────────────────────────────────────────────
    for sabit in (400, 1000):
        if re.search(rf"(?<![\w.]){sabit}(?![\w.])", cek):
            ihlal("D4", f"çekirdekte HXP sabiti: {sabit} — sayı SUNUCUDAN okunur")
    if "xpPerTier" not in cek:
        ihlal("D4", "çekirdek xpPerTier'ı hiç OKUMUYOR — eşik nereden geliyor?")
    if "kademe * xpPerTier" not in cek:
        ihlal("D4", "HXP `kademe × xpPerTier` ile TÜRETİLMİYOR")
    egri = d.get("_kanit", {}).get("kazanim_egrisi", {})
    if "xpPerTier" not in json.dumps(egri, ensure_ascii=False):
        ihlal("D4", "kazanım eğrisi sunucudan-okuma hükmünü YAZMIYOR (Gold tier-2 dersi)")

    # ── D5 KAZANILAN ≠ SATIN ALINAN ───────────────────────────────────────
    # 🔴 HEX'İN TEK EVİ Color.swift'TİR.
    #
    # İlk hâlde hem çekirdek hem JSON ham hex taşıyordu ve nöbet ikisini
    # KARŞILAŞTIRIYORDU — yani iki KOPYAYI birbirine onaylatıyordu. İkisi de
    # aynı anda eskiyebilirdi ve nöbet yeşil kalırdı. `kanon_hex_guard` bunu
    # bağımsız olarak yakaladı ("ham kopya ARTTI 3 > taban 0").
    # Bugünkü hâl: çekirdek TOKEN ADI taşır, hex'i nöbet Color.swift'ten
    # ÇÖZER. Böylece `kervanAltini` yarın değişirse yeni değer kendiliğinden
    # gelir; ayrışacak bir kopya kalmaz.
    renk_ham = oku(RENK)
    tok_json = {h["kod"]: h["token"] for h in haller}
    # ⚠ Swift'te `case .kazanilmis:` — NOKTALI. Noktasız desen hiç eşleşmez ve
    # BOŞ sözlük "üç token de ayrı değil" diye KIRMIZI verir: doğru sebeple
    # değil YANLIŞ sebeple. Boş eşleşme bir bulgu değil bir körlüktür.
    tok_cek = dict(re.findall(
        r'case \.?(kazanilmis|satinAlinmis|kilitli):\s*return "([A-Za-z][A-Za-z0-9]*)"', cek))
    if not tok_cek:
        ihlal("D5", "çekirdekten HİÇ token okunamadı — nöbet kör (vakum)")
    if tok_json != tok_cek:
        ihlal("D5", f"JSON ↔ çekirdek token ayrıştı: {tok_json} vs {tok_cek}")
    if len(set(tok_cek.values())) != 3:
        ihlal("D5", f"üç hâl ÜÇ AYRI token taşımıyor: {tok_cek}")
    if tok_cek.get("satinAlinmis") == tok_cek.get("kazanilmis"):
        ihlal("D5", "SATIN ALINAN kazanılmışın dilini giydi — iki dil asla buluşamaz")
    if tok_cek.get("kazanilmis") != "brandGold":
        ihlal("D5", f"kanıt rozeti brandGold DEĞİL: {tok_cek.get('kazanilmis')}")
    # Ham hex çekirdekte KALMAMALI (kanon_hex yasası).
    for ham in re.findall(r'"([0-9A-Fa-f]{6})"', cek):
        ihlal("D5", f"çekirdekte HAM HEX: {ham} — renk token'dan gelir")
    # Token'lar GERÇEKTEN tanımlı mı ve çözülen hex'ler AYRI mı?
    cozulen: dict[str, str] = {}
    for kod, tok in tok_cek.items():
        # M1-B1 (2026-09-21): tema-indeksli token'ın şekli `static let` değil;
        # hex'i ortak çözücü verir (Pro = bugünkü görünüm).
        kanon = _pro_hex(tok + "Hex") or _pro_hex(tok)
        if not kanon:
            ihlal("D5", f"token Color.swift'te ÇÖZÜLEMEDİ: {tok}")
        else:
            cozulen[kod] = kanon
    if cozulen and len(set(cozulen.values())) != len(cozulen):
        ihlal("D5", f"iki token AYNI hex'e çözülüyor — görsel dil buluştu: {cozulen}")

    # ── D6 SATILMAZ ───────────────────────────────────────────────────────
    SATIS = ["pushPurchase", "SKU", "productId", "StoreKit", "IAPManager",
             "buy now", "satın al", "fiyat", "gem ile", "unlock for"]
    for ad, govde in (("çekirdek", cek), ("EN", " ".join(en.values())), ("TR", " ".join(tr.values()))):
        for s in SATIS:
            if s.lower() in govde.lower():
                ihlal("D6", f"{ad} içinde SATIŞ dili: '{s}'")
    # Para: dizelerde doğrudan, çekirdekte YALNIZ dize literallerinde.
    for ad, govde in (("çekirdek", swift_dize_literalleri(cek)),
                      ("EN", " ".join(en.values())),
                      ("TR", " ".join(tr.values()))):
        bulgu = para_bulgusu(govde)
        if bulgu:
            ihlal("D6", f"{ad} içinde PARA BİRİMİ: '{bulgu}'")
    if "premiumPurchasable" in cek:
        ihlal("D6", "çekirdek `premiumPurchasable` OKUYOR — dolabı satış kanalına çeviren en kısa yol")
    if d.get("satis", {}).get("satilir_mi") is not False:
        ihlal("D6", "satis.satilir_mi false DEĞİL")
    if d.get("ux", {}).get("satin_alma_kisayolu") is not False:
        ihlal("D6", "ux.satin_alma_kisayolu false DEĞİL — kilitli karonun yanına kısayol çizilmez")
    if d.get("premium_karo_kurali", {}).get("sahipsiz_premium_cizilir_mi") is not False:
        ihlal("D6", "sahipsiz PREMIUM karo çizilebilir bildirildi")
    if "if odemeli && !satir.alindi { return nil }" not in cek:
        ihlal("D6", "sahipsiz PREMIUM karo YAPISAL olarak elenmiyor — bayrak yetmez")

    # ── D7 SAHTE ACİLİYET YOK ─────────────────────────────────────────────
    ACELE = ["last chance", "son şans", "only today", "yalnız bugün", "sadece bugün",
             "expires", "süresi doluyor", "countdown", "geri sayım", "hurry", "acele et",
             "limited time", "sınırlı süre", "kaçırma"]
    for ad, govde in (("EN", " ".join(en.values())), ("TR", " ".join(tr.values()))):
        for s in ACELE:
            if s.lower() in govde.lower():
                ihlal("D7", f"{ad} içinde SAHTE ACİLİYET: '{s}'")
    for alan in ("geri_sayim", "yaklasma_bildirimi", "sureli_rotasyon"):
        if d.get("ux", {}).get(alan) is not False:
            ihlal("D7", f"ux.{alan} false DEĞİL")

    # ── D8 SAKİNLEŞTİRME YOK ──────────────────────────────────────────────
    SAKIN = ["don't worry", "no rush", "take your time", "merak etme", "acelesi yok",
             "kolay olacak", "endişelenme", "it's easy", "kolayca"]
    for ad, govde in (("EN", " ".join(en.values())), ("TR", " ".join(tr.values()))):
        for s in SAKIN:
            if s.lower() in govde.lower():
                ihlal("D8", f"{ad} içinde SAKİNLEŞTİRME dili: '{s}' — zorluk bir MÜLKİYET KANITIDIR")

    # ── D9 DİL PARİTESİ + [K] ─────────────────────────────────────────────
    if set(en) != set(tr):
        ihlal("D9", f"EN/TR anahtar kümesi ayrıştı: EN-TR={sorted(set(en)-set(tr))} TR-EN={sorted(set(tr)-set(en))}")
    dk_en, dk_tr = damgali_satirlar(en_ham), damgali_satirlar(tr_ham)
    if set(dk_en) != set(dk_tr):
        ihlal("D9", f"[K] damga kümesi ayrıştı: {sorted(set(dk_en) ^ set(dk_tr))}")
    for k in set(dk_en) & set(dk_tr):
        if dk_en[k] != dk_tr[k]:
            ihlal("D9", f"[K] damgası ÇEVRİLMİŞ: {k} → EN='{dk_en[k]}' TR='{dk_tr[k]}'")
    if not dk_en:
        ihlal("D9", "hiç [K] damgası YOK — doktrin damgası taşımayan bir kimlik")

    # ── D10 BİÇİM JETONLARI ───────────────────────────────────────────────
    for k in set(en) & set(tr):
        if jetonlar(en[k]) != jetonlar(tr[k]):
            ihlal("D10", f"jeton çoklu-kümesi ayrıştı: {k} → EN={dict(jetonlar(en[k]))} TR={dict(jetonlar(tr[k]))}")

    # ── D11 AYNA ≡ ÇEKİRDEK ───────────────────────────────────────────────
    cek_anahtarlar = set(re.findall(r'"(locker\.[A-Za-z0-9_.]+)"', cek))
    if not cek_anahtarlar:
        ihlal("D11", "çekirdek HİÇ anahtar üretmiyor — vakum")
    for k in sorted(cek_anahtarlar):
        if k not in en:
            ihlal("D11", f"çekirdeğin ürettiği anahtar EN dizelerinde YOK: {k}")
        if k not in tr:
            ihlal("D11", f"çekirdeğin ürettiği anahtar TR dizelerinde YOK: {k}")
    json_kimlikler = {m["kimlik"] for m in metinler}
    if json_kimlikler != set(en):
        ihlal("D11", f"JSON ↔ EN dize kümesi ayrıştı: JSON-EN={sorted(json_kimlikler-set(en))} EN-JSON={sorted(set(en)-json_kimlikler)}")
    for m in metinler:
        if m.get("enMetin") and en.get(m["kimlik"]) != m["enMetin"]:
            ihlal("D11", f"JSON enMetin ↔ dize ayrıştı: {m['kimlik']}")

    # ── D12 HAREKET DÜRÜST ────────────────────────────────────────────────
    h = d.get("hareket", {})
    if h.get("durum") == "PARK-OLCUM":
        perf = oku(PERF)
        if not perf:
            ihlal("D12", "PARK-OLCUM ama taban ölçüm dosyası YOK — park neye dayanıyor?")
        else:
            t = h.get("taban_olcumu", {})
            if not (t.get("min_fps", 999) < t.get("kapi_fps", 0) or t.get("hitch_ms_s", 0) > t.get("kapi_hitch_ms_s", 999)):
                ihlal("D12", "PARK-OLCUM ama bildirilen taban KIRMIZI DEĞİL — park gerekçesiz")
        if h.get("kare_butcesi_ms") is not None:
            ihlal("D12", "PARK-OLCUM ama kare bütçesi SAYI taşıyor — ölçülmemiş maliyet uydurulamaz")
        if not h.get("kare_butcesi_gerekce"):
            ihlal("D12", "kare bütçesi null ama GEREKÇESİ yok")
    if "withAnimation(.easeInOut(duration:" in cek or "withAnimation(.easeInOut(duration:" in oku(SINAV):
        ihlal("D12", "doğrudan withAnimation kaçağı — Reduce Motion kapısını ATLAR")
    if h.get("repeatForever") is False and h.get("onDisappearGerekir") is True:
        ihlal("D12", "repeatForever YOK ama onDisappear İDDİA EDİLİYOR — olmayan döngüyü durdurma taklidi")
    for t in h.get("tasarlanan", []):
        if t.get("ship") == "BAĞLANMAZ":
            continue
        if "RDLMotion" not in (t.get("rdl_yolu") or ""):
            ihlal("D12", f"tasarlanan an RDLMotion'dan GEÇMİYOR: {t.get('an')}")
        if not t.get("reduce_motion_hali"):
            ihlal("D12", f"tasarlanan anın Reduce Motion hâli YAZILMAMIŞ: {t.get('an')}")
        if not t.get("yasam_dongusu"):
            ihlal("D12", f"tasarlanan anın yaşam döngüsü YAZILMAMIŞ: {t.get('an')}")
    if not h.get("tasarlanan"):
        ihlal("D12", "hiç hareket tasarlanmamış — vakum")

    # ── D13 UX SÖZLEŞMESİ ─────────────────────────────────────────────────
    ux = d.get("ux", {})
    if ux.get("hedef_alani_pt", 0) < 44:
        ihlal("D13", f"hedef alanı 44pt ALTINDA: {ux.get('hedef_alani_pt')}")
    if "hedefAlaniPt: Double = 44" not in cek:
        ihlal("D13", "çekirdek 44pt tabanını ÇİVİLEMİYOR")
    if ux.get("voiceover_rolu") != "DÜĞME":
        ihlal("D13", "tap jesti VoiceOver'a DÜĞME DEMİYOR")
    for alan in ("bos_durum_kimligi",):
        for k in re.findall(r"locker\.[A-Za-z0-9_.]+", ux.get(alan, "")):
            if k not in en or k not in tr:
                ihlal("D13", f"boş durum anahtarı dizelerde YOK: {k}")
    if not ux.get("bos_durum_hukmu"):
        ihlal("D13", "boş durum HÜKMÜ yazılmamış — boşluk dürüst hâlin yerini alamaz")

    # ── D14 LFA DONUK ─────────────────────────────────────────────────────
    for yasak in ("import SwiftUI", "Timer", "TimelineView", "Canvas", "repeatForever",
                  "Gesture", "onTapGesture", "@State"):
        if yasak in cek:
            ihlal("D14", f"saf çekirdek KİRLENDİ: '{yasak}' — LFA donuk, çekirdek saf")
    if d.get("hareket", {}).get("tap_zone_temasi") != 0:
        ihlal("D14", "tap_zone_temasi 0 DEĞİL — tap zone'a jest ASLA (iki revert emsali)")

    # ── D15 İKİZ CÜMLE YOK ────────────────────────────────────────────────
    devralinan = d.get("_ikiz_degil", {}).get("devralinan_anahtarlar", [])
    if not devralinan:
        ihlal("D15", "devralınan anahtar listesi BOŞ — ray adları nereden geliyor?")
    for dv in devralinan:
        k = dv["anahtar"]
        if k in en or k in tr:
            ihlal("D15", f"devralınan anahtar bu hatta YENİDEN TANIMLANDI: {k}")
        sahip = KOK / dv["sahip"]
        if not sahip.exists():
            ihlal("D15", f"devralınan anahtarın SAHİBİ yok: {dv['sahip']}")
            continue
        sahip_dizeler = dize_coz(oku(sahip))
        if sahip_dizeler.get(k) != dv["cumle_EN"]:
            ihlal("D15", f"devralınan cümle sahibinde BİREBİR bulunamadı: {k} → '{dv['cumle_EN']}'")
    # Rayların adAnahtari da devralınan kümede olmalı.
    devralinan_kume = {dv["anahtar"] for dv in devralinan}
    for r in raylar:
        if r.get("adAnahtari") not in devralinan_kume:
            ihlal("D15", f"ray '{r.get('kod')}' adı DEVRALINMIYOR: {r.get('adAnahtari')}")

    # ── D16 SAF ÇEKİRDEK ÇALIŞIR ──────────────────────────────────────────
    if "--hizli" not in sys.argv:
        with tempfile.TemporaryDirectory() as tmp:
            ikili = Path(tmp) / "dolap_sinav"
            try:
                yap = subprocess.run(
                    ["xcrun", "swiftc", "-O", "-o", str(ikili), str(CEKIRDEK), str(SINAV)],
                    capture_output=True, text=True, timeout=300,
                )
            except (OSError, subprocess.TimeoutExpired) as e:
                ihlal("D16", f"derleme ÇALIŞTIRILAMADI: {e}")
            else:
                if yap.returncode != 0:
                    ihlal("D16", f"çekirdek DERLENMEDİ — derlenmeyen kanıt kanıt değildir: {yap.stderr.strip()[:400]}")
                else:
                    kos = subprocess.run([str(ikili)], capture_output=True, text=True, timeout=120)
                    if kos.returncode != 0:
                        ihlal("D16", f"çekirdek sınavı DÜŞTÜ: {(kos.stderr or kos.stdout).strip()[:500]}")
                    elif "YESIL" not in kos.stdout:
                        ihlal("D16", f"sınav yeşil DEMEDİ: {kos.stdout.strip()[:200]}")

    # ── VAKUM ─────────────────────────────────────────────────────────────
    for ad, n in sayac.items():
        if n == 0:
            ihlal("VAKUM", f"hiç {ad} taranmadı — yeşil ANLAMSIZDIR (aracın başarısızlığı başarısıyla aynı şekle sahip olamaz)")

    return bitir()


def bitir() -> int:
    if ihlaller:
        print("KIRMIZI — kazanim-dolabi içerik nöbeti")
        for i in ihlaller:
            print(f"  ✗ {i}")
        return 1
    print("YESIL — kazanim-dolabi içerik nöbeti")
    print(f"  taranan: {sayac['kalem']} kalem · {sayac['dize']} dize · "
          f"{sayac['capa']} çapa · {sayac['ray']} ray · {sayac['hal']} hâl")
    return 0


if __name__ == "__main__":
    sys.exit(main())
