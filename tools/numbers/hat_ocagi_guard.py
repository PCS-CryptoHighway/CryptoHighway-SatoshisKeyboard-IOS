#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""LINE DEPTH — HAT DERİNLİĞİ · iOS içerik + davranış nöbeti (2026-09-10 · 21.6 · hat-ocagi).

═══ NİYE VAR ═══════════════════════════════════════════════════════════════
Sunucu tarafı ZATEN çivili: `tests/icerik/hat-derinligi-nobet.test.ts`
(12 yasa, 47 test, 8 mutasyon + kontrol, karne TAM). Bu nöbet ONUN İKİZİ
DEĞİLDİR: iOS'a inen AYNAYI ve iOS'un KENDİ davranışını çiviler —
çekirdek `swiftc` ile DERLENİR ve ÇALIŞTIRILIR; "min( var mı" sorulmaz,
250 zincir + 3 gün → 3 düğüm ölçülür.

Denetlediği yüzey:
  CryptoHighway/Components/Identity/HatDerinligiCekirdegi.swift   (saf çekirdek)
  CryptoHighway/Components/Identity/LineDepthRail.swift           (okuma şeridi)
  tools/hat-ocagi/hat_derinligi_sinav.swift                       (çalışan sınav)
  ContentPacks/hat-ocagi-strings.{en,tr}.strings                  (kanonik dize bloğu)
  CryptoHighway/Localization/{en,tr}.lproj/Localizable.strings(dict)  (canlı tablo)
  CryptoHighway/View/Main/Profile/ProfileSubViews/Inventory.swift (yüzey: CODEX satırı)
  CryptoHighway/Components/Identity/IdentityAppearanceSlot.swift  (eşik aynası `ustaEsik`)
  CryptoHighway/*.storekit                                        (satılmazlık)
  <sunucu>/src/content/hat-ocagi/hat-ocagi.icerik.ts              (tek gerçek kaynak)
  <sunucu>/src/features/user/item/identity-mastery.service.ts     (GILD_THRESHOLD)

═══ ON İKİ YASA + VAKUM ════════════════════════════════════════════════════
 Y1  KANALSIZ İÇERİK YOK      — şerit iki kanal cümlesini (fuel · ceiling) hem
                                görünür hem VoiceOver'da basar; paket ikisini taşır.
 Y2  KAZANILAN ≠ SATIN ALINAN — `Color.brandGold` şeritte YALNIZ `renk(_:)` içinde;
                                çekirdek sınavı: satın alınan/karışım → NÖTR.
 Y3  TAVAN SATILAMAZ          — tavan yalnız `currentStreak`; `paidTier`/`signalLevel`/
                                abonelik adları kodda YOK; mandal İŞLER (sınav).
 Y4  AYNA ≡ KAYNAK            — paket dizeleri, [K] kademe/mantralar ve merdiven
                                sunucu bildirimiyle birebir; bilinmeyen anahtar yok.
 Y5  EŞİK TEK KAYNAK          — kodda literal 25 YOK; şerit `IdentityAppearanceSlot.ustaEsik`
                                geçirir; `ustaEsik` == sunucu `GILD_THRESHOLD` == `HAT_DUGUM_MALIYETI`.
 Y6  SATILMAZ                 — `SATIS.yasakKodlar` hiçbir .storekit'te yok; kodda StoreKit yok.
 Y7  ÖLÇÜSÜZ HAREKET GİRMEZ   — `ÖLÇÜM BORCU` çapası var; hareket sembolü/zamanlayıcı YOK;
                                ham `withAnimation(.easeInOut…)` ASLA.
 Y8  YÜZEY BAĞLI + DOKUNUŞ    — `LineDepthRail(` `codexRow` içinde; tek hedef `Button`,
                                ≥44pt, etiket + ipucu; jest yok; yeni ekran yok.
 Y9  DİL PARİTESİ + [K]       — EN/TR anahtar kümesi eşit; canlı tablolar bloğu birebir
                                taşır; çoğullar iki stringsdict'te; [K] metin tabloya sızmaz
                                ve `Text(verbatim:)` ile basılır.
 Y10 YASAK SÖZLÜK             — sunucunun kendi YASAK_* listeleri (aciliyet · sakinleştirme
                                · referans IP · eski ad · ekonomik çıktı · LFA donuk) 0 isabet.
 Y11 MERDİVEN DÜRÜST          — kesin artan, ilk düğüm 1, 5 kademe/hat, 15 tekil ad.
 Y12 LFA DONUK                — çekirdek + şerit LFA deposuna/mekaniğine dokunmaz.
 VAKUM — 0 anahtar / 0 kademe / 0 yasak kelime / 0 iddia / kaynak yok ⇒ yeşil YALAN.

═══ ÖRTÜLER (yalnız mutasyon sınavı için — canlı koşumda YOK) ═════════════
  HAT_OCAGI_CEKIRDEK · HAT_OCAGI_SERIT · HAT_OCAGI_SINAV · HAT_OCAGI_EN · HAT_OCAGI_TR
  HAT_OCAGI_KAYNAK (bildirim .ts) · HAT_OCAGI_SUNUCU (sunucu kökü)
  HAT_OCAGI_ENVANTER · HAT_OCAGI_SLOT · HAT_OCAGI_STOREKIT_DIZIN
  HAT_OCAGI_CANLI_EN · HAT_OCAGI_CANLI_TR · HAT_OCAGI_CANLI_SD_EN · HAT_OCAGI_CANLI_SD_TR
Her örtü çıktıda `⚠ ÖRTÜ` satırıyla BASILIR; örtülü koşum kanonik koşum değildir.

Mutasyon kanıtı: tools/numbers/hat_ocagi_mutasyon.py → reports/hat-ocagi-mutasyon-<tarih>/karne.txt
"""
from __future__ import annotations

import os
import plistlib
import re
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import strings_kayitlari, yorumsuz  # noqa: E402
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(__file__).resolve().parents[2]

# Sunucu deposu — iki aday. Bildirim yalnız `kusak-0` worktree'sinde doğdu
# (commit 48b44e5); ana kopyada olmayabilir. Hiçbirinde yoksa nöbet KIRMIZI —
# bakılmayan yer yeşil sayılmaz.
KAYNAK_ADAYLARI = ortak_adaylar("ev")
KAYNAK_GORELI = "src/content/hat-ocagi/hat-ocagi.icerik.ts"
ESIK_GORELI = "src/features/user/item/identity-mastery.service.ts"

# Sunucu METINLER.kimlik → iOS anahtarı. Burada OLMAYAN kimlik = ihlal (yeni
# kalem sessizce dışarıda kalamaz). [K] kimlikleri Localizable'a GİRMEZ.
ANAHTAR_HARITASI = {
    "baslik": "identity.depth.title",
    "altbaslik": "identity.depth.subtitle",
    "yakit": "identity.depth.fuel",
    "tavan": "identity.depth.ceiling",
    "tavan.duvar": "identity.depth.ceiling.wall",
    "reset.line": "identity.depth.reset",
    "satin.alinan.katki": "identity.depth.bought",
    "katki.basligi": "identity.depth.carried",
}
K_KIMLIKLERI = {"sistem.mantra", "mantra.bushido", "mantra.tempest", "mantra.tetsu"}
# UX boş durumları → iOS anahtarı. `empty.first` eşiği `%1$d` ile ALIR.
BOS_DURUM_HARITASI = {
    "ux.codex-satiri": "identity.depth.empty.first",
    "ux.derinlik-sayfasi": "identity.depth.empty.noChains",
    "ux.katki-listesi": "identity.depth.empty.nothingWorn",
}
# iOS'a özgü BİÇİM anahtarları (sayı + sözcük) — sunucu karşılığı bilerek yok.
# E8 triyajı (2026-11-01): `identity.depth.chains` çoğula taşındı (zincir 1 olabilir → «1 CHAIN») — COGUL_ANAHTARLARI.
IOS_YALNIZ = {"identity.depth.next", "identity.depth.ceiling.readout"}

# DÖRT-PARÇA BOŞ DURUMUNUN iOS'A ÖZGÜ PARÇALARI (2026-09-11).
#
# `bos_durum_altin_standart_guard` her boş durumdan dört parça ister: glif ·
# başlık · SEBEP · kapı. Sunucu bildirimi yalnız BAŞLIĞI taşıyor
# (`ux.katki-listesi` → `empty.nothingWorn`); sebep cümlesi ile kapı etiketi
# arayüz kararıdır ve sunucuda karşılığı BİLEREK yoktur.
#
# Ayrı küme, çünkü `IOS_YALNIZ` biçim anahtarlarının (sayı+sözcük) kümesidir
# ve bunlar nesirdir. Muafiyeti tipinden koparmak, kimsenin vermediği bir af
# üretir — o yüzden sınıf kendi adıyla bildirilir.
IOS_BOS_DURUM_EKI = {"identity.depth.empty.why", "identity.depth.empty.cta"}
COGUL_ANAHTARLARI = {"identity.depth.nodes", "identity.depth.days", "identity.depth.held", "identity.depth.chains"}
CAPA = "identity.depth.title"

BORC_CAPASI = "ÖLÇÜM BORCU"
HAREKET_SEMBOLLERI = ("withAnimation", ".animation(", "repeatForever", "RDLMotion",
                      "Animation.", "TimelineView", "Timer.", "asyncAfter", ".transition(")
HAM_KACAK = re.compile(r"withAnimation\(\s*\.(?:easeInOut|easeOut|easeIn|linear|spring)\s*\(")
TAVAN_YASAK = re.compile(r"\b(?:paidTier|signalLevel|signalXp|subscription|isPro|premium|vip|STREAK_LEVEL_\d)\b", re.I)
LFA_YASAK = re.compile(r"\b(?:LFAStore|LFACore|LFALaser|comboMultiplier|dropRate|scoreBN|omegatsuCombo|quantum|tapZone)\b", re.I)
STOREKIT_YASAK = re.compile(r"\b(?:StoreKit|Product\.|purchase\(|Transaction\.|SKPayment)\b")
JEST_YASAK = ("onTapGesture", ".gesture(", "DragGesture", "simultaneousGesture", "highPriorityGesture")
SLOT_YAZAR = re.compile(r"IdentityAppearanceSlot\.(?!ustaEsik\b)\w+")
TS_STR = r"'((?:[^'\\]|\\.)*)'"


def _gorunen_yol(p):
    """Depo kökünün adı + göreli yol: karne ve çıktı kişisel yol (ev dizini) taşımaz."""
    p = Path(p)
    kok = next((k for k in p.parents if (k / ".git").exists()), None)
    return f"{kok.name}/{p.relative_to(kok)}" if kok else p.name


def ortu(ad: str, varsayilan: Path) -> Path:
    v = os.environ.get(ad)
    if v:
        print(f"⚠ ÖRTÜ {ad}={v}")
        return Path(v)
    return varsayilan


def ts_coz(s: str) -> str:
    return s.replace("\\'", "'").replace("\\n", "\n").replace("\\\\", "\\")


def ts_yorumsuz(ts: str) -> str:
    """TS yorumlarını sök — `'` `"` `` ` `` dizeleri korunur."""
    out: list[str] = []
    i, n, tirnak = 0, len(ts), None
    while i < n:
        c = ts[i]
        if tirnak:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(ts[i + 1])
                i += 2
                continue
            if c == tirnak:
                tirnak = None
            i += 1
            continue
        if ts.startswith("//", i):
            j = ts.find("\n", i)
            i = n if j < 0 else j
            continue
        if ts.startswith("/*", i):
            j = ts.find("*/", i + 2)
            i = n if j < 0 else j + 2
            continue
        if c in "'\"`":
            tirnak = c
        out.append(c)
        i += 1
    return "".join(out)


