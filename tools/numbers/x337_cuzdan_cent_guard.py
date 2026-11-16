#!/usr/bin/env python3
"""X337 CÜZDAN ŞERİTLERİ TAM CENT (2026-11-16) · mutasyon: x337_cuzdan_cent_mutasyon.py

Ölçülen (`TF-2017-kanit/son-dogrulama-79c36e7e/tr/a2-15-y6-cuzdan`, bakiye 9.795 P1X): Cüzdan
«ActivityTerminal $97,95 · ReaderSignals %90 $88,16 · CryptoMarket %10 $9,80» → 88,16 + 9,80 = 97,96;
aynı anda Pro emir sayfasının çipi (sunucunun tavanı, `getMaxMarketRisk` → `.floor()`) $9,79.
Kök: `UserWallet.marketPoolAllocationDecimal` payı İKİ ondalıklı P1X'e aşağı yuvarlıyordu (979,50); ekran
sanal $ basar (÷100, iki hane) ⇒ görünen en küçük birim 1 P1X = 1 cent ve yarım cent iki şeritte de yukarı
basılıyordu. Kapanış sayfasının «CryptoMarket Bakiyesi» satırı aynı havuzu Double paydan okuyordu.

  C1 TAM CENT   — CryptoMarket şeridi tam P1X'tir (kesir yok), her bakiye × her pay.
  C2 TAVAN      — şerit = ⌊bakiye × pay ÷ 100⌋ (sunucunun `.floor()`ı); üstüne çıkmaz.
  C3 TÜMLEYEN   — ReaderSignals şeridi = bakiye − CryptoMarket şeridi (ayrı çarpım yok).
  C4 EKRAN      — cent'e basılan üç sayı toplanır: cent(sinyal) + cent(pazar) = cent(bakiye)
                  (`SKSanalDolar.mutlakSent`: yarım, sıfırdan uzağa).
  C5 KAPALI     — Barbell kapalıyken pazar 0, sinyal bakiyenin tamamı.
  C6 YEDEK TAVAN — ikinci denetim A-4: sunucu `marketAvailableP1x` yollamadığında emir sayfasının çipi ve MAKS'ı
                  (`marketAvailableBalance`) ⌊bakiye × %10⌋ tam P1X'tir (sunucunun sabit payı, tabloya bakmaz);
                  tohum tabloda Cüzdan şeridiyle AYNI sayı (9.795 P1X: ikisi de 979; eski `× 0.1` çipte 979,5 →
                  $9,80, şeritte $9,79). Sunucu alanı varsa o okunur; Barbell kapalıyken bakiyenin tamamı.
  G1 TEK KAYNAK — `Wallet.swift` havuz boyunu yalnız `pazarGosterim`den basar; görünümde Double
                  `marketPoolAllocation` okuması yok; kapanış sayfasının satırı `pazarGosterim`.
  D1 DEDEKTÖR   — eski gövde (iki ondalık) aynı sınavda C1 + C4'ü kırar; kırmazsa nöbet kördür.
  D2 DEDEKTÖR   — eski yedek tavan (`totalBalanceDouble * 0.1`) aynı sınavda C6'yı (9795 P1X) kırar.
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, swiftc koşar; değilse ⚪ (çıkış 2).

Kök: `SK_X337_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import shutil
import subprocess
import sys
import tempfile
from decimal import ROUND_FLOOR, ROUND_HALF_UP, Decimal
from pathlib import Path

DEPO = Path(__file__).resolve().parents[2]
KOK = Path(os.environ.get("SK_X337_KOK") or DEPO)
MODEL = KOK / "CryptoHighway" / "Model" / "UserWallet.swift"
GORUNUM = KOK / "CryptoHighway" / "View" / "Main" / "Profile" / "ProfileSubViews" / "Wallet.swift"

# 9795 · 7805: iki doğrulama turunda ölçülen bakiyeler. Son hanesi 6–9 olanlar bağımsız %90 çarpımını yakalar.
BAKIYELER = ["0", "1", "5", "9", "10", "15", "999", "1000", "1005", "7805", "9795", "9796", "9797", "9799",
             "123456789", "4067990958340273"]
# (ad, barbell, MARKET yüzdesi ya da None = sunucu tohumu → %10)
TABLOLAR = [("tohum", True, None), ("m10", True, 10), ("m25", True, 25), ("m30", True, 30), ("m50", True, 50),
            ("m70", True, 70), ("m99", True, 99), ("kapali", False, 30), ("kapaliTohum", False, None)]
# C6: sunucunun söylediği tavan (açık marj düşülmüş) birinci sırada kalır.
SUNUCU_TAVANI = "60"
SUNUCU_SENARYOSU = "sunucu"

HARNESS = r"""
import Foundation

