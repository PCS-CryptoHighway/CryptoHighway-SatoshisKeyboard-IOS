#!/usr/bin/env python3
"""AYNA DALGASI 462 NÖBETİ — iOS Blok 462 (Server 438-S · KARAR 133 I1 · KARAR 134 I1)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Server 438-S eksiz küçük «strike» / «royale» sözünü TR'de «vuruş» / «Royale
 (maçı)» yaptı (onay 106); iOS ⓘ + i18n aynası `ayna.py` ile alındı, iOS'un
 kendi tabloları (SKArena · SKUyanis) aynı rolü elle taşır. KARAR 133 «cost»u
 iki söze ayırdı (bedel / maliyet) ve Reforge'da «yak-»ı yalnız hedefin
 güvencesine bıraktı; KARAR 134 kuyruk sözlerini kapattı. Bu nöbet iOS
 diliminin baytlarını ve defterlerini tek yerde ölçer.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  Y1 EKSİZ SÖZ (KARAR 123 S2 · 121 b) — iOS TR tablolarında (`tr.lproj/*.strings`
     değerleri + `SK/Bilgi/icerik-tr/*.json` dizeleri) kesmesiz küçük harf
     «strike» / «royale» 0. Kesmeli («strike'ın») KARAR 121 dalga 2'dir ve
     `ek391_taban.txt`'de donar; burada sayılmaz. Özel ad (First Strike ·
     Royale · ROYALE) büyük harfle serbest.
  K3 KARAR 133 — Reforge C rolünde TR «maliyet» 0 (L-5…L-8b anahtarları) ·
     Reforge malzeme/bedel satırlarında «yak-/yan-» ve EN «burn» 0 (L-10 ·
     L-12 · L-13 · L-14 · L-15 · L-16) · hedefin güvencesi «asla yanmaz /
     never burns» dokunulmaz (ⓘ forge'da durur).
  B1 BANT (onay 105 §1 · KARAR 133 d) — `ItemStageView` Copy Scroll'da
     `item.band.consumed.material` (tüketilir / used up), öteki tüketilebilirde
     `item.band.consumed` (harcanır / spent) çizer; iki anahtar EN+TR'de.
  K4 KARAR 134 — ((a) EN «Your Bids» D7 «anahtar yalanı» yasasıyla çatışır, açık) · (e) VIP TR «rütbe» 0 ·
     (g) Clash RAISE TR «ARTIR», hatalarda «bahis» 0 · (h) `subs.upgrade.body`
     TR «YALNIZCA» 0 ve ölü ikizi (EN-literal anahtar) aynı bayt.
  D1 DEFTER (onay 113) — `tools/i18n/ayna462_onayli.txt` her satırının canlı baytı
     sha256[:12]'sine ve bayt sayısına eşit; `BEKLENEN` her (tablo, anahtar,
     dil) defterde; defter ≥ 49 satır, TR değer ≥ 7000 (vakum). Onaysız defter 0; satır oraya
     dönerse 🔴 (ters kural, KARAR 81 c).
"""
from __future__ import annotations

import hashlib
import json
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
LOC = UYG / "Localization"
TR_DIZIN = LOC / "tr.lproj"
EN_DIZIN = LOC / "en.lproj"
ICERIK_TR = UYG / "SK" / "Bilgi" / "icerik-tr"
SAHNE = UYG / "View" / "Main" / "Profile" / "ProfileSubViews" / "ItemStageView.swift"
DEFTER = KOK / "tools" / "i18n" / "ayna462_onayli.txt"
ONAYSIZ = KOK / "tools" / "i18n" / "ayna462_onaysiz_tr.txt"
DEFTER_VAKUM = 49

LZ_TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
LZ_EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
KU_TR = "CryptoHighway/Localization/tr.lproj/Kunye.strings"
KU_EN = "CryptoHighway/Localization/en.lproj/Kunye.strings"
AR_TR = "CryptoHighway/Localization/tr.lproj/SKArena.strings"
UY_TR = "CryptoHighway/Localization/tr.lproj/SKUyanis.strings"
UP_IKIZ = ("Subs grant monthly Gold + Boost Scrolls + equipment. Every upgrade is reachable via "
           "gameplay alone — subs only accelerate the climb.")

