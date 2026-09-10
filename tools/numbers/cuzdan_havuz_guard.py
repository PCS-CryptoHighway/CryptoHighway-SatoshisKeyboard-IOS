#!/usr/bin/env python3
"""
CÜZDAN HAVUZ NÖBETİ — iki şerit bakiyeyi PAYLAŞTIRIR, ondan bağımsız hesaplanmaz

═══ NEDEN BU NÖBET METİN TARAMASI DEĞİL ═════════════════════════════════════
Bu nöbetin ilk sürümü (2026-08-22) `UserWallet.swift` gövdelerinde KELİME
arıyordu: "`dagitimPayi` çağrısı var mı", "`marketAvailableP1x` geçiyor mu".
İki şerit de `dagitimPayi` çağırdığı için nöbet YEŞİL kaldı — ve tam altında
şu kusur yaşıyordu (2026-09-10'da gerçek üretim kodu derlenerek ölçüldü,
1.000 P1X · barbell AÇIK):

    MARKET=0  (bugünkü sunucu tohumu)  →  100 + 900 = 1000   (%100) ✓
    MARKET=30 (setDistribution açılırsa) → 300 + 900 = 1200   (%120) ✗
    MARKET=50                            → 500 + 900 = 1400   (%140) ✗

Sebep: sunucunun havuz kümesi `enum MemoryCorePool { MAIN ACTIVITY TERMINAL
MARKET }` — **SIGNAL diye bir havuz yok**. Yani `dagitimPayi("SIGNAL")`
yapısal olarak daima `nil` döner ve SIGNAL şeridi her koşulda %90 sabitine
düşer; MARKET şeridi ise tabloyu onurlandırır. İki farklı kaynak ⇒ toplam
artık bakiye değil. **Ekranda para yoktan var ediliyordu.**

Ve bunu asıl saklayan şey koddaki YORUMDU: "bir gün `setDistribution`
kullanılırsa (%70/%30 gibi) tablo devreye girer" — yorum tam da bu senaryo
için güvenli olduğunu İDDİA ediyordu.

Ders: `X dosyada geçiyor mu` biçimindeki nöbet SÜSTÜR. Bu yüzden bu nöbet
artık `UserWallet.swift`i **swiftc ile DERLER, çalıştırır ve sayı ölçer.**

═══ ÇİVİLENEN YASALAR (hepsi SAYISAL) ═══════════════════════════════════════
YASA-1  TAMAMLAYICILIK — barbell AÇIKken her dağıtım tablosunda
        marketPoolAllocation + signalPoolAllocation == totalBalanceDouble.
        Para ne buharlaşır (2026-08-22: 960/1000) ne yoktan var edilir
        (2026-09-10: 1200/1000).
YASA-2  TABLO ONURLANDIRILIR — tablo anlamlıyken (MARKET=%30) market şeridi
        gerçekten bakiyenin %30'udur. YASA-1'i "10/90'a sabitle" diye
        geçmeyi imkânsız kılar.
YASA-3  ÖLÜ TABLO KAPISI — sunucu tohumunda (MAIN=100, diğerleri 0) şeritler
        %10/%90'dır ve İKİSİ DE sıfırdan büyüktür. 2026-08-22'nin yasası:
        bir kaydın VAR OLMASI anlamlı olduğunu göstermez.
YASA-4  BARBELL KAPALI — market şeridi 0, sinyal şeridi tam bakiye. Sunucu o
        hâlde manuel emri 403 BARBELL_OFF ile tamamen reddeder.
YASA-5  BOY ≠ KALAN — sunucu `marketAvailableP1x` gönderse bile havuzun BOYU
        onu okumaz; harcanabilir TAVAN ise okur. (1.000 P1X · 40 açık marj:
        boy 100, tavan 60. Birleştirilirse YASA-1 de düşer.)

⚠ KAPSAM: bu nöbet `UserWallet.swift`in SAYILARINI denetler. Sunucunun o
sayıları nasıl ürettiği (`getSignalPoolBalance`, `BARBELL_SIGNAL_RATIO`,
`getAvailableMarketMargin`) sunucu testlerinin işidir.

Çıkış kodu: ihlal varsa 1.
"""

