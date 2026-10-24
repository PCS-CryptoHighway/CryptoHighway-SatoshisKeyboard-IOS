#!/usr/bin/env python3
"""
FEDA NÖBETİ — KARAR 96 · DENETIM-ESYA-ISLEM-YUZEY-2026-10-15.md §C + §L (4)
(iOS Blok 266 `sk-ios-feda-266`; KARAR 81 c)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Quantum Reforge'da yakılan eşit seviyeli eşyanın TR sözü iki taneydi: oyuncunun
 eylemi gördüğü yüzey (CTA · sheet · boş hâl · 6 hata cümlesi) «feda», rehber
 ve öğretici satırları «kurban». Aynı kartta iki söz bile vardı
 (`forge.tut.fail.burned.title` «Kurban…» + `.desc` «Feda edilen eşya…»).
 KARAR 96: bu rolün TR sözü **feda** (feda eşyası · feda edilen eşya · feda
 etmek). EN değişmez. Bu nöbet «kurban»ın geri dönmesini yakalar.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  F1 BEKLENEN — 27 Localizable satırı + `proving.correction.rate` (stringsdict ·
     ContentPacks `.pending` · içerik JSON'u aynı bayt) + `reckoning.rx.rolls.path`
     (dusus-defteri JSON) denetim metninde bayt bayt; EN anahtar var.
  F2 SÖZ — tr.lproj (.strings + .stringsdict) bütün değerlerde, ContentPacks
     `*.tr.strings.pending` ve içerik JSON'larının "TR" alanlarında «kurban»
     (kurbanı · Kurban · KURBAN …) 0. Kod yorumu ve tasarım notu (`.md`, JSON
     "sebep"/"kapsam") oyuncu metni değildir, taranmaz.
     HUKUKI: Reader'ın hukuki metni dokunulmaz, ADIYLA sayılır; sözü kaybederse
     BAYAT 🔴 (sil). 10-22 Blok 377: tek satır (feragat) «aynı seviye feda»ya çekildi
     (Reader 10-22 15:2x yetkisiyle orkestra) → küme boş; yerine F7.
  F7 HUKUKİ (Blok 377) — `DisclaimerViewModel.swift` (feragat EN/TR yedeği) içinde
     «kurban» 0 · «eşit/eş seviye» 0.
  F5 NİTELİK (KARAR 104 a) — aynı taramada TR'de İngilizce «Sacrifice» 0 ve
     «eşit seviye / eş seviye / eşit-seviye / eşit seviyeli» 0 (tek söz «aynı seviye»).
  F6 EŞYA ADI (KARAR 57 · Onay 18 D-4) — «Boost Parşömen» 0; eşya adı «Boost Scroll»
     (genel ad «parşömen» serbestti; Blok 382 KARAR 105 d ile iki satır eşya adına döndü, soz_382_guard H2 «parşömen» 0).
  F3 TEK KART — `forge.tut.fail.burned.title` + `.desc` ikisi de «feda» taşır.
  F4 DEFTER — `feda266_onaysiz_tr.txt` = onay bekleyen 5 satır (KARAR 81 c: yazan
     çıkarmaz, onay başka göz). Onay 17'nin 14 ONAY satırı çıktı: ters kural —
     metin BEKLENEN'de sabit, satır deftere dönerse 🔴.
  V1 VAKUM — TR değer ≥ 5000 · tablo ≥ 20 · JSON TR alanı ≥ 100 · BEKLENEN 27.
"""
from __future__ import annotations
import json
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
LOC = KOK / "CryptoHighway" / "Localization"
PAKET = KOK / "ContentPacks"
DEFTER = KOK / "tools" / "i18n" / "feda266_onaysiz_tr.txt"