# Defterde olması gereken her satır (tablo, anahtar, dil).
BEKLENEN: list[tuple[str, str, str]] = (
    [(AR_TR, k, "tr") for k in ("arena.history.royales.empty", "arena.royale.nextStarts",
                                "arena.royale.yoursStarts", "arena.royale.cancelled.line")]
    + [(UY_TR, k, "tr") for k in ("uyanis.strike.kapali", "uyanis.strike.hata.acik", "uyanis.strike.canli.yok",
                                  "uyanis.sonuc.alan.bos", "uyanis.sonuc.void", "uyanis.tablo.bos",
                                  "uyanis.kimlik.ai")]
    + [(LZ_TR, k, "tr") for k in ("forge.fullPathCost", "forge.fullPath.title", "forge.path.fixedPrices",
                                  "tier.tut.rule.max.desc", "lfa.tut.forge.prob.d", "guide.gold.i2",
                                  "guide.p1x.i3", "purchase.gold.body", "forge.tut.fail.burned.title",
                                  "forge.chance.miss.cost", "forge.need.standard", "forge.need.tierFloor",
                                  "forge.need.twoOptions", "tier.tut.standard.desc", "tier.tut.rule.paragon.desc",
                                  "item.band.consumed.material", "vip.permanentNote", "vip.rankUp.desc",
                                  "clash.match.raise", "errors.social.clashAlreadyRaised",
                                  "errors.social.clashRaiseRace", "subs.upgrade.body", UP_IKIZ)]
    + [(KU_TR, k, "tr") for k in ("kunye.ladder.copy.scroll", "kunye.ladder.copy.crossing", "kunye.ladder.copy.tier")]
    + [(LZ_EN, k, "en") for k in ("forge.tut.fail.burned.title", "forge.chance.miss.cost", "forge.need.standard",
                                  "forge.need.tierFloor", "forge.need.twoOptions", "tier.tut.standard.desc",
                                  "tier.tut.rule.paragon.desc", "item.band.consumed.material",
                                  "subs.upgrade.body")]
    + [(KU_EN, k, "en") for k in ("kunye.ladder.copy.scroll", "kunye.ladder.copy.crossing", "kunye.ladder.copy.tier")]
)

# iOS Blok 489 (DERSLER KARAR 78 c; orkestra ffeacdcc): satırın sözü 78'le değişti («oyuncu pazarı» → «pazar»).
# Defter satırı onay 113'ün tarihçesi olarak kalır; D1 bu anahtarı yeni bayta karşı ölçer. Yeni bayt
# `pazar489_onaysiz_tr.txt` defterinde (tr_pazar_yatirilan_guard P6) onay 142'yi bekler.
DEVIR_489: dict[tuple[str, str, str], str] = {
    (LZ_TR, "guide.gold.i2", "tr"): "Reforge bedeli + pazarın para birimi",
}

MALIYET_133 = ("forge.fullPathCost", "forge.fullPath.title", "forge.path.fixedPrices", "tier.tut.rule.max.desc",
               "lfa.tut.forge.prob.d", "guide.gold.i2", "guide.p1x.i3", "purchase.gold.body")
YAK_133 = {
    LZ_TR: ("forge.tut.fail.burned.title", "forge.chance.miss.cost", "forge.need.standard", "forge.need.tierFloor",
            "forge.need.twoOptions", "tier.tut.standard.desc", "tier.tut.rule.paragon.desc"),
    KU_TR: ("kunye.ladder.copy.scroll", "kunye.ladder.copy.crossing", "kunye.ladder.copy.tier"),
}
BURN_133 = {
    LZ_EN: YAK_133[LZ_TR],
    KU_EN: YAK_133[KU_TR],
}
YAK = re.compile(r"\b(yak|yan)(ar|ık|ıl|mak|arsın|acak|dı|ar\b)", re.I)
BURN = re.compile(r"\bburn", re.I)
EKSIZ = re.compile(r"(?<![A-Za-z])(strike|royale)(?![A-Za-z'’])")

SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)


def coz(s: str) -> str:
    return re.sub(r"\\(.)", lambda m: {"n": "\n", "t": "\t"}.get(m.group(1), m.group(1)), s)