from __future__ import annotations

import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
MODEL = IOS_KOK / "CryptoHighway" / "Model" / "UserWallet.swift"

TOPLAM = 1000.0
EPS = 0.51  # şeritler ekrana tam sayı basılır; yarım P1X'ten büyük sapma kusurdur

# ─────────────────────────────────────────────────────────────────────────────
# Swift koşum başlığı — modeli GERÇEKTEN kurar ve şeritleri basar.
# `UserWallet` özel init taşımaz; üyesel init aynı modülde erişilebilir.
# ─────────────────────────────────────────────────────────────────────────────
HARNESS = r"""
import Foundation

func kur(_ toplam: String, _ barbell: Bool, _ dagitim: [(String, Int)],
         _ sunucuTavani: String?) -> UserWallet {
    let d = dagitim.enumerated().map { i, x in
        DistributionWallet(id: "d\(i)", memoryCoreId: "mc", pool: x.0, percentage: x.1)
    }
    return UserWallet(
        id: "w", userId: "u", mode: "CROSS", distributionType: "MANUAL",
        strategyMode: barbell ? "BARBELL" : "MISSION_FOLLOW",
        createdAt: "", updatedAt: "", poolBalances: [], distributions: d,
        p1xBalance: toplam, p1xReserved: "0", marketAvailableP1x: sunucuTavani
    )
}

func bas(_ ad: String, _ w: UserWallet) {
    print("SENARYO|\(ad)|\(w.totalBalanceDouble)|\(w.marketPoolAllocation)|\(w.signalPoolAllocation)|\(w.marketAvailableBalance)")
}

let TOHUM = [("MAIN", 100), ("ACTIVITY", 0), ("TERMINAL", 0), ("MARKET", 0)]
func tablo(_ market: Int) -> [(String, Int)] {
    [("MAIN", 100 - market), ("ACTIVITY", 0), ("TERMINAL", 0), ("MARKET", market)]
}

bas("tohum", kur("1000", true, TOHUM, nil))
bas("market00", kur("1000", true, tablo(0), nil))
bas("market10", kur("1000", true, tablo(10), nil))
bas("market25", kur("1000", true, tablo(25), nil))
bas("market30", kur("1000", true, tablo(30), nil))
bas("market50", kur("1000", true, tablo(50), nil))
bas("market70", kur("1000", true, tablo(70), nil))
bas("market99", kur("1000", true, tablo(99), nil))
bas("barbellKapali", kur("1000", false, tablo(30), nil))
bas("barbellKapaliTohum", kur("1000", false, TOHUM, nil))
bas("sunucuTavani", kur("1000", true, TOHUM, "60"))
"""

