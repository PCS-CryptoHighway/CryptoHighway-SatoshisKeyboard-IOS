#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
PAKET ADI · ORAN ETİKETİ · FORGE RET NÖBETİ — Packs ekranı adı ve oran
satırını dil kataloğundan, forge ret cümlesini Server'dan okur
(2026-10-09 iOS Blok 117, orkestra local_8d536373; Server Blok 113)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
DERSLER KARAR 82: paket adı bir tanımdır, TR'de çevrilir ("Scroll Paketi",
"Kozmetik Paketi"); oran etiketi de çevrilir. Server i18n `paket:ad.<id>` ve
`paket:oran.<paket>.<oran>` anahtarlarını taşır (EN = `PACKS` bayt bayt);
`GET /sk/packs` `name`/`label` EN kod adı kalır. iOS kartı, onay penceresi,
sandık başlığı `paket.name`, oran tablosu `satir.label` basıyordu → TR oyuncu
"Scroll Pack", "Common cosmetic" okuyordu. `errors.pack.giftPackCosmeticOnly`
TR'si "Cosmetic Pack" taşıyordu (KARAR 82 c).
DERSLER KARAR 83: forge `NO_COPY_SCROLL` / `NO_BOOST_SCROLL` ret cümlesinin
tek kaynağı Server `engelMetni`; iOS yedek kataloğu onunla bayt bayt aynı.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  A1 · AD OKUMA   — `SK/Paket` görünümleri paket adını `SKPaketDTO.ad`dan
                    basar; `paket.name` görünüm/metin kaynağı değil (0).
  A2 · AD ANAHTAR — `ad` Server'ın her paket kimliğini sabit
                    `"sk.paket.ad.<id>"`e bağlar; bilinmeyende sunucunun `name`i.
  O1 · ORAN OKUMA — oran tablosu satırı `SKPaketOranDTO.etiket(paket:)`den;
                    `Text(verbatim: <x>.label)` 0; tablo paket kimliğini alır.
  O2 · ORAN ANAHTAR — `etiket(paket:)` `"sk.paket.oran.\\(paket).\\(id)"`
                    okur, yedek sunucunun `label`ı.
  D1 · DİL        — Server `PACKS`in her `sk.paket.ad.<id>` ve her
                    `sk.paket.oran.<paket>.<oran>` anahtarı EN + TR katalogda;
                    EN değeri Server `name`/`label` ile bayt bayt.
  D2 · TR AD      — TR katalogların hiçbir değerinde Server paket adı (EN,
                    "… Pack") geçmez (KARAR 82 c).
  F1 · FORGE      — `SKOrsEngelMetni` NO_COPY_SCROLL/NO_BOOST_SCROLL'u
                    `sk.ors.engel.copyyok/boostyok`a bağlar, sunucu cümlesini
                    önce çizer; katalog EN+TR = Server `engelMetni` bayt bayt.
                    iOS Blok 137 (Server 128, KARAR 57 d): TRIAL / LEGEND_LOST
                    → `sk.ors.engel.trial/kayip` da (TR "Deneme klavyeleri
                    reforge edilemez." · "…Kaybedilen klavye…"). EN istisnası
                    dar ve kendiliğinden kapanır: `EN_KESME` kodlarında Server
                    EN'i tipografik kesme (’) taşıyor (DENETIM-TR-ONAY-2 Not-3,
                    Server dilimi bekliyor) → EN yalnız ’ = ' sayılarak
                    karşılaştırılır; Server bayt bayt eşitlenince istisna
                    BAYAT → kırmızı.
