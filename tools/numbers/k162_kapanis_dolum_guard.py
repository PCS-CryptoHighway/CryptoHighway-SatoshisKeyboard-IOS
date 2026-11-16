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
  K  KAPANIŞ ROLÜ → DOLUM — (K1) Classic geçmiş kartı: `TradesList` karta `position.kapanisFiyati` geçer, ham
     `position.closePrice` geçmez; `TradesCard` «Entry / Close» · «Filled at» sapması · ENGRAVE «KAPANIŞ» üçü de bu
     parametreyi basar. (K2) Proving «closed at» + Reckoning'in gerçekleşen kapanışı: `ProvingDususKopru`
     `p.kapanisFiyati` okur; swiftc köprü vakaları (STOP_LOSS · LIQUIDATION, alanlı / alansız) satırın `closePrice`'ı =
     dolum, yoksa tik. (K3) ROL HARİTASI: uygulamadaki her `<alıcı>.closePrice` okuması sınıflandırılmış tabloda
     (`ROL_HARITASI`: kapanış rolü → dolum · tik rolü → kalır · okuyan yok); tabloda olmayan yeni okuma = 🔴
     (önce sınıflandır). Tablodaki bir okuma kaybolursa ⓘ değil 🔴 (tablo bayatlar).
  R  RECORDHALL TİKİ (karar d) — «THE TICK THAT CLOSED IT» mark'ta kalır: `RecordHallKaynak` dosyaya `fiyat(p.closePrice)`
     yazar, `RecordHallView` `recordhall.file.closingTick` alanına `dosya.closePrice` basar; RecordHall* kodunda
     `kapanisFiyati` / `exitPrice` YOK (yanlışlıkla dolum okumasın); söz EN «THE TICK THAT CLOSED IT» · TR «KAPATAN TICK»
     (`RecordHall.strings` + `RecordHallMetin` yedeği) değişmez; ikinci satır yok (alan tek kez).
  S  SÖZLEŞME (`/active-intel` Classic satırı, sunucu kökü `sunucu_kok` kapısından: `SK_SUNUCU_WORKTREE` / `CHW_SERVER`)
     — (S1) `activeMission.controller.ts` `INTERNAL_FIELDS` ne `closePrice`'ı (geri düşüş, karar c) ne `exitPrice`'ı
     (dolum, karar b) teldan siler. (S2) DURUM: `sanitizeMission` `result.exitPrice`'ı yazıyorsa «BAĞLI», yazmıyorsa
     «BEKLİYOR» — ikisi de YEŞİL: alan yokken istemci `closePrice` basar (bugünkü sayı), alan inince dolum basar;
     iOS tarafında alan isteğe bağlıdır (`ios_sozlesme_guard` opsiyonel alanı yargılamaz; çözülme D yasasında).
     İniş sırası serbesttir: önce iOS → bugünkü sayı; önce Server → eski iOS alanı yok sayar (Swift bilinmeyen anahtarı
     atlar). Kontrolcü dosyası okunamazsa 🔴 (ölçülemedi).
  V1 VAKUM — kaynaklar okunur, probe derlenir; okunamayan = 🔴.

Koşum: python3 tools/numbers/k162_kapanis_dolum_guard.py · Mutasyon: `k162_kapanis_dolum_mutasyon.py` (SK_K162_KOK=<kopya>).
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

