#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""EKSEN JS NÖBETİ — N6 · K6 · I-K6-3 (2026-10-08, dal sk-k6-grafik).

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
TF 2009 K6: TR ekranda grafik ekseni `84750.00` (gruplamasız, noktalı) —
`TradingChart` LightweightCharts'a `localization` vermiyordu, kütüphanenin
varsayılanı basıyordu. Eksen artık `SKEksenJS` (TradingChart.swift) JS metniyle
biçimlenir: WKWebView içinde, köprüsüz (K6-c). Swift bu metni ÜRETİR, JS onu
KOŞAR — ikisinin kuralı (`SKSayi.eksen`, Server `eksenSayisi`) ancak JS'i
gerçek motorda koşarak sınanır. `jsc` (macOS JavaScriptCore) WKWebView'in
motorudur; metin kütüphanenin yaptığı gibi `options.localization.
priceFormatter = <metin>;` ifadesine gömülerek koşulur.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  N6 · JS       — Swift'in ürettiği biçimleyici (dil × hane 0…8) `jsc`de:
                  Server `sayi-vektorleri.json` `eksen` satırları EN+TR birebir;
                  `fiyat` satırları (hane = `SKEksenJS.hane(son kapanış)`) EN+TR
                  birebir; SÜPÜRME ≥ 3000 değer: Python kesin değer kuralı VE
                  Swift `SKSayi.eksen` ile birebir; NaN → `—`; `$` yok.
  N6 · BAĞ      — TradingChart: `dil` varsayılansız; kurulurken
                  yerel (`LocalizationOptions(locale:)`), biçimleyici
                  YÜKLEMEDE `eksenUygula` (kurulumda JS işlevi → WKError 5,
                  `grafik_yukleme_guard`); `eksenUygula`
                  hem `priceFormat` (precision = hane, minMove = 10^-hane) hem
                  `localization` yazar, `setData` son kapanışla, `updateUIView` dil farkında çağırır; dosyada
                  `.closure` yok. Her `TradingChart(` çağrısı `dil:
                  AppLocale.paraDili` verir. `SKMumGrafigi` son fiyatı
                  `SKSayi.fiyatSayisi(…, dil:)` ile basar, sağ payı ÖLÇER.
  Ö  · ÖZ-SINAV — karşılaştırıcı bozuk beklentiyi yakalar; vakum: blok, eksen
                  ≥ 5, fiyat ≥ 6 satır, çağrı ≥ 3.

