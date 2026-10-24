#!/usr/bin/env python3
"""AYNA DALGASI 437 NÖBETİ — iOS Blok 437-I (Server sk 5453afec: 410c · 436-S · 426 · 425a)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Server dört dilimi indirdi; istemci bu baytları taşımıyordu. Kural: istemci
 Server baytını KOPYALAR, yeniden yazmaz (KARAR 81 c). Bu nöbet her dilimin
 aynasını ve defterini tek yerde ölçer.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  S1 SEFER KURALI — `SeferGonderimKapisi.nesneRetAnahtari` Server
     `sefer.hesap.ts#seferNesneRedi`in aynası: para birimi listesi Server
     `PARA_BIRIMI_ITEM_KODLARI` ile BİREBİR; para birimi ya da `consumable` →
     `sefer.reject.spent`, oyunsuz → `sefer.reject.notGear`; aday listesi
     (`adayGosterilir`) ikisini GÖSTERMEZ (KARAR 125 d).
  S2 SEFER RET KODLARI — Server `sefer.service.ts`in `SEFER_TUKETILIR` ·
     `SEFER_TECHIZAT_DEGIL` kodları `SeferViewModel.gonderHatasi`nda adıyla eşlenir.
  S3 SEFER BAYTI — iki anahtar EN + TR canlı tabloda, `.pending` ikizlerinde
     (EN ayrıca `SeferMetin.enYedek`te) Server `SEFER_METINLERI` baytıyla eşit.
  D1 DEFTER — Server ikizi olan satırlar `ayna437_onayli.txt`de (onay · sha TR ·
     sha EN); canlı bayt sha'yla eşit. Ters kural: satır onaysız deftere dönerse
     ya da onaylıdan düşerse 🔴.
Server kökü `tools/ortak/sunucu_kok` (tek kapı); çözülemezse ÖLÇÜLEMEDİ (2).
"""
from __future__ import annotations

import hashlib
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
LOC = UYG / "Localization"
CEKIRDEK = UYG / "Components" / "LFAGame" / "Sefer" / "SeferCekirdegi.swift"
VM = UYG / "ViewModel" / "SeferViewModel.swift"
METIN = UYG / "Components" / "Sefer" / "SeferMetin.swift"
PAKET = KOK / "ContentPacks" / "sefer"
ONAYLI = KOK / "tools" / "i18n" / "ayna437_onayli.txt"
ONAYSIZ = KOK / "tools" / "i18n" / "ayna437_onaysiz_tr.txt"

SRV_HESAP = "src/features/sefer/sefer.hesap.ts"
SRV_SERVIS = "src/features/sefer/sefer.service.ts"
SRV_ICERIK = "src/features/sefer/sefer.icerik.ts"
SRV_PARA = "src/features/sk-cekirdek/para.rules.ts"

SEFER_TABLO = {
    "en": (LOC / "en.lproj" / "Sefer.strings", PAKET / "Sefer.en.strings.pending"),
    "tr": (LOC / "tr.lproj" / "Sefer.strings", PAKET / "Sefer.tr.strings.pending"),
}
# Server kodu → (iOS anahtarı, Server SEFER_METINLERI alan kökü).
SEFER_RET = {
    "SEFER_TUKETILIR": ("sefer.reject.spent", "tuketilirRet"),
    "SEFER_TECHIZAT_DEGIL": ("sefer.reject.notGear", "techizatDegilRet"),
}

