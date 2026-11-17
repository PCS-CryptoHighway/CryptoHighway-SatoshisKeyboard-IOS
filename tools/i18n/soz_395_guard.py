#!/usr/bin/env python3
"""
SÖZ 395 NÖBETİ — KARAR 120 iOS dilimi · DERSLER KARAR 120 a · b · d (+ 57 d · 59 b · 118 a/f)
(iOS Blok 395 `sk-ios-soz-395`; not `KARAR-NOTU-120-COPY-TECHIZAT-2026-10-22.md` §1 · §2 · §4 · §8;
 onay 82 §D-1 · D-3 · D-7; Server eşi b0455aec (387: ⓘ «Teçhizat» + Sefer TABAN ORAN, iOS 392 aynası))

═══ NEDEN ═════════════════════════════════════════════════════════════════
 (a) Aynı Copy/Boost Scroll iki motoru besler: CH teçhizatında Copy +9'a kadar, Boost +%5/scroll; SK
 klavyesinde ve Quantum Reforge Master'ında Copy her adımda, tek Boost %100. Abonelik ve rehber satırı
 yalnız CH kuralını söylüyordu. (b) equipment/gear/loadout rolünün TR sözü «teçhizat»; iOS'ta «DONANIM»,
 «kuşam», «kurulum» kalmıştı. (d) «Her upgrade … ulaşılabilir»: İngilizce söze ek düşmüş; aynı EN'in
 ekranda görünen ikizinin baytı alınır.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  S1 ÇAPA — TR 16 değer (Localizable 10 · SKLfk 1 · Sefer canlı + bekleyen 2 · Anteroom bekleyen 3) +
     EN 5 değer bayt bayt.
  S1b KAYNAK — iOS'un kendi tek kaynakları aynı baytı taşır: `sefer-icerik.json` › `yuzey_metinleri_ios`
     `sefer.a11y.send` TR · `anteroom-icerik.json` NO_DASH `oda_satiri_TR` (eski bayt 0).
  S1c SERVER AYNASI — `sefer.reject.bought` (Server `satinAlinmisRetTr`, Blok 400 · onay 90) canlı +
     bekleyen tabloda Server baytı; «parça» 0. Blok 407'de BEKLER_SERVER istisnası bununla kapandı.
  S2 MOTOR — beş scroll satırı iki motoru adıyla söyler: TR «teçhizat» + «klavye», EN "equipment" +
     "keyboard"; EN'de bozuk "(x +" 0.
  S3 SÖZ — tr.lproj tabloları + ContentPacks TR bekleyenleri + ⓘ TR aynası: «donanım» 0 · «kuşam» 0 ·
     «kuşanım» 0 · EN'i equipment/gear/loadout diyen değerde «kurulum» 0 · «Her upgrade» 0. Server aynası
     `sk.*` bu yasanın dışındadır.
  S4 LİTERAL — `LFAItemEquipSection` başlığı `Text("EQUIPMENT")` = LocalizedStringKey; TR tabloda
     `"EQUIPMENT" = "TEÇHİZAT"` (ekranda TR TEÇHİZAT). `Text(verbatim:)` ya da düz String'e dönerse 🔴.
  S5 DEFTER — onay 88 (`DENETIM-TR-ONAY-88-IOS-2026-10-23.md`): 14 ONAY + 2 DÜZELT (B-1 okuyanın baytı,
     Python eşitliği; 10-22 kuralı) → 16 satır `soz395_onayli.txt`te, `soz395_onaysiz_tr.txt` boş.
     Ters kural: onaylı satır onaysız deftere dönerse ya da onaylı defterden düşerse 🔴.
  V1 VAKUM — TR değer ≥ 5000 · ⓘ TR yaprak ≥ 1500.
"""
from __future__ import annotations
import json
import os
import pathlib
import re
import sys