# DENETIM-ESYA-ISLEM-YUZEY-2026-10-15.md §C tablosu (tr.lproj/Localizable.strings).
# Onay 17 (DENETIM-TR-ONAY-17-IOS §A): 14 ONAY (metin sabit, defterde DEĞİL) · 5 DÜZELT
# (#1 · #2 · #6 · #18 · #19 «aynı seviye feda», KARAR 104 a — yazan 266 eki → onay 18, defterde kalır).
BEKLENEN: dict[str, str] = {
    "Reforge cost. Equal-level sacrifice + 5 Boost Scrolls = 100% guaranteed.": "Reforge maliyeti. Aynı seviye feda + 5 Boost Scroll = %100 garantili.",
    "Add equal-level sacrifice + 5 Boost Scrolls for 100% guaranteed.": "Aynı seviye feda + 5 Boost Scroll = %100 garantili.",
    "No sacrifice candidates": "Feda adayı yok",
    "Select Sacrifice": "Feda Seç",
    "Select Sacrifice Item": "Feda Eşyası Seç",
    "Equal-level sacrifice + 5 Boost Scrolls = 100%.": "Aynı seviye feda + 5 Boost Scroll = %100.",
    "forge.tut.hero.desc": "Etkin oran, Reforge'a dokunmadan önce ekranda. Aynı seviye feda ve beş Boost Scroll ile oran 100 olur — o yola oynayarak varılır ve bu bir çekiliş değildir.",
    "forge.tut.rate.sacrifice.title": "Aynı seviye feda",
    "forge.tut.rate.sacrifice.desc": "+50; Paragon ve üstü hedeflerde. Kademe tabanı feda kabul edilir ama hiçbir şey eklemez.",  # Blok 427: KARAR 123 S1 (onay 94)
    "forge.tut.path.math.desc": "Taban şans, aynı seviye feda, beş Boost Scroll. Zar atılmadan sonuçlanır — 100'de ıska yoktur.",
    "forge.tut.fail.burned.title": "Feda tüketilir, Boost Scroll harcanır",  # Blok 382: KARAR 105 d (eşya adı; «parşömen» 0) · Blok 462: KARAR 133 b/d
    "tier.tut.ancient.desc": "Buradan sonrası sabit %25 — taban bir daha oynamaz. Aynı seviye feda +50, beş Boost Scroll +25 ekler. 25 + 50 + 25 = 100.",
    "tier.tut.rule.ancient.desc": "Sıradan basamak. Kademe tabanı feda yeter; aynı seviye feda +50 ekler.",  # Blok 427: KARAR 123 S1 (onay 94)
    "forge.status.pickSacrifice": "Bir feda eşyası seç ya da Copy Scroll'u aç",
    "guide.forge.i2": "Gold + Sanal $ + feda eşyası + kuşanılı Laser Focus Again Villain gerekir",
    "guide.forge.i4": "Copy Scroll feda eşyasının yerine geçer: klavyede ve Quantum Reforge Master'ında her adımda; teçhizatta yalnız Standard'da +9'a kadar — Paragon geçişi ve üstü gerçek feda ister.",  # Blok 395: KARAR 120 a (onay 88) · önce Blok 382: KARAR 118 f
    "subsTut.premium.note": "İstikrarlı aylık teçhizat tazelemesi — feda etmek için biriktirmeye yarar.",
    # Onay 17 §D-1 kuyruğu (KARAR 104 a): «aynı seviye» + TR'de İngilizce "Sacrifice" 0. errors.refinement.*
    # 6 satırı aynı EN'in onaylı forge.err.* ikiziyle bayt bayt (KARAR 57 · 92); yazan 266 eki → onay 18.
    "errors.refinement.sacrificeRequired": "Bir feda eşyası seç ya da Copy Scroll'u aç.",
    "errors.refinement.sacrificeNotFound": "Feda eşyası bulunamadı — başka bir tane seç.",
    "errors.refinement.sacrificeTypeMismatch": "Feda, hedefle aynı eşya tipinde olmalı.",
    "errors.refinement.sacrificeSameStack": "Reforge ettiğin yığının kendisini feda edemezsin.",
    "errors.refinement.sacrificeLevelInvalid": "Feda seviyesi uymuyor — kademe tabanı ya da aynı seviye bir eşya seç.",  # Blok 427: KARAR 123 S1 (onay 94)
    "errors.refinement.copyScrollInsufficient": "Copy Scroll kalmadı — yerine bir feda eşyası seç.",
    "forge.chance.path.hundred": "Aynı seviye feda + 5 Boost Scroll bunu %%100'e çıkarır.",
    "forge.chip.equal": "%@ Aynı Seviye",
    # F5'in kendi bulduğu aynı rol (denetimin «eş-seviye» tireli biçimi; 266 eki 3 ölçtü).
    "tier.tut.rule.paragon.desc": "Copy Scroll'un karşılayamadığı tek geçiş. Burada aynı seviye gerçek bir eşya tüketilir.",  # Blok 462: KARAR 133 b
    "lfa.tut.forge.path.d": "Aynı seviye feda + 5 Boost Scroll = %100.",
    # Onay 18 §D-4 + orkestra KARARI (KARAR 57: aynı eşya tek ad) — yazan 266 eki 5 → onay 21.
    "forge.chance.miss.cost": "%%%@ ile ateşlersen ıskalayabilir. Sanal $ ve Gold zardan önce alınır ve geri gelmez; feda tüketilir, yüklediğin her Boost Scroll harcanır — eşyan seviyesini korur.",
}
# proving.correction.rate — üç kopya aynı bayt (stringsdict · .pending · içerik JSON'u).
PROVING = "Bu denemeye %%%1$d ile girdin. Aynı parça aynı seviye bir feda ve %2$d boost scroll ile %%100'e ulaşır — önizleme bunu ödemeden önce söyler."
PROVING_YER = {
    LOC / "tr.lproj" / "Proving.stringsdict": f"<string>{PROVING}</string>",
    PAKET / "deneme-ve-dusus-defteri" / "Proving.tr.strings.pending": f'"proving.correction.rate" = "{PROVING}";',
    PAKET / "deneme-ve-dusus-defteri" / "deneme-ve-dusus-defteri-icerik.json": f'"TR": "{PROVING}"',
}
RECKONING = (PAKET / "dusus-defteri" / "dusus-defteri-icerik.json",
             "%1$@ oranla ateşledin. Yayınlanmış %100 yolu aynı seviye feda artı beş Boost Scroll'du; bu satır ona ne kadar uzakta olduğunu gösterir.")
