#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
TAKAS GEÇMİŞİ PARA NÖBETİ — History kartı ve ayrıntısı "P1X" basmaz (dalga-7, 2026-10-02)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
Server `market.trade.service.ts` takas satırında `quoteItemName:
quoteItem?.name ?? 'P1X'` döner; kota yumuşak paraysa `price` ve
`totalAmount` P1X birimindedir. `HistoryCard` ve `HistoryDetailView` adı ham
basıyordu ("P1X → BTC") ve P1X sayısını "virtual $" etiketiyle gösteriyordu
(100 kat yanlış okuma). C8 · h.34: P1X adı görünmez, 100 P1X = 1 $.
`p1x_ad_guard` yalnız `.strings` tablolarını ölçer; bu sızıntı Swift'teydi.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  P1 · AD     — `HistoryPara.ad` yumuşak para kodunu (`P1XSymbol.isSoftCurrency`)
                "$"a çevirir.
  P2 · HAM AD — iki görünümde takas adları (`quoteItemName`, `baseItemName`,
                `params.quoteName`, `params.baseName`) metne yalnız
                `HistoryPara.ad(…)` / `HistoryPara.oranSatiri(…)` içinden girer.
  P3 · SAYI   — `totalAmount` / `price` metne yalnız `HistoryPara.tutar` /
                `HistoryPara.fiyat` / `HistoryPara.oranSatiri` ile girer.
  P4 · BİRİM  — `tutar` ve `fiyat` dolarlı ağda `SKCoinPara` (÷100) okur.
VAKUM: dosya yoksa ya da iki görünümde `HistoryPara.` çağrısı 6'dan azsa
YEŞİL DEMEZ (2).
Mutasyon: `python3 tools/numbers/history_para_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
MODEL = UYG / "Model/TradeHistoryData.swift"
KART = UYG / "NewComponents/History/HistoryCard.swift"
AYRINTI = UYG / "View/Main/History/HistoryDetailView.swift"

HAM_ADLAR = ("quoteItemName", "baseItemName", "params.quoteName", "params.baseName")
HAM_SAYILAR = ("totalAmount", "price", "params.totalAmount", "params.price")
SARMALAYICI = re.compile(r"HistoryPara\.(ad|fiyat|tutar|oranSatiri|dolarli)\(")


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def govde(t: str, imza: str) -> str:
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        d += t[k] == "{"
        d -= t[k] == "}"
        if d == 0:
            return t[j:k + 1]
    return ""


def ara_degerler(metin: str):
    """Dize içi `\\( … )` ara değerleri (iç içe parantez sayılır)."""
    i = 0
    while True:
        i = metin.find("\\(", i)
        if i < 0:
            return
        d, k = 0, i + 1
        while k < len(metin):
            d += metin[k] == "("
            d -= metin[k] == ")"
            if d == 0:
                break
            k += 1
        yield metin[i + 2:k]
        i = k


def main() -> int:
    for p in (MODEL, KART, AYRINTI):
        if not p.is_file():
            print(f"🔴 VAKUM: {p.relative_to(KOK)} yok")
            return 2
    kirmizi: list[str] = []
    model = yorumsuz(MODEL.read_text(encoding="utf-8"))

    g = govde(model, "static func ad(")
    if "P1XSymbol.isSoftCurrency" not in g or '"$"' not in g:
        kirmizi.append('P1 AD: `HistoryPara.ad` yumuşak para kodunu "$"a çevirmiyor')

    for imza in ("static func tutar(", "static func fiyat("):
        if "SKCoinPara." not in govde(model, imza):
            kirmizi.append(f"P4 BİRİM: `HistoryPara.{imza[12:-1]}` dolarlı ağda `SKCoinPara` (÷100) okumuyor")

    cagri = 0
    for p in (KART, AYRINTI):
        t = yorumsuz(p.read_text(encoding="utf-8"))
        cagri += len(SARMALAYICI.findall(t))
        for ara in ara_degerler(t):
            if SARMALAYICI.search(ara):
                continue
            temiz = ara.strip()
            if temiz in HAM_ADLAR:
                kirmizi.append(f"P2 HAM AD: {p.name} `\\({temiz})` basıyor — `HistoryPara.ad(…)` gerekir")
            if temiz in HAM_SAYILAR or re.fullmatch(r"formattedPrice\((params\.)?price\)", temiz):
                kirmizi.append(f"P3 SAYI: {p.name} `\\({temiz})` P1X sayısını ham basıyor — `HistoryPara.tutar/fiyat` gerekir")
        if re.search(r"formattedPrice\((params\.)?price\)", t):
            kirmizi.append(f"P3 SAYI: {p.name} `formattedPrice(price)` doğrudan çağırıyor — `HistoryPara.fiyat` gerekir")

    if cagri < 6:
        print(f"🔴 VAKUM: iki görünümde `HistoryPara.` çağrısı {cagri} < 6 — ölçülecek yüzey yok")
        return 2
    if kirmizi:
        for k in kirmizi:
            print(f"🔴 {k}")
        return 1
    print(f"✅ HISTORY PARA: ad $ · sayı ÷100 · ham ad/sayı yok — {cagri} HistoryPara çağrısı (2 görünüm)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
