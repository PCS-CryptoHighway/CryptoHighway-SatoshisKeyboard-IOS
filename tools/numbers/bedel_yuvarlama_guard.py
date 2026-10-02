#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""BEDEL YUVARLAMASI — fiyat küçük görünemez (indeks:8.6).

`SymbolFormatting.swift`in kendi §7b.5 kuralı şöyle: *"hiçbir yuvarlama
oyuncunun lehine olamaz, yani zarar asla olduğundan küçük görünmez."*
Kural KAYIP için `floor` demektir ve doğrudur. BEDEL için AYNI ilke TERSİNİ
söyler — aşağı yuvarlanan bir fiyat, oyuncuya ödeyeceğinden AZINI gösterir.

🔴 ÖLÇÜLEN KUSUR: `MarketProvenanceLine` bir basamağın P1X bedelini
(`targetLevel × 1e9`) paylaşılan `floor` kısaltmasıyla basıyordu:
    seviye  1011 → gerçek 1.011.000.000.000, ekranda "1T"   → 11 MİLYAR eksik
    seviye 11010 → gerçek 11.010.000.000.000, ekranda "11T" → 10 MİLYAR eksik
    seviye  1234 → gerçek 1.234.000.000.000, ekranda "1.2T" → 34 MİLYAR eksik
Oyuncu "1T" okuyup 1,011T ödüyordu. Bedelin eksik görünmesi sessiz bir para
hareketidir ([[feedback_olcek_sessiz_yuvarlar]]).

🔴 VE İLK DÜZELTME YETMEDİ — CLAMP `ceil`İ YİYORDU. `999.902.601.522`
yukarı yuvarlanınca 1000.0 oluyor, clamp onu 999.9'a GERİ ÇEKİYOR ve kusuru
yeniden üretiyordu. 126 milyon değerlik tarama bunu 12.644 kez yakaladı.
Bedel yolunda doğru davranış geri çekmek değil BASAMAK ATLAMAKTIR
("999.9B" değil "1T").

Altı yasa:
  Y1  `formatCostToShortNumber` VAR ve yukarı yönü ÇAĞIRIR.
  Y2  TAŞIYICI: yuvarlama satırı İKİ yön taşır — `ceil` (bedel) ve `floor`
      (kayıp). İki dalı aynı olan bir "yön parametresi" süstür.
  Y3  Bedel yolunda clamp BASAMAK ATLAR (`tier += 1`), aşağı çekmez.
  Y4  VARSAYILAN `floor` KALIR. 200+ çağrı yeri kayıp/bakiye gösteriyor ve
      orada `floor` DOĞRU olan; varsayılanı çevirmek sessizce hepsini
      bozardı.
  Y5  Bedel yazan yüzeyde çıplak `formatToShortNumber(` YOK
      (`MarketProvenanceLine` — oradaki tek kısaltma bir BEDELDİR).
  Y6  VAKUM: dosya/gövde okunamazsa KIRMIZI.

⚠ SINIR dürüstçe: bu kapı KAYNAĞI ölçer. Davranış AYRICA ölçüldü ve
kanıtı hükümde: 126.289.315 değerde varsayılan yön sapması 0, bedel yönünde
eksik gösterme 0.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
FMT = KOK / "CryptoHighway/Extensions&Enums/SymbolFormatting.swift"
BEDEL_YUZEYLERI = [
    KOK / "CryptoHighway/NewComponents/Terminal/MarketProvenanceLine.swift",
    # dalga-8 (2026-10-03): Forge tam yol bedel kartı — P1X toplamı sanal $
    # kısa BEDEL (`P1XSymbol.kisaBedel`); eski yerel `compactNumber` yarım-yukarıydı.
    KOK / "CryptoHighway/View/Main/Forge/FullPathCostView.swift",
]


def _yorum_soy(kaynak: str) -> str:
    cikti, i, n = [], 0, len(kaynak)
    durum, tirnak = "normal", ""
    while i < n:
        ch = kaynak[i]
        iki = kaynak[i:i + 2]
        if durum == "normal":
            if iki == "/*":
                durum, i = "blok", i + 2
                continue
            if iki == "//":
                durum, i = "satir", i + 2
                continue
            if ch == '"':
                durum, tirnak = "dize", ch
                cikti.append(ch)
                i += 1
                continue
            cikti.append(ch)
            i += 1
            continue
        if durum == "blok":
            if iki == "*/":
                durum, i = "normal", i + 2
            else:
                if ch == "\n":
                    cikti.append(ch)
                i += 1
            continue
        if durum == "satir":
            if ch == "\n":
                durum = "normal"
                cikti.append(ch)
            i += 1
            continue
        if ch == "\\":
            cikti.append(kaynak[i:i + 2])
            i += 2
            continue
        if ch == tirnak:
            durum = "normal"
        cikti.append(ch)
        i += 1
    return "".join(cikti)


