#!/usr/bin/env python3
"""
X394 SÖZ — Onay 293 kalem 3 (2026-11-17, Ajan Z2b · TF 2017 öncesi)

═══ BULGU ════════════════════════════════════════════════════════════════
Son doğrulama 5cedb065 RAPOR-SOZ Y4: sıfır hâlinde iki hap ZeroLaw sözünü
sayılan şeyin adıyla ayraçsız bitiştiriyordu; EN dilbilgisel, TR sözcük
sözcük bozuk: Activity › MARKET OPS «HENÜZ DEĞİL AÇIK» (EN «NOT YET OPEN»)
ve Signal XP hapı «HENÜZ DEĞİL XP» (EN «NOT YET XP»).

═══ YASA ═════════════════════════════════════════════════════════════════
  · Onay 293 kalem 3 (`DENETIM-TR-ONAY-293.md` › Kesin baytlar › Kalem 3,
    KARAR 61 Ölçülen (1) «‹şey› · henüz değil»): ZeroLaw sözü sayılan şeyin
    adı / birimiyle aynı satırdaysa ayraçsız bitişmez; TR'de ad önce, « · »
    (U+00B7), sonra söz; EN kendi dizilişini korur. Sıra TABLODA durur
    (`%@` = `ZeroLaw.notYet`; emsal `market.edge.none` · `keyboardWord`),
    görünüm kodunda dil dalı yok; ZeroLaw sözü tabloya kopyalanmaz.

═══ DENETİMLER ═══════════════════════════════════════════════════════════
  H1 TABLO — `activity.market.openCount.none` EN «%@ OPEN» / TR «AÇIK · %@»,
     `signal.xp.none` EN «%@ XP» / TR «XP · %@»; sayılı etiket
     `activity.market.openCount` EN «OPEN» / TR «AÇIK» değişmez.
  H2 ACTIVITY HAPI — `CryptoMarketActivityCard.openPositionsPill` sıfır dalı
     tek `Text(AppLocale.t("activity.market.openCount.none", ZeroLaw.notYet))`
     ve etiketin satır rolü (`.rdlYazi(.satir)` · `.skTekSatir()` ya da #470'ten beri küçülmeyen `.skSatirSarar()`); hapta
     çıplak `ZeroLaw.notYet` (yanında ayrı ad `Text`i) yok.
  H3 XP HAPI — `SignalStreakBar.xpPill` sıfır dalı
     `AppLocale.t("signal.xp.none", ZeroLaw.notYet)`; `"\\(ZeroLaw.notYet) XP"` yok.
  H4 TARAMA — uygulamanın Swift literallerinde (yorum dışı) `ZeroLaw.notYet`
     bir sözcükle boşlukla bitişmez (`"\\(ZeroLaw.notYet) XP"` ·
     `"AÇIK \\(ZeroLaw.notYet)"`); ayraçlı (« / » · « — » · « · ») kalıplar serbest.

MUTASYON: `x394_soz_mutasyon.py`.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
U = KOK / "CryptoHighway"
LOC = U / "Localization"
KART = U / "NewComponents/Activity/CryptoMarketActivityCard.swift"
SERIT = U / "Components/Signal/SignalStreakBar.swift"
SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)
YORUM = re.compile(r"//.*$", re.M)

TABLO = {
    "activity.market.openCount.none": ("%@ OPEN", "AÇIK · %@"),
    "signal.xp.none": ("%@ XP", "XP · %@"),
    "activity.market.openCount": ("OPEN", "AÇIK"),
}
SOZCUK = r"[^\W\d_]"
BITISIK = re.compile(r'\\\(ZeroLaw\.notYet\) +' + SOZCUK + r'|' + SOZCUK + r' +\\\(ZeroLaw\.notYet\)|\) +\\\(ZeroLaw\.notYet\)')


def tablo(dil):
    p = LOC / f"{dil}.lproj/Localizable.strings"
    return dict(SATIR.findall(p.read_text(encoding="utf-8")))


def govde(metin, imza):
    i = metin.find(imza)
    if i < 0:
        return ""
    j = metin.find("\n    }\n", i)
    return metin[i:j] if j > 0 else ""


def main() -> int:
    kirmizi = []
    en, tr = tablo("en"), tablo("tr")
    for k, (e, t) in TABLO.items():
        if en.get(k) != e or tr.get(k) != t:
            kirmizi.append(f"H1 · {k}: EN \"{en.get(k)}\" / TR \"{tr.get(k)}\" ≠ \"{e}\" / \"{t}\" (Onay 293 kalem 3)")

    hap = YORUM.sub("", govde(KART.read_text(encoding="utf-8") if KART.is_file() else "",
                              "private var openPositionsPill: some View"))
    if not hap:
        kirmizi.append("H2 · `openPositionsPill` bulunamadı")
    else:
        m = re.search(r'Text\(AppLocale\.t\("activity\.market\.openCount\.none",\s*ZeroLaw\.notYet\)\)\s*'
                      r'\.foregroundStyle\(Color\.rdlMetin\.opacity\(0\.5\)\)\s*\.rdlYazi\(\.satir\)\s*\.(?:skTekSatir|skSatirSarar)\(\)', hap)
        if not m:
            kirmizi.append("H2 · Activity hapı sıfır dalı `activity.market.openCount.none` + satır rolüyle basılmıyor")
        cipak = [x for x in re.finditer(r"ZeroLaw\.notYet", hap) if not hap[:x.start()].endswith('"activity.market.openCount.none", ')]
        if cipak:
            kirmizi.append(f"H2 · Activity hapında çıplak `ZeroLaw.notYet` ×{len(cipak)} (ad ayrı `Text`te: «HENÜZ DEĞİL AÇIK»)")

    xp = YORUM.sub("", govde(SERIT.read_text(encoding="utf-8") if SERIT.is_file() else "",
                             "private var xpPill: some View"))
    if not xp:
        kirmizi.append("H3 · `xpPill` bulunamadı")
    elif 'AppLocale.t("signal.xp.none", ZeroLaw.notYet)' not in xp:
        kirmizi.append("H3 · Signal XP hapı sıfır dalı `signal.xp.none` okumuyor («HENÜZ DEĞİL XP»)")

    taranan = 0
    for f in sorted(U.rglob("*.swift")):
        metin = f.read_text(encoding="utf-8")
        if "ZeroLaw.notYet" not in metin:
            continue
        taranan += 1
        for i, satir in enumerate(YORUM.sub("", metin).splitlines(), 1):
            if BITISIK.search(satir):
                kirmizi.append(f"H4 · {f.relative_to(KOK)}:{i} ZeroLaw sözü adla ayraçsız bitişik: {satir.strip()[:90]}")

    if taranan < 5:
        print(f"🔴 VAKUM: `ZeroLaw.notYet` taşıyan dosya {taranan} (≥ 5) — tarama kör")
        return 1
    if kirmizi:
        for s in kirmizi:
            print(f"  · {s}")
        print(f"🔴 X394 SÖZ — {len(kirmizi)} ihlal (Onay 293 kalem 3: ZeroLaw sözü + ad sırası).")
        return 1
    print(f"✅ X394 SÖZ — H1 iki hap anahtarı EN/TR · H2 Activity hapı tek söz · H3 XP hapı tabloda · "
          f"H4 {taranan} dosyada bitişik ZeroLaw sözü 0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
