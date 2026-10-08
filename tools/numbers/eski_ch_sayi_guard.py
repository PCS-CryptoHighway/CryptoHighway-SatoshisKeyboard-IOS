#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""ESKİ CH SAYILARI DİL ALIR — K6 · I-K6-9 (2026-10-08, dal sk-k6-eskich).

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
Ölçüldü (2026-10-08): eski CH yüzeylerinin neredeyse tamamı SK oyuncusuna
açık — Pro dünyasının kökü `CryptoView`, çekmecede MARKET / PNL / HISTORY,
ITEM TERMINAL → CoinDetail, Dōjō → LFA EQUIPMENT. Bu ekranlar TR'de en-US
basıyordu (`84,409.80`, `+0.00%`), çünkü eski biçimleyiciler
(`formattedPrice`, `formattedPnl`, `analysisFormatPnl`, `formattedQuantity`,
`formatToShortNumber`) dil almıyordu. Artık `dil:` alıp `SKSayi`ye
(KARAR 52 i · 62) devrederler; dilsiz imzalar `deprecated` ve EN'dir.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  E1 · DİLSİZ ÇAĞRI    — eski biçimleyicinin `dil:`siz çağrısı dosya başına
       izni aşmaz (izin yalnız başka dilimin dosyası; yalnız azalır).
  E2 · DEVİR           — `SymbolFormatting.swift`te dilli imzalar var ve
       `SKSayi`ye devreder (fiyat → `fiyatSayisi`, yüzde → `yuzde`).
  E3 · ESKİ CH YÜZDESİ — eski CH yüzeylerinde (`Components/CryptoMarket`,
       `View/Main/Pro`, `NewComponents/{Crypto,Terminal}`) `String(format:)`
       ile `%…f%%` yüzde ya da `%…f` + `"%"` birleşimi yok (TR `%` önde).
  E4 · ÖNDE ÇARPAN     — `SK/**` dışı Swift'te `"×\\(…)"` / `"x\\(…)"` önde
       çarpan yok (KARAR 62 c: `3x`, sonda). İzin: başka dilimin dosyası.
  E5 · HATA DİLİ       — `APIError.errorDescription` cihaz dilli
       `URLError.localizedDescription` ya da sabit EN önek basmaz
       ("Network Error:", "Decoding Error:", "Empty Response.").

VAKUM: taranan Swift < 400 ya da çapa dosyası yoksa ÖLÇÜLEMEDİ (2).
Çıkış: 0 yeşil · 1 ihlal · 2 ölçülemedi. Mutasyon: `eski_ch_sayi_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from collections import Counter
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
SEMBOL = UYG / "Extensions&Enums/SymbolFormatting.swift"
API = UYG / "Service/Core/APIClient.swift"
SWIFT_ALT = 400

ADLAR = ("formattedPriceOrEmpty", "formattedPrice", "formattedPnl", "analysisFormatPnl",
         "formattedQuantity", "formatCostToShortNumber", "formatToShortNumber")
CAGRI = re.compile(r"\b(" + "|".join(ADLAR) + r")\(")

# Başka dilimin dosyaları (K6 notu §4.1) — yalnız azalır.
E1_IZIN = {"Model/TradeHistoryData.swift": 2}            # I-K6-4
E4_IZIN = {
    "Components/LFAGame/Sefer/SeferCekirdegi.swift": 1,   # I-K6-5
    "View/Main/DailyChallenge/DailyChallengeView.swift": 1,  # I-K6-5
}
E3_KOKLER = ("Components/CryptoMarket", "View/Main/Pro", "NewComponents/Crypto", "NewComponents/Terminal")
FORMAT = re.compile(r'String\(\s*format:\s*"((?:[^"\\]|\\.)*)"[^\n]*')
F_YUZDE = re.compile(r"%[-+ 0#]*\d*(?:\.\d+)?f%%")
F_SONRA_YUZDE = re.compile(r'%[-+ 0#]*\d*(?:\.\d+)?f"\s*,[^\n]*\)\)?\s*%"|\.\d+f",[^)]*\)\)%')
# Dize içinde, `"` ya da boşluktan hemen sonra gelen `×\(` / `x\(` (ör. `"×\(n)"`,
# `" x\(n)"`); sözcük içi `x` (`"index\(i)"`) sayılmaz.
ONDE = re.compile(r'(?:"|[ (])[×x]\\\(')
DEVIR = [
    (r"func formattedPrice\(_ p: Double, dil: SKParaDili\)[^{]*\{\s*SKSayi\.fiyatSayisi\(", "formattedPrice → SKSayi.fiyatSayisi"),
    (r"func formattedPnl\(_ pct: Double, dil: SKParaDili\)[^{]*\{\s*SKSayi\.yuzde\(", "formattedPnl → SKSayi.yuzde"),
    (r"func analysisFormatPnl\(_ pct: Double, dil: SKParaDili\)[^{]*\{\s*SKSayi\.yuzde\(", "analysisFormatPnl → SKSayi.yuzde"),
    (r"func formattedQuantity\(_ n: Int, dil: SKParaDili\)[^{]*\{\s*binlikGrupla\(Int64\(n\), dil\.binlik\)", "formattedQuantity → dil.binlik"),
    (r"func formatToShortNumber\(_ num: Double, dil: SKParaDili, yukari: Bool = false\)", "formatToShortNumber(dil:)"),
    (r"dil\.harfler\[tier\]", "kısa sayı harfi dilden"),
]


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", lambda m: "\n" * m.group(0).count("\n"), t, flags=re.S)
    return re.sub(r"(?<!:)//[^\n]*", "", t)


