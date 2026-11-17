#!/usr/bin/env python3
"""X368 · X369 · X370 · X371 — TF 2017 son doğrulamanın (5cedb065, RAPOR-AKIS-1) dört görünüm kusuru (2026-11-17)
· mutasyon: x368_pro_emir_mutasyon.py

  Y  X368 BİLİNMEYEN YÜZDE «—» — Pro coin kartı (`CoinValue`) soğuk açılışın ilk saniyelerinde rozete «—%» basıyordu
     (TR'de `%` önde: «%0,58»; aynı ekranda coin kartı «—»). Kural (X346 · X350–X353, Server `yuzdeMetni`): bilinmeyen
     yüzde yalnız «—», soluk, işaretsiz. Uygulama kodunda «—%» / «%—» literali yok; `CoinValue` metni ve sesi tek
     `yuzdeMetni`den; aynı sınıfın biçimleyicisi `SKSayi.yuzdeYeri` «—» gövdeye `%` eklemez (Train karneleri, TP/SL
     odası, defter, Proving — `yuzdeIsaretsiz` / `yuzdeYeri` çağıranları). swiftc: gerçek `SKSayi.swift`.
  L  X369 EMİR SAYFASI SIĞMA — Limit Fiyat kutusu altı haneli TR fiyatı («$64.674,00») iki satıra bölüyordu. Rol kuralı:
     `LongShortSheet`teki her büyük (32 pt) sayı tek satır + ölçek (komşu «$ ile Öde» kutusu: `lineLimit(1)` +
     `minimumScaleFactor(0.5)`); iki kutunun alt hapı tek satır (`lineLimit(1)` + `minimumScaleFactor(0.7)`).
  G  X370 PNL ANALİZİ BAKİYE — bakiyenin GOLD karşılığı (Server `balanceValue / goldPrice`) GOLD/P1X çiftinin fiyatı
     yokken bilinmiyor: birimsiz «—» (emsaller: bilinmeyen yüzde «—», emir sayfası fiyat «—», «serbest» hapı
     `ZeroLaw.unknownTight`); «— GOLD» yok.
  C  X371 EŞYA ÇİFTİ 24 SA DEĞİŞİMİ — Server 24 saatte işlem yoksa hacmi ve değişimi 0 yazar (`update24hStats`): hacmin
     0'ı bilinen sıfır («Hacim: 0» kalır), değişimin 0'ı ölçüm değil → «—» soluk. Bilinen sıfır yön rengi almaz
     (X358 tur 13 § 5). `SKCiftDegisim` swiftc vakaları; Item Terminal çift listesi + Terminal kartı çipi ondan okur,
     uygulamada `priceChange24h.contains("-")` renk kuralı yok; fiyatı olmamış çift «—» soluk (boş değil).
  V  ÖLÇÜLEBİLİRLİK — dosyalar okunur, swiftc koşar; değilse 🔴.

Kök: `SK_X368_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X368_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
DEGER = UYG / "NewComponents/Crypto/CoinValue.swift"
SAYI = UYG / "SK/Cekirdek/SKSayi.swift"
EMIR = UYG / "NewComponents/Terminal/LongShortSheet/LongShortSheet.swift"
PNL = UYG / "View/Main/Activity/PnlAnalysisView.swift"
CIFT = UYG / "Model/SKCiftDegisim.swift"
SATIR = UYG / "NewComponents/Sheets/SelectPairSheet.swift"
KART = UYG / "NewComponents/Terminal/TerminalMerchantsCard.swift"
CEKIRDEK = [SAYI, UYG / "SK/Cekirdek/SKSanalDolar.swift", UYG / "SK/Cekirdek/SKKlavyeMerdiveni.swift",
            UYG / "SK/Uyanis/SKStrikeBicim.swift", UYG / "Extensions&Enums/SymbolFormatting.swift", UYG / "Utils/BuyukHarf.swift", CIFT]
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

PROBE = r'''
import Foundation
func vaka(_ n: Int, _ ad: String, _ s: String, _ b: String) { print(s == b ? "OK \(n) \(ad)" : "FAIL \(n) \(ad): «\(s)» ≠ «\(b)»") }
func yon(_ d: Double?) -> String { "\(SKCiftDegisim.yon(d))" }
func ds(_ d: Double?) -> String { d.map { "\($0)" } ?? "nil" }
@main enum P { static func main() {
  // Y — X368
  vaka(1, "yuzdeIsaretsiz NaN EN «—»", SKSayi.yuzdeIsaretsiz(.nan, dil: .en), "—")
  vaka(2, "yuzdeIsaretsiz ∞ TR «—»", SKSayi.yuzdeIsaretsiz(.infinity, dil: .tr, hane: 0...1), "—")
  vaka(3, "yuzdeYeri «—» EN", SKSayi.yuzdeYeri("—", dil: .en), "—")
  vaka(4, "yuzdeYeri «—» TR", SKSayi.yuzdeYeri("—", dil: .tr), "—")
  vaka(5, "yuzdeYeri bilinen TR önde", SKSayi.yuzdeYeri("41", dil: .tr), "%41")
  vaka(6, "yuzdeYeri eksi TR", SKSayi.yuzdeYeri("-1,20", dil: .tr), "-%1,20")
  vaka(7, "yuzde NaN «—»", SKSayi.yuzde(.nan, dil: .tr), "—")
  vaka(8, "yuzde bilinen EN", SKSayi.yuzde(-0.58, dil: .en), "-0.58%")
  // C — X371
  vaka(9, "hacim 0, değişim 0 → bilinmiyor", ds(SKCiftDegisim.bilinen(hacim: "0", degisim: "0")), "nil")
  vaka(10, "hacim 0, değişim 2.5 → bilinmiyor", ds(SKCiftDegisim.bilinen(hacim: "0", degisim: "2.5")), "nil")
  vaka(11, "hacim sayı değil → bilinmiyor", ds(SKCiftDegisim.bilinen(hacim: "abc", degisim: "1")), "nil")
  vaka(12, "değişim boş → bilinmiyor", ds(SKCiftDegisim.bilinen(hacim: "100", degisim: "")), "nil")
  vaka(13, "değişim NaN → bilinmiyor", ds(SKCiftDegisim.bilinen(hacim: "100", degisim: "nan")), "nil")
  vaka(14, "hacim > 0, değişim 0 → bilinen sıfır", ds(SKCiftDegisim.bilinen(hacim: "100", degisim: "0")), "0.0")
  vaka(15, "bilinen sıfır yön 0 (nötr)", yon(SKCiftDegisim.bilinen(hacim: "100", degisim: "0")), "0")
  vaka(16, "-0.004 yuvarlanınca 0 → nötr", yon(SKCiftDegisim.bilinen(hacim: "100", degisim: "-0.004")), "0")
  vaka(17, "-1.2 → kırmızı", yon(SKCiftDegisim.bilinen(hacim: "100", degisim: "-1.2")), "-1")
  vaka(18, "2.5 → yeşil", yon(SKCiftDegisim.bilinen(hacim: "0.5", degisim: "2.5")), "1")
  vaka(19, "bilinmeyen yön 0 (soluk)", yon(nil), "0")
  vaka(20, "bilinmeyen metin «—»", SKSayi.yuzde(SKCiftDegisim.bilinen(hacim: "0", degisim: "0") ?? .nan, dil: .tr, hane: 2), "—")
}}
'''
VAKA = 20


def kodsuz(s: str) -> str:
    out = []
    for l in s.split("\n"):
        if l.strip().startswith("//"):
            continue
        i = l.find("//")
        if i >= 0 and l[:i].count('"') % 2 == 0:
            l = l[:i]
        out.append(l)
    return "\n".join(out)


def govde(t: str, bas: str) -> str:
    i = t.find(bas)
    if i < 0:
        return ""
    j = t.find("{", i)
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
        yasa["V"].append(f"okunamadı: {p.name} ({e})")
        return ""


def yurut(yasa: dict[str, list[str]]) -> int:
    with tempfile.TemporaryDirectory(prefix="x368-") as t:
        src = Path(t) / "probe.swift"
        src.write_text(PROBE, encoding="utf-8")
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        try:
            d = subprocess.run(["xcrun", "swiftc", "-parse-as-library", *map(str, CEKIRDEK), str(src), "-o", str(Path(t) / "p")],
                               env=env, capture_output=True, text=True, timeout=600)
            if d.returncode != 0:
                hata = [x for x in d.stderr.splitlines() if "error:" in x][:1] or d.stderr.strip().splitlines()[-1:]
                yasa["Y"].append(f"swiftc derlenmedi: {hata[0][:200] if hata else ''}")
                return 0
            k = subprocess.run([str(Path(t) / "p")], capture_output=True, text=True, timeout=60)
        except (FileNotFoundError, subprocess.TimeoutExpired) as e:
            yasa["V"].append(f"swiftc koşulamadı: {e}")
            return 0
    satir = k.stdout.splitlines()
    ok = [x for x in satir if x.startswith("OK ")]
    for x in satir:
        if not x.startswith("OK "):
            n = int(x.split()[1]) if len(x.split()) > 1 and x.split()[1].isdigit() else 0
            yasa["Y" if n <= 8 else "C"].append(x)
    if len(ok) != VAKA and not [x for x in satir if not x.startswith("OK ")]:
        yasa["V"].append(f"vakalar eksik ({len(ok)}/{VAKA})")
    return len(ok)


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("Y", "L", "G", "C", "V")}
    deger = kodsuz(oku(DEGER, yasa))
    sayi = kodsuz(oku(SAYI, yasa))
    emir = kodsuz(oku(EMIR, yasa))
    pnl = kodsuz(oku(PNL, yasa))
    oku(CIFT, yasa)
    satir_s = kodsuz(oku(SATIR, yasa))
    kart = kodsuz(oku(KART, yasa))
    tum: list[tuple[str, str]] = []
    for p in sorted(UYG.rglob("*.swift")):
        try:
            tum.append((str(p.relative_to(UYG)), kodsuz(p.read_text(encoding="utf-8"))))
        except OSError as e:
            yasa["V"].append(f"okunamadı: {p} ({e})")
    if len(tum) < 500:
        yasa["V"].append(f"yalnız {len(tum)} Swift dosyası okundu")
    if yasa["V"]:
        print("🔴 x368_pro_emir:")
        for s in yasa["V"]:
            print(f"   V  {s}")
        return 1

    # Y — X368
    literal = 0
    for rel, s in tum:
        for m in re.finditer(r'"(?:—%|%—)"', s):
            literal += 1
            yasa["Y"].append(f"{rel}: bilinmeyen yüzde yer tutucusuna `%` ekli literal `{m.group(0)}`")
        for m in re.finditer(r'"—"\s*\+\s*"%"|"%"\s*\+\s*"—"', s):
            literal += 1
            yasa["Y"].append(f"{rel}: «—»ya `%` ekleniyor `{m.group(0)}`")
    if 'private var yuzdeMetni: String { changePct.map { SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "—" }' not in deger:
        yasa["Y"].append("`CoinValue.yuzdeMetni` bilinmeyen yüzdeyi «—» basmıyor")
    if deger.count("Text(yuzdeMetni)") != 1 or deger.count("changePct.map {") != 1:
        yasa["Y"].append("`CoinValue` yüzde rozeti tek `yuzdeMetni`den çizilmiyor (ikinci biçim yolu)")
    yy = govde(sayi, "public static func yuzdeYeri(_ govde: String, dil: SKParaDili) -> String {")
    if not yy.lstrip("{").lstrip().startswith('if govde == "—" { return govde }'):
        yasa["Y"].append("`SKSayi.yuzdeYeri` «—» gövdeye `%` ekliyor (ilk satır «—» dalı değil)")

    # L — X369
    for ad, bas in (("Limit Fiyat", "private var limitPriceCard: some View {"), ("$ ile Öde", "private var usdAmountCard: some View {")):
        g = govde(emir, bas)
        if not g:
            yasa["V"].append(f"`{bas}` yok")
            continue
        satirlar = g.split("\n")
        buyuk = [i for i, l in enumerate(satirlar) if ".font(.inter(normalize(32)" in l]
        if len(buyuk) != 1:
            yasa["L"].append(f"{ad} kutusunda 32 pt sayı {len(buyuk)} (1 beklenir)")
        for i in buyuk:
            pencere = "\n".join(satirlar[i:i + 8])
            if ".lineLimit(1)" not in pencere or ".minimumScaleFactor(0.5)" not in pencere:
                yasa["L"].append(f"{ad} kutusunun büyük sayısı tek satır + ölçek (`lineLimit(1)` · `minimumScaleFactor(0.5)`) değil")
        hap = [i for i, l in enumerate(satirlar) if ".font(.inter(normalize(11), weight: .medium))" in l]
        if len(hap) != 1:
            yasa["L"].append(f"{ad} kutusunda hap metni {len(hap)} (1 beklenir)")
        for i in hap:
            pencere = "\n".join(satirlar[i:i + 4])
            if ".lineLimit(1)" not in pencere or ".minimumScaleFactor(0.7)" not in pencere:
                yasa["L"].append(f"{ad} kutusunun hapı tek satır + ölçek (`lineLimit(1)` · `minimumScaleFactor(0.7)`) değil")
    n32 = emir.count(".font(.inter(normalize(32)")
    if n32 != 2:
        yasa["L"].append(f"`LongShortSheet`te 32 pt sayı {n32} yerde (2 beklenir: ödeme + limit; yenisi sığdırmayla gelir)")

    # G — X370
    gk = govde(pnl, "static func goldKarsiligi(_ b: GetPnlAnalysisResponse.PnlAnalysisBalance) -> String {")
    if "if b.goldValue == 0 && b.value != 0 { return ZeroLaw.unknownTight }" not in gk:
        yasa["G"].append("PNL bakiyesinin bilinmeyen gold karşılığı birimsiz «—» değil")
    if re.search(r'unknownTight\s*\+\s*"\s*GOLD', pnl) or '"— GOLD"' in pnl:
        yasa["G"].append("PNL bakiyesinde «— GOLD» (birimli bilinmeyen) var")
    if pnl.count("description: Self.goldKarsiligi(analysis.data.balance)") != 1:
        yasa["G"].append("bakiye kartı gold satırını `goldKarsiligi`nden okumuyor")

    # C — X371
    for rel, s in tum:
        if 'priceChange24h.contains("-")' in s:
            yasa["C"].append(f"{rel}: 24 sa rengi ham metnin eksisinden (bilinmeyen 0 / bilinen 0 yeşil)")
    cagri = "SKCiftDegisim.bilinen(hacim: pair.volume24h, degisim: pair.priceChange24h)"
    renk = "yon < 0 ? Color.rdlZararCH : (yon > 0 ? Color.rdlKazancCH : Color.rdlSoluk)"
    for ad, s in (("çift listesi (`PairRowItem`)", govde(satir_s, "struct PairRowItem: View {")),
                  ("Terminal kartı çipi", govde(kart, "private func priceBlock(pair: PairData, lastPrice: String, showsChart: Bool) -> some View {"))):
        if not s:
            yasa["V"].append(f"{ad} gövdesi yok")
            continue
        if s.count(cagri) != 1 or "let yon = SKCiftDegisim.yon(degisim)" not in s:
            yasa["C"].append(f"{ad}: değişim `SKCiftDegisim` kapısından okunmuyor")
        if "SKSayi.yuzde(degisim ?? .nan," not in s or "Double(pair.priceChange24h)" in s:
            yasa["C"].append(f"{ad}: metin kapıdan değil ham `priceChange24h`dan")
        if renk not in s:
            yasa["C"].append(f"{ad}: renk gösterilen yönden değil (bilinmeyen / sıfır soluk olmalı)")
    pr = govde(satir_s, "struct PairRowItem: View {")
    if 'Text(pair.lastPrice ?? "—")' not in pr or "pair.lastPrice == nil ? Color.rdlSoluk : Color.rdlMetin" not in pr:
        yasa["C"].append("çift listesi fiyatı olmamış çiftte «—» soluk basmıyor")
    okuyan = [rel for rel, s in tum if "SKCiftDegisim." in s and not rel.endswith("SKCiftDegisim.swift")]
    if sorted(okuyan) != ["NewComponents/Sheets/SelectPairSheet.swift", "NewComponents/Terminal/TerminalMerchantsCard.swift"]:
        yasa["C"].append(f"`SKCiftDegisim` okuyucuları {okuyan} (çift listesi + Terminal kartı beklenir)")

    vaka = 0 if yasa["V"] else yurut(yasa)

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x368_pro_emir:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x368_pro_emir: Y «—%» / «%—» literali {literal}, CoinValue tek `yuzdeMetni` «—», `yuzdeYeri` «—»ya % eklemez · "
          f"L emir sayfası 2 büyük sayı + 2 hap tek satır · G PNL gold karşılığı bilinmezken birimsiz «—» · "
          f"C eşya çifti 24 sa `SKCiftDegisim` (liste + kart), ham eksi rengi 0 · swiftc {vaka}/{VAKA} vaka")
    return 0


if __name__ == "__main__":
    sys.exit(main())
