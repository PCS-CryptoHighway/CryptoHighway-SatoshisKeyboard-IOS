#!/usr/bin/env python3
"""X255 GRAFİK EKSENİ · FİLİGRAN · CANLI ETİKET BİNMESİ (2026-11-14) · mutasyon: x255_grafik_eksen_mutasyon.py

Kök (TF 2017 yeni aday gezisi, `TF-2017-kanit/elle-deneme-yeni-aday/` 03 · 05 · 06; `X248-kare/S1-kaydirma-sonra-tr.png`):
  (2) çapraz filigran grafiğin TAMAMINA ortalanıyordu → döndürülmüş yazı sağdaki fiyat ekseni sütununa taşıp eksen sayısına
      biniyordu (Pro / Classic).
  (3) X208 gizleme bandı fiyat cinsinden ölçülüp yalnız veri / çizgi değişince yenileniyordu; kaydırınca ölçek değişir, band
      bayatlar → canlı etiket yakındaki yuvarlak eksen sayısına biniyordu (sürüklemeden 1,2 sn sonra bile).

  A1 TEK ADIM — `makeUIView` sağ fiyat ölçeği `mode: .normal` (LWC log kipinde adım her işaretten sonra yeniden hesaplanır →
     en alt sayı ayrı adımda); dosyada `.logarithmic` yok; Train `yler` doğrusal ara değeri (`dogrusalAra`) kullanır.
  W1 FİLİGRAN ÇİZİM ALANINDA — `simulatedChartWatermark` örtüsü `GeometryReader` ile genişlikten `fiyatEkseniPayi`, yükseklikten
     `zamanEkseniPayi` düşer, bloğu o alana `.frame(width: w, height: h)` + `.clipped()` ile koyar; paylar ≥ 80 / ≥ 28 pt;
     her satır `.minimumScaleFactor`; blok genişliği alanın `genislikOrani` (≤ 0,8) kadarı.
  G1 GÖRÜNÜR ARALIKTA YENİDEN ÖLÇÜM — yüklemede `timeScale()` temsilcisi koordinatör, `subscribeVisibleLogicalRangeChange`, nesne
     tutulur (`zamanOlcegi`); `didVisibleLogicalRangeChange` → `gorunurAralikDegisti`; o da `asyncAfter` ile seyreltip
     `eksenGizlemeyiOlc` çağırır; aralık 0 < a ≤ 0,1 sn.
  G2 ETİKETİN DURDUĞU YER — X208 merkezi `etiketMerkezi`: görünür son mum canlı uçta değilse o mumun kapanışı (LWC etiketi
     `lastValueData(false)` = görünür son mum); `setData` / `updateLast` kapanışları tutar; kaydırılmışken canlı tik merkezi yazmaz.
  P1 PERF — `gorunurAralikDegisti` tik yolundan (`updateLast`, `setData`) çağrılmaz; iki dosyada `Timer` / `TimelineView` yok.
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, çıpalar bulunur; değilse ⚪ (çıkış 2).

Kök: `SK_X255_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X255_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
GRAFIK = UYG / "NewComponents" / "Crypto" / "TradingChart.swift"
FILIGRAN = UYG / "NewComponents" / "Crypto" / "SimulatedChartWatermark.swift"
YASALAR = ("A1", "W1", "G1", "G2", "P1", "V1")


def yorumsuz(s: str) -> str:
    out, i, n, dize = [], 0, len(s), False
    while i < n:
        c = s[i]
        if dize:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(s[i + 1]); i += 2; continue
            if c in '"\n':
                dize = False
            i += 1
        elif c == '"':
            dize = True; out.append(c); i += 1
        elif s.startswith("//", i):
            j = s.find("\n", i); j = n if j < 0 else j
            out.append(" " * (j - i)); i = j
        elif s.startswith("/*", i):
            j = s.find("*/", i + 2); j = n if j < 0 else j + 2
            out.append(re.sub(r"[^\n]", " ", s[i:j])); i = j
        else:
            out.append(c); i += 1
    return "".join(out)


def govde(s: str, bas: str) -> str | None:
    i = s.find(bas)
    if i < 0:
        return None
    j = s.find("{", i)
    if j < 0:
        return None
    d = 0
    for k in range(j, len(s)):
        if s[k] == "{":
            d += 1
        elif s[k] == "}":
            d -= 1
            if d == 0:
                return s[j:k + 1]
    return None


def sayi(s: str, ad: str) -> float | None:
    m = re.search(rf"static let {ad}: (?:CGFloat|Double) = ([0-9.]+)", s)
    return float(m.group(1)) if m else None


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    try:
        g = yorumsuz(GRAFIK.read_text(encoding="utf-8"))
        f = yorumsuz(FILIGRAN.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {e}")
        return rapor(yasa)

    # A1
    mk = govde(g, "func makeUIView(")
    ol = re.search(r"options\.rightPriceScale = LCPriceScaleOpts\((.*?)\)\n", mk or "", re.S)
    if not ol:
        yasa["V1"].append("makeUIView rightPriceScale çıpası yok")
    elif "mode: SKEksenJS.logaritmikMi(aralik: interval) ? .logarithmic : .normal" not in ol.group(1):
        yasa["A1"].append("fiyat ölçeği kipi aralıktan değil (doğrusal varsayılan + yalnız «Tümü» log)")
    lm = re.search(r"static func logaritmikMi\(aralik: String\) -> Bool \{ (.*?) \}", g)
    if not lm or lm.group(1).strip() != 'aralik == "ALL"':
        yasa["A1"].append("log kip yalnız Pro «Tümü» (`ALL`) değil — öteki süreler doğrusal kalmalı, «Tümü» log kalmalı (1.3)")
    ou = govde(g, "func olcegiUygula(")
    if ou is None or "log != olcekLog" not in ou or "rightPriceScale: LCPriceScaleOpts(mode: log ? .logarithmic : .normal)" not in ou:
        yasa["A1"].append("aralık değişince kip yalnız farkta bir kez yazılmıyor")
    uu = govde(g, "func updateUIView(")
    if uu is None or "coordinator.olcegiUygula(SKEksenJS.logaritmikMi(aralik: interval))" not in uu:
        yasa["A1"].append("aralık değişimi ölçek kipine ulaşmıyor («Tümü»ne geçince log olmaz)")
    yl = govde(g, "func yler(")
    if yl is None or "SKTrainGrafikSunum.dogrusalAra(" not in yl or "coordinator?.olcekLog == true" not in yl:
        yasa["A1"].append("Train `yler` ara değeri ölçek kipine göre seçmiyor (kip ile ara değer ayrışırsa bantlar kayar)")

    # W1
    mod = govde(f, "func simulatedChartWatermark(")
    if mod is None:
        yasa["V1"].append("simulatedChartWatermark yok")
    else:
        if "GeometryReader" not in mod:
            yasa["W1"].append("filigran grafiğin ölçüsünü okumuyor (bütün grafiğe ortalanır, eksene taşar)")
        if not re.search(r"g\.size\.width - SimulatedChartWatermark\.fiyatEkseniPayi", mod):
            yasa["W1"].append("fiyat ekseni sütunu çizim alanından düşülmüyor")
        if not re.search(r"g\.size\.height - SimulatedChartWatermark\.zamanEkseniPayi", mod):
            yasa["W1"].append("saat şeridi çizim alanından düşülmüyor")
        if not re.search(r"\.frame\(width: w, height: h\)\s*\n\s*\.clipped\(\)", mod):
            yasa["W1"].append("blok çizim alanına konup kırpılmıyor")
        if mod.count(".minimumScaleFactor(") < 3:
            yasa["W1"].append("filigran satırları küçülerek sığmıyor (minimumScaleFactor eksik)")
        if not re.search(r"\.frame\(maxWidth: w \* SimulatedChartWatermark\.genislikOrani\)", mod):
            yasa["W1"].append("blok genişliği çizim alanına oranlanmıyor")
    fp, zp, go = sayi(f, "fiyatEkseniPayi"), sayi(f, "zamanEkseniPayi"), sayi(f, "genislikOrani")
    if fp is None or zp is None or go is None:
        yasa["V1"].append("filigran pay sabitleri yok")
    else:
        if fp < 80:
            yasa["W1"].append(f"fiyat ekseni payı {fp} < 80 (10 haneli etiket sığmaz)")
        if zp < 28:
            yasa["W1"].append(f"saat şeridi payı {zp} < 28")
        if not 0 < go <= 0.8:
            yasa["W1"].append(f"genişlik oranı {go} (döndürülmüş kutu alana sığmaz)")

    # G1
    yuk = govde(g, "func lightweightChartsDidLoad(")
    if yuk is None:
        yasa["V1"].append("lightweightChartsDidLoad yok")
    else:
        for parca, aciklama in (("lightweightCharts.timeScale()", "yüklemede zaman ölçeği alınmıyor"),
                                ("ts.delegate = self", "koordinatör görünür aralık temsilcisi değil"),
                                ("ts.subscribeVisibleLogicalRangeChange()", "görünür aralığa abone olunmuyor"),
                                ("zamanOlcegi = ts", "zaman ölçeği nesnesi tutulmuyor (temsilci düşer)")):
            if parca not in yuk:
                yasa["G1"].append(aciklama)
    dl = re.search(r"func didVisibleLogicalRangeChange\([^)]*\)\s*\{([^}]*)\}", g)
    if not dl or "gorunurAralikDegisti(parameters)" not in dl.group(1):
        yasa["G1"].append("görünür aralık değişimi gizleme bandını yeniden ölçtürmüyor")
    ga = govde(g, "func gorunurAralikDegisti(")
    if ga is None:
        yasa["G1"].append("gorunurAralikDegisti yok")
    else:
        if "asyncAfter" not in ga or "SKEksenJS.kaydirmaOlcumAraligi" not in ga:
            yasa["G1"].append("ölçüm seyreltilmiyor (sürüklerken her karede köprü turu)")
        if "eksenGizlemeyiOlc()" not in ga:
            yasa["G1"].append("gorunurAralikDegisti bandı ölçmüyor")
        if not re.search(r"guard !kaydirmaOlcumuBekliyor", ga):
            yasa["G1"].append("bekleyen ölçüm varken yenisi kuruluyor")
    # G2 · gizleme merkezi etiketin durduğu yer (görünür son mum; S3)
    olc = govde(g, "func eksenGizlemeyiOlc(")
    if olc is None or "let canli = etiketMerkezi" not in olc:
        yasa["G2"].append("X208 gizleme merkezi canlı fiyat — geçmişe kaydırınca etiket görünür son mumda durur, yanlış sayı gizlenir")
    em = govde(g, "var etiketMerkezi:")
    if em is None or "kapanislar[max(0, i)]" not in em or "i < kapanislar.count - 1" not in em:
        yasa["G2"].append("etiketMerkezi görünür son mumun kapanışını vermiyor")
    if ga is None or "gorunurSon = Int(aralik.to.rounded(.down))" not in ga:
        yasa["G2"].append("görünür son mum indeksi olaydan okunmuyor")
    sd, ul2 = govde(g, "func setData("), govde(g, "func updateLast(")
    if sd is None or "kapanislar = candles.map(\\.close)" not in sd:
        yasa["G2"].append("setData kapanış dizisini yazmıyor")
    if ul2 is None or "kapanislar[kapanislar.count - 1] = candle.close" not in ul2:
        yasa["G2"].append("updateLast son kapanışı güncellemiyor")
    if ul2 is None or "if uctaMi, eksenGizle.oran > 0," not in ul2:
        yasa["G2"].append("geçmişe kaydırılmışken canlı tik gizleme merkezini yazıyor")
    a = sayi(g, "kaydirmaOlcumAraligi")
    if a is None:
        yasa["V1"].append("kaydirmaOlcumAraligi yok")
    elif not 0 < a <= 0.1:
        yasa["G1"].append(f"ölçüm aralığı {a} sn (0 < a ≤ 0,1: durunca binme hemen kalkmalı)")

    # P1
    for ad in ("func updateLast(", "func setData("):
        b = govde(g, ad)
        if b is None:
            yasa["V1"].append(f"{ad} yok")
        elif "gorunurAralikDegisti" in b:
            yasa["P1"].append(f"{ad} gorunurAralikDegisti çağırıyor (tik başına ölçüm)")
    for ad, s in (("TradingChart", g), ("SimulatedChartWatermark", f)):
        for desen in (r"\bTimer\.", r"\.publish\(every", r"TimelineView"):
            if re.search(desen, s):
                yasa["P1"].append(f"{ad}: {desen} (yeni periyodik iş)")

    return rapor(yasa)


def rapor(yasa: dict[str, list[str]]) -> int:
    print("X255 GRAFİK EKSENİ · FİLİGRAN · ETİKET BİNMESİ")
    for k in YASALAR:
        print(f"  {'✅' if not yasa[k] else ('⚪' if k == 'V1' else '🔴')} {k}" + ("" if not yasa[k] else ": " + " · ".join(yasa[k])))
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ")
        return 2
    if any(yasa[k] for k in YASALAR):
        print("🔴 KIRMIZI")
        return 1
    print("✅ YEŞİL")
    return 0


if __name__ == "__main__":
    sys.exit(main())
