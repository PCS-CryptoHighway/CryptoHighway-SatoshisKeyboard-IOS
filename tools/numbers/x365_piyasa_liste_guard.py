#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X364 · X365 · X372 (TF 2017 son doğrulama 5cedb065 · RAPOR-AKIS-1, 2026-11-17) · mutasyon: x365_piyasa_liste_mutasyon.py

  R  YUVARLANAN SIFIR NÖTR (X364) — Pro › Pozisyonlar satırı küçük zararı «$0,00» KIRMIZI basıyordu (`PositionsCard`
     rengi ham `pnlUsd.hasPrefix("-")`dan). Tek kural `skYonRengi(yon, kar:, zarar:, notr:)` (`SKPiyasaParcalari`):
     `skParaYonRengi` / `skYuzdeYonRengi` ona devreder. Satır kartları (`PositionsCard` · `TradesCard`): tutar rengi
     `P1XSymbol.yon(pnlUsd)` (basılan cent), yüzde rengi `SKSanalDolar.yuzdeYonu(…)` (KARAR 160 c: yüzde kendi değerinden);
     tutar `Text`i tutar rengini, yüzde `Text`i yüzde rengini okur; ham `hasPrefix("-")` renk kaynağı değil. 24 sa
     değişim çipleri (`CoinAction` · `FavoritesCoins`) metnin kendi işaretinden (`skMetinYonu`): işaretsiz «%0,00» nötr.
     swiftc: `P1XSymbol.yon` −0,4 P1X → 0 · −0,5 → −1 · +0,4 → 0 · biçimsiz → 0; `skMetinYonu` «%0,00» 0 · «-%0,10» −1 ·
     «+0.30%» 1 · «—» 0.
  G  TEK GRAFİK İSTEĞİ (X372) — yanlış coin dönüşünde aynı saniyede iki `/market/chart` (Piyasa `onAppear` D1 `start` +
     grafik bölümünün `.task`ı). `SKGrafikIstekTekligi.ikinciMi` KOŞAR (swiftc): aynı numara + anahtar + < 2 sn → ikinci;
     başka sembol / aralık / sahip, ilerlemiş numara (devir), 2 sn ve sonrası, uçuş yok → yeni istek. `MarketViewModel.start`
     bu kapıyla `grafikIstekNo += 1`den ÖNCE döner, uçuşu numarasıyla yazar; bitiş (sıradaki istekse) ve `stop` uçuşu siler.
  V1 VAKUM — dosyalar okunur, swiftc koşar; değilse 🔴.

Kök: `SK_X365_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X365_KOK") or Path(__file__).resolve().parents[2])
APP = KOK / "CryptoHighway"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

F = {
    "parca": "SK/Bilesen/SKPiyasaParcalari.swift",
    "p1x": "Extensions&Enums/P1XSymbol.swift",
    "poz": "Components/CryptoMarket/Positions/PositionsCard.swift",
    "islem": "Components/CryptoMarket/TradesCard.swift",
    "cip": "Components/CryptoMarket/CoinAction.swift",
    "fav": "Components/CryptoMarket/FavoritesCoins.swift",
    "teklik": "ViewModel/MarketVM/SKGrafikIstekTekligi.swift",
    "mvm": "ViewModel/MarketViewModel.swift",
}
# `SKSanalDolar.yon`un derlenebilir kapanışı (sk_pnl_renk_guard'ın kaynak listesi).
SAF_KAYNAK = ["SK/Cekirdek/SKSanalDolar.swift", "SK/Cekirdek/SKSayi.swift", "Extensions&Enums/SymbolFormatting.swift",
              "Utils/BuyukHarf.swift"]


def oku(rel: str, yasa: dict[str, list[str]]) -> str:
    try:
        return (APP / rel).read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {rel} ({e})")
        return ""


def kod(metin: str) -> str:
    """`//` ve `/* … */` yorumlarını atar (dizeler kalır)."""
    metin = re.sub(r"/\*.*?\*/", "", metin, flags=re.S)
    out = []
    for l in metin.splitlines():
        if l.strip().startswith("//"):
            continue
        i = l.find(" //")
        if i >= 0 and l[:i].count('"') % 2 == 0:
            l = l[:i]
        out.append(l)
    return "\n".join(out)


def govde(t: str, imza: str) -> str:
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("{", i)
    if j < 0:
        return ""
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[i:k + 1]
    return ""