KART = ("forge.tut.fail.burned.title", "forge.tut.fail.burned.desc")
# Onay 17 §A ONAY 14 — ters kural: metin BEKLENEN'de sabit, satır deftere DÖNMEZ (dönerse 🔴).
ONAYLI = {
    "No sacrifice candidates", "Select Sacrifice", "Select Sacrifice Item",
    "forge.tut.hero.desc", "forge.tut.rate.sacrifice.title", "forge.tut.rate.sacrifice.desc",
    "forge.tut.path.math.desc", "forge.tut.fail.burned.title", "tier.tut.ancient.desc",
    "tier.tut.rule.ancient.desc", "forge.status.pickSacrifice", "guide.forge.i2", "guide.forge.i4",
    "subsTut.premium.note",
}
# Onay 18 §A: kalan 15 satır da ONAY → defter boş; bütün satırlar ters kuralda.
ONAYLI |= set(BEKLENEN) | {"Proving.stringsdict proving.correction.rate",
                           "dusus-defteri-icerik.json reckoning.rx.rolls.path"}
# D-4 satırı onay 21 bekliyor: defterde, ONAYLI dışında.
# Onay 21 §A: D-4 satırı da ONAY → defter boş, 30 satırın hepsi ters kuralda.
DEFTER_BEKLENEN: set[str] = set()
# Reader hukuki metni — dokunulmaz, adıyla (dosya → neden). Boşaltmak serbest; eklemek karar.
# 10-22 Blok 377: feragat «aynı seviye feda»ya çekildi → küme boş (F7 o dosyayı tarar).
HUKUKI: dict[pathlib.Path, str] = {}
FERAGAT = KOK / "CryptoHighway" / "ViewModel" / "DisclaimerViewModel.swift"

STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
DICT_DEGER = re.compile(r"<string>(.*?)</string>", re.S)
YASAK = re.compile(r"(?<![\wçğıöşü])kurban")
# F5 (KARAR 104 a): TR'de İngilizce "sacrifice" 0 · nitelik tek söz «aynı seviye» (eşit seviye · eş seviye ·
# eşit-seviye · eşit seviyeli 0).
SACRIFICE = re.compile(r"(?<![\w])sacrific", re.I)
# F6 (KARAR 57 · Onay 18 D-4): eşya adı «Boost Scroll» tek; «Boost Parşömen(i/leri)» 0. Genel ad «parşömen» serbest.
PARSOMEN = re.compile(r"boost\s+parşömen", re.I)
ESIT = re.compile(r"(?<![\wçğıöşü])eş(it)?[\s\-‐]+seviye")


def tr_kucuk(s: str) -> str:
    return s.replace("İ", "i").replace("I", "ı").lower()


def kurban_var(v: str) -> bool:
    return bool(YASAK.search(tr_kucuk(v)))


def tablo(yol: pathlib.Path) -> dict[str, str]:
    d: dict[str, str] = {}
    for s in yol.read_text(encoding="utf-8").splitlines():
        m = STRINGS_SATIR.match(s)
        if m:
            d.setdefault(m.group(1), m.group(2))
    return d


def json_tr(dugum, yol: str, out: list[tuple[str, str]]) -> None:
    if isinstance(dugum, dict):
        for k, v in dugum.items():
            if k == "TR" and isinstance(v, str):
                out.append((yol, v))
            else:
                json_tr(v, f"{yol}.{k}", out)
    elif isinstance(dugum, list):
        for i, v in enumerate(dugum):
            json_tr(v, f"{yol}[{i}]", out)