def main() -> int:
    if not FMT.exists():
        print("🔴 VAKUM: `SymbolFormatting.swift` yok.")
        return 2
    kod = _yorum_soy(FMT.read_text(encoding="utf-8"))
    ihlal = []

    # ═══ Y1 · bedel girişi var ve YUKARI çağırıyor ═══════════════════════
    m_giris = re.search(
        r"func\s+formatCostToShortNumber\s*\([^)]*\)\s*->\s*String\s*\{"
        r"(?P<g>[^}]*)\}", kod, re.S)
    if not m_giris:
        ihlal.append(
            "`formatCostToShortNumber` YOK — bedel yazan her yüzey paylaşılan "
            "`floor` kısaltmasına düşer ve fiyat gerçeğinden küçük görünür.")
    elif not re.search(r"yukari\s*:\s*true", m_giris.group("g")):
        ihlal.append(
            "`formatCostToShortNumber` yukarı yönü ÇAĞIRMIYOR — adı bedel "
            "diyor, davranışı kayıp yapıyor.")

    # ═══ Y2 · TAŞIYICI — iki yön GERÇEKTEN farklı ════════════════════════
    m_yuv = re.search(
        r"rounded\s*=\s*yukari\s*\?(?P<u>.*?):(?P<d>.*?)$", kod,
        re.S | re.M)
    if not m_yuv:
        ihlal.append(
            "Yuvarlama satırı YÖN taşımıyor — tek yönlü bir formatlayıcıda "
            "`yukari` parametresi süstür.")
    else:
        ust, alt = m_yuv.group("u"), m_yuv.group("d")[:120]
        if "ceil" not in ust:
            ihlal.append(
                "Bedel dalı `ceil` KULLANMIYOR — yukarı yuvarlamayan bir bedel "
                "yolu, kusurun kendisidir.")
        if "floor" not in alt:
            ihlal.append(
                "Kayıp dalı `floor` KULLANMIYOR — §7b.5 zararın küçük "
                "görünmemesini şart koşar.")
        if "ceil" in alt:
            ihlal.append(
                "Kayıp dalı da `ceil` — iki dal aynıysa yön parametresi "
                "hiçbir şey ayırmıyor demektir.")

    # ═══ Y3 · clamp bedel yolunda BASAMAK ATLAR ══════════════════════════
    m_clamp = re.search(r"if\s+rounded\s*>=\s*1000\s*\{(?P<g>.{0,400}?)\n    \}",
                        kod, re.S)
    if not m_clamp:
        ihlal.append("Clamp bloğu bulunamadı — kapı yanlış gövdeyi ölçüyor.")
    else:
        g = m_clamp.group("g")
        if "yukari" not in g:
            ihlal.append(
                "Clamp bedel yolunu AYIRMIYOR — `ceil` 1000'e ulaştığında "
                "999.9'a geri çekilir ve düzeltilen kusur yeniden doğar "
                "(126 milyon değerde 12.644 kez ölçüldü).")
        elif not re.search(r"tier\s*\+=\s*1", g):
            ihlal.append(
                "Clamp bedel yolunda BASAMAK ATLAMIYOR — doğru davranış "
                "'999.9B' değil '1T'.")

    # ═══ Y4 · VARSAYILAN `floor` kalır ═══════════════════════════════════
    if not re.search(r"yukari\s*:\s*Bool\s*=\s*false", kod):
        ihlal.append(
            "Varsayılan yön `false` (=`floor`) DEĞİL — 200+ çağrı yeri "
            "kayıp/bakiye gösteriyor ve varsayılanı çevirmek hepsini sessizce "
            "bozar.")

    # ═══ Y5 · bedel yüzeyinde çıplak kısaltma yok ════════════════════════
    for p in BEDEL_YUZEYLERI:
        if not p.exists():
            print("🔴 VAKUM: bedel yüzeyi yok — %s" % p.name)
            return 2
        govde = _yorum_soy(p.read_text(encoding="utf-8"))
        for _ in re.finditer(r"(?<!Cost)(?<!\w)formatToShortNumber\s*\(", govde):
            ihlal.append(
                "`%s` içinde ÇIPLAK `formatToShortNumber(` var — bu yüzeydeki "
                "kısaltma bir BEDELDİR ve aşağı yuvarlanamaz." % p.name)
        # dalga-8: sanal $ kısaltmasının aşağı yönlü girişleri de bedelde yasak.
        for _ in re.finditer(r"P1XSymbol\.kisaDolar\s*\(|SKSanalDolar\.kisa\s*\(", govde):
            ihlal.append(
                "`%s` içinde aşağı yönlü sanal $ kısası (`kisaDolar`/`SKSanalDolar.kisa`) "
                "var — bedel `P1XSymbol.kisaBedel` ile YUKARI yazılır." % p.name)

    if ihlal:
        print("🔴 BEDEL YUVARLAMASI YANLIŞ YÖNDE — %d kusur" % len(ihlal))
        for i in ihlal:
            print("  ✕ " + i)
        return 1

    print("✅ BEDEL YUKARI YUVARLANIYOR — `formatCostToShortNumber` yukarı "
          "yönü çağırıyor · iki dal gerçekten ayrı (`ceil`/`floor`) · clamp "
          "bedel yolunda BASAMAK ATLIYOR · varsayılan `floor` korunuyor · "
          "bedel yüzeyinde çıplak kısaltma yok")
    return 0


sys.exit(main())