def blok(ts: str, ad: str) -> str:
    m = re.search(r"export const " + re.escape(ad) + r"\b[^=]*=\s*\[(.*?)\]\s*as const", ts, re.S)
    return m.group(1) if m else ""


def nesne_govdeleri(govde: str) -> list[str]:
    """Bloktaki üst düzey `{ ... }` nesnelerinin gövdeleri — DİZE FARKINDA.

    ⚠ `HAREKETLER` nesneleri `cagri: 'RDLMotion.akici(.reveal) { dugum = yeni }'`
    gibi dize İÇİNDE ayraç taşır; `[^{}]*` deseni orada sessizce BOŞ döner
    (ölçüldü 2026-09-10: hareketler=[] → Y4 hareket çelişkisi görülmedi).
    Ayraç sayımı dize dışında yapılır.
    """
    sonuc: list[str] = []
    i, n, tirnak, derinlik, bas = 0, len(govde), None, 0, -1
    while i < n:
        c = govde[i]
        if tirnak:
            if c == "\\":
                i += 2
                continue
            if c == tirnak:
                tirnak = None
        elif c in "'\"`":
            tirnak = c
        elif c == "{":
            if derinlik == 0:
                bas = i + 1
            derinlik += 1
        elif c == "}":
            derinlik -= 1
            if derinlik == 0 and bas >= 0:
                sonuc.append(govde[bas:i])
                bas = -1
        i += 1
    return sonuc


