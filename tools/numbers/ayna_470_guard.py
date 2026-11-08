#!/usr/bin/env python3
"""AYNA DALGASI 470 NÖBETİ — iOS Blok 470 (Server 466 söz dalgası · KARAR 133 S1 · KARAR 134 S1 d/e/j)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Server 466 ⓘ'de Reforge bedelini «maliyet»ten «bedel»e çevirdi (KARAR 133 S1),
 `lfa.focus.nedir`e «LSA:» bağını ekledi (134 d), VIP satın alma sayfasında
 rank/rütbe → tier/kademe dedi (134 e), telefonda olmayan 1-2-3 tuşlarını yuva
 düğmesine çevirdi (134 j). Onay 116 Server baytlarını okudu (16/16 ONAY);
 iOS `ayna.py --yaz` ile ikizini aldı. Bu nöbet iOS ikizinin baytlarını,
 Server eşliğini ve eski baytın aynı rolde geri gelmemesini tek yerde ölçer.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D1 DEFTER (onay 116) — `tools/i18n/ayna470_onayli.txt` her satırının canlı
     baytı sha256[:12]'sine ve bayt sayısına eşit; `BEKLENEN` her (dosya, yol)
     defterde; defter ≥ 15 satır; dosya «onay 116» atfını taşır.
  S1 SERVER İKİZİ — her defter satırı Server kökündeki karşılığıyla
     (`src/content/sk/info{,-tr}/…`) bayt bayt aynı. Kök `SK_SUNUCU_WORKTREE`;
     Server'da dosya yoksa ÖLÇÜLEMEDİ (2), yeşil denmez.
  Y1 ESKİ BAYT 0 (aynı rol) — iOS ⓘ JSON'larının (EN + TR) hiçbir dizesinde
     466 öncesi söz yok: TR «maliyetler harcanır» · «reforge maliyetidir» ·
     «Maliyet: 15 gold» · «1, 2 ve 3 tuşları» · overlay TR «rütbe» · EN
     «Keys 1, 2 and 3» · overlay.purchase EN «rank».
  A1 ARDIL — `ek391_capa.json` `sayfalar.lfa.focus.nedir` çapası `ardil`
     taşır (defter `ayna470`, yeni bayt = defterdeki TR baytı); ardılsız çapa
     eski «Tek bir coin için…» baytını isterdi (ek_391 Y4).
Mutasyon: `python3 tools/numbers/ayna_470_mutasyon.py`.
"""
from __future__ import annotations

import hashlib
import json
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

BILGI = KOK / "CryptoHighway" / "SK" / "Bilgi"
DEFTER = KOK / "tools" / "i18n" / "ayna470_onayli.txt"
CAPA = KOK / "tools" / "i18n" / "ek391_capa.json"
DEFTER_VAKUM = 15

_TR = "CryptoHighway/SK/Bilgi/icerik-tr/"
_EN = "CryptoHighway/SK/Bilgi/icerik/"
BEKLENEN: list[tuple[str, str]] = [
    (_TR + "bar.icerik.tr.json", "sayfalar/bar.trial/nasil[2]"),
    (_TR + "craft.icerik.tr.json", "sayfalar/craft.trial/nasil[0]"),
    (_TR + "forge.icerik.tr.json", "sayfalar/forge.recipe/nasil[1]"),
    (_TR + "forge.icerik.tr.json", "sayfalar/forge.chance/nasil[3]"),
    (_TR + "lfa.icerik.tr.json", "sayfalar/lfa.focus/nedir"),
    (_TR + "lfa.icerik.tr.json", "sayfalar/lfa.plus/nasil[1]"),
    (_TR + "lfa.icerik.tr.json", "sayfalar/lfa.powers/prototip"),
    (_TR + "lfa.icerik.tr.json", "sayfalar/lfa.reflex/nasil[4]"),
    (_TR + "overlay.icerik.tr.json", "sayfalar/overlay.purchase/nedir"),
    (_TR + "overlay.icerik.tr.json", "sayfalar/overlay.purchase/nasil[0]"),
    (_EN + "lfa.icerik.json", "sayfalar/lfa.focus/nedir"),
    (_EN + "lfa.icerik.json", "sayfalar/lfa.powers/prototip"),
    (_EN + "lfa.icerik.json", "sayfalar/lfa.reflex/nasil[4]"),
    (_EN + "overlay.icerik.json", "sayfalar/overlay.purchase/nedir"),
    (_EN + "overlay.icerik.json", "sayfalar/overlay.purchase/nasil[0]"),
]

