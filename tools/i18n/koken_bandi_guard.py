#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
KÖKEN BANDI NÖBETİ — eşya kartının mono bandı bütünüyle dil kapısından geçer
(iOS Blok 139 · 2026-10-09, orkestra local_1ba99a12)

═══ NEDEN ═════════════════════════════════════════════════════════════════
Eşya kartının altındaki mono bant (OWNED · LEVEL · MASTERY · FORGED · GILDED
hücreleri + köken hücresi ORIGIN / LFA DROP · LEADERBOARD · EVENT · EARNED ·
FIRST 10,000) TR ekranda da İngilizce basılıyordu. Aynı kanal adlarının TR
karşılığı `Sicil.strings`te yıllardır duruyordu (LFA DÜŞÜŞÜ · LİDERLİK TABLOSU
· ETKİNLİK) ve kazanım rafı onları TR'de gösteriyordu: aynı parça rafta
Türkçe, kartta İngilizce adla geziyordu. Kod notu "bant bütünüyle
anahtarlandığı gün birlikte girer" diyordu (Blok 132 "bilerek EN kalanlar").
VoiceOver da aynı İngilizce sözü okuyordu (`ORIGIN, LFA DROP`).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  B1 SABİT DİZE — bant gövdelerinde (aşağıda `GOVDELER`) harf taşıyan (≥ 2
     harf, `\\(…)` ara değerleri düşülerek) her dize literali ya dil
     kapısının ilk argümanıdır (`AppLocale.t(` · `SicilMetin.t(`) ya da
     `ISTISNA`da dosya + dize adıyla, gerekçesiyle durur. Değilse 🔴.
  B2 ANAHTAR + EN KANONİK — `KANON`daki her anahtar bant gövdelerinde
     gerçekten çağrılır (ölü anahtar yok), EN'de ve TR'de var ve EN değeri
     birebir kanoniktir (EN değişmez). Gövdedeki her anahtar EN+TR'de var.
  B3 TR DİLİ — bant anahtarının TR değeri EN'den farklıdır, küçük harf
     taşımaz (mono bant dili) ve KARAR 57/58 kanonik adı (LFA) TR'de de
     aynen geçer (çevrilmez).
  B4 ONAYSIZ TR — `koken_bandi_onaysiz_tr.txt` (KARAR 81 iOS aynası): her
     satır EN+TR'de var, TR ≠ EN, yinelenmez. Bu dilimde doğan her bant
     anahtarı (`koken.band.*` · `item.band.*`) ya defterdedir ya `ONAYLI`da
     (onaylayan ayrı oturum + kanıt). Yazan oturum satırı çıkarmaz. `ONAYLI`
     satırı defterde kalmaz ve TR değeri onaylı değere bayt bayt eşittir (Blok 212).
  B5 İSTİSNA BAYAT — `ISTISNA` girdisinin dizesi gövdesinde artık yoksa 🔴.
  B6 TARİH DAMGASI — `RelicTime.stampLabel` uygulama dilinde basar: biçimci
     yereli `en_US_POSIX` değildir, büyük harf `.dil` kipindedir (TR'de ay
     adı Türkçe: "12 EYL 2026").
  B7 VAKUM — her gövde bulundu, ≥ 6 `statCell(` + ≥ 3 `bandStatus(` çağrısı
     (eylem bandının durum satırları: CONSUMED · EQUIPPED DOJO/MARKET SLOT),
     ≥ 14 anahtar.

⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: kök, gövde ya da tablo okunamazsa 2 döner.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
LOC = UYG / "Localization"
ONAYSIZ = Path(__file__).resolve().parent / "koken_bandi_onaysiz_tr.txt"

KOKEN = "Components/Inventory/KokenKapisi.swift"
MUHUR = "Components/Inventory/KokenMuhru.swift"
SAHNE = "View/Main/Profile/ProfileSubViews/ItemStageView.swift"
ZAMAN = "Components/Inventory/RelicLore.swift"

