#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — KARAR 162: kapanış fiyatı her yüzeyde DOLUMDUR (iOS kısmı, 2026-11-16)

Ölçüm (`TF-2017-kanit/AYRISTIRMA-X315-X316-X318-2026-11-16.md` § X315): Server kapanışta yalnız MARK tikini saklar
(`closePrice`), para (ödeme, ücret, kâr) DOLUMDAN hesaplanır (dolum = mark × (1 − yön × kayma)). SK İŞLEM KAYDI dolumu
(`exitPrice`), Classic yüzeyleri mark'ı basıyordu: aynı işlem iki defterde iki sayı; Classic satırında giriş dolum, çıkış
mark; «Filled at» etiketi mark basıyordu. Karar: «kapanış» rolündeki her yüzey dolumu basar; Server `/active-intel`
Classic cevabına EKLEME alanı `exitPrice`; alan yoksa istemci `closePrice`'a düşer (c); RecordHall «THE TICK THAT
CLOSED IT» mark'ta kalır (d).

  D  ÇÖZÜMLEME (swiftc probe, `Model/Position.swift`) — `/active-intel` satırı alanlı (metin · sayı) ve alansız
     (eksik · null · boş · bozuk · sıfır · negatif · nesne) her hâlde ÇÖZÜLÜR (alan yüzünden satır düşmez);
     `exitPrice.metin` yalnız pozitif sayıda dolu; `kapanisFiyati` = dolum, yoksa `closePrice` (c); `closePrice`
     her hâlde ham tik olarak aynen kalır.
  V1 VAKUM — kaynaklar okunur, probe derlenir; okunamayan = 🔴.

Koşum: python3 tools/numbers/k162_kapanis_dolum_guard.py · Mutasyon: `k162_kapanis_dolum_mutasyon.py` (SK_K162_KOK=<kopya>).
"""
from __future__ import annotations

import hashlib
import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

# `SK_K162_KOK`: mutasyon sınavının geçici kopyası (yalnız `*_mutasyon.py`).
KOK = Path(os.environ.get("SK_K162_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
MODEL = UYG / "Model" / "Position.swift"
PROBE = Path(__file__).resolve().parent / "k162_kapanis_dolum_probe.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

_TABAN = ('"id":"p1","userId":"u","symbol":"BTCUSDT","side":"LONG","fee":0,"entryPrice":"100000",'
          '"sizeUsd":"1000","marginUsd":"100","pnlUsd":"12","status":"CLOSED","openedAt":"2026-11-16T10:00:00.000Z",'
          '"mode":"MARKET","source":"MANUAL","actioned":false,"closePrice":"118000.5"')


def satir(ek: str = "") -> str:
    return "{" + _TABAN + ("," + ek if ek else "") + "}"


# (ad, ham JSON, beklenen exit, beklenen kapanisFiyati). `closePrice` her vakada "118000.5" (ham tik aynen).
VAKALAR = [
    ("alanlı metin", satir('"exitPrice":"117988.7"'), "117988.7", "117988.7"),
    ("alanlı sayı", satir('"exitPrice":117988.70125'), "117988.70125", "117988.70125"),
    ("alan yok (bugünkü sunucu)", satir(), None, "118000.5"),
    ("alan null (SK_1 olmayan eski satır)", satir('"exitPrice":null'), None, "118000.5"),
    ("alan boş metin", satir('"exitPrice":""'), None, "118000.5"),
    ("alan bozuk metin", satir('"exitPrice":"abc"'), None, "118000.5"),
    ("alan önek sayılı metin", satir('"exitPrice":"12abc"'), None, "118000.5"),
    ("alan sıfır", satir('"exitPrice":0'), None, "118000.5"),
    ("alan negatif", satir('"exitPrice":"-5"'), None, "118000.5"),
    ("alan nesne", satir('"exitPrice":{"v":1}'), None, "118000.5"),
    ("alan dizi", satir('"exitPrice":[1]'), None, "118000.5"),
    ("alan bool", satir('"exitPrice":true'), None, "118000.5"),
]


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"{p.name} okunamadı: {e}")
        return ""


def probe_kos(yasa: dict[str, list[str]], kaynaklar: list[tuple[str, str]], girdi: dict) -> dict | None:
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    h = hashlib.sha256(PROBE.read_bytes())
    for ad, metin in kaynaklar:
        h.update(ad.encode() + b"\0" + metin.encode())
    onbellek = Path(tempfile.gettempdir()) / f"sk-k162-{h.hexdigest()[:16]}"
    with tempfile.TemporaryDirectory(prefix="sk-k162-") as d:
        if not onbellek.is_file():
            dosyalar = []
            for ad, metin in kaynaklar:
                f = Path(d) / ad
                f.write_text(metin, encoding="utf-8")
                dosyalar.append(str(f))
            cikti = Path(d) / "probe"
            try:
                r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", *dosyalar, str(PROBE), "-o", str(cikti)],
                                   capture_output=True, text=True, env=env, timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return None
            if r.returncode != 0:
                hata = [l for l in r.stderr.splitlines() if "error:" in l] or r.stderr.strip().splitlines() or ["?"]
                yasa["D"].append(f"probe derlenmedi: {hata[0][-220:]}")
                return None
            cikti.replace(onbellek)
        g = Path(d) / "girdi.json"
        g.write_text(json.dumps(girdi), encoding="utf-8")
        try:
            k = subprocess.run([str(onbellek), str(g)], capture_output=True, text=True, timeout=120)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"probe koşmadı: {e}")
            return None
    if k.returncode != 0:
        yasa["D"].append(f"probe çöktü ({k.returncode}): {k.stderr.strip()[-200:]}")
        return None
    return json.loads(k.stdout)


def cozumleme(yasa: dict[str, list[str]], model: str) -> int:
    c = probe_kos(yasa, [("a.swift", model)], {"satirlar": [v[1] for v in VAKALAR]})
    if c is None:
        return 0
    cozum = c.get("cozum", [])
    if len(cozum) != len(VAKALAR):
        yasa["V1"].append(f"probe {len(cozum)} sonuç verdi, {len(VAKALAR)} beklendi")
        return 0
    for (ad, _, exit_b, kap_b), s in zip(VAKALAR, cozum):
        if not s.get("ok"):
            yasa["D"].append(f"{ad}: `Position` çözülmedi (ekleme alanı yüzünden satır düştü)")
            continue
        if s.get("exit") != exit_b:
            yasa["D"].append(f"{ad}: exitPrice.metin {s.get('exit')!r}, beklenen {exit_b!r}")
        if s.get("kapanis") != kap_b:
            yasa["D"].append(f"{ad}: kapanisFiyati {s.get('kapanis')!r}, beklenen {kap_b!r} (dolum, yoksa closePrice)")
        if s.get("close") != "118000.5":
            yasa["D"].append(f"{ad}: closePrice {s.get('close')!r} — ham tik aynen kalmalı")
    return len(VAKALAR)


def main() -> int:
    yasa: dict[str, list[str]] = {"D": [], "V1": []}
    model = oku(MODEL, yasa)
    n = cozumleme(yasa, model) if model else 0
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 k162_kapanis_dolum:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ k162_kapanis_dolum: D {n} çözümleme vakası (alanlı metin/sayı → dolum · alansız/null/bozuk → closePrice, "
          f"satır düşmez, ham tik aynen)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