# `SK_K162_KOK`: mutasyon sınavının geçici kopyası (yalnız `*_mutasyon.py`).
KOK = Path(os.environ.get("SK_K162_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
MODEL = UYG / "Model" / "Position.swift"
RECKONING = UYG / "Components" / "Reckoning" / "ReckoningCore.swift"
KOPRU = UYG / "Components" / "Proving" / "ProvingDususKopru.swift"
BUYUK = UYG / "Utils" / "BuyukHarf.swift"
LISTE = UYG / "Components" / "CryptoMarket" / "TradesList.swift"
KART = UYG / "Components" / "CryptoMarket" / "TradesCard.swift"
RH = UYG / "Components" / "RecordHall"
SRV_KONTROLCU = Path("src/features/leverage/activeMission/activeMission.controller.ts")
RH_SOZ = [(UYG / "Localization" / "en.lproj" / "RecordHall.strings", '"recordhall.file.closingTick" = "THE TICK THAT CLOSED IT";'),
          (UYG / "Localization" / "tr.lproj" / "RecordHall.strings", '"recordhall.file.closingTick" = "KAPATAN TICK";'),
          (RH / "RecordHallMetin.swift", '"recordhall.file.closingTick": "THE TICK THAT CLOSED IT",')]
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


# Köprü vakaları: (ad, ham JSON, beklenen satır closePrice | None = satır doğmaz).
_KOPRU_TABAN = _TABAN.replace('"status":"CLOSED"', '"status":"CLOSED","closedAt":"2026-11-16T11:00:00.000Z"')


def kopru_satiri(ek: str) -> str:
    return "{" + _KOPRU_TABAN + "," + ek + "}"


KOPRU_VAKALARI = [
    ("stop alanlı", kopru_satiri('"closeReason":"STOP_LOSS","stopLossPrice":"118100","exitPrice":"117988.7"'), "117988.7"),
    ("stop alansız", kopru_satiri('"closeReason":"STOP_LOSS","stopLossPrice":"118100"'), "118000.5"),
    ("likidasyon alanlı sayı", kopru_satiri('"closeReason":"LIQUIDATION","liquidationPrice":"118010","exitPrice":117990.25'),
     "117990.25"),
    ("likidasyon alan null", kopru_satiri('"closeReason":"LIQUIDATION","liquidationPrice":"118010","exitPrice":null'),
     "118000.5"),
    ("elle kapanış (düşüş değil)", kopru_satiri('"closeReason":"MANUAL","exitPrice":"117988.7"'), None),
]

# K3 · ROL HARİTASI — `<alıcı>.closePrice` okumaları (yorum ayıklanmış kod). Anahtar: (dosya CryptoHighway/'ya göre, alıcı).
# Değer: (rol, ne yapıldı). Yeni okuma tabloya girmeden yeşil olmaz.
ROL_HARITASI = {
    ("Components/Proving/ProvingLedgerView.swift", "satir"):
        ("kapanış rolü (Proving «closed at»)", "dolum — `ReckoningRow.closePrice` köprüde `kapanisFiyati`ndan"),
    ("Components/Reckoning/ReckoningCore.swift", "self"):
        ("kapanış rolü (Reckoning gerçekleşen kapanış)", "dolum — aynı `ReckoningRow` alanı"),
    ("Components/RecordHall/RecordHallKaynak.swift", "p"):
        ("tik rolü («THE TICK THAT CLOSED IT»)", "kalır — karar (d), R yasası"),
    ("Components/RecordHall/RecordHallReading.swift", "self"):
        ("tik rolü (RecordHall dosya alanı)", "kalır — karar (d)"),
    ("Components/RecordHall/RecordHallView.swift", "dosya"):
        ("tik rolü (`recordhall.file.closingTick`)", "kalır — karar (d), R yasası"),
    ("SK/Uyanis/SKUyanisArcadeSahnesi.swift", "g"):
        ("tik rolü (Arcade turunun kapanış tiki, kilit ↔ kapanış)", "kalır — pozisyon kapanışı değil"),
    ("SK/Ekranlar/Arcade/SKTurMasasi.swift", "sonuc"):
        ("tik rolü (Arcade tur sonucu kapanış tiki)", "kalır — pozisyon kapanışı değil"),
}
_OKUMA = re.compile(r"\b(\w+)\??\.closePrice\b")


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*[\s\S]*?\*/", "", t)
    return re.sub(r"//[^\n]*", "", t)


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


def cozumleme(yasa: dict[str, list[str]], kaynaklar: list[tuple[str, str]]) -> tuple[int, int]:
    c = probe_kos(yasa, kaynaklar, {"satirlar": [v[1] for v in VAKALAR], "kopru": [v[1] for v in KOPRU_VAKALARI]})
    if c is None:
        return 0, 0
    kopru = c.get("kopru", [])
    if len(kopru) != len(KOPRU_VAKALARI):
        yasa["V1"].append(f"probe köprüde {len(kopru)} sonuç verdi, {len(KOPRU_VAKALARI)} beklendi")
    else:
        for (ad, _, beklenen), s in zip(KOPRU_VAKALARI, kopru):
            if s != beklenen:
                yasa["K"].append(f"K2 köprü {ad}: satır closePrice {s!r}, beklenen {beklenen!r} (dolum, yoksa tik)")
    cozum = c.get("cozum", [])
    if len(cozum) != len(VAKALAR):
        yasa["V1"].append(f"probe {len(cozum)} sonuç verdi, {len(VAKALAR)} beklendi")
        return 0, len(kopru)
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
    return len(VAKALAR), len(kopru)


def kapanis_yuzeyleri(yasa: dict[str, list[str]]) -> int:
    liste = yorumsuz(oku(LISTE, yasa))
    kart = yorumsuz(oku(KART, yasa))
    kopru = yorumsuz(oku(KOPRU, yasa))
    if liste:
        if not re.search(r"closePrice:\s*position\.kapanisFiyati\s*\?\?\s*\"\"", liste):
            yasa["K"].append("K1 `TradesList` karta `closePrice: position.kapanisFiyati ?? \"\"` geçmiyor (kapanış = dolum)")
        if re.search(r"position\.closePrice\b", liste):
            yasa["K"].append("K1 `TradesList` ham `position.closePrice` okuyor (mark tiki kapanış rolünde)")
    if kart:
        # «Entry / Close» değeri · «Filled at» sapması (dolum sayısı + oran) · ENGRAVE «KAPANIŞ».
        if len(re.findall(r"formattedPrice\(closePrice, dil: AppLocale\.paraDili\)", kart)) < 3:
            yasa["K"].append("K1 `TradesCard` «Entry / Close» · «Filled at» · ENGRAVE üçü `closePrice` parametresini basmıyor")
        if "let fillValue = Double(closePrice)" not in kart:
            yasa["K"].append("K1 `TradesCard` «Filled at» sapması `closePrice` parametresinden (dolum) hesaplanmıyor")
        if re.search(r"\b(?:kapanisFiyati|exitPrice|markPrice)\b", kart):
            yasa["K"].append("K1 `TradesCard` kapanış sayısını parametre dışından okuyor (tek kaynak: çağıranın `kapanisFiyati`)")
    if kopru:
        if not re.search(r"let kapanis = p\.kapanisFiyati\.flatMap", kopru):
            yasa["K"].append("K2 `ProvingDususKopru` kapanışı `p.kapanisFiyati`ndan okumuyor")
        if re.search(r"\bp\.closePrice\b", kopru):
            yasa["K"].append("K2 `ProvingDususKopru` ham `p.closePrice` okuyor (mark tiki «closed at»ta)")
    # K3 rol haritası
    bulunan: set[tuple[str, str]] = set()
    dosya_n = 0
    for f in sorted(UYG.rglob("*.swift")):
        try:
            metin = f.read_text(encoding="utf-8")
        except OSError as e:
            yasa["V1"].append(f"{f.name} okunamadı: {e}")
            continue
        if "closePrice" not in metin:
            continue
        dosya_n += 1
        rel = f.relative_to(UYG).as_posix()
        for m in _OKUMA.finditer(yorumsuz(metin)):
            anahtar = (rel, m.group(1))
            bulunan.add(anahtar)
            if anahtar not in ROL_HARITASI:
                yasa["K"].append(f"K3 sınıflandırılmamış okuma `{m.group(1)}.closePrice` ({rel}) — kapanış rolü mü "
                                 f"(→ `kapanisFiyati`), tik rolü mü? Önce ROL_HARITASI'na yaz")
    for anahtar in ROL_HARITASI:
        if anahtar not in bulunan:
            yasa["K"].append(f"K3 tablodaki okuma yok: `{anahtar[1]}.closePrice` ({anahtar[0]}) — tablo bayat")
    if dosya_n == 0:
        yasa["V1"].append("`closePrice` geçen hiç dosya bulunamadı (tarama kökü yanlış)")
    return len(bulunan)


def recordhall(yasa: dict[str, list[str]]) -> int:
    kaynak = yorumsuz(oku(RH / "RecordHallKaynak.swift", yasa))
    gorunum = yorumsuz(oku(RH / "RecordHallView.swift", yasa))
    if kaynak and "closePrice: fiyat(p.closePrice)," not in kaynak:
        yasa["R"].append("`RecordHallKaynak` dosyaya kapanış TİKİNİ (`fiyat(p.closePrice)`) yazmıyor")
    if gorunum:
        n = len(re.findall(r'"recordhall\.file\.closingTick"', gorunum))
        if 'alan("recordhall.file.closingTick", sayi(dosya.closePrice))' not in gorunum:
            yasa["R"].append("`RecordHallView` «THE TICK THAT CLOSED IT» alanına `dosya.closePrice` basmıyor")
        if n != 1:
            yasa["R"].append(f"`recordhall.file.closingTick` alanı {n} kez (tek satır; ikinci satır yok — karar d)")
    n_dosya = 0
    for f in sorted(RH.glob("RecordHall*.swift")):
        n_dosya += 1
        m = re.search(r"\b(kapanisFiyati|exitPrice|KapanisDolumu)\b", yorumsuz(oku(f, yasa)))
        if m:
            yasa["R"].append(f"{f.name} `{m.group(1)}` okuyor — RecordHall tiki dolumla ezilir (karar d)")
    if n_dosya == 0:
        yasa["V1"].append("RecordHall dosyası bulunamadı")
    for f, satir_ in RH_SOZ:
        metin = oku(f, yasa)
        if metin and satir_ not in metin:
            yasa["R"].append(f"{f.parent.name}/{f.name}: tik sözü değişmiş (beklenen `{satir_}`)")
    return n_dosya


def sozlesme(yasa: dict[str, list[str]]) -> str:
    sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
    from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)
    kok = ortak_kok("ev")
    f = kok / SRV_KONTROLCU
    try:
        ham = f.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"Server kontrolcüsü okunamadı ({kok.name}/{SRV_KONTROLCU}): {e} — ölçülemedi")
        return "ÖLÇÜLEMEDİ"
    kod = yorumsuz(ham)
    m = re.search(r"const INTERNAL_FIELDS = \[(.*?)\]", kod, flags=re.S)
    if not m:
        yasa["S"].append("`INTERNAL_FIELDS` bulunamadı (silinen alan listesi ölçülemedi)")
    else:
        for ad in ("closePrice", "exitPrice"):
            if re.search(r"['\"]" + ad + r"['\"]", m.group(1)):
                yasa["S"].append(f"`INTERNAL_FIELDS` `{ad}`'ı teldan siliyor — "
                                 + ("geri düşüş (karar c) kırılır" if ad == "closePrice" else "dolum (karar b) istemciye inmez"))
    if "sanitizeMission" not in kod:
        yasa["S"].append("`sanitizeMission` bulunamadı (Classic satırının tel biçimi ölçülemedi)")
    return "BAĞLI" if re.search(r"\bresult\.exitPrice\s*=", kod) else "BEKLİYOR"


