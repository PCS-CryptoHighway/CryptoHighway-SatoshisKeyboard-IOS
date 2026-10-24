#!/usr/bin/env python3
"""
SÖZ 382 NÖBETİ — KARAR 118 L2 söz dilimi (iOS) · DERSLER KARAR 118 a · b · d · e · f + 99 · 59 (e) · 105 (d)
(iOS Blok 382 `sk-ios-soz-382`; not `KARAR-NOTU-118-SOZ-KUYRUGU-2026-10-22.md` §3 · §6 L2; onay 77 §D-3 ·
 onay 78 §D-3 · onay 79 §D-2; Server eşi `sk-server-soz-374` ed218ee5 «düşüş oranı» / «oranlarını»)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Bir EN rol her TR yüzeyde tek söz (KARAR 57). 118 kuyruğu iOS'ta şu sözleri bıraktı: equipment rolünde
 «ekipman» (12) · abonelikte «fonksiyon» ve «temel» · LFA/LFK/MF düşüşünde «düşüş şansı» · EN "odds"ta
 «şans/olasılık» · koçmarkta «buton», «Düşüş Bonusu» ve ekranda olmayan «“How it works”» · « » tırnak ·
 Copy Scroll kapsamı yazılmamış · eşya adı yerine genel «parşömen». Bu nöbet yeni baytı çiviler ve sözün
 rol genelinde geri dönmesini yakalar.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  H1 ÇAPA — 42 TR tablo değeri + 4 koçmark TR alanı + 2 EN değeri (Copy Scroll kapsamı) bayt bayt.
  H2 SÖZ — tr.lproj `.strings` değerlerinde (Server aynası `sk.*` hariç; onlar `ayna.py --i18n` ile gelir):
     «ekipman» 0 · «parşömen» 0 · «fonksiyon» 0 · «düşüş şans…» 0 · « » 0 · abonelik anahtarlarında
     (`subs*`, `subsTut.*`, `guide.subs.*`, `purchase.compare.*`) «temel» 0 · EN'i equipment/gear/loadout
     diyen değerde «kripto» 0 · EN'i "odds" diyen değerde «oran» VAR, «şans/olasılık/ihtimal» 0.
  H3 KOÇMARK — `CoachmarkText.tr` literallerinde «buton» 0 · «Bonus» 0 (streak.drop) · «How it works» 0.
  H4 EN — "Item-Terminal" 0 (KARAR 118 c; `menu.row.itemTerminal` = "Item Terminal").
  H5 DEFTER — `soz382_onaysiz_tr.txt` boş: onay 82 (`DENETIM-TR-ONAY-82-IOS-2026-10-22.md`) 46/46 ONAY
     (KARAR 81 c); ters kural — onaylı 46 satırdan biri deftere dönerse ya da defterde satır olursa 🔴.
  V1 VAKUM — TR değer ≥ 5000 · koçmark alan ≥ 60 · EN "odds" değeri ≥ 10.
"""
from __future__ import annotations
import os
import pathlib
import re
import sys

KOK = pathlib.Path(os.environ.get("SK_SOZ382_KOK") or pathlib.Path(__file__).resolve().parents[2])
LOC = KOK / "CryptoHighway" / "Localization"
COACH = KOK / "CryptoHighway" / "Components" / "Tutorial" / "CoachmarkEngine.swift"
DEFTER = KOK / "tools" / "i18n" / "soz382_onaysiz_tr.txt"
TABLOLAR = ("Localizable", "SKLfk", "SKMergeFall")