KOK = pathlib.Path(os.environ.get("SK_SOZ395_KOK") or pathlib.Path(__file__).resolve().parents[2])
LOC = KOK / "CryptoHighway" / "Localization"
PAKET = KOK / "ContentPacks"
BILGI_TR = KOK / "CryptoHighway" / "SK" / "Bilgi" / "icerik-tr"
EQUIP = KOK / "CryptoHighway" / "Components" / "LFAGame" / "LFAItemEquipSection.swift"
DEFTER = KOK / "tools" / "i18n" / "soz395_onaysiz_tr.txt"
ONAYLI = KOK / "tools" / "i18n" / "soz395_onayli.txt"

LZ_TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
LZ_EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
LFK_TR = "CryptoHighway/Localization/tr.lproj/SKLfk.strings"
SEFER_TR = "CryptoHighway/Localization/tr.lproj/Sefer.strings"
SEFER_BEK = "ContentPacks/sefer/Sefer.tr.strings.pending"
ANTE_BEK = "ContentPacks/anteroom/Anteroom.tr.strings.pending"
UP1 = ("Subs grant monthly Gold + Boost Scrolls + equipment. Every upgrade is reachable via gameplay alone "
       "— subs only accelerate the climb.")
UP2 = "Subs grant monthly equipment + scrolls — speeds you up, never gates content. Every upgrade is reachable via gameplay alone."

