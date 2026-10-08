#!/usr/bin/env python3
"""
SK STRIKE SÖZLEŞME NÖBETİ — iOS DTO'ları = Server strike arayüzleri (M1-C4d)
══════════════════════════════════════════════════════════════════════════════

`SKUyanisStrikeServisi.swift` sunucunun üç strike ucunu çözer. Sunucuya
oturumlu uçtan uca koşu bu oturumda ÖLÇÜLEMEDİ (gerçek token = üretim
Firebase'ine anonim hesap, Reader'da). O yüzden sözleşme kaynaktan ölçülür:

  S1 AD — her Swift DTO alanı sunucu arayüzünde AYNI ADLA var (yazım farkı
     = o alan hep `nil`/decode hatası).
  S2 NULL — Swift'te opsiyonel OLMAYAN alan sunucuda `| null` taşıyamaz
     (null gelirse TÜM yanıt çözülemez; `decode_sozlesme_guard`ın kardeşi).
  S3 TAMSAYI — Swift `Int` alanın sunucu tipi `number`; kaynağında bölme
     varsa (`/`) kırmızı (JS bölmesi kesirli üretir).

Eşleme (Swift → TS): SKStrikeAcilisiDTO → StrikeAcilisi · SKStrikeCanliDTO →
StrikeCanli · SKStrikeSonucuDTO → StrikeSonucu · SKStrikeAlanDTO → Alan +
`playersLive` · SKStrikeAlanSatiriDTO → AlanSatiri · SKStrikeMaliyetDTO →
CostBreakdown.

⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: dosya ya da arayüz bulunamazsa 2.
Mutasyon: `sk_strike_sozlesme_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(__file__).resolve().parents[2]
SWIFT = Path(os.environ.get("SK_STRIKE_SWIFT", KOK / "CryptoHighway/SK/Uyanis/SKUyanisStrikeServisi.swift"))
SRV = ortak_kok("kok") / "src/features"
TS = {
    "servis": SRV / "sk-onboarding/strike.service.ts",
    "kural": SRV / "sk-onboarding/strike.rules.ts",
    "perps": SRV / "sk-piyasa/perps.rules.ts",
}
ESLEME = {
    "SKStrikeAcilisiDTO": "StrikeAcilisi",
    "SKStrikeCanliDTO": "StrikeCanli",
    "SKStrikeSonucuDTO": "StrikeSonucu",
    "SKStrikeAlanDTO": "Alan",
    "SKStrikeAlanSatiriDTO": "AlanSatiri",
    "SKStrikeMaliyetDTO": "CostBreakdown",
}


def olculemedi(m: str) -> int:
    print(f"⚠ SK STRIKE SÖZLEŞME ÖLÇÜLEMEDİ: {m} — temiz DEĞİL")
    return 2


def ts_tipleri(metin: str) -> dict[str, dict[str, str]]:
    """`export interface X { … }` ve `export type X = { … }` → {ad: {alan: tip}}."""
    out: dict[str, dict[str, str]] = {}
    for m in re.finditer(r"export (?:interface (\w+)[^{]*|type (\w+) = )\{", metin):
        ad = m.group(1) or m.group(2)
        i, derin = m.end(), 1
        while i < len(metin) and derin:
            derin += {"{": 1, "}": -1}.get(metin[i], 0)
            i += 1
        govde = metin[m.end():i - 1]
        alanlar: dict[str, str] = {}
        # Tek satırlık tipler `;` ile ayrılır (`{ handle: string; pnlPct: number }`).
        for satir in re.split(r"\n|;", re.sub(r"/\*\*.*?\*/", "", govde, flags=re.S)):
            s = re.sub(r"//.*$", "", satir).strip()
            a = re.match(r"^(\w+)\??:\s*(.+?)[;,]?$", s)
            if a and not s.startswith("*"):
                alanlar[a.group(1)] = a.group(2)
        out[ad] = alanlar
    return out


def swift_yapilari(metin: str) -> dict[str, dict[str, str]]:
    out: dict[str, dict[str, str]] = {}
    for m in re.finditer(r"struct (\w+): Decodable[^{]*\{(.*?)\n\}", metin, re.S):
        out[m.group(1)] = {a.group(1): a.group(2).strip()
                           for a in re.finditer(r"^\s*let (\w+): ([\w\[\]?: ]+?)\s*(?://.*)?$", m.group(2), re.M)}
    return out


def main() -> int:
    for ad, yol in TS.items():
        if not yol.is_file():
            return olculemedi(f"sunucu dosyası yok ({ad}): {yol}")
    if not SWIFT.is_file():
        return olculemedi(f"Swift dosyası yok: {SWIFT}")
    ts: dict[str, dict[str, str]] = {}
    kaynak = ""
    for yol in TS.values():
        t = yol.read_text(encoding="utf-8")
        kaynak += t
        ts.update(ts_tipleri(t))
    # StrikeSonucu.field = (Alan & { playersLive: number | null }) | null
    if "Alan" in ts:
        ts["Alan"] = dict(ts["Alan"], playersLive="number | null")
    sw = swift_yapilari(SWIFT.read_text(encoding="utf-8"))

    kirmizi: list[str] = []
    sayac = 0
    for s_ad, t_ad in ESLEME.items():
        if s_ad not in sw:
            return olculemedi(f"Swift yapısı yok: {s_ad}")
        if t_ad not in ts or len(ts[t_ad]) < 2:
            return olculemedi(f"sunucu arayüzü okunamadı: {t_ad}")
        for alan, s_tip in sw[s_ad].items():
            sayac += 1
            if alan not in ts[t_ad]:
                kirmizi.append(f"S1 AD: {s_ad}.{alan} sunucu {t_ad}'de yok")
                continue
            t_tip = ts[t_ad][alan]
            if not s_tip.endswith("?") and "null" in t_tip:
                kirmizi.append(f"S2 NULL: {s_ad}.{alan} opsiyonel değil ama sunucu `{t_tip}`")
            if s_tip.rstrip("?") == "Int":
                bolme = re.search(rf"\b{alan}\s*[:=][^\n;,]*[^/]/[^/*]", kaynak)
                # Açık tamsayıya çevrilen bölme temizdir (`Math.floor(a / b)`).
                if bolme and not re.search(r"Math\.(floor|round|trunc|ceil)\(", bolme.group(0)):
                    kirmizi.append(f"S3 TAMSAYI: {s_ad}.{alan} Int ama sunucuda bölmeyle üretiliyor: {bolme.group(0)[:60]!r}")
    if kirmizi:
        print(f"🔴 SK STRIKE SÖZLEŞME: {len(kirmizi)} ihlal")
        for k in kirmizi:
            print(f"   ✕ {k}")
        return 1
    print(f"✅ SK STRIKE SÖZLEŞME: {len(ESLEME)} DTO · {sayac} alan · ad + null + tamsayı sunucuyla uyumlu")
    return 0


if __name__ == "__main__":
    sys.exit(main())
