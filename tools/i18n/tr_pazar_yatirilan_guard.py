#!/usr/bin/env python3
"""
PAZAR ADI + STAKE SÖZÜ NÖBETİ — iki rol, her yüzeyde tek ad
(DERSLER KARAR 57 e · KARAR 59 k · rol kuralı "aynı ad her yerde" ·
2026-10-08 birlesim-6 tur 17, orkestra local_ccdc3cdf)

═══ NEDEN ═════════════════════════════════════════════════════════════════
(P) Oyuncu pazarı iki dilde iki yazımla, TR'de iki adla görünüyordu:
bildirim konusu etiketi EN "MarketPlace" / TR "Pazar", izin primer'ı TR
"MarketPlace" (etiketle çelişir, satırın kendi yorumu "konu adları ekranda
görülen etiketlerin AYNISI" der); Trade boş durumları ve geçmiş TR
"Marketplace'te" / "Marketplace Geçmişi" ile çekmece "PAZAR" yan yana.
Ölçüm (10-08): Server ⓘ EN "marketplace", TR "pazar yeri" / "oyuncu pazarı";
web ⓘ aynı; RN EN "Marketplace", TR "Pazar". → EN **Marketplace**, TR
**Pazar** (cümle içinde "pazar"). Dayanak dosya yolları `DURUM.md` tur 17.
(Y) Stake rolü (KARAR 57 e: TR **yatırılan**; Arcade, Strike/Uyanış, Clash,
LFK, Arena'da "bahis", "miktar", "bankrol", "ayrılan" 0 · 59 k): Uyanış
Arcade "miktar sanal $" / "miktar geri döndü", Arena "Bakiyenden ayrılan",
Clash "BAHİS" aynı EN "stake"in başka TR sözleriydi.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  P1 EN — `en.lproj` değeri · ⓘ EN json · içerik paketi EN: "MarketPlace"
     (iç büyük P) → 🔴. Tek yazım Marketplace.
  P2 TR — `tr.lproj` değeri · ⓘ TR json · içerik paketi TR: "marketplace"
     ailesi (büyük/küçük) → 🔴. TR ad Pazar.
  P3 Konu etiketi: `settings.notif.topic.marketplace` ve `MarketPlace`
     anahtarı EN = "Marketplace", TR = "Pazar"; `MARKETPLACE` EN
     "MARKETPLACE", TR "PAZAR". İzin primer'ı (`notifications.primer.body`)
     her dilde beş konu etiketinin (`settings.notif.topic.{system,
     marketplace,trade,marketing,social}`) her birini tam söz olarak taşır
     ("Pazarlama" içindeki "Pazar" sayılmaz).
  P4 Primer sayısı (iOS Blok 351 · onay 49 §D-4): primer'ın saydığı konu
     sayısı (TR «Beş konu» · EN "Five topics") = bildirim ayarında gerçekten
     çizilen anahtar sayısı (`NotificationsSettingsView` `topicRow(` çağrısı,
     yorumsuz); çizilen konular = `KONULAR`. Sinyal'e anahtar gelirse ya da bir
     anahtar kalkarsa sayı bayatlar → 🔴 (sayıyı ve etiket listesini birlikte
     düzelt). `NotificationType` 6 konu (signal dahil) anahtar sayısı DEĞİLDİR.
  P5 Rol adı (iOS Blok 489 · KARAR 78 c): TR değerlerde (`tr.lproj` · ⓘ TR
     json · içerik paketi TR) ve Swift dize sabitlerinde (yorum dışı) "oyuncu
     pazar…" / "pazar yer…" 0; EN değerlerde (`en.lproj` · ⓘ EN json) ve Swift
     dize sabitlerinde "player marketplace" 0, CoachmarkEngine EN sabitlerinde
     "MarketPlace" 0. Ad tek söz: EN Marketplace · TR pazar.
     (Blok 490 · onay 142 NOT a) EN `en.lproj` değerlerinde cümle içi küçük
     "marketplace" 0 — EN'de ad özel addır, büyük harfle yazılır. Tür betimi
     istisnası adıyla (`EN_TUR_BETIMI`: «Virtual in-game marketplace»);
     istisna satırı küçük sözü kaybederse bayat 🔴. Anahtarı = değeri olan
     EN-literal ölü ikizler (Swift çağıranı 0) `doktrin_sesi_guard` D7 «anahtar
     yalanı» gereği anahtarla bayt eşit kalır → sayılmaz. ⓘ EN json Server baytıdır
     (ayna), hukuk Swift gövdesi Server TERMS baytıdır → burada sayılmaz.
  P6 Defter (Blok 489 · onay 142 bekler): `pazar489_onaysiz_tr.txt` her
     satırının yeni TR baytı canlı değerle bayt eşit; satır sayısı 2 (yazan
     çıkaramaz, KARAR 81 c). Onaylanınca satırlar `pazar489_onayli.txt`ye
     geçer (aynı bayt kuralı); ikisinde birden satır 🔴.
  Y1 Stake: EN değeri "stake"/"stakes" sözünü taşıyan her anahtarın TR'si
     "yatır" kökünü taşır ve "bahis" · "miktar" · "bankrol" · "ayrılan"
     ailesinden söz taşımaz (KARAR 57 e). Kripto staking ("staked",
     "staking") sözcük sınırıyla dışarıda.
  V  VAKUM — tr.lproj tablo ≥ 20 · stake çifti ≥ 16 · konu etiketi 5 ·
     TR "Pazar/pazar" değeri ≥ 5 · ⓘ TR json ≥ 30 · Swift dosyası ≥ 500 ·
     CoachmarkEngine TR "pazar" sabiti ≥ 2.

Sınır (ölçülemeyen): Swift dize sabitleri anahtar olarak taranmaz
(`NotificationType.title` "MarketPlace" bir yerelleştirme ANAHTARIDIR,
değer değil); `.stringsdict` çiftleri Y1'e girmez.
"""
import json
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
LOC = UYG / "Localization"
TR_LPROJ = LOC / "tr.lproj"
EN_LPROJ = LOC / "en.lproj"
PAKET = KOK / "ContentPacks"
BILGI_TR = UYG / "SK" / "Bilgi" / "icerik-tr"
BILGI_EN = UYG / "SK" / "Bilgi" / "icerik"