def text_rengi(t: str, metin_adi: str) -> str:
    """`Text("\\(metin_adi)")` satırından sonraki ilk `.foregroundStyle(…)`un içi."""
    i = t.find(f'Text("\\({metin_adi})")')
    if i < 0:
        return ""
    m = re.compile(r"\.foregroundStyle\(([^)\n]*)\)").search(t, i)
    return m.group(1).strip() if m and m.start() - i < 400 else ""


PROBE_R = r"""
enum PX {
    __P1X__
}
__METIN__
var fail = 0
func bak(_ ad: String, _ a: Int, _ b: Int) { if a == b { print("OK R " + ad) } else { print("FAIL R \(ad): \(a) ≠ \(b)"); fail += 1 } }
bak("yon(-0.4)", PX.yon(-0.4), 0)
bak("yon(-0.5)", PX.yon(-0.5), -1)
bak("yon(0.4)", PX.yon(0.4), 0)
bak("yon(0.6)", PX.yon(0.6), 1)
bak("yon(\"-0.4\")", PX.yon("-0.4"), 0)
bak("yon(\"-12.5\")", PX.yon("-12.5"), -1)
bak("yon(\"abc\")", PX.yon("abc"), 0)
bak("yon(nil)", PX.yon(nil as String?), 0)
bak("metin %0,00", skMetinYonu(SKSayi.yuzde(-0.001, dil: .tr)), 0)
bak("metin -%0,10", skMetinYonu(SKSayi.yuzde(-0.1, dil: .tr)), -1)
bak("metin +0.30%", skMetinYonu(SKSayi.yuzde(0.3, dil: .en)), 1)
bak("metin —", skMetinYonu("—"), 0)
"""

PROBE_G = r"""
var fail = 0
func bak(_ ad: String, _ a: Bool, _ b: Bool) { if a == b { print("OK G " + ad) } else { print("FAIL G \(ad): \(a) ≠ \(b)"); fail += 1 } }
let k = SKGrafikIstekTekligi.anahtar(sembol: "ETH", aralik: "1s", sahip: "piyasa")
let u = SKGrafikUcusu(no: 7, anahtar: k, an: 100)
bak("aynı saniye ikinci", SKGrafikIstekTekligi.ikinciMi(ucusta: u, sonNo: 7, anahtar: k, simdi: 100.4), true)
bak("1,9 sn ikinci", SKGrafikIstekTekligi.ikinciMi(ucusta: u, sonNo: 7, anahtar: k, simdi: 101.9), true)
bak("2 sn yeni", SKGrafikIstekTekligi.ikinciMi(ucusta: u, sonNo: 7, anahtar: k, simdi: 102), false)
bak("uçuş yok", SKGrafikIstekTekligi.ikinciMi(ucusta: nil, sonNo: 7, anahtar: k, simdi: 100), false)
bak("devir (numara ilerledi)", SKGrafikIstekTekligi.ikinciMi(ucusta: u, sonNo: 8, anahtar: k, simdi: 100), false)
bak("başka sembol", SKGrafikIstekTekligi.ikinciMi(ucusta: u, sonNo: 7, anahtar: SKGrafikIstekTekligi.anahtar(sembol: "BTC", aralik: "1s", sahip: "piyasa"), simdi: 100), false)
bak("başka aralık", SKGrafikIstekTekligi.ikinciMi(ucusta: u, sonNo: 7, anahtar: SKGrafikIstekTekligi.anahtar(sembol: "ETH", aralik: "1m", sahip: "piyasa"), simdi: 100), false)
bak("başka sahip (Pro)", SKGrafikIstekTekligi.ikinciMi(ucusta: u, sonNo: 7, anahtar: SKGrafikIstekTekligi.anahtar(sembol: "ETH", aralik: "1s", sahip: "pro"), simdi: 100), false)
bak("sahipsiz ≠ piyasa", SKGrafikIstekTekligi.ikinciMi(ucusta: u, sonNo: 7, anahtar: SKGrafikIstekTekligi.anahtar(sembol: "ETH", aralik: "1s", sahip: nil), simdi: 100), false)
bak("saat geri", SKGrafikIstekTekligi.ikinciMi(ucusta: u, sonNo: 7, anahtar: k, simdi: 99), false)
"""