# Kaynak: not = KARAR-NOTU-120 baytı · ikiz = aynı EN'in ekrandaki anahtarı · orkestra = notta bayt yok,
# yalnız söz değişti (rapor "orkestra baytı").
TR_CAPA = {
    (LZ_TR, "guide.forge.i4"): "Copy Scroll feda eşyasının yerine geçer: klavyede ve Quantum Reforge Master'ında her adımda; teçhizatta yalnız Standard'da +9'a kadar — Paragon geçişi ve üstü gerçek feda ister.",  # not §1
    (LZ_TR, "subs.basic.fp4"): "3x Copy Scroll (feda yerine geçer: klavyede her adım, teçhizatta +9'a kadar)",  # not §1
    (LZ_TR, "guide.forge.i3"): "Boost Scroll: teçhizatta her biri +%5 başarı şansı (en çok +%25); klavyede ve Quantum Reforge Master'ında tek Boost Scroll şansı %100 yapar.",  # not §1
    (LZ_TR, "subs.basic.fp3"): "3x Boost Scroll (teçhizatta her biri +%5, klavyede %100 başarı)",  # onay 88 §B B-1 (sha256[:12] 5dd8b4b61343)
    (LZ_TR, "purchase.starter.item2"): "3x Boost Scroll (teçhizatta her biri +%5, klavyede %100 başarı)",  # onay 88 §B B-1 (sha256[:12] 5dd8b4b61343)
    (LZ_TR, "subs.basic.fp2"): "Reforge'a hazır 1 taban teçhizat",  # not §2 A6
    (LZ_TR, "Badge slots & loadout"): "Rozet yuvaları ve teçhizat",  # not §2 A2
    (LZ_TR, "lfa.tut.nav.equip.sub"): "Rozet yuvaları ve teçhizat",  # not §2 A2
    (LFK_TR, "lfk.loadout"): "TEÇHİZAT · GÜÇLER YALNIZ LFK'DA ÇALIŞIR",  # not §2 A1
    (SEFER_TR, "sefer.a11y.send"): "Gönder. Dönene kadar teçhizatından çıkar.",  # not §2 A5 · Onay 293
    (SEFER_BEK, "sefer.a11y.send"): "Gönder. Dönene kadar teçhizatından çıkar.",  # not §2 A5 · Onay 293
    (ANTE_BEK, "anteroom.op.line.NO_DASH"): "Altmış zincir, ölçülü bir kese. Denemediğin bir teçhizatı açığa çıkaracak kadar uzun.",  # orkestra
    (ANTE_BEK, "anteroom.cut.unmet"): "Teçhizatın bu kesiğe henüz uymuyor.",  # orkestra
    (ANTE_BEK, "anteroom.cut.met"): "Teçhizatın bu kesiğe uyuyor.",  # orkestra
    (LZ_TR, UP1): "Abonelik her ay Gold, Boost Scroll ve teçhizat verir. Her yükseltmeye oynayarak da ulaşılır; abonelik yolu kısaltır.",  # ikiz subs.upgrade.body
    (LZ_TR, UP2): "Abonelikler aylık teçhizat + scroll verir — seni hızlandırır, içeriği asla kilitlemez. Her yükseltmeye yalnız oynayarak da ulaşılır.",  # ikiz subsTut.hero.body
}
# D-7 ikizleri: ekranda görünen anahtarlar (SubscriptionStatus · SubscriptionTutorialView).
IKIZ = {(LZ_TR, UP1): "subs.upgrade.body", (LZ_TR, UP2): "subsTut.hero.body"}
EN_CAPA = {
    "guide.forge.i4": "Copy Scrolls replace the sacrifice item: on keyboards and Quantum Reforge Masters at every step; on equipment only on Standard, up to +9 — the Paragon step and above need a real sacrifice.",
    "subs.basic.fp4": "3x Copy Scroll (replaces the sacrifice: every step on keyboards, up to +9 on equipment)",
    "guide.forge.i3": "Boost Scrolls: +5% success chance each on equipment (max +25%); on keyboards and Quantum Reforge Masters one Boost Scroll makes it 100%.",
    "subs.basic.fp3": "3x Boost Scroll (+5% each on equipment, 100% on keyboards)",
    "purchase.starter.item2": "3x Boost Scroll (+5% each on equipment, 100% on keyboards)",
}
JSON_KAYNAK = (
    ("ContentPacks/sefer/sefer-icerik.json", "Gönder. Dönene kadar teçhizatından çıkar.",
     "Sefere yolla. Dönene kadar kurulumundan çıkar."),
    ("ContentPacks/anteroom/anteroom-icerik.json",
     "Altmış zincir, ölçülü bir kese. Denemediğin bir teçhizatı açığa çıkaracak kadar uzun.",
     "Altmış zincir, ölçülü bir kese. Denemediğin bir kurulumu açığa çıkaracak kadar uzun."),
)
MOTOR = ("guide.forge.i4", "subs.basic.fp4", "guide.forge.i3", "subs.basic.fp3", "purchase.starter.item2")
# Server'ın sahibi olduğu satır (sefer_icerik_guard Y3 aynası): Server Blok 400 `satinAlinmisRetTr`, onay 90
# (sha256[:12] 56072f9890fe) → Onay 293 «gönderilmez» (823f8b0700d6). Onay 88 defterinin dışında → S5'e girmez.
SERVER_RET = "Satın alınmış teçhizat gönderilmez. Yalnız kazandığın gider."
SERVER_AYNA = {(SEFER_TR, "sefer.reject.bought"): SERVER_RET, (SEFER_BEK, "sefer.reject.bought"): SERVER_RET}