# Kaynak sütunu: not = KARAR-NOTU-118 §3/§2 baytı · onay77/onay79 = o belgenin §D baytı ·
# orkestra = belgede bayt yok, yalnız söz değişti (rapor "orkestra baytı").
TR_CAPA = {
    ("Localizable", "Subs grant monthly Gold + Boost Scrolls + equipment. Every upgrade is reachable via gameplay alone — subs only accelerate the climb."): "Abonelikler aylık Gold + Boost Scroll + teçhizat verir. Her upgrade sadece oynayarak ulaşılabilir — abonelikler sadece tırmanışı hızlandırır.",  # not
    ("Localizable", "Subs grant monthly equipment + scrolls — speeds you up, never gates content. Every upgrade is reachable via gameplay alone."): "Abonelikler aylık teçhizat + scroll verir — seni hızlandırır, içeriği asla kilitlemez. Her upgrade sadece oynayarak ulaşılabilir.",  # not
    ("Localizable", "onboarding.forge.subtitle"): "Teçhizatını yükselt.",  # not
    ("Localizable", "EQUIPMENT"): "TEÇHİZAT",  # not
    ("Localizable", "CRYPTO EQUIPMENT"): "CRYPTO TEÇHİZATI",  # not
    ("Localizable", "dojo.worn.law"): "Teçhizat taşıdığındır. Hâl, olduğun şeydir — eşya çıkınca da yerinde kalır.",  # not
    ("Localizable", "dojo.worn.empty"): "Henüz açık bir hâl yok. Aynı hattan üç relic o hattın dünyasını açar. O zamana kadar dünya kuşandığın teçhizatı izler.",  # not
    ("Localizable", "dojo.worn.release.note"): "Dünya yine teçhizatını izler.",  # not
    ("Localizable", "activity.section.equipment"): "TEÇHİZAT",  # not
    ("Localizable", "lfa.equipment.cryptoTitle"): "CRYPTO TEÇHİZATI",  # not
    ("Localizable", "lfa.laser.manageEquipment"): "TEÇHİZATI YÖNET",  # not
    ("Localizable", "page.cryptoEquipment"): "Crypto Teçhizatı",  # not
    ("Localizable", "page.lfaEquipment"): "LFA Teçhizatı",  # not
    ("Localizable", "guide.subs.i3"): "Pro: girişte tüm taban ve işlev eşyaları Paragon +0 + iki Master — ikinci ay Standard'a döner",  # not
    ("Localizable", "subs.pro.desc"): "Her eşya ve iki işlev Master'ı, Paragon +0'da teslim. İkinci ay Standard'a döner — o satır aşağıda, gizlenmeden.",  # not
    ("Localizable", "subsTut.premium.tagline"): "Tüm taban teçhizat + APS Master",  # not
    ("Localizable", "subsTut.premium.f4"): "13 taban teçhizatın tamamı (Standard)",  # not
    ("Localizable", "subsTut.premium.m4"): "13 taban teçhizatın tamamı (Standard)",  # not
    ("Localizable", "subsTut.pro.f4"): "13 taban + 6 işlev teçhizatının tamamı (Paragon)",  # not
    ("Localizable", "subsTut.pro.m4"): "Tüm taban teçhizat (Standard)",  # not
    ("Localizable", "subsTut.ultimate.f4"): "13 taban + 6 işlev teçhizatının tamamı (Paragon)",  # not
    ("Localizable", "subsTut.ultimate.m4"): "13 taban + 6 işlev teçhizatının tamamı (Paragon)",  # not
    ("Localizable", "lfa.tut.mech.odds.d"): "Streak, Omegatsu vuruşlarını çarpar. Büyük kombo, iyi düşüş oranı — 60. günde her vuruş 60x.",  # not
    ("Localizable", "lfa.tut.mech.odds.t"): "Düşüş Oranını Besler",  # onay77
    ("Localizable", "Streak days × base rate = drop chance. 60 days = 60x rare drops."): "Streak günü × taban oran = düşüş oranı. 60 gün = 60x nadir düşüş.",  # not
    ("Localizable", "Boosts Drop Rates"): "Düşüş Oranlarını Artırır",  # not
    ("SKLfk", "lfk.base.sigil.passive"): "düşüş oranı",  # not
    ("SKLfk", "lfk.affix.drop"): "düşüş oranı",  # not
    ("SKLfk", "lfk.base.sigil.active.describe"): "Sonraki düşüş atışında düşüş oranı iki katıdır.",  # onay77
    ("SKMergeFall", "mf.ladder.foot"): "kademeyi yapmanın puanı · kozmetik düşüş oranı",  # not
    ("Localizable", "purchase.fault.ownedElsewhere"): "Bu Apple Hesabının aboneliği başka bir oyun hesabına kayıtlı. Bu hesaba almak için aşağıdaki “Satın alımları geri yükle”ye dokun — ücret alınmaz.",  # not
    ("Localizable", "guide.forge.i4"): "Copy Scroll, Standard'da +9'a kadar feda eşyasının yerine geçer; Paragon geçişi ve üstü gerçek feda ister.",  # not
    ("Localizable", "subs.basic.fp4"): "3x Copy Scroll (+9'a kadar fedayı korur)",  # not
    ("Localizable", "empty.inventory.body"): "İlk düşüşün için LFA'da bir Omegatsu tamamla. Yüksek kombo = daha iyi düşüş oranı.",  # onay79
    ("Localizable", "Complete an Omegatsu in LFA for your first drop. Higher combo = better odds."): "İlk düşüşün için LFA'da bir Omegatsu tamamla. Yüksek kombo = daha iyi düşüş oranı.",  # onay79
    ("Localizable", "equip.empty.reason"): "İlk düşüşün için LFA'da bir Omegatsu tamamla. Kombo yükseldikçe düşüş oranı artar.",  # orkestra
    ("Localizable", "Omegatsu can drop rare items. Higher combo = better odds."): "Omegatsu nadir eşya düşürebilir. Yüksek kombo = daha iyi düşüş oranı.",  # orkestra
    ("Localizable", "lfa.tut.moves.drops.d"): "Omegatsu nadir eşya düşürebilir. Yüksek kombo = daha iyi düşüş oranı.",  # orkestra
    ("Localizable", "Omegatsu reward odds"): "Omegatsu ödül oranları",  # orkestra
    ("Localizable", "lfa.tut.rates.sub"): "Omegatsu ödül oranları",  # orkestra
    ("Localizable", "forge.boost.rule"): "Her Boost Scroll = +%5 oran",  # orkestra
    ("Localizable", "forge.tut.fail.burned.title"): "Feda tüketilir, Boost Scroll harcanır",  # orkestra · Blok 462: KARAR 133 b/d
}
SWIFT_CAPA = {
    ("terminal.swap", "body"): "Alış (yeşil) ile satış (kırmızı) arasında geçiş için kartın tepesindeki ↕ düğmeye dokun.",  # not
    ("pro.action", "body"): "Ortadaki Action düğmesi tüm açık pozisyonlarını güncel fiyattan kapatır.",  # not
    ("streak.drop", "title"): "Düşüş Artışı",  # not
    ("forge.guide", "body"): "“Nasıl çalışır”a dokun — her deneme kesin başarı oranını gösterir ve her zaman %100 garantili bir yol vardır.",  # not
}
EN_CAPA = {
    ("Localizable", "guide.forge.i4"): "Copy Scrolls replace the sacrifice item on Standard, up to +9; the Paragon step and above need a real sacrifice.",
    ("Localizable", "subs.basic.fp4"): "3x Copy Scroll (protects sacrifice up to +9)",
}
# iOS Blok 395 (DERSLER KARAR 120 a · d; orkestra 571a6c0f): dört TR + iki EN satırın sözü 120'yle değişti
# (scroll iki motoru adıyla · «Her upgrade» → ikizin baytı). Çapa yeni bayta taşınır; yeni bayt
# `soz395_onaysiz_tr.txt`te (soz_395_guard S5) onay 88'i bekler. H5'in onaylı kümesi aynı anahtarlarla kalır.
DEVIR_395_TR = {
    ("Localizable", "Subs grant monthly Gold + Boost Scrolls + equipment. Every upgrade is reachable via gameplay alone — subs only accelerate the climb."): "Abonelikler aylık Gold + Boost Scroll + teçhizat verir. Her yükseltmeye YALNIZCA oynayarak da ulaşılır — abonelik tırmanışı sadece hızlandırır.",
    ("Localizable", "Subs grant monthly equipment + scrolls — speeds you up, never gates content. Every upgrade is reachable via gameplay alone."): "Abonelikler aylık teçhizat + scroll verir — seni hızlandırır, içeriği asla kilitlemez. Her yükseltmeye yalnız oynayarak da ulaşılır.",
    ("Localizable", "guide.forge.i4"): "Copy Scroll feda eşyasının yerine geçer: klavyede ve Quantum Reforge Master'ında her adımda; teçhizatta yalnız Standard'da +9'a kadar — Paragon geçişi ve üstü gerçek feda ister.",
    ("Localizable", "subs.basic.fp4"): "3x Copy Scroll (feda yerine geçer: klavyede her adım, teçhizatta +9'a kadar)",
}
DEVIR_395_EN = {
    ("Localizable", "guide.forge.i4"): "Copy Scrolls replace the sacrifice item: on keyboards and Quantum Reforge Masters at every step; on equipment only on Standard, up to +9 — the Paragon step and above need a real sacrifice.",
    ("Localizable", "subs.basic.fp4"): "3x Copy Scroll (replaces the sacrifice: every step on keyboards, up to +9 on equipment)",
}
for _k, _v in DEVIR_395_TR.items():
    assert _k in TR_CAPA
    TR_CAPA[_k] = _v