def kapanis(t: str, i: int) -> int:
    """`(`dan sonraki konumdan eşleşen `)`ın konumu (dize içi parantez sayılmaz)."""
    d, dize = 1, False
    while i < len(t) and d:
        c = t[i]
        if c == '"' and t[i - 1] != "\\":
            dize = not dize
        elif not dize:
            d += {"(": 1, ")": -1}.get(c, 0)
        i += 1
    return i


def main() -> int:
    if not SEMBOL.is_file() or not API.is_file():
        print("🔴 ÖLÇÜLEMEDİ: SymbolFormatting.swift ya da APIClient.swift yok")
        return 2
    dosyalar = sorted(UYG.rglob("*.swift"))
    if len(dosyalar) < SWIFT_ALT:
        print(f"🔴 ÖLÇÜLEMEDİ (vakum): {len(dosyalar)} Swift < {SWIFT_ALT}")
        return 2
    kirmizi: list[str] = []
    e1: Counter = Counter()
    e4: Counter = Counter()
    yer: dict = {}
    e3 = 0
    for p in dosyalar:
        g = str(p.relative_to(UYG))
        t = yorumsuz(p.read_text(encoding="utf-8"))
        if g.startswith("SK/") or p == SEMBOL:
            continue
        for m in CAGRI.finditer(t):
            if re.search(r"func\s*$", t[max(0, m.start() - 6):m.start()]):
                continue
            j = kapanis(t, m.end())
            if "dil:" not in t[m.end():j] and "sent:" not in t[m.end():j]:
                e1[g] += 1
                yer.setdefault(("E1", g), []).append(t.count("\n", 0, m.start()) + 1)
        for m in ONDE.finditer(t):
            e4[g] += 1
            yer.setdefault(("E4", g), []).append(t.count("\n", 0, m.start()) + 1)
        if g.startswith(E3_KOKLER):
            for m in FORMAT.finditer(t):
                if F_YUZDE.search(m.group(1)) or F_SONRA_YUZDE.search(m.group(0)):
                    e3 += 1
                    kirmizi.append(f"E3 eski CH yüzdesi `String(format:)` ile: {g}:"
                                   f"{t.count(chr(10), 0, m.start()) + 1} (`SKSayi.yuzde` kullan)")
    for yasa, olcum, izin in (("E1", e1, E1_IZIN), ("E4", e4, E4_IZIN)):
        for g, n in sorted(olcum.items()):
            if n > izin.get(g, 0):
                satir = ",".join(map(str, yer[(yasa, g)][:6]))
                ad = "dilsiz eski biçimleyici çağrısı (`dil: AppLocale.paraDili`)" if yasa == "E1" \
                    else "önde çarpan `×N` (KARAR 62 c: `Nx`)"
                kirmizi.append(f"{yasa} {ad}: {g}:{satir} — {n} > izin {izin.get(g, 0)}")
    sembol = yorumsuz(SEMBOL.read_text(encoding="utf-8"))
    for desen, ad in DEVIR:
        if not re.search(desen, sembol):
            kirmizi.append(f"E2 devir yok: {ad} (SymbolFormatting.swift)")
    api = yorumsuz(API.read_text(encoding="utf-8"))
    govde = api[api.find("var errorDescription"):api.find("var backendCode")]
    if not govde:
        kirmizi.append("E5 ÖLÇÜLEMEDİ: APIError.errorDescription bulunamadı")
    for kotu in ("Network Error", "Decoding Error", "Empty Response", "Invalid URL",
                 "case .network(let e): return", "e.localizedDescription)\""):
        if kotu in govde:
            kirmizi.append(f"E5 hata satırı cihaz dili/sabit EN: `{kotu}` (APIClient.swift)")
    if kirmizi:
        print(f"🔴 ESKİ CH SAYILARI: {len(kirmizi)} ihlal")
        for k in kirmizi:
            print("   ✕", k)
        return 1
    print(f"✅ ESKİ CH SAYILARI: E1 dilsiz {sum(e1.values())} (izin {sum(E1_IZIN.values())}) · "
          f"E2 devir {len(DEVIR)}/{len(DEVIR)} · E3 0 · E4 önde × {sum(e4.values())} "
          f"(izin {sum(E4_IZIN.values())}) · E5 hata dili · {len(dosyalar)} Swift")
    return 0


if __name__ == "__main__":
    sys.exit(main())