def main() -> int:
    yasa: dict[str, list[str]] = {"D": [], "K": [], "R": [], "S": [], "V1": []}
    kaynaklar = [(ad, oku(p, yasa)) for ad, p in
                 (("a.swift", MODEL), ("b.swift", RECKONING), ("c.swift", KOPRU), ("d.swift", BUYUK))]
    n, nk = cozumleme(yasa, kaynaklar) if all(m for _, m in kaynaklar) else (0, 0)
    nr = kapanis_yuzeyleri(yasa)
    nh = recordhall(yasa)
    durum = sozlesme(yasa)
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 k162_kapanis_dolum:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ k162_kapanis_dolum: D {n} çözümleme vakası (alanlı metin/sayı → dolum · alansız/null/bozuk → closePrice, "
          f"satır düşmez, ham tik aynen) · K Classic kart (Entry / Close · Filled at · ENGRAVE) + köprü {nk} vaka "
          f"(Proving closed at + Reckoning) dolum · rol haritası {nr} okuma sınıflı · R RecordHall tiki mark'ta ({nh} dosya, "
          f"dolum okuması 0, söz EN + TR aynen) · S `/active-intel` `closePrice` + `exitPrice` silinmez, Server alanı {durum}"
          + (" (istemci bugün `closePrice` basar)" if durum == "BEKLİYOR" else ""))
    return 0


if __name__ == "__main__":
    sys.exit(main())
