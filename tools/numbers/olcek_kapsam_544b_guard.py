#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — 544-b: LWC otomatik ölçeği fiyat çizgilerini KAPSAR (TP · SL · ENTRY · RANGE · LVL · bölge sınırı)

Gömülü LWC 4.0'ın otomatik ölçeği yalnız seri verisinden hesaplanır; fiyat çizgisi ölçeğe girmez. Ölçüldü
(10-31): Terminal ±%0,5 TP/SL, P02 TP 1,5 ATR uzakta, P03 çağrı anında RANGE LOW ekran dışında kaldı.
`TradingChart.swift`in saf bloğu (OLCEK-KAPSAM-SAF:BAS…SON) swiftc'de derlenir; ürettiği
`autoscaleInfoProvider` metni `jsc`de (WKWebView'in motoru) sahte taban ölçeklerine karşı koşar.

  K1 KAPSAMA (jsc) — geçerli çizgi varken sonuç aralığı her çizgiyi VE tabanı kapsar, tam olarak
     [min(taban, alt), max(taban, üst)]; kenar payı (`margins`) dokunulmadan geçer.
  K2 ÖZDEŞ — geçerli çizgi yoksa metin özdeş işlevdir ve sonuç tabanla birebir (null dahil).
  K3 BOŞ TABAN — taban `null` ya da `priceRange` yok → aynen döner (görünür veri yokken uydurma ölçek yok).
  K4 GEÇERSİZ FİYAT — 0, eksi, NaN, ±∞ çizgi aralığa girmez (log ölçek).
  S1 ÇAĞRI — `fiyatCizgileriniUygula` farkı uyguladıktan sonra `olcegiKapsa(istenen.filter(\\.olcegeGirer).map(\\.fiyat))`
     der (X269: açık pozisyon çizgileri ölçeğe girmez, prototip `PriceChart.tsx`; yasası `x269_pozisyon_olcek_guard`).
  S2 BUGÜNKÜ ÖLÇEK — çizgi hiç olmadıysa sağlayıcı KURULMAZ; aynı metin yeniden yazılmaz; ölçek değişince
     bant katmanı haber alır (`olcegiBildir()`); alan ve mum serisinin ikisi de kapsanır.
  S3 KÖPRÜSÜZ — sağlayıcı `.javaScript(` ile (`.closure` her ölçek hesabında `prompt` köprüsü kurar → main
     thread); `autoscaleInfoProvider` uygulamada yalnız `TradingChart.swift`te.
  S4 SAF — blok içe aktarma ve LightweightCharts türü taşımaz.
  S5 PAZAR (544-b d1, denetim K1) — Terminal form TP/SL çizgisi yalnız YAZILDIĞI pazarda çizilir:
     `SKTerminalDurumu.tpMetni`/`slMetni` yazılınca `formSembolu = sembol`; `SKTerminalCizgiler.onizleme` form
     çizgilerinden önce `guard d.formSembolu == d.sembol`. Yoksa BTC TP'si ETH grafiğinin ölçeğini 100.000'e zorlar
     (log eksende mumlar düz çizgi, çift dokunuş kurtarmaz).
  S6 PAZAR MUMU (544-b d1, K1 karesi 11-01) — `SKFiyatGrafigi` grafiğe yalnız YÜKLÜ piyasanın mumlarını verir:
     `mumlar` = `yukluSembol == sembol ? yuklenenMumlar : []`, TradingChart çağrısı `candles: mumlar`. Yoksa pazar
     değiştiği an eski piyasanın mumları yeni sembol adıyla yazılır, yeni mumlar aynı sayıyla gelince yalnız son mum
     değişir (ETH grafiği BTC fiyatında düz). 549'un SKTrainGrafigi'de kapattığı hatanın Terminal ikizi.
  S7 YENİDEN HESAP (544-d, denetim D1) — `applyOptions` sonrası çizim bir sonraki karede ölçeklenir ama fiyat
     aralığı o kareye dek eski kalır; araya giren sorgu (bant katmanı `cevirici.y`) eski y'yi okur (ölçüldü:
     `olcek_yeniden_hesap_544d_olcum.py`, paketin kendi JS'i, WebKit). `olcegiKapsa` sağlayıcıyı iki seriye yazdıktan SONRA,
     `olcegiBildir()`den ÖNCE `if let son = yaziliSonMum { sonMumuYenidenYaz(son) }` der. `sonMumuYenidenYaz`
     seride duran son mumu AYNI değerle `update` eder (alan: `son.close`, mum: `mumVerisi(son)`); `setData` yok
     (zoom'u sıfırlar), `autoScale` yok (Terminal'de elle ölçek yasak değil, sıfırlanmaz). `yaziliSonMum` YALNIZ
     iki yazım yolunda güncellenir: `setData` → `candles.last`, `updateLast` → `candle` (eski mum yeniden
     yazılırsa fiyat geri gider).

Kök: `SK_OLCEK_KOK` (mutasyon sınavı geçici kopyayı verir), yoksa repo.
"""
from __future__ import annotations

import hashlib
import json
import math
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
KOK = Path(os.environ.get("SK_OLCEK_KOK") or REPO)
CH = KOK / "CryptoHighway/NewComponents/Crypto/TradingChart.swift"
TDUR = KOK / "CryptoHighway/SK/Terminal/SKTerminalDurumu.swift"
TKOK = KOK / "CryptoHighway/SK/Terminal/SKTerminalKoku.swift"
TFG = KOK / "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift"
PROBE = Path(__file__).resolve().parent / "olcek_kapsam_544b_probe.swift"
JSC = Path("/System/Library/Frameworks/JavaScriptCore.framework/Versions/Current/Helpers/jsc")
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

# Vakalar: çizgi fiyatları (dize: probe "nan"/"inf" okur) → beklenen aralık (elle).
VAKALAR: list[tuple[list[str], list[float] | None]] = [
    ([], None),
    (["77.618"], [77.618, 77.618]),
    (["77.618", "77.462", "77.54"], [77.462, 77.618]),           # Terminal TP · SL · ENTRY
    (["0.00001234", "0.00001301"], [0.00001234, 0.00001301]),     # küçük fiyat (e gösterimi)
    (["104250.5", "98000"], [98000.0, 104250.5]),
    (["0", "-5", "nan", "inf", "-inf"], None),                    # K4: hiçbiri geçerli değil
    (["0", "80.1", "nan", "79.9", "inf"], [79.9, 80.1]),          # K4: geçersizler düşer
]
# Taban ölçekler: seri verisinin LWC'deki cevabı (`baseImplementation()`).
TABANLAR = [
    {"priceRange": {"minValue": 77.50, "maxValue": 77.58}},
    {"priceRange": {"minValue": 70.0, "maxValue": 90.0}, "margins": {"above": 4, "below": 7}},
    {"priceRange": {"minValue": 0.0000125, "maxValue": 0.0000128}},
    {"priceRange": {"minValue": 100000, "maxValue": 101000}},
    None,
    {"priceRange": None},
]


def yorumsuz(t: str) -> str:
    return re.sub(r"//[^\n]*", "", t)


def bosluksuz(s: str) -> str:
    return re.sub(r"\s+", "", s)


def govde(t: str, imza: str) -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    i = t.index("{", i)
    d = 0
    for j in range(i, len(t)):
        d += {"{": 1, "}": -1}.get(t[j], 0)
        if d == 0:
            return t[i:j + 1]
    return None


def saf_blok(t: str) -> str | None:
    m = re.search(r"// OLCEK-KAPSAM-SAF:BAS\n(.*?)// OLCEK-KAPSAM-SAF:SON", t, re.S)
    return m.group(1) if m else None


def probe(yasa: dict[str, list[str]], saf: str) -> dict | None:
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    ozet = hashlib.sha256(saf.encode() + PROBE.read_bytes()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-olcek-544b-{ozet}"
    with tempfile.TemporaryDirectory(prefix="sk-544b-") as d:
        if not onbellek.is_file():
            (Path(d) / "saf.swift").write_text(saf, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(Path(d) / "saf.swift"), str(PROBE),
                                    "-o", str(cikti)], capture_output=True, text=True, env=env, timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["S4"].append(f"swiftc koşmadı: {e}")
                return None
            if r.returncode != 0:
                h = [l for l in r.stderr.splitlines() if "error:" in l] or r.stderr.strip().splitlines() or ["?"]
                yasa["S4"].append(f"probe derlenmedi: {h[0][-220:]}")
                return None
            cikti.replace(onbellek)
        g = Path(d) / "girdi.json"
        g.write_text(json.dumps([v for v, _ in VAKALAR]), encoding="utf-8")
        k = subprocess.run([str(onbellek), str(g)], capture_output=True, text=True, timeout=120)
    if k.returncode != 0:
        yasa["K4"].append(f"probe çöktü ({k.returncode}): {k.stderr.strip()[-200:]}")
        return None
    return json.loads(k.stdout)


def jsc(yasa: dict[str, list[str]], betikler: list[str]) -> list | None:
    if not JSC.is_file():
        yasa["K1"].append(f"ölçülemedi: jsc yok ({JSC})")
        return None
    kod = ("var B=" + json.dumps(betikler) + ";var T=" + json.dumps(TABANLAR) + ";var o=[];"
           "for(var i=0;i<B.length;i++){var s=[];var f;try{f=eval('('+B[i]+')');}catch(e){o.push('derlenmedi: '+e);continue;}"
           "for(var j=0;j<T.length;j++){var t=T[j]===null?null:JSON.parse(JSON.stringify(T[j]));"
           "try{s.push(f(function(){return t;}));}catch(e){s.push('hata: '+e);}}o.push(s);}"
           "print(JSON.stringify(o));")
    with tempfile.NamedTemporaryFile("w", suffix=".js", delete=False, encoding="utf-8") as f:
        f.write(kod)
    try:
        r = subprocess.run([str(JSC), f.name], capture_output=True, text=True, timeout=60)
    finally:
        os.unlink(f.name)
    if r.returncode != 0:
        yasa["K1"].append(f"jsc koşmadı: {(r.stderr or r.stdout).strip()[-200:]}")
        return None
    return json.loads(r.stdout)


def yakin(a: float, b: float) -> bool:
    return math.isclose(a, b, rel_tol=1e-12, abs_tol=0.0)


def davranis(yasa: dict[str, list[str]], t: str) -> None:
    saf = saf_blok(t)
    if saf is None:
        yasa["S4"].append("TradingChart: OLCEK-KAPSAM-SAF:BAS…SON bloğu yok")
        return
    kod = yorumsuz(saf)
    if re.search(r"^\s*import ", kod, re.M) or re.search(r"\b(LightweightCharts|AutoscaleInfo\w*|SeriesApi)\b", kod):
        yasa["S4"].append("saf blok içe aktarma / LightweightCharts türü taşıyor")
    out = probe(yasa, saf)
    if out is None:
        return
    vakalar = out.get("vakalar", [])
    if len(vakalar) != len(VAKALAR):
        yasa["K4"].append(f"probe {len(vakalar)} cevap · {len(VAKALAR)} vaka")
        return
    sonuc = jsc(yasa, [v["betik"] for v in vakalar])
    if sonuc is None:
        return
    for (girdi, bek), v, s in zip(VAKALAR, vakalar, sonuc):
        a = v["aralik"]
        if (a is None) != (bek is None) or (a is not None and not (yakin(a[0], bek[0]) and yakin(a[1], bek[1]))):
            yasa["K4"].append(f"{girdi}: aralık {a} · beklenen {bek}")
        if isinstance(s, str):
            yasa["K1"].append(f"{girdi}: {s[:160]}")
            continue
        if bek is None and v["betik"] != out.get("ozdes"):
            yasa["K2"].append(f"{girdi}: geçerli çizgi yok ama metin özdeş değil: {v['betik'][:80]}")
        for taban, r in zip(TABANLAR, s):
            if isinstance(r, str):
                yasa["K1"].append(f"{girdi} taban {taban}: {r[:160]}")
                continue
            if bek is None or taban is None or not taban.get("priceRange"):
                if r != taban:
                    yasa["K2" if bek is None else "K3"].append(f"{girdi} taban {taban}: sonuç {r} (taban aynen dönmeli)")
                continue
            pr = (r or {}).get("priceRange") or {}
            lo, hi = pr.get("minValue"), pr.get("maxValue")
            b = taban["priceRange"]
            if lo is None or hi is None or not (yakin(lo, min(b["minValue"], bek[0])) and yakin(hi, max(b["maxValue"], bek[1]))):
                yasa["K1"].append(f"{girdi} taban {b}: sonuç [{lo}, {hi}] · beklenen "
                                  f"[{min(b['minValue'], bek[0])}, {max(b['maxValue'], bek[1])}]")
            if r.get("margins") != taban.get("margins"):
                yasa["K1"].append(f"{girdi}: kenar payı değişti {taban.get('margins')} → {r.get('margins')}")


def kaynak(yasa: dict[str, list[str]], t: str) -> None:
    k = yorumsuz(t)
    uygula = govde(k, "func fiyatCizgileriniUygula(")
    if not uygula:
        yasa["S1"].append("fiyatCizgileriniUygula yok")
    else:
        g = bosluksuz(uygula)
        if not g.endswith("olcegiKapsa(istenen.filter(\\.olcegeGirer).map(\\.fiyat))}"):
            yasa["S1"].append("fiyatCizgileriniUygula farkın SONUNDA olcegiKapsa(istenen.filter(\\.olcegeGirer).map(\\.fiyat)) demiyor")
    kapsa = govde(k, "func olcegiKapsa(")
    if not kapsa:
        yasa["S2"].append("olcegiKapsa yok")
        return
    g = bosluksuz(kapsa)
    for parca, neden in (("ifaralik==nil&&olcekBetigi==nil{return}", "çizgi hiç olmadıysa sağlayıcı kurulmamalı"),
                         ("guardbetik!=olcekBetigielse{return}", "aynı metin yeniden yazılıyor (köprü yükü)"),
                         ("olcekBetigi=betik", "son metin saklanmıyor"),
                         ("olcegiBildir()", "bant katmanı ölçek değişimini duymuyor"),
                         ("varopts=AreaSeriesOptions()opts.autoscaleInfoProvider=saglayiciseries.applyOptions(options:opts)",
                          "alan serisi kapsanmıyor"),
                         ("varopts=CandlestickSeriesOptions()opts.autoscaleInfoProvider=saglayicimumSerisi.applyOptions(options:opts)",
                          "mum serisi kapsanmıyor")):
        if parca not in g:
            yasa["S2"].append(neden)
    if "AutoscaleInfoProvider(.javaScript(betik))" not in g:
        yasa["S3"].append("sağlayıcı .javaScript ile kurulmuyor")
    if ".closure" in g:
        yasa["S3"].append(".closure sağlayıcı (prompt köprüsü)")
    yer = []
    for p in sorted((KOK / "CryptoHighway").rglob("*.swift")):
        if "autoscaleInfoProvider" in yorumsuz(p.read_text(encoding="utf-8", errors="replace")) and p != CH:
            yer.append(str(p.relative_to(KOK)))
    if yer:
        yasa["S3"].append(f"autoscaleInfoProvider TradingChart dışında: {yer}")


def pazar(yasa: dict[str, list[str]]) -> None:
    if not TDUR.is_file() or not TKOK.is_file():
        yasa["S5"].append("ölçülemedi: SKTerminalDurumu / SKTerminalKoku yok")
        return
    dur = bosluksuz(yorumsuz(TDUR.read_text(encoding="utf-8")))
    for alan in ("tpMetni", "slMetni"):
        # X286 · B108: aynı didSet açılış reddi bandını da siler (`; if … bant.girdiDegisti()`); ilk ifade formSembolu kalır.
        if not re.search(r'var' + alan + r'=""\{didSet\{formSembolu=sembol(\}\}|;)', dur):
            yasa["S5"].append(f"SKTerminalDurumu.{alan} yazılınca formSembolu = sembol değil")
    if "private(set)varformSembolu=" not in dur:
        yasa["S5"].append("SKTerminalDurumu.formSembolu yok (ya da dışarıdan yazılabilir)")
    oniz = govde(yorumsuz(TKOK.read_text(encoding="utf-8")), "static func onizleme(")
    if not oniz:
        yasa["S5"].append("SKTerminalCizgiler.onizleme yok")
        return
    g = bosluksuz(oniz)
    i, j = g.find("guardd.formSembolu==d.sembolelse{returnc}"), g.find('id:"form.tp"')
    if i < 0:
        yasa["S5"].append("onizleme form çizgilerini pazara bakmadan üretiyor (eski pazarın TP/SL'si yeni ölçeği ezer)")
    elif j < 0 or i > j or g.find('id:"form.sl"') < i:
        yasa["S5"].append("pazar kapısı form çizgilerinden ÖNCE değil")


def pazar_mumu(yasa: dict[str, list[str]]) -> None:
    if not TFG.is_file():
        yasa["S6"].append("ölçülemedi: SKFiyatGrafigi yok")
        return
    g = bosluksuz(yorumsuz(TFG.read_text(encoding="utf-8")))
    if "privatevarmumlar:[Candle]{yukluSembol==sembol?yuklenenMumlar:[]}" not in g:
        yasa["S6"].append("SKFiyatGrafigi.mumlar yüklü piyasaya bağlı değil (eski piyasanın mumları yeni sembole yazılır)")
    if "TradingChart(candles:mumlar," not in g or "candles:yuklenenMumlar" in g:
        yasa["S6"].append("TradingChart çağrısı süzülmüş `mumlar`ı almıyor")


def yeniden_hesap(yasa: dict[str, list[str]], t: str) -> None:
    k = yorumsuz(t)
    g = bosluksuz(k)
    if "varyaziliSonMum:Candle?" not in g:
        yasa["S7"].append("yaziliSonMum yok")
    kapsa = bosluksuz(govde(k, "func olcegiKapsa(") or "")
    tetik = "ifletson=yaziliSonMum{sonMumuYenidenYaz(son)}"
    i, a, b = kapsa.find(tetik), kapsa.rfind("applyOptions(options:opts)"), kapsa.rfind("olcegiBildir()")
    if i < 0:
        yasa["S7"].append("olcegiKapsa ölçeği eşzamanlı yeniden hesaplatmıyor (bant katmanı eski y'yi okur, OFFLINE'da düzelmez)")
    elif not (a < i < b):
        yasa["S7"].append("yeniden hesap sağlayıcı yazımından SONRA, olcegiBildir()'den ÖNCE değil")
    yaz = bosluksuz(govde(k, "func sonMumuYenidenYaz(") or "")
    if not yaz:
        yasa["S7"].append("sonMumuYenidenYaz yok")
    else:
        if "series?.update(bar:AreaData(time:.utc(timestamp:son.openTime+tzOffset),value:son.close))" not in yaz:
            yasa["S7"].append("alan serisi son mumu aynı değerle yeniden yazmıyor")
        if "mumSerisi?.update(bar:Self.mumVerisi(son))" not in yaz:
            yasa["S7"].append("mum serisi son mumu yeniden yazmıyor")
        if "setData" in yaz:
            yasa["S7"].append("yeniden hesap setData ile (zoom sıfırlanır)")
    for ad, govdesi in (("olcegiKapsa", kapsa), ("sonMumuYenidenYaz", yaz)):
        if "autoScale" in govdesi:
            yasa["S7"].append(f"{ad} autoScale yazıyor (elle ölçek sıfırlanır)")
    sd = bosluksuz(govde(k, "func setData(candles:") or "")
    ul = bosluksuz(govde(k, "func updateLast(candle:") or "")
    if "yaziliSonMum=candles.last" not in sd:
        yasa["S7"].append("setData yazdığı son mumu kaydetmiyor")
    if "yaziliSonMum=candle" not in ul:
        yasa["S7"].append("updateLast yazdığı mumu kaydetmiyor (eski mum yeniden yazılır)")
    if g.count("yaziliSonMum=") != 2:
        yasa["S7"].append(f"yaziliSonMum {g.count('yaziliSonMum=')} yerde yazılıyor (yalnız setData + updateLast)")


def main() -> int:
    yasa: dict[str, list[str]] = {a: [] for a in ("K1", "K2", "K3", "K4", "S1", "S2", "S3", "S4", "S5", "S6", "S7")}
    if not CH.is_file():
        print(f"🔴 olcek_kapsam_544b: ölçülemedi — {CH} yok")
        return 1
    t = CH.read_text(encoding="utf-8")
    davranis(yasa, t)
    kaynak(yasa, t)
    yeniden_hesap(yasa, t)
    pazar(yasa)
    pazar_mumu(yasa)
    hata = [(a, s) for a, l in yasa.items() for s in l]
    if hata:
        for a, s in hata:
            print(f"🔴 {a} · {s}")
        return 1
    print(f"✅ olcek_kapsam_544b: K jsc {len(VAKALAR)} vaka × {len(TABANLAR)} taban (kapsama · özdeş · boş taban · "
          f"geçersiz fiyat) · S çağrı · çizgisiz grafikte sağlayıcı yok · köprüsüz · yalnız TradingChart · form çizgisi ve mumlar yalnız kendi pazarında · çizgi değişince ölçek "
          f"aynı turda yeniden hesaplanır")
    return 0


if __name__ == "__main__":
    sys.exit(main())