# ─────────────────────────────────────────────────────────────────────────────
# DEDEKTÖR SINAVI — nöbetin kendi mutasyonu, kalıcı olarak gömülü.
# Bu, 2026-09-10 öncesi GERÇEK gövdedir: iki şerit ayrı kaynaktan türer ve
# `dagitimPayi("SIGNAL")` sunucuda SIGNAL havuzu olmadığı için daima nil'dir.
# Yasalar bunu YAKALAMAZSA nöbet kördür ve hiçbir şey kanıtlamaz.
# ─────────────────────────────────────────────────────────────────────────────
KUSURLU_MODEL = r"""
import Foundation

struct UserWallet: Decodable, Identifiable {
    let id: String
    let userId: String
    let mode: String
    let distributionType: String?
    var strategyMode: String?
    let createdAt: String
    let updatedAt: String
    let poolBalances: [PoolWallet]
    let distributions: [DistributionWallet]?
    let p1xBalance: String
    let p1xReserved: String
    let marketAvailableP1x: String?

    var isBarbellActive: Bool { strategyMode == "BARBELL" }
    var totalBalanceDouble: Double { Double(p1xBalance) ?? 0 }

    var marketPoolAllocation: Double {
        guard isBarbellActive else { return 0 }
        if let pay = dagitimPayi("MARKET") { return totalBalanceDouble * pay }
        return totalBalanceDouble * 0.1
    }

    var signalPoolAllocation: Double {
        if let pay = dagitimPayi("SIGNAL") { return totalBalanceDouble * pay }
        return totalBalanceDouble * (isBarbellActive ? 0.9 : 1.0)
    }

    private func dagitimPayi(_ havuz: String) -> Double? {
        guard let dagitimlar = distributions else { return nil }
        let oyunHavuzlari = dagitimlar.filter { $0.pool == "MARKET" || $0.pool == "SIGNAL" }
        guard oyunHavuzlari.reduce(0, { $0 + $1.percentage }) > 0 else { return nil }
        guard let d = oyunHavuzlari.first(where: { $0.pool == havuz }) else { return nil }
        return Double(d.percentage) / 100.0
    }

    var marketAvailableBalance: Double {
        if let sunucu = marketAvailableP1x, let v = Double(sunucu) { return v }
        if isBarbellActive { return totalBalanceDouble * 0.1 }
        return totalBalanceDouble
    }
}

struct PoolWallet: Decodable, Identifiable {
    let id: String
    let memoryCoreId: String
    let pool: String
    let p1xBalance: String
    let p1xReserved: String
    let createdAt: String
    let updatedAt: String
}

struct DistributionWallet: Decodable, Identifiable {
    let id: String
    let memoryCoreId: String
    let pool: String
    let percentage: Int
}
"""


class Olculemedi(Exception):
    """Nöbet ölçüm YAPAMADI — bu bir başarı değil, bir körlüktür."""


def senaryolari_kos(model_kaynagi: str, etiket: str) -> dict[str, dict[str, float]]:
    """Modeli swiftc ile derler, çalıştırır, senaryo → sayılar döndürür."""
    swiftc = shutil.which("swiftc")
    if not swiftc:
        raise Olculemedi("`swiftc` bulunamadı (Xcode komut satırı araçları yok).")

    with tempfile.TemporaryDirectory(prefix="cuzdan-nobet-") as tmp:
        yol = Path(tmp)
        (yol / "UserWallet.swift").write_text(model_kaynagi, encoding="utf-8")
        # Üst-seviye ifade YALNIZ `main.swift` içinde serbesttir.
        (yol / "main.swift").write_text(HARNESS, encoding="utf-8")
        ikili = yol / "nobet"

        derleme = subprocess.run(
            [swiftc, "-o", str(ikili), str(yol / "main.swift"), str(yol / "UserWallet.swift")],
            capture_output=True,
            text=True,
            timeout=300,
        )
        if derleme.returncode != 0:
            # KAPI KANIT İMHA ETMEZ — ham derleyici çıktısı basılır.
            raise Olculemedi(
                f"[{etiket}] derlenmedi (exit {derleme.returncode}). Ham çıktı:\n"
                + (derleme.stderr or "(stderr boş)")[-3000:]
            )

        kosum = subprocess.run([str(ikili)], capture_output=True, text=True, timeout=120)
        if kosum.returncode != 0:
            raise Olculemedi(
                f"[{etiket}] koşum düştü (exit {kosum.returncode}). Ham çıktı:\n"
                + (kosum.stderr or "(stderr boş)")[-3000:]
            )

    sonuc: dict[str, dict[str, float]] = {}
    for satir in kosum.stdout.splitlines():
        if not satir.startswith("SENARYO|"):
            continue
        _, ad, toplam, market, signal, tavan = satir.split("|")
        sonuc[ad] = {
            "toplam": float(toplam),
            "market": float(market),
            "signal": float(signal),
            "tavan": float(tavan),
        }

    # VAKUM DALI — boş liste bir başarı değildir.
    beklenen = len(re.findall(r'^bas\("', HARNESS, re.M))
    if len(sonuc) != beklenen:
        raise Olculemedi(
            f"[{etiket}] {beklenen} senaryo bekleniyordu, {len(sonuc)} okundu. "
            "Koşum sessizce yarıda kesilmiş olabilir."
        )
    return sonuc


