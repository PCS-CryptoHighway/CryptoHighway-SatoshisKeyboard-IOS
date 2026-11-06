#!/usr/bin/env python3
"""
AYNA 178 NÖBETİ — Server 166'nın tekil/çoğul sözleşmesi iOS'ta (iOS Blok 178
`sk-ios-ayna-178`; Server Blok 166 b8bba9fa; iOS Blok 156 `en_cogul` kuyruğu)

═══ NEDEN ═════════════════════════════════════════════════════════════════
Server 166 sekiz `sk.*` anahtarını i18next v4 çoğuluna çevirdi: çıplak `K`
yok, `K_one` + `K_other` var (EN "1 player today" / "2 players today"; TR
one = other, Türkçede sayıdan sonra ad tekil). Manifest `index.json › i18n.
cogul` = {"grup:K": "pN"} sayıyı söyleyen yer tutucuyu adlar ve iOS karşılığını
yazar: `.strings` K = `_other` (Server tohumu bunu okur), `.stringsdict`
one/other — ayna yazar. Aynı dilimde Sefer'in iki sayaç cümlesi `SEFER_COGUL`
ile `…Bir{En,Tr}` (one) kazandı. iOS'ta bu on cümle `.strings`teki tek biçimle
"1 players today", "1 hours without it" basıyordu (156'nın yazılı `server`
istisnası: Server tekil biçimi taşımıyordu — artık taşıyor).
Aynı dilimde Server Classic `KEYBOARD` cins adını TR'de "Klavye" verdi
(`content-hydrate.ts › CINS_AD`); envanter adı sunucudan okur, ama pozisyon
kartı aynı rolü yerelde `formatItemName("Keyboard", …)` ile kuruyordu.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  C1 ÇOĞUL AYNA — Server `i18n.cogul`taki her `g:K` için EN ve TR
     `Localizable.stringsdict` girişi `sk.g.K`: biçim anahtarı `%{N+1}$#@n@`
     (N = yer tutucu sayısı; sayı sona eklenen Int), `n` one/other = Server
     `K_one`/`K_other` iOS biçimi (konumlu belirteç). `.strings` K = `_other`.
  C2 ÇAĞRI — bu anahtarları okuyan Swift satırı `AppLocale.plural(` (Localizable çoğul yardımcısı) çağırır;
     `String(format: AppLocale.t("sk…` ve `AppLocale.t("sk…", …)` biçimi yok.
  C3 SEFER — Server `SEFER_COGUL` alanlarının iOS anahtarı (`METIN_ESLEME`)
     EN/TR `Sefer.stringsdict`te: one = `…Bir{En,Tr}`, other = taban alan;
     `SeferView` bu anahtarları `SeferMetin.cogul(` ile okur.
  C4 CİNS AD — Swift'te (DEBUG bloğu dışında) `formatItemName("Keyboard"` 0;
     `item.cins.keyboard` EN "Keyboard" · TR = Server `CINS_AD.KEYBOARD.tr`.
  V1 VAKUM — Server çoğul ≥ 8 · Sefer çoğul ≥ 2 · Swift çağrısı ≥ 8.
"""
from __future__ import annotations

import json
import os
import plistlib
import re
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
YEREL = UYG / "Localization"
KOPRU = KOK / "tools" / "ortak" / "sunucu_koprusu.sh"

BELIRTEC = re.compile(r"%%|%(?:(\d+)\$)?(?:[-+0#]*\d*(?:\.\d+)?)(?:hh|h|ll|l|q|z|t|j)?([@dDiuUxXoOfeEgGcCsSp])")
JSON_YT = re.compile(r"\{\{p\d+\}\}")
SEFER_YT = {"{saat}": "%d", "{atilan}": "%d", "{hedef}": "%d"}
SEFER_ESLEME = {"donusAlt": "sefer.returned.body", "kalibrasyonSayac": "sefer.calibration.counter"}


def sunucu() -> Path:
    if KOPRU.is_file():
        r = subprocess.run(["bash", str(KOPRU), "--yol"], capture_output=True, text=True)
        if r.returncode == 0 and r.stdout.strip():
            return Path(r.stdout.strip())
    return KOK.parent / "Server"


