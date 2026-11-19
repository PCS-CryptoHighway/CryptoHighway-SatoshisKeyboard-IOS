#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — Blok 544 (R3 I2 · KARAR 142): Train grafiği ders aralığında mum · hacim · bant katmanı

`SKTrainGrafigi.swift`in saf sunum bloğu (TRAIN-GRAFIK-SAF:BAS…SON, yalnız Foundation) swiftc'de derlenir
ve elle yazılmış tabloya karşı koşar; çağrı/rol/varsayılan yasaları kaynaktan okunur.

  D  DAVRANIŞ (swiftc probe) — `aralikSaniye` (15m 900 · 5m 300 · 1h · 1d · 1w; «1M» ay, «0m», «m», «15», «-5m» → yok) ·
     `aralik(_:)` yalnız geçerli `IV` · `mum` ms → s, fitil gövdeyi kapsamazsa / hacim eksi / taban 0 → düşer ·
     `tik` aynı aralık güncelle (fitil genişler, HACİM KORUNUR) · sonraki aralık yeni mum (taban `floor`, hacim 0) ·
     eski tik / geçmiş yok / fiyat 0 → yok · `konum` + `kirp` (kısmen dışarı kırpılır, tümüyle dışarı yok) ·
     `renkler` OFFLINE iki yön soluk (KARAR 97).
  C  ÇAĞRI — `SK/Train/` altında `SKFiyatGrafigi(` 0 ve `interval: "1m"` 0; dört kalıp (TpSlTur · Cagri · Bolge ·
     Sinyal) TEK `SKTrainGrafigi(` çağırır, aralık dersin sabitinden (`SKTrainGrafikSunum.aralik(baglam.ders.sabitler)`);
     P04 kendi çeviricisini verir; hacim YALNIZ P03'te ve ortalama sunucunun `karar.ortHacim`i.
  G  SARMALAYICI — `SKTrainGrafigi` `TradingChart(`a `.mum`, `interval: aralik`, `fiyatEkseniOlceklenir: false` verir;
     veri `/market/klines` (SKPiyasaServisi.klines), 1m grafik ucu (`getChart`) yok; yeni aralıkta geçmiş yeniden istenir.
  R  ROL (karar (f) · KARAR 145) — P03 aralık tepe/dip ve P02 kanal tepe/dip çizgisi `SKTemaHex.veri` kesik.
  V  VARSAYILAN — `TradingChart` yeni seçenekleri varsayılanda bugünkü davranış (`.alan` · hacim yok · bildirim yok);
     alan serisinin kurulum seçenekleri 10-31 metniyle birebir; pencere kaydı dalı `.alan` dışında (`.mum` · P06 `.cizgi`); Train dışı hiçbir
     `TradingChart(` çağrısı yeni seçenek vermez (CH 1.3 · Terminal · Pro eşliği). 544-d1: her
     `priceScale(priceScaleId:` kimliği `jsDizesi(` ile tırnaklı (paket tırnaksız basar → ReferenceError).
  T  TERMINAL — KARAR 159 (X231): SK Terminal (`SKTerminalKoku` `kaynak: .mum`) gerçek 1 dk mum: `/market/klines` 1m ×300 +
     Candlestick; sarmalın varsayılanı `.alan` (Arena · LSA: AreaSeries + `/market/chart` birebir, `kaynak:` vermez).
  H  DTO — `SKMumDTO` (Launch/Manip) alanları değişmedi; `SKKlineMumDTO` alanları Server `Mum`unda VAR.
  S  SUNUCU — `/market/klines` 15m + 5m aralığını tanır, `{ data: cevap }` döner; dört ders dosyası `IV` sabiti taşır.
  V1 VAKUM — kaynaklar okunur, probe derlenir; okunamayan = 🔴 (bakamadım ≠ ihlal yok).

