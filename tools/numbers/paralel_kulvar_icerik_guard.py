#!/usr/bin/env python3
"""
PARALEL KULVAR — HIGH WATER + tahta mesafe grameri · iOS içerik nöbeti
══════════════════════════════════════════════════════════════════════════════

Tek gerçek kaynak : ContentPacks/paralel-kulvar/paralel-kulvar-icerik.json
Saf çekirdek      : CryptoHighway/Components/ParallelLanes/ParallelLanesReading.swift
Sunucu bildirimi  : src/content/paralel-kulvar/paralel-kulvar.icerik.ts  (AYNA)
Sunucu nöbeti     : tests/icerik/paralel-kulvar-nobet.test.ts            (14 yasa)

═══ YASALAR ═══════════════════════════════════════════════════════════════
 Y0  KAYNAK VAR              beş dosya da okunur; hiçbiri sessizce atlanmaz
 Y1  KANALSIZ İÇERİK YOK     her parça kapalı sözlükten bir KANAL taşır ve
                             kanalın çapaları iki depoda da CANLI
 Y2  AYNA ≡ SUNUCU           EN cümleler · token'lar · basamaklar · kulvar
                             adları sunucu bildirimiyle BİREBİR
 Y3  SÖZLÜK PARİTESİ         JSON'daki her anahtar EN'de var; TR'de de var —
                             tek istisna [K] mantra (çevrilmez, YAZILI)
 Y4  BASAMAK = RECORDSLEDGER basamaklar + başlık biçimleri CANLI
                             RecordsLedger.metrics ile BİREBİR
 Y5  KULVAR = LBMODULE       slug + ad canlı seçiciyle BİREBİR; karanlık
                             tahtanın giriş kapısı YOK
 Y6  İKİZ SAYI AYRIŞTIRILIR  merdivenin `watch`i longestStreak, kulvarın
                             skoru currentStreak; ayrımı SÖYLEYEN cümle var
 Y7  DEVRALINAN CÜMLE        ekranda ZATEN olan satır yeniden yazılmaz —
                             canlı Localizable ile EN+TR birebir
 Y8  SAYI ÇİVİLENMEZ         oyuncu metninde çıplak rakam yok (biçim
                             belirteçleri ayıklanır); eşik sayısı hâlâ yakalanır
 Y9  YASAK DİL               aciliyet · sakinleştirme · sahte kalabalık ·
                             satış · SATIN ALINANIN KELİMESİ (lane/şerit)
 Y10 HAREKET DÜRÜST          RDL yolu · Reduce Motion · yaşam döngüsü · park
                             kuralı · saf çekirdek ithal/yasak taraması
                             (--strict: typecheck + SINAV KOŞAR)
 Y11 ULAŞILABİLİRLİK         ≤2 dokunuş · ≥44pt · VoiceOver DÜĞME · boş durum
 Y12 SATILMAZ · SIFIRLANMAZ  SKU şekli yok · monotoniklik sunucuda çapalı

⚠ VARLIK SORGUSU KÖRDÜR: hiçbir yasa "sembol dosyada geçiyor mu" DEMEZ.
  TANIM rolü ayrı, ÇAĞRI rolü ayrı sayılır ve yorumlar ÖNCE ayıklanır.
⚠ VAKUM KAPISI: hiçbir şey taranmadıysa yeşil ANLAMSIZDIR — sayaçlar 0 ise
  nöbet kırmızı düşer.

Ortam:
  CHW_IOS_KOK               iOS deposu (varsayılan: bu dosyanın deposu)
  PARALEL_KULVAR_SUNUCU     sunucu deposu kökü (örtü)
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS_KOK = Path(os.environ.get("CHW_IOS_KOK", Path(__file__).resolve().parents[2]))

SUNUCU_ADAYLARI = ortak_adaylar("ev")

JSON_YOLU = IOS_KOK / "ContentPacks/paralel-kulvar/paralel-kulvar-icerik.json"
EN_YOLU = IOS_KOK / "ContentPacks/paralel-kulvar/ParallelLanes.en.strings.pending"
TR_YOLU = IOS_KOK / "ContentPacks/paralel-kulvar/ParallelLanes.tr.strings.pending"
CEKIRDEK = IOS_KOK / "CryptoHighway/Components/ParallelLanes/ParallelLanesReading.swift"
SINAV = IOS_KOK / "tools/numbers/paralel_kulvar_probe.swift"
LEDGER = IOS_KOK / "CryptoHighway/Model/RecordsLedger.swift"
LBMODULE = IOS_KOK / "CryptoHighway/Components/LeaderBoard/LeaderBoardFilterModel.swift"
CANLI_EN = IOS_KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
CANLI_TR = IOS_KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
RENK = IOS_KOK / "CryptoHighway/Extensions&Enums/Color.swift"
RDL = IOS_KOK / "CryptoHighway/Extensions&Enums/RDLMotion.swift"

SUNUCU_BILDIRIM = "src/content/paralel-kulvar/paralel-kulvar.icerik.ts"
SUNUCU_NOBET = "tests/icerik/paralel-kulvar-nobet.test.ts"

KANAL_KUMESI = {
    "LFA_COMBO", "SIRALAMA", "STREAK", "ODUL",
    "ZINCIR", "QUEST", "HIGHWAY_PASS", "VIP", "ETKINLIK",
}

# [K] — bilerek çevrilmeyen anahtarlar. Eksik DEĞİL, KURAL.
CEVRILMEYEN = {"highwater.mantra", "highwater.mantra.earnedby"}

YASAK = {
    "aciliyet": ["last chance", "son şans", "son sans", "limited time", "sınırlı süre",
                 "expires", "hurry", "acele et", "countdown", "geri sayım", "geri sayim",
                 "ends in", "only today", "sadece bugün", "sadece bugun"],
    "sakinlestirme": ["don't worry", "dont worry", "no pressure", "take it easy", "relax",
                      "merak etme", "endişelenme", "endiselenme", "rahat ol", "zahmetsiz",
                      "effortless"],
    "sahte_kalabalik": ["thousands of players", "binlerce oyuncu", "everyone is playing",
                        "herkes oynuyor", "join millions", "milyonlara katıl", "always full",
                        "her zaman dolu"],
    "satis": ["buy now", "satın al", "satin al", "unlock for", "kilidini aç",
              "upgrade to", "yükselt", "skip ahead", "sırayı atla", "boost your rank",
              "sıranı yükselt"],
    # 🔴 SATIN ALINANIN KELİMESİ — ölçüldü: `lane` EN 9 · `şerit` TR 7 ve
    # isabetlerin TAMAMI Highway Pass'in SATIN ALINAN şeridi.
    "satin_alinanin_kelimesi": ["lane", "lanes", "şerit", "serit", "şeritte", "seritte"],
    "asiri_iddia": ["no bots", "bot yok", "botsuz", "real players only",
                    "yalnız gerçek oyuncular", "every row is a real person",
                    "her satır gerçek bir insan"],
}


# ═══ yardımcılar ═══════════════════════════════════════════════════════════

def sunucu_bul() -> Path | None:
    ortu = os.environ.get("PARALEL_KULVAR_SUNUCU")
    adaylar = [Path(ortu)] if ortu else SUNUCU_ADAYLARI
    for k in adaylar:
        if (k / SUNUCU_BILDIRIM).exists():
            return k
    return None


def yorumsuz(kaynak: str) -> str:
    """Blok + satır yorumlarını söker. Kusuru ANLATAN yorum kusurun metnini
    ALINTILAR; yorumu ayıklamayan bir metin nöbeti kendi belgesini kanıt sanar."""
    kaynak = re.sub(r"/\*[\s\S]*?\*/", " ", kaynak)
    return "\n".join(re.sub(r"(^|[^:])//.*$", r"\1", s) for s in kaynak.split("\n"))


def sd_other(yol) -> dict[str, str]:
    """`.stringsdict`in tek değişkenli girişlerinin `other` biçimi (E8 triyajı 2026-11-01: çoğula taşınan anahtar
    `.strings`ten çıkar — en_cogul E3; metni `other`dır, nöbet onu okur)."""
    import plistlib
    out: dict[str, str] = {}
    if not yol.exists():
        return out
    for k, g in plistlib.loads(yol.read_bytes()).items():
        dg = [v for a, v in g.items() if a != "NSStringLocalizedFormatKey" and isinstance(v, dict)] if isinstance(g, dict) else []
        if len(dg) == 1 and "other" in dg[0]:
            out[k] = dg[0]["other"]
    return out


def strings_oku(yol: Path) -> dict[str, str]:
    if not yol.exists():
        return {}
    ham = yorumsuz(yol.read_text(encoding="utf-8", errors="replace"))
    cikti: dict[str, str] = {}
    for m in re.finditer(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', ham, flags=re.M):
        cikti[m.group(1)] = m.group(2).replace('\\"', '"').replace("\\n", "\n")
    return cikti


def belirtecsiz(metin: str) -> str:
    """Biçim belirteci bir SAYI DEĞİLDİR: `%1$@` içindeki 1 bir eşik değil bir
    argüman sırasıdır. Ayıklama yasayı gevşetmez — kalibrasyon bunu ölçer."""
    return re.sub(r"%\d+\$[@d]|%[@d]", "", metin)


def kelime_isabeti(metin: str, kelime: str) -> bool:
    return re.search(rf"(^|[^\w]){re.escape(kelime)}([^\w]|$)", metin, flags=re.I | re.U) is not None


def oyuncu_metinleri(veri: dict) -> list[tuple[str, str]]:
    """(kimlik, metin) — oyuncunun GÖRDÜĞÜ her şey."""
    cikti: list[tuple[str, str]] = []
    for m in veri.get("metinler", []):
        cikti.append((m["kimlik"], m["EN"]))
        if m.get("TR"):
            cikti.append((m["kimlik"] + ":TR", m["TR"]))
    for g in veri.get("mesafe_grameri", []):
        cikti.append((g["hal"], g["EN"]))
        cikti.append((g["hal"] + ":TR", g["TR"]))
    for b in veri.get("basamak_grameri", []):
        cikti.append((b["hal"], b["EN"]))
        cikti.append((b["hal"] + ":TR", b["TR"]))
    for t in veri.get("tahtaya_giris", []):
        cikti.append((t["slug"], t["EN"]))
        cikti.append((t["slug"] + ":TR", t["TR"]))
    for o in veri.get("olculer", []):
        cikti.append((o["anahtar"] + ":baslik", o["baslik_bicimi"]))
    lore = veri.get("lore") or {}
    if lore:
        cikti.append(("lore", lore["EN"]))
        cikti.append(("lore:TR", lore["TR"]))
    mantra = veri.get("mantra") or {}
    if mantra:
        cikti.append(("mantra", mantra["EN"]))
        cikti.append(("mantra:earnedby", mantra["kazanim_tarifi_EN"]))
    return cikti


# ═══ koşu ══════════════════════════════════════════════════════════════════

def kosu(strict: bool) -> tuple[list[str], dict]:
    ihlal: list[str] = []
    sayac: dict = {"anahtar": 0, "kalem": 0, "yasak": 0, "sunucu_kalem": 0,
                   "swift": 0, "typecheck": "atlandı (--strict değil)",
                   "sinav": "atlandı (--strict değil)"}

    # ── Y0 · KAYNAK VAR ────────────────────────────────────────────────────
    for ad, yol in (("içerik", JSON_YOLU), ("EN", EN_YOLU), ("TR", TR_YOLU),
                    ("çekirdek", CEKIRDEK), ("sınav", SINAV),
                    ("RecordsLedger", LEDGER), ("LBModule", LBMODULE),
                    ("canlı EN", CANLI_EN), ("canlı TR", CANLI_TR)):
        if not yol.exists():
            ihlal.append(f"Y0 · {ad} kaynağı YOK: {yol}")
    if ihlal:
        return ihlal, sayac

    try:
        veri = json.loads(JSON_YOLU.read_text(encoding="utf-8"))
    except json.JSONDecodeError as e:
        return [f"Y0 · içerik JSON okunamadı: {e}"], sayac

    en = strings_oku(EN_YOLU)
    tr = strings_oku(TR_YOLU)
    sayac["anahtar"] = len(en)
    sayac["kalem"] = len(veri.get("metinler", [])) + len(veri.get("mesafe_grameri", [])) \
        + len(veri.get("basamak_grameri", [])) + len(veri.get("olculer", []))

    sunucu_kok = sunucu_bul()
    sayac["sunucu"] = sunucu_kok.name if sunucu_kok else "BULUNAMADI"   # klasör adı: çıktı (ve karne) kişisel yol taşımaz

    # ── Y1 · KANALSIZ İÇERİK YOK ───────────────────────────────────────────
    for m in veri.get("metinler", []):
        if m.get("kanal") not in KANAL_KUMESI:
            ihlal.append(f"Y1 · metin {m.get('kimlik')}: kanal '{m.get('kanal')}' kapalı sözlükte YOK")
    for t in veri.get("tahtaya_giris", []):
        if t.get("kanal") not in KANAL_KUMESI:
            ihlal.append(f"Y1 · giriş {t.get('slug')}: kanal sözlükte YOK")
    capalar = (veri.get("_kanit") or {}).get("capalar") or []
    if len(capalar) < 8:
        ihlal.append(f"Y1 · kanal çapası {len(capalar)} < 8 — kanıt kapsamı dar")
    for c in capalar:
        depo = c.get("depo")
        kok = IOS_KOK if depo == "ios" else sunucu_kok
        if kok is None:
            ihlal.append(f"Y1 · çapa {c.get('sembol')}: sunucu kökü bulunamadı (PARALEL_KULVAR_SUNUCU ile ver)")
            continue
        yol = kok / c["dosya"]
        if not yol.exists():
            ihlal.append(f"Y1 · çapa dosyası YOK: {c['dosya']} ({depo})")
            continue
        kod = yorumsuz(yol.read_text(encoding="utf-8", errors="replace"))
        sembol = c["sembol"]
        sayac["sunucu_kalem"] += 1
        if c.get("rol") == "tanim":
            desen = (rf"(?:export\s+)?(?:public\s+)?(?:async\s+)?"
                     rf"(?:const|let|var|func|function|enum|struct|class|static\s+let)\s+{re.escape(sembol)}\b"
                     rf"|{re.escape(sembol)}\s*[:=]\s*")
            if not re.search(desen, kod):
                ihlal.append(f"Y1 · çapa {sembol}: TANIM rolü {c['dosya']} içinde bulunamadı")
        else:
            # ÇAĞRI iki biçimde olur ve İKİSİ DE gerçek bir bağdır:
            #  · doğrudan çağrı  `sembol(`
            #  · MONTAJ          `app.use('/yol', sembol)` — router bir
            #    argümandır, çağrılmaz. Yalnız birinciyi arayan bir dedektör
            #    canlı bir montajı "rol yok" diye okur (varlık ≠ rol'ün tersi
            #    hatası: ROL VAR, dedektör kör).
            dogrudan = len(re.findall(rf"{re.escape(sembol)}\s*\(", kod))
            montaj = len(re.findall(rf"use\([^)]*\b{re.escape(sembol)}\b", kod))
            if dogrudan + montaj < 1:
                ihlal.append(f"Y1 · çapa {sembol}: ÇAĞRI rolü {c['dosya']} içinde 0 (varlık ≠ rol)")

    # ── Y2 · AYNA ≡ SUNUCU ─────────────────────────────────────────────────
    if sunucu_kok is None:
        ihlal.append("Y2 · sunucu bildirimi ERİŞİLEMEDİ — opt-out'u olan bir yasa yasa değildir")
    else:
        kanon = (sunucu_kok / SUNUCU_BILDIRIM).read_text(encoding="utf-8", errors="replace")
        if not (sunucu_kok / SUNUCU_NOBET).exists():
            ihlal.append("Y2 · sunucu NÖBETİ yok — bildirim çivisiz")
        # EN cümleler: her biri sunucu bildiriminde GEÇMELİ (tek kaynak).
        for kimlik, metin in oyuncu_metinleri(veri):
            if kimlik.endswith(":TR") or kimlik.endswith(":baslik"):
                continue
            if metin not in kanon.replace("' +\n      '", "").replace("' +\n        '", ""):
                # Sunucu dosyasında cümle satır sonlarıyla bölünmüş olabilir;
                # boşluk normalize edilerek ikinci kez denenir.
                duz = re.sub(r"\s+", " ", kanon)
                if re.sub(r"\s+", " ", metin) not in duz:
                    ihlal.append(f"Y2 · '{kimlik}' cümlesi sunucu bildiriminde YOK (ayna ayrışmış)")
        # Kulvar adları + basamaklar
        for k in veri.get("kulvarlar", []):
            if f"slug: '{k['slug']}'" not in kanon:
                ihlal.append(f"Y2 · kulvar {k['slug']} sunucu bildiriminde YOK")
            if f"ad: '{k['ad']}'" not in kanon:
                ihlal.append(f"Y2 · kulvar {k['slug']}: ad '{k['ad']}' sunucuda AYRIŞIK")
        for o in veri.get("olculer", []):
            if f"baslikBicimi: '{o['baslik_bicimi']}'" not in kanon:
                ihlal.append(f"Y2 · ölçü {o['anahtar']}: başlık biçimi sunucuda AYRIŞIK")
            basamak_metni = ", ".join(str(b) for b in o["basamaklar"])
            if f"basamaklar: [{basamak_metni}]" not in kanon:
                ihlal.append(f"Y2 · ölçü {o['anahtar']}: basamaklar sunucuda AYRIŞIK")

    # ── Y3 · SÖZLÜK PARİTESİ ───────────────────────────────────────────────
    beklenen: set[str] = set()
    for m in veri.get("metinler", []):
        beklenen.add(m["anahtar"])
    for g in veri.get("mesafe_grameri", []):
        if not g.get("devralinan"):
            beklenen.add(g["anahtar"])
    for b in veri.get("basamak_grameri", []):
        beklenen.add(b["anahtar"])
    for t in veri.get("tahtaya_giris", []):
        beklenen.add(t["anahtar"])
    for o in veri.get("olculer", []):
        beklenen.add(o["tanim_anahtari"] + ".title")
        beklenen.add(o["tanim_anahtari"] + ".desc")
    beklenen.add((veri.get("lore") or {}).get("anahtar", ""))
    mantra = veri.get("mantra") or {}
    beklenen.add(mantra.get("anahtar", ""))
    beklenen.add(mantra.get("kazanim_tarifi_anahtari", ""))
    for a in (veri.get("ux") or {}).get("voiceover_anahtarlari", []):
        beklenen.add(a)
    beklenen.discard("")

    for a in sorted(beklenen):
        if a not in en:
            ihlal.append(f"Y3 · anahtar EN sözlükte YOK: {a}")
        elif a not in tr and a not in CEVRILMEYEN:
            ihlal.append(f"Y3 · anahtar TR sözlükte YOK: {a} (çevrilmeyen değilse eksik)")
    for a in sorted(CEVRILMEYEN):
        if a in tr:
            ihlal.append(f"Y3 · [K] mantra TR'ye ÇEVRİLMİŞ: {a} — kazanılmış mantra tek dilde konuşur")
    for a in sorted(set(en) - beklenen):
        ihlal.append(f"Y3 · EN'de SAHİPSİZ anahtar: {a} (JSON onu tanımıyor)")

    # ── Y4 · BASAMAK = RECORDSLEDGER ───────────────────────────────────────
    ledger = yorumsuz(LEDGER.read_text(encoding="utf-8", errors="replace"))
    canli_basamak: dict[str, list[int]] = {}
    canli_baslik: dict[str, str] = {}
    for m in re.finditer(r'Metric\(key:\s*"(\w+)"[\s\S]*?rungs:\s*\[([^\]]+)\][\s\S]*?title:\s*\{\s*"([^"]*)"',
                         ledger):
        canli_basamak[m.group(1)] = [int(x.strip()) for x in m.group(2).split(",")]
        canli_baslik[m.group(1)] = m.group(3)
    if len(canli_basamak) == 0:
        ihlal.append("Y4 · RecordsLedger.metrics AYRIŞTIRILAMADI — vakum (kıyas anlamsız olurdu)")
    if len(canli_basamak) != len(veri.get("olculer", [])):
        ihlal.append(f"Y4 · ölçü sayısı ayrışık: canlı {len(canli_basamak)} ≠ bildirim {len(veri.get('olculer', []))}")
    for o in veri.get("olculer", []):
        k = o["anahtar"]
        if canli_basamak.get(k) != o["basamaklar"]:
            ihlal.append(f"Y4 · {k}: basamaklar canlı RecordsLedger ile AYRIŞIK "
                         f"({canli_basamak.get(k)} ≠ {o['basamaklar']})")
        # title: { "\($0) COMBO" } → biçimdeki kelimeler
        canli = canli_baslik.get(k, "").replace("\\($0)", "%d")
        if canli != o["baslik_bicimi"]:
            ihlal.append(f"Y4 · {k}: başlık biçimi AYRIŞIK ('{canli}' ≠ '{o['baslik_bicimi']}')")
        if o["baslik_bicimi"] != en.get(o["tanim_anahtari"] + ".title"):
            ihlal.append(f"Y4 · {k}: EN sözlükteki başlık biçimden AYRIŞIK")
        if o["baslik_bicimi"] != tr.get(o["tanim_anahtari"] + ".title"):
            ihlal.append(f"Y4 · {k}: TR başlık ÇEVRİLMİŞ — kutlama EN basar, liste de EN basmalı")

    # ── Y5 · KULVAR = LBMODULE ─────────────────────────────────────────────
    lb = yorumsuz(LBMODULE.read_text(encoding="utf-8", errors="replace"))
    govde = re.search(r"enum\s+LBModule\s*:[^{]*\{([\s\S]*?)\n\}", lb)
    adlar = dict(re.findall(r'case\s+(\w+)\s*=\s*"([^"]+)"', govde.group(1) if govde else ""))
    slug_govde = re.search(r"var\s+slug:\s*String\s*\{([\s\S]*?)\n\s{4}\}", govde.group(1) if govde else "")
    canli_kulvar = {}
    for m in re.finditer(r'case\s+\.(\w+):\s*return\s+"([^"]+)"', slug_govde.group(1) if slug_govde else ""):
        if m.group(1) in adlar:
            canli_kulvar[m.group(2)] = adlar[m.group(1)]
    if not canli_kulvar:
        ihlal.append("Y5 · LBModule AYRIŞTIRILAMADI — vakum")
    for k in veri.get("kulvarlar", []):
        if canli_kulvar.get(k["slug"]) != k["ad"]:
            ihlal.append(f"Y5 · kulvar {k['slug']}: ad canlı seçiciyle AYRIŞIK "
                         f"('{canli_kulvar.get(k['slug'])}' ≠ '{k['ad']}')")
    kacak = sorted(set(canli_kulvar) - {k["slug"] for k in veri.get("kulvarlar", [])})
    if kacak:
        ihlal.append(f"Y5 · telefonda seçilebilen ama bildirimde OLMAYAN tahta: {kacak}")
    girisler = {t["slug"] for t in veri.get("tahtaya_giris", [])}
    for k in veri.get("kulvarlar", []):
        if k["durum"] == "CANLI" and k["slug"] not in girisler:
            ihlal.append(f"Y5 · CANLI kulvar {k['slug']}: 'tahtaya nasıl girilir' kapısı YOK")
        if k["durum"] == "KARANLIK" and k["slug"] in girisler:
            ihlal.append(f"Y5 · KARANLIK kulvar {k['slug']}: kapısı VAR — karanlık tahta davet etmez")
        if k["durum"] == "KARANLIK" and k.get("giris_anahtari") is not None:
            ihlal.append(f"Y5 · KARANLIK kulvar {k['slug']}: giriş anahtarı null DEĞİL")

    # ── Y6 · İKİZ SAYI AYRIŞTIRILIR ────────────────────────────────────────
    watch = next((o for o in veri.get("olculer", []) if o["anahtar"] == "watch"), None)
    streak = next((k for k in veri.get("kulvarlar", []) if k["slug"] == "streak"), None)
    if not watch or "longestStreak" not in watch.get("deger_alani", ""):
        ihlal.append("Y6 · merdivenin `watch` ölçüsü longestStreak'e bağlı DEĞİL")
    if not streak or "currentStreak" not in streak.get("skor_alani", ""):
        ihlal.append("Y6 · streak kulvarının skoru currentStreak DEĞİL")
    if watch and streak and watch.get("deger_alani") == streak.get("skor_alani"):
        ihlal.append("Y6 · iki yüzey AYNI alanı kullanıyor — ikiz sayı ayrışmamış")
    if "highwater.twin" not in en or "highwater.twin" not in tr:
        ihlal.append("Y6 · ayrımı SÖYLEYEN cümle (highwater.twin) sözlükte yok")

    # ── Y7 · DEVRALINAN CÜMLE ──────────────────────────────────────────────
    canli_en = {**sd_other(CANLI_EN.with_suffix(".stringsdict")), **strings_oku(CANLI_EN)}
    canli_tr = {**sd_other(CANLI_TR.with_suffix(".stringsdict")), **strings_oku(CANLI_TR)}
    if len(canli_en) < 500 or len(canli_tr) < 500:
        ihlal.append(f"Y7 · canlı sözlük AYRIŞTIRILAMADI (EN {len(canli_en)} · TR {len(canli_tr)}) — vakum")
    devralinan = [g for g in veri.get("mesafe_grameri", []) if g.get("devralinan")]
    if len(devralinan) < 4:
        ihlal.append(f"Y7 · devralınan cümle {len(devralinan)} < 4 — ölçüm dört tanesini buldu")
    for g in devralinan:
        if canli_en.get(g["anahtar"]) != g["EN"]:
            ihlal.append(f"Y7 · {g['anahtar']}: EN canlı dizeyle AYRIŞIK "
                         f"('{canli_en.get(g['anahtar'])}' ≠ '{g['EN']}')")
        if canli_tr.get(g["anahtar"]) != g["TR"]:
            ihlal.append(f"Y7 · {g['anahtar']}: TR canlı dizeyle AYRIŞIK")
        if re.search(r"%(?!\d+\$)[@d]", g["EN"]):
            ihlal.append(f"Y7 · {g['anahtar']}: KONUMSUZ yer tutucu — iki dil aynı sırayı varsayamaz")
    canli_degerler = set(canli_en.values())
    for g in veri.get("mesafe_grameri", []):
        if not g.get("devralinan") and g["EN"] in canli_degerler:
            ihlal.append(f"Y7 · {g['hal']}: cümle canlıda AYNEN var ama devralınan işaretlenmemiş")

    # ── Y8 · SAYI ÇİVİLENMEZ ───────────────────────────────────────────────
    for kimlik, metin in oyuncu_metinleri(veri):
        if re.search(r"[0-9]", belirtecsiz(metin)):
            ihlal.append(f"Y8 · {kimlik}: oyuncu metninde ÇIPLAK RAKAM var")
    # KALİBRASYON — dedektörün kendisi sınanır (ayıklama eşik saklamıyor).
    if re.search(r"[0-9]", belirtecsiz("YOU · #%1$d · %2$@")):
        ihlal.append("Y8 · KALİBRASYON: belirteç ayıklama bozuk (yer tutucu rakam sayıldı)")
    if not re.search(r"[0-9]", belirtecsiz("TOP 10 PLAYERS WIN")):
        ihlal.append("Y8 · KALİBRASYON: ayıklama EŞİK SAYISINI saklıyor — dedektör kör")

    # ── Y9 · YASAK DİL ─────────────────────────────────────────────────────
    toplam_yasak = sum(len(v) for v in YASAK.values())
    sayac["yasak"] = toplam_yasak
    if toplam_yasak < 30:
        ihlal.append("Y9 · yasak sözlük dar — boş liste yeşil vermez")
    for kimlik, metin in oyuncu_metinleri(veri):
        for aile, kelimeler in YASAK.items():
            for k in kelimeler:
                if kelime_isabeti(metin, k):
                    ihlal.append(f"Y9 · {kimlik}: yasak dil [{aile}] → '{k}'")
    # Yasağın DAYANAĞI canlı: sözcük satın alma yüzeyinde gerçekten yaşıyor mu.
    if not re.search(r"premium lane|pass\.lane\.premium", CANLI_EN.read_text(encoding="utf-8", errors="replace"), re.I):
        ihlal.append("Y9 · 'lane' yasağının dayanağı canlıda BULUNAMADI — yasak ölçüsüz olur")
    if not re.search(r"şerit", CANLI_TR.read_text(encoding="utf-8", errors="replace"), re.I):
        ihlal.append("Y9 · 'şerit' yasağının dayanağı canlıda BULUNAMADI")
    # KALİBRASYON — yerine geçen sözcük gerçekten kullanılıyor.
    tahtali = [1 for _, m in oyuncu_metinleri(veri) if re.search(r"\bboard\b|\btahta", m, re.I)]
    if len(tahtali) < 3:
        ihlal.append("Y9 · KALİBRASYON: 'board/tahta' karşılığı kullanılmıyor — yasak bir körlük olur")

    # ── Y10 · HAREKET DÜRÜST ───────────────────────────────────────────────
    hareket = veri.get("hareket") or {}
    if hareket.get("durum") not in {"CANLI", "PARK-OLCUM"}:
        ihlal.append(f"Y10 · hareket durumu tanınmıyor: {hareket.get('durum')}")
    if hareket.get("kare_butcesi_ms") is None and len(str(hareket.get("kare_butcesi_gerekce", ""))) < 80:
        ihlal.append("Y10 · kare bütçesi null ama SEBEBİ yazılı değil")
    if hareket.get("repeatForever"):
        ihlal.append("Y10 · repeatForever beyan edildi — durdurma sözü verilemeyen hareket eklenmez")
    if hareket.get("tap_zone_temasi", 1) != 0:
        ihlal.append("Y10 · tap zone teması 0 DEĞİL — LFA DONUK")
    rdl_kaynak = yorumsuz(RDL.read_text(encoding="utf-8", errors="replace")) if RDL.exists() else ""
    tasarlanan = hareket.get("tasarlanan") or []
    if len(tasarlanan) < 3:
        ihlal.append("Y10 · tasarlanan hareket kalemi < 3 — kapsam dar")
    for h in tasarlanan:
        an = h.get("an", "?")
        # Reduce Motion hâli HER kalemde YAZILI olmak zorunda; uzunluk şartı
        # yalnız GERÇEKTEN hareket eden kaleme uygulanır. Hareketsiz bir
        # kaleme 40 karakter şartı koymak, dolgu yazmaya davettir — ve dolgu
        # bir belge değildir.
        rm = str(h.get("reduce_motion_hali", "")).strip()
        hareketli = bool(h.get("rdl_yolu")) or (h.get("sure_ms") or 0) > 0
        if not rm:
            ihlal.append(f"Y10 · {an}: Reduce Motion hâli YAZILI DEĞİL")
        elif hareketli and len(rm) < 40:
            ihlal.append(f"Y10 · {an}: hareket var ama Reduce Motion hâli tek kelime — boşluk değil DÜRÜST hâl")
        if not str(h.get("yasam_dongusu", "")).strip():
            ihlal.append(f"Y10 · {an}: yaşam döngüsü yazılı değil")
        if len(str(h.get("sure_dayanagi", "")).strip()) < 40:
            ihlal.append(f"Y10 · {an}: süre/maliyet DAYANAĞI yazılı değil")
        yol = h.get("rdl_yolu")
        if yol:
            if re.search(r"withAnimation\s*\(|easeInOut\s*\(\s*duration", yol):
                ihlal.append(f"Y10 · {an}: doğrudan withAnimation/easeInOut kaçağı — Reduce Motion kapısını atlar")
            for t in re.findall(r"RDLMotion\.(\w+)", yol):
                if rdl_kaynak and not re.search(rf"\b{t}\b", rdl_kaynak):
                    ihlal.append(f"Y10 · {an}: `RDLMotion.{t}` canlı sözlükte YOK")
        if h.get("ship") == "PARK-OLCUM" and h.get("sure_ms") not in (None, 210):
            pass  # park kalemi bir süre BEYAN edebilir; ölçüm borcu ayrıca yazılı
    for swift in sorted((IOS_KOK / "CryptoHighway/Components/ParallelLanes").rglob("*.swift")):
        sayac["swift"] += 1
        kod = yorumsuz(swift.read_text(encoding="utf-8", errors="replace"))
        if re.search(r"\bwithAnimation\s*\(", kod):
            ihlal.append(f"Y10 · {swift.name}: doğrudan `withAnimation(`")
        if re.search(r"easeInOut\s*\(\s*duration\s*:", kod):
            ihlal.append(f"Y10 · {swift.name}: `.easeInOut(duration:` kaçağı")
        if "repeatForever" in kod and "onDisappear" not in kod:
            ihlal.append(f"Y10 · {swift.name}: `repeatForever` var, `onDisappear` YOK")
    cekirdek_kod = yorumsuz(CEKIRDEK.read_text(encoding="utf-8", errors="replace"))
    ithaller = set(re.findall(r"^\s*import\s+(\w+)", cekirdek_kod, flags=re.M))
    if ithaller != {"Foundation"}:
        ihlal.append(f"Y10 · saf çekirdek yalnız Foundation ithal eder; bulunan: {sorted(ithaller)}")
    for desen, ad in ((r"\bDate\(\)", "Date() — zaman girdi olmalı"),
                      (r"\bUserDefaults\b", "UserDefaults — kutlama muhasebesi okunmaz"),
                      (r"\bStoreKit\b|\bSKProduct\b|purchase", "mağazaya yol"),
                      (r"\bURL\(", "URL — ağ yok"),
                      (r"\bP1X\b|\bGold\b", "ekonomi alanı")):
        if re.search(desen, cekirdek_kod):
            ihlal.append(f"Y10 · saf çekirdek {ad} taşıyor")
    if strict:
        try:
            p = subprocess.run(
                ["xcrun", "swiftc", "-O", "-parse-as-library", "-o", "/tmp/pk_guard_probe",
                 str(CEKIRDEK), str(SINAV)],
                capture_output=True, text=True, timeout=420)
            sayac["typecheck"] = f"exit={p.returncode}"
            if p.returncode != 0:
                ihlal.append(f"Y10 · çekirdek DERLENMEDİ: {p.stderr.strip().splitlines()[:1]}")
            else:
                r = subprocess.run(["/tmp/pk_guard_probe"], capture_output=True, text=True, timeout=120)
                sayac["sinav"] = f"exit={r.returncode}"
                if r.returncode != 0:
                    kirmizi = [s for s in r.stdout.splitlines() if "✕" in s]
                    ihlal.append(f"Y10 · saf çekirdek SINAVI kırmızı: {kirmizi[:3]}")
        except (OSError, subprocess.SubprocessError) as e:
            ihlal.append(f"Y10 · derleme/sınav koşamadı: {e}")

    # ── Y11 · ULAŞILABİLİRLİK ──────────────────────────────────────────────
    ux = veri.get("ux") or {}
    dokunuslar = ux.get("dokunus") or []
    if len(dokunuslar) < 2:
        ihlal.append("Y11 · dokunuş yolu iki yüzey için de yazılı değil")
    for d in dokunuslar:
        kat = d.get("katman")
        if not isinstance(d.get("dokunusSayisi"), int) or d["dokunusSayisi"] > 2:
            ihlal.append(f"Y11 · {kat}: {d.get('dokunusSayisi')} dokunuş — kazanılmış şey uzakta durmaz (≤2)")
        if not isinstance(d.get("hedefAlaniPt"), (int, float)) or d["hedefAlaniPt"] < 44:
            ihlal.append(f"Y11 · {kat}: hedef alanı {d.get('hedefAlaniPt')}pt < 44")
        if d.get("voiceOverRolu") != "DÜĞME":
            ihlal.append(f"Y11 · {kat}: tap jesti VoiceOver'a DÜĞME demiyor")
    bos = ux.get("bos_durum_anahtarlari") or {}
    for kat in {d.get("katman") for d in dokunuslar}:
        if kat not in bos:
            ihlal.append(f"Y11 · {kat}: boş durum anahtarı YOK")
    for a in bos.values():
        if a not in en or a not in tr:
            ihlal.append(f"Y11 · boş durum dizesi eksik: {a}")
    for a in ux.get("voiceover_anahtarlari", []):
        if a not in en or a not in tr:
            ihlal.append(f"Y11 · VoiceOver anahtarı eksik: {a}")
    if ux.get("geri_sayim") or ux.get("yaklasma_bildirimi"):
        ihlal.append("Y11 · sahte aciliyet: geri sayım / yaklaşma bildirimi beyan edilmiş")

    # ── Y12 · SATILMAZ · SIFIRLANMAZ ───────────────────────────────────────
    satis = veri.get("satis") or {}
    if satis.get("satilir_mi") is not False:
        ihlal.append("Y12 · satilir_mi false DEĞİL")
    if satis.get("sifirlanabilir") is not False:
        ihlal.append("Y12 · sifirlanabilir false DEĞİL — kazanılan iz yalnız YUKARI hareket eder")
    if satis.get("paraya_kisalir_mi") is not False:
        ihlal.append("Y12 · paraya kısalabilir beyan edilmiş — pay-to-win yapısal imkânsız")
    if str(satis.get("hizlandirici", "")).upper() != "YOK":
        ihlal.append("Y12 · hızlandırıcı beyan edilmiş")
    if sunucu_kok is not None:
        rekor = (sunucu_kok / "src/features/user/user-record.service.ts")
        if not rekor.exists():
            ihlal.append("Y12 · monotoniklik çapası YOK (user-record.service.ts)")
        else:
            kod = rekor.read_text(encoding="utf-8", errors="replace")
            if "GREATEST" not in kod:
                ihlal.append("Y12 · monotoniklik dayanağı (GREATEST) sunucuda BULUNAMADI")
            if "Rekor satılmaz" not in kod:
                ihlal.append("Y12 · 'Rekor satılmaz' mührü sunucuda BULUNAMADI")
    almadiklarimiz = veri.get("almadiklarimiz") or []
    if len(almadiklarimiz) < 4:
        ihlal.append("Y12 · ALMADIKLARIMIZ dar — her üretim bir kopyalanmayacaklar gerekçesi taşır")
    for a in almadiklarimiz:
        if len(str(a.get("sebep", "")).strip()) < 60:
            ihlal.append(f"Y12 · almadığımız {a.get('kimlik')}: gerekçe yazılı değil")
    if len(veri.get("olcum_borclari") or []) < 2:
        ihlal.append("Y12 · ölçüm borcu yazılı değil — ölçülmeyen şey borç olarak durur")

    return ihlal, sayac


def main() -> int:
    strict = "--strict" in sys.argv[1:]
    ihlal, sayac = kosu(strict=strict)
    print("═" * 74)
    print("PARALEL KULVAR — HIGH WATER · iOS içerik nöbeti" + (" (--strict)" if strict else ""))
    print(f"  anahtar: {sayac.get('anahtar', 0)} · kalem: {sayac.get('kalem', 0)} · "
          f"yasak kelime: {sayac.get('yasak', 0)} · çapa: {sayac.get('sunucu_kalem', 0)} · "
          f"ParallelLanes/*.swift: {sayac.get('swift', 0)}")
    print(f"  sunucu kökü: {sayac.get('sunucu', '—')}")
    print(f"  derleme: {sayac.get('typecheck', '—')} · saf çekirdek sınavı: {sayac.get('sinav', '—')}")
    print("═" * 74)
    if ihlal:
        for i in ihlal:
            print(f"🔴 {i}")
        print(f"\n🔴 {len(ihlal)} İHLAL")
        return 1
    if (sayac.get("anahtar", 0) == 0 or sayac.get("kalem", 0) == 0
            or sayac.get("yasak", 0) == 0 or sayac.get("sunucu_kalem", 0) == 0
            or sayac.get("swift", 0) == 0):
        print("🔴 VAKUM — hiçbir anahtar/kalem/yasak/çapa taranmadı; yeşil bu hâlde anlamsızdır")
        return 1
    print(f"✅ TEMİZ — on üç yasa tutuyor · {sayac['anahtar']} anahtar · ayna ≡ sunucu ≡ canlı ekran")
    return 0


if __name__ == "__main__":
    sys.exit(main())
