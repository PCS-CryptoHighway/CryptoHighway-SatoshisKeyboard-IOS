#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
TR SAYI EKİ NÖBETİ — sayıdan sonraki ek sayının OKUNUŞUNA uyar
(iOS Blok 106 · 2026-10-08, orkestra local_1593f526)

═══ NEDEN ═════════════════════════════════════════════════════════════════
TR `daily.claimDay` "GÜN %d'İ AL" eki sabit yazılmıştı: 3 → "GÜN 3'İ AL"
(doğrusu "3'Ü"), 2 → "2'İ" (doğrusu "2'Yİ"). Aynı rolde 20+ TR şablonu var
(Tier %d'ye · Yuva %d'e · %1$d'DE · %d'den · %d'desin · parçanın %d'i …):
hepsi tek bir sayı için doğru, ötekiler için yanlış. Türkçede ek, sayının
okunuşunun son sözcüğüne uyar (ünlü uyumu · kaynaştırma y/s · d→t sertleşmesi).
Kural tek yardımcıda: `CryptoHighway/Utils/TurkceSayiEki.swift`. Şablonlar
değişmez (i18n anahtar ekleme yok); yazılı ek yalnız EK TÜRÜNÜ söyler, biçim
argümana göre yeniden kurulur.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  S1 TABLO — `TurkceSayiEki.swift` + `tr_sayi_eki_probe.swift` swiftc ile
     derlenir ve KOŞAR (≥ 160 iddia, 0 düşen; Blok 117 64 → 86 · Blok 122 → 166): belirtme · yönelme · bulunma ·
     ayrılma · bulunma+sIn · iyelik (kesir yapısı) · iyelik+yönelme · saat ·
     ay+yıl · yüzde · ondalık (virgülden sonrası kendi sayısı) · -ki (uyumsuz) ·
     işaret · EN dokunulmaz · çoğul (stringsdict) yolu.
  S2 ÇAĞRI YOLU — TR değerinde sayı+ek taşıyan her anahtarın Swift çağrısı
     yardımcıdan geçer: `String(format: X.t("anahtar"…` ile atlayan 🔴.
     Biçimleyen her kapı (`AppLocale.t(_:_:)` · `AppLocale.plural` · her
     `*Metin.tf` · argümanlı `*Metin.t(_:_:)`) gövdesinde `TurkceSayiEki.`
     taşır; taşımayan 🔴.
  S3 TANINAN EK — TR şablonlarındaki her sayı+ek yardımcının ayrıştırdığı
     ailelerden: (y)I · (s)I · (s)InA · (y)A · DA · DAn · DAsIn · (n)In; DA ve (n)In
     arkasında -ki (+ lAr).
     Tanınmayan ek yardımcıda dokunulmadan kalır → burada 🔴 (sessiz yanlış yok).
  S4 ARAYÜZSÜZ — `TurkceSayiEki.swift` SwiftUI/UIKit import etmez.
  S5 VAKUM — TR'de ≥ 15 sayı+ekli şablon, ≥ 3 tablo; biçimleyen kapı ≥ 20.
  S6 CANLI ŞABLON (Blok 122) — TR'deki sayı+ekli HER şablon probe'da BİREBİR
     (`bak("<canlı TR değeri>", …)` ya da çoğul yolu `sablon: "<…>"`) ≥ 3
     iddiayla ve ≥ 2 farklı ek biçimiyle sınanır. Yapı benzeri yetmez: canlı
     dize değişirse (yeni sözcük, konum, ek) probe onu artık tanımaz → 🔴.
     `daily.claimDay` Daily Return döngüsünün 28 gününün hepsiyle sınanır.
  S7 ÇAĞRI KAPIDA (Blok 122) — sayı+ekli anahtarın her Swift geçişi bir
     biçim kapısının İLK argümanıdır ve arkasından argüman gelir:
     `AppLocale.t("k", …)` · `AppLocale.plural("k", …)` · `<Ad>Metin.tf("k", …)`.
     Kara liste (S2) yalnız `String(format:` biçimini görür; S7 beyaz listedir
     (`Text("k")`, `NSLocalizedString`, argümansız `t("k")` → ek sabit kalır → 🔴).
     Kapısız geçiş yalnız `KAPI_ISTISNA`da ADIYLA ve gerekçesiyle; istisnanın
     kapısız geçişi kalmazsa istisna bayat → 🔴.

⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: swiftc yoksa ya da dosya bulunamazsa 2 döner.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from cogul_metin import cogul_metinleri  # noqa: E402 — stringsdict girişleri de tablodadır (Blok 156)

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
TR_LPROJ = UYG / "Localization" / "tr.lproj"
YARDIMCI = UYG / "Utils" / "TurkceSayiEki.swift"
APPLOCALE = UYG / "Utils" / "AppLocale.swift"
PROBE = Path(__file__).resolve().parent / "tr_sayi_eki_probe.swift"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

HARF = "A-Za-zÇĞİÖŞÜçğıöşü"
# `%%` kaçışı atlanır; `%n$` konumu, bayraklar, genişlik, uzunluk, dönüşüm.
SPEC = re.compile(r"%%|%(?:\d+\$)?[-+ 0#']*\d*(?:\.\d+)?(?:hh|h|ll|l|q|z|t|j)?[@dDiuUxXoOfFeEgGcCsSpaA]")
STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)
DICT_BICIM = re.compile(r"<key>([^<]+)</key>\s*<dict>\s*<key>NSStringLocalizedFormatKey</key>\s*<string>([^<]*)</string>")
# S7 — kapısız geçişi bilerek taşıyan anahtarlar (gerekçe zorunlu; bayatı 🔴).
KAPI_ISTISNA = {
    "hunt.compass.board": "AvDefteriCekirdegi `PusulaAnahtari.satirlar` yalnız anahtar listesi "
                          "döndürür; listeyi çizen tüketici bugün 0 — doğduğunda `HuntMetin.tf`ten geçer",
}
KAPI = re.compile(r"(?:AppLocale\.(?:t|plural)|[A-Z]\w*Metin\.tf)\($")  # boşluk silinmiş metin: `return` bitişik, \b yok
PROBE_BAK = re.compile(r'(?:\bbak\(|sablon:\s*)"((?:[^"\\]|\\.)*)"')
PROBE_IDDIA = re.compile(r'\bbak\("((?:[^"\\]|\\.)*)",\s*\[[^\]]*\],\s*"((?:[^"\\]|\\.)*)"'
                         r'|\bbakCogul\("(?:[^"\\]|\\.)*",\s*sablon:\s*"((?:[^"\\]|\\.)*)",\s*\[[^\]]*\],\s*"((?:[^"\\]|\\.)*)"')
EK_ISARETI = re.compile(rf"['’]([{HARF}]+)")
EK_AILESI = re.compile(r"^(?:y?[ıiuü]|s[ıiuü]|s?[ıiuü]n[ae]|y?[ae]|[dt][ae]|[dt][ae]n|[dt][ae]s[ıiuü]n|n?[ıiuü]n)(?:k[iı](?:l[ae]r)?)?$")


def tr_kucuk(s: str) -> str:
    return s.replace("I", "ı").replace("İ", "i").lower()


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", lambda m: "\n" * m.group(0).count("\n"), t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def ekler(deger: str) -> list[str]:
    """Şablondaki sayı/metin argümanından hemen sonra kesme + harf ile yazılmış ekler."""
    bulunan = []
    for m in SPEC.finditer(deger):
        if m.group(0) == "%%":
            continue
        e = re.match(rf"['’]([{HARF}]+)", deger[m.end():])
        if e:
            bulunan.append(e.group(1))
    return bulunan


def tr_sablonlari() -> dict[tuple[str, str], list[str]]:
    sonuc: dict[tuple[str, str], list[str]] = {}
    for p in sorted(TR_LPROJ.glob("*.strings")):
        for k, v in STRINGS_SATIR.findall(p.read_text(encoding="utf-8")):
            e = ekler(v)
            if e:
                sonuc[(p.stem, k)] = e
    for p in sorted(TR_LPROJ.glob("*.stringsdict")):
        # Blok 156: jeton (`%2$#@c@`) değişkenin `other` biçimiyle açılır — ek orada.
        for k, v in cogul_metinleri(p).items():
            e = ekler(v)
            if e:
                sonuc[(p.stem, k)] = e
    return sonuc


def swift_dizesi(s: str) -> str:
    """Swift/`.strings` kaçışı: \\" ve \\\\ (ikisinde aynı)."""
    return re.sub(r"\\(.)", r"\1", s)


def tr_degerleri() -> dict[tuple[str, str], str]:
    d: dict[tuple[str, str], str] = {}
    for p in sorted(TR_LPROJ.glob("*.strings")):
        for k, v in STRINGS_SATIR.findall(p.read_text(encoding="utf-8")):
            d[(p.stem, k)] = v
    for p in sorted(TR_LPROJ.glob("*.stringsdict")):
        for k, v in cogul_metinleri(p).items():
            d[(p.stem, k)] = v
    return d