Çıkış: 0 yeşil · 1 sapma · 2 ölçülemedi (ölçülemedi ≠ temiz).
Mutasyon sınavı: `python3 tools/numbers/eksen_js_mutasyon.py`.
"""
from __future__ import annotations

import hashlib
import json
import math
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sk_sayi_vektor_guard import bitler, kural_sayi, supurme_girdisi  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
TC = UYG / "NewComponents/Crypto/TradingChart.swift"
MUM = UYG / "SK/Bilesen/SKMumGrafigi.swift"
KAYNAKLAR = [UYG / "SK/Cekirdek/SKSayi.swift",
             UYG / "SK/Cekirdek/SKSanalDolar.swift",
             UYG / "Extensions&Enums/SymbolFormatting.swift",
             UYG / "Utils/BuyukHarf.swift"]
PROBE = KOK / "tools/numbers/eksen_js_probe.swift"
VEKTOR = KOK / "tools/numbers/sayi-vektorleri.json"   # ayna: sk_sayi_vektor_guard (A)
JSC = Path("/System/Library/Frameworks/JavaScriptCore.framework/Versions/Current/Helpers/jsc")
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
BAS, SON = "// EKSEN-JS-SAF:BAS", "// EKSEN-JS-SAF:SON"
ALT = {"eksen": 5, "fiyat": 6}
SUPURME_ALT = 3000
CAGRI_ALT = 3


def tr(s: str) -> str:
    return s.translate(str.maketrans({",": ".", ".": ","}))


def saf_blok() -> tuple[str | None, str]:
    t = TC.read_text(encoding="utf-8")
    if t.count(BAS) != 1 or t.count(SON) != 1 or t.index(BAS) > t.index(SON):
        return None, f"{TC.name}: `{BAS}` … `{SON}` tek ve sıralı değil"
    blok = t[t.index(BAS): t.index(SON)]
    yasak = [k for k in ("import ", "LocalizationOptions", "PriceFormat", "LightweightCharts") if k in
             re.sub(r"//[^\n]*", "", blok)]
    if yasak:
        return None, f"saf blok kütüphane türü taşıyor: {yasak}"
    return "import Foundation\n" + blok, ""


def swift_olcumu(blok: str, girdi: dict) -> tuple[dict | None, str]:
    swiftc = shutil.which("swiftc")
    if not swiftc:
        p = subprocess.run(["xcrun", "-f", "swiftc"], capture_output=True, text=True,
                           env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
        swiftc = p.stdout.strip() if p.returncode == 0 else None
    if not swiftc:
        return None, "swiftc bulunamadı (DEVELOPER_DIR?)"
    eksik = [str(k) for k in KAYNAKLAR + [PROBE] if not k.is_file()]
    if eksik:
        return None, f"kaynak yok: {eksik}"
    ozet = hashlib.sha256(blok.encode())
    for k in KAYNAKLAR + [PROBE]:
        ozet.update(k.read_bytes())
    ozet.update(subprocess.run([swiftc, "--version"], capture_output=True, text=True).stdout.encode())
    onbellek = Path(tempfile.gettempdir()) / f"sk-eksenjs-{ozet.hexdigest()[:16]}"
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory() as td:
            saf = Path(td) / "eksen_js_saf.swift"
            saf.write_text(blok, encoding="utf-8")
            main = Path(td) / "main.swift"
            shutil.copy2(PROBE, main)
            gecici = Path(td) / "eksenjs"
            d = subprocess.run([swiftc, *map(str, KAYNAKLAR), str(saf), str(main), "-o", str(gecici)],
                               capture_output=True, text=True,
                               env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
            if d.returncode != 0:
                hata = [l for l in d.stderr.splitlines() if "error:" in l] or d.stderr.strip().splitlines() or [""]
                return None, "swiftc derlemedi: " + hata[0]
            for eski in Path(tempfile.gettempdir()).glob("sk-eksenjs-*"):
                try:
                    eski.unlink()
                except OSError:
                    pass
            shutil.copy2(gecici, onbellek)
            onbellek.chmod(0o755)
    with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False) as f:
        json.dump(girdi, f)
        yol = f.name
    try:
        r = subprocess.run([str(onbellek), yol], capture_output=True, text=True)
    finally:
        os.unlink(yol)
    if r.returncode != 0:
        return None, "probe çöktü: " + (r.stderr.strip().splitlines() or [""])[-1]
    try:
        return json.loads(r.stdout), ""
    except json.JSONDecodeError as e:
        return None, f"probe çıktısı JSON değil: {e}"


def js_olcumu(olcum: dict, eksen: list, fiyat: list, supurme: list) -> tuple[dict | None, str]:
    """Swift'in metinleri, kütüphanenin gömdüğü biçimde `jsc`de koşar."""
    if not JSC.is_file():
        return None, f"jsc yok ({JSC})"
    satir = ["var F={};"]
    for dil in ("en", "tr"):
        satir.append(f"F[{json.dumps(dil)}]=[];")
        for h, metin in enumerate(olcum["bicim"][dil]):
            # LightweightChartsIOS `ChartOptions.optionsScript` ile aynı gömme.
            satir.append("(function(){var options=" + json.dumps({"localization": {"locale": olcum["yerel"][dil]}})
                         + ";options.localization.priceFormatter = " + metin + ";"
                         + f"F[{json.dumps(dil)}][{h}]=options.localization.priceFormatter;}})();")
    satir.append("var E=" + json.dumps(eksen) + ",P=" + json.dumps(fiyat) + ",S=" + json.dumps(supurme) + ";")
    satir.append("function iki(n,h){return [F.en[h](n),F.tr[h](n)];}")
    satir.append("print(JSON.stringify({eksen:E.map(function(r){return iki(r[0],r[1]);}),"
                 "fiyat:P.map(function(r){return iki(r[0],r[1]);}),"
                 "supurme:S.map(function(r){return iki(r[0],r[1]);}),"
                 "nan:iki(NaN,2),sonsuz:iki(Infinity,2)}));")
    with tempfile.NamedTemporaryFile("w", suffix=".js", delete=False, encoding="utf-8") as f:
        f.write("\n".join(satir))
        yol = f.name
    try:
        r = subprocess.run([str(JSC), yol], capture_output=True, text=True)
    finally:
        os.unlink(yol)
    if r.returncode != 0 or not r.stdout.strip():
        return None, "jsc koşmadı: " + ((r.stderr or r.stdout).strip().splitlines() or [""])[-1]
    try:
        return json.loads(r.stdout), ""
    except json.JSONDecodeError as e:
        return None, f"jsc çıktısı JSON değil: {e}"


