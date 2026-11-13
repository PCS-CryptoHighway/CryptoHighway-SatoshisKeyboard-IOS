#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — Blok 578 (X148 + X150 · KARAR 97): bayat klines yanıtı canlı mumu silmez · «son görülen» gerçek yaş

Server `klines` önbelleği aralığın yarısı kadar eski olabilir (`klines.service`: TTL = aralık/2). Canlı tik yeni
aralığın mumunu açıp geçmişi yeniden isteyince bayat yanıt o mumu siliyor, sonraki tik yeniden açıp yeniden istiyordu
(578 simi: saniyede ~4 istek, donmuş fiyat). OFFLINE'da yeniden istenen geçmiş «son görülen»i sunucunun oluşan
mumuna ve «şimdi»ye çekiyordu («6 sn önce»; gerçek son tik daha eski).

  D  DAVRANIŞ (swiftc probe, `SKTrainGrafigi.swift` TRAIN-GRAFIK-SAF bloğu) — `gecmisBirlestir`: güncel yanıt aynen ·
     bayat yanıtta yanıtın son mumundan YENİ yerel mumlar sona · bayat yanıtın son mumu yerelin aynı mumuyla birleşir
     (kapanış yerelin, fitil birleşim, hacim büyüğü) · pencere `n` · boş yanıt / boş yerel / boşluklu yerel ·
     `sonGorulen` (RN 573 tablosu): yalnız son KAPANMIŞ mum ya da tik, yeni olan; eşit anda tik; oluşan mum hiç;
     yanıtın SON mumu hiç (bayat önbellekte sınır geçince «kapanmış» görünür, kapanışı önbellek anının fiyatı).
  G  SARMALAYICI — `yukle` aynı anahtarda `gecmisBirlestir`, yalnız anahtar değişince `mumlar = yeni`; «son görülen»
     `sonGorulen(tik:…)` ile; Train'de `min(son.closeTime` 0; yeni aralıkta geçmiş yine yeniden istenir (`uyandirma += 1`).
  K  KAYIT — `SKGrafikSonNokta.yaz` tek yönlü: mevcut kayıttan ESKİ an yazılmaz (canlı tikin gerçek anı + fiyatı
     ezilmez; Terminal ve Train aynı kayda yazar).
  V1 VAKUM — kaynaklar okunur, probe derlenir; okunamayan = 🔴 (bakamadım ≠ ihlal yok).

Koşum: python3 tools/numbers/sk_train_grafik_578_guard.py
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
GRAFIK = UYG / "SK" / "Train" / "SKTrainGrafigi.swift"
TERMINAL = UYG / "SK" / "Terminal" / "SKFiyatGrafigi.swift"
PROBE = Path(__file__).resolve().parent / "sk_train_grafik_578_probe.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

# ── D · elle beklenen tablo ─────────────────────────────────────────────────
A0 = 1_699_999_200.0  # 900'e bölünür
K = 899.999


def m(a: float, o: float, h: float, l: float, c: float, v: float) -> list:
    return [a, o, h, l, c, v, a + K]


