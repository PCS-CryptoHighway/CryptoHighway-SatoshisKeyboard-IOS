#!/usr/bin/env python3
"""X350 AÇILIŞIN YAŞI + X353 SEMBOL GEÇİŞİ — DAVRANIŞ nöbeti (2026-11-16, denetim tur 10 § 1 · § 9) · mutasyon: x350_acilis_yasi_mutasyon.py

Bulgu: (1) X350'nin ilk onarımı alansız `/market/tickers` okumasında bilinen Binance açılışını TUTUYORDU — ama süresiz.
Fun › Piyasa'da (yoklama kapalı) seyrek okumaların hepsi alansız kalınca açılış oturum başında donuyordu (3 saatlik açılışla
ekranda «+%5,00», gerçek «+%1,94»): «24 sa» etiketi yanlış, KARAR 163 «pencere kayar»a aykırı. (2) x346 / x306'nın sembol
değişimi ve depo yasaları metin çapasıydı: mantık hiç KOŞMUYORDU.

Bu nöbet gerçek kaynağı (`SK24SaatDegisim.swift`: `SK24SaatAcilisDefteri` + `SK24SaatDegisim.sembolGecisi`) swiftc altında
derler ve KOŞAR; uygulama aynı tipleri kullanır (B yasası bağı çiviler).

  D  DEFTER (swiftc, 13 vaka) — alanlı okuma yazar · alansız okuma SİLMEZ ama yaş işler · aynı pencere başı yaşı TAZELEMEZ ·
     bir tazeleme turundan (60 sn) eski kayıt yeniden okutur · iki turdan (120 sn) eski kayıt BIRAKILIR, yüzde gelen
     CoinGecko yüzdesine düşer (denetimin örneği: 3 saatlik 60.000 açılışı, canlı 63.000 → +%5,00 değil gelen +%1,94) ·
     bırakılan sembol okuma ister · yeni pencere başı geri getirir · daha eski pencere başı (yarışan yanıt) yazmaz · yarım /
     geçersiz alan yazmaz · kaydı olmayan sembol «tazelenmeli».
  G  GEÇİŞ (swiftc, 8 vaka) — `sembolGecisi`nin girdisi yalnız YENİ coinin depo kaydı: depoda fiyat + açılış → hemen onlar,
     yüzde ikisinden türer · depoda hiçbir şey yok → fiyat 0, bilinmiyor (X353: eski fiyat ÷ yeni referans ÜRETİLEMEZ) ·
     açılış yok + depo yüzdesi → o yüzde aynen · geçersiz fiyat / açılış / yüzde (0, eksi, NaN, ∞) elenir.
  A  AYNA — `sunucuTazelemeSn` (60) = Server `ACILIS24_OMRU_MS` ÷ 1000 (`acilis24.ts`; sunucu deposundan OKUNUR) ·
     `yasSiniriSn` = 2 × `sunucuTazelemeSn` (iki tazeleme turu; dayanak dosya başlığında).
  B  BAĞ — uygulama bu tipleri GERÇEKTEN kullanıyor: `PriceStore` açılışı defterde tutar, `gun24Acilis` defterin sözlüğü,
     `applyYuzdeler` okumanın başında bayatı bırakır + deftere yazar, `acilisYasiniDenetle` yalnız bıraktıysa yayınlar ·
     `PriceTickService.acilislariYokla` depoya sorar, okumayı yüzde kadansıyla (30 sn) sınırlar; `stopPolling` yeniden
     okuma bayrağını bırakır · `MarketViewModel` yaşı 1 sn saatinde ve `start`ta yoklar, FİYAT TİKİNDE yoklamaz (HIZ);
     `semboleGec` yeni hâli `sembolGecisi`nden alır.
  V1 ÖLÇÜLEBİLİRLİK — dosyalar + sunucu dosyası okunur, swiftc koşar; değilse 🔴.

Kök: `SK_X350_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(os.environ.get("SK_X350_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
SAF = UYG / "NewComponents/Crypto/SK24SaatDegisim.swift"
DEPO = UYG / "ViewModel/MarketVM/PriceStore.swift"
YOKLAMA = UYG / "Service/RealTime/PriceTickService.swift"
MVM = UYG / "ViewModel/MarketViewModel.swift"
SUNUCU_ACILIS = ortak_kok("ev") / "src/features/market/acilis24.ts"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

PROBE = r"""
func yakin(_ a: Double, _ b: Double) -> Bool { abs(a - b) < 1e-9 }
func vaka(_ h: String, _ n: Int, _ ad: String, _ ok: Bool) { print(ok ? "OK \(h)\(n) \(ad)" : "FAIL \(h)\(n) \(ad)") }
let t0: TimeInterval = 1_794_000_000
let p0: Double = 1_793_913_600_000          // pencere başı (ms)
let T = SK24SaatAcilisDefteri.sunucuTazelemeSn, Y = SK24SaatAcilisDefteri.yasSiniriSn