def karsilastir(tablo: dict, olcum: dict, js: dict, supurme: list) -> list[str]:
    sapma: list[str] = []
    for bolum in ("eksen", "fiyat"):
        bek, olc = tablo[bolum], js.get(bolum, [])
        if len(bek) != len(olc):
            sapma.append(f"N6 JS {bolum}: {len(olc)} ölçüm ≠ {len(bek)} satır")
            continue
        for i, (b, o) in enumerate(zip(bek, olc)):
            for k, dil in enumerate(("en", "tr")):
                if o[k] != b[dil]:
                    sapma.append(f"N6 JS {bolum}[{i}] {b['n']!r} {dil}: {o[k]!r} ≠ {b[dil]!r}")
    olc_s, sw = js.get("supurme", []), olcum.get("swift", [])
    if len(olc_s) != len(supurme) or len(sw) != len(supurme):
        sapma.append(f"N6 JS süpürme: jsc {len(olc_s)} · Swift {len(sw)} ≠ {len(supurme)} girdi")
    else:
        dusen = []
        for (v, h), o, s in zip(supurme, olc_s, sw):
            k = kural_sayi(v, h, h)
            if o != [k, tr(k)] or s != o:
                dusen.append((v, h, o, s, k))
        for v, h, o, s, k in dusen[:6]:
            sapma.append(f"N6 JS süpürme {v!r} hane {h}: jsc {o} · Swift {s} · kesin {k!r}")
        if len(dusen) > 6:
            sapma.append(f"N6 JS süpürme: … toplam {len(dusen)} sapma")
    if js.get("nan") != ["—", "—"] or js.get("sonsuz") != ["—", "—"]:
        sapma.append(f"N6 JS sonlu olmayan: NaN {js.get('nan')} · ∞ {js.get('sonsuz')} ≠ —")
    if any("$" in s for b in ("eksen", "fiyat", "supurme") for r in js.get(b, []) for s in r):
        sapma.append("N6 JS: eksen etiketi `$` taşıyor (eksen ölçektir, K6-a)")
    if olcum.get("yerel") != {"en": "en-US", "tr": "tr-TR"}:
        sapma.append(f"N6 JS yerel: {olcum.get('yerel')} ≠ en-US / tr-TR")
    if [round(a * 10 ** h, 9) for h, a in enumerate(olcum.get("adim", []))] != [1.0] * 9:
        sapma.append(f"N6 JS adım: {olcum.get('adim')} ≠ 10^-hane")
    if olcum.get("haneBos") != 2 or olcum.get("haneNan") != 2:
        sapma.append(f"N6 JS hane (veri yok): {olcum.get('haneBos')}/{olcum.get('haneNan')} ≠ 2")
    return sapma


def yorumsuz(t: str) -> str:
    return re.sub(r"//[^\n]*", "", t)