S0 = m(A0, 100, 105, 99, 101, 20)
S1 = m(A0 + 900, 101, 108, 96, 104, 9)                 # sunucu (bayat): oluşan mum önbellek anında
Y1 = m(A0 + 900, 101, 112, 94, 111, 5)                 # yerel: aynı mum kapanışa dek tiklerle
Y2 = m(A0 + 1800, 111, 111, 111, 111, 0)               # yerel: canlı tikin açtığı yeni mum
B1 = m(A0 + 900, 101, 112, 94, 111, 9)                 # birleşik: açılış sunucunun, fitil birleşim, kapanış yerel, hacim büyük
Y1H = m(A0 + 900, 101, 112, 94, 111, 12)              # yerel hacmi yanıtınkinden büyük (RN 573 vaka 7)
B1H = m(A0 + 900, 101, 112, 94, 111, 12)              # birleşik: hacim yerelin (büyük olan)
S1G = m(A0 + 900, 101, 113, 93, 110, 30)               # sunucu (güncel): kapanan mumun kesin değeri
S2G = m(A0 + 1800, 110, 112, 109, 111.5, 2)
BIRLESTIR = [
    dict(yerel=[S0, Y1, Y2], yeni=[S0, S1G, S2G], n=40),   # güncel yanıt → aynen
    dict(yerel=[S0, Y1, Y2], yeni=[S0, S1], n=40),         # bayat yanıt → yerel yeni mum korunur, son mum birleşir
    dict(yerel=[S0, Y1, Y2], yeni=[S0, S1], n=2),          # pencere
    dict(yerel=[S0, Y1, Y2], yeni=[], n=40),               # boş yanıt → boş (çağıran silmez)
    dict(yerel=[], yeni=[S0, S1], n=40),                   # yerel boş → yanıt
    dict(yerel=[S0, Y2], yeni=[S0, S1], n=40),             # yerelde yanıtın son mumu yok → birleştirme yok, ek var
    dict(yerel=[S0], yeni=[S0, S1G], n=40),                # yanıt yerelden ileri → aynen
    dict(yerel=[S0, Y1H, Y2], yeni=[S0, S1], n=40),        # hacim: büyük olan (burada yerelinki)
]
BIRLESTIR_BEKLENEN = [
    [S0, S1G, S2G],
    [S0, B1, Y2],
    [B1, Y2],
    [],
    [S0, S1],
    [S0, S1, Y2],
    [S0, S1G],
    [S0, B1H, Y2],
]
# RN 573 tablosu (aynı kural iki istemcide): tik yok → son kapanmış mum · oluşan mum kullanılmaz · tik yeni → tik ·
# mum yeni → mum · eşit an → tik · hiçbiri → yok.
SIMDI = A0 + 1800 + 300                                 # Y2'nin aralığında: S0 ve Y1 kapanmış, Y2 oluşuyor
# 578 eki: `mumlar` YANITIN mumlarıdır, sonuncusu hiç kaynak değil (önbellek anında oluşuyordu).
GORULEN = [
    dict(tik=None, mumlar=[S0, Y1, Y2], simdi=SIMDI),                   # tik yok → Y1 (kapanmış), Y2 değil
    dict(tik=None, mumlar=[Y2], simdi=SIMDI),                           # yalnız oluşan mum → yok
    dict(tik=[70.5, SIMDI - 35], mumlar=[S0, Y1, Y2], simdi=SIMDI),     # tik yeni → tik
    dict(tik=[60.0, A0 + 600], mumlar=[S0, Y1, Y2], simdi=SIMDI),       # mum yeni → mum
    dict(tik=[60.0, A0 + K], mumlar=[S0, Y1], simdi=SIMDI),             # eşit an → tik
    dict(tik=None, mumlar=[], simdi=SIMDI),                             # hiçbiri → yok
    dict(tik=[70.5, SIMDI - 35], mumlar=[], simdi=SIMDI),               # mum yok → tik
    dict(tik=None, mumlar=[S0, S1, Y2], simdi=A0 + 900 + K),            # kapanış anı = şimdi → kapanmış sayılır
    dict(tik=None, mumlar=[S0, S1], simdi=SIMDI),                       # bayat yanıt: son mumu «kapanmış» görünür → S0
    dict(tik=[70.3, A0 + 1500], mumlar=[S0, S1], simdi=SIMDI),          # bayat yanıt sonuncusu tiki ezmez (sim …784/…800)
]
GORULEN_BEKLENEN = [[111, A0 + 900 + K], None, [70.5, SIMDI - 35], [111, A0 + 900 + K], [60.0, A0 + K], None,
                    [70.5, SIMDI - 35], [104, A0 + 900 + K], [101, A0 + K], [70.3, A0 + 1500]]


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


