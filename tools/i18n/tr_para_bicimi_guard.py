#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
TR/EN SAYI BİÇİMİ NÖBETİ — elle yazılmış dizede yanlış dilin ayracı (dalga-9, 2026-10-03)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
KARAR 52 (i) · `SANAL-DOLAR-ISTEMCI-KURALI.md` › SAYI BİÇİMİ: elle yazılmış TR
metinde en-US biçim (`$10,000`, `$0.10`, `$2,5M`, `1.000 $`, `1,250 KEYS`,
`12.5 gold`) yasak; EN'de TR biçim yasak. Server bunu kendi içeriğinde
`tests/icerik/tr-para-bicimi.test.ts` ile bekliyor; iOS'un kendi `.strings`
tablolarını (Server aynası olmayan `forge.*`, `ach.*`, `lfa.*`, `arena.*` …)
bekleyen yoktu. Dalga-9'da ölçüldü: TR 8 satır (forge.tut.cost.p1x.desc,
ach.wealth_p1x_1m/1b.desc, lfa onegetsu ×2, streak.tut.daily.4, arena ×2).

═══ YASALAR ══════════════════════════════════════════════════════════════════
  B1 · TR  — `tr.lproj/*.strings` değerlerinde Server `TR_YASAK` desenleri 0.
  B2 · EN  — `en.lproj/*.strings` değerlerinde Server `EN_YASAK` desenleri 0.
  B3 · ÖZ-SINAV — her desen Server testinin kendi örneğini yakalar, doğru
              biçimi geçer (desen bozulursa nöbet sessizce yeşil olmasın).