# Bant gövdeleri: (dosya, ad, desen). Desen gövdenin BAŞINI bulur; gövde
# dengeli parantez/süslü ile ya da satır sonuyla biter.
GOVDELER = [
    (KOKEN, "KokenKanali.ad", re.compile(r"\bvar\s+ad\s*:\s*String\s*\{")),
    (KOKEN, "KokenKanali.sabitAyrinti", re.compile(r"\bvar\s+sabitAyrinti\s*:\s*String\?\s*\{")),
    (KOKEN, "KokenSozlugu.HUCRE_ETIKETI", re.compile(r"\bstatic\s+(?:let|var)\s+HUCRE_ETIKETI\b")),
    (KOKEN, "KokenSozlugu.BILINMEYEN_AD", re.compile(r"\bstatic\s+(?:let|var)\s+BILINMEYEN_AD\b")),
    (MUHUR, "KokenMuhru.sesliSoz", re.compile(r"\bvar\s+sesliSoz\s*:\s*String\s*\{")),
    (SAHNE, "ItemStageView.levelLabel", re.compile(r"\bvar\s+levelLabel\s*:\s*String\s*\{")),
]
# Anahtar gövdeleri: her literal bir ANAHTARDIR (tablo adıyla); bant gövdesi
# onu kapıdan okur (`ad` → `SicilMetin.t(adKey)`, B1 + B2).
ANAHTAR_GOVDELER = [
    (KOKEN, "KokenKanali.adKey", re.compile(r"\bvar\s+adKey\s*:\s*String\s*\{"), "KokenKanali.ad",
     "SicilMetin.t(adKey)"),
]
# Çok kez geçen çağrılar: her biri ayrı gövde.
COKLU = [
    (SAHNE, "statCell", re.compile(r"\bstatCell\s*\(\s*(?=[\"A-Za-z])")),
    (SAHNE, "bandStatus", re.compile(r"\bbandStatus\s*\(\s*(?=[\"A-Za-z])")),
    (KOKEN, "a11y", re.compile(r"\.accessibilityLabel\s*\(")),
]

KANON = {
    "koken.band.origin": "ORIGIN",
    "koken.band.earned": "EARNED",
    "koken.band.first10k": "FIRST 10,000",
    "sicil.line.drop": "LFA DROP",
    "sicil.line.rank": "LEADERBOARD",
    "sicil.line.event": "EVENT",
    "item.band.owned": "OWNED",
    "item.band.level": "LEVEL",
    "item.band.mastery": "MASTERY",
    "item.band.forged": "REFORGED",  # T18: mekanik adı Quantum Reforge (ürün EN'i "reforged")
    "item.band.gilded": "GILDED",
    # eylem bandı durum satırları (aynı kart, aynı mono rol)
    "item.band.consumed": "SPENT IN THE REFORGE — CARRIES NO SLOT",  # T18 + KARAR 131 L-1 (künye kalıbı; Blok 437-I)
    "item.band.consumed.material": "USED UP IN THE REFORGE — CARRIES NO SLOT",  # KARAR 133 (d): Copy Scroll malzeme (Blok 462)
    "item.band.equippedDojo": "EQUIPPED · DŌJŌ SLOT %d",  # Blok 319 · KARAR 110 f: dōjō tek yazım (eski "DOJO")
    "item.band.equippedMarket": "EQUIPPED · MARKET SLOT %d",
}
KANONIK_AD = ("LFA",)  # KARAR 57/58 — TR'de çevrilmez
YENI_ONEK = ("koken.band.", "item.band.")
# Onaylanan satır (ayrı oturum, kanıtıyla) defterden buraya taşınır.
# Blok 212: 11 satır ONAY — DENETIM-TR-ONAY-3-2026-10-09.md §B (Blok 168 §L iOS (1)).
# Değer sabittir: TR değişirse satır yeniden onaysıza girer (B4 ONAYLI DEĞER).
ONAYLI: dict[str, str] = {
    "item.band.owned": "ELİNDE",
    "item.band.level": "SEVİYE",
    "item.band.mastery": "USTALIK",
    "item.band.forged": "REFORGE EDİLDİ",
    "item.band.gilded": "YALDIZLI",
    "koken.band.origin": "KÖKEN",
    "koken.band.earned": "KAZANILDI",
    "koken.band.first10k": "İLK 10.000",
    "item.band.consumed": "REFORGE'DA HARCANIR — YUVA TAŞIMAZ",
    "item.band.consumed.material": "REFORGE'DA TÜKETİLİR — YUVA TAŞIMAZ",  # onay 113 (Blok 462, KARAR 133 d)
    "item.band.equippedDojo": "KUŞANILI · DŌJŌ YUVASI %d",
    "item.band.equippedMarket": "KUŞANILI · MARKET YUVASI %d",
}

