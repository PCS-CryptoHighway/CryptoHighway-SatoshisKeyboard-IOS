#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X161 (578 X148'in Terminal ikizi): yeniden okunan 1m geçmişi, istek sürerken canlı tikin açtığı dakikayı silmez

Terminal `SKFiyatGrafigi` geçmişi `GET /market/chart?interval=1m`den okur: sunucu (`binance.service`) dakika slotu başına
TEK nokta tutar, `[o dakikadaki son tikin anı ms, fiyat]`. Eski kod noktanın açılışını tikin kendi anı yapıyordu
(12:00:59,6) ve yanıtı hep olduğu gibi yazıyordu: istek sürerken (görünüme dönüş · uygulamayı öne alma · yeniden
bağlanma) canlı tikin açtığı 12:01 noktası silinir, sonraki tik `şimdi − açılış < 60` ile 12:00 noktasına yazılır,
12:01 noktası ~1 dk görünmez ve 12:00 noktası 12:01'in fiyatını taşırdı (X161 simi).

  D  DAVRANIŞ (swiftc probe: Train TRAIN-GRAFIK-SAF + Terminal TERMINAL-GRAFIK-SAF birlikte) — `dilimle`: nokta dakika
     dilimine oturur (açılış dilim başı, kapanış anı tikin anı), aynı dilimde iki nokta tek mum, bozuk/sıra dışı nokta düşer
     · `tik`: geçmiş yokken ilk mum, aynı dilim günceller, yeni dilim yeni mum, cihaz saati gerideyse son muma, bozuk fiyat
     hiçbir şey · SENARYO (yanıt → birleştirme → sonraki tik): sınırı aşan istekte tikin açtığı dakika kalır ve sonraki
     tik ONA yazılır · aynı dakikada yanıt aynen (Train kuralı) · güncel yanıt aynen · pencere 400.
  G  SARMALAYICI — `yukle`: yanıt `SKFiyatGrafikSunum.dilimle(yanit.data)`; yalnız piyasa değişince `yuklenenMumlar = yeni`;
     aynı piyasada dolu yanıt `SKTrainGrafikSunum.gecmisBirlestir(… n: SKFiyatGrafikSunum.pencere)`; boş yanıt silmez ·
     `sonMumuGuncelle`: karar `SKFiyatGrafikSunum.tik(`, eski `şimdi − openTime < 60` yok, pencere aynı tavan.
  T  TEK KOPYA — `func gecmisBirlestir(` bütün uygulamada BİR kez (Train); Terminal'in saf bloğu birleştirme yazmaz ve
     tik kararını `SKTrainGrafikSunum.tik(`e devreder; Candle ↔ Mum dönüştürücüsü tek (`Mum(candle:)` / `Candle(sunum:)`
     uzantıları, Train dosyasında bir kez; Train'in özel yardımcıları onlara devreder); Terminal Train görünümünü anmaz.
  V1 VAKUM — kaynaklar okunur, iki saf blok bulunur, probe derlenir; okunamayan = 🔴 (bakamadım ≠ ihlal yok).

Koşum: python3 tools/numbers/sk_terminal_grafik_x161_guard.py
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

# `SK_TRAIN_KOK`: mutasyon sınavının geçici kopyası (yalnız `*_mutasyon.py`).
KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TRAIN = UYG / "SK" / "Train" / "SKTrainGrafigi.swift"
TERMINAL = UYG / "SK" / "Terminal" / "SKFiyatGrafigi.swift"
PROBE = Path(__file__).resolve().parent / "sk_terminal_grafik_x161_probe.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

# ── D · elle beklenen tablo ─────────────────────────────────────────────────
T0 = 1_800_000_000.0          # 60'a bölünür (dilim başı)


def ms(s: float) -> float:
    return s * 1000


def an(m: float) -> float:
    return m / 1000           # probe ile aynı işlem (aynı yuvarlama)


def mum(a, o, h, l, c, k) -> list:
    return [a, o, h, l, c, 0.0, k]


def yeni_mum(bas: float, f: float) -> list:
    return mum(bas, f, f, f, f, bas + 60 - 0.001)


P1, P2 = ms(T0) + 37_400, ms(T0 + 60) + 59_600
DILIMLE = [
    dict(noktalar=[[P1, 100.0], [P2, 101.0]]),                                    # hizasız → dilim başı
    dict(noktalar=[[ms(T0) + 10_000, 100.0], [ms(T0) + 50_000, 103.0]]),          # aynı dilim iki nokta → tek mum
    dict(noktalar=[[ms(T0), 0.0], [ms(T0), -3.0], [ms(T0)], [-5.0, 100.0], [0.0, 100.0]]),  # bozuk → hepsi düşer
    dict(noktalar=[[ms(T0 + 60) + 1_000, 101.0], [ms(T0) + 5_000, 100.0]]),       # sıra dışı → düşer
    dict(noktalar=[]),
]
# KARAR 159 (X231): `/market/klines` satırı [açılış ms, o, h, l, c, hacim, kapanış ms] → Train süzgeci, sıra korunur.
def satir(a, o, h, l, c, v, k):
    return [ms(a), o, h, l, c, v, ms(k) - 1]


MUMLAR = [
    dict(satirlar=[satir(T0, 100, 105, 99, 104, 3.5, T0 + 60), satir(T0 + 60, 104, 106, 101, 102, 2.0, T0 + 120)]),  # iki mum
    dict(satirlar=[satir(T0, 100, 99, 98, 100, 1, T0 + 60)]),                    # yüksek < açılış → düşer (bozuk OHLC)
    dict(satirlar=[satir(T0, 100, 101, 0, 100, 1, T0 + 60)]),                    # düşük ≤ 0 → düşer
    dict(satirlar=[satir(T0, 100, 101, 99, 100, -1, T0 + 60)]),                  # negatif hacim → düşer
    dict(satirlar=[satir(T0 + 60, 100, 101, 99, 100, 1, T0 + 120), satir(T0, 100, 101, 99, 100, 1, T0 + 60)]),  # sırasız → düşer
    dict(satirlar=[satir(T0, 100, 101, 99, 100, 1, T0 + 60), satir(T0, 100, 102, 99, 101, 1, T0 + 60)]),   # aynı açılış → ilk kalır
    dict(satirlar=[]),
]
MUMLAR_BEKLENEN = [
    [[T0, 100, 105, 99, 104, 3.5, an(ms(T0 + 60) - 1)], [T0 + 60, 104, 106, 101, 102, 2.0, an(ms(T0 + 120) - 1)]],
    [], [], [],
    [[T0 + 60, 100, 101, 99, 100, 1, an(ms(T0 + 120) - 1)]],
    [[T0, 100, 101, 99, 100, 1, an(ms(T0 + 60) - 1)]],
    [],
]
DILIMLE_BEKLENEN = [
    [mum(T0, 100, 100, 100, 100, an(P1)), mum(T0 + 60, 101, 101, 101, 101, an(P2))],
    [mum(T0, 100, 103, 100, 103, an(ms(T0) + 50_000))],
    [],
    [mum(T0 + 60, 101, 101, 101, 101, an(ms(T0 + 60) + 1_000))],
    [],
]

B = mum(T0, 100, 100.9, 99.5, 100.7, T0 + 37.4)
C1K = yeni_mum(T0 + 60, 0)[6]          # 12:01 dilim sonu − 0,001 (probe ile aynı işlem)
TIK = [
    dict(son=None, fiyat=100.0, simdi=T0 + 12.5),          # geçmiş yok → ilk mum (boş yanıttan sonra tikle çizilir)
    dict(son=B, fiyat=102.0, simdi=T0 + 50),               # aynı dilim → kapanış + fitil
    dict(son=B, fiyat=103.0, simdi=T0 + 60.4),             # yeni dilim → yeni mum (dilim başı)
    dict(son=yeni_mum(T0 + 60, 101), fiyat=104.0, simdi=T0 + 58.9),   # cihaz saati geride → son muma
    dict(son=B, fiyat=0.0, simdi=T0 + 50),                 # bozuk fiyat → yok
    dict(son=None, fiyat=-1.0, simdi=T0 + 50),             # bozuk fiyat, geçmiş yok → yok
]
TIK_BEKLENEN = [
    dict(tur="yeniMum", mum=yeni_mum(T0, 100)),
    dict(tur="guncelle", mum=mum(T0, 100, 102, 99.5, 102, T0 + 37.4)),
    dict(tur="yeniMum", mum=yeni_mum(T0 + 60, 103)),
    dict(tur="guncelle", mum=mum(T0 + 60, 101, 104, 101, 104, C1K)),
    dict(tur="yok"),
    dict(tur="yok"),
]

# Senaryo: A önceki dakika (eski yanıttan), B 12:00 (tiklerle güncellendi), C istek sürerken tikin açtığı 12:01.
A = mum(T0 - 60, 99, 99, 99, 99, an(ms(T0 - 60) + 59_600))
C = yeni_mum(T0 + 60, 101)
YA, YB = [ms(T0 - 60) + 59_600, 99.0], [ms(T0) + 59_600, 100.8]     # yanıt sunucunun T0+59,6 okuması (sınırdan önce)
YC = [ms(T0 + 60) + 500, 101.1]                                       # güncel yanıt 12:01'i de taşır
A2 = mum(T0 - 60, 99, 99, 99, 99, an(YA[0]))
B2 = mum(T0, 100.8, 100.8, 100.8, 100.8, an(YB[0]))
UZUN_YEREL = [yeni_mum(T0 - 60 * i, 90 + i % 7) for i in range(399, -1, -1)] + [C]      # 401: 400 dilim + C
UZUN_YANIT = [[ms(T0 - 60 * i) + 30_000, 90.0 + i % 7] for i in range(399, -1, -1)]     # 400 dilim, C yok
SENARYO = [
    dict(yerel=[A, B, C], yanit=[YA, YB], tikler=[[101.2, T0 + 61]]),     # sınırı aşan istek
    dict(yerel=[A, B], yanit=[YA, YB], tikler=[[101.0, T0 + 59.8]]),      # aynı dakika
    dict(yerel=[A, B, C], yanit=[YA, YB, YC], tikler=[]),                 # güncel yanıt
    dict(yerel=[A, B, C], yanit=[], tikler=[[101.3, T0 + 62]]),           # boş yanıt → yerel kalır
    dict(yerel=UZUN_YEREL, yanit=UZUN_YANIT, tikler=[]),                  # pencere 400
]
SENARYO_BEKLENEN = [
    # kapanış yerelin (dakikayı sonuna dek gördü), açılış yanıtın, fitil birleşim; C kalır, sonraki tik C'ye.
    [A2, mum(T0, 100.8, 100.9, 99.5, 100.7, an(YB[0])), mum(T0 + 60, 101, 101.2, 101, 101.2, C1K)],
    [A2, mum(T0, 100.8, 101, 100.8, 101, an(YB[0]))],
    [A2, B2, mum(T0 + 60, 101.1, 101.1, 101.1, 101.1, an(YC[0]))],
    [A, B, mum(T0 + 60, 101, 101.3, 101, 101.3, C1K)],
    None,  # aşağıda hesaplanır
]
_uzun = [mum(T0 - 60 * i, 90.0 + i % 7, 90.0 + i % 7, 90.0 + i % 7, 90.0 + i % 7, an(ms(T0 - 60 * i) + 30_000))
         for i in range(399, -1, -1)]
_uzun[-1] = mum(T0, _uzun[-1][1], max(_uzun[-1][2], UZUN_YEREL[-2][2]), min(_uzun[-1][3], UZUN_YEREL[-2][3]),
                UZUN_YEREL[-2][4], _uzun[-1][6])
SENARYO_BEKLENEN[4] = (_uzun + [C])[-400:]


def yorumsuz(t: str) -> str:
    return re.sub(r"//[^\n]*", "", t)


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"{p.name} okunamadı: {e}")
        return ""