def bag_denetimi() -> tuple[list[str], int]:
    sapma: list[str] = []
    t = yorumsuz(TC.read_text(encoding="utf-8"))
    if not re.search(r"\n\s*let dil: SKParaDili\s*\n", t):
        sapma.append("N6 BAĞ TradingChart: `let dil: SKParaDili` (varsayılansız) yok")
    if ".closure" in t or "formatter: {" in t:
        sapma.append("N6 BAĞ TradingChart: `.closure` biçimleyici (etiket başına köprü, K6-c)")
    # 10-08 (sk-grafik-sembol): biçimleyici kurulumda DEĞİL, yüklemede — kurulum
    # seçeneklerindeki JS işlevi createChart betiğini function yapıyor, WKWebView
    # taşıyamıyor (WKErrorDomain 5) → grafik hiç çizilmiyordu. Kural
    # `grafik_yukleme_guard` G1/G2'de; burada BAĞ'ın yerini sınar.
    if not re.search(r"options\.localization = LocalizationOptions\(locale: SKEksenJS\.yerel\(dil\)\)", t) or \
            not re.search(r"func lightweightChartsDidLoad\(.*?eksenUygula\(hane: bekleyenHane, dil: dil\)", t, re.S):
        sapma.append("N6 BAĞ TradingChart: kurulumda yerel + yüklemede `eksenUygula` yok")
    m = re.search(r"func eksenUygula\(hane: Int, dil: SKParaDili\) \{(.*?)\n        \}", t, re.S)
    if not m or "SKEksenJS.fiyatBicimi(hane: hane)" not in m.group(1) \
            or "SKEksenJS.yerellestirme(hane: hane, dil: dil, gizle: eksenGizle)" not in m.group(1):
        sapma.append("N6 BAĞ TradingChart: `eksenUygula` priceFormat + localization'ı aynı haneyle yazmıyor")
    m = re.search(r"func setData\(candles: \[Candle\]\) \{(.*?)\n        \}", t, re.S)
    if not m or "eksenUygula(hane: SKEksenJS.hane(sonKapanis:" not in m.group(1):
        sapma.append("N6 BAĞ TradingChart: `setData` ekseni son kapanışın hanesiyle kurmuyor")
    if not re.search(r"coordinator\.dil = dil\s*\n", t) or \
            not re.search(r"if let e = coordinator\.eksen, e\.dil != dil \{\s*coordinator\.eksenUygula\(hane: e\.hane, dil: dil\)", t):
        sapma.append("N6 BAĞ TradingChart: dil değişimi eksene yazılmıyor (`updateUIView` → `eksenUygula`)")
    if "precision: Double(hane), minMove: enKucukAdim(hane: hane)" not in t:
        sapma.append("N6 BAĞ TradingChart: priceFormat precision/minMove aynı haneden değil")
    if "priceFormatter: .javaScript(bicimleyici(hane: hane, dil: dil, gizle: gizle))" not in t:
        sapma.append("N6 BAĞ TradingChart: priceFormatter `SKEksenJS.bicimleyici` JS metni değil")
    cagri = 0
    for p in sorted(UYG.rglob("*.swift")):
        if p == TC:
            continue
        s = yorumsuz(p.read_text(encoding="utf-8", errors="replace"))
        for m in re.finditer(r"\bTradingChart\s*\(", s):
            cagri += 1
            arg = s[m.end(): m.end() + 400]
            if not re.match(r"[^)]*?\bdil: AppLocale\.paraDili\b", arg, re.S):
                satir = s[: m.start()].count("\n") + 1
                sapma.append(f"N6 BAĞ çağrı {p.relative_to(UYG)}:{satir}: `dil: AppLocale.paraDili` yok")
    if cagri < CAGRI_ALT:
        sapma.append(f"N6 BAĞ: {cagri} `TradingChart(` çağrısı < {CAGRI_ALT} (vakum)")
    u = yorumsuz(MUM.read_text(encoding="utf-8"))
    if "SKSayi.fiyatSayisi(son.close, dil: dil)" not in u or "SKPiyasaBicim.fiyat(" in u:
        sapma.append("N6 BAĞ SKMumGrafigi: son fiyat `SKSayi.fiyatSayisi(…, dil:)` değil")
    if "let dil = AppLocale.paraDili" not in u:
        sapma.append("N6 BAĞ SKMumGrafigi: dil uygulamadan okunmuyor")
    if re.search(r"sagPay: CGFloat = \d", u) or ".measure(in:" not in u:
        sapma.append("N6 BAĞ SKMumGrafigi: sağ pay sabit — etiket ölçülmüyor (TR 9 karakter kırpılır)")
    return sapma, cagri


