#!/usr/bin/env python3
"""
RİTÜEL DİLİ NÖBETİ — giriş zincirinin kapı adları (eyebrow) TR'de Türkçe
(KARAR 71, 2026-10-08; `KARAR-NOTU-RITUEL-DILI-2026-10-08.md`)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`ThresholdGate`in 13 kapı adı Swift literaliydi ve `ThresholdEyebrow`
`Text(gate.rawValue)` çiziyordu: TR arayüzde 13 İngilizce cümle ("THE NAME
THEY WILL SAY"), aynı ekranın düzyazısı Türkçe. Dosya yorumu "[K] EN kalır"
diyordu ama o bir mühür değildi (`strings_doctor` muafiyeti yalnız `i18n:[K]`
ve unvan setleri için). İki eski çapa (`auth.create.join` · `auth.start.welcome`)
ZATEN TR'ydi — aynı rol, iki davranış.

═══ BEŞ YASA ════════════════════════════════════════════════════════════════
  R1 · ANAHTAR   — her `ThresholdGate` vakasının `anahtar`ı LİTERAL bir
                   `.strings` anahtarı; join/welcome mevcut çapaları kullanır.
  R2 · ÇİZİM     — `ThresholdEyebrow` `gate.metin`i çizer (`AppLocale.t(anahtar,
                   value: rawValue)`); `Text(gate.rawValue)` yok.
  R3 · TABLO     — 13 anahtar EN ve TR tablosunda; EN = `rawValue`; TR ≠ EN;
                   TR değeri KARAR 71 tablosuyla birebir.
  R4 · MARKA     — TR değerlerinde HIGHWAY / CRYPTOHIGHWAY EN kalır ve ek kesme
                   işaretiyle ("HIGHWAY'E", "CRYPTOHIGHWAY'E"); "anahtar" sözü
                   şifre için kullanılmaz (K3: KEYS eşyası).
  R5 · NOT       — dosyada "[K] EN kalır" yorumu yok (mühür olmayan muafiyet).

═══ VAKUM ÇAPASI ════════════════════════════════════════════════════════════
`ThresholdGate` 13 vaka bulunamazsa ya da `ThresholdEyebrow` gövdesi yoksa
KIRMIZI. Beklenen TR tablosu bu dosyada yazılıdır: karar değişirse önce
`DERSLER.md`, sonra bu tablo.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402

UYG = KOK / "CryptoHighway"
BACKDROP = UYG / "View/Auth/ThresholdBackdrop.swift"
EN = UYG / "Localization/en.lproj/Localizable.strings"
TR = UYG / "Localization/tr.lproj/Localizable.strings"

# KARAR 71 (a) — vaka → (anahtar, EN, TR)
TABLO = {
    "arrive":  ("auth.gate.arrive",   "THE THRESHOLD",             "EŞİK"),
    "ret":     ("auth.gate.ret",      "THE HIGHWAY REMEMBERS YOU", "HIGHWAY SENİ HATIRLIYOR"),
    "join":    ("auth.create.join",   "JOIN THE HIGHWAY",          "HIGHWAY'E KATIL"),
    "proof":   ("auth.gate.proof",    "THE FIRST PROOF",           "İLK KANIT"),
    "name":    ("auth.gate.name",     "THE NAME YOU CARRY",        "TAŞIDIĞIN AD"),
    "handle":  ("auth.gate.handle",   "THE NAME THEY WILL SAY",    "SÖYLEYECEKLERİ AD"),
    "key":     ("auth.gate.key",      "THE KEY IS YOURS ALONE",    "ŞİFRE YALNIZ SENİN"),
    "face":    ("auth.gate.face",     "THE FACE YOU WEAR",         "TAKINDIĞIN YÜZ"),
    "welcome": ("auth.start.welcome", "WELCOME TO CRYPTOHIGHWAY",  "CRYPTOHIGHWAY'E HOŞ GELDİN"),
    "back":    ("auth.gate.back",     "THE ROAD BACK",             "DÖNÜŞ YOLU"),
    "again":   ("auth.gate.again",    "PROVE IT AGAIN",            "BİR DAHA KANITLA"),
    "newKey":  ("auth.gate.newKey",   "A NEW KEY",                 "YENİ BİR ŞİFRE"),
    "open":    ("auth.gate.open",     "THE ROAD IS OPEN",          "YOL AÇIK"),
}


def tablo(p: Path) -> dict[str, str]:
    t: dict[str, str] = {}
    for m in re.finditer(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', p.read_text(encoding="utf-8"), flags=re.M):
        t[m.group(1)] = m.group(2)
    return t


def main() -> int:
    for f in (BACKDROP, EN, TR):
        if not f.exists():
            print(f"🔴 KAYNAK YOK: {f.relative_to(KOK)}")
            return 1
    ham = BACKDROP.read_text(encoding="utf-8")
    kod = yorumsuz(ham)
    hata: list[str] = []

    vakalar = dict(re.findall(r'case\s+(\w+)\s*=\s*"([^"]+)"', kod.split("enum ThresholdGate")[1].split("\n}")[0]))
    if len(vakalar) != 13 or set(vakalar) != set(TABLO):
        print(f"🔴 VAKUM — `ThresholdGate` {len(vakalar)} vaka ({sorted(vakalar)}); 13 beklenir.")
        return 1
    if "struct ThresholdEyebrow" not in kod:
        print("🔴 VAKUM — `ThresholdEyebrow` yok.")
        return 1

    # R1
    for vaka, (anahtar, en_bek, _) in TABLO.items():
        if not re.search(rf'case \.{vaka}:\s*return "{re.escape(anahtar)}"', kod):
            hata.append(f"R1 `.{vaka}` anahtarı literal `{anahtar}` değil")
        if vakalar.get(vaka) != en_bek:
            hata.append(f"R1 `.{vaka}` rawValue «{vakalar.get(vaka)}» ≠ EN «{en_bek}»")
    if not re.search(r"var metin: String \{ AppLocale\.t\(anahtar, value: rawValue\) \}", kod):
        hata.append("R1 `ThresholdGate.metin` = AppLocale.t(anahtar, value: rawValue) değil")

    # R2
    govde = kod.split("struct ThresholdEyebrow")[1]
    if "Text(gate.metin)" not in govde:
        hata.append("R2 `ThresholdEyebrow` `gate.metin` çizmiyor")
    if re.search(r"Text\(gate\.rawValue\)", govde):
        hata.append("R2 `ThresholdEyebrow` hâlâ `Text(gate.rawValue)` (TR'de İngilizce)")

    # R3 + R4
    en, tr = tablo(EN), tablo(TR)
    for vaka, (anahtar, en_bek, tr_bek) in TABLO.items():
        if en.get(anahtar) != en_bek:
            hata.append(f"R3 EN `{anahtar}` «{en.get(anahtar)}» ≠ «{en_bek}»")
        if tr.get(anahtar) != tr_bek:
            hata.append(f"R3 TR `{anahtar}` «{tr.get(anahtar)}» ≠ «{tr_bek}»")
        t = tr.get(anahtar, "")
        if t == en_bek:
            hata.append(f"R3 TR `{anahtar}` EN ile aynı (çevrilmemiş)")
        if re.search(r"\bHIGHWAY[A-ZĞÜŞİÖÇ]", t) or re.search(r"\bCRYPTOHIGHWAY[A-ZĞÜŞİÖÇ]", t):
            hata.append(f"R4 TR `{anahtar}` marka adına kesme işaretsiz ek: «{t}»")
        if "ANAHTAR" in t.upper():
            hata.append(f"R4 TR `{anahtar}` şifre için 'anahtar' (KEYS eşyasıyla çakışır): «{t}»")

    # R5
    if re.search(r"\[K\] EN kalır", ham):
        hata.append("R5 ThresholdBackdrop'ta \"[K] EN kalır\" notu duruyor (mühür olmayan muafiyet)")

    if hata:
        print("🔴 RİTÜEL DİLİ — kapı adları TR'de Türkçe değil ya da tabloyla uyuşmuyor:")
        for h in hata:
            print(f"  ✕ {h}")
        print("\n  Emsal: `ThresholdGate.anahtar` (literal) + `metin` · `ThresholdEyebrow` `Text(gate.metin)` ·"
              " EN = rawValue · TR = KARAR 71 tablosu (marka adı EN + kesme işareti).")
        return 1
    print(f"✅ RİTÜEL DİLİ: {len(TABLO)}/{len(vakalar)} kapı adı anahtarlı · eyebrow `metin` çiziyor · EN = rawValue · TR KARAR 71 tablosuyla birebir ·"
          " marka adı EN + kesme · \"[K] EN kalır\" notu yok")
    return 0


sys.exit(main())