SATIR = re.compile(r'^\s*(?:/\*[^*]*\*/\s*)?"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)


def coz(s: str) -> str:
    return re.sub(r"\\(.)", lambda m: {"n": "\n", "t": "\t"}.get(m.group(1), m.group(1)), s)


def tablo(p: Path) -> dict[str, str]:
    return {coz(m.group(1)): coz(m.group(2)) for m in SATIR.finditer(p.read_text(encoding="utf-8"))} if p.is_file() else {}


def sha(s: str) -> str:
    return hashlib.sha256(s.encode("utf-8")).hexdigest()[:12]


def ts_dize(ts: str, alan: str) -> str | None:
    m = re.search(r"^\s*" + re.escape(alan) + r":\s*'((?:[^'\\]|\\.)*)'", ts, re.M)
    return coz(m.group(1)) if m else None


def defter(p: Path) -> list[list[str]]:
    if not p.is_file():
        return []
    return [s.split("\t") for s in p.read_text(encoding="utf-8").splitlines() if s.strip() and not s.startswith("#")]


def yorumsuz(sw: str) -> str:
    sw = re.sub(r"/\*.*?\*/", "", sw, flags=re.S)
    return re.sub(r"//[^\n]*", "", sw)


def main() -> int:
    ihlal: list[str] = []
    sunucu = ortak_kok("ev")
    try:
        hesap = (sunucu / SRV_HESAP).read_text(encoding="utf-8")
        servis = (sunucu / SRV_SERVIS).read_text(encoding="utf-8")
        icerik = (sunucu / SRV_ICERIK).read_text(encoding="utf-8")
        para = (sunucu / SRV_PARA).read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 ÖLÇÜLEMEDİ: Server dosyası okunamadı ({sunucu.name}): {e}")
        return 2

    # ── S1 · çekirdek kural ────────────────────────────────────────────────
    m = re.search(r"PARA_BIRIMI_ITEM_KODLARI\s*=\s*\[([^\]]*)\]", para)
    srv_para = re.findall(r"'(\w+)'", m.group(1)) if m else []
    if not srv_para:
        ihlal.append("S1 · Server PARA_BIRIMI_ITEM_KODLARI okunamadı (vakum)")
    for kod in SEFER_RET:
        if f"'{kod}'" not in hesap:
            ihlal.append(f"S1 · Server seferNesneRedi kodu yok: {kod} (Server değişti — ayna yeniden ölçülmeli)")
    cek = yorumsuz(CEKIRDEK.read_text(encoding="utf-8")) if CEKIRDEK.is_file() else ""
    m = re.search(r"static let paraBirimiKodlari\s*(?::\s*[^=]+)?=\s*\[([^\]]*)\]", cek)
    ios_para = re.findall(r'"(\w+)"', m.group(1)) if m else []
    if ios_para != srv_para:
        ihlal.append(f"S1 · iOS paraBirimiKodlari {ios_para} ≠ Server {srv_para}")
    f = re.search(r"static func nesneRetAnahtari\(itemCode: String\?, consumable: Bool, gameId: String\?\)"
                  r"\s*->\s*String\?\s*\{(.*?)\n    \}", cek, re.S)
    if not f:
        ihlal.append("S1 · SeferGonderimKapisi.nesneRetAnahtari(itemCode:consumable:gameId:) yok")
    else:
        g = f.group(1)
        i_spent, i_gear = g.find('"sefer.reject.spent"'), g.find('"sefer.reject.notGear"')
        if i_spent < 0 or i_gear < 0 or i_spent > i_gear:
            ihlal.append("S1 · nesneRetAnahtari sırası Server'la aynı değil (önce tüketilir, sonra teçhizat değil)")
        if not re.search(r'paraBirimiKodlari\.contains\(\w+\)[^\n{]*\{\s*return "sefer\.reject\.spent"', g):
            ihlal.append("S1 · para birimi kolu sefer.reject.spent döndürmüyor")
        if not re.search(r'(?:if|\|\|)\s*consumable\b[^\n{]*\{\s*return "sefer\.reject\.spent"', g):
            ihlal.append("S1 · consumable kolu sefer.reject.spent döndürmüyor")
        if not re.search(r"gameId\s*==\s*nil|gameId\?\.isEmpty|guard let \w+ = gameId", g):
            ihlal.append("S1 · teçhizat kolu oyunsuz eşyayı (gameId nil) sormuyor")
    if not re.search(r"static func adayGosterilir\(itemCode: String\?, consumable: Bool, gameId: String\?\)"
                     r"\s*->\s*Bool\s*\{\s*nesneRetAnahtari\(itemCode: itemCode, consumable: consumable, gameId: gameId\)"
                     r"\s*==\s*nil\s*\}", cek):
        ihlal.append("S1 · adayGosterilir aday listesini nesneRetAnahtari == nil ile süzmüyor (KARAR 125 d)")

    # ── S2 · VM ret kodları ────────────────────────────────────────────────
    vm = yorumsuz(VM.read_text(encoding="utf-8")) if VM.is_file() else ""
    gh = re.search(r"static func gonderHatasi\(_ error: Error\) -> String \{(.*?)\n    \}", vm, re.S)
    if not gh:
        ihlal.append("S2 · SeferViewModel.gonderHatasi yok")
    if not re.search(r"func gonder\(userItemId:.*?self\.hataMesaji = Self\.gonderHatasi\(error\)", vm, re.S):
        ihlal.append("S2 · gonder() hatayı gonderHatasi'ndan geçirmiyor")
    for kod, (anahtar, _) in SEFER_RET.items():
        if f"'{kod}')" not in servis:
            ihlal.append(f"S2 · Server sefer.service.ts {kod} fırlatmıyor (vakum)")
        if gh and not re.search(r'"' + kod + r'"\)\s*:\s*return SeferMetin\.t\("' + re.escape(anahtar) + r'"\)', gh.group(1)):
            ihlal.append(f"S2 · gonderHatasi {kod} → {anahtar} eşlemesi yok")

    # ── S3 · baytlar ───────────────────────────────────────────────────────
    yedek = METIN.read_text(encoding="utf-8") if METIN.is_file() else ""
    for kod, (anahtar, kok) in SEFER_RET.items():
        for dil, (canli, bek) in SEFER_TABLO.items():
            srv = ts_dize(icerik, kok + dil.capitalize())
            if srv is None:
                ihlal.append(f"S3 · Server SEFER_METINLERI.{kok}{dil.capitalize()} yok (vakum)")
                continue
            for p in (canli, bek):
                v = tablo(p).get(anahtar)
                if v != srv:
                    ihlal.append(f"S3 · {p.relative_to(KOK)} {anahtar} = {v!r} ≠ Server {srv!r}")
            if dil == "en" and f'"{anahtar}": "{srv}",' not in yedek:
                ihlal.append(f"S3 · SeferMetin.enYedek {anahtar} Server EN baytını taşımıyor")

    # ── D1 · defter ────────────────────────────────────────────────────────
    onayli = {(r[0], r[1]): r for r in defter(ONAYLI) if len(r) >= 5}
    onaysiz = {(r[0], r[1]) for r in defter(ONAYSIZ) if len(r) >= 2}
    ikiz = [(f"CryptoHighway/Localization/tr.lproj/Sefer.strings", a) for a, _ in SEFER_RET.values()]
    for anahtar_ciftleri in (ikiz,):
        for tr_yol, anahtar in anahtar_ciftleri:
            r = onayli.get((tr_yol, anahtar))
            if (tr_yol, anahtar) in onaysiz:
                ihlal.append(f"D1 · Server ikizi onaysız defterde: {anahtar}")
            if not r:
                ihlal.append(f"D1 · onaylı defterde yok: {anahtar}")
                continue
            tr = tablo(KOK / tr_yol).get(anahtar)
            en = tablo(KOK / tr_yol.replace("tr.lproj", "en.lproj")).get(anahtar)
            if tr is None or sha(tr) != r[3]:
                ihlal.append(f"D1 · {anahtar} TR baytı defter sha'sından saptı ({r[3]})")
            if en is None or sha(en) != r[4]:
                ihlal.append(f"D1 · {anahtar} EN baytı defter sha'sından saptı ({r[4]})")

    print("══════════════════════════════════════════════════════════════════════════")
    print(f"AYNA 437 — Server 410c · 436-S · 426 · 425a aynası (sunucu kökü: {sunucu.name})")
    print("══════════════════════════════════════════════════════════════════════════")
    for i in ihlal:
        print(f"🔴 {i}")
    if ihlal:
        print(f"\n🔴 {len(ihlal)} İHLAL")
        return 1
    print("✅ AYNA 437 — ihlal yok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