ISTISNA = {
    (SAHNE, "MAX"): "kanonik seviye tavanı — aynı rolün TR'si de MAX "
                    "(`kunye.ladder.range.max` · `tier.tut.primal.range`)",
}

BELIRTEC = re.compile(r"%\d+\$d")  # %1$d ≡ %d: konumlu belirteç metin değişikliği değil
KAPI = re.compile(r"(?:AppLocale\.t|SicilMetin\.t)\(\s*\"((?:[^\"\\]|\\.)*)\"")
LITERAL = re.compile(r"\"((?:[^\"\\]|\\.)*)\"")
ARA_DEGER = re.compile(r"\\\((?:[^()]|\([^()]*\))*\)")
HARF = re.compile(r"[A-Za-zÇĞİÖŞÜçğıöşü]")


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", lambda m: " " * len(m.group(0)), s, flags=re.S)
    return "\n".join(
        re.sub(r"(^|[^:\"])//.*$", r"\1", satir) if "//" in satir else satir
        for satir in s.split("\n")
    )


def onizlemesiz(s: str) -> str:
    i = s.find("#Preview")
    return s if i < 0 else s[:i]


def dengeli(s: str, bas: int) -> str:
    """`bas`tan sonraki ilk `{` ya da `(` ile açılan bloğu döndürür; satır
    sonu önce gelirse satırın kalanını."""
    i = bas
    while i < len(s) and s[i] not in "{(\n":
        i += 1
    if i >= len(s) or s[i] == "\n":
        return s[bas:i]
    ac = s[i]
    kapa = "}" if ac == "{" else ")"
    derin = 0
    j = i
    while j < len(s):
        c = s[j]
        if c == "\"":
            j += 1
            while j < len(s) and s[j] != "\"":
                j += 2 if s[j] == "\\" else 1
        elif c == ac:
            derin += 1
        elif c == kapa:
            derin -= 1
            if derin == 0:
                return s[bas:j + 1]
        j += 1
    return s[bas:]


def tablo(dil: str) -> dict[str, dict[str, str]]:
    t: dict[str, dict[str, str]] = {}
    for p in sorted((LOC / f"{dil}.lproj").glob("*.strings")):
        d = {}
        for m in re.finditer(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";',
                             p.read_text(encoding="utf-8"), re.M):
            d[m.group(1)] = m.group(2)
        t[p.stem] = d
    return t