def gizle_denetimi(olcum: dict) -> list[str]:
    """X102: fiyat çizgisi etiketinin arkasına düşen YUVARLAK eksen sayısı boş; çizginin kendi etiketi ve yuvarlak olmayan
    değer (canlı fiyat, artı imleci) aynen; kural yokken metin bayt aynı."""
    sapma: list[str] = []
    if olcum.get("gizleBos") is not True:
        sapma.append("N6 JS X102 gizleme boşken biçimleyici bayt aynı değil (öteki grafikler değişir)")
    if abs(float(olcum.get("gizleOran", 0)) - 0.01235) > 1e-12:
        sapma.append(f"N6 JS X102 oran 4 anlamlı basamağa yukarı yuvarlanmıyor: {olcum.get('gizleOran')}")
    beklenen = [(75400, ""), (76200, ""), (75358.35, "75,358.35"), (76338.23, "76,338.23"), (75400.12, "75,400.12"),
                (76000, "76,000.00"), (74800, "74,800.00"), (74700, ""), (73400, "73,400.00")]
    js = "var f=" + olcum["gizle"] + ";print(JSON.stringify(" + json.dumps([v for v, _ in beklenen]) + ".map(function(p){return f(p);})));"
    with tempfile.NamedTemporaryFile("w", suffix=".js", delete=False, encoding="utf-8") as f:
        f.write(js)
        yol = f.name
    try:
        r = subprocess.run([str(JSC), yol], capture_output=True, text=True)
    finally:
        os.unlink(yol)
    try:
        cikan = json.loads(r.stdout)
    except json.JSONDecodeError:
        return sapma + [f"N6 JS X102 gizleme jsc koşmadı: {(r.stderr or r.stdout).strip()[-160:]}"]
    for (v, b), c in zip(beklenen, cikan):
        if c != b:
            sapma.append(f"N6 JS X102 gizleme {v}: «{c}» ≠ «{b}»")
    return sapma