// ── D · DEFTER ──────────────────────────────────────────────────────────────
var d = SK24SaatAcilisDefteri()
vaka("D", 1, "alanlı okuma yazar, yaş 0, taze",
     d.yaz("BTC", acilis: 60_000, pencereBasi: p0, simdi: t0) && d.fiyatlar["BTC"] == 60_000 && d.yas("BTC", simdi: t0) == 0
        && !d.tazelenmeli("BTC", simdi: t0) && !d.okumaIster(simdi: t0))
vaka("D", 2, "alansız okuma SİLMEZ, yaş işler",
     !d.yaz("BTC", acilis: nil, pencereBasi: nil, simdi: t0 + 30) && d.fiyatlar["BTC"] == 60_000 && d.yas("BTC", simdi: t0 + 30) == 30)
vaka("D", 3, "aynı pencere başı (sunucu önbelleğinden aynı kayıt) yaşı TAZELEMEZ",
     !d.yaz("BTC", acilis: 60_000, pencereBasi: p0, simdi: t0 + 40) && d.yas("BTC", simdi: t0 + 40) == 40)
vaka("D", 4, "bir tazeleme turu dolmadan yeniden okutmaz, dolunca okutur",
     !d.tazelenmeli("BTC", simdi: t0 + T) && d.tazelenmeli("BTC", simdi: t0 + T + 1) && !d.okumaIster(simdi: t0 + T) && d.okumaIster(simdi: t0 + T + 1))
vaka("D", 5, "yaş sınırına dek TUTULUR (tam sınırda bırakılmaz)",
     d.yaslananlariBirak(simdi: t0 + Y).isEmpty && d.fiyatlar["BTC"] == 60_000)
var e = d
vaka("D", 6, "yaş sınırını aşan kayıt BIRAKILIR, sembol okuma ister",
     e.yaslananlariBirak(simdi: t0 + Y + 1) == ["BTC"] && e.fiyatlar["BTC"] == nil && e.kayitlar["BTC"] == nil
        && e.birakilanlar.contains("BTC") && e.okumaIster(simdi: t0 + Y + 1) && e.tazelenmeli("BTC", simdi: t0 + Y + 1))
// Denetimin örneği: açılış 3 saat önce 60.000 okundu, canlı 63.000, gelen (CoinGecko) yüzde +1,94.
var u = SK24SaatAcilisDefteri()
_ = u.yaz("BTC", acilis: 60_000, pencereBasi: p0, simdi: t0)
let bayatYuzde = SK24SaatDegisim.yuzde(referans: u.fiyatlar["BTC"], canli: 63_000, gelenYuzde: 1.94)
_ = u.yaslananlariBirak(simdi: t0 + 3 * 3600)
let sonraYuzde = SK24SaatDegisim.yuzde(referans: u.fiyatlar["BTC"], canli: 63_000, gelenYuzde: 1.94)
vaka("D", 7, "3 saatlik açılış: bırakılmadan +%5,00 türerdi, bırakılınca gelen +%1,94", yakin(bayatYuzde, 5.0) && yakin(sonraYuzde, 1.94))
vaka("D", 8, "yeni pencere başı geri getirir, bırakılan temizlenir, yaş sıfırlanır",
     e.yaz("BTC", acilis: 61_800, pencereBasi: p0 + 10_800_000, simdi: t0 + Y + 5) && e.fiyatlar["BTC"] == 61_800 && e.birakilanlar.isEmpty
        && e.yas("BTC", simdi: t0 + Y + 5) == 0 && !e.okumaIster(simdi: t0 + Y + 5))
vaka("D", 9, "daha ESKİ pencere başı (yarışan geç yanıt) yazmaz",
     !e.yaz("BTC", acilis: 59_000, pencereBasi: p0, simdi: t0 + Y + 6) && e.fiyatlar["BTC"] == 61_800 && e.yas("BTC", simdi: t0 + Y + 6) == 1)