def iosa(deger: str, ozgun: list[str]) -> str:
    """Server `{{pN}}` → özgün iOS belirteci (görünüş sırasıyla), `%` → `%%`."""
    v = deger.replace("%", "%%")
    it = iter(ozgun)
    return JSON_YT.sub(lambda _m: next(it), v)


def konumlu(s: str) -> str:
    """Konumsuz belirteçleri sırayla `%i$…` yapar (stringsdict değişkeni içinde
    konumsuz belirteç argüman sırasını kaydırır)."""
    sira = 0

    def cevir(m: re.Match) -> str:
        nonlocal sira
        if m.group(0) == "%%":
            return "%%"
        if m.group(1):
            return m.group(0)
        sira += 1
        return "%" + f"{sira}$" + m.group(0)[1:]

    return BELIRTEC.sub(cevir, s)


def belirtec_say(s: str) -> int:
    return sum(1 for m in BELIRTEC.finditer(s) if m.group(0) != "%%")


def beklenen_giris(one: str, other: str) -> dict:
    n = belirtec_say(other)
    return {"NSStringLocalizedFormatKey": f"%{n + 1}$#@n@",
            "n": {"NSStringFormatSpecTypeKey": "NSStringPluralRuleType",
                  "NSStringFormatValueTypeKey": "d", "one": konumlu(one), "other": konumlu(other)}}


def strings(yol: Path) -> dict[str, str]:
    if not yol.is_file():
        return {}
    return {m.group(1): re.sub(r'\\(["\\])', r"\1", m.group(2)) for m in re.finditer(
        r'^\s*"((?:[^"\\]|\\.)+)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', yol.read_text(encoding="utf-8"), re.M)}


def sd(yol: Path) -> dict:
    if not yol.is_file():
        return {}
    with open(yol, "rb") as f:
        return plistlib.load(f)


def ts_dize(govde: str, alan: str) -> str | None:
    m = re.search(rf"\b{alan}:\s*'((?:[^'\\]|\\.)*)'", govde)
    return m.group(1).replace("\\'", "'") if m else None


def kod_satirlari(yol: Path) -> list[tuple[int, str]]:
    """Yorum ve `#if DEBUG … #endif` dışındaki satırlar."""
    cikti, debug = [], 0
    for no, s in enumerate(yol.read_text(encoding="utf-8", errors="ignore").splitlines(), 1):
        t = s.strip()
        if t.startswith("#if DEBUG"):
            debug += 1
            continue
        if debug and t.startswith("#endif"):
            debug -= 1
            continue
        if debug or t.startswith("//"):
            continue
        cikti.append((no, s.split("//", 1)[0]))
    return cikti