def yasalari_uygula(s: dict[str, dict[str, float]]) -> list[str]:
    """Sayılara beş yasayı uygular; ihlal metinleri döndürür."""
    ihlaller: list[str] = []
    barbell_acik = [ad for ad in s if not ad.startswith("barbellKapali")]

    # ── YASA-1 TAMAMLAYICILIK
    for ad in sorted(s):
        d = s[ad]
        toplam_serit = d["market"] + d["signal"]
        if abs(toplam_serit - d["toplam"]) > EPS:
            fark = toplam_serit - d["toplam"]
            yon = "YOKTAN VAR EDİLİYOR" if fark > 0 else "BUHARLAŞIYOR"
            ihlaller.append(
                f"YASA-1 TAMAMLAYICILIK [{ad}]: şeritler {toplam_serit:.0f}, "
                f"bakiye {d['toplam']:.0f} — {abs(fark):.0f} P1X ekranda {yon} "
                f"(MARKET={d['market']:.0f} · SIGNAL={d['signal']:.0f}). "
                "İki şerit bakiyeyi PAYLAŞTIRMALI, ondan bağımsız hesaplanmamalı."
            )

    # ── YASA-2 TABLO ONURLANDIRILIR
    for ad, yuzde in (("market25", 0.25), ("market30", 0.30), ("market50", 0.50), ("market70", 0.70)):
        d = s[ad]
        beklenen = d["toplam"] * yuzde
        if abs(d["market"] - beklenen) > EPS:
            ihlaller.append(
                f"YASA-2 TABLO ONURLANDIRILMIYOR [{ad}]: dağıtım tablosu MARKET "
                f"%{yuzde * 100:.0f} diyor, şerit {d['market']:.0f} (beklenen "
                f"{beklenen:.0f}). Tamamlayıcılık '10/90'a sabitleyerek sağlanamaz — "
                "oyuncunun kaydırdığı yüzde ekranda karşılık bulmalı."
            )

    # ── YASA-3 ÖLÜ TABLO KAPISI (2026-08-22)
    d = s["tohum"]
    if abs(d["market"] - d["toplam"] * 0.1) > EPS or abs(d["signal"] - d["toplam"] * 0.9) > EPS:
        ihlaller.append(
            f"YASA-3 ÖLÜ TABLO KAPISI DÜŞTÜ [tohum]: sunucu tohumu (MAIN=100, "
            f"diğerleri 0) ile şeritler %10/%90 olmalıydı; ölçülen "
            f"MARKET={d['market']:.0f} · SIGNAL={d['signal']:.0f} "
            f"(bakiye {d['toplam']:.0f}). Doldurulmamış varsayılan 0'lar ekrana "
            "düşüyor — bir kaydın VAR OLMASI anlamlı olduğunu göstermez."
        )
    if d["market"] <= 0 or d["signal"] <= 0:
        ihlaller.append(
            "YASA-3 [tohum]: şeritlerden biri SIFIR — oyuncunun parası Cüzdan'da "
            "hiçbir yerde görünmüyor (2026-08-22 kusurunun aynısı)."
        )

    # ── YASA-4 BARBELL KAPALI
    for ad in ("barbellKapali", "barbellKapaliTohum"):
        d = s[ad]
        if abs(d["market"]) > EPS:
            ihlaller.append(
                f"YASA-4 [{ad}]: barbell KAPALIYKEN market şeridi {d['market']:.0f}. "
                "Sunucu o hâlde manuel emri 403 BARBELL_OFF ile reddediyor — "
                "istemci onurlandırılmayacak bir havuz vaat ediyor."
            )
        if abs(d["signal"] - d["toplam"]) > EPS:
            ihlaller.append(
                f"YASA-4 [{ad}]: barbell KAPALIYKEN sinyal şeridi {d['signal']:.0f}, "
                f"bakiye {d['toplam']:.0f} — tüm sermaye sinyal tarafında olmalı."
            )

    # ── YASA-5 BOY ≠ KALAN (2026-08-22)
    d = s["sunucuTavani"]
    if abs(d["tavan"] - 60.0) > EPS:
        ihlaller.append(
            f"YASA-5 [sunucuTavani]: `marketAvailableBalance` {d['tavan']:.0f}, "
            "sunucunun söylediği 60 değil. Havuzun KALANI sunucudan okunmalı — "
            "yoksa istemci açık marjı düşmeyen bir tavan vaat eder."
        )
    if abs(d["market"] - 100.0) > EPS:
        ihlaller.append(
            f"YASA-5 [sunucuTavani]: havuzun BOYU {d['market']:.0f}, beklenen 100. "
            "`marketPoolAllocation` sunucunun `marketAvailableP1x` KALANINI okuyorsa "
            "açık pozisyon varken şeritler toplamı tutmaz (2026-08-22: 960/1000)."
        )

    # Kapsam vakumu — barbell açık senaryo hiç yoksa YASA-1/2 konusuz kalır.
    if len(barbell_acik) < 5:
        ihlaller.append(
            f"KAPSAM VAKUMU: barbell AÇIK senaryo sayısı {len(barbell_acik)} — "
            "yasalar yeterli tabloda sınanmadı."
        )
    return ihlaller