Server kökü `tools/ortak/sunucu_kok` (tek kapı). Koşum: python3 tools/numbers/sk_train_grafik_544_guard.py
"""
from __future__ import annotations

import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

# `SK_TRAIN_KOK`: mutasyon sınavının geçici kopyası (yalnız `*_mutasyon.py`).
KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TRAIN = UYG / "SK" / "Train"
GRAFIK = TRAIN / "SKTrainGrafigi.swift"
CHART = UYG / "NewComponents" / "Crypto" / "TradingChart.swift"
TERMINAL = UYG / "SK" / "Terminal" / "SKFiyatGrafigi.swift"
PIYASA = UYG / "SK" / "Servis" / "SKPiyasaServisi.swift"
KALIPLAR = {ad: TRAIN / "Kalip" / f"{ad}.swift" for ad in ("SKKalipTpSlTur", "SKKalipCagri", "SKKalipBolge", "SKKalipSinyal")}
PROBE = Path(__file__).resolve().parent / "sk_train_grafik_544_probe.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
ARALIK_CAGRISI = "aralik: SKTrainGrafikSunum.aralik(baglam.ders.sabitler)"
# P11-PLAN §3 I-P11a: tp-sl-tur'da P11 grafiği seçili/turun mumunu çizer; P01/P05 dalı `IV` sabitine AYNEN düşer (birebir).
TPSL_ARALIK = ("aralik: grafikAraligi",
               "guard case .p11(let k)? = kip else { return SKTrainGrafikSunum.aralik(baglam.ders.sabitler) }")

# ── D · elle beklenen tablo ─────────────────────────────────────────────────
SANIYE = ["15m", "5m", "1h", "1d", "1w", "1M", "m", "0m", "15", "", "-5m"]
SANIYE_BEKLENEN = [900, 300, 3600, 86400, 604800, None, None, None, None, None, None]
ARALIK = [None, "15m", "5m", "1M", "15x"]
ARALIK_BEKLENEN = [None, "15m", "5m", None, None]
T0 = 1_700_000_000_000.0
T1 = T0 + 899_999
MUM = [[T0, 100, 110, 95, 105, 12.5, T1],      # geçerli yükselen
       [T0, 100, 104, 95, 105, 1, T1],         # fitil kapanışın altında
       [T0, 100, 110, 101, 105, 1, T1],        # alt fitil açılışın üstünde
       [T0, 100, 110, 95, 105, -1, T1],        # hacim eksi
       [T0, 1, 2, 0, 1, 1, T1],                # taban 0
       [T0, 105, 106, 99, 100, 0, T1]]         # geçerli düşen, hacim 0
MUM_BEKLENEN = [[T0 / 1000, 100, 110, 95, 105, 12.5, T1 / 1000], None, None, None, None,
                [T0 / 1000, 105, 106, 99, 100, 0, T1 / 1000]]
A0 = 1_699_999_200.0  # 900 ve 300'e bölünür
SON = [A0, 100, 110, 95, 105, 12.5, A0 + 899.999]
TIK = [dict(son=SON, fiyat=112.0, simdi=A0 + 300, aralik=900.0),
       dict(son=SON, fiyat=90.0, simdi=A0 + 300, aralik=900.0),
       dict(son=SON, fiyat=106.0, simdi=A0 + 900, aralik=900.0),
       dict(son=SON, fiyat=106.0, simdi=A0 + 3800, aralik=900.0),
       dict(son=None, fiyat=106.0, simdi=A0 + 300, aralik=900.0),
       dict(son=SON, fiyat=0.0, simdi=A0 + 300, aralik=900.0),
       dict(son=SON, fiyat=106.0, simdi=A0 - 100, aralik=900.0),
       dict(son=SON, fiyat=101.0, simdi=A0 + 300, aralik=300.0)]


def _yeni(bas: float, f: float, sn: float) -> list:
    return ["yeni", [bas, f, f, f, f, 0, bas + sn - 0.001]]


TIK_BEKLENEN = [["guncelle", [A0, 100, 112, 95, 112, 12.5, A0 + 899.999]],
                ["guncelle", [A0, 100, 110, 90, 90, 12.5, A0 + 899.999]],
                _yeni(A0 + 900, 106.0, 900.0),
                _yeni((A0 + 3600), 106.0, 900.0),
                ["yok"], ["yok"], ["yok"],
                _yeni(A0 + 300, 101.0, 300.0)]
KONUM = [[100, 40, 240], [10, -30, 240], [300, 260, 240], [50, 50, 240], [230, 250, 240]]
KONUM_BEKLENEN = [[40, 60, [40, 60]], [-30, 40, [0, 10]], [260, 40, None], [50, 1, [50, 1]], [230, 20, [230, 10]]]
RENK = [False, True]
RENK_BEKLENEN = [["V", "Z"], ["S", "S"]]

# ── V · alan serisinin 10-31 (a6812ae1) kurulum metni — birebir ────────────
ALAN_KURULUM = """addAreaSeries(options: AreaSeriesOptions(
    priceFormat: SKEksenJS.fiyatBicimi(hane: bekleyenHane),
    topColor: ChartColor(rawValue: TradingChart.rgba(hex: pendingTint, alpha: 0.3)),
    bottomColor: ChartColor(rawValue: TradingChart.rgba(hex: pendingTint, alpha: 0.0)),
    lineColor: ChartColor(rawValue: pendingTint),
    lineWidth: .two
))"""
ALAN_GUNCELLE = "AreaData(time: .utc(timestamp: candle.openTime + tzOffset), value: candle.close)"


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return "\n".join(re.sub(r"(^|\s)//.*$", "", l) for l in t.splitlines())


def duz(s: str) -> str:
    return re.sub(r"\s+", " ", s).strip()


def bosluksuz(s: str) -> str:
    return re.sub(r"\s+", "", s)


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"{p.name} okunamadı: {e}")
        return ""


def dengeli(t: str, i: int, ac: str = "(", kapa: str = ")") -> str:
    d = 0
    for j in range(i, len(t)):
        if t[j] == ac:
            d += 1
        elif t[j] == kapa:
            d -= 1
            if d == 0:
                return t[i:j + 1]
    return t[i:]


def cagrilar(t: str, ad: str) -> list[str]:
    return [dengeli(t, m.end() - 1) for m in re.finditer(rf"(?<![\w.]){ad}\(", t)]


def saf_blok(t: str) -> str | None:
    m = re.search(r"// TRAIN-GRAFIK-SAF:BAS\n(.*?)// TRAIN-GRAFIK-SAF:SON", t, re.S)
    return m.group(1) if m else None


# ── D ────────────────────────────────────────────────────────────────────────
def davranis(yasa: dict[str, list[str]], grafik: str) -> None:
    saf = saf_blok(grafik)
    if not saf:
        yasa["V1"].append("SKTrainGrafigi: TRAIN-GRAFIK-SAF:BAS…SON bloğu yok")
        return
    kod = yorumsuz(saf)
    if re.search(r"^\s*import (?!Foundation\b)", kod, re.M) or re.search(r"\b(SwiftUI|LightweightCharts|Color|View)\b", kod):
        yasa["D"].append("saf blok Foundation dışı tür/içe aktarma taşıyor")
    kesim = "import Foundation\n" + saf
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    ozet = hashlib.sha256(kesim.encode() + PROBE.read_bytes()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-train-grafik-544-{ozet}"
    girdi = {"saniye": SANIYE, "aralik": ARALIK, "mum": MUM, "tik": TIK, "konum": KONUM, "renk": RENK}
    with tempfile.TemporaryDirectory(prefix="sk-544-") as d:
        if not onbellek.is_file():
            (Path(d) / "saf.swift").write_text(kesim, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(Path(d) / "saf.swift"), str(PROBE),
                                    "-o", str(cikti)], capture_output=True, text=True, env=env, timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return
            if r.returncode != 0:
                h = [l for l in r.stderr.splitlines() if "error:" in l] or r.stderr.strip().splitlines() or ["?"]
                yasa["D"].append(f"probe derlenmedi: {h[0][-220:]}")
                return
            cikti.replace(onbellek)
        g = Path(d) / "girdi.json"
        g.write_text(json.dumps(girdi), encoding="utf-8")
        k = subprocess.run([str(onbellek), str(g)], capture_output=True, text=True, timeout=120)
    if k.returncode != 0:
        yasa["D"].append(f"probe çöktü ({k.returncode}): {k.stderr.strip()[-200:]}")
        return
    out = json.loads(k.stdout)
    for ad, girdi_l, bek in (("saniye", SANIYE, SANIYE_BEKLENEN), ("aralik", ARALIK, ARALIK_BEKLENEN),
                             ("mum", MUM, MUM_BEKLENEN), ("tik", TIK, TIK_BEKLENEN),
                             ("konum", KONUM, KONUM_BEKLENEN), ("renk", RENK, RENK_BEKLENEN)):
        cikan = out.get(ad, [])
        if len(cikan) != len(bek):
            yasa["D"].append(f"{ad}: {len(cikan)} cevap · {len(bek)} vaka")
            continue
        for i, (c, b) in enumerate(zip(cikan, bek)):
            if c != b:
                yasa["D"].append(f"{ad} {girdi_l[i]!r}: çıkan {c!r} · beklenen {b!r}")


# ── C · G · R ────────────────────────────────────────────────────────────────
def cagri(yasa: dict[str, list[str]], grafik: str) -> None:
    for p in sorted(TRAIN.rglob("*.swift")):
        k = yorumsuz(p.read_text(encoding="utf-8"))
        rel = p.relative_to(KOK)
        if cagrilar(k, "SKFiyatGrafigi"):
            yasa["C"].append(f"{rel}: Train'de terminal grafiği (`SKFiyatGrafigi(`) çağrılıyor")
        if re.search(r'interval:\s*"1m"', k):
            yasa["C"].append(f"{rel}: Train'de `interval: \"1m\"`")
    for ad, p in KALIPLAR.items():
        k = yorumsuz(oku(p, yasa))
        c = cagrilar(k, "SKTrainGrafigi")
        if len(c) != 1:
            yasa["C"].append(f"{ad}: `SKTrainGrafigi(` {len(c)} kez (1 olmalı)")
            continue
        a = duz(c[0])
        if ad == "SKKalipTpSlTur" and TPSL_ARALIK[0] in a:
            if TPSL_ARALIK[1] not in k:
                yasa["C"].append(f"{ad}: `grafikAraligi` P01/P05'te dersin `IV` sabitine düşmüyor")
        elif ARALIK_CAGRISI not in a:
            yasa["C"].append(f"{ad}: aralık dersin `IV` sabitinden değil ({a[:120]}…)")
        hacimli = re.search(r"\bhacim:\s*true\b", a) is not None
        if (ad == "SKKalipCagri") != hacimli:
            yasa["C"].append(f"{ad}: hacim şeridi {'açık' if hacimli else 'kapalı'} (yalnız P03 açık)")
        # Brif 549: P03 grafiği izlemede de ayakta → ortalama, grafiğin sembolündeki süren çağrının `karar.ortHacim`i (`turu(s)`).
        if ad == "SKKalipCagri" and 'ortalamaHacim: turu(s)?.karar["ortHacim"]?.sayi' not in a:
            yasa["C"].append("SKKalipCagri: ortalama hacim sunucunun `karar.ortHacim`i değil")
        if (ad == "SKKalipBolge") != ("cevirici: cevirici" in a):
            yasa["C"].append(f"{ad}: çizim çeviricisi yalnız P04'te verilir")
        if "fiyatEkseniOlceklenir" in a:
            yasa["C"].append(f"{ad}: sarmalayıcıya eksen bayrağı veriliyor (Train'de hep kapalı)")

    g = yorumsuz(grafik)
    tc = cagrilar(g, "TradingChart")
    if len(tc) != 1:
        yasa["G"].append(f"SKTrainGrafigi: `TradingChart(` {len(tc)} kez (1 olmalı)")
    else:
        a = duz(tc[0])
        for parca in (": .mum(yukselenHex: renk.yukselen, dusenHex: renk.dusen),", "interval: aralik,", "fiyatEkseniOlceklenir: false"):
            if parca not in a:
                yasa["G"].append(f"SKTrainGrafigi `TradingChart(`: `{parca}` yok")
        if "yukselenHex: renk.yukselen, dusenHex: renk.dusen" not in a:
            yasa["G"].append("SKTrainGrafigi: mum renkleri `renkler(cevrimdisi:…)` çıktısından değil")
    if "SKPiyasaServisi.ortak.klines(" not in g or "getChart(" in g:
        yasa["G"].append("SKTrainGrafigi: veri `/market/klines` (SKPiyasaServisi.klines) değil")
    m = re.search(r"case \.yeniMum\(let m\):(.*?)case \.yok", g, re.S)
    if not m or "uyandirma += 1" not in m.group(1):
        yasa["G"].append("SKTrainGrafigi: yeni aralıkta geçmiş yeniden istenmiyor (kapanan mum tikte kalır)")
    if "SKGrafikCanlilikKatmani(" not in g or "cevrimdisi: $cevrimdisi" not in g:
        yasa["G"].append("SKTrainGrafigi: KARAR 97 canlılık katmanı (soluk + yaş) bağlı değil")

    cagri_k = yorumsuz(oku(KALIPLAR["SKKalipCagri"], yasa))
    for kim in ("train.ust", "train.alt"):
        r = re.search(rf'SKFiyatCizgisi\(id: "{kim}",[^)]*\)', cagri_k)
        if not r or "renkHex: SKTemaHex.veri" not in r.group(0) or "stil: .kesik" not in r.group(0):
            yasa["R"].append(f"P03 `{kim}` çizgisi veri kesik değil (karar (f))")
    sinyal_k = yorumsuz(oku(KALIPLAR["SKKalipSinyal"], yasa))
    r = re.search(r"private var kanalCizgileri.*?\n    }\n", sinyal_k, re.S)
    if not r or not all(x in r.group(0) for x in ('"kanalTepe"', '"kanalDip"', "renkHex: SKTemaHex.veri", "stil: .kesik")):
        yasa["R"].append("P02 kanal tepe/dip çizgisi veri kesik değil (karar (f))")


# ── V · T · H ────────────────────────────────────────────────────────────────
def varsayilan(yasa: dict[str, list[str]]) -> None:
    ch = yorumsuz(oku(CHART, yasa))
    # Yapı düzeyi (4 boşluk): Coordinator'ın aynı adlı alanı (8 boşluk) sayılmaz.
    for parca in ("var seriTuru: SeriTuru = .alan", "var hacim: Hacim? = nil", "var olcekDegisti: (() -> Void)? = nil"):
        if not re.search(rf"^    {re.escape(parca)}$", ch, re.M):
            yasa["V"].append(f"TradingChart: `{parca}` yok (varsayılan bugünkü davranış)")
    if bosluksuz(ALAN_KURULUM) not in bosluksuz(ch):
        yasa["V"].append("TradingChart: alan serisinin kurulum seçenekleri 10-31 metninden farklı")
    if bosluksuz(ALAN_GUNCELLE) not in bosluksuz(ch):
        yasa["V"].append("TradingChart: alan serisinin son mum yazımı değişti")
    m = re.search(r"let pencereKaydi: Bool = \{(.*?)\}\(\)", ch, re.S)
    if not m or "if case .alan = seriTuru { return false }" not in m.group(1):
        yasa["V"].append("TradingChart: pencere kaydı dalı `.alan`ı dışlamıyor (terminal 400 tavanı setData'ya döner)")
    # 544-d1: paket ölçek kimliğini JS'e tırnaksız basar → her çağrı `jsDizesi(` ile (yoksa kenar payı/genişlik yok).
    for a in re.findall(r"priceScale\(priceScaleId:\s*([^)]*\)?)", ch):
        if "jsDizesi(" not in a:
            yasa["V"].append(f"TradingChart: `priceScale(priceScaleId: {a.strip()}` tırnaksız JS kimliği (ReferenceError)")
    if "static func jsDizesi(_ kimlik: String) -> String { \"'\\(kimlik)'\" }" not in ch:
        yasa["V"].append("TradingChart: `jsDizesi` kimliği tek tırnakla sarmıyor")
    # 544-d1: çizgiler her erken dönüşte uygulanır (OFFLINE açılışta TP/SL · RANGE kaybolmasın).
    u = ch[ch.find("func updateUIView"):ch.find("class Coordinator")]
    if "coordinator.bekleyenCizgiler = fiyatCizgileri\n            return" not in u:
        yasa["V"].append("TradingChart: yüklenmeden önce gelen çizgiler bekletilmiyor")
    kd = u[u.find("if keyChanged {"):u.find("if candles.count != coordinator.lastCount")]
    if kd.count("coordinator.fiyatCizgileriniUygula(fiyatCizgileri)") != 2:
        yasa["V"].append("TradingChart: ilk veri dalı çizgileri uygulamadan dönüyor (OFFLINE açılışta çizgi yok)")
    # X212: sembol değişip yeni veri yokken eski seri HEMEN boşaltılır (yükleniyor yazısı altında başka coinin mumu/fiyatı
    # yok); 05-07 kuralı aynen: boş dalda `lastSymbol` güncellenmez (veri gelince keyChanged → setData, ölçek oturur).
    bd = kd[kd.find("guard !candles.isEmpty else {"):kd.find("coordinator.setData(candles: candles)")]
    if not re.search(r"if coordinator\.yaziliSonMum != nil \{\s*coordinator\.setData\(candles: \[\]\)", bd):
        yasa["V"].append("TradingChart X212: sembol değişince eski seri boşaltılmıyor (yeni veri gelene dek eski coin)")
    if "lastSymbol" in bd or "lastInterval" in bd:
        yasa["V"].append("TradingChart X212: boş dal anahtarı güncelliyor (05-07: ölçek eski coinde kalır)")
    if "if hacim != nil { hacimSeridiniKur(" not in ch:
        yasa["V"].append("TradingChart: hacim şeridi koşulsuz kuruluyor")
    for p in sorted(UYG.rglob("*.swift")):
        if "Arsiv" in p.parts or TRAIN in p.parents:
            continue
        k = yorumsuz(p.read_text(encoding="utf-8"))
        for a in cagrilar(k, "TradingChart"):
            # KARAR 159 (X231): SK Terminal sarmalının `.mum` kurucusu tek istisna — yalnız `seriTuru: .mum(`, hacim yok.
            if p == TERMINAL and "seriTuru: kaynak == .mum ? .mum(" in a and not re.search(r"\b(hacim|olcekDegisti):", a):
                continue
            if re.search(r"\b(seriTuru|hacim|olcekDegisti):", a):
                yasa["V"].append(f"{p.relative_to(KOK)}: Train dışı `TradingChart(` yeni seçenek veriyor")

    # KARAR 159 (X231): SK Terminal gerçek 1 dk MUM (`kaynak: .mum` → `/market/klines` 1m ×300 + Candlestick); Arena · LSA
    # sarmalın varsayılanında AreaSeries + `/market/chart` (birebir); Classic 1.3 Terminal ve Pro `TradingChart`ı alan (V).
    t = yorumsuz(oku(TERMINAL, yasa))
    tc = cagrilar(t, "TradingChart")
    if len(tc) != 1 or "seriTuru: kaynak == .mum ? .mum(yukselenHex: renk.yukselen, dusenHex: renk.dusen) : .alan" not in tc[0] \
            or "tintHex: cevrimdisi ? SKGrafikCanlilikKatmani.solukRenk : SKTemaHex.veri" not in tc[0] \
            or 'interval: "1m"' not in tc[0] or "SKTrainGrafigi" in t:
        yasa["T"].append("SKFiyatGrafigi: tek kurucu `kaynak`a göre seri seçmiyor (`.mum` Candlestick · `.alan` AreaSeries + tint), 1m")
    if not re.search(r"var kaynak: Kaynak = \.alan\b", t):
        yasa["T"].append("SKFiyatGrafigi: varsayılan kaynak `.alan` değil (Arena · LSA alan kalmalı, KARAR 159 c)")
    yk = t[t.find("private func yukle()"):t.find("private func sonMumuGuncelle(")]
    # X381: isteğin önünde açılış ön yüklemesi okunabilir (`SKGrafikOnYukleme`, aynı uç · aynı aralık · aynı sayı —
    # `x381_grafik_on_yukleme_guard` B); grafiğin kendi isteği aynen ve `yukle` içinde TEK `klines(` çağrısı.
    if not re.search(r"if kaynak == \.mum \{\s*(?:let ham = try await|[\s\S]{0,700}?\bham = try await) SKPiyasaServisi\.ortak\.klines\(sembol: sembol, "
                     r"aralik: \"1m\", limit: SKFiyatGrafikSunum\.mumSayisi\)", yk) \
            or yk.count("SKPiyasaServisi.ortak.klines(") != 1 or yk.count("MarketService.shared.getChart(") != 1 \
            or "static let mumSayisi = 300" not in t:
        yasa["T"].append("SKFiyatGrafigi: `.mum` geçmişi `/market/klines` 1m ×300 değil ya da `.alan` `/market/chart`ı yitirdi")
    # X231 görünüm: mum yolunda `fitContent` yok — yalnız anahtarın ilk dolu yazımında son 60 mum (+4), sonra kaydırma korunur;
    # `sonMumGorunumu` nil (varsayılan: Classic · Arena · LSA · Pro · Train) her `setData`'da `fitContent`, birebir.
    if not tc or "sonMumGorunumu: kaynak == .mum ? SKFiyatGrafikSunum.gorunurMum : nil" not in tc[0] \
            or "static let gorunurMum = 60" not in t:
        yasa["T"].append("SKFiyatGrafigi: `.mum` görünümü son 60 mum değil (300 mum `fitContent`e sıkışır, çizgi gibi okunur)")
    chg = yorumsuz(oku(UYG / "NewComponents/Crypto/TradingChart.swift", yasa))
    sd = chg[chg.find("func setData(candles: [Candle])"):chg.find("func updateLast(candle: Candle)")]
    if "var sonMumGorunumu: Int? = nil" not in chg \
            or not re.search(r"if let n = sonMumGorunumu \{\s*if !gorunumKuruldu, !candles\.isEmpty \{\s*let c = Double\(candles\.count\)\s*"
                             r"chartRef\?\.timeScale\(\)\.setVisibleLogicalRange\(range: FromToRange\(from: c - Double\(n\), to: c \+ 4\)\)\s*"
                             r"gorunumKuruldu = true\s*\}\s*\} else \{\s*chartRef\?\.timeScale\(\)\.fitContent\(\)\s*\}", sd) \
            or sd.count("fitContent()") != 1 or "coordinator.gorunumKuruldu = false" not in chg:
        yasa["T"].append("TradingChart: görünüm kuralı bozuk (mum yolunda `fitContent` / her yazımda zıplama / varsayılan `fitContent` değil)")
    for a in [a for p2 in sorted(UYG.rglob("*.swift")) if p2 != TERMINAL and "Arsiv" not in p2.parts
              for a in cagrilar(yorumsuz(p2.read_text(encoding="utf-8")), "TradingChart")]:
        if "sonMumGorunumu:" in a:
            yasa["T"].append("SK Terminal dışı `TradingChart(` `sonMumGorunumu` veriyor (alan / Train görünümü değişmez)")
            break
    kok = yorumsuz(oku(UYG / "SK/Terminal/SKTerminalKoku.swift", yasa))
    if len(re.findall(r"SKFiyatGrafigi\(", kok)) != 1 or "kaynak: .mum)" not in kok:
        yasa["T"].append("SK Terminal grafiği `kaynak: .mum` vermiyor (alan serisi SK Terminal'e döndü)")
    for yol in ("SK/Arena/SKArenaDuelEkrani.swift", "SK/Arena/SKArenaRoyaleEkrani.swift", "SK/Lsa/SKLsaEkrani.swift"):
        if "kaynak:" in yorumsuz(oku(UYG / yol, yasa)):
            yasa["T"].append(f"{yol}: `SKFiyatGrafigi(` kaynak veriyor (Arena · LSA alan + `/market/chart` kalır, KARAR 159 c)")

    pi = yorumsuz(oku(PIYASA, yasa))
    m = re.search(r"struct SKMumDTO: Decodable, Equatable \{(.*?)\n\}", pi, re.S)
    alan = re.findall(r"let (\w+):", m.group(1)) if m else []
    if alan != ["time", "open", "high", "low", "close"]:
        yasa["H"].append(f"SKMumDTO alanları değişti: {alan}")
    m = re.search(r"struct SKKlineMumDTO: Decodable, Equatable \{(.*?)\n\}", pi, re.S)
    yasa["_kline"] = re.findall(r"let (\w+):", m.group(1)) if m else []
    if not yasa["_kline"]:
        yasa["H"].append("SKKlineMumDTO yok")


# ── S ────────────────────────────────────────────────────────────────────────
def sunucu(yasa: dict[str, list[str]]) -> None:
    kok = ortak_kok()
    mk = kok / "src" / "features" / "market"
    srv = {n: oku(mk / n, yasa) for n in ("klines.schema.ts", "klines.service.ts", "klines.route.ts")}
    if not all(srv.values()):
        return
    m = re.search(r"export interface Mum \{(.*?)\n\}", srv["klines.service.ts"], re.S)
    mum = set(re.findall(r"^\s*(\w+):", m.group(1), re.M)) if m else set()
    eksik = [a for a in yasa.pop("_kline", []) if a not in mum]
    if not mum or eksik:
        yasa["H"].append(f"SKKlineMumDTO alanı Server `Mum`unda yok: {eksik or 'Mum okunamadı'}")
    if not re.search(r"candles:\s*Mum\[\]", srv["klines.service.ts"]):
        yasa["S"].append("Server KlinesCevabi `candles: Mum[]` taşımıyor")
    for a in ("'15m'", "'5m'"):
        if a not in srv["klines.schema.ts"]:
            yasa["S"].append(f"Server klines aralığı {a} yok")
    if "res.json({ data: cevap })" not in srv["klines.route.ts"]:
        yasa["S"].append("Server klines ucu `{ data: cevap }` dönmüyor (SKKlinesYanitiDTO zarfı)")
    for d in ("cagri.ts", "sinyal-seferi.ts", "tp-sl-tur.ts", "bolge.ts"):
        t = oku(kok / "src" / "features" / "sk-train" / "kalip" / d, yasa)
        ivler = re.findall(r"\bIV:\s*\{\s*deger:\s*'([^']*)'", t)
        if t and (not ivler or not all(re.fullmatch(r"[1-9]\d*[mhdw]", v) for v in ivler)):
            yasa["S"].append(f"Server {d}: `IV` sabiti yok ya da aralık değil ({ivler})")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("D", "C", "G", "R", "V", "T", "H", "S", "V1")}
    grafik = oku(GRAFIK, yasa)
    if grafik:
        davranis(yasa, grafik)
        cagri(yasa, grafik)
    varsayilan(yasa)
    sunucu(yasa)
    yasa.pop("_kline", None)
    if any(yasa.values()):
        print("🔴 SK TRAIN GRAFİK 544")
        for k, l in yasa.items():
            for h in l:
                print(f"   · {k} · {h}")
        return 1
    print(f"✅ sk_train_grafik_544: D swiftc {sum(map(len, (SANIYE, ARALIK, MUM, TIK, KONUM, RENK)))} vaka · "
          "C 4 kalıp tek SKTrainGrafigi, aralık IV'den, Train'de 1m 0 · G mum + klines + kapanan mum yeniden okunur · "
          "R P03/P02 sınır veri kesik · V varsayılan alan birebir · T terminal 1m · H DTO · S Server klines 15m/5m + IV")
    return 0


if __name__ == "__main__":
    sys.exit(main())