def davranis(yasa: dict[str, list[str]], grafik: str) -> None:
    s = re.search(r"// TRAIN-GRAFIK-SAF:BAS\n(.*?)// TRAIN-GRAFIK-SAF:SON", grafik, re.S)
    if not s:
        yasa["V1"].append("SKTrainGrafigi: TRAIN-GRAFIK-SAF:BAS…SON bloğu yok")
        return
    kesim = "import Foundation\n" + s.group(1)
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    ozet = hashlib.sha256(kesim.encode() + PROBE.read_bytes()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-train-grafik-578-{ozet}"
    with tempfile.TemporaryDirectory(prefix="sk-578-") as d:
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
        g.write_text(json.dumps({"birlestir": BIRLESTIR, "gorulen": GORULEN}), encoding="utf-8")
        k = subprocess.run([str(onbellek), str(g)], capture_output=True, text=True, timeout=120)
    if k.returncode != 0:
        yasa["D"].append(f"probe çöktü ({k.returncode}): {k.stderr.strip()[-200:]}")
        return
    out = json.loads(k.stdout)
    for ad, bek in (("birlestir", BIRLESTIR_BEKLENEN), ("gorulen", GORULEN_BEKLENEN)):
        cikan = out.get(ad, [])
        if len(cikan) != len(bek):
            yasa["D"].append(f"{ad}: {len(cikan)} cevap · {len(bek)} vaka")
            continue
        for i, (c, b) in enumerate(zip(cikan, bek)):
            if c != b:
                yasa["D"].append(f"{ad} vaka {i}: çıkan {c!r} · beklenen {b!r}")


def sarmalayici(yasa: dict[str, list[str]], grafik: str) -> None:
    y = govde(grafik, "private func yukle() async")
    if y is None:
        yasa["V1"].append("SKTrainGrafigi: `yukle()` gövdesi bulunamadı")
        return
    y = yorumsuz(y)
    if not re.search(r"if\s+yukluAnahtar\s*!=\s*anahtar\s*\{\s*mumlar\s*=\s*yeni\s*\}", y):
        yasa["G"].append("`yukle`: anahtar değişince `mumlar = yeni` dalı yok")
    if not re.search(r"else\s+if\s+!yeni\.isEmpty\s*\{[^}]*SKTrainGrafikSunum\.gecmisBirlestir\(", y):
        yasa["G"].append("`yukle`: aynı anahtarda dolu yanıt `gecmisBirlestir` ile birleşmiyor")
    if len(re.findall(r"\bmumlar\s*=\s*yeni\b", y)) != 1:
        yasa["G"].append("`yukle`: `mumlar = yeni` anahtar dalı dışında da var (bayat yanıt canlı mumu siler)")
    if not re.search(r"SKTrainGrafikSunum\.sonGorulen\(tik:\s*tik,\s*mumlar:\s*yeni\.map\(", y):
        yasa["G"].append("`yukle`: «son görülen» YANITIN mumlarından okunmuyor (birleşik dizide tikten açılmış/birleşmiş mum var)")
    if not re.search(r"SKTrainGrafikSunum\.sonGorulen\(tik:\s*tik,", y):
        yasa["G"].append("`yukle`: «son görülen» `sonGorulen(tik:…)` ile seçilmiyor (oluşan mum / tik ezilir)")
    yazimlar = re.findall(r"SKGrafikSonNokta\.ortak\.yaz\(([^\n]*)\)", y)
    if yazimlar != ["sembol, fiyat: g.fiyat, an: g.an"]:
        yasa["G"].append(f"`yukle`: «son görülen» yazımı yalnız `sonGorulen`in seçtiği gözlem olmalı ({yazimlar})")
    perp = govde(y, "if !kaynak.perp {")
    if perp is None or "SKTrainGrafikSunum.sonGorulen(" not in perp:
        yasa["G"].append("`yukle`: perp mark fiyatı spot «son görülen» kaydına karışıyor (I-P08a kapısı yok)")
    if re.search(r"min\(\s*son\.closeTime", yorumsuz(grafik)):
        yasa["G"].append("Train: `min(son.closeTime, …)` geri geldi (oluşan mumda «şimdi» = sahte genç yaş)")
    t = govde(grafik, "private func tikUygula(")
    if t is None or not re.search(r"case\s+\.yeniMum(?:(?!case\s+\.).)*?uyandirma\s*\+=\s*1", yorumsuz(t), re.S):
        yasa["G"].append("`tikUygula`: yeni aralıkta geçmiş yeniden istenmiyor (kapanan mum sunucunun değerine oturmaz)")


def kayit(yasa: dict[str, list[str]], terminal: str) -> None:
    y = govde(terminal, "func yaz(_ sembol: String, fiyat: Double, an: TimeInterval)")
    if y is None:
        yasa["V1"].append("SKGrafikSonNokta.yaz gövdesi bulunamadı")
        return
    y = yorumsuz(y)
    tek = re.search(r"if\s+let\s+eski\s*=\s*noktalar\[sembol\]\s*,\s*an\s*<\s*eski\.an\s*\{\s*return\s*\}", y)
    if not tek:
        yasa["K"].append("`SKGrafikSonNokta.yaz` tek yönlü değil: eski an mevcut kaydı ezebilir")
    elif y.find(tek.group(0)) > y.find("noktalar[sembol] = n"):
        yasa["K"].append("`SKGrafikSonNokta.yaz`: tek yön kapısı yazımdan SONRA")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("D", "G", "K", "V1")}
    grafik = oku(GRAFIK, yasa)
    terminal = oku(TERMINAL, yasa)
    if grafik:
        davranis(yasa, grafik)
        sarmalayici(yasa, grafik)
    if terminal:
        kayit(yasa, terminal)
    if any(yasa.values()):
        print("🔴 SK TRAIN GRAFİK 578")
        for k, l in yasa.items():
            for h in l:
                print(f"   · {k} · {h}")
        return 1
    print(f"✅ sk_train_grafik_578: D swiftc {len(BIRLESTIR) + len(GORULEN)} vaka · G bayat yanıt birleşir, son görülen kapanmış "
          "mum ya da tik, yeni aralıkta yeniden okunur · K son görülen kaydı tek yönlü")
    return 0


if __name__ == "__main__":
    sys.exit(main())