SATIR = re.compile(r'^\s*(?:/\*[^*]*\*/\s*)?"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)
SOZ = re.compile(r"(?<![\wçğıöşü])(donanım|kuşam|kuşanım)")
KURULUM = re.compile(r"(?<![\wçğıöşü])kurulum")
ROL_EN = re.compile(r"(?i)\b(equipment|gear|loadout)\b")


def coz(s: str) -> str:
    return re.sub(r"\\(.)", lambda m: {"n": "\n", "t": "\t"}.get(m.group(1), m.group(1)), s)


def kucuk(s: str) -> str:
    return s.replace("İ", "i").replace("I", "ı").lower()


def tablo(goreli: str) -> dict[str, str]:
    f = KOK / goreli
    if not f.exists():
        return {}
    return {coz(m.group(1)): coz(m.group(2)) for m in SATIR.finditer(f.read_text(encoding="utf-8"))}


def yapraklar(o, yol=""):
    if isinstance(o, dict):
        for a, v in o.items():
            yield from yapraklar(v, f"{yol}.{a}" if yol else a)
    elif isinstance(o, list):
        for i, v in enumerate(o):
            yield from yapraklar(v, f"{yol}[{i}]")
    elif isinstance(o, str):
        yield yol, o


def main() -> int:
    bulgu: list[str] = []
    tr_dosyalar = [p.relative_to(KOK).as_posix() for p in sorted((LOC / "tr.lproj").glob("*.strings"))] + \
                  [p.relative_to(KOK).as_posix() for p in sorted(PAKET.rglob("*.tr.strings*"))]
    tr = {g: tablo(g) for g in tr_dosyalar}
    en_lz = tablo(LZ_EN)
    tr_sayi = sum(len(t) for t in tr.values())

    # S1
    for (g, k), bek in TR_CAPA.items():
        v = tr.get(g, {}).get(k)
        if v != bek:
            bulgu.append(f"S1 TR {g.rsplit('/', 1)[-1]}:{k[:50]} «{(v or '—')[:60]}» ≠ «{bek[:60]}»")
    for (g, k), ikiz in IKIZ.items():
        if tr[g].get(k) != tr[g].get(ikiz):
            bulgu.append(f"S1 ikiz {k[:40]} ≠ {ikiz} (KARAR 120 d: ikizin baytı)")
    for k, bek in EN_CAPA.items():
        if en_lz.get(k) != bek:
            bulgu.append(f"S1 EN {k} «{(en_lz.get(k) or '—')[:60]}» ≠ «{bek[:60]}»")

    # S1b
    for g, yeni, eski in JSON_KAYNAK:
        f = KOK / g
        metin = json.dumps(json.loads(f.read_text(encoding="utf-8")), ensure_ascii=False) if f.exists() else ""
        if yeni not in metin or eski in metin:
            bulgu.append(f"S1b {g.rsplit('/', 1)[-1]} tek kaynak yeni baytı taşımıyor «{yeni[:50]}»")

    # S1c
    for (g, k), bek in SERVER_AYNA.items():
        v = tr.get(g, {}).get(k)
        if v != bek or "parça" in kucuk(v or ""):
            bulgu.append(f"S1c Server aynası {g.rsplit('/', 1)[-1]}:{k} «{(v or '—')[:60]}» ≠ «{bek[:60]}»")

    # S2
    for k in MOTOR:
        t, e = kucuk(tr[LZ_TR].get(k, "")), en_lz.get(k, "")
        if "teçhizat" not in t or "klavye" not in t:
            bulgu.append(f"S2 TR {k} iki motoru adıyla söylemiyor (teçhizat + klavye) «{t[:60]}»")
        if not re.search(r"(?i)\bequipment\b", e) or not re.search(r"(?i)\bkeyboards?\b", e):
            bulgu.append(f"S2 EN {k} iki motoru adıyla söylemiyor (equipment + keyboard) «{e[:60]}»")
        if "(x +" in e:
            bulgu.append(f"S2 EN {k} bozuk «(x +»")

    # S3
    for g in tr_dosyalar:
        en_g = g.replace("/tr.lproj/", "/en.lproj/").replace(".tr.strings", ".en.strings")
        en_t = tablo(en_g)
        for k, v in tr[g].items():
            if k.startswith("sk."):
                continue
            kv = kucuk(v)
            if SOZ.search(kv):
                bulgu.append(f"S3 {g.rsplit('/', 1)[-1]}:{k[:50]} «{SOZ.search(kv).group(1)}» → «{v[:70]}» (KARAR 120 b: teçhizat)")
            if KURULUM.search(kv) and ROL_EN.search(en_t.get(k, k)):
                bulgu.append(f"S3 {g.rsplit('/', 1)[-1]}:{k[:50]} teçhizat rolünde «kurulum» → «{v[:70]}»")
            if "her upgrade" in kv:
                bulgu.append(f"S3 {g.rsplit('/', 1)[-1]}:{k[:50]} «Her upgrade» (KARAR 120 d: yükseltme)")
    bilgi = 0
    for f in sorted(BILGI_TR.glob("*.json")):
        for yol, v in yapraklar(json.loads(f.read_text(encoding="utf-8"))):
            bilgi += 1
            if SOZ.search(kucuk(v)):
                bulgu.append(f"S3 ⓘ {f.name} {yol} «{v[:70]}» (Server aynası: Server dilimi gerekir)")

    # S4
    kaynak = EQUIP.read_text(encoding="utf-8") if EQUIP.exists() else ""
    if 'Text("EQUIPMENT")' not in kaynak or 'Text(verbatim: "EQUIPMENT")' in kaynak:
        bulgu.append("S4 LFAItemEquipSection başlığı LocalizedStringKey `Text(\"EQUIPMENT\")` değil")
    if tr[LZ_TR].get("EQUIPMENT") != "TEÇHİZAT" or en_lz.get("EQUIPMENT") != "EQUIPMENT":
        bulgu.append(f"S4 tablo anahtarı EQUIPMENT TR «{tr[LZ_TR].get('EQUIPMENT')}» (TEÇHİZAT beklenir)")

    # S5
    if not DEFTER.exists():
        bulgu.append(f"S5 {DEFTER.name} yok (ölçülemedi, temiz değil)")
        defter: dict[tuple[str, str], str] = {}
    else:
        defter = {}
        for s in DEFTER.read_text(encoding="utf-8").splitlines():
            if s.strip() and not s.startswith("#"):
                p = s.split("\t")
                if len(p) != 3:
                    bulgu.append(f"S5 defter satırı 3 sütun değil: {s[:60]}")
                    continue
                defter[(p[0], p[1])] = p[2]
    onayli: set[tuple[str, str]] = set()
    if not ONAYLI.exists():
        bulgu.append(f"S5 {ONAYLI.name} yok (ölçülemedi, temiz değil)")
    else:
        for s in ONAYLI.read_text(encoding="utf-8").splitlines():
            if s.strip() and not s.startswith("#"):
                p = s.split("\t")
                if len(p) != 2:
                    bulgu.append(f"S5 onaylı satırı 2 sütun değil: {s[:60]}")
                    continue
                onayli.add((p[0], p[1]))
    for a in sorted(set(defter) & set(TR_CAPA)):
        bulgu.append(f"S5 onaylı (onay 88) satır onaysız deftere döndü {a[1][:50]} — ters kural")
    for a in sorted(set(defter) - set(TR_CAPA)):
        bulgu.append(f"S5 onaysız defterde beklenmeyen satır {a[1][:50]}")
    for a in sorted(set(TR_CAPA) - onayli):
        bulgu.append(f"S5 {a[1][:50]} onaylı defterde yok (onay 88: 16/16)")
    for a in sorted(onayli - set(TR_CAPA)):
        bulgu.append(f"S5 onaylı defterde çapasız satır {a[1][:50]}")

    # V1
    if tr_sayi < 5000 or bilgi < 1500:
        bulgu.append(f"V1 VAKUM TR değer {tr_sayi} (≥5000) · ⓘ TR yaprak {bilgi} (≥1500)")

    ozet = (f"TR değer {tr_sayi} · ⓘ yaprak {bilgi} · çapa TR {len(TR_CAPA)} + EN {len(EN_CAPA)} · "
            f"Server aynası {len(SERVER_AYNA)} · onaylı {len(onayli)} · defter {len(defter)}")
    if bulgu:
        print(f"🔴 soz_395_guard: {len(bulgu)} bulgu [{ozet}]")
        for b in bulgu:
            print("   ·", b)
        return 1
    print(f"✅ soz_395_guard: scroll iki motor adıyla · teçhizat (DONANIM/kuşam/Kuşanım/kurulum 0) · "
          f"yükseltme ikiz baytı · EQUIPMENT anahtarı · onay 88 {len(onayli)}/16 ONAY, defter 0 (ters kural) [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
