"""X310 PİYASA · PROFİL · HESAP · MAĞAZA YERLEŞİMİ — mutasyon koşusu (2026-11-15) · tools/numbers/x310_piyasa_profil_guard.py

`CryptoHighway` Swift dosyalarının GEÇİCİ kopyası bozulur; nöbet `SK_X310_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı — çıktıda o yasa 🔴/⚪ basılmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ.
Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x310_piyasa_profil_guard.py"
GRA = "CryptoHighway/Components/CryptoMarket/CandleStickGraph.swift"
BOL = "CryptoHighway/Components/Market/MarketChartSection.swift"
PIY = "CryptoHighway/View/Main/Market/Market.swift"
SKR = "CryptoHighway/Components/Silkroad/ScoreHeading.swift"
HSP = "CryptoHighway/View/Main/Profile/ProfileSubViews/AccountInfo.swift"
MAG = "CryptoHighway/View/Main/Purchase/PurchaseScreen.swift"

MUTANTLAR = [
    ("M1 grafik yine çeker", GRA, "                    isLiveFollowing = true\n",
     "                    isLiveFollowing = true\n                    marketVM.start(symbol: symbol, interval: interval)\n", "P1"),
    ("M2 bölüm çekmez", BOL, "        .task(id: \"\\(selectedSymbol)|\\(selectedTime)\") {\n            startFetching()\n        }\n", "", "P1"),
    ("M3 startFetching boş", BOL, "        marketVM.start(\n            symbol: \"\\(selectedSymbol)USDT\",",
     "        _ = (\n            \"\\(selectedSymbol)USDT\",", "P1"),
    ("M4 şerit zeminsiz", PIY, "                        TradingDisclaimerFooter()\n                            .background(Color.rdlDerinlik)\n",
     "                        TradingDisclaimerFooter()\n", "P2"),
    ("M5 beyan kaydırmaya", PIY,
     "                Section(header: stickyHeader) {\n                    listContent\n                    Spacer()\n                }\n",
     "                Section(header: stickyHeader) {\n                    listContent\n                    Spacer()\n                }\n                TradingDisclaimerFooter()\n", "P2"),
    ("M6 şerit yok", PIY, ".safeAreaInset(edge: .bottom, spacing: 0) {\n                        TradingDisclaimerFooter()",
     ".overlay(alignment: .bottom) {\n                        TradingDisclaimerFooter()", "P2"),
    ("M6b başka zemin", PIY, "                            .background(Color.rdlDerinlik)\n", "                            .background(Color.clear)\n", "P2"),
    ("M8 skor başlığı üst paysız", SKR, "        .padding(.top, normalizeHeight(8))\n", "", "P3"),
    ("M9 skor başlığı alt paysız", SKR, "        .padding(.bottom, normalizeHeight(8))\n", "", "P3"),
    ("M10 üst pay 2", SKR, "        .padding(.top, normalizeHeight(8))\n", "        .padding(.top, normalizeHeight(2))\n", "P3"),
    ("M11 İsim Rengi kartsız", HSP, "                        .padding(normalizeWidth(12))\n                        .background(\n                            RoundedRectangle(cornerRadius: normalize(8))\n                                .foregroundStyle(Color.rdlGirdi)\n                        )\n                        .contentShape(Rectangle())",
     "                        .padding(.vertical, normalizeHeight(8))\n                        .contentShape(Rectangle())", "P4"),
    ("M12 İsim Rengi kenara yapışık", HSP, "                    .buttonStyle(LFAPressStyle())\n                    .padding(.horizontal, normalizeWidth(16))\n                    .padding(.top, normalizeHeight(12))\n                }\n",
     "                    .buttonStyle(LFAPressStyle())\n                }\n", "P4"),
    ("M13 davet kartsız", HSP, "                    .padding(normalizeWidth(12))\n                    .background(\n                        RoundedRectangle(cornerRadius: normalize(8))\n                            .foregroundStyle(Color.rdlGirdi)\n                    )\n                }\n                .buttonStyle(LFAPressStyle())\n                .padding(.horizontal, normalizeWidth(16))\n                .padding(.top, normalizeHeight(12))\n                .simultaneousGesture(",
     "                    .padding(.vertical, normalizeHeight(8))\n                }\n                .buttonStyle(LFAPressStyle())\n                .simultaneousGesture(", "P4"),
    ("M14 hesap satırı çapası yok", HSP, "disclaimerVM.presentDisclaimerAgain()", "disclaimerVM.presentDisclaimerYeniden()", "V1"),
    ("M15 alt çizgi geri", MAG, "                        // X310 · G14 —",
     "                        .overlay(alignment: .bottom) { if selectedTab == tab { Capsule().frame(height: 2) } }\n                        // X310 · G14 —", "P5"),
    ("M16 hap yok", MAG, "                                    .fill(Color.brandCyan.opacity(0.25))", "                                    .fill(Color.clear)", "P5"),
    ("M17 bloom hapta değil", MAG, "                                    .shadow(color: Color.brandCyan.glowShadow().opacity(tabBloom),\n                                            radius: normalize(3 + 7 * tabBloom))\n", "", "P5"),
    ("M17b girişte tetik yok", MAG, "            // (MLBB lobide main-hero'n parlar).\n            triggerTabBloom()\n", "            // (MLBB lobide main-hero'n parlar).\n", "P5"),
    ("M17c sekme değişiminde tetik yok", MAG, "            )\n            triggerTabBloom()\n        }\n", "            )\n        }\n", "P5"),
    ("M17d bloom sürekli", MAG, "        withAnimation(RDLMotion.honest(RDLMotion.arrive)) { tabBloom = 0 }", "        withAnimation(RDLMotion.honest(RDLMotion.arrive).repeatForever()) { tabBloom = 0 }", "P5"),
    ("M17e sürücü silinir", MAG, "    @State private var tabBloom: CGFloat = 0\n", "    @State private var tabBloom: CGFloat = 1\n", "P5"),
    ("M17f tetik fonksiyonu yok", MAG, "    private func triggerTabBloom() {", "    private func tetikleTabBloom() {", "P5"),
    ("M18 sekme çubuğu adı değişir", MAG, "private var purchaseTabBar: some View", "private var magazaSekmeleri: some View", "V1"),
    ("M7 grafik tipi yok", GRA, "struct PriceLineChart: View {", "struct PriceLineChartEski: View {", "V1"),
]

KONTROLLER = [
    ("K1 yorumda start", GRA, "                    isLiveFollowing = true\n",
     "                    isLiveFollowing = true\n                    // marketVM.start(symbol: symbol, interval: interval)\n"),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X310_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=300)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    for p in (KOK / "CryptoHighway").rglob("*.swift"):
        q = hedef / p.relative_to(KOK)
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, q)


def bozul(kok: Path, dosya: str, eski, yeni) -> bool:
    p = kok / dosya
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    ok, toplam = 0, len(MUTANTLAR) + len(KONTROLLER) + 1
    with tempfile.TemporaryDirectory(prefix="x310-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc, _ = kos(temiz)
        print(f"  {'✓' if rc == 0 else '✕'} K0 temiz kopya yeşil (rc={rc})", flush=True)
        ok += rc == 0
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc, out = kos(d)
            istenen = 2 if beklenen == "V1" else 1
            isaret = ("⚪ " if beklenen == "V1" else "🔴 ") + beklenen
            tuttu = rc == istenen and isaret in out
            print(f"  {'✓' if tuttu else '✕'} {ad} → {beklenen} (rc={rc}, beklenen {istenen})", flush=True)
            ok += tuttu
            shutil.rmtree(d, ignore_errors=True)
        for ad, dosya, eski, yeni in KONTROLLER:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc, _ = kos(d)
            print(f"  {'✓' if rc == 0 else '✕'} {ad} yeşil kalır (rc={rc})", flush=True)
            ok += rc == 0
            shutil.rmtree(d, ignore_errors=True)
    print(f"X310 mutasyon: {ok}/{toplam}")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