def denetle(kok: Path = KOK) -> tuple[list[str], dict]:
    uyg = kok / "CryptoHighway"
    global LOC
    LOC = uyg / "Localization"
    ihlal: list[str] = []
    olcu = {"govde": 0, "statCell": 0, "bandStatus": 0, "a11y": 0, "anahtar": 0, "literal": 0}

    kaynak: dict[str, str] = {}
    for f in (KOKEN, MUHUR, SAHNE, ZAMAN):
        p = uyg / f
        if not p.exists():
            return [f"🔴 VAKUM: {f} yok — bant ölçülemedi."], olcu
        kaynak[f] = onizlemesiz(yorumsuz(p.read_text(encoding="utf-8")))

    en, tr = tablo("en"), tablo("tr")
    if not en.get("Localizable") or not tr.get("Localizable") or not en.get("Sicil"):
        return ["🔴 VAKUM: Localizable/Sicil tabloları okunamadı."], olcu

    def cozum(anahtar: str, sicil: bool, t):
        return t.get("Sicil" if sicil else "Localizable", {}).get(anahtar)

    govdeler: list[tuple[str, str, str]] = []
    for f, ad, desen in GOVDELER:
        m = desen.search(kaynak[f])
        if not m:
            ihlal.append(f"B7 VAKUM: `{ad}` gövdesi {f} içinde bulunamadı.")
            continue
        govdeler.append((f, ad, dengeli(kaynak[f], m.start())))
    for f, ad, desen in COKLU:
        for m in desen.finditer(kaynak[f]):
            g = dengeli(kaynak[f], m.start())
            if ad == "a11y" and "HUCRE_ETIKETI" not in g:
                continue
            govdeler.append((f, ad, g))
            olcu[ad] += 1
    olcu["govde"] = len(govdeler)

    kullanilan: set[tuple[str, bool]] = set()
    for f, ad, desen, okuyan, cagri in ANAHTAR_GOVDELER:
        m = desen.search(kaynak[f])
        if not m:
            ihlal.append(f"B7 VAKUM: `{ad}` gövdesi {f} içinde bulunamadı.")
            continue
        okuyan_govde = next((g for ff, a, g in govdeler if ff == f and a == okuyan), "")
        if cagri not in okuyan_govde:
            ihlal.append(f"B1 ANAHTAR OKUNMUYOR: `{okuyan}` `{cagri}` çağırmıyor — `{ad}` anahtarları "
                         "banda ulaşmaz.")
            continue
        for lm in LITERAL.finditer(dengeli(kaynak[f], m.start())):
            kullanilan.add((lm.group(1), cagri.startswith("SicilMetin")))
    istisna_goruldu: set[tuple[str, str]] = set()
    for f, ad, g in govdeler:
        anahtar_konum = set()
        for m in KAPI.finditer(g):
            sicil = g[m.start():m.start() + 10].startswith("SicilMetin")
            kullanilan.add((m.group(1), sicil))
            anahtar_konum.add(m.start(1))
        for m in LITERAL.finditer(g):
            if m.start(1) in anahtar_konum:
                continue
            ham = m.group(1)
            if len(HARF.findall(ARA_DEGER.sub("", ham))) < 2:
                continue
            olcu["literal"] += 1
            if (f, ham) in ISTISNA:
                istisna_goruldu.add((f, ham))
                continue
            ihlal.append(f"B1 SABİT DİZE: {f} › {ad} → \"{ham}\" dil kapısından geçmiyor "
                         "(TR ekranda İngilizce basılır).")

    for (anahtar, sicil) in sorted(kullanilan):
        olcu["anahtar"] += 1
        if cozum(anahtar, sicil, en) is None or cozum(anahtar, sicil, tr) is None:
            ihlal.append(f"B2 ANAHTAR YOK: `{anahtar}` EN ya da TR "
                         f"{'Sicil' if sicil else 'Localizable'} tablosunda yok.")

    kul_adlar = {a for a, _ in kullanilan}
    for anahtar, kanon in KANON.items():
        sicil = anahtar.startswith("sicil.")
        if anahtar not in kul_adlar:
            ihlal.append(f"B2 ÖLÜ ANAHTAR: `{anahtar}` (\"{kanon}\") bant gövdelerinde çağrılmıyor "
                         "— bant bütünüyle anahtarlanmadı.")
        e, t = cozum(anahtar, sicil, en), cozum(anahtar, sicil, tr)
        if e != kanon:
            ihlal.append(f"B2 EN KANONİK DEĞİŞTİ: `{anahtar}` EN \"{e}\" ≠ \"{kanon}\".")
        if t is None:
            continue
        if t == e:
            ihlal.append(f"B3 TR ÇEVRİLMEMİŞ: `{anahtar}` TR \"{t}\" = EN.")
        if any(c.islower() for c in re.sub(r"%(?:\d+\$)?(?:ld|lu|@|d|f|s)", "", t)):
            ihlal.append(f"B3 MONO BANT DİLİ: `{anahtar}` TR \"{t}\" küçük harf taşıyor.")
        for kad in KANONIK_AD:
            if kad in (e or "") and kad not in t:
                ihlal.append(f"B3 KANONİK AD ÇEVRİLDİ: `{anahtar}` TR \"{t}\" `{kad}` taşımıyor "
                             "(KARAR 57/58).")

    if not ONAYSIZ.exists():
        ihlal.append(f"B4 DEFTER YOK: {ONAYSIZ.name}.")
        defter: list[str] = []
    else:
        defter = [s.split("#")[0].strip() for s in ONAYSIZ.read_text(encoding="utf-8").splitlines()]
        defter = [s for s in defter if s]
    gorulen: set[str] = set()
    for a in defter:
        if a in gorulen:
            ihlal.append(f"B4 YİNELENEN: `{a}` defterde iki kez.")
        gorulen.add(a)
        e, t = en["Localizable"].get(a), tr["Localizable"].get(a)
        if e is None or t is None:
            ihlal.append(f"B4 DEFTER SATIRI TABLODA YOK: `{a}`.")
        elif e == t:
            ihlal.append(f"B4 DEFTER SATIRI TR = EN: `{a}`.")
    for a in sorted(kul_adlar):
        if a.startswith(YENI_ONEK) and a not in gorulen and a not in ONAYLI:
            ihlal.append(f"B4 ONAYSIZ TR DEFTERDE DEĞİL: `{a}` (KARAR 81: yazan onaylamaz).")
    for a, v in ONAYLI.items():
        if a in gorulen:
            ihlal.append(f"B4 ONAYLI SATIR DEFTERDE KALMIŞ: `{a}`.")
        if BELIRTEC.sub("%d", tr["Localizable"].get(a) or "") != BELIRTEC.sub("%d", v):
            ihlal.append(f"B4 ONAYLI DEĞER DEĞİŞTİ: `{a}` TR «{tr['Localizable'].get(a)}» ≠ onaylı «{v}» "
                         "(yeni metin onaysız deftere girer — KARAR 81).")

    for (f, ham), neden in ISTISNA.items():
        if (f, ham) not in istisna_goruldu:
            ihlal.append(f"B5 İSTİSNA BAYAT: {f} \"{ham}\" bant gövdesinde artık yok — sil ({neden}).")

    z = kaynak[ZAMAN]
    m = re.search(r"enum\s+RelicTime\s*\{", z)
    rt = dengeli(z, m.start()) if m else ""
    sl = re.search(r"func\s+stampLabel\b", rt)
    if not rt or not sl:
        ihlal.append("B7 VAKUM: `RelicTime.stampLabel` bulunamadı.")
    else:
        if "en_US_POSIX" in rt:
            ihlal.append("B6 TARİH DAMGASI: `RelicTime` biçimcisi `en_US_POSIX` — TR'de ay adı İngilizce.")
        if ".buyukHarf(.dil)" not in dengeli(rt, rt.index("{", sl.end())):
            ihlal.append("B6 TARİH DAMGASI: `stampLabel` büyük harfi `.dil` kipinde değil (TR'de i → İ).")

    if olcu["statCell"] < 6 or olcu["bandStatus"] < 3 or olcu["anahtar"] < 14 or olcu["a11y"] < 2:
        ihlal.append(f"B7 VAKUM: statCell {olcu['statCell']} (≥ 6) · bandStatus {olcu['bandStatus']} (≥ 3) "
                     f"· anahtar {olcu['anahtar']} (≥ 14) · a11y {olcu['a11y']} (≥ 2).")
    return ihlal, olcu


def main() -> int:
    ihlal, olcu = denetle()
    if any(s.startswith("🔴 VAKUM") for s in ihlal):
        print(ihlal[0])
        return 2
    print(f"köken bandı: {olcu['govde']} gövde · statCell {olcu['statCell']} · a11y {olcu['a11y']} "
          f"· anahtar {olcu['anahtar']} · harfli literal {olcu['literal']} · istisna {len(ISTISNA)}")
    if ihlal:
        for s in ihlal:
            print("🔴 " + s)
        print(f"🔴 {len(ihlal)} ihlal")
        return 1
    print(f"✅ köken bandı bütünüyle dil kapısında — {olcu['anahtar']} anahtar · {olcu['statCell']} hücre · "
          f"sabit dize 0 · istisna {len(ISTISNA)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