def tablo(goreli: str) -> dict[str, str]:
    p = KOK / goreli
    return {coz(m.group(1)): coz(m.group(2)) for m in SATIR.finditer(p.read_text(encoding="utf-8"))} if p.is_file() else {}


def sha(s: str) -> str:
    return hashlib.sha256(s.encode("utf-8")).hexdigest()[:12]


def json_dizeleri(o, yol=""):
    if isinstance(o, str):
        yield yol, o
    elif isinstance(o, dict):
        for k, v in o.items():
            yield from json_dizeleri(v, f"{yol}/{k}")
    elif isinstance(o, list):
        for i, v in enumerate(o):
            yield from json_dizeleri(v, f"{yol}[{i}]")


def main() -> int:
    bulgu: list[str] = []
    tablolar: dict[str, dict[str, str]] = {}

    def t(goreli: str) -> dict[str, str]:
        if goreli not in tablolar:
            tablolar[goreli] = tablo(goreli)
        return tablolar[goreli]

    # Y1 — eksiz küçük strike / royale
    tr_deger = 0
    for p in sorted(TR_DIZIN.glob("*.strings")):
        g = str(p.relative_to(KOK))
        for k, v in t(g).items():
            tr_deger += 1
            if EKSIZ.search(v):
                bulgu.append(f"Y1 · {p.name} {k}: eksiz «{EKSIZ.search(v).group(1)}» — «{v[:70]}»")
    for p in sorted(ICERIK_TR.glob("*.json")):
        try:
            veri = json.loads(p.read_text(encoding="utf-8"))
        except (OSError, ValueError) as e:
            bulgu.append(f"Y1 · {p.name} okunamadı: {e}")
            continue
        for yol, v in json_dizeleri(veri.get("sayfalar", {})):
            tr_deger += 1
            if EKSIZ.search(v):
                bulgu.append(f"Y1 · {p.name} {yol}: eksiz «{EKSIZ.search(v).group(1)}» — «{v[:70]}»")
    if tr_deger < 7000:
        bulgu.append(f"Y1 · vakum: TR değer {tr_deger} < 7000")

    # K3 — KARAR 133
    lz_tr = t(LZ_TR)
    for k in MALIYET_133:
        v = lz_tr.get(k)
        if v is None:
            bulgu.append(f"K3 · {k} TR yok")
        elif re.search(r"maliyet", v, re.I):
            bulgu.append(f"K3 · {k} TR C rolünde «maliyet»: «{v[:70]}»")
        elif not re.search(r"bedel", v, re.I):
            bulgu.append(f"K3 · {k} TR «bedel» yok: «{v[:70]}»")
    for g, ks in YAK_133.items():
        for k in ks:
            v = t(g).get(k)
            if v is None or YAK.search(v):
                bulgu.append(f"K3 · {Path(g).name} {k} TR «yak-/yan-»: «{(v or '—')[:70]}»")
    for g, ks in BURN_133.items():
        for k in ks:
            v = t(g).get(k)
            if v is None or BURN.search(v):
                bulgu.append(f"K3 · {Path(g).name} {k} EN «burn»: «{(v or '—')[:70]}»")
    forge = ICERIK_TR / "forge.icerik.tr.json"
    if "asla yanmaz" not in (forge.read_text(encoding="utf-8") if forge.is_file() else ""):
        bulgu.append("K3 · ⓘ forge «eşya asla yanmaz» güvencesi yok")

    # B1 — Copy Scroll bandı
    kod = SAHNE.read_text(encoding="utf-8") if SAHNE.is_file() else ""
    m = re.search(r'if item\.consumable \{(.*?)\} else if let slot = dojoEquippedSlot', kod, re.S)
    govde = m.group(1) if m else ""
    dal = re.search(r'if item\.itemCode == "REFINEMENT_COPY_SCROLL" \{\s*bandStatus\(AppLocale\.t\("item\.band\.consumed\.material"\)\)\s*\} else \{\s*bandStatus\(AppLocale\.t\("item\.band\.consumed"\)\)\s*\}', govde)
    if not dal:
        bulgu.append("B1 · ItemStageView: Copy Scroll → item.band.consumed.material, öteki → item.band.consumed dalı yok")
    lz_en = t(LZ_EN)
    for k in ("item.band.consumed", "item.band.consumed.material"):
        if k not in lz_tr or k not in lz_en:
            bulgu.append(f"B1 · {k} EN+TR'de değil")
    if "TÜKETİLİR" not in lz_tr.get("item.band.consumed.material", "") or \
            "USED UP" not in lz_en.get("item.band.consumed.material", ""):
        bulgu.append("B1 · Copy Scroll bandı «TÜKETİLİR / USED UP» demiyor")

    # K4 — KARAR 134
    for k in ("vip.permanentNote", "vip.rankUp.desc"):
        if re.search(r"rütbe", lz_tr.get(k, "rütbe"), re.I):
            bulgu.append(f"K4 · (e) {k} TR «rütbe» taşıyor")
    if lz_tr.get("clash.match.raise") != "ARTIR":
        bulgu.append(f"K4 · (g) clash.match.raise TR «{lz_tr.get('clash.match.raise')}» ≠ «ARTIR»")
    for k in ("errors.social.clashAlreadyRaised", "errors.social.clashRaiseRace"):
        if re.search(r"bahi?s", lz_tr.get(k, "bahis"), re.I):
            bulgu.append(f"K4 · (g) {k} TR «bahis» taşıyor")
    up = lz_tr.get("subs.upgrade.body", "")
    if not up or "YALNIZCA" in up or "oynayarak da ulaşılır" not in up:
        bulgu.append(f"K4 · (h) subs.upgrade.body TR «{up[:70]}»")
    if lz_tr.get(UP_IKIZ) != up:
        bulgu.append("K4 · (h) ölü ikiz (EN-literal anahtar) subs.upgrade.body baytından sapıyor")

    # D1 — onaylı defter (onay 113); ters kural: satır onaysız deftere dönerse 🔴
    satirlar = [s.split("\t") for s in (DEFTER.read_text(encoding="utf-8").splitlines() if DEFTER.is_file() else [])
                if s.strip() and not s.startswith("#")]
    gorulen = set()
    for s in satirlar:
        if len(s) != 5:
            bulgu.append(f"D1 · bozuk satır: {s}")
            continue
        g, k, dil, h, n = s
        v = t(g).get(k)
        gorulen.add((g, k, dil))
        if v is None:
            bulgu.append(f"D1 · {Path(g).name} {k} canlı tabloda yok")
        elif (g, k, dil) in DEVIR_489:
            if v != DEVIR_489[(g, k, dil)]:
                bulgu.append(f"D1 · {Path(g).name} {k} «{v}» ≠ devir 489 «{DEVIR_489[(g, k, dil)]}»")
        elif sha(v) != h or str(len(v.encode("utf-8"))) != n:
            bulgu.append(f"D1 · {Path(g).name} {k} sha {sha(v)}/{len(v.encode())} ≠ defter {h}/{n}")
    for b in BEKLENEN:
        if b not in gorulen:
            bulgu.append(f"D1 · defterde yok: {Path(b[0]).name} {b[1]} {b[2]}")
    if "onay 113" not in (DEFTER.read_text(encoding="utf-8") if DEFTER.is_file() else ""):
        bulgu.append("D1 · onaylı defter onay 113 atfını taşımıyor")
    geri = [s.split("\t") for s in (ONAYSIZ.read_text(encoding="utf-8").splitlines() if ONAYSIZ.is_file() else [])
            if s.strip() and not s.startswith("#")]
    for s in geri:
        bulgu.append(f"D1 · onaylı satır onaysız deftere döndü: {' '.join(s[:3])}")
    if len(satirlar) < DEFTER_VAKUM:
        bulgu.append(f"D1 · vakum: defter {len(satirlar)} < {DEFTER_VAKUM}")

    print(f"ayna_462 · TR değer {tr_deger} · defter {len(satirlar)} (beklenen {len(BEKLENEN)}) · "
          f"133 maliyet {len(MALIYET_133)} + yak {sum(len(v) for v in YAK_133.values())} · bulgu {len(bulgu)}")
    if bulgu:
        for b in bulgu:
            print("🔴", b)
        return 1
    print("✅ ayna_462: eksiz strike/royale 0 · 133 bedel/tüketilir/harcanır · Copy Scroll bandı · 134 (e)(g)(h) · "
          f"onaylı defter (onay 113) {len(satirlar)} satır sha'sıyla · onaysız 0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