def swiftc(kaynak: str, harf: str, beklenen: int, yasa: dict[str, list[str]]) -> int:
    with tempfile.TemporaryDirectory(prefix="x365-") as t:
        src = Path(t) / "main.swift"
        src.write_text(kaynak, encoding="utf-8")
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        try:
            d = subprocess.run(["xcrun", "swiftc", "-swift-version", "5", str(src), "-o", str(Path(t) / "p")], env=env,
                               capture_output=True, text=True, timeout=300)
            if d.returncode != 0:
                hata = [x for x in d.stderr.splitlines() if "error:" in x][:1] or d.stderr.strip().splitlines()[-1:]
                yasa[harf].append(f"probe derlenmedi: {hata[0][-220:] if hata else ''}")
                return 0
            k = subprocess.run([str(Path(t) / "p")], capture_output=True, text=True, timeout=60)
        except (FileNotFoundError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşulamadı: {e}")
            return 0
    satir = k.stdout.splitlines()
    for x in satir:
        if x.startswith("FAIL "):
            yasa[harf].append(x[5:])
    gelen = len([x for x in satir if x.startswith(("OK ", "FAIL "))])
    if gelen != beklenen:
        yasa[harf].append(f"{harf} vakaları eksik ({gelen}/{beklenen}; çıkış {k.returncode})")
    return len([x for x in satir if x.startswith("OK ")])


def yasa_r(h: dict[str, str], yasa: dict[str, list[str]]) -> int:
    r = yasa["R"]
    parca = kod(h["parca"])
    yr = govde(parca, "func skYonRengi(")
    if not re.search(r"yon\s*>\s*0\s*\?\s*kar\s*:\s*\(\s*yon\s*<\s*0\s*\?\s*zarar\s*:\s*notr\s*\)", yr):
        r.append("skYonRengi: +1 kâr · −1 zarar · 0 nötr değil")
    if "notr: Color = .rdlSoluk" not in yr:
        r.append("skYonRengi nötrü .rdlSoluk değil")
    if "skYonRengi(SKSanalDolar.yon(usd))" not in govde(parca, "func skParaYonRengi("):
        r.append("skParaYonRengi tek kurala (skYonRengi · SKSanalDolar.yon) devretmiyor")
    if "skYonRengi(SKSanalDolar.yuzdeYonu(pct))" not in govde(parca, "func skYuzdeYonRengi("):
        r.append("skYuzdeYonRengi tek kurala (skYonRengi · yuzdeYonu) devretmiyor")
    p1x = kod(h["p1x"])
    if "SKSanalDolar.yon(p1x / p1xDolar)" not in govde(p1x, "static func yon(_ p1x: Double)"):
        r.append("P1XSymbol.yon(Double) basılan sanal $'ın yönü (SKSanalDolar.yon(p1x / p1xDolar)) değil")
    for ad in ("poz", "islem"):
        t = kod(h[ad])
        tutar = govde(t, "private var pnlValueColor:")
        yuzde = govde(t, "private var pnlPercentColor:")
        if "skYonRengi(P1XSymbol.yon(pnlUsd)" not in tutar:
            r.append(f"{F[ad]}: tutar rengi basılan cent'in yönünden (skYonRengi(P1XSymbol.yon(pnlUsd)…)) değil")
        if "skYonRengi(SKSanalDolar.yuzdeYonu(pnlPercent(pnlUsd: pnlUsd, marginUsd: marginUsd))" not in yuzde:
            r.append(f"{F[ad]}: yüzde rengi yüzdenin kendi yönünden değil")
        if "isLoss" in tutar + yuzde or "hasPrefix" in tutar + yuzde:
            r.append(f"{F[ad]}: PnL rengi ham işarete (isLoss / hasPrefix) dayanıyor")
        if text_rengi(t, "pnlValueText") != "pnlValueColor":
            r.append(f"{F[ad]}: tutar Text'i tutar rengini okumuyor ({text_rengi(t, 'pnlValueText') or 'yok'})")
        if text_rengi(t, "pnlPercentText") != "pnlPercentColor":
            r.append(f"{F[ad]}: yüzde Text'i yüzde rengini okumuyor ({text_rengi(t, 'pnlPercentText') or 'yok'})")
    for ad in ("cip", "fav"):
        t = kod(h[ad])
        if "skYonRengi(skMetinYonu(pnl)" not in t:
            r.append(f"{F[ad]}: 24 sa çipi rengi metnin kendi işaretinden (skYonRengi(skMetinYonu(pnl)…)) değil")
        if re.search(r'pnl\.hasPrefix\("-"\)\s*\?\s*Color\.brandRed\s*:\s*Color\.brandGreen', t):
            r.append(f"{F[ad]}: işaretsiz «%0,00» yeşil (ham hasPrefix dalı)")
    # swiftc: P1XSymbol.yon + skMetinYonu gerçek gövdeleri
    p1x_ham = h["p1x"]
    parcalar = [re.search(r"static let p1xDolar: Double = [0-9.]+", p1x_ham)]
    if not parcalar[0]:
        r.append("P1XSymbol.p1xDolar bulunamadı")
        return 0
    yon_d = govde(p1x_ham, "static func yon(_ p1x: Double)")
    yon_s = govde(p1x_ham, "static func yon(_ p1x: String?)")
    sayi = govde(p1x_ham, "static func sayi(_ metin: String?)")
    metin = govde(h["parca"], "func skMetinYonu(")
    if not (yon_d and yon_s and sayi and metin):
        r.append("swiftc: P1XSymbol.yon / sayi / skMetinYonu gövdesi bulunamadı")
        return 0
    try:
        saf = "\n".join((APP / s).read_text(encoding="utf-8") for s in SAF_KAYNAK)
    except OSError as e:
        yasa["V1"].append(f"saf kaynak okunamadı: {e}")
        return 0
    p1x_blok = "\n    ".join([parcalar[0].group(0), yon_d, yon_s, sayi])
    return swiftc(saf + "\n" + PROBE_R.replace("__P1X__", p1x_blok).replace("__METIN__", metin), "R", 12, yasa)


def yasa_g(h: dict[str, str], yasa: dict[str, list[str]]) -> int:
    g = yasa["G"]
    mvm = kod(h["mvm"])
    st = govde(mvm, "func start(")
    kapi = st.find("if SKGrafikIstekTekligi.ikinciMi(ucusta: grafikUcusu, sonNo: grafikIstekNo, anahtar: ucusAnahtari, simdi: simdi) { return }")
    artis = st.find("grafikIstekNo += 1")
    if kapi < 0:
        g.append("MarketViewModel.start aynı uçan isteği (ikinciMi) denetlemiyor")
    elif artis < 0 or kapi > artis:
        g.append("ikinciMi kapısı grafikIstekNo += 1'den sonra (kendi numarasını görüp hep yeni ister)")
    if "SKGrafikIstekTekligi.anahtar(sembol: cleanSymbol, aralik: interval, sahip: sahip)" not in st:
        g.append("uçuş anahtarı sembol · aralık · sahip değil")
    yaz = st.find("grafikUcusu = SKGrafikUcusu(no: istekNo, anahtar: ucusAnahtari, an: simdi)")
    if yaz < 0 or yaz < artis:
        g.append("uçuş, isteğin numarasıyla yazılmıyor")
    bitis = re.search(r"guard let self, self\.grafikIstekNo == istekNo else \{ return \}\s*\n\s*self\.grafikUcusu = nil", st)
    if not bitis:
        g.append("isteğin bitişi (yanıt / hata) uçuşu silmiyor — aynı istek bir daha atılamaz")
    sp = govde(mvm, "func stop(")
    if "grafikUcusu = nil" not in sp:
        g.append("stop uçuşu silmiyor — kesilen istekten sonra aynı istek 2 sn atılamaz")
    elif sp.find("grafikUcusu = nil") < sp.find("if let sahip, grafikSahibi != sahip { return }"):
        g.append("stop uçuşu sahip denetiminden ÖNCE siliyor (başkasının uçuşunu düşürür)")
    t = h["teklik"]
    if not t:
        return 0
    return swiftc(t + "\n" + PROBE_G, "G", 10, yasa)


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("R", "G", "V1")}
    h = {k: oku(v, yasa) for k, v in F.items()}
    if yasa["V1"]:
        return bitir(yasa, 0)
    n = yasa_r(h, yasa)
    n += yasa_g(h, yasa)
    return bitir(yasa, n)


def bitir(yasa: dict[str, list[str]], n: int) -> int:
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x365_piyasa_liste:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x365_piyasa_liste: R yuvarlanan sıfır nötr (satır kartları · 24 sa çipleri, tek kural skYonRengi) · "
          f"G yanlış coin dönüşünde tek grafik isteği · swiftc {n} vaka")
    return 0


if __name__ == "__main__":
    sys.exit(main())