VAKUM: Server `packs.rules.ts` / `engel.rules.ts` yoksa YEŞİL DEMEZ (2);
paket ya da oran kimliği 0 ise KIRMIZI.
Mutasyon: `python3 tools/numbers/sk_paket_ad_oran_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

UYG = KOK / "CryptoHighway"
PAKET = UYG / "SK/Paket"
SERVIS = PAKET / "SKPaketServisi.swift"
ORAN = PAKET / "SKOranTablosu.swift"
ORS = UYG / "SK/Ors/SKOrsServisi.swift"
LOC = UYG / "Localization"
EN_LOC = LOC / "en.lproj/Localizable.strings"
TR_LOC = LOC / "tr.lproj/Localizable.strings"
STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def tablo(yol: Path) -> dict[str, str]:
    t: dict[str, str] = {}
    for s in yol.read_text(encoding="utf-8").splitlines():
        m = STRINGS_SATIR.match(s)
        if m:
            t[m.group(1)] = m.group(2)
    return t


def govde(t: str, imza: str) -> str:
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        d += t[k] == "{"
        d -= t[k] == "}"
        if d == 0:
            return t[j:k + 1]
    return ""


def sunucu_paketleri(ps: str) -> dict[str, tuple[str, list[tuple[str, str]]]]:
    """`PACKS` → {paket: (name, [(oran id, label)…])}. Bir paketin oranları
    kendi `id:`inden sonraki ilk `odds: [ … ]` bloğudur."""
    cikti: dict[str, tuple[str, list[tuple[str, str]]]] = {}
    for m in re.finditer(r"id:\s*'([a-z]+)',\s*\n\s*name:\s*'([^']*)'", ps):
        pid, ad = m.group(1), m.group(2)
        o = ps.find("odds:", m.end())
        if o < 0:
            continue
        a = ps.find("[", o)
        d = 0
        for k in range(a, len(ps)):
            d += ps[k] == "["
            d -= ps[k] == "]"
            if d == 0:
                blok = ps[a:k + 1]
                break
        else:
            blok = ""
        cikti[pid] = (ad, re.findall(r"id:\s*'([a-z0-9-]+)',\s*label:\s*'([^']*)'", blok))
    return cikti


def sunucu_engel(es: str, kod: str) -> tuple[str, str] | None:
    """`engelMetni` dalı → (en, tr). Tek satır (`{ en: '…', tr: '…' }`) ya da
    çok satır, tek ya da çift tırnak (LEGEND_LOST EN'i "Satoshi's" taşır)."""
    m = re.search(rf"case '{kod}':\s*return\s*\{{\s*en:\s*(['\"])(.*?)\1,\s*tr:\s*(['\"])(.*?)\3,?\s*\}}", es, re.S)
    return (m.group(2), m.group(4)) if m else None


# F1 · forge ret kodları → iOS yedek katalog anahtarı.
F1_KODLAR = (
    ("NO_COPY_SCROLL", "sk.ors.engel.copyyok"),
    ("NO_BOOST_SCROLL", "sk.ors.engel.boostyok"),
    ("TRIAL", "sk.ors.engel.trial"),
    ("LEGEND_LOST", "sk.ors.engel.kayip"),
)
# Dar EN istisnası (DENETIM-TR-ONAY-2-2026-10-09.md Not-3): Server EN ’, i18n EN '.
EN_KESME = {"TRIAL", "LEGEND_LOST"}


def main() -> int:
    sunucu = ortak_kok("ev")
    paketler = sunucu / "src/features/sk-klavye/packs.rules.ts"
    engel = sunucu / "src/features/sk-forge/engel.rules.ts"
    for p in (paketler, engel):
        if not p.exists():
            print(f"🔴 VAKUM: Server {p.name} yok ({sunucu}) — ÖLÇÜLEMEDİ")
            return 2
    for p in (SERVIS, ORAN, ORS, EN_LOC, TR_LOC):
        if not p.exists():
            print(f"🔴 VAKUM: {p.relative_to(KOK)} yok — ölçülemedi")
            return 2

    paket = sunucu_paketleri(paketler.read_text(encoding="utf-8"))
    k: list[str] = []
    oran_say = sum(len(o) for _, o in paket.values())
    if not paket or oran_say == 0:
        k.append(f"D1 Server `PACKS` okunamadı (paket {len(paket)} · oran {oran_say})")

    swift = {p: yorumsuz(p.read_text(encoding="utf-8")) for p in sorted(PAKET.rglob("*.swift"))}
    servis = swift.get(SERVIS, "")

    # ── A1 ad okuma ────────────────────────────────────────────────────────
    for p, t in swift.items():
        for m in re.finditer(r"\bpaket\.name\b", t):
            satir = t.count("\n", 0, m.start()) + 1
            k.append(f"A1 {p.relative_to(KOK)}:{satir} paket adını sunucunun yalnız-EN `name`inden basıyor")
    if not any(re.search(r"\bpaket\.ad\b", t) for p, t in swift.items() if p != SERVIS):
        k.append("A1 hiçbir paket görünümü `.ad` okumuyor")

    # ── A2 ad anahtarı ─────────────────────────────────────────────────────
    ad = govde(servis, "var ad: String")
    if not ad:
        k.append("A2 `SKPaketDTO.ad` yok")
    if re.search(r'"sk\.paket\.ad\.\\\(', ad):
        k.append("A2 `ad` dinamik anahtar kuruyor (sabit anahtar olmalı)")
    for pid in paket:
        if not re.search(rf'case\s+"{pid}"\s*:\s*return\s+AppLocale\.t\(\s*"sk\.paket\.ad\.{pid}"\s*,\s*value:\s*name\s*\)', ad):
            k.append(f"A2 `ad` `{pid}` → `sk.paket.ad.{pid}` (yedek `name`) bağlamıyor")
    if ad and not re.search(r"default\s*:\s*return\s+name\b", ad):
        k.append("A2 bilinmeyen kimlikte sunucunun `name`ine düşmüyor")

    # ── O1 / O2 oran ───────────────────────────────────────────────────────
    for p, t in swift.items():
        if re.search(r"Text\(\s*verbatim:\s*\w+\.label\s*\)", t):
            k.append(f"O1 {p.relative_to(KOK)} oran satırını sunucunun yalnız-EN `label`ından basıyor")
    oran_t = swift.get(ORAN, "")
    if not re.search(r"\.etiket\(\s*paket:\s*paketId\s*\)", oran_t):
        k.append("O1 `SKOranTablosu` satırı `etiket(paket: paketId)` okumuyor")
    if not re.search(r"let\s+paketId\s*:\s*String", oran_t):
        k.append("O1 `SKOranTablosu` paket kimliğini almıyor (`paketId`)")
    if not any(re.search(r"SKOranTablosu\(\s*paketId:\s*paket\.id\s*,", t) for t in swift.values()):
        k.append("O1 kart oran tablosuna `paketId: paket.id` vermiyor")
    et = govde(servis, "func etiket(paket: String) -> String")
    if not (re.search(r'func etiketAnahtari\(paket: String\) -> String \{\s*"sk\.paket\.oran\.\\\(paket\)\.\\\(id\)"\s*\}', servis)
            and re.search(r'AppLocale\.t\(\s*etiketAnahtari\(paket:\s*paket\)\s*,\s*value:\s*label\s*\)', et)):
        k.append("O2 `SKPaketOranDTO.etiket(paket:)` `sk.paket.oran.<paket>.<id>` (yedek `label`) okumuyor")

    # ── D1 dil ─────────────────────────────────────────────────────────────
    en, tr = tablo(EN_LOC), tablo(TR_LOC)
    for pid, (ad_en, oranlar) in paket.items():
        cift = [(f"sk.paket.ad.{pid}", ad_en)] + [(f"sk.paket.oran.{pid}.{oid}", lab) for oid, lab in oranlar]
        for a, metin in cift:
            if a not in en:
                k.append(f"D1 EN `{a}` yok")
            elif en[a] != metin:
                k.append(f"D1 EN `{a}` «{en[a]}» ≠ Server PACKS «{metin}»")
            if a not in tr:
                k.append(f"D1 TR `{a}` yok")
            elif tr[a] == metin and a.startswith("sk.paket.ad."):
                k.append(f"D1 TR `{a}` EN adı aynen taşıyor («{metin}», KARAR 82 a)")

    # ── D2 TR'de EN paket adı ──────────────────────────────────────────────
    adlar = [ad_en for ad_en, _ in paket.values()]
    for yol in sorted((LOC / "tr.lproj").glob("*.strings")):
        for anahtar, deger in tablo(yol).items():
            for a in adlar:
                if a in deger:
                    k.append(f"D2 TR {yol.name} `{anahtar}` EN paket adı «{a}» taşıyor (KARAR 82 c)")

    # ── F1 forge ret cümlesi ───────────────────────────────────────────────
    es = engel.read_text(encoding="utf-8")
    ors = yorumsuz(ORS.read_text(encoding="utf-8"))
    for kod, anahtar in F1_KODLAR:
        s = sunucu_engel(es, kod)
        if not s:
            k.append(f"F1 Server `engelMetni` `{kod}` cümlesi okunamadı")
            continue
        if not re.search(rf'case\s+"{kod}"\s*:\s*return\s+"{re.escape(anahtar)}"', ors):
            k.append(f"F1 `SKOrsEngelMetni` `{kod}` → `{anahtar}` bağlamıyor")
        if kod in EN_KESME:
            if s[0] == en.get(anahtar):
                k.append(f"F1 BAYAT İSTİSNA: `{kod}` EN artık bayt bayt aynı — `EN_KESME`den çıkar")
            elif s[0].replace("\u2019", "'") == en.get(anahtar):
                s = (en.get(anahtar), s[1])
        for dil, tab, beklenen in (("EN", en, s[0]), ("TR", tr, s[1])):
            if tab.get(anahtar) != beklenen:
                k.append(f"F1 {dil} `{anahtar}` «{tab.get(anahtar)}» ≠ Server engelMetni «{beklenen}»")
    if not re.search(r"sunucu\?\.metin\s*\?\?\s*AppLocale\.t\(\s*anahtar\(kod\)\s*\)", ors):
        k.append("F1 önizleme engeli sunucu cümlesini önce çizmiyor (`sunucu?.metin ?? katalog`)")

    if k:
        for x in k:
            print(f"🔴 {x}")
        print(f"🔴 PAKET ADI · ORAN · FORGE RET: {len(k)} ihlal")
        return 1
    print(f"✅ PAKET ADI · ORAN · FORGE RET: {len(paket)} paket · {oran_say} oran · `sk.paket.ad/oran.*` EN+TR · "
          f"EN = Server PACKS · TR'de EN paket adı 0 · forge ret {len(F1_KODLAR)} kod = engelMetni · Server {sunucu.name}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