for _k, _v in DEVIR_395_EN.items():
    assert _k in EN_CAPA
    EN_CAPA[_k] = _v
ABONELIK = re.compile(r"^(subs|subsTut\.|guide\.subs\.|purchase\.compare\.)")
SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)
KOC = re.compile(r'"([\w.]+)":\s*\("((?:[^"\\]|\\.)*)",\s*"((?:[^"\\]|\\.)*)"\)')
YASAK = {
    "ekipman": re.compile(r"ekipman"),
    "parşömen": re.compile(r"parşömen"),
    "fonksiyon": re.compile(r"fonksiyon"),
    "düşüş şansı": re.compile(r"düşüş\s+şans"),
    "« »": re.compile(r"[«»]"),
}


def coz(s: str) -> str:
    return re.sub(r"\\(.)", lambda m: {"n": "\n", "t": "\t"}.get(m.group(1), m.group(1)), s)


def kucuk(s: str) -> str:
    return s.replace("İ", "i").replace("I", "ı").lower()


def tablo(dil: str, ad: str) -> dict[str, str]:
    f = LOC / f"{dil}.lproj" / f"{ad}.strings"
    if not f.exists():
        return {}
    return {coz(m.group(1)): coz(m.group(2)) for m in SATIR.finditer(f.read_text(encoding="utf-8"))}