def main() -> int:
    bulgu: list[str] = []
    tr_dir = LOC / "tr.lproj"
    tablolar = {p: tablo(p) for p in sorted(tr_dir.glob("*.strings"))}
    sozluk = {p: DICT_DEGER.findall(p.read_text(encoding="utf-8")) for p in sorted(tr_dir.glob("*.stringsdict"))}
    tr_loc = tablolar.get(tr_dir / "Localizable.strings", {})
    en_loc = tablo(LOC / "en.lproj" / "Localizable.strings")

    # F1
    for a, t in BEKLENEN.items():
        if tr_loc.get(a) != t:
            bulgu.append(f"F1 TR {a[:50]} «{tr_loc.get(a)}» ≠ «{t}»")
        if a not in en_loc:
            bulgu.append(f"F1 EN {a[:50]} tabloda yok (anahtar silinmez — eksiltme yasak)")
    for yol, t in PROVING_YER.items():
        if not yol.exists() or yol.read_text(encoding="utf-8").count(t) != 1:
            bulgu.append(f"F1 {yol.name} proving.correction.rate «…aynı seviye bir feda…» bayt bayt yok (üç kopya aynı)")
    if not RECKONING[0].exists() or RECKONING[0].read_text(encoding="utf-8").count(f'"TR": "{RECKONING[1]}"') != 1:
        bulgu.append(f"F1 {RECKONING[0].name} reckoning.rx.rolls.path TR «…aynı seviye feda…» bayt bayt yok")

    # F2
    taranan = 0
    degerler = [(p.name, a, v) for p, t in tablolar.items() for a, v in t.items()]
    degerler += [(p.name, "<stringsdict>", v) for p, l in sozluk.items() for v in l]
    for p in sorted(PAKET.rglob("*.tr.strings.pending")):
        degerler += [(p.name, a, v) for a, v in tablo(p).items()]
    json_sayi = 0
    for p in sorted(PAKET.rglob("*.json")):
        try:
            veri = json.loads(p.read_text(encoding="utf-8"))
        except (ValueError, UnicodeDecodeError):
            continue
        tr: list[tuple[str, str]] = []
        json_tr(veri, "", tr)
        json_sayi += len(tr)
        degerler += [(p.name, y, v) for y, v in tr]
    for ad, a, v in degerler:
        taranan += 1
        if kurban_var(v):
            bulgu.append(f"F2 {ad} {a[:50]} «{v[:70]}» «kurban» (KARAR 96: TR sözü «feda»)")
        if SACRIFICE.search(v):
            bulgu.append(f"F5 {ad} {a[:50]} «{v[:70]}» İngilizce «Sacrifice» (KARAR 104 a: feda)")
        if PARSOMEN.search(tr_kucuk(v)):
            bulgu.append(f"F6 {ad} {a[:50]} «{v[:70]}» «Boost Parşömen» (KARAR 57: eşya adı Boost Scroll)")
        if ESIT.search(tr_kucuk(v)):
            bulgu.append(f"F5 {ad} {a[:50]} «{v[:70]}» «eşit/eş seviye» (KARAR 104 a: aynı seviye)")
    for yol, neden in HUKUKI.items():
        if not yol.exists() or not kurban_var(yol.read_text(encoding="utf-8")):
            bulgu.append(f"F2 HUKUKİ BAYAT: {yol.name} artık «kurban» taşımıyor — sil ({neden[:40]}…)")

    # F7
    if not FERAGAT.exists():
        bulgu.append(f"F7 {FERAGAT.name} yok — ölçülemedi")
    else:
        fk = tr_kucuk(FERAGAT.read_text(encoding="utf-8"))
        if YASAK.search(fk):
            bulgu.append(f"F7 {FERAGAT.name} «kurban» taşıyor (Blok 377: feragat «aynı seviye feda»)")
        if ESIT.search(fk):
            bulgu.append(f"F7 {FERAGAT.name} «eşit/eş seviye» taşıyor (KARAR 104 a: aynı seviye)")

    # F3
    for a in KART:
        v = tr_loc.get(a) or ""
        if "feda" not in tr_kucuk(v) or kurban_var(v):
            bulgu.append(f"F3 {a} «{v[:60]}» — aynı kartta tek söz «feda»")

    # F4
    defter: set[str] = set()
    if DEFTER.exists():
        for s in DEFTER.read_text(encoding="utf-8").splitlines():
            s = s.split("#", 1)[0].strip()
            if s:
                defter.add(s)
    for a in sorted(DEFTER_BEKLENEN - defter):
        bulgu.append(f"F4 {a[:50]} {DEFTER.name}'de yok (yazan çıkaramaz — KARAR 81 c)")
    for a in sorted(defter & ONAYLI):
        bulgu.append(f"F4 onaylı satır deftere döndü {a[:50]} (Onay 17 ONAY — ters kural)")
    for a in sorted(defter - DEFTER_BEKLENEN - ONAYLI):
        bulgu.append(f"F4 defterde beklenmeyen satır {a[:50]}")

    # V1
    for ad, sayi, alt in (("TR değer", taranan, 5000), ("TR tablo", len(tablolar), 20),
                          ("JSON TR alanı", json_sayi, 100), ("BEKLENEN", len(BEKLENEN), 28)):
        if sayi < alt:
            bulgu.append(f"V1 VAKUM {ad} {sayi} < {alt}")

    ozet = f"değer {taranan} · tablo {len(tablolar)} · JSON TR {json_sayi} · BEKLENEN {len(BEKLENEN)} · defter {len(defter)}"
    if bulgu:
        print(f"🔴 feda_266_guard: {len(bulgu)} bulgu [{ozet}]")
        for b in bulgu:
            print("   ·", b)
        return 1
    print(f"✅ feda_266_guard: Reforge'da yakılan eşyanın TR sözü «feda» · «kurban» 0 (feragat dahil, F7) · Sacrifice 0 · eşit/eş seviye 0 · Boost Parşömen 0 · "
          f"proving.correction.rate üç kopya aynı · {len(ONAYLI)} onaylı sabit · defter {len(DEFTER_BEKLENEN)} [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