# P5 · P6 (iOS Blok 489 · KARAR 78 c)
ROL_TR = re.compile(r"oyuncu\s+pazar|pazar\s*yer")
ROL_EN = re.compile(r"player\s+marketplace", re.IGNORECASE)
EN_KUCUK = re.compile(r"(?<![/\w.])marketplace\b")
EN_TUR_BETIMI = {"terminal.simNotice": "tür betimi «Virtual in-game marketplace» (onay 142 NOT a), rol adı değil"}
COACH = UYG / "Components" / "Tutorial" / "CoachmarkEngine.swift"
DEFTER_489 = KOK / "tools" / "i18n" / "pazar489_onaysiz_tr.txt"
ONAYLI_489 = KOK / "tools" / "i18n" / "pazar489_onayli.txt"
DEFTER_489_SATIR = 2
SWIFT_DIZE = re.compile(r'"((?:[^"\\\n]|\\.)*)"')
COACH_TR = re.compile(r'^\s*"([\w.]+)":\s*\("((?:[^"\\]|\\.)*)",\s*"((?:[^"\\]|\\.)*)"\)', re.M)

KONULAR = ("system", "marketplace", "trade", "marketing", "social")
AYAR_EKRANI = UYG / "Components" / "Settings" / "NotificationsSettingsView.swift"
TOPIC_CAGRI = re.compile(r"(?<![\w.])topicRow\(")
TOPIC_ANAHTAR = re.compile(r'topicRow\(\s*title:\s*AppLocale\.t\("settings\.notif\.topic\.(\w+)"\)')
SAYI_SOZU = {"tr": ("Sıfır", "Bir", "İki", "Üç", "Dört", "Beş", "Altı", "Yedi", "Sekiz", "Dokuz"),
             "en": ("Zero", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine")}
PRIMER_ACILIS = {"tr": "{} konu,", "en": "{} topics,"}
STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
KELIME = re.compile(r"[A-Za-zÇĞİÖŞÜçğıöşüÂâÎîÛû]+")
STAKE = re.compile(r"\bstakes?\b", re.IGNORECASE)
YASAK_KOK = ("bahis", "miktar", "bankrol", "ayrılan")
HARF = "A-Za-z0-9ÇĞİÖŞÜçğıöşüÂâÎîÛû"


def tr_kucuk(s: str) -> str:
    return s.replace("I", "ı").replace("İ", "i").lower()


def strings_satirlari(yol: pathlib.Path):
    for i, s in enumerate(yol.read_text(encoding="utf-8").splitlines(), 1):
        m = STRINGS_SATIR.match(s)
        if m:
            yield i, m.group(1), m.group(2)


def tablo(dizin: pathlib.Path) -> dict[str, tuple[str, int, str]]:
    t: dict[str, tuple[str, int, str]] = {}
    for y in sorted(dizin.glob("*.strings")):
        for n, k, v in strings_satirlari(y):
            t[k] = (y.name, n, v)
    return t


def json_metinleri(o, yol=""):
    if isinstance(o, str):
        yield yol, o
    elif isinstance(o, dict):
        for k, v in o.items():
            yield from json_metinleri(v, f"{yol}.{k}" if yol else k)
    elif isinstance(o, list):
        for i, v in enumerate(o):
            yield from json_metinleri(v, f"{yol}[{i}]")


def en_ihlal(metin: str) -> bool:
    return "MarketPlace" in metin


def tr_ihlal(metin: str) -> bool:
    return any(k.lower().startswith("marketplace") for k in KELIME.findall(metin))


def swift_sabitleri(metin: str):
    """Yorum dışı çift tırnaklı dize sabitleri: (satır, değer). Blok yorumu ve `//` sonrası atılır."""
    metin = re.sub(r"/\*.*?\*/", lambda m: "\n" * m.group(0).count("\n"), metin, flags=re.S)
    for n, satir in enumerate(metin.splitlines(), 1):
        kod, tirnak, i = [], False, 0
        while i < len(satir):
            c = satir[i]
            if c == "\\" and tirnak:
                kod.append(satir[i:i + 2]); i += 2; continue
            if c == '"':
                tirnak = not tirnak
            elif not tirnak and satir.startswith("//", i):
                break
            kod.append(c); i += 1
        for m in SWIFT_DIZE.finditer("".join(kod)):
            yield n, m.group(1)


def dosya_adi(g: str) -> str:
    return g.rsplit("/", 1)[-1]


def defter_satirlari(yol: pathlib.Path) -> list[list[str]]:
    if not yol.is_file():
        return []
    return [s.split("\t") for s in yol.read_text(encoding="utf-8").splitlines() if s.strip() and not s.startswith("#")]


def main() -> int:
    bulgu: list[str] = []
    en, tr = tablo(EN_LPROJ), tablo(TR_LPROJ)
    tr_tablolar = sorted(TR_LPROJ.glob("*.strings"))

    # ── P1 EN tek yazım ──────────────────────────────────────────────────
    for k, (f, n, v) in en.items():
        if en_ihlal(v):
            bulgu.append(f"P1 en.lproj/{f}:{n} `{k}` → {v[:90]}")
    for b in sorted(BILGI_EN.glob("*.json")):
        for yol, v in json_metinleri(json.loads(b.read_text(encoding="utf-8"))):
            if en_ihlal(v):
                bulgu.append(f"P1 {b.relative_to(KOK)} {yol} → {v[:90]}")
    paket_en = [p for p in PAKET.rglob("*.strings") if ".tr." not in p.name] if PAKET.exists() else []
    for p in sorted(paket_en):
        for n, k, v in strings_satirlari(p):
            if en_ihlal(v):
                bulgu.append(f"P1 {p.relative_to(KOK)}:{n} → {v[:90]}")

    # ── P2 TR ad Pazar ───────────────────────────────────────────────────
    for k, (f, n, v) in tr.items():
        if tr_ihlal(v):
            bulgu.append(f"P2 tr.lproj/{f}:{n} `{k}` → {v[:90]}")
    bilgiler = sorted(BILGI_TR.glob("*.json"))
    for b in bilgiler:
        for yol, v in json_metinleri(json.loads(b.read_text(encoding="utf-8"))):
            if tr_ihlal(v):
                bulgu.append(f"P2 {b.relative_to(KOK)} {yol} → {v[:90]}")
    paket_tr = sorted(PAKET.rglob("*.tr.strings*")) if PAKET.exists() else []
    for p in paket_tr:
        for n, k, v in strings_satirlari(p):
            if tr_ihlal(v):
                bulgu.append(f"P2 {p.relative_to(KOK)}:{n} → {v[:90]}")

    # ── P3 konu etiketi + primer ─────────────────────────────────────────
    beklenen = {
        ("en", "settings.notif.topic.marketplace"): "Marketplace",
        ("tr", "settings.notif.topic.marketplace"): "Pazar",
        ("en", "MarketPlace"): "Marketplace",
        ("tr", "MarketPlace"): "Pazar",
        ("en", "MARKETPLACE"): "MARKETPLACE",
        ("tr", "MARKETPLACE"): "PAZAR",
    }
    for (dil, k), b in beklenen.items():
        deger = (en if dil == "en" else tr).get(k, ("", 0, None))[2]
        if deger != b:
            bulgu.append(f"P3 {dil} `{k}` = «{deger}» ≠ «{b}»")
    konu_sayisi = 0
    for dil, t in (("en", en), ("tr", tr)):
        primer = t.get("notifications.primer.body", ("", 0, ""))[2]
        for konu in KONULAR:
            etiket = t.get(f"settings.notif.topic.{konu}", ("", 0, None))[2]
            if etiket is None:
                bulgu.append(f"P3 {dil} `settings.notif.topic.{konu}` yok")
                continue
            konu_sayisi += dil == "tr"
            # Tam söz: "Pazarlama" içindeki "Pazar" etiketi karşılamaz.
            if not re.search(rf"(?<![{HARF}]){re.escape(etiket)}(?![{HARF}])", primer):
                bulgu.append(f"P3 {dil} primer «{etiket}» konu etiketini taşımıyor")

    # ── P4 primer sayısı = çizilen anahtar sayısı (onay 49 §D-4) ─────────
    try:
        kod = AYAR_EKRANI.read_text(encoding="utf-8")
    except OSError:
        kod = ""
    kod = re.sub(r"/\*.*?\*/", "", kod, flags=re.S)
    kod = "\n".join(re.sub(r"//.*$", "", s) for s in kod.splitlines())
    cagri = [m for m in TOPIC_CAGRI.finditer(kod) if not kod[max(0, m.start() - 5):m.start()].endswith("func ")]
    cizilen = TOPIC_ANAHTAR.findall(kod)
    if not cagri:
        bulgu.append(f"P4 VAKUM: {AYAR_EKRANI.name} `topicRow(` çağrısı 0 — ölçülemedi")
    else:
        if len(cizilen) != len(cagri) or sorted(cizilen) != sorted(KONULAR):
            bulgu.append(f"P4 ayar ekranı {len(cagri)} anahtar çiziyor ({', '.join(cizilen) or '—'}) ≠ primer konuları "
                         f"{len(KONULAR)} ({', '.join(KONULAR)}) — primer listesini ve sayısını birlikte düzelt")
        for dil, t in (("en", en), ("tr", tr)):
            primer = t.get("notifications.primer.body", ("", 0, ""))[2]
            sozler = SAYI_SOZU[dil]
            bek = PRIMER_ACILIS[dil].format(sozler[len(cagri)]) if len(cagri) < len(sozler) else None
            if bek is None or not primer.startswith(bek):
                bulgu.append(f"P4 {dil} primer «{primer[:20]}…» ≠ «{bek}» — ayar ekranı {len(cagri)} anahtar çiziyor")

    # ── P5 rol adı: «oyuncu pazarı / pazar yeri» · "player marketplace" 0 ──
    for k, (f, n, v) in tr.items():
        if ROL_TR.search(tr_kucuk(v)):
            bulgu.append(f"P5 tr.lproj/{f}:{n} `{k}` rol adı «pazar» değil → {v[:90]}")
    for k, (f, n, v) in en.items():
        if ROL_EN.search(v):
            bulgu.append(f"P5 en.lproj/{f}:{n} `{k}` \"player marketplace\" → Marketplace: {v[:90]}")
    for k, (f, n, v) in en.items():
        if EN_KUCUK.search(v) and k not in EN_TUR_BETIMI and k != v:
            bulgu.append(f"P5 en.lproj/{f}:{n} `{k}` cümle içi küçük \"marketplace\" → Marketplace: {v[:90]}")
    for k, gerekce in EN_TUR_BETIMI.items():
        if not EN_KUCUK.search(en.get(k, ("", 0, ""))[2]):
            bulgu.append(f"P5 bayat istisna `{k}` küçük \"marketplace\" taşımıyor — satırı sil ({gerekce})")
    for b in bilgiler:
        for yol, v in json_metinleri(json.loads(b.read_text(encoding="utf-8"))):
            if ROL_TR.search(tr_kucuk(v)):
                bulgu.append(f"P5 {b.relative_to(KOK)} {yol} → {v[:90]}")
    for b in sorted(BILGI_EN.glob("*.json")):
        for yol, v in json_metinleri(json.loads(b.read_text(encoding="utf-8"))):
            if ROL_EN.search(v):
                bulgu.append(f"P5 {b.relative_to(KOK)} {yol} → {v[:90]}")
    for p in paket_tr:
        for n, k, v in strings_satirlari(p):
            if ROL_TR.search(tr_kucuk(v)):
                bulgu.append(f"P5 {p.relative_to(KOK)}:{n} → {v[:90]}")
    swiftler = sorted(UYG.rglob("*.swift"))
    for sw in swiftler:
        try:
            metin = sw.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            continue
        for n, v in swift_sabitleri(metin):
            if ROL_TR.search(tr_kucuk(v)) or ROL_EN.search(v) or (sw == COACH and "MarketPlace" in v):
                bulgu.append(f"P5 {sw.relative_to(KOK)}:{n} → «{v[:90]}»")
    coach_tr = {k: (bas, govde) for k, bas, govde in COACH_TR.findall(COACH.read_text(encoding="utf-8"))} \
        if COACH.is_file() else {}
    coach_pazar = sum(1 for bas, govde in coach_tr.values() if "pazar" in tr_kucuk(bas + " " + govde))

    # ── P6 defter 489 (onay 142) ─────────────────────────────────────────
    canli_489 = {}
    for s in defter_satirlari(DEFTER_489) + defter_satirlari(ONAYLI_489):
        if len(s) != 3:
            bulgu.append(f"P6 bozuk defter satırı: {s}")
            continue
        g, k, b = s
        if g.endswith("CoachmarkEngine.swift"):
            m = re.fullmatch(r"CoachmarkText\.tr\[([\w.]+)\]\.(title|body)", k)
            deger = coach_tr.get(m.group(1), (None, None))[m.group(2) == "body"] if m else None
        else:
            deger = tr.get(k, ("", 0, None))[2] if g.endswith("tr.lproj/" + "Localizable.strings") else None
        canli_489[(g, k)] = canli_489.get((g, k), 0) + 1
        if deger != b:
            bulgu.append(f"P6 {dosya_adi(g)} `{k}` canlı «{deger}» ≠ defter «{b}»")
    for (g, k), adet in canli_489.items():
        if adet > 1:
            bulgu.append(f"P6 `{k}` iki defterde birden (onaysız + onaylı)")
    if len(canli_489) != DEFTER_489_SATIR:
        bulgu.append(f"P6 defter 489 {len(canli_489)} satır ≠ {DEFTER_489_SATIR} (yazan çıkaramaz, KARAR 81 c)")

    # ── Y1 stake = yatırılan ─────────────────────────────────────────────
    cift = 0
    for k, (f, n, v) in en.items():
        if not STAKE.search(v) or k not in tr:
            continue
        cift += 1
        tf, tn, tv = tr[k]
        kucuk = tr_kucuk(tv)
        if "yatır" not in kucuk:
            bulgu.append(f"Y1 tr.lproj/{tf}:{tn} `{k}` 'yatır' yok → {tv[:90]}")
        yasak = [s for s in KELIME.findall(tv) if tr_kucuk(s).startswith(YASAK_KOK)]
        if yasak:
            bulgu.append(f"Y1 tr.lproj/{tf}:{tn} `{k}` stake rolünde {yasak} → {tv[:90]}")

    pazar = sum(1 for _, _, v in tr.values() if any(tr_kucuk(s).startswith("pazar") and not tr_kucuk(s).startswith("pazarl")
                                                   for s in KELIME.findall(v)))
    vakum = [
        ("tr.lproj tablo", len(tr_tablolar), 20),
        ("stake çifti", cift, 16),
        ("konu etiketi", konu_sayisi, 5),
        ("TR pazar", pazar, 5),
        ("ⓘ TR json", len(bilgiler), 30),
        ("Swift dosyası", len(swiftler), 500),
        ("koçmark TR pazar", coach_pazar, 2),
    ]
    for ad, sayi, alt in vakum:
        if sayi < alt:
            bulgu.append(f"V VAKUM: {ad} {sayi} < {alt}")

    ozet = " · ".join(f"{ad} {sayi}" for ad, sayi, _ in vakum)
    if bulgu:
        print(f"🔴 tr_pazar_yatirilan_guard: Pazar adı / stake sözü {len(bulgu)} yerde ayrışıyor (KARAR 57 e · 59 k) [{ozet}]")
        for b in bulgu:
            print("   " + b)
        return 1
    print(f"✅ tr_pazar_yatirilan_guard: EN Marketplace · TR Pazar · stake TR yatırılan [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