def main() -> int:
    bulgu: list[str] = []
    srv = sunucu()
    man_yol = srv / "src" / "content" / "sk" / "index.json"
    try:
        man = json.loads(man_yol.read_text(encoding="utf-8"))["i18n"]
    except Exception as e:
        print(f"🔴 ayna_178_guard: Server manifesti okunamadı ({e})\n   V1 {man_yol}")
        return 1
    cogul = man.get("cogul") or {}
    yer = man.get("yerTutucu") or {}
    if len(cogul) < 8:
        bulgu.append(f"V1 Server i18n.cogul {len(cogul)} (< 8) — kök Server 166 ⊇ mı? ({srv.name})")

    # C1
    tam_anahtarlar = []
    for dil in ("en", "tr"):
        sdict = sd(YEREL / f"{dil}.lproj" / "Localizable.stringsdict")
        st = strings(YEREL / f"{dil}.lproj" / "Localizable.strings")
        for gk in sorted(cogul):
            g, k = gk.split(":", 1)
            tam = f"sk.{g}.{k}"
            if dil == "en":
                tam_anahtarlar.append(tam)
            try:
                kat = json.loads((srv / "src/content/sk/i18n" / dil / f"{g}.json").read_text(encoding="utf-8"))
            except Exception:
                bulgu.append(f"V1 Server {dil}/{g}.json okunamadı")
                continue
            one, other = kat.get(f"{k}_one"), kat.get(f"{k}_other")
            oz = (yer.get(f"{g}:{k}_other") or {}).get(dil) or []
            if one is None or other is None:
                bulgu.append(f"V1 Server {dil}/{g}.json {k}_one/_other yok")
                continue
            bek = beklenen_giris(iosa(one, oz), iosa(other, oz))
            if sdict.get(tam) != bek:
                bulgu.append(f"C1 {dil} Localizable.stringsdict {tam} ≠ Server çoğulu (beklenen {bek['n']['one']!r} / "
                             f"{bek['n']['other']!r}, bulunan {(sdict.get(tam) or {}).get('n')})")
            if st.get(tam) != iosa(other, oz):
                bulgu.append(f"C1 {dil} Localizable.strings {tam} = {st.get(tam)!r} ≠ Server _other {iosa(other, oz)!r}")

    # C2
    cagri = 0
    for p in sorted(UYG.rglob("*.swift")):
        for no, s in kod_satirlari(p):
            for tam in tam_anahtarlar:
                if f'"{tam}"' not in s:
                    continue
                cagri += 1
                yer_ = f"{p.relative_to(KOK)}:{no}"
                if re.search(r'AppLocale\.t\(\s*"' + re.escape(tam) + '"', s):
                    bulgu.append(f"C2 {yer_} {tam} AppLocale.t ile okunuyor (tekil biçim yok) — AppLocale.plural")
                # Blok 534-d6 S: saf sunum katmanı (`SKDefterSunum.swift`, SwiftUI'siz) sözlüğü parametre alır —
                # `soz.cogul("sk…", sayiMetni, n)`; uygulama sözlüğü `AppLocale.plural($0, $1, $2)`ye bağlıdır
                # (`sk_defter_sunum_534_guard` K (e) çivili). Yalnız o dosyada, yalnız `soz.cogul(`.
                # I-P09b: P09 karnesinin saf katmanı (`SKP09Karnesi.swift` P09-SAF) aynı kalıp; uygulama sözlüğü
                # `AppLocale.plural($0, $1, $2)`ye bağlı (`sk_p09_karne_guard` K çivili).
                # K18: P10 karnesinin saf katmanı (`SKP10Karnesi.swift` P10-SAF) aynı kalıp (`sk_p10_karne_guard` K çivili).
                # I-P11b: P11 karnesinin saf katmanı (`SKP11Karnesi.swift` P11-SAF) aynı kalıp; uygulama sözlüğü
                # `AppLocale.cogul(tablo: nil, …)`ye bağlı (`SKP11KarneSunum.cogulUygulama`).
                # I-P12b: `SKP12KarneSunum` aynı düzen — uygulama sözlüğü `AppLocale.cogul(tablo: nil, …)`ye bağlı (`Sozluk.uygulama`).
                elif p.name in ("SKDefterSunum.swift", "SKP09Karnesi.swift", "SKP10Karnesi.swift", "SKP11Karnesi.swift", "SKP12Karnesi.swift") and re.search(r'\bsoz\.cogul\(\s*"' + re.escape(tam) + '"', s):
                    continue
                # I-P12a-1b: öğretmen cümlesinin `train:` katalog satırı (`SKCumleSatiri`, Server `index.json` `cogul`) —
                # anahtar kümede durur, okuma `katalogdan`da `AppLocale.cogul(tablo: nil, anahtar, args)` (sayı p1'in ham
                # değeri, `metin` ekler). Yalnız SKKarne.swift'in küme satırı ve yalnız o bağ dosyada çiviliyken.
                elif (p.name == "SKKarne.swift" and s.lstrip().startswith("static let cogulKatalog: Set<String> = [")
                      and "if cogulKatalog.contains(anahtar) { return AppLocale.cogul(tablo: nil, anahtar, args) }" in p.read_text(encoding="utf-8")
                      and "return katalog(k, d.map { Self.bicim($0, dil: dil) } + [Int(n)])" in p.read_text(encoding="utf-8")):
                    continue
                elif not re.search(r'AppLocale\.(?:plural|cogul)\(\s*(?:tablo:\s*nil,\s*)?"' + re.escape(tam) + '"', s):
                    bulgu.append(f"C2 {yer_} {tam} AppLocale.plural( çağrısı değil")
    # Dinamik anahtar (ternary) satırları: anahtar değişkeninin okunduğu yer cogul olmalı
    adalet = UYG / "SK" / "Ors" / "SKAdaletKarti.swift"
    if adalet.is_file():
        govde = adalet.read_text(encoding="utf-8")
        if re.search(r"AppLocale\.t\(\s*anahtar\b", govde):
            bulgu.append("C2 SKAdaletKarti.swift dinamik `anahtar` AppLocale.t ile okunuyor — AppLocale.plural")
    if cagri < 8:
        bulgu.append(f"V1 Swift çağrısı {cagri} (< 8)")

    # C3
    try:
        sefer_ts = (srv / "src/features/sefer/sefer.icerik.ts").read_text(encoding="utf-8")
    except Exception:
        sefer_ts = ""
    blok = re.search(r"export const SEFER_COGUL\s*=\s*\{([^}]*)\}", sefer_ts)
    sefer_alanlar = re.findall(r"(\w+):\s*'", blok.group(1)) if blok else []
    if len(sefer_alanlar) < 2:
        bulgu.append(f"V1 Server SEFER_COGUL {len(sefer_alanlar)} alan (< 2)")
    for dil, son in (("en", "En"), ("tr", "Tr")):
        sdict = sd(YEREL / f"{dil}.lproj" / "Sefer.stringsdict")
        for alan in sefer_alanlar:
            anahtar = SEFER_ESLEME.get(alan)
            if not anahtar:
                bulgu.append(f"C3 SEFER_COGUL.{alan} iOS anahtarına eşlenmemiş")
                continue
            one, other = ts_dize(sefer_ts, f"{alan}Bir{son}"), ts_dize(sefer_ts, f"{alan}{son}")
            if one is None or other is None:
                bulgu.append(f"V1 Server {alan}Bir{son}/{alan}{son} okunamadı")
                continue
            for a, b in SEFER_YT.items():
                one, other = one.replace(a, b), other.replace(a, b)
            bek = beklenen_giris(one, other)
            if sdict.get(anahtar) != bek:
                bulgu.append(f"C3 {dil} Sefer.stringsdict {anahtar} ≠ Server çoğulu (beklenen {bek['n']['one']!r})")
    sefer_view = UYG / "Components" / "Sefer" / "SeferView.swift"
    sv = "\n".join(s for _, s in kod_satirlari(sefer_view)) if sefer_view.is_file() else ""
    for anahtar in SEFER_ESLEME.values():
        if f'"{anahtar}"' in sv and not re.search(r'SeferMetin\.cogul\(\s*"' + re.escape(anahtar), sv):
            bulgu.append(f"C3 SeferView {anahtar} SeferMetin.cogul( ile okunmuyor")

    # C4
    for p in sorted(UYG.rglob("*.swift")):
        for no, s in kod_satirlari(p):
            if 'formatItemName("Keyboard"' in s:
                bulgu.append(f"C4 {p.relative_to(KOK)}:{no} formatItemName(\"Keyboard\" — cins adı yerel EN (Server CINS_AD)")
    try:
        hyd = (srv / "src/core/i18n/content-hydrate.ts").read_text(encoding="utf-8")
        m = re.search(r"KEYBOARD:\s*\{\s*tr:\s*'([^']+)'", hyd)
        server_tr = m.group(1) if m else None
    except Exception:
        server_tr = None
    if not server_tr:
        bulgu.append("V1 Server CINS_AD.KEYBOARD.tr okunamadı")
    en_l = strings(YEREL / "en.lproj" / "Localizable.strings")
    tr_l = strings(YEREL / "tr.lproj" / "Localizable.strings")
    if en_l.get("item.cins.keyboard") != "Keyboard":
        bulgu.append(f"C4 EN item.cins.keyboard = {en_l.get('item.cins.keyboard')!r} (beklenen Keyboard)")
    if server_tr and tr_l.get("item.cins.keyboard") != server_tr:
        bulgu.append(f"C4 TR item.cins.keyboard = {tr_l.get('item.cins.keyboard')!r} ≠ Server CINS_AD {server_tr!r}")

    if bulgu:
        ozet = " · ".join(sorted({b.split()[0] for b in bulgu}))
        print(f"🔴 ayna_178_guard: {len(bulgu)} yer (Server 166 çoğul · Sefer çoğul · cins ad) [{ozet}] · kök {srv.name}")
        for b in bulgu:
            print("   " + b)
        return 1
    print(f"✅ ayna_178_guard: Server çoğulu {len(cogul)} anahtar EN+TR stringsdict · Swift çağrısı {cagri} cogul · "
          f"Sefer çoğulu {len(sefer_alanlar)} · cins ad Klavye = Server · kök {srv.name}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