Desenler Server testinden birebir (JS lookbehind `(?<!swap |CryptoHighway )`
Python'da iki sabit genişlikli lookbehind'a bölündü — anlam aynı).
Açık karar: kaldıraç `1.0x`/`1,0x` bu nöbetin konusu DEĞİL (değiştirme).
VAKUM: taranan TR veya EN değer < 3000 ise YEŞİL DEMEZ (2).
Mutasyon: `python3 tools/i18n/tr_para_bicimi_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"

BIRIM = r"(?:gold|Gold|GOLD|KEYS|H2O|SOL|ETH|BTC|JUP|token)\b"
TR_YASAK = {
    "enGrup": r"\$\d{1,3}(?:,\d{3})+",
    "enOndalik": r"\$\d+\.\d{1,2}(?!\d)",
    "enKisa": r"\$\d+(?:[.,]\d+)?[KMB]\b",
    "sondaDolar": r"\d \$(?![\w{])",
    "ciftBirim": r"(?i:\$\d[\d.,]*\s+sanal\s+(?:dolar|\$)|sanal \$ olarak \$)",
    "enGrupBirim": r"(?<![\d.,])[1-9]\d{0,2}(?:,\d{3})+(?:\.\d+)?\s?" + BIRIM,
    "enOndalikBirim": r"(?<![\d.,])(?<!swap )(?<!CryptoHighway )\d+\.\d{1,2}(?!\d)\s?" + BIRIM,
}
EN_YASAK = {
    "trGrup": r"\$\d{1,3}(?:\.\d{3})+(?!\d)",
    "trOndalik": r"\$\d+,\d{1,2}(?!\d)",
    "trKisa": r"\$\d+(?:[.,]\d+)?[\s\u00a0](?:B|Mn|Mr|Tn)\b",
    "sondaDolar": r"\d \$(?![\w{])",
    "trGrupBirim": r"(?<![\d.,])[1-9]\d{0,2}(?:\.\d{3})+(?:,\d+)?\s?" + BIRIM,
    "trOndalikBirim": r"(?<![\d.,])\d+,\d{1,2}(?!\d)\s?" + BIRIM,
}

# Server `tr-para-bicimi.test.ts` T5 örnekleri (birebir).
TR_KOTU = [("yalnız $10,000 ve üstü", "enGrup"), ("her gün $0.70", "enOndalik"),
           ("her $2,5M büyüklük", "enKisa"), ("$150K JUP", "enKisa"), ("1.000 $ bakiye", "sondaDolar"),
           ("bir kerelik $10.000 sanal dolar", "ciftBirim"), ("her gün sanal $ olarak $0,10", "ciftBirim"),
           ("şerit başına 1,250 KEYS", "enGrupBirim"), ("ikiye 12.5 gold", "enOndalikBirim")]
TR_IYI = ["$10.000", "$1.000.000", "$2,56", "$0,10", "$2,5 Mn", "$150 B", "$1,2 Mn", "sanal $10.000",
          "+%{n} Sanal $ öder", "Sanal $ burada satılmaz", "1.250 KEYS", "~0,002 SOL", "2.486 KEYS",
          "12,5 gold", '"swap 0.5 SOL to KEYS"', "CryptoHighway 1.3 BTC Fall"]
EN_KOTU = [("start $10.000", "trGrup"), ("pays $2,56", "trOndalik"), ("$1,2 Mn", "trKisa"),
           ("risk 100 $", "sondaDolar"), ("per lane 1.250 KEYS", "trGrupBirim"), ("pays 12,5 gold", "trOndalikBirim")]
EN_IYI = ["$10,000", "$2.56", "$1.2M", "1,250 KEYS", "12.5 gold", "$0.10"]

SATIR = re.compile(r'^\s*(?:/\*.*?\*/\s*)?"((?:[^"\\]|\\.)+)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')


def yakalar(desen: dict, s: str) -> list[str]:
    return [ad for ad, d in desen.items() if re.search(d, s)]


def oz_sinav() -> list[str]:
    h = []
    for desen, kotu, iyi, dil in ((TR_YASAK, TR_KOTU, TR_IYI, "TR"), (EN_YASAK, EN_KOTU, EN_IYI, "EN")):
        for s, ad in kotu:
            if ad not in yakalar(desen, s):
                h.append(f"B3 ÖZ-SINAV {dil}: `{s}` → {ad} yakalanmadı")
        for s in iyi:
            if yakalar(desen, s):
                h.append(f"B3 ÖZ-SINAV {dil}: doğru biçim `{s}` yakalandı ({','.join(yakalar(desen, s))})")
    return h


def tara(dil: str, desen: dict, yasa: str) -> tuple[int, list[str]]:
    sayi, h = 0, []
    for f in sorted(UYG.rglob(f"{dil}.lproj/*.strings")):
        for n, s in enumerate(f.read_text(encoding="utf-8").splitlines(), 1):
            m = SATIR.match(s)
            if not m:
                continue
            sayi += 1
            for ad in yakalar(desen, m.group(2)):
                h.append(f"{yasa} {dil.upper()}: {f.name}:{n} `{m.group(1)}` {ad} — «{m.group(2)[:90]}»")
    return sayi, h


def main() -> int:
    kirmizi = oz_sinav()
    n_tr, h_tr = tara("tr", TR_YASAK, "B1")
    n_en, h_en = tara("en", EN_YASAK, "B2")
    if n_tr < 3000 or n_en < 3000:
        print(f"🔴 VAKUM: taranan değer TR {n_tr} · EN {n_en} < 3000 — ölçülecek yüzey yok")
        return 2
    kirmizi += h_tr + h_en
    if kirmizi:
        for k in kirmizi:
            print(f"🔴 {k}")
        return 1
    print(f"✅ SAYI BİÇİMİ: TR {n_tr} · EN {n_en} değer, yanlış dil ayracı 0 · öz-sınav "
          f"{len(TR_KOTU) + len(TR_IYI) + len(EN_KOTU) + len(EN_IYI)}/"
          f"{len(TR_KOTU) + len(TR_IYI) + len(EN_KOTU) + len(EN_IYI)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