def main() -> int:
    if not MODEL.exists():
        print(f"🔴 ÖLÇÜLEMEDİ: {MODEL} yok.")
        return 1

    # ── DEDEKTÖR SINAVI: gömülü kusurlu modeli yasalar YAKALIYOR MU?
    try:
        kusurlu = senaryolari_kos(KUSURLU_MODEL, "dedektör sınavı")
    except Olculemedi as e:
        print(f"🔴 DEDEKTÖR SINAVI ÖLÇÜLEMEDİ: {e}")
        return 1

    sinav = yasalari_uygula(kusurlu)
    if not any(i.startswith("YASA-1") for i in sinav):
        print("🔴 DEDEKTÖR KÖR: 2026-09-10 öncesi asimetrik gövde (MARKET tabloyu")
        print("   okuyor, SIGNAL %90 sabitine düşüyor) YASA-1'i kırmadı. Bu nöbet")
        print("   hiçbir şey kanıtlamıyor — yasaları düzeltmeden ilerleme.")
        return 1

    # ── ASIL ÖLÇÜM
    try:
        gercek = senaryolari_kos(MODEL.read_text(encoding="utf-8"), "UserWallet.swift")
    except Olculemedi as e:
        print(f"🔴 ÖLÇÜLEMEDİ: {e}")
        return 1

    ihlaller = yasalari_uygula(gercek)
    if ihlaller:
        print(f"🔴 CÜZDAN HAVUZ SÖZLEŞMESİ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ CÜZDAN HAVUZ SÖZLEŞMESİ TEMİZ — 5 yasa · "
          f"{len(gercek)} senaryo · gerçek Swift derlendi ve koşturuldu")
    print(f"   · dedektör sınavı geçti: gömülü asimetrik gövde {len(sinav)} yasa kırdı")
    for ad in ("tohum", "market30", "market50", "barbellKapali"):
        d = gercek[ad]
        print(f"   · {ad:<18} MARKET={d['market']:>6.0f}  SIGNAL={d['signal']:>6.0f}"
              f"  toplam={d['market'] + d['signal']:>6.0f} / bakiye {d['toplam']:.0f}")
    print("   ⚠ KAPSAM: yalnız `UserWallet.swift` sayıları. Sunucunun bu sayıları")
    print("     nasıl ürettiği (getSignalPoolBalance · BARBELL_SIGNAL_RATIO ·")
    print("     getAvailableMarketMargin) sunucu testlerinin işidir.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