var g = SK24SaatAcilisDefteri()
vaka("D", 10, "yarım / geçersiz alan yazmaz",
     !g.yaz("ETH", acilis: 1800, pencereBasi: nil, simdi: t0) && !g.yaz("ETH", acilis: nil, pencereBasi: p0, simdi: t0)
        && !g.yaz("ETH", acilis: 0, pencereBasi: p0, simdi: t0) && !g.yaz("ETH", acilis: -5, pencereBasi: p0, simdi: t0)
        && !g.yaz("ETH", acilis: .nan, pencereBasi: p0, simdi: t0) && !g.yaz("ETH", acilis: 1800, pencereBasi: 0, simdi: t0) && g.fiyatlar.isEmpty)
vaka("D", 11, "kaydı olmayan sembol tazelenmeli; boş defter okuma istemez, bırakacak şeyi yok",
     g.tazelenmeli("ETH", simdi: t0) && g.yas("ETH", simdi: t0) == nil && !g.okumaIster(simdi: t0) && g.yaslananlariBirak(simdi: t0 + 9999).isEmpty)
var c = SK24SaatAcilisDefteri()
_ = c.yaz("BTC", acilis: 60_000, pencereBasi: p0, simdi: t0)
_ = c.yaz("ETH", acilis: 1800, pencereBasi: p0, simdi: t0 + 100)
vaka("D", 12, "yalnız yaşlanan sembol bırakılır, taze olan kalır",
     c.yaslananlariBirak(simdi: t0 + Y + 1) == ["BTC"] && c.fiyatlar["ETH"] == 1800 && c.fiyatlar["BTC"] == nil)
var m = SK24SaatAcilisDefteri()
_ = m.yaz("BTC", acilis: 60_000, pencereBasi: p0, simdi: t0)
var m100 = m, m121 = m
vaka("D", 13, "MUTLAK saniyeler: 59 sn okutmaz · 61 sn okutur · 100 sn TUTULUR · 121 sn bırakılır",
     !m.tazelenmeli("BTC", simdi: t0 + 59) && m.tazelenmeli("BTC", simdi: t0 + 61)
        && m100.yaslananlariBirak(simdi: t0 + 100).isEmpty && m121.yaslananlariBirak(simdi: t0 + 121) == ["BTC"])

// ── G · SEMBOL GEÇİŞİ ───────────────────────────────────────────────────────
let s1 = SK24SaatDegisim.sembolGecisi(depoFiyati: 1815.39, depoAcilisi: 1822.68, depoYuzdesi: -0.40)
vaka("G", 1, "depoda fiyat + açılış: hemen onlar, yüzde ikisinden türer",
     s1.fiyat == 1815.39 && s1.referans == 1822.68 && s1.binance && s1.depodanYuzde == nil && s1.bilinen
        && yakin(s1.goruntu.yuzde, (1815.39 - 1822.68) / 1822.68 * 100) && yakin(s1.goruntu.degisim, 1815.39 - 1822.68))
let s2 = SK24SaatDegisim.sembolGecisi(depoFiyati: nil, depoAcilisi: nil, depoYuzdesi: nil)
vaka("G", 2, "X353: depoda yeni coin yok → fiyat 0, bilinmiyor (eski fiyat ÷ yeni referans üretilemez)",
     s2.fiyat == 0 && s2.referans == nil && !s2.binance && s2.depodanYuzde == nil && !s2.bilinen && s2.goruntu.yuzde == 0 && s2.goruntu.degisim == 0)
let s3 = SK24SaatDegisim.sembolGecisi(depoFiyati: nil, depoAcilisi: 1822.68, depoYuzdesi: nil)
vaka("G", 3, "X353: açılış var, fiyat yok → türeme YOK, bilinmiyor", s3.fiyat == 0 && s3.referans == 1822.68 && !s3.bilinen && s3.goruntu.yuzde == 0)
let s4 = SK24SaatDegisim.sembolGecisi(depoFiyati: 1815.39, depoAcilisi: nil, depoYuzdesi: -0.46)
vaka("G", 4, "açılış yok + depo yüzdesi: o yüzde aynen (arama satırının sayısı)",
     s4.referans == nil && !s4.binance && s4.depodanYuzde == -0.46 && s4.bilinen && s4.goruntu.yuzde == -0.46)