# (dil, dosya adı deseni | None = hepsi, söz deseni, ad)
ESKI: list[tuple[str, str | None, re.Pattern[str], str]] = [
    ("tr", None, re.compile(r"maliyetler harcanır", re.I), "«maliyetler harcanır»"),
    ("tr", None, re.compile(r"reforge maliyetidir", re.I), "«reforge maliyetidir»"),
    ("tr", None, re.compile(r"\bMaliyet: 15 gold"), "«Maliyet: 15 gold»"),
    ("tr", None, re.compile(r"1, 2 ve 3 tuş"), "«1, 2 ve 3 tuşları»"),
    ("tr", "overlay.", re.compile(r"rütbe", re.I), "overlay «rütbe»"),
    ("en", None, re.compile(r"Keys 1, 2 and 3"), "«Keys 1, 2 and 3»"),
]
RANK_EN = re.compile(r"\branks?\b", re.I)


def sha(s: str) -> str:
    return hashlib.sha256(s.encode("utf-8")).hexdigest()[:12]


def al(o, yol: str):
    for parca in yol.split("/"):
        m = re.fullmatch(r"(.*?)((?:\[\d+\])*)", parca)
        o = o[m.group(1)]
        for i in re.findall(r"\[(\d+)\]", m.group(2)):
            o = o[int(i)]
    return o


def dizeler(o, yol=""):
    if isinstance(o, str):
        yield yol, o
    elif isinstance(o, dict):
        for k, v in o.items():
            yield from dizeler(v, f"{yol}/{k}" if yol else k)
    elif isinstance(o, list):
        for i, v in enumerate(o):
            yield from dizeler(v, f"{yol}[{i}]")


def server_yolu(sunucu: Path, goreli: str) -> Path:
    ad = Path(goreli).name
    alt = "info-tr" if "/icerik-tr/" in goreli else "info"
    return sunucu / "src" / "content" / "sk" / alt / ad