def canli_denetimi(olcum: dict) -> list[str]:
    """X208: LWC'nin son değer etiketi (canlı fiyat) de gizleme merkezidir. Swift'in saydığı gizli yuvarlak sayılar
    (`gizliYuvarlaklar`) jsc'de biçimleyicinin boş yazdıklarıyla BİREBİR (aday ızgarası Swift'ten bağımsız, ondalık
    sabitten, 10 kat ince); canlı etiketin kendisi (yuvarlak olsa da) asla boş değil; yeniden yazma kapısı vektörleri."""
    sapma: list[str] = []
    vakalar = olcum.get("canli") or []
    if len(vakalar) < 8:
        return [f"N6 JS X208 canlı vaka vakum: {len(vakalar)} < 8"]
    js = ["var V=[];"]
    for v in vakalar:
        L, r = v["L"], v["r"]
        alt, ust = L * (1 - r), L * (1 + r)
        us = math.floor(math.log10(alt)) - 4  # Swift'ten bir basamak ince
        n0, n1 = math.ceil(alt / 10 ** us) - 2, math.floor(ust / 10 ** us) + 2
        js.append("(function(){var f=" + v["js"] + ",g=[];for(var n=" + str(n0) + ";n<=" + str(n1) + ";n++){var p=Number(n+'e" + str(us) + "');"
                  "if(f(p)==='')g.push(p);}V.push({g:g,l:f(" + repr(L) + ")});})();")
    js.append("print(JSON.stringify(V));")
    with tempfile.NamedTemporaryFile("w", suffix=".js", delete=False, encoding="utf-8") as f:
        f.write("".join(js))
        yol = f.name
    try:
        r = subprocess.run([str(JSC), yol], capture_output=True, text=True)
    finally:
        os.unlink(yol)
    try:
        cikan = json.loads(r.stdout)
    except json.JSONDecodeError:
        return [f"N6 JS X208 jsc koşmadı: {(r.stderr or r.stdout).strip()[-160:]}"]
    bos_olmayan = 0
    for v, c in zip(vakalar, cikan):
        if [float(x) for x in v["gizli"]] != [float(x) for x in c["g"]]:
            sapma.append(f"N6 JS X208 canlı {v['L']} @ {v['r']}: Swift gizli {v['gizli']} ≠ jsc {c['g']}")
        if not c["l"]:
            sapma.append(f"N6 JS X208 canlı etiketin kendisi boş: {v['L']}")
        bos_olmayan += bool(c["g"])
    if bos_olmayan < 6:
        sapma.append(f"N6 JS X208 vakum: yalnız {bos_olmayan} vakada gizlenen sayı var")
    beklenen2 = [(68100, "68,100.00"), (68203.17, "68,203.17"), (68110, ""), (68040, ""), (68200, ""), (68250, ""),
                 (68300, "68,300.00"), (67900, "67,900.00")]
    js2 = "var f=" + olcum.get("ikiMerkez", "null") + ";print(JSON.stringify(" + json.dumps([v for v, _ in beklenen2]) + ".map(function(p){return f(p);})));"
    with tempfile.NamedTemporaryFile("w", suffix=".js", delete=False, encoding="utf-8") as f:
        f.write(js2)
        yol2 = f.name
    try:
        r2 = subprocess.run([str(JSC), yol2], capture_output=True, text=True)
    finally:
        os.unlink(yol2)
    try:
        for (v, b), c in zip(beklenen2, json.loads(r2.stdout)):
            if c != b:
                sapma.append(f"N6 JS X208 çizgi + canlı iki merkez {v}: «{c}» ≠ «{b}»")
    except json.JSONDecodeError:
        sapma.append(f"N6 JS X208 iki merkez jsc koşmadı: {(r2.stderr or r2.stdout).strip()[-160:]}")
    if olcum.get("canliYaz") != [True, False, False, True, True, True, True, True]:
        sapma.append(f"N6 JS X208 yeniden yazma kapısı: {olcum.get('canliYaz')} ≠ [nil→yaz, aynı→yazma, küme aynı→yazma, yuvarlak→yaz, küme değişti→yaz, oran bozuk→yaz, yuvarlak canlı→yaz ×2]")
    return sapma


def canli_bag_denetimi() -> list[str]:
    """X208 BAĞ: canlı fiyat merkez listesinde; çizgisiz grafikte de ölçülür; canlı tikte yalnız kapı açılınca."""
    sapma: list[str] = []
    t = yorumsuz(TC.read_text(encoding="utf-8"))
    m = re.search(r"func eksenGizlemeyiOlc\(\) \{(.*?)\n        \}", t, re.S)
    # X255: merkez `etiketMerkezi` — canlı uçta son yazılan mum (`yaziliSonMum?.close`), geçmişe kaydırılmışken etiketin
    # durduğu görünür son mum (x255_grafik_eksen_guard G2 o işlevi ölçer).
    if not m or ("yaziliSonMum?.close" not in m.group(1) and "let canli = etiketMerkezi" not in m.group(1)) \
            or "+ (canli.map" not in m.group(1):
        sapma.append("N6 BAĞ X208: `eksenGizlemeyiOlc` canlı fiyatı (son değer etiketi) merkez almıyor")
    m = re.search(r"func setData\(candles: \[Candle\]\) \{(.*?)\n        \}", t, re.S)
    if not m or not re.search(r"\n\s*DispatchQueue\.main\.async \{ \[weak self\] in self\?\.eksenGizlemeyiOlc\(\) \}", m.group(1)) \
            or "cizgiler.isEmpty" in m.group(1):
        sapma.append("N6 BAĞ X208: `setData` gizlemeyi koşulsuz ölçmüyor (çizgisiz grafik)")
    m = re.search(r"func updateLast\(candle: Candle\) \{(.*?)\n        \}", t, re.S)
    if not m or "SKEksenJS.canliYenidenYazilir(yazili: yazilanCanli, yeni: candle.close, oran: eksenGizle.oran)" not in m.group(1):
        sapma.append("N6 BAĞ X208: `updateLast` canlı merkezi kapıdan geçirmiyor")
    m = re.search(r"func fiyatCizgileriniUygula\(.*?\{(.*?)\n        \}", t, re.S)
    if not m or "if degisti { DispatchQueue.main.async" not in m.group(1):
        sapma.append("N6 BAĞ X208: çizgi ölçümü her güncellemede (iki köprü turu × tik)")
    return sapma