def koc_tr() -> dict[tuple[str, str], str]:
    t = COACH.read_text(encoding="utf-8")
    i = t.find("static let tr:")
    j = t.find("static let en:", i) if i >= 0 else -1
    if i < 0:
        return {}
    blok = t[i:j if j > i else len(t)]
    o: dict[tuple[str, str], str] = {}
    for m in KOC.finditer(blok):
        o[(m.group(1), "title")] = coz(m.group(2))
        o[(m.group(1), "body")] = coz(m.group(3))
    return o


def main() -> int:
    bulgu: list[str] = []
    tr = {ad: tablo("tr", ad) for ad in TABLOLAR}
    en = {ad: tablo("en", ad) for ad in TABLOLAR}
    tr_sayi = sum(len(tablo("tr", f.stem)) for f in (LOC / "tr.lproj").glob("*.strings"))
    koc = koc_tr() if COACH.exists() else {}

    # H1
    for (ad, k), bek in TR_CAPA.items():
        v = tr[ad].get(k)
        if v != bek:
            bulgu.append(f"H1 TR {ad}:{k[:50]} «{(v or '—')[:60]}» ≠ «{bek[:60]}»")
    for (k, alan), bek in SWIFT_CAPA.items():
        v = koc.get((k, alan))
        if v != bek:
            bulgu.append(f"H1 koçmark tr[{k}].{alan} «{(v or '—')[:60]}» ≠ «{bek[:60]}»")
    for (ad, k), bek in EN_CAPA.items():
        v = en[ad].get(k)
        if v != bek:
            bulgu.append(f"H1 EN {ad}:{k} «{(v or '—')[:60]}» ≠ «{bek[:60]}»")

    # H2 — bütün tr.lproj tabloları
    odds = 0
    for f in sorted((LOC / "tr.lproj").glob("*.strings")):
        en_t = tablo("en", f.stem)
        for k, v in tablo("tr", f.stem).items():
            if k.startswith("sk."):
                continue
            kv = kucuk(v)
            for ad, desen in YASAK.items():
                if desen.search(kv):
                    bulgu.append(f"H2 {f.stem}:{k[:50]} «{ad}» → «{v[:70]}»")
            if ABONELIK.match(k) and re.search(r"(?<![\wçğıöşü])temel", kv):
                bulgu.append(f"H2 abonelik {k} «temel» → «{v[:70]}» (KARAR 118 b: taban)")
            e = en_t.get(k, k)
            if re.search(r"(?i)\b(equipment|gear|loadout)\b", e) and "kripto" in kv:
                bulgu.append(f"H2 {k[:50]} teçhizat rolünde «kripto» → «{v[:60]}» (CRYPTO TEÇHİZATI)")
            if re.search(r"(?i)\bodds\b", e):
                odds += 1
                if "oran" not in kv or re.search(r"şans|olasılı|ihtimal", kv):
                    bulgu.append(f"H2 EN odds {f.stem}:{k[:50]} «{v[:60]}» (KARAR 59 e: oran)")

    # H3
    for (k, alan), v in koc.items():
        lv = kucuk(v)
        if "buton" in lv:
            bulgu.append(f"H3 koçmark tr[{k}].{alan} «buton» (KARAR 99: düğme)")
        if "how it works" in lv:
            bulgu.append(f"H3 koçmark tr[{k}].{alan} «How it works» — ekrandaki TR ad «Nasıl çalışır» (118 e)")
        if k == "streak.drop" and "bonus" in lv:
            bulgu.append(f"H3 koçmark tr[streak.drop].{alan} «Bonus» (118 d: Düşüş Artışı)")

    # H4
    for f in sorted((LOC / "en.lproj").glob("*.strings")):
        for k, v in tablo("en", f.stem).items():
            if "Item-Terminal" in v:
                bulgu.append(f"H4 EN {f.stem}:{k} «Item-Terminal» (118 c)")

    # H5
    defter: set[str] = set()
    if DEFTER.exists():
        for s in DEFTER.read_text(encoding="utf-8").splitlines():
            if s.strip() and not s.startswith("#"):
                defter.add(s.strip())
    beklenen = {f"{ad}.strings {k}" for (ad, k) in TR_CAPA} | \
               {f"CoachmarkEngine.swift CoachmarkText.tr[{k}].{alan}" for (k, alan) in SWIFT_CAPA}
    # Onay 82 §L: 46/46 ONAY → defter boş; `beklenen` artık ONAYLI kümedir (ters kural).
    if not DEFTER.exists():
        bulgu.append(f"H5 {DEFTER.name} yok — boş defter dosyası beklenir (ölçülemedi, temiz değil)")
    for a in sorted(defter & beklenen):
        bulgu.append(f"H5 onaylı satır deftere döndü {a[:70]} (onay 82 ONAY — ters kural)")
    for a in sorted(defter - beklenen):
        bulgu.append(f"H5 defterde beklenmeyen satır {a[:70]}")

    # V1
    if tr_sayi < 5000 or len(koc) < 60 or odds < 10:
        bulgu.append(f"V1 VAKUM TR {tr_sayi} (≥5000) · koçmark alan {len(koc)} (≥60) · EN odds {odds} (≥10)")

    ozet = (f"TR değer {tr_sayi} · çapa TR {len(TR_CAPA)} + koçmark {len(SWIFT_CAPA)} + EN {len(EN_CAPA)} · "
            f"EN odds {odds} · koçmark alan {len(koc)} · defter {len(defter)}")
    if bulgu:
        print(f"🔴 soz_382_guard: {len(bulgu)} bulgu [{ozet}]")
        for b in bulgu:
            print("   ·", b)
        return 1
    print(f"✅ soz_382_guard: teçhizat · işlev/taban · düşüş oranı · odds=oran · düğme · “Nasıl çalışır” · +9'a kadar · "
          f"ekipman/parşömen/fonksiyon/« » 0 · defter 0 (onay 82 46/46 ONAY, ters kural) [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