func kur(_ toplam: String, _ barbell: Bool, _ market: Int?, _ sunucu: String?) -> UserWallet {
    let satirlar: [(String, Int)] = market.map { [("MAIN", 100 - $0), ("ACTIVITY", 0), ("TERMINAL", 0), ("MARKET", $0)] }
        ?? [("MAIN", 100), ("ACTIVITY", 0), ("TERMINAL", 0), ("MARKET", 0)]
    let d = satirlar.enumerated().map { i, x in
        DistributionWallet(id: "d\(i)", memoryCoreId: "mc", pool: x.0, percentage: x.1)
    }
    return UserWallet(
        id: "w", userId: "u", mode: "CROSS", distributionType: "MANUAL",
        strategyMode: barbell ? "BARBELL" : "MISSION_FOLLOW",
        createdAt: "", updatedAt: "", poolBalances: [], distributions: d,
        p1xBalance: toplam, p1xReserved: "0", marketAvailableP1x: sunucu
    )
}

func yaz(_ d: Decimal) -> String { NSDecimalNumber(decimal: d).stringValue }

let girdi = CommandLine.arguments.dropFirst()
for satir in girdi {
    let p = satir.split(separator: "|").map(String.init)
    let w = kur(p[1], p[2] == "1", p[3] == "-" ? nil : Int(p[3]), p[4] == "-" ? nil : p[4])
    print("SENARYO|\(p[0])|\(p[1])|\(yaz(w.totalBalanceDecimal))|\(yaz(w.marketPoolAllocationDecimal))|\(yaz(w.signalPoolAllocationDecimal))|\(String(format: "%.4f", w.marketAvailableBalance))")
}
"""

ESKI_GOVDE = "NSDecimalRound(&sonuc, &ham, 2, .down)"
YENI_GOVDE_RE = re.compile(r"NSDecimalRound\(&sonuc, &ham, \d+, \.\w+\)")
ESKI_TAVAN = "return totalBalanceDouble * 0.1"
YENI_TAVAN = "return NSDecimalNumber(decimal: tamP1xPayi(yuzde: Self.sunucuPazarYuzdesi)).doubleValue"


class Olculemedi(Exception):
    pass


def kos(model: str, etiket: str) -> list[tuple[str, str, bool, int | None, Decimal, Decimal, Decimal, Decimal]]:
    swiftc = shutil.which("swiftc")
    if not swiftc:
        raise Olculemedi("swiftc yok")
    girdiler = []
    for b in BAKIYELER:
        for ad, barbell, yuzde in TABLOLAR:
            girdiler.append(f"{ad}|{b}|{'1' if barbell else '0'}|{'-' if yuzde is None else yuzde}|-")
        girdiler.append(f"{SUNUCU_SENARYOSU}|{b}|1|-|{SUNUCU_TAVANI}")
    with tempfile.TemporaryDirectory(prefix="sk-x337-") as tmp:
        yol = Path(tmp)
        (yol / "UserWallet.swift").write_text(model, encoding="utf-8")
        (yol / "main.swift").write_text(HARNESS, encoding="utf-8")
        ikili = yol / "nobet"
        d = subprocess.run([swiftc, "-o", str(ikili), str(yol / "main.swift"), str(yol / "UserWallet.swift")],
                           capture_output=True, text=True, timeout=300)
        if d.returncode != 0:
            raise Olculemedi(f"[{etiket}] derlenmedi:\n" + (d.stderr or "")[-2000:])
        k = subprocess.run([str(ikili), *girdiler], capture_output=True, text=True, timeout=120)
        if k.returncode != 0:
            raise Olculemedi(f"[{etiket}] koşum düştü:\n" + (k.stderr or "")[-2000:])
    sonuc = []
    tablo = {ad: (barbell, yuzde) for ad, barbell, yuzde in TABLOLAR}
    tablo[SUNUCU_SENARYOSU] = (True, None)
    for s in k.stdout.splitlines():
        if not s.startswith("SENARYO|"):
            continue
        _, ad, girdi, toplam, pazar, sinyal, tavan = s.split("|")
        barbell, yuzde = tablo[ad]
        sonuc.append((ad, girdi, barbell, yuzde, Decimal(toplam), Decimal(pazar), Decimal(sinyal), Decimal(tavan)))
    if len(sonuc) != len(girdiler):
        raise Olculemedi(f"[{etiket}] {len(girdiler)} senaryo bekleniyordu, {len(sonuc)} okundu")
    return sonuc


def cent(p1x: Decimal) -> int:
    """Ekranın bastığı cent: $ = P1X ÷ 100, iki hane, yarım sıfırdan uzağa (`SKSanalDolar.mutlakSent`)."""
    return int(p1x.quantize(Decimal(1), rounding=ROUND_HALF_UP))


def yasalar(olcum) -> list[str]:
    ihlal: list[str] = []
    for ad, girdi, barbell, yuzde, toplam, pazar, sinyal, tavan in olcum:
        yer = f"[{ad} · {girdi} P1X]"
        if toplam != Decimal(girdi):
            ihlal.append(f"V1 {yer}: bakiye {toplam} okundu")
            continue
        # C6: sunucu alanı → o; Barbell kapalı → bakiye; değilse sunucunun sabit %10'u, tam P1X'e aşağı.
        sunucu_tavani = (toplam * 10 / 100).to_integral_value(rounding=ROUND_FLOOR)
        beklenen_tavan = Decimal(SUNUCU_TAVANI) if ad == SUNUCU_SENARYOSU else (sunucu_tavani if barbell else toplam)
        if tavan != beklenen_tavan:
            ihlal.append(f"C6 {yer}: emir tavanı (`marketAvailableBalance`) {tavan}, beklenen {beklenen_tavan}"
                         + (f" — Cüzdan şeridi {pazar}" if barbell and ad in ("tohum", "m10") else ""))
        if not barbell:
            if pazar != 0 or sinyal != toplam:
                ihlal.append(f"C5 {yer}: Barbell kapalı, pazar {pazar} · sinyal {sinyal}")
            continue
        pay = 10 if yuzde is None else yuzde
        tavan = (toplam * pay / 100).to_integral_value(rounding=ROUND_FLOOR)
        if pazar != pazar.to_integral_value():
            ihlal.append(f"C1 {yer}: CryptoMarket şeridi {pazar} P1X — kesirli; ekranda yarım cent yukarı basılır")
        if pazar != tavan:
            ihlal.append(f"C2 {yer}: CryptoMarket şeridi {pazar}, sunucunun tavanı ⌊{toplam} × %{pay}⌋ = {tavan}")
        if sinyal != toplam - pazar:
            ihlal.append(f"C3 {yer}: ReaderSignals {sinyal} ≠ bakiye − CryptoMarket = {toplam - pazar}")
        if cent(sinyal) + cent(pazar) != cent(toplam):
            ihlal.append(f"C4 {yer}: ekranda {cent(sinyal)} + {cent(pazar)} = {cent(sinyal) + cent(pazar)} cent, "
                         f"bakiye {cent(toplam)} cent")
    return ihlal


def gorunum_yasasi(metin: str) -> list[str]:
    ihlal: list[str] = []
    kod = "\n".join(s.split("//")[0] for s in metin.splitlines())
    if re.search(r"\.marketPoolAllocation\b(?!Decimal)", kod):
        ihlal.append("G1 Wallet.swift: görünüm Double `marketPoolAllocation` okuyor — havuz boyu `pazarGosterim`den basılır")
    if not re.search(r"private var pazarGosterim: Decimal \{\s*userVM\.wallet\?\.marketPoolAllocationDecimal \?\? 0\s*\}", kod):
        ihlal.append("G1 Wallet.swift: `pazarGosterim` `marketPoolAllocationDecimal` okumuyor")
    m = re.search(r'AppLocale\.t\("wallet\.cmBalance"\)(.*?)AppLocale\.t\("wallet\.unrealizedPnl"\)', kod, re.S)
    if not m:
        ihlal.append("V1 Wallet.swift: kapanış sayfasının «wallet.cmBalance» satırı bulunamadı")
    elif "P1XSymbol.dolar(pazarGosterim, dil: AppLocale.paraDili)" not in m.group(1):
        ihlal.append("G1 Wallet.swift: «wallet.cmBalance» satırı `pazarGosterim` basmıyor")
    if kod.count("P1XSymbol.dolar(pazarGosterim, dil: AppLocale.paraDili)") != 2:
        ihlal.append("G1 Wallet.swift: havuz boyu 2 yerde basılır (şerit + kapanış sayfası); sayı değişti — yeniyi sınıfla")
    return ihlal


def main() -> int:
    try:
        model = MODEL.read_text(encoding="utf-8")
        gorunum = GORUNUM.read_text(encoding="utf-8")
    except OSError as e:
        print(f"⚪ x337_cuzdan_cent: ÖLÇÜLEMEDİ — {e}")
        return 2
    if not YENI_GOVDE_RE.search(model):
        print("⚪ x337_cuzdan_cent: ÖLÇÜLEMEDİ — `NSDecimalRound(&sonuc, &ham, …)` satırı yok (dedektör çapası)")
        return 2
    try:
        gercek = kos(model, "UserWallet.swift")
        eski = kos(YENI_GOVDE_RE.sub(ESKI_GOVDE, model, count=1), "dedektör")
    except Olculemedi as e:
        print(f"⚪ x337_cuzdan_cent: ÖLÇÜLEMEDİ — {e}")
        return 2

    sinav = yasalar(eski)
    if not (any(i.startswith("C1 ") for i in sinav) and any(i.startswith("C4 ") and "9795" in i for i in sinav)):
        print("D1 DEDEKTÖR KÖR: iki ondalıklı eski gövde C1 + C4'ü (9795 P1X) kırmadı")
        print("🔴 x337_cuzdan_cent: 1 ihlal")
        return 1

    # D2: çapa varsa eski yedek tavanla sınav; çapa yoksa (gövde değişmiş) C6 gerçek kodda konuşur.
    if YENI_TAVAN in model:
        try:
            eski_tavan = yasalar(kos(model.replace(YENI_TAVAN, ESKI_TAVAN, 1), "dedektör-tavan"))
        except Olculemedi as e:
            print(f"⚪ x337_cuzdan_cent: ÖLÇÜLEMEDİ — {e}")
            return 2
        if not any(i.startswith("C6 ") and "9795" in i for i in eski_tavan):
            print("D2 DEDEKTÖR KÖR: eski yedek tavan (`× 0.1`) C6'yı (9795 P1X) kırmadı")
            print("🔴 x337_cuzdan_cent: 1 ihlal")
            return 1

    ihlal = yasalar(gercek) + gorunum_yasasi(gorunum)
    if ihlal:
        for i in ihlal[:40]:
            print(i)
        print(f"🔴 x337_cuzdan_cent: {len(ihlal)} ihlal")
        return 1
    ornek = next(o for o in gercek if o[0] == "tohum" and o[1] == "9795")
    print(f"✅ x337_cuzdan_cent: {len(gercek)} senaryo (swiftc) · 9795 P1X → CryptoMarket {ornek[5]} + ReaderSignals {ornek[6]} "
          f"= {ornek[5] + ornek[6]} · yedek emir tavanı {ornek[7].normalize():f} · dedektör eski gövdede {len(sinav)} ihlal · görünüm tek kaynak")
    return 0


if __name__ == "__main__":
    sys.exit(main())