def main() -> int:
    if not VEKTOR.is_file():
        print(f"🔴 ÖLÇÜLEMEDİ: vektör aynası yok ({VEKTOR.relative_to(KOK)})")
        return 2
    tablo = json.loads(VEKTOR.read_bytes())
    if any(len(tablo.get(b, [])) < n for b, n in ALT.items()):
        print(f"🔴 ÖLÇÜLEMEDİ (Ö vakum): eksen/fiyat satırı tabanın altında {ALT}")
        return 2
    blok, hata = saf_blok()
    if blok is None:
        print(f"🔴 N6 BAĞ: {hata}")
        return 1
    supurme = [[v, mn] for v, mn, mx in supurme_girdisi()
               if mn == mx and mx <= 8 and math.isfinite(v) and abs(v) < 1e21]
    if len(supurme) < SUPURME_ALT:
        print(f"🔴 ÖLÇÜLEMEDİ (Ö vakum): süpürme {len(supurme)} < {SUPURME_ALT}")
        return 2
    olcum, hata = swift_olcumu(blok, {"fiyat": [bitler(r["n"]) for r in tablo["fiyat"]],
                                      "supurme": [[bitler(v), h] for v, h in supurme]})
    if olcum is None:
        print(f"🔴 ÖLÇÜLEMEDİ: {hata}")
        return 2
    eksen = [[r["n"], r["hane"]] for r in tablo["eksen"]]
    fiyat = [[r["n"], h] for r, h in zip(tablo["fiyat"], olcum["fiyatHane"])]
    js, hata = js_olcumu(olcum, eksen, fiyat, supurme)
    if js is None:
        print(f"🔴 ÖLÇÜLEMEDİ: {hata}")
        return 2
    # Ö — karşılaştırıcı kör değil.
    bozuk = json.loads(json.dumps(tablo))
    bozuk["eksen"][0]["tr"] = "83280.00"
    oz = karsilastir(bozuk, olcum, js, supurme)
    if not any(s.startswith("N6 JS eksen[0]") for s in oz):
        print("🔴 ÖLÇÜLEMEDİ (Ö öz-sınav): karşılaştırıcı kör")
        return 2
    sapma = karsilastir(tablo, olcum, js, supurme)
    sapma += gizle_denetimi(olcum)
    sapma += canli_denetimi(olcum)
    sapma += canli_bag_denetimi()
    bag, cagri = bag_denetimi()
    sapma += bag
    if sapma:
        print(f"🔴 EKSEN JS SAPMA ({len(sapma)})")
        for s in sapma:
            print("  ·", s)
        return 1
    print(f"✅ EKSEN JS (jsc) BİREBİR: eksen {len(eksen)} + fiyat {len(fiyat)} satır × EN/TR · "
          f"süpürme {len(supurme)} (kesin değer = Swift SKSayi.eksen = jsc) · NaN/∞ — · `$` yok · "
          f"bağ: TradingChart + {cagri} çağrı + SKMumGrafigi")
    return 0


if __name__ == "__main__":
    sys.exit(main())