def main() -> int:
    bulgu: list[str] = []
    sunucu = ortak_kok("ev")

    # D1 + S1
    metin = DEFTER.read_text(encoding="utf-8") if DEFTER.is_file() else ""
    satirlar = [s.split("\t") for s in metin.splitlines() if s.strip() and not s.startswith("#")]
    gorulen: dict[tuple[str, str], str] = {}
    olculemedi: list[str] = []
    for s in satirlar:
        if len(s) != 5:
            bulgu.append(f"D1 · bozuk satır: {s}")
            continue
        f, y, onay, h, n = s
        p = KOK / f
        try:
            v = al(json.loads(p.read_text(encoding="utf-8")), y)
        except (OSError, KeyError, IndexError, ValueError, TypeError):
            bulgu.append(f"D1 · {Path(f).name} {y} canlı dosyada yok")
            continue
        gorulen[(f, y)] = v
        if onay.split(" + ")[0] != "onay 116":  # «onay 116 + 259»: ilk onay okunur, ek onay atıf
            bulgu.append(f"D1 · {Path(f).name} {y} onay sütunu «{onay}» ≠ «onay 116»")
        if sha(v) != h or str(len(v.encode("utf-8"))) != n:
            bulgu.append(f"D1 · {Path(f).name} {y} sha {sha(v)}/{len(v.encode())} ≠ defter {h}/{n}")
        sp = server_yolu(sunucu, f)
        if not sp.is_file():
            olculemedi.append(f"S1 · Server {sp} yok")
            continue
        try:
            sv = al(json.loads(sp.read_text(encoding="utf-8")), y)
        except (KeyError, IndexError, ValueError, TypeError):
            bulgu.append(f"S1 · Server {sp.name} {y} yok")
            continue
        if sv != v:
            bulgu.append(f"S1 · {Path(f).name} {y} Server ikizinden sapıyor (iOS {sha(v)} · Server {sha(sv)})")
    for b in BEKLENEN:
        if b not in gorulen:
            bulgu.append(f"D1 · defterde yok: {Path(b[0]).name} {b[1]}")
    if "onay 116 (DENETIM-TR-ONAY-116-" not in metin:
        bulgu.append("D1 · onaylı defter onay 116 atfını taşımıyor")
    if len(satirlar) < DEFTER_VAKUM:
        bulgu.append(f"D1 · vakum: defter {len(satirlar)} < {DEFTER_VAKUM}")

    # Y1 — eski bayt aynı rolde 0
    taranan = 0
    for dil, klasor in (("tr", BILGI / "icerik-tr"), ("en", BILGI / "icerik")):
        dosyalar = sorted(klasor.glob("*.json"))
        if not dosyalar:
            olculemedi.append(f"Y1 · {klasor.relative_to(KOK)} boş")
        for p in dosyalar:
            for yol, v in dizeler(json.loads(p.read_text(encoding="utf-8"))):
                taranan += 1
                for d, desen_ad, desen, ad in ESKI:
                    if d == dil and (desen_ad is None or p.name.startswith(desen_ad)) and desen.search(v):
                        bulgu.append(f"Y1 · {p.name} {yol} eski söz {ad}")
                if dil == "en" and p.name.startswith("overlay.") and yol.startswith("sayfalar/overlay.purchase/") \
                        and RANK_EN.search(v):
                    bulgu.append(f"Y1 · {p.name} {yol} eski söz «rank»")
    if taranan < 2000:
        olculemedi.append(f"Y1 · vakum: taranan dize {taranan} < 2000")

    # A1 — ek391 çapası ardılı
    try:
        capa = json.loads(CAPA.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        capa = []
    fc = [c for c in capa if c.get("anahtar") == "sayfalar.lfa.focus.nedir"]
    tr_focus = gorulen.get((_TR + "lfa.icerik.tr.json", "sayfalar/lfa.focus/nedir"))
    if len(fc) != 1:
        bulgu.append(f"A1 · ek391 çapasında lfa.focus.nedir {len(fc)} kez (1 olmalı)")
    else:
        a = fc[0].get("ardil")
        if not a:
            bulgu.append("A1 · ek391 lfa.focus.nedir çapası ardılsız (eski bayt istenir)")
        elif a.get("defter") != "ayna470" or a.get("yeni") != tr_focus:
            bulgu.append(f"A1 · ek391 ardılı defter «{a.get('defter')}» / bayt defterdeki TR'den farklı")

    print(f"ayna_470 · kök {sunucu.name} · defter {len(satirlar)} (beklenen {len(BEKLENEN)}) · "
          f"taranan dize {taranan} · bulgu {len(bulgu)} · ölçülemedi {len(olculemedi)}")
    if bulgu:
        for b in bulgu:
            print("🔴", b)
        return 1
    if olculemedi:
        for b in olculemedi:
            print("🔴 ÖLÇÜLEMEDİ ·", b[:200])
        return 2
    print(f"✅ ayna_470: onay 116 defteri {len(satirlar)} satır sha'sıyla · Server ikizi bayt bayt · "
          "466 öncesi söz 0 · ek391 ardılı ayna470")
    return 0


if __name__ == "__main__":
    sys.exit(main())