def govde(t: str, imza: str) -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j:k + 1]
    return None


def blok(t: str, ad: str) -> str | None:
    s = re.search(rf"// {ad}:BAS\n(.*?)// {ad}:SON", t, re.S)
    return s.group(1) if s else None


def davranis(yasa: dict[str, list[str]], train_saf: str, terminal_saf: str) -> None:
    kesim = "import Foundation\n" + train_saf + "\n" + terminal_saf
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    ozet = hashlib.sha256(kesim.encode() + PROBE.read_bytes()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-terminal-grafik-x161-{ozet}"
    with tempfile.TemporaryDirectory(prefix="sk-x161-") as d:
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
        g.write_text(json.dumps({"dilimle": DILIMLE, "tik": TIK, "senaryo": SENARYO, "mumlar": MUMLAR}), encoding="utf-8")
        k = subprocess.run([str(onbellek), str(g)], capture_output=True, text=True, timeout=120)
    if k.returncode != 0:
        yasa["D"].append(f"probe çöktü ({k.returncode}): {k.stderr.strip()[-200:]}")
        return
    out = json.loads(k.stdout)
    for ad, bek in (("dilimle", DILIMLE_BEKLENEN), ("tik", TIK_BEKLENEN), ("senaryo", SENARYO_BEKLENEN), ("mumlar", MUMLAR_BEKLENEN)):
        cikan = out.get(ad, [])
        if len(cikan) != len(bek):
            yasa["D"].append(f"{ad}: {len(cikan)} cevap · {len(bek)} vaka")
            continue
        for i, (c, b) in enumerate(zip(cikan, bek)):
            if c != b:
                kisa = lambda x: x if not isinstance(x, list) or len(x) < 6 else f"[{len(x)} mum … son {x[-1]!r}]"
                yasa["D"].append(f"{ad} vaka {i}: çıkan {kisa(c)!r} · beklenen {kisa(b)!r}")


def sarmalayici(yasa: dict[str, list[str]], terminal: str) -> None:
    y = govde(terminal, "private func yukle() async")
    t = govde(terminal, "private func sonMumuGuncelle(")
    if y is None or t is None:
        yasa["V1"].append("SKFiyatGrafigi: `yukle()` / `sonMumuGuncelle` gövdesi bulunamadı")
        return
    y, t = yorumsuz(y), yorumsuz(t)
    if "SKFiyatGrafikSunum.dilimle(yanit.data)" not in y:
        yasa["G"].append("`yukle`: yanıt noktaları dakika dilimine oturmuyor (`SKFiyatGrafikSunum.dilimle(yanit.data)`)")
    if "Candle(openTime: ts" in y or "nokta[0] / 1000" in y:
        yasa["G"].append("`yukle`: eski hâl — noktanın açılışı tikin kendi anı (hizasız)")
    if not re.search(r"if\s+yukluSembol\s*!=\s*sembol\s*\{\s*yuklenenMumlar\s*=\s*yeni\s*\}", y):
        yasa["G"].append("`yukle`: piyasa değişince yanıt aynen yazılmıyor (`if yukluSembol != sembol { yuklenenMumlar = yeni }`)")
    if len(re.findall(r"yuklenenMumlar\s*=\s*yeni\b", y)) != 1:
        yasa["G"].append("`yukle`: `yuklenenMumlar = yeni` yalnız piyasa değişiminde olmalı (aynı piyasada yanıt birleşir)")
    if not re.search(r"else\s+if\s+!yeni\.isEmpty\s*\{[^}]*SKTrainGrafikSunum\.gecmisBirlestir\([^}]*"
                     r"n:\s*SKFiyatGrafikSunum\.pencere\)", y):
        yasa["G"].append("`yukle`: aynı piyasada dolu yanıt `SKTrainGrafikSunum.gecmisBirlestir(… n: SKFiyatGrafikSunum.pencere)` "
                         "ile birleşmiyor (istek sürerken tikin açtığı dakika silinir)")
    if "SKFiyatGrafikSunum.tik(son: yuklenenMumlar.last.map(SKTrainGrafikSunum.Mum.init(candle:))" not in t:
        yasa["G"].append("`sonMumuGuncelle`: tik kararı `SKFiyatGrafikSunum.tik(son: yuklenenMumlar.last…)` değil")
    if re.search(r"simdi\s*-\s*son\.openTime", t):
        yasa["G"].append("`sonMumuGuncelle`: eski hâl — dilim `şimdi − openTime < 60` ile seçiliyor")
    if not re.search(r"case\s+\.guncelle\(let m\):\s*yuklenenMumlar\[yuklenenMumlar\.count - 1\]\s*=\s*Candle\(sunum: m\)", t):
        yasa["G"].append("`sonMumuGuncelle`: `.guncelle` son mumu yazmıyor")
    if not re.search(r"case\s+\.yeniMum\(let m\):\s*yuklenenMumlar\.append\(Candle\(sunum: m\)\)\s*"
                     r"if\s+yuklenenMumlar\.count\s*>\s*SKFiyatGrafikSunum\.pencere", t):
        yasa["G"].append("`sonMumuGuncelle`: `.yeniMum` eklemiyor ya da pencere tavanı birleştirmeninkiyle aynı değil")


def tek_kopya(yasa: dict[str, list[str]], train: str, terminal: str, terminal_saf: str) -> None:
    tanimlar: dict[str, list[str]] = {"gecmisBirlestir": [], "candle": [], "sunum": []}
    for p in sorted(UYG.rglob("*.swift")):
        try:
            metin = yorumsuz(p.read_text(encoding="utf-8"))
        except OSError as e:
            yasa["V1"].append(f"{p.name} okunamadı: {e}")
            continue
        tanimlar["gecmisBirlestir"] += [p.name] * len(re.findall(r"\bfunc\s+gecmisBirlestir\s*\(", metin))
        tanimlar["candle"] += [p.name] * len(re.findall(r"\binit\s*\(\s*candle\s+\w+\s*:\s*Candle\s*\)", metin))
        tanimlar["sunum"] += [p.name] * len(re.findall(r"\binit\s*\(\s*sunum\s+\w+\s*:\s*SKTrainGrafikSunum\.Mum\s*\)", metin))
        if p.name != "SKTrainGrafigi.swift" and re.search(r"\bfunc\s+(sunumMumu|grafikMumu)\s*\(", metin):
            yasa["T"].append(f"{p.name}: Candle ↔ Mum dönüştürücüsünün ikinci kopyası")
    for ad, l in tanimlar.items():
        if l != ["SKTrainGrafigi.swift"]:
            yasa["T"].append(f"`{ad}` tek kopya değil (Train'de bir kez olmalı): {l or 'hiç yok'}")
    saf = yorumsuz(terminal_saf)
    if "SKTrainGrafikSunum.tik(" not in saf:
        yasa["T"].append("Terminal saf bloğu tik kararını `SKTrainGrafikSunum.tik(`e devretmiyor (ikinci kural)")
    if re.search(r"\bfilter\s*\{\s*\$0\.acilis\s*>", saf):
        yasa["T"].append("Terminal saf bloğu birleştirmeyi kendisi yazıyor")
    tr = yorumsuz(train)
    for imza, govdesi in (("func sunumMumu(", "SKTrainGrafikSunum.Mum(candle: c)"), ("func grafikMumu(", "Candle(sunum: m)")):
        g = govde(tr, imza)
        if g is None or govdesi not in g or "openTime" in g or "acilis:" in g:
            yasa["T"].append(f"Train `{imza}…)` ortak uzantıya devretmiyor (`{govdesi}`) — ikinci dönüştürücü")
    # Terminal Train GÖRÜNÜMÜNÜ anmaz (`sk_train_grafik_544` T yasası); ortak olan saf katman + uzantılar.
    if "SKTrainGrafigi" in yorumsuz(terminal):
        yasa["T"].append("Terminal `SKTrainGrafigi` görünümünü anıyor (ortak olan yalnız `SKTrainGrafikSunum` + uzantılar)")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("D", "G", "T", "V1")}
    train = oku(TRAIN, yasa)
    terminal = oku(TERMINAL, yasa)
    if not PROBE.is_file():
        yasa["V1"].append(f"{PROBE.name} yok")
    train_saf = blok(train, "TRAIN-GRAFIK-SAF") if train else None
    terminal_saf = blok(terminal, "TERMINAL-GRAFIK-SAF") if terminal else None
    if train and train_saf is None:
        yasa["V1"].append("SKTrainGrafigi: TRAIN-GRAFIK-SAF:BAS…SON bloğu yok")
    if terminal and terminal_saf is None:
        yasa["V1"].append("SKFiyatGrafigi: TERMINAL-GRAFIK-SAF:BAS…SON bloğu yok")
    if train_saf is not None and terminal_saf is not None and PROBE.is_file():
        davranis(yasa, train_saf, terminal_saf)
        tek_kopya(yasa, train, terminal, terminal_saf)
    if terminal:
        sarmalayici(yasa, terminal)
    if any(yasa.values()):
        print("🔴 SK TERMINAL GRAFİK X161")
        for k, l in yasa.items():
            for h in l:
                print(f"   · {k} · {h}")
        return 1
    print(f"✅ sk_terminal_grafik_x161: D swiftc {len(DILIMLE) + len(TIK) + len(SENARYO) + len(MUMLAR)} vaka · G yanıt dilimlenir, aynı "
          "piyasada Train kuralıyla birleşir, tik Train kuralıyla · T birleştirme + tik + dönüştürücü tek kopya")
    return 0


if __name__ == "__main__":
    sys.exit(main())