let s5 = SK24SaatDegisim.sembolGecisi(depoFiyati: 1815.39, depoAcilisi: 1822.68, depoYuzdesi: 9.99)
vaka("G", 5, "açılış varken depo yüzdesi KULLANILMAZ (yüzde referanstan)", s5.depodanYuzde == nil && yakin(s5.goruntu.yuzde, (1815.39 - 1822.68) / 1822.68 * 100))
vaka("G", 6, "geçersiz fiyat (0, eksi, NaN, ∞) → 0",
     [0, -1, Double.nan, Double.infinity].allSatisfy { SK24SaatDegisim.sembolGecisi(depoFiyati: $0, depoAcilisi: 1822.68, depoYuzdesi: nil).fiyat == 0 })
vaka("G", 7, "geçersiz açılış (0, eksi, NaN, ∞) → nil",
     [0, -1, Double.nan, Double.infinity].allSatisfy { SK24SaatDegisim.sembolGecisi(depoFiyati: 1815.39, depoAcilisi: $0, depoYuzdesi: nil).referans == nil })
let s8 = SK24SaatDegisim.sembolGecisi(depoFiyati: 1815.39, depoAcilisi: nil, depoYuzdesi: .nan)
vaka("G", 8, "geçersiz depo yüzdesi (NaN) alınmaz → bilinmiyor", s8.depodanYuzde == nil && !s8.bilinen)
print("SABIT \(T) \(Y)")
"""


def kodsuz(s: str) -> str:
    return "\n".join(l.split("//")[0] if "//" in l and '"' not in l.split("//")[0] else l for l in s.split("\n")
                     if not l.strip().startswith("//"))


def govde(t: str, bas: str) -> str:
    i = t.find(bas)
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
                return t[j:k + 1]
    return ""


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {p.name} ({e})")
        return ""


def yurut(saf: str, yasa: dict[str, list[str]]) -> tuple[int, int, str]:
    with tempfile.TemporaryDirectory(prefix="x350-yas-") as t:
        src = Path(t) / "main.swift"
        src.write_text(saf + "\n" + PROBE, encoding="utf-8")
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        try:
            d = subprocess.run(["xcrun", "swiftc", "-swift-version", "5", str(src), "-o", str(Path(t) / "p")], env=env,
                               capture_output=True, text=True, timeout=300)
            if d.returncode != 0:
                hata = [x for x in d.stderr.splitlines() if "error:" in x][:1] or d.stderr.strip().splitlines()[-1:]
                yasa["D"].append(f"SK24SaatDegisim.swift + probe derlenmedi: {hata[0][-220:] if hata else ''}")
                return 0, 0, ""
            k = subprocess.run([str(Path(t) / "p")], capture_output=True, text=True, timeout=60)
        except (FileNotFoundError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşulamadı: {e}")
            return 0, 0, ""
    if k.returncode != 0:
        yasa["D"].append(f"probe çöktü ({k.returncode}): {k.stderr.strip()[-200:]}")
        return 0, 0, ""
    satir = k.stdout.splitlines()
    dok = [x for x in satir if x.startswith("OK D")]
    gok = [x for x in satir if x.startswith("OK G")]
    for x in satir:
        if x.startswith("FAIL D"):
            yasa["D"].append(x[5:])
        elif x.startswith("FAIL G"):
            yasa["G"].append(x[5:])
    if len(dok) + len([x for x in satir if x.startswith("FAIL D")]) != 13:
        yasa["D"].append(f"defter vakaları eksik ({len(dok)}/13)")
    if len(gok) + len([x for x in satir if x.startswith("FAIL G")]) != 8:
        yasa["G"].append(f"geçiş vakaları eksik ({len(gok)}/8)")
    sabit = next((x for x in satir if x.startswith("SABIT ")), "")
    return len(dok), len(gok), sabit


def main() -> int:
    yasa: dict[str, list[str]] = {"D": [], "G": [], "A": [], "B": [], "V1": []}
    saf = oku(SAF, yasa)
    depo = kodsuz(oku(DEPO, yasa))
    yokla = kodsuz(oku(YOKLAMA, yasa))
    mvm = kodsuz(oku(MVM, yasa))
    sunucu = oku(SUNUCU_ACILIS, yasa)
    if yasa["V1"]:
        print("🔴 x350_acilis_yasi:")
        for s in yasa["V1"]:
            print(f"   V1  {s}")
        return 1

    # D + G — gerçek kaynak koşar
    dn, gn, sabit = yurut(saf, yasa)

    # A — ayna: iOS sabiti = Server'ın kendi tazeleme aralığı; yaş sınırı = iki tur
    m = re.search(r"export const ACILIS24_OMRU_MS\s*=\s*([\d_]+)\s*;", sunucu)
    if not m:
        yasa["V1"].append("Server `ACILIS24_OMRU_MS` acilis24.ts'te okunamadı")
    else:
        sunucu_sn = int(m.group(1).replace("_", "")) / 1000
        ios = re.search(r"static let sunucuTazelemeSn: TimeInterval = (\d+(?:\.\d+)?)\s*$", saf, re.M)
        if not ios or float(ios.group(1)) != sunucu_sn:
            yasa["A"].append(f"`sunucuTazelemeSn` ({ios.group(1) if ios else 'yok'}) ≠ Server ACILIS24_OMRU_MS ÷ 1000 ({sunucu_sn:g})")
        if not re.search(r"static let yasSiniriSn: TimeInterval = 2 \* sunucuTazelemeSn\s*$", saf, re.M):
            yasa["A"].append("`yasSiniriSn` = `2 * sunucuTazelemeSn` değil (iki tazeleme turu; keyfî sayı olmaz)")
        if sabit and sabit != f"SABIT {sunucu_sn:.1f} {2 * sunucu_sn:.1f}":
            yasa["A"].append(f"koşan sabitler `{sabit}` — beklenen {sunucu_sn:.1f} / {2 * sunucu_sn:.1f}")

    # B — bağ: uygulama bu tipleri kullanıyor
    if "private(set) var acilisDefteri = SK24SaatAcilisDefteri()" not in depo \
            or "var gun24Acilis: [String: Double] { acilisDefteri.fiyatlar }" not in depo:
        yasa["B"].append("PriceStore açılışı `SK24SaatAcilisDefteri`nde tutmuyor / `gun24Acilis` defterin sözlüğü değil")
    ay = govde(depo, "func applyYuzdeler(")
    i = ay.find("var degisti = yaslananlariBirak(simdi: simdi, next: &next)")
    j = ay.find("if acilisDefteri.yaz(g.symbol, acilis: g.acilis, pencereBasi: g.acilisAn, simdi: simdi) { degisti = true }")
    if not (0 <= i < j):
        yasa["B"].append("applyYuzdeler okumanın başında bayatı bırakıp deftere yazmıyor")
    yb = govde(depo, "private func yaslananlariBirak(simdi: TimeInterval, next: inout [String: TickerData]) -> Bool")
    if "let giden = acilisDefteri.yaslananlariBirak(simdi: simdi)" not in yb \
            or "next[sembol]?.changePercent = sonGelenYuzde[sembol]" not in yb or "return !giden.isEmpty" not in yb:
        yasa["B"].append("depo bırakılan açılışın yüzdesini son gelen (CoinGecko) yüzdeye döndürmüyor")
    if "sonGelenYuzde[g.symbol] = g.pct" not in ay:
        yasa["B"].append("applyYuzdeler son gelen yüzdeyi saklamıyor (bırakılınca dönecek sayı yok)")
    yd = govde(depo, "func acilisYasiniDenetle(")
    if not re.search(r"if yaslananlariBirak\(simdi: simdi, next: &next\) \{\s*tickers = next", yd) \
            or "return acilisDefteri.okumaIster(simdi: simdi)" not in yd or len(re.findall(r"\btickers = next\b", yd)) != 1:
        yasa["B"].append("`acilisYasiniDenetle` yalnız bıraktıysa yayınlamıyor ya da defterin okuma isteğini döndürmüyor")
    if "acilisDefteri.tazelenmeli(symbol, simdi: simdi)" not in govde(depo, "func acilisTazelenmeli("):
        yasa["B"].append("`acilisTazelenmeli` deftere sormuyor")

    al = govde(yokla, "func acilislariYokla(")
    if "guard PriceStore.shared.acilisYasiniDenetle(simdi: simdi) else { return }" not in al:
        yasa["B"].append("`acilislariYokla` depoya yaş denetimi yaptırmıyor")
    if "guard yuzdeCancellable == nil, !acilisYenidenOkumaBekliyor," not in al \
            or "simdi - sonYuzdeOkumaAn >= Double(yuzdeKadansi) * interval else { return }" not in al or not al.rstrip("} \n").rstrip().endswith("yuzdeTazele()"):
        yasa["B"].append("`acilislariYokla` okumayı uçan / bekleyen okumaya ve yüzde kadansına (30 sn) bağlamıyor (istek seli)")
    if "sonYuzdeOkumaAn = Date().timeIntervalSince1970" not in govde(yokla, "private func yuzdeTazele()"):
        yasa["B"].append("`yuzdeTazele` okuma anını yazmıyor (sıklık kapısı kör)")
    if "buOkumaYeniden = false" not in govde(yokla, "private func stopPolling()"):
        yasa["B"].append("`stopPolling` yeniden okuma bayrağını bırakmıyor (sıradaki okuma yeniden deneyemez)")

    dt = govde(mvm, "private func denetleTazelik()")
    if "self?.acilisYasiniYokla()" not in dt:
        yasa["B"].append("MarketViewModel açılış yaşını 1 sn saatinde yoklamıyor")
    yy = govde(mvm, "private func acilisYasiniYokla()")
    if "guard isStarted || yoklamaGorunurlugu.acik else { return }" not in yy or "PriceTickService.shared.acilislariYokla()" not in yy or "bayatAcilisiBirak()" not in yy:
        yasa["B"].append("`acilisYasiniYokla` yalnız ekran açıkken yoklayıp başlığın bayat açılışını bırakmıyor")
    st = govde(mvm, "func start(")
    if not (0 <= st.find("PriceTickService.shared.acilislariYokla()") < st.find("self.semboleGec(cleanSymbol)")):
        yasa["B"].append("start(): açılışların yaşı sembol geçişinden ÖNCE denetlenmiyor (ekran kapalıyken yaşlanan kayıt kullanılır)")
    # HIZ: yaş yoklaması fiyat tikinde koşmaz — tik yazarları ve tikten çağrılan `tazelikYaz` ona dokunmaz.
    for f in ("private func listenToPriceStore()", "private func listenToLivePrices()", "private func tazelikYaz()", "private func degisimiCanliyaBagla()"):
        g = govde(mvm, f)
        if not g:
            yasa["V1"].append(f"MarketViewModel `{f}` bulunamadı")
        elif re.search(r"acilislariYokla|acilisYasiniYokla|acilisYasiniDenetle", g):
            yasa["B"].append(f"MarketViewModel `{f}`: açılış yaşı FİYAT TİKİNDE yoklanıyor (HIZ: yalnız 1 sn saati + start)")
    for f in ("private func listenToBackendPrices()", "func applyYedek(", "private func yuzde24("):
        if re.search(r"yaslananlariBirak|acilisYasiniDenetle|okumaIster", govde(depo, f)):
            yasa["B"].append(f"PriceStore `{f}`: defter yaşı fiyat yazımında işleniyor (HIZ)")
    sg = govde(mvm, "private func semboleGec(")
    if "let g = SK24SaatDegisim.sembolGecisi(depoFiyati: depo.tickers[yeni]?.price, depoAcilisi: depo.gun24Acilis[yeni]," not in sg \
            or "depoYuzdesi: depo.tickers[yeni]?.changePercent)" not in sg:
        yasa["B"].append("`semboleGec` yeni hâli saf `sembolGecisi`nden (yalnız yeni coinin depo kaydıyla) almıyor")
    for s in ("if lastPrice != g.fiyat { lastPrice = g.fiyat }", "gun24Referans = g.referans", "depodanYuzde = g.depodanYuzde",
              "if gun24Binance != g.binance { gun24Binance = g.binance }"):
        if s not in sg:
            yasa["B"].append(f"`semboleGec` saf işlevin çıktısını uygulamıyor: `{s}` yok")

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x350_acilis_yasi:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x350_acilis_yasi: D defter swiftc {dn} vaka (alansız okuma silmez, 60 sn'den eski yeniden okutur, 120 sn'den eski bırakılır → gelen yüzde) · "
          f"G sembol geçişi swiftc {gn} vaka (yalnız yeni coinin depo kaydı; eski fiyat sızamaz) · A sabitler = Server ACILIS24_OMRU_MS, sınır 2 tur · "
          "B depo / yoklama / model bu tipleri kullanıyor, yaş fiyat tikinde yoklanmıyor")
    return 0


if __name__ == "__main__":
    sys.exit(main())