def nesneler(govde: str) -> list[dict]:
    """Bloktaki üst düzey nesneleri alan→değer sözlüğüne çevir (dize farkında)."""
    sonuc = []
    for icerik in nesne_govdeleri(govde):
        alanlar: dict = {}
        for a in re.finditer(r"(\w+(?:\.\w+)*)\s*:\s*(" + TS_STR + r"|null|true|false|-?\d+)", icerik):
            ad, ham = a.group(1), a.group(2)
            if ham.startswith("'"):
                alanlar[ad] = ts_coz(ham[1:-1])
            elif ham == "null":
                alanlar[ad] = None
            elif ham in ("true", "false"):
                alanlar[ad] = ham == "true"
            else:
                alanlar[ad] = int(ham)
        if alanlar:
            sonuc.append(alanlar)
    return sonuc


def dize_listesi(ts: str, ad: str) -> list[str]:
    return [ts_coz(s) for s in re.findall(TS_STR, blok(ts, ad))]


def bildirim_oku(yol: Path) -> dict:
    ts = ts_yorumsuz(yol.read_text(encoding="utf-8", errors="replace"))
    b: dict = {}
    m = re.search(r"export const HAT_DUGUM_MALIYETI\s*=\s*(\d+)", ts)
    b["maliyet"] = int(m.group(1)) if m else None
    m = re.search(r"export const KADEME_DUGUMLERI[^=]*=\s*\[([^\]]*)\]", ts)
    b["merdiven"] = [int(x) for x in re.findall(r"\d+", m.group(1))] if m else []
    b["metinler"] = nesneler(blok(ts, "METINLER"))
    b["ux"] = nesneler(blok(ts, "UX_YUZEYLERI"))
    b["kademeler"] = nesneler(blok(ts, "KADEMELER"))
    b["hatlar"] = nesneler(blok(ts, "HATLAR"))
    b["hareketler"] = nesneler(blok(ts, "HAREKETLER"))
    b["yasak"] = {ad: dize_listesi(ts, ad) for ad in (
        "YASAK_ACILIYET", "YASAK_SAKINLESTIRME", "YASAK_REFERANS_IP", "YASAK_ESKI_AD",
        "YASAK_CIKTI_SOZLUGU", "LFA_DONUK_SOZLUGU")}
    m = re.search(r"yasakKodlar:\s*\[([^\]]*)\]", ts)
    b["yasakKodlar"] = [ts_coz(s) for s in re.findall(TS_STR, m.group(1))] if m else []
    return b


def swift_kademeler(kod: str) -> list[dict]:
    d = re.compile(r'Kademe\(hat:\s*"([^"]+)",\s*dugum:\s*(\d+),\s*ad:\s*"([^"]+)",\s*cumle:\s*"((?:[^"\\]|\\.)*)"\)', re.S)
    return [{"hat": h, "dugum": int(n), "ad": a, "cumle": c.replace('\\"', '"')} for h, n, a, c in d.findall(kod)]


def swift_mantralar(kod: str) -> dict:
    m = {}
    for hat, metin in re.findall(r'case\s+"(\w+)":\s*return\s+"((?:[^"\\]|\\.)*)"', kod):
        m[f"mantra.{hat}"] = metin
    s = re.search(r'sistemMantrasi\s*=\s*"((?:[^"\\]|\\.)*)"', kod, re.S)
    if s:
        m["sistem.mantra"] = s.group(1)
    return m


def govde(kod: str, baslik: re.Pattern) -> str:
    """`baslik` ile başlayan bloğun ayraç dengeli gövdesi ('' bulunamazsa)."""
    m = baslik.search(kod)
    if not m:
        return ""
    i = kod.find("{", m.end())
    if i < 0:
        return ""
    derinlik = 0
    for j in range(i, len(kod)):
        if kod[j] == "{":
            derinlik += 1
        elif kod[j] == "}":
            derinlik -= 1
            if derinlik == 0:
                return kod[i:j + 1]
    return kod[i:]


def kelime_isabeti(metin: str, kelime: str) -> bool:
    return re.search(r"(?<!\w)" + re.escape(kelime) + r"(?!\w)", metin, re.I | re.U) is not None