def probe_iddialari() -> dict[str, list[str]]:
    """Probe'daki canlı şablon → beklenen çıktılar (bak + bakCogul)."""
    sonuc: dict[str, list[str]] = {}
    for m in PROBE_IDDIA.finditer(yorumsuz(PROBE.read_text(encoding="utf-8"))):
        sablon, beklenen = (m.group(1), m.group(2)) if m.group(1) is not None else (m.group(3), m.group(4))
        sonuc.setdefault(swift_dizesi(sablon), []).append(swift_dizesi(beklenen))
    return sonuc


def tablo_kos() -> tuple[bool, str]:
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="tr-sayi-eki-") as d:
        cikti = Path(d) / "probe"
        try:
            derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(YARDIMCI), str(PROBE),
                                    "-o", str(cikti)], capture_output=True, text=True, env=env, timeout=240)
        except FileNotFoundError:
            return False, "ÖLÇÜLEMEDİ: xcrun yok"
        if derle.returncode != 0:
            return False, "derlenmedi: " + ((derle.stderr.strip().splitlines() or ["?"])[0])
        kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=60)
    m = re.search(r"IDDIA (\d+) DUSEN (\d+)", kos.stdout)
    if kos.returncode != 0 or not m or m.group(2) != "0" or int(m.group(1)) < 160:
        dusen = [l.strip() for l in kos.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"tablo düştü (çıkış {kos.returncode}): " + ("; ".join(dusen[:4]) or kos.stdout[-200:])
    return True, f"{m.group(1)} iddia"


def kapi_govdeleri() -> list[tuple[str, str]]:
    """Biçimleyen kapılar: (yer, gövde). Argümanlı t/tf ve plural."""
    kapilar = []
    imza = re.compile(r"static func (tf|t|plural)\(_ \w+: String, _ args: CVarArg\.\.\.\) -> String \{")
    for p in sorted(UYG.rglob("*.swift")):
        t = yorumsuz(p.read_text(encoding="utf-8"))
        for m in imza.finditer(t):
            derinlik, i = 1, m.end()
            while i < len(t) and derinlik:
                derinlik += {"{": 1, "}": -1}.get(t[i], 0)
                i += 1
            no = t.count("\n", 0, m.start()) + 1
            kapilar.append((f"{p.relative_to(KOK)}:{no}", t[m.end():i]))
    return kapilar


def main() -> int:
    for p in (PROBE, APPLOCALE):
        if not p.is_file():
            print(f"🔴 TR SAYI EKİ — ÖLÇÜLEMEDİ: {p.relative_to(KOK)} yok")
            return 2
    bulgu: list[str] = []
    yardimci_var = YARDIMCI.is_file()
    if not yardimci_var:
        bulgu.append(f"S1 TABLO: tek yardımcı {YARDIMCI.relative_to(KOK)} yok")

    # S4
    if yardimci_var and re.search(r"^\s*import (SwiftUI|UIKit)\b", yorumsuz(YARDIMCI.read_text(encoding="utf-8")), flags=re.M):
        bulgu.append("S4 `TurkceSayiEki.swift` SwiftUI/UIKit import ediyor — tablo derlenemez")

    # S3 + S5
    sablonlar = tr_sablonlari()
    for (tablo, k), eks in sablonlar.items():
        for e in eks:
            if not EK_AILESI.match(tr_kucuk(e)):
                bulgu.append(f"S3 tanınmayan ek `{e}`: {tablo} · {k}")
    tablolar = {t for t, _ in sablonlar}
    if len(sablonlar) < 15 or len(tablolar) < 3:
        bulgu.append(f"S5 VAKUM: TR sayı+ekli şablon {len(sablonlar)} (< 15) ya da tablo {len(tablolar)} (< 3)")

    # S2 — kapılar
    kapilar = kapi_govdeleri()
    if len(kapilar) < 20:
        bulgu.append(f"S5 VAKUM: biçimleyen kapı {len(kapilar)} (< 20)")
    for yer, govde in kapilar:
        if "TurkceSayiEki." not in govde:
            bulgu.append(f"S2 kapı yardımcıdan geçmiyor: {yer}")

    # S2 — atlayan çağrılar
    swift = {p: yorumsuz(p.read_text(encoding="utf-8")) for p in UYG.rglob("*.swift")}
    anahtarlar = {k for _, k in sablonlar}
    cagri = 0
    for p, t in sorted(swift.items()):
        for k in anahtarlar:
            for m in re.finditer(re.escape(f'"{k}"'), t):
                if re.match(r"\s*:", t[m.end():]):
                    continue  # EN yedek sözlüğü satırı
                cagri += 1
                geri = re.sub(r"\s+", "", t[max(0, m.start() - 160):m.start()])
                if re.search(r"String\(format:[\w.]+\.t\($", geri):
                    no = t.count("\n", 0, m.start()) + 1
                    bulgu.append(f"S2 yardımcıyı atlıyor (`String(format: ….t(\"{k}\")`): {p.relative_to(KOK)}:{no}")

    # S6 — canlı şablon probe'da birebir
    degerler = tr_degerleri()
    iddialar = probe_iddialari()
    # Çoğul girişin ham biçimi (`%2$#@days@`) — probe `bakCogul` onu sınar (Blok 156).
    ham_bicim = {(p.stem, k): v for p in sorted(TR_LPROJ.glob("*.stringsdict"))
                 for k, v in DICT_BICIM.findall(p.read_text(encoding="utf-8"))}
    canli_kapsanan = 0
    for anahtar in sorted(sablonlar):
        canli = swift_dizesi(degerler[anahtar])
        beklenen = iddialar.get(canli, []) or iddialar.get(swift_dizesi(ham_bicim.get(anahtar, "")), [])
        biçimler = {tuple(EK_ISARETI.findall(b)) for b in beklenen}
        en_az = 28 if anahtar[1] == "daily.claimDay" else 3
        if len(beklenen) < en_az or len(biçimler) < 2:
            bulgu.append(f"S6 canlı şablon probe'da birebir sınanmıyor ({len(beklenen)} iddia < {en_az} "
                         f"ya da {len(biçimler)} ek biçimi < 2): {anahtar[0]} · {anahtar[1]} = \"{canli}\"")
        else:
            canli_kapsanan += 1
    if anahtar_gun := degerler.get(("Localizable", "daily.claimDay")):
        gunler = {b for b in iddialar.get(swift_dizesi(anahtar_gun), [])}
        eksik = [g for g in range(1, 29) if not any(re.search(rf"\b{g}['’]", b) for b in gunler)]
        if eksik:
            bulgu.append(f"S6 daily.claimDay döngü günü probe'da yok: {eksik[:8]}")

    # S7 — çağrı kapıda (beyaz liste)
    kapisiz: dict[str, list[str]] = {}
    for p, t in sorted(swift.items()):
        for k in anahtarlar:
            for m in re.finditer(re.escape(f'"{k}"'), t):
                if re.match(r"\s*:", t[m.end():]):
                    continue  # EN yedek sözlüğü satırı
                geri = re.sub(r"\s+", "", t[max(0, m.start() - 160):m.start()])
                ileri = t[m.end():m.end() + 40].lstrip()
                if KAPI.search(geri) and ileri.startswith(","):
                    continue
                no = t.count("\n", 0, m.start()) + 1
                kapisiz.setdefault(k, []).append(f"{p.relative_to(KOK)}:{no}")
    for k, yerler in sorted(kapisiz.items()):
        if k not in KAPI_ISTISNA:
            for y in yerler:
                bulgu.append(f"S7 kapısız geçiş (`AppLocale.t/plural` ya da `*Metin.tf` + argüman değil): {k} · {y}")
    for k in sorted(KAPI_ISTISNA):
        if k not in kapisiz:
            bulgu.append(f"S7 bayat istisna: {k} artık kapısız geçmiyor (ya da yok) — KAPI_ISTISNA'dan sil")

    ok, tablo = tablo_kos() if yardimci_var else (False, "")
    if yardimci_var and not ok:
        bulgu.append(f"S1 TABLO: {tablo}")

    if bulgu:
        print(f"🔴 TR SAYI EKİ: {len(bulgu)} ihlal")
        for b in bulgu:
            print(f"   ✕ {b}")
        return 1
    print(f"✅ TR SAYI EKİ: tablo {tablo} · {len(sablonlar)} TR şablonu ({len(tablolar)} tablo), ek ailesi tanınır · "
          f"{cagri} çağrı yardımcıdan · {len(kapilar)} biçim kapısı `TurkceSayiEki`den geçer · "
          f"canlı şablon {canli_kapsanan}/{len(sablonlar)} probe'da birebir · kapısız 0 "
          f"(istisna {len(KAPI_ISTISNA)}: {', '.join(sorted(KAPI_ISTISNA))})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
