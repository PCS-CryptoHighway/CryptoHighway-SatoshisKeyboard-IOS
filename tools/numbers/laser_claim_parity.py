#!/usr/bin/env python3
"""
LAZER HASAT PARİTESİ — ekran, sunucunun beklediği süreyi söyler
(2026-08-21, envanter [157])

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`lfa.laser.harvestEmpty` şunu diyordu:
    "No yield yet — **it takes 1+ hour** since your last claim."
Sunucu (`v3-tycoon/tycoon.service.ts`) ise:
    if (offlineHours < 0.01) return { claimed: false … }
0,01 saat = **36 saniye**. Yani oyuncu bir dakika sonra toplayabilecekken
ekran ona "bir saat bekle" diyordu — kimsenin ölçmediği bir bekletme.

⚠ MEKANİZMA GERÇEK VE DOĞRU ANLATILIYORDU: `MAX_OFFLINE_HOURS = 12` ve
metin "12 hours" diyor — bu yarı DOĞRUYDU ve dokunulmadı. Envanterin
"pasif gelir dili ihlali" gerekçesi de tek başına yetmezdi: laser
GERÇEKTEN oyuncu yokken doluyor. Değişen şey ÇERÇEVE oldu — "bedava gelir"
değil, "SENİN kurduğun şeyin çalışması" (Aşama-5: bedeli satıyoruz,
zahmetsizliği değil).

⚖ "Yield" kelimesi `yieldTitle`/`claim`/`claimSentence`te KALDI ve bu bir
kapsam kararıdır, yarım iş değil: oradaki kullanım bir ÇIKTININ ADI'dır ve
zahmetsizlik İMA ETMEZ. Yasak olan vaat diliydi ("keeps burning while
you're away", "yield accrued") ve o kaldırıldı.

═══ TAVAN DTO YOLUNA TAŞINDI (iOS Blok 348 eki · onay 52 D-4 · KARAR 109/112) ═══
Eski 2. yasa "blurb sunucunun 12'sini yazıyor mu" diye bakıyordu: sayı metne
GÖMÜLÜYDÜ, nöbet yalnız eşitliği ölçüyordu (Server değişirse metin bayatlar,
nöbet kırmızı olur ama ekran o güne dek yanlış sayı basardı). Gösterilen sayı
motorun sayısıdır (KARAR 109): tavan artık önizleme DTO'sunun `maxHours`undan
gelir. Yasa gevşemedi, yer değiştirdi:
  T1 SAYISIZ    `lfa.laser.blurb` + `lfa.laser.harvestBody` (DTO okunamazken
                çizilen varyant) ve bütün `lfa.laser.*` değerleri Server
                tavanını rakamla yazmaz; varyantlarda hiç rakam yok.
  T2 JETON      stringsdict `lfa.laser.blurb.tavan` + `lfa.laser.status.capped`
                (EN+TR) `%#@hours@` jetonu taşır, biçimde rakam yok, `d` tipi;
                EN one/other `%d hour`/`%d hours`.
  T3 ROL        `blurb.tavan` = sayısız blurb'ün aynı cümlesi + tavan yan
                cümlesi (EN ". It holds up to %#@hours@" · TR ". En fazla
                %#@hours@ tutar"); kalan bayt aynı.
  T4 YOL        `LFALaserView` tavanı önizlemeden (`tavanSaat`) çoğulla basar,
                yoksa sayısız blurb; mühürlü `PassiveHarvestSheet` aynı kural
                (`maxHours` → `status.capped`, yoksa `harvestBody`).
  T5 CLAIM FİİLİ (onay 53 §B-1 · KARAR 57 K1 · 113 b) TR'de lazerin claim
                eylemi tek söz «topla» (`claim` · `claimSentence` · `status.ready`
                · `harvestEmpty`): `lfa.laser.*` TR değerlerinde (tablo +
                stringsdict biçimi) ayrı sözcük «al» / «almak» 0; hero cümlesi
                (`blurb` + `blurb.tavan`) «topla» taşır. «alan» gibi başka
                sözcük serbest. EN "take it" EN'in işi (değişmez).
  Server `MAX_OFFLINE_HOURS` okunmazsa VAKUM (ölçülemedi).

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import plistlib
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS_KOK = Path(__file__).resolve().parents[2]
EN = IOS_KOK / "CryptoHighway" / "Localization" / "en.lproj" / "Localizable.strings"
TR = IOS_KOK / "CryptoHighway" / "Localization" / "tr.lproj" / "Localizable.strings"

SUNUCU_ADAYLARI = [
    *ortak_adaylar("kardes", "kok"),
]
SERVIS_REL = Path("src/features/v3-tycoon/tycoon.service.ts")
EKRAN = IOS_KOK / "CryptoHighway" / "View" / "Main" / "Game" / "LFALaserView.swift"
SHEET = IOS_KOK / "CryptoHighway" / "View" / "Main" / "Game" / "PassiveHarvestSheet.swift"
SD = {d: IOS_KOK / "CryptoHighway" / "Localization" / f"{d}.lproj" / "Localizable.stringsdict" for d in ("en", "tr")}
# T3: sayısız cümle → tavanlı cümle (yalnız tavan yan cümlesi eklenir)
TAVAN_YAN = {"en": ". It holds up to %#@hours@ — ", "tr": ". En fazla %#@hours@ tutar — "}
# T5: TR claim fiili «topla»; ayrı sözcük «al» / «almak» claim rolünde 0 (onay 53 §B-1).
CLAIM_AL = re.compile(r"(?i)(?<!\w)al(?:mak)?(?!\w)")
CLAIM_TOPLA = re.compile(r"(?<!\w)topla(?!\w)")


def yorumsuz_swift(metin: str) -> str:
    metin = re.sub(r"/\*.*?\*/", "", metin, flags=re.S)
    return "\n".join(re.sub(r"//.*$", "", s) for s in metin.splitlines())


def dize(dosya: Path, anahtar: str) -> str | None:
    d = re.compile(r'^"' + re.escape(anahtar) + r'" = "((?:[^"\\]|\\.)*)";$', re.M)
    m = d.search(dosya.read_text(encoding="utf-8"))
    return m.group(1) if m else None


def main() -> int:
    for y in (EN, TR):
        if not y.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {y.name} yok — 'bakamadım' ile 'temiz' aynı değildir.")
            return 1
    sunucu = next((a for a in SUNUCU_ADAYLARI if (a / SERVIS_REL).exists()), None)
    if sunucu is None:
        print("🔴 ÖLÇÜLEMEDİ: `tycoon.service.ts` bulunamadı — parite denetlenemez.")
        return 1

    srv = (sunucu / SERVIS_REL).read_text(encoding="utf-8")
    ihlaller: list[str] = []

    # ── 🔴 VAKUM: sunucu sabitleri gerçekten okundu mu?
    m_saat = re.search(r"MAX_OFFLINE_HOURS\s*=\s*(\d+)", srv)
    m_esik = re.search(r"offlineHours\s*<\s*([\d.]+)", srv)
    if not m_saat or not m_esik:
        print("🔴 VAKUM: sunucuda `MAX_OFFLINE_HOURS` / eşik bulunamadı — denetim anlamsız.")
        return 1
    tavan_saat = int(m_saat.group(1))
    esik_saat = float(m_esik.group(1))
    esik_dakika = esik_saat * 60

    en_bos = dize(EN, "lfa.laser.harvestEmpty")
    en_blurb = dize(EN, "lfa.laser.blurb")
    tr_bos = dize(TR, "lfa.laser.harvestEmpty")
    if en_bos is None or en_blurb is None or tr_bos is None:
        print("🔴 VAKUM: laser anahtarları bulunamadı.")
        return 1

    # ── 1. EŞİK PARİTESİ: ekran, kodun beklediğinden fazlasını isteyemez
    if re.search(r"\b1\+?\s*hour", en_bos, re.I):
        ihlaller.append(
            f"`lfa.laser.harvestEmpty` '1+ hour' diyor — sunucu eşiği {esik_saat} saat "
            f"(~{esik_dakika:.0f} dakika). Ekran oyuncuyu boşuna bekletiyor."
        )
    # ⚠ EN ve TR AYRI AYRI denetlenir. İlk yazımda ikisi birleştirilip
    # aranıyordu (`en_bos + tr_bos`) ve mutasyon turu bunun ikizi
    # MASKELEDİĞİNİ gösterdi: EN'den "minute" düşünce TR'deki "dakika"
    # kuralı geçiriyordu. Birleştirilmiş arama, iki dilden birinin sessizce
    # bozulmasına izin verir.
    if esik_dakika <= 5:
        if not re.search(r"minute", en_bos, re.I):
            ihlaller.append(
                f"EN: sunucu eşiği ~{esik_dakika:.0f} dakika ama metin dakika ölçeğinden "
                "söz etmiyor — oyuncu ne kadar bekleyeceğini bilmiyor."
            )
        if not re.search(r"dakika", tr_bos, re.I):
            ihlaller.append(f"TR: aynı eksik — dakika ölçeği yok (ikiz açık).")

    # ── 2. TAVAN DTO'DAN (T1–T4; KARAR 109 · 112)
    sd_bicim: dict[str, str] = {}
    for dil, tablo in (("en", EN), ("tr", TR)):
        metin = tablo.read_text(encoding="utf-8")
        for k in ("lfa.laser.blurb", "lfa.laser.harvestBody"):
            v = dize(tablo, k) or ""
            if re.search(r"\d", v):
                ihlaller.append(f"T1 {dil} `{k}` «{v}» rakam taşıyor — sayısız varyant olmalı, tavan DTO'dan")
        for m in re.finditer(r'^"(lfa\.laser\.[\w.]+)" = "((?:[^"\\]|\\.)*)";$', metin, re.M):
            if re.search(r"(?<!\d)" + str(tavan_saat) + r"(?!\d)", m.group(2)):
                ihlaller.append(f"T1 {dil} `{m.group(1)}` Server tavanını ({tavan_saat}) metne gömüyor")
        try:
            sd = plistlib.loads(SD[dil].read_bytes())
        except (OSError, plistlib.InvalidFileException):
            print(f"🔴 ÖLÇÜLEMEDİ: {SD[dil].name} ({dil}) okunamadı.")
            return 1
        for k in ("lfa.laser.blurb.tavan", "lfa.laser.status.capped"):
            g = sd.get(k)
            if not isinstance(g, dict) or not isinstance(g.get("hours"), dict):
                ihlaller.append(f"T2 {dil} stringsdict `{k}` yok ya da `hours` değişkeni yok")
                continue
            bicim, h = g.get("NSStringLocalizedFormatKey", ""), g["hours"]
            if "%#@hours@" not in bicim or re.search(r"\d", bicim):
                ihlaller.append(f"T2 {dil} `{k}` biçimi «{bicim}» jetonsuz ya da rakamlı")
            if h.get("NSStringFormatValueTypeKey") != "d" or "%d" not in (h.get("other") or ""):
                ihlaller.append(f"T2 {dil} `{k}` çoğul `other` «{h.get('other')}» `%d` değil")
            if dil == "en" and (h.get("one"), h.get("other")) != ("%d hour", "%d hours"):
                ihlaller.append(f"T2 en `{k}` one/other «{h.get('one')}»/«{h.get('other')}»")
            sd_bicim[f"{dil}:{k}"] = bicim
        blurb = dize(tablo, "lfa.laser.blurb") or ""
        bek = blurb.replace(" — ", TAVAN_YAN[dil], 1) if blurb.count(" — ") == 1 else None
        if bek is None or sd_bicim.get(f"{dil}:lfa.laser.blurb.tavan") != bek:
            ihlaller.append(f"T3 {dil} `blurb.tavan` «{sd_bicim.get(f'{dil}:lfa.laser.blurb.tavan')}» ≠ "
                            f"sayısız blurb + tavan yan cümlesi «{bek}»")
    # ── T5 · TR claim fiili tek söz «topla»
    tr_laser = {m.group(1): m.group(2) for m in re.finditer(
        r'^"(lfa\.laser\.[\w.]+)" = "((?:[^"\\]|\\.)*)";$', TR.read_text(encoding="utf-8"), re.M)}
    tr_laser.update({f"{k} (stringsdict)": v for k, v in sd_bicim.items() if k.startswith("tr:")})
    if len(tr_laser) < 10 or "tr:lfa.laser.blurb.tavan" not in sd_bicim:
        print(f"🔴 VAKUM: T5 TR `lfa.laser.*` {len(tr_laser)} değer (< 10) ya da blurb.tavan okunmadı.")
        return 1
    for k, v in sorted(tr_laser.items()):
        if CLAIM_AL.search(v):
            ihlaller.append(f"T5 tr `{k}` «{v}» claim fiili «al» — lazerin claim fiili «topla» (KARAR 57 K1 · 113 b)")
    for k, v in (("lfa.laser.blurb", tr_laser.get("lfa.laser.blurb", "")),
                 ("lfa.laser.blurb.tavan", sd_bicim.get("tr:lfa.laser.blurb.tavan", ""))):
        if not CLAIM_TOPLA.search(v):
            ihlaller.append(f"T5 tr `{k}` «{v}» hero cümlesi claim fiilini («topla») taşımıyor")

    for ad, yol, desenler in (
        ("LFALaserView", EKRAN, (r'AppLocale\.plural\(\s*"lfa\.laser\.blurb\.tavan"\s*,\s*Int\(',
                                 r"if let tavan = gorunum\.tavanSaat", r'AppLocale\.t\(\s*"lfa\.laser\.blurb"\s*\)')),
        ("PassiveHarvestSheet", SHEET, (r'AppLocale\.plural\(\s*"lfa\.laser\.status\.capped"\s*,\s*Int\(\s*o\.maxHours',
                                         r"case \.okundu\(let o\) = tycoonVM\.onizleme",
                                         r'AppLocale\.t\(\s*"lfa\.laser\.harvestBody"\s*\)')),
    ):
        if not yol.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {yol.name} yok.")
            return 1
        kod = yorumsuz_swift(yol.read_text(encoding="utf-8"))
        for d in desenler:
            if not re.search(d, kod):
                ihlaller.append(f"T4 {ad}: `{d}` yok — tavan DTO yolundan basılmıyor")
        if re.search(r'LocalizedStringKey\(\s*"lfa\.laser\.(blurb|harvestBody)"', kod):
            ihlaller.append(f"T4 {ad}: sayısız varyant DTO dalı olmadan çiziliyor")

    # ── 3. ZAHMETSİZLİK DİLİ (§4.5: 'zahmetsizlik ima eden her cümle ihlaldir')
    YASAK = [
        (r"keeps burning while you'?re away", "eski pasif-gelir vaadi geri geldi"),
        (r"yield accrued", "'yield accrued' — finansal pasif gelir dili"),
        (r"passive income", "'passive income' doğrudan zahmetsizlik vaadi"),
        (r"free\s+(gold|p1x|money)", "'bedava' vaadi"),
        (r"while you sleep|uyurken", "'sen uyurken' — klasik idle vaadi"),
    ]
    tum_metin = " ".join(
        (dize(EN, k) or "") + " " + (dize(TR, k) or "")
        for k in ("lfa.laser.blurb", "lfa.laser.harvestBody", "lfa.laser.status.none",
                  "lfa.laser.status.ready", "lfa.laser.harvestEmpty")
    )
    tum_metin += " " + " ".join(sd_bicim.values())
    for desen, aciklama in YASAK:
        if re.search(desen, tum_metin, re.I):
            ihlaller.append(f"Laser metninde zahmetsizlik dili: {aciklama}")

    # Dedektör kör mü? Bilinen-kötü cümle YAKALANMALI.
    if not any(re.search(d, "The laser keeps burning while you're away.", re.I) for d, _ in YASAK):
        print("🔴 DEDEKTÖR KÖR: bilinen-kötü cümle yakalanmıyor.")
        return 1

    if ihlaller:
        print(f"🔴 LAZER HASAT PARİTE İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ LAZER HASAT PARİTESİ TAM")
    print(f"   · eşik: sunucu {esik_saat} sa (~{esik_dakika:.0f} dk) ↔ metin dakika ölçeğinde")
    print(f"   · tavan: sunucu {tavan_saat} sa ↔ metne gömülü değil, DTO `maxHours` → stringsdict (blurb + capped, EN+TR); okunamazken sayısız varyant")
    print("   · TR claim fiili tek söz «topla» (hero blurb + blurb.tavan; `lfa.laser.*` TR'de «al» 0)")
    print("   · zahmetsizlik dili yok — çerçeve 'senin kurduğun şey çalışıyor'")
    return 0


if __name__ == "__main__":
    sys.exit(main())