def sinav_kos(cekirdek: Path, sinav: Path) -> tuple[str, int, str]:
    """('DERLENMEDI'|'DUSTU'|'YESIL', iddia sayısı, çıktı)."""
    with tempfile.TemporaryDirectory() as d:
        ikili = Path(d) / "hat_derinligi_sinav"
        derle = subprocess.run(["xcrun", "swiftc", "-O", "-o", str(ikili), str(cekirdek), str(sinav)],
                               capture_output=True, text=True)
        if derle.returncode != 0:
            return "DERLENMEDI", 0, (derle.stdout + derle.stderr)[-2500:]
        kos = subprocess.run([str(ikili)], capture_output=True, text=True)
        cikti = kos.stdout + kos.stderr
        m = re.search(r"(\d+) iddia tuttu", cikti) or re.search(r"/(\d+) düştü", cikti)
        sayi = int(m.group(1)) if m else 0
        return ("YESIL" if kos.returncode == 0 else "DUSTU"), sayi, cikti


def kosu() -> tuple[list[str], dict]:
    ihlal: list[str] = []
    sayac = {"anahtar": 0, "kademe": 0, "yasak": 0, "iddia": 0, "kaynak": "—", "sunucu": "—"}

    cekirdek_p = ortu("HAT_OCAGI_CEKIRDEK", KOK / "CryptoHighway/Components/Identity/HatDerinligiCekirdegi.swift")
    serit_p = ortu("HAT_OCAGI_SERIT", KOK / "CryptoHighway/Components/Identity/LineDepthRail.swift")
    sinav_p = ortu("HAT_OCAGI_SINAV", KOK / "tools/hat-ocagi/hat_derinligi_sinav.swift")
    en_p = ortu("HAT_OCAGI_EN", KOK / "ContentPacks/hat-ocagi-strings.en.strings")
    tr_p = ortu("HAT_OCAGI_TR", KOK / "ContentPacks/hat-ocagi-strings.tr.strings")
    envanter_p = ortu("HAT_OCAGI_ENVANTER", KOK / "CryptoHighway/View/Main/Profile/ProfileSubViews/Inventory.swift")
    slot_p = ortu("HAT_OCAGI_SLOT", KOK / "CryptoHighway/Components/Identity/IdentityAppearanceSlot.swift")
    storekit_d = ortu("HAT_OCAGI_STOREKIT_DIZIN", KOK / "CryptoHighway")
    canli_en = ortu("HAT_OCAGI_CANLI_EN", KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings")
    canli_tr = ortu("HAT_OCAGI_CANLI_TR", KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings")
    sd_en = ortu("HAT_OCAGI_CANLI_SD_EN", KOK / "CryptoHighway/Localization/en.lproj/Localizable.stringsdict")
    sd_tr = ortu("HAT_OCAGI_CANLI_SD_TR", KOK / "CryptoHighway/Localization/tr.lproj/Localizable.stringsdict")
    kaynak_ortu = os.environ.get("HAT_OCAGI_KAYNAK")
    sunucu_ortu = os.environ.get("HAT_OCAGI_SUNUCU")
    if kaynak_ortu:
        print(f"⚠ ÖRTÜ HAT_OCAGI_KAYNAK={kaynak_ortu}")
    if sunucu_ortu:
        print(f"⚠ ÖRTÜ HAT_OCAGI_SUNUCU={sunucu_ortu}")

    for p, ne in ((cekirdek_p, "çekirdek"), (serit_p, "şerit"), (sinav_p, "sınav"), (en_p, "EN paketi"),
                  (tr_p, "TR paketi"), (envanter_p, "Inventory.swift"), (slot_p, "IdentityAppearanceSlot.swift")):
        if not p.exists():
            ihlal.append(f"VAKUM · {ne} YOK: {p}")
    if ihlal:
        return ihlal, sayac

    cekirdek_ham = cekirdek_p.read_text(encoding="utf-8", errors="replace")
    serit_ham = serit_p.read_text(encoding="utf-8", errors="replace")
    cekirdek = yorumsuz(cekirdek_ham)
    serit = yorumsuz(serit_ham)
    envanter = yorumsuz(envanter_p.read_text(encoding="utf-8", errors="replace"))
    slot = yorumsuz(slot_p.read_text(encoding="utf-8", errors="replace"))
    en = strings_kayitlari(en_p.read_text(encoding="utf-8", errors="replace"))
    tr = strings_kayitlari(tr_p.read_text(encoding="utf-8", errors="replace"))
    sayac["anahtar"] = len(en)
    if CAPA not in en:
        ihlal.append(f"VAKUM · EN paketi çapasız ({CAPA}) — blok okunamadı")

    # ── kaynak (sunucu bildirimi) ─────────────────────────────────────────
    if kaynak_ortu:
        kaynak_p = Path(kaynak_ortu)
    else:
        kaynak_p = next((k / KAYNAK_GORELI for k in KAYNAK_ADAYLARI if (k / KAYNAK_GORELI).exists()), None)
    sunucu_kok = Path(sunucu_ortu) if sunucu_ortu else next(
        (k for k in KAYNAK_ADAYLARI if (k / ESIK_GORELI).exists()), None)
    bildirim = None
    if kaynak_p is None or not kaynak_p.exists():
        ihlal.append("Y4 · sunucu bildirimi BULUNAMADI — ayna karşılaştırılamadı; bakılmayan yer yeşil sayılmaz")
    else:
        sayac["kaynak"] = _gorunen_yol(kaynak_p)   # depo adı + göreli yol: çıktı (ve karne) kişisel yol taşımaz
        bildirim = bildirim_oku(kaynak_p)
        sayac["kademe"] = len(bildirim["kademeler"])
        sayac["yasak"] = sum(len(v) for v in bildirim["yasak"].values())
        if (not bildirim["metinler"] or not bildirim["kademeler"] or not bildirim["merdiven"]
                or not bildirim["ux"] or not bildirim["hareketler"] or not bildirim["hatlar"]):
            ihlal.append("VAKUM · bildirim ayrıştırılamadı (METINLER/KADEMELER/KADEME_DUGUMLERI/UX/HAREKETLER/HATLAR boş)")
            bildirim = None

    # ── Y1 · KANAL — iki cümle, görünür + VoiceOver ───────────────────────
    for anahtar in ("identity.depth.fuel", "identity.depth.ceiling"):
        adet = serit.count(f'AppLocale.t("{anahtar}")')
        if adet < 2:
            ihlal.append(f"Y1 · şerit `{anahtar}` kanal cümlesini {adet} kez basıyor (görünür + VoiceOver = 2 gerekir) "
                         "— derinliği gösterip yolunu söylememek tuzaktır")
        for etiket, tablo in (("EN", en), ("TR", tr)):
            if not tablo.get(anahtar, "").strip():
                ihlal.append(f"Y1 · {etiket} paketinde kanal cümlesi YOK/boş: {anahtar}")

    # ── Y2 · KAZANILAN ≠ SATIN ALINAN ─────────────────────────────────────
    renk_govdesi = govde(serit, re.compile(r"func\s+renk\s*\("))
    if serit.count("Color.brandGold") != 1:
        ihlal.append(f"Y2 · şeritte `Color.brandGold` {serit.count('Color.brandGold')} kez geçiyor — tek renk kapısı `renk(_:)` dışında altın YASAK")
    elif "Color.brandGold" not in renk_govdesi:
        ihlal.append("Y2 · `Color.brandGold` `renk(_:)` gövdesinin DIŞINDA — kapı delinmiş")
    if "HatDerinligi.altinToken" not in renk_govdesi:
        ihlal.append("Y2 · `renk(_:)` altını çekirdeğin `altinToken`ına bağlamıyor — kural ikinci yere taşınmış")
    if cekirdek.count('"brandGold"') != 1:
        ihlal.append(f"Y2 · çekirdekte `\"brandGold\"` literali {cekirdek.count(chr(34) + 'brandGold' + chr(34))} kez — yalnız `altinToken` tanımında olmalı")
    if 'hasPrefix("EARNED_")' not in cekirdek:
        ihlal.append("Y2 · çekirdek `kazanilmisMi` sunucu aynası değil (`hasPrefix(\"EARNED_\")` yok)")

    # ── Y3 · TAVAN yalnız streak ──────────────────────────────────────────
    for ad, kod in (("çekirdek", cekirdek), ("şerit", serit)):
        h = TAVAN_YASAK.search(kod)
        if h:
            ihlal.append(f"Y3 · {ad} tavanı satın alınabilir bir alana bağlıyor: `{h.group(0)}` — tavan yalnız `currentStreak`")
    if "currentStreak" not in serit:
        ihlal.append("Y3 · şerit `currentStreak` okumuyor — tavanın kaynağı yok")
    if not re.search(r"func\s+tavan\s*\(\s*currentStreak", cekirdek):
        ihlal.append("Y3 · çekirdek `tavan(currentStreak:)` tanımlamıyor")

    # ── ÇEKİRDEK SINAVI (Y2 · Y3 · Y5 · Y11 davranışı) ────────────────────
    durum, sayac["iddia"], cikti = sinav_kos(cekirdek_p, sinav_p)
    if durum == "DERLENMEDI":
        ihlal.append("ÇEKİRDEK DERLENMEDİ — derlenmeyen çekirdek kanıt değildir:\n" + cikti)
    elif durum == "DUSTU":
        m = re.search(r"düştü:\s*(.*)$", cikti, re.S)
        for ad in (m.group(1).split(" | ") if m else ["(iddia adı okunamadı)"]):
            ad = ad.strip()
            etiket = ad.split(" · ")[0] if " · " in ad else "Y2"
            ihlal.append(f"{etiket} · çekirdek sınavı düştü: {ad}")

    # ── Y4 · AYNA ≡ KAYNAK ────────────────────────────────────────────────
    if bildirim is not None:
        beklenen_anahtarlar = (set(ANAHTAR_HARITASI.values())
                               | set(BOS_DURUM_HARITASI.values())
                               | IOS_YALNIZ | IOS_BOS_DURUM_EKI)
        for kimlik in [m.get("kimlik") for m in bildirim["metinler"]]:
            if kimlik in K_KIMLIKLERI or kimlik in ANAHTAR_HARITASI:
                continue
            ihlal.append(f"Y4 · sunucu bildiriminde iOS haritasında OLMAYAN kimlik: {kimlik} — yeni kalem sessizce dışarıda kalamaz")
        for m in bildirim["metinler"]:
            kimlik = m.get("kimlik")
            if kimlik in ANAHTAR_HARITASI:
                a = ANAHTAR_HARITASI[kimlik]
                if en.get(a) != m.get("enMetin"):
                    ihlal.append(f"Y4 · EN ayna kaynaktan SAPMIŞ — {a}")
                if m.get("trMetin") is None:
                    ihlal.append(f"Y4 · {kimlik} sunucuda TR'siz ama iOS'ta normal metin — [K] mührü ayrışıyor")
                elif tr.get(a) != m.get("trMetin"):
                    ihlal.append(f"Y4 · TR ayna kaynaktan SAPMIŞ — {a}")
                if kimlik == "satin.alinan.katki" and m.get("gorselDil") != "SATIN_ALIM":
                    ihlal.append("Y4 · satın alınan katkı cümlesi sunucuda SATIN_ALIM dili taşımıyor")
            elif kimlik in K_KIMLIKLERI:
                if m.get("trMetin") is not None or m.get("ceviriMuhru") != "K":
                    ihlal.append(f"Y4 · {kimlik} [K] mührü sunucuda kalkmış")
        for u in bildirim["ux"]:
            a = BOS_DURUM_HARITASI.get(u.get("kimlik"))
            if a is None:
                ihlal.append(f"Y4 · sunucu UX yüzeyinin iOS boş-durum anahtarı yok: {u.get('kimlik')}")
                continue
            en_v, tr_v = en.get(a, ""), tr.get(a, "")
            if a == "identity.depth.empty.first":
                if "%1$d" not in en_v or "%1$d" not in tr_v:
                    ihlal.append("Y4 · `empty.first` eşiği yer tutucuyla (%1$d) ALMALI — metne sayı yazılmaz (ikiz sayı)")
                en_v = en_v.replace("%1$d", str(bildirim["maliyet"]))
                tr_v = tr_v.replace("%1$d", str(bildirim["maliyet"]))
            if en_v != u.get("bosDurumEN"):
                ihlal.append(f"Y4 · EN boş durum kaynaktan SAPMIŞ — {a}")
            if tr_v != u.get("bosDurumTR"):
                ihlal.append(f"Y4 · TR boş durum kaynaktan SAPMIŞ — {a}")
        for fazla in sorted((set(en) | set(tr)) - beklenen_anahtarlar):
            ihlal.append(f"Y4 · pakette kaynağı OLMAYAN anahtar: {fazla} — kural iki yerde durursa mutasyon yeşil kalır")
        for eksik in sorted(beklenen_anahtarlar - set(en)):
            ihlal.append(f"Y4 · EN pakette EKSİK anahtar: {eksik}")
        # [K] kademeler + mantralar + merdiven
        sk = swift_kademeler(cekirdek)
        ss = {(k["hat"], k["dugum"]): (k["ad"], k["cumle"]) for k in sk}
        for k in bildirim["kademeler"]:
            anahtar = (k.get("hat"), k.get("dugum"))
            if anahtar not in ss:
                ihlal.append(f"Y4 · çekirdekte kademe YOK: {k.get('kimlik')}")
            elif ss[anahtar] != (k.get("adEN"), k.get("enMetin")):
                ihlal.append(f"Y4 · kademe kaynaktan SAPMIŞ: {k.get('kimlik')} ({ss[anahtar][0]!r} ≠ {k.get('adEN')!r} ya da cümle)")
        if len(sk) != len(bildirim["kademeler"]):
            ihlal.append(f"Y4 · kademe sayısı ayrışıyor: çekirdek {len(sk)} · kaynak {len(bildirim['kademeler'])}")
        sm = swift_mantralar(cekirdek)
        for h in bildirim["hatlar"]:
            if sm.get(f"mantra.{h.get('kimlik')}") != h.get("mantra"):
                ihlal.append(f"Y4 · {h.get('kimlik')} mantrası kaynaktan SAPMIŞ")
        sistem = next((m.get("enMetin") for m in bildirim["metinler"] if m.get("kimlik") == "sistem.mantra"), None)
        if sistem is not None and sm.get("sistem.mantra") != sistem:
            ihlal.append("Y4 · sistem mantrası kaynaktan SAPMIŞ")
        m = re.search(r"kademeDugumleri\s*:\s*\[Int\]\s*=\s*\[([^\]]*)\]", cekirdek)
        merdiven = [int(x) for x in re.findall(r"\d+", m.group(1))] if m else []
        if merdiven != bildirim["merdiven"]:
            ihlal.append(f"Y4 · merdiven kaynaktan SAPMIŞ: çekirdek {merdiven} · kaynak {bildirim['merdiven']}")
        # Hareket: sunucu bildirimi bu hattın efektlerini PARK diyorsa iOS'ta hareket olamaz (Y7 zaten yasaklar);
        # bildirim AKTİF diyorsa da iOS ölçüm borcu kapanana dek çizmez — çelişki yazılır, sessiz kalmaz.
        for h in bildirim["hareketler"]:
            if h.get("durum") == "AKTIF":
                ihlal.append(f"Y4 · sunucu bildirimi `{h.get('kimlik')}` AKTİF diyor; iOS taban kırmızı (ÖLÇÜM BORCU) — iki kayıt çelişiyor, önce bildirim PARK'a çekilir")

    # ── Y5 · EŞİK TEK KAYNAK ──────────────────────────────────────────────
    for ad, kod in (("çekirdek", cekirdek), ("şerit", serit)):
        if re.search(r"(?<![\w.])25(?![\w.])", kod):
            ihlal.append(f"Y5 · {ad} kodunda literal `25` — eşik TEK kaynaktan (`IdentityAppearanceSlot.ustaEsik`) gelir")
    if "IdentityAppearanceSlot.ustaEsik" not in serit:
        ihlal.append("Y5 · şerit `IdentityAppearanceSlot.ustaEsik` geçirmiyor — eşik nereden geliyor?")
    if SLOT_YAZAR.search(serit):
        ihlal.append(f"Y5 · şerit görünüm slotundan eşik dışında bir üye okuyor/yazıyor: `{SLOT_YAZAR.search(serit).group(0)}`")
    m = re.search(r"static\s+let\s+ustaEsik\s*=\s*(\d+)", slot)
    usta = int(m.group(1)) if m else None
    if usta is None:
        ihlal.append("Y5 · `IdentityAppearanceSlot.ustaEsik` literali okunamadı")
    if sunucu_kok is None or not (sunucu_kok / ESIK_GORELI).exists():
        ihlal.append("Y5 · sunucu `identity-mastery.service.ts` BULUNAMADI — `GILD_THRESHOLD` doğrulanamadı")
    else:
        sayac["sunucu"] = sunucu_kok.name   # klasör adı: çıktı (ve karne) kişisel yol taşımaz
        srv = ts_yorumsuz((sunucu_kok / ESIK_GORELI).read_text(encoding="utf-8", errors="replace"))
        g = re.search(r"GILD_THRESHOLD\s*=\s*(\d+)", srv)
        gild = int(g.group(1)) if g else None
        if gild is None:
            ihlal.append("Y5 · sunucu `GILD_THRESHOLD` literali okunamadı")
        elif usta is not None and usta != gild:
            ihlal.append(f"Y5 · `ustaEsik`={usta} ≠ sunucu `GILD_THRESHOLD`={gild} — ikiz sayı ayrışmış")
        if bildirim is not None and gild is not None and bildirim["maliyet"] != gild:
            ihlal.append(f"Y5 · bildirim `HAT_DUGUM_MALIYETI`={bildirim['maliyet']} ≠ `GILD_THRESHOLD`={gild}")
        if not re.search(r"registerIdentityMasteryTick", srv):
            ihlal.append("Y5 · sunucu `registerIdentityMasteryTick` TANIMI yok — yakıt kanalı kaybolmuş")

    # ── Y6 · SATILMAZ ─────────────────────────────────────────────────────
    yasak_kodlar = (bildirim["yasakKodlar"] if bildirim else []) or ["LINE_DEPTH", "HAT_OCAGI", "LINE_NODE", "DEPTH_NODE"]
    storekitler = sorted(storekit_d.glob("*.storekit")) if storekit_d.exists() else []
    if not storekitler:
        ihlal.append(f"Y6 · hiç .storekit bulunamadı ({storekit_d}) — satılmazlık ÖLÇÜLEMEDİ")
    for sk_p in storekitler:
        govde_sk = sk_p.read_text(encoding="utf-8", errors="replace")
        for kod in yasak_kodlar + ["LINE DEPTH", "HAT DERİNLİĞİ"]:
            if kod in govde_sk:
                ihlal.append(f"Y6 · {sk_p.name} `{kod}` taşıyor — bu hat SATILMAZ, hiçbir SKU'ya bağlanamaz")
    for ad, kod in (("çekirdek", cekirdek), ("şerit", serit)):
        h = STOREKIT_YASAK.search(kod)
        if h:
            ihlal.append(f"Y6 · {ad} mağaza sembolü taşıyor: `{h.group(0)}`")

    # ── Y7 · ÖLÇÜSÜZ HAREKET GİRMEZ ───────────────────────────────────────
    for ad, ham, kod in (("çekirdek", cekirdek_ham, cekirdek), ("şerit", serit_ham, serit)):
        if BORC_CAPASI not in ham:
            ihlal.append(f"Y7 · {ad} `{BORC_CAPASI}` kaydını taşımıyor — hareketin neden YOK olduğu yazılı değilse yokluk unutkanlık gibi okunur")
        for s in HAREKET_SEMBOLLERI:
            if s in kod:
                ihlal.append(f"Y7 · ölçüm borcu AÇIKKEN {ad}e hareket girmiş (`{s}`) — taban kırmızı, efekt BLOK B'de")
        if HAM_KACAK.search(kod):
            ihlal.append(f"Y7 · {ad}: ham `withAnimation(.easeInOut…)` kaçağı — Reduce Motion kapısını ATLAR")

    # ── Y8 · YÜZEY BAĞLI + DOKUNUŞ ────────────────────────────────────────
    codex = govde(envanter, re.compile(r"func\s+codexRow\s*\("))
    if "LineDepthRail(" not in codex:
        ihlal.append("Y8 · `LineDepthRail(` `Inventory.codexRow` içinde ÇAĞRILMIYOR — bağlanmamış yüzey ölü içeriktir")
    if not re.search(r"\bButton\s*[{(]", serit):
        ihlal.append("Y8 · şeritte `Button` yok — katkı listesinin tek dokunma hedefi kayıp")
    if not re.search(r"minHeight:\s*(4[4-9]|[5-9]\d|\d{3,})\b", serit):
        ihlal.append("Y8 · dokunma hedefi 44pt altında ya da yazılı değil (`minHeight: 44`)")
    if "accessibilityHint(" not in serit or serit.count("accessibilityLabel(") < 2:
        ihlal.append("Y8 · VoiceOver: düğme ipucu ve iki etiket (okuma bloğu + düğme) şart")
    if "accessibilityElement(children: .combine)" not in serit:
        ihlal.append("Y8 · okuma bloğu tek VoiceOver öğesi değil")
    for j in JEST_YASAK:
        if j in serit:
            ihlal.append(f"Y8 · şeritte jest `{j}` — dokunma hedefi `Button` olur, jest değil (VoiceOver DÜĞME demeli)")
    if re.search(r"\brouter\b|MainFlowRouter|NavigationLink|\.sheet\(|fullScreenCover", serit):
        ihlal.append("Y8 · şerit yeni ekran/rota açıyor — derinlik CODEX satırında kalır (üç adım kusuru)")

    # ── Y9 · DİL PARİTESİ + [K] ───────────────────────────────────────────
    for eksik in sorted(set(en) - set(tr)):
        ihlal.append(f"Y9 · TR paketinde EKSİK anahtar: {eksik}")
    for fazla in sorted(set(tr) - set(en)):
        ihlal.append(f"Y9 · EN paketinde EKSİK anahtar: {fazla}")
    for a in sorted(set(en) & set(tr)):
        if re.findall(r"%\d\$[d@]", en[a]) != re.findall(r"%\d\$[d@]", tr[a]):
            ihlal.append(f"Y9 · {a}: yer tutucu dizilimi EN/TR ayrışıyor (canlı cihazda SIGSEGV sınıfı)")
    for etiket, canli_p, tablo in (("EN", canli_en, en), ("TR", canli_tr, tr)):
        if not canli_p.exists():
            ihlal.append(f"Y9 · canlı {etiket} tablosu YOK: {canli_p}")
            continue
        canli = strings_kayitlari(canli_p.read_text(encoding="utf-8", errors="replace"))
        for a, d in tablo.items():
            if a not in canli:
                ihlal.append(f"Y9 · canlı {etiket} tablosunda anahtar YOK: {a} (uygulayıcı: tools/i18n/hat_ocagi_dizeleri.py)")
            elif canli[a] != d:
                ihlal.append(f"Y9 · canlı {etiket} tablosu paketten FARKLI değer taşıyor: {a}")
        for a in canli:
            if a.startswith("identity.depth.") and a not in tablo and a not in COGUL_ANAHTARLARI:
                ihlal.append(f"Y9 · canlı {etiket} tablosunda pakette olmayan `identity.depth.` anahtarı: {a}")
    for etiket, sd_p in (("EN", sd_en), ("TR", sd_tr)):
        if not sd_p.exists():
            ihlal.append(f"Y9 · {etiket} stringsdict YOK: {sd_p}")
            continue
        try:
            with sd_p.open("rb") as f:
                sd = plistlib.load(f)
        except Exception as e:  # noqa: BLE001
            ihlal.append(f"Y9 · {etiket} stringsdict ayrıştırılamadı: {e}")
            continue
        for a in sorted(COGUL_ANAHTARLARI - set(sd)):
            ihlal.append(f"Y9 · {etiket} stringsdict çoğul anahtarı YOK: {a}")
    for a in sorted(COGUL_ANAHTARLARI):
        if f'"{a}"' not in serit:
            ihlal.append(f"Y9 · şerit çoğul anahtarı kullanmıyor: {a}")
    k_metinler = [k["ad"] for k in swift_kademeler(cekirdek)] + [k["cumle"] for k in swift_kademeler(cekirdek)] \
        + list(swift_mantralar(cekirdek).values())
    for kanit in ("Text(verbatim: k.ad)", "Text(verbatim: k.cumle)", "Text(verbatim: HatDerinligiKademeleri.hatMantrasi"):
        if kanit not in serit:
            ihlal.append(f"Y9 · [K] metin `{kanit}` ile basılmıyor — çevrilmez metin tabloya kaçar")
    for etiket, tablo in (("EN paketi", en), ("TR paketi", tr)):
        for a, d in tablo.items():
            if d in k_metinler:
                ihlal.append(f"Y9 · [K] metin {etiket}ne sızmış: {a} — kural iki yerde durur")

    # ── Y10 · YASAK SÖZLÜK (kaynaktan okunur) ─────────────────────────────
    if bildirim is not None:
        taranan = [(f"EN/{a}", d) for a, d in en.items()] + [(f"TR/{a}", d) for a, d in tr.items()] \
            + [(f"[K]/{i}", m) for i, m in enumerate(k_metinler)]
        for liste, etiket in (("YASAK_ACILIYET", "sahte aciliyet"), ("YASAK_SAKINLESTIRME", "sakinleştirme"),
                              ("YASAK_REFERANS_IP", "referans IP"), ("YASAK_ESKI_AD", "eski ad (T18)"),
                              ("YASAK_CIKTI_SOZLUGU", "ekonomik çıktı vaadi"), ("LFA_DONUK_SOZLUGU", "LFA donuk yüzey vaadi")):
            for yer, metin in taranan:
                for kelime in bildirim["yasak"].get(liste, []):
                    if kelime_isabeti(metin, kelime):
                        ihlal.append(f"Y10 · {yer}: {etiket} — '{kelime}'")

    # ── Y11 · MERDİVEN DÜRÜST (statik; davranış sınavda) ──────────────────
    m = re.search(r"kademeDugumleri\s*:\s*\[Int\]\s*=\s*\[([^\]]*)\]", cekirdek)
    merdiven = [int(x) for x in re.findall(r"\d+", m.group(1))] if m else []
    if len(merdiven) != 5 or merdiven[:1] != [1] or any(a >= b for a, b in zip(merdiven, merdiven[1:])):
        ihlal.append(f"Y11 · merdiven dürüst değil: {merdiven} (beş kademe · ilk düğüm 1 · kesin artan)")
    sk = swift_kademeler(cekirdek)
    if len(sk) != 15 or len({k["ad"] for k in sk}) != 15:
        ihlal.append(f"Y11 · kademe kaydı {len(sk)}, tekil ad {len({k['ad'] for k in sk})} — 15/15 gerekir")
    for hat in ("bushido", "tempest", "tetsu"):
        d = sorted(k["dugum"] for k in sk if k["hat"] == hat)
        if d != merdiven:
            ihlal.append(f"Y11 · {hat} kademeleri merdivenle ayrışıyor: {d}")

    # ── Y12 · LFA DONUK ───────────────────────────────────────────────────
    for ad, kod in (("çekirdek", cekirdek), ("şerit", serit)):
        h = LFA_YASAK.search(kod)
        if h:
            ihlal.append(f"Y12 · {ad} LFA'nın içine dokunuyor: `{h.group(0)}` — hat LFA'nın ETRAFINA kurulur")
    if re.search(r"^\s*import\s+(?!Foundation\b)", cekirdek, re.M):
        ihlal.append("Y12 · çekirdek Foundation dışında bir modül içe aktarıyor — saf değil")

    return ihlal, sayac


def main() -> int:
    ihlal, sayac = kosu()
    print("═" * 74)
    print("LINE DEPTH — HAT DERİNLİĞİ · iOS içerik + davranış nöbeti (21.6)")
    print(f"  paket anahtar: {sayac['anahtar']} · kademe: {sayac['kademe']} · yasak kelime: {sayac['yasak']} · çekirdek iddia: {sayac['iddia']}")
    print(f"  kaynak: {sayac['kaynak']}")
    print(f"  eşik kanıtı kökü: {sayac['sunucu']}")
    print("═" * 74)
    if ihlal:
        for i in ihlal:
            print(f"🔴 {i}")
        print(f"\n🔴 {len(ihlal)} İHLAL")
        return 1
    if sayac["anahtar"] < 10 or sayac["kademe"] != 15 or sayac["yasak"] < 20 or sayac["iddia"] < 30:
        print("🔴 VAKUM — anahtar/kademe/yasak/iddia sayımı boş ya da eksik; yeşil bu hâlde anlamsızdır")
        return 1
    print(f"✅ TEMİZ — on iki yasa tutuyor · {sayac['anahtar']} anahtar · {sayac['iddia']} iddia · ayna ≡ kaynak")
    return 0


if __name__ == "__main__":
    sys.exit(main())
