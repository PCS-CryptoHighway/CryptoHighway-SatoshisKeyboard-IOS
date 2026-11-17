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
  L  LİSTEYE ERİŞİM (X365 kökü) — Piyasa › Pozisyonlar «boş» değildi: satırlar kıvrımın altındaydı, grafik
     (`OverlayGestureView`) `.gesture(DragGesture(minimumDistance: 0))` ile dikey sürüklemeyi yutuyordu, sayfa kaymıyordu
     (cihazda ölçüldü; `.simultaneousGesture` de yetmedi). Grafiğin dokunuşu `SKGrafikDokunmaKatmani` (UIKit): sürükleme
     tanıyıcısı yalnız ilk hareket YATAYSA başlar (`gestureRecognizerShouldBegin` → `SKGrafikSuruklemeYonu.sec`), sayfanın
     sürüklemesi onun düşmesini bekler (`shouldBeRequiredToFailBy` → UIScrollView pan); uzun basış 0,4 sn / 15 pt; tek
     parmak sürükleme; yakınlaştırma yalnız sürüklemeyle birlikte. `OverlayGestureView`de SwiftUI `DragGesture` /
     `MagnificationGesture` YOK, katman kurulur; kaydırma incelemede çalışmaz. swiftc 8 vaka: ölü bölge (< 6 pt) karar yok ·
     yatay · dikey · eşitlik yatay · işaretten bağımsız.
  D  DÜZEN DÖNGÜSÜ YOK (X365, cihazda bulundu; aday 5cedb065'te de var) — liste erişilir olunca: aşağı kaydırılmışken
     içerik kısalınca (Tümünü Kapat · satır kapanışı) ana thread düzen döngüsünde kaldı (%99–114 CPU, kare donuk,
     kapatma isteği gitmedi; örnekte `GeometryActionBinder` → `UpdateGroup.dispatchActions`). Market'in ölçü eylemleri
     (grafik tepesi · sekme başlığı boyu) BİR KEZ yazar (`guard … == 0`), pencere boyu yalnız ≥ 1 pt değişince.
  T  DOKUNMA KARARI (denetim tur 19 § 6, swiftc) — katmanın kararları saf: `SKGrafikDokunmaKarari.evre` (began/changed →
     sürüyor · ended/cancelled/failed → bitti · possible → yok), `panBaslar` (ölü bölge dışında yön; içinde hızın yönü,
     yavaş dikey → sayfa), `SKGrafikDokunmaHali.bitir` (inceleme kapanır, seçim / son çeviri sıfır). Katmanın üç işleyicisi
     evreyi, `gestureRecognizerShouldBegin` `panBaslar`ı, `CandleStickGraph.suruklemeBitti` `bitir` sonucunu uygular.
  W  WEB GRAFİĞİ AYNI KURAL (X396 · X397, swiftc) — `TradingChart` (LWC 4.0): `trackingMode.exitMode` =
     `SKGrafikDokunmaKarari.lwcIzlemeCikisi` (0 = onTouchEnd; varsayılan onNextTap artı imlecini bırakınca tutuyor, izleme
     kipinde bölme dikeyi sayfaya bırakmıyordu), `handleScroll.vertTouchDrag` = `lwcDikeySurukleme` (false). swiftc:
     bırakınca izleme bitmez (0) / sürer (1), izleme kipindeyken dikey sayfaya gitmez, kip yokken gider.
  S  BOŞ İKİNCİ SAYFA YOK (X365 günlüğü) — sunucu `/active-intel` son sayfada da `nextCursor` döndürüyor; istemci imleç var
     diye «daha fazla» sayınca son satırların `onAppear`ı her yenilemede `cursor=<son satır>` ile boş sayfa istiyordu.
     `PositionsViewModel` iki `setCanLoadMore` yazısı da `sonrakiSayfaVar(cursor:gelen:sayfa:)`dan; swiftc: imleç + dolu
     sayfa → var · imleç + eksik sayfa → yok · imleç yok → yok.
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
    "pvm": "ViewModel/PositionsViewModel.swift",
    "grafik": "Components/CryptoMarket/CandleStickGraph.swift",
    "yon": "Components/CryptoMarket/SKGrafikSuruklemeYonu.swift",
    "katman": "Components/CryptoMarket/SKGrafikDokunmaKatmani.swift",
    "market": "View/Main/Market/Market.swift",
    "ovm": "ViewModel/OrderViewModel.swift",
    "tc": "NewComponents/Crypto/TradingChart.swift",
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
    bitis = re.search(r"guard let self, self\.grafikIstekNo == istekNo else \{ return \}\s*\n\s*self\.isLoading = false\s*\n\s*self\.grafikUcusu = nil", st)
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


PROBE_S = r"""
enum PV {
    __FN__
}
var fail = 0
func bak(_ ad: String, _ a: Bool, _ b: Bool) { if a == b { print("OK S " + ad) } else { print("FAIL S \(ad): \(a) ≠ \(b)"); fail += 1 } }
bak("imleç + dolu sayfa", PV.sonrakiSayfaVar(cursor: "c", gelen: 20, sayfa: 20), true)
bak("imleç + eksik sayfa (sunucunun son sayfası)", PV.sonrakiSayfaVar(cursor: "c", gelen: 2, sayfa: 20), false)
bak("imleç + boş sayfa", PV.sonrakiSayfaVar(cursor: "c", gelen: 0, sayfa: 20), false)
bak("imleç yok", PV.sonrakiSayfaVar(cursor: nil, gelen: 20, sayfa: 20), false)
"""


PROBE_L = r"""
var fail = 0
func bak(_ ad: String, _ a: SKGrafikSuruklemeYonu?, _ b: SKGrafikSuruklemeYonu?) { if a == b { print("OK L " + ad) } else { print("FAIL L \(ad): \(String(describing: a)) ≠ \(String(describing: b))"); fail += 1 } }
bak("ölü bölge (3,3)", SKGrafikSuruklemeYonu.sec(dx: 3, dy: 3), nil)
bak("ölü bölge (5.9,-5.9)", SKGrafikSuruklemeYonu.sec(dx: 5.9, dy: -5.9), nil)
bak("yatay (10,2)", SKGrafikSuruklemeYonu.sec(dx: 10, dy: 2), .yatay)
bak("yatay sola (-10,4)", SKGrafikSuruklemeYonu.sec(dx: -10, dy: 4), .yatay)
bak("dikey (2,10)", SKGrafikSuruklemeYonu.sec(dx: 2, dy: 10), .dikey)
bak("dikey yukarı (0,-9)", SKGrafikSuruklemeYonu.sec(dx: 0, dy: -9), .dikey)
bak("eşitlik yatay (7,7)", SKGrafikSuruklemeYonu.sec(dx: 7, dy: 7), .yatay)
bak("tek eksen ölü bölgeden çıkınca karar (6,0)", SKGrafikSuruklemeYonu.sec(dx: 6, dy: 0), .yatay)
"""


def yasa_l(h: dict[str, str], yasa: dict[str, list[str]]) -> int:
    l = yasa["L"]
    g = kod(h["grafik"])
    ov = govde(g, "private struct OverlayGestureView: View")
    if not ov:
        l.append("OverlayGestureView bulunamadı")
        return 0
    if re.search(r"DragGesture\(|MagnificationGesture\(|\.gesture\(|\.simultaneousGesture\(", ov):
        l.append("grafikte SwiftUI sürükleme / yakınlaştırma jesti — dikey sürüklemeyi yutar, sayfa kaymaz (X365 kökü)")
    if "SKGrafikDokunmaKatmani(" not in govde(ov, "var body: some View"):
        l.append("grafiğin dokunuşu SKGrafikDokunmaKatmani ile kurulmuyor")
    kd = govde(ov, "private func kaydir(cevirX: CGFloat, plot: CGRect)")
    if "guard !isInspecting else { return }" not in kd:
        l.append("kaydırma incelemede de çalışıyor")
    # denetim tur 19 delta D3 (d): yön işareti ters çevrilince grafik parmağın TERSİNE kayıyordu, nöbet yeşildi.
    # Parmak sağa (dx > 0) → pencere geçmişe (delta < 0): dx tanımı, tek `shiftDomain` çağrısının eksi işareti ve
    # `shiftDomain`ın iki ucu aynı yöne kaydırması birlikte çivili.
    if (kd.count("let dx: CGFloat = (cevirX - lastDragX)") != 1 or kd.count("lastDragX = cevirX") != 1
            or kd.count("shiftDomain(") != 1 or kd.count("bySeconds: -Double(dx) * secPerPoint,") != 1):
        l.append("kaydir: yatay kaydırmanın yönü çivisiz (dx = cevirX − lastDragX, tek `shiftDomain(bySeconds: -Double(dx) * …)`) — "
                 "grafik parmağın tersine kayabilir (tur 19 delta d)")
    sd = govde(ov, "private func shiftDomain(")
    if "var start = domainStart.addingTimeInterval(delta)" not in sd or "var end = domainEnd.addingTimeInterval(delta)" not in sd:
        l.append("shiftDomain: pencerenin iki ucu `delta` yönünde kaymıyor (kaydırma yönü bozulur, tur 19 delta d)")
    # (e): `incele` dokunulan noktayı seçmezse artı imleci noktayı göstermez. Seçim, en yakın mum bulunduğu blokta
    # ÜST düzeyde (koşula gömülemez) ve konum hesabından önce yazılır; inceleme başka değer yazmaz.
    inc = govde(ov, "private func incele(_ konum: CGPoint, plot: CGRect)")
    blk = govde(inc, "let idx = nearestIndex(to: date, in: items)")
    ust_blk, d = [], 0
    for satir in blk[blk.find("{") + 1:].splitlines():
        if satir.strip() and d == 0:
            ust_blk.append(satir.strip())
        d += satir.count("{") - satir.count("}")
    if "hoveredIndex = idx" not in ust_blk or (
            "let xPos = proxy.position(forX: items[idx].day) ?? konum.x" in ust_blk
            and ust_blk.index("hoveredIndex = idx") > ust_blk.index("let xPos = proxy.position(forX: items[idx].day) ?? konum.x")):
        l.append("incele: dokunulan mum seçilmiyor (`hoveredIndex = idx` en yakın mum bloğunun üst düzeyinde, konumdan önce "
                 "değil) — artı imleci noktayı göstermez (tur 19 delta e)")
    yazimlar = [x.strip() for x in re.findall(r"hoveredIndex = [^\n]+", inc)]
    if yazimlar != ["hoveredIndex = nil", "hoveredIndex = idx"]:
        l.append(f"incele: seçim yalnız «plot dışı → nil» ve «en yakın mum → idx» yazmıyor ({yazimlar})")
    k = kod(h["katman"])
    sb = govde(k, "func gestureRecognizerShouldBegin(")
    pb = govde(kod(h["yon"]), "static func panBaslar(")
    if ("guard g === pan" not in sb or "SKGrafikDokunmaKarari.panBaslar(" not in sb
            or "if let yon = SKGrafikSuruklemeYonu.sec(dx: dx, dy: dy) { return yon == .yatay }" not in pb):
        l.append("sürükleme yalnız yatay ilk harekette başlamıyor (gestureRecognizerShouldBegin → panBaslar)")
    rf = govde(k, "shouldBeRequiredToFailBy diger: UIGestureRecognizer) -> Bool")
    if "g === pan && diger.view is UIScrollView && diger is UIPanGestureRecognizer" not in rf:
        l.append("sayfanın sürüklemesi grafiğinkinin düşmesini beklemiyor (yatayda sayfa da kayar / grafik iptal olur)")
    es = govde(k, "shouldRecognizeSimultaneouslyWith diger: UIGestureRecognizer) -> Bool")
    if "(g === cimdik && diger === pan) || (g === pan && diger === cimdik)" not in es:
        l.append("eşzamanlılık yalnız yakınlaştırma + sürükleme değil (inceleme / sayfa ile birlikte tanınır)")
    for parca, ad in (("uzun.minimumPressDuration = 0.4", "uzun basış 0,4 sn"), ("uzun.allowableMovement = 15", "uzun basış 15 pt"),
                      ("pan.maximumNumberOfTouches = 1", "tek parmak sürükleme"), ("[pan, uzun, cimdik].forEach(v.addGestureRecognizer)", "üç tanıyıcı")):
        if parca not in k:
            l.append(f"katman: {ad} yok")
    t = h["yon"]
    if not t:
        return 0
    return swiftc(t + "\n" + PROBE_L, "L", 8, yasa)


def yasa_d(h: dict[str, str], yasa: dict[str, list[str]]) -> int:
    d = yasa["D"]
    m = kod(h["market"])
    if not re.search(r"\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.frame\(in: \.named\(Self\.icerikAlani\)\)\.minY \} action: \{ y in"
                     r"\s*guard piyasaGrafikTepesi == 0 else \{ return \}\s*piyasaGrafikTepesi = y", m):
        d.append("grafik tepesi her geçişte yazılıyor (kaydırılmış içerik kısalınca düzen döngüsü)")
    if not re.search(r"action: \{ h in\s*guard piyasaSekmeBoyu == 0 else \{ return \}[^\n]*\n\s*piyasaSekmeBoyu = h", m):
        d.append("sekme başlığı boyu her geçişte yazılıyor")
    if not re.search(r"guard keyboard\.height == 0 else \{ return \}\s*guard abs\(h - piyasaPencereBoyu\) >= 1 else \{ return \}", m):
        d.append("pencere boyu alt-nokta oynamasında da yazılıyor")
    yazanlar = len(re.findall(r"\bpiyasa(?:GrafikTepesi|SekmeBoyu|PencereBoyu) = ", m))
    if yazanlar != 3:
        d.append(f"ölçü durumları {yazanlar} yerde yazılıyor (3 kapılı eylem bekleniyor)")
    return 0


PROBE_T = r"""
var fail = 0
func bak(_ ad: String, _ a: Bool) { if a { print("OK T " + ad) } else { print("FAIL T \(ad)"); fail += 1 } }
bak("began sürüyor", SKGrafikDokunmaKarari.evre(hamDurum: 1) == .suruyor)
bak("changed sürüyor", SKGrafikDokunmaKarari.evre(hamDurum: 2) == .suruyor)
bak("ended bitti (parmak kalkınca inceleme kapanır)", SKGrafikDokunmaKarari.evre(hamDurum: 3) == .bitti)
bak("cancelled bitti", SKGrafikDokunmaKarari.evre(hamDurum: 4) == .bitti)
bak("failed bitti", SKGrafikDokunmaKarari.evre(hamDurum: 5) == .bitti)
bak("possible yok", SKGrafikDokunmaKarari.evre(hamDurum: 0) == .yok)
bak("yatay çeviri başlar", SKGrafikDokunmaKarari.panBaslar(dx: 12, dy: 3, vx: 0, vy: 900))
bak("dikey çeviri başlamaz", !SKGrafikDokunmaKarari.panBaslar(dx: 3, dy: 12, vx: 900, vy: 0))
bak("yavaş dikey (ölü bölge, dikey hız) başlamaz", !SKGrafikDokunmaKarari.panBaslar(dx: 1, dy: 2, vx: 40, vy: 300))
bak("yavaş yatay (ölü bölge, yatay hız) başlar", SKGrafikDokunmaKarari.panBaslar(dx: 2, dy: 1, vx: 300, vy: 40))
var h = SKGrafikDokunmaHali(inceleniyor: true, secili: 7, sonDx: 31)
h.bitir()
bak("bitince inceleme kapanır (sonra yatay kaydırma çalışır)", h.inceleniyor == false)
bak("bitince seçim boşalır", h.secili == nil)
bak("bitince son çeviri sıfır", h.sonDx == 0)
"""


def yasa_t(h: dict[str, str], yasa: dict[str, list[str]]) -> int:
    tt = yasa["T"]
    k = kod(h["katman"])
    for ad in ("panla", "uzunBas", "cimdikle"):
        g = govde(k, f"@objc func {ad}(")
        if "switch SKGrafikDokunmaKarari.evre(hamDurum: g.state.rawValue)" not in g:
            tt.append(f"katman {ad}: evre saf karardan değil")
        if ad != "cimdikle" and not re.search(r"case \.bitti: katman\.bitti\(\)", g):
            tt.append(f"katman {ad}: bitince `katman.bitti()` çağrılmıyor (inceleme / kaydırma kapanmaz)")
    if not re.search(r"case \.bitti: katman\.yakinlastirmaBitti\(\)", govde(k, "@objc func cimdikle(")):
        tt.append("katman cimdikle: bitince yakinlastirmaBitti yok")
    sb = govde(k, "func gestureRecognizerShouldBegin(")
    if "return SKGrafikDokunmaKarari.panBaslar(dx: t.x, dy: t.y, vx: h.x, vy: h.y)" not in sb:
        tt.append("gestureRecognizerShouldBegin saf panBaslar kararını döndürmüyor")
    g = kod(h["grafik"])
    sbt = govde(g, "private func suruklemeBitti()")
    for parca in ("hal.bitir()", "hoveredIndex = hal.secili", "lastDragX = hal.sonDx", "isInspecting = hal.inceleniyor"):
        if parca not in sbt:
            tt.append(f"suruklemeBitti: `{parca}` yok")
    if not h["yon"]:
        return 0
    return swiftc(h["yon"] + "\n" + PROBE_T, "T", 13, yasa)


PROBE_W = r"""
var fail = 0
func bak(_ ad: String, _ a: Bool) { if a { print("OK W " + ad) } else { print("FAIL W \(ad)"); fail += 1 } }
let k = SKGrafikDokunmaKarari.lwcIzlemeCikisi
bak("çıkış kipi onTouchEnd (0)", k == 0)
bak("bırakınca izleme biter", !SKGrafikDokunmaKarari.lwcIzlemeSurer(cikisKipi: k, evre: .bitti))
bak("onNextTap (1) bırakınca sürerdi (kusur)", SKGrafikDokunmaKarari.lwcIzlemeSurer(cikisKipi: 1, evre: .bitti))
bak("parmak üstündeyken sürer", SKGrafikDokunmaKarari.lwcIzlemeSurer(cikisKipi: k, evre: .suruyor))
bak("dikey sürükleme bölmenin değil", SKGrafikDokunmaKarari.lwcDikeySurukleme == false)
bak("kip yokken dikey sayfaya", SKGrafikDokunmaKarari.lwcDikeySayfaya(izlemeKipinde: false, vertTouchDrag: SKGrafikDokunmaKarari.lwcDikeySurukleme))
bak("izleme kipinde dikey sayfaya gitmez", !SKGrafikDokunmaKarari.lwcDikeySayfaya(izlemeKipinde: true, vertTouchDrag: false))
bak("vertTouchDrag açıkken sayfaya gitmez", !SKGrafikDokunmaKarari.lwcDikeySayfaya(izlemeKipinde: false, vertTouchDrag: true))
"""


def yasa_w(h: dict[str, str], yasa: dict[str, list[str]]) -> int:
    w = yasa["W"]
    tc = kod(h["tc"])
    mk = govde(tc, "func makeUIView(context: Context) -> LightweightCharts")
    if "options.trackingMode = TrackingModeOptions(exitMode: TrackingModeExitMode(rawValue: SKGrafikDokunmaKarari.lwcIzlemeCikisi))" not in mk:
        w.append("TradingChart izleme kipi çıkışını saf karardan (lwcIzlemeCikisi) almıyor — artı imleci bırakınca kalır")
    m_v = re.search(r"options\.handleScroll = \.options\(HandleScrollOptions\.Options\(vertTouchDrag: (true|false)\)\)", mk)
    m_k = re.search(r"static let lwcDikeySurukleme = (true|false)", kod(h["yon"]))
    if not m_v or not m_k or m_v.group(1) != m_k.group(1):
        w.append("TradingChart vertTouchDrag saf karardaki lwcDikeySurukleme ile aynı değil")
    if re.search(r"exitMode:\s*\.onNextTap|vertTouchDrag:\s*true", tc):
        w.append("TradingChart'ta onNextTap / vertTouchDrag: true kaldı")
    if not h["yon"]:
        return 0
    return swiftc(h["yon"] + "\n" + PROBE_W, "W", 8, yasa)


def yasa_s(h: dict[str, str], yasa: dict[str, list[str]]) -> int:
    s = yasa["S"]
    pvm = kod(h["pvm"])
    yazilar = re.findall(r"setCanLoadMore\(([^\n]*), for: status\)", pvm)
    sonuc = [y for y in yazilar if y.strip() not in ("true",)]
    if len(sonuc) != 2:
        s.append(f"yanıttan yazılan setCanLoadMore sayısı 2 değil ({len(sonuc)})")
    for y in sonuc:
        if not y.startswith("Self.sonrakiSayfaVar(cursor: result.cursor, gelen: "):
            s.append(f"«daha fazla» imlecin varlığından: {y.strip()[:90]}")
    if "Self.sonrakiSayfaVar(cursor: result.cursor, gelen: result.positions.count, sayfa: self.pageSize)" not in pvm:
        s.append("yenileme sayfanın kendi sayısını vermiyor")
    if "Self.sonrakiSayfaVar(cursor: result.cursor, gelen: newPositions.count, sayfa: self.pageSize)" not in pvm:
        s.append("daha fazla yükleme gelen sayfanın sayısını vermiyor")
    ovm = kod(h["ovm"])
    if ovm.count("self.canLoadMore = result.cursor != nil && result.orders.count >= self.pageSize") != 2:
        s.append("Emirler (OrderViewModel) iki yazıda sonrakiSayfaVar kullanmıyor (son sayfadan sonra boş istek)")
    if "canLoadMore = (result.cursor != nil)" in ovm:
        s.append("Emirler «daha fazla»yı imlecin varlığından okuyor")
    fn = govde(h["pvm"], "nonisolated static func sonrakiSayfaVar(")
    if not fn:
        s.append("sonrakiSayfaVar bulunamadı")
        return 0
    return swiftc(PROBE_S.replace("__FN__", fn.replace("nonisolated ", "")), "S", 4, yasa)


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("R", "G", "L", "D", "T", "W", "S", "V1")}
    h = {k: oku(v, yasa) for k, v in F.items()}
    if yasa["V1"]:
        return bitir(yasa, 0)
    n = yasa_r(h, yasa)
    n += yasa_g(h, yasa)
    n += yasa_l(h, yasa)
    n += yasa_d(h, yasa)
    n += yasa_t(h, yasa)
    n += yasa_w(h, yasa)
    n += yasa_s(h, yasa)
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
          f"G yanlış coin dönüşünde tek grafik isteği · L grafik dikey sürüklemeyi sayfaya bırakır (Piyasa › Pozisyonlar erişilir) · D aşağıdayken grafik boyu kilitli (düzen döngüsü yok) · T dokunma kararı saf (bitince inceleme kapanır, yavaş dikey sayfaya) · W web grafiği aynı kural (izleme bırakınca biter, dikey sayfanın) · S son sayfadan sonra boş sayfa istenmez (pozisyon + emir) · swiftc {n} vaka")
    return 0


if __name__ == "__main__":
    sys.exit(main())
