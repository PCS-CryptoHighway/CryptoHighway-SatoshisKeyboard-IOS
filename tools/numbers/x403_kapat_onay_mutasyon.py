#!/usr/bin/env python3
"""X403 KAPATMA ONAYI — mutasyon koşusu (2026-11-17) · tools/numbers/x403_kapat_onay_guard.py

Dört dosyanın GEÇİCİ kopyası bozulur; nöbet `SK_X403K_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI (V1 için
ÖLÇÜLEMEDİ) olmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ. Karne: `x403_kapat_onay_karnesi.txt`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x403_kapat_onay_guard.py"
NOBET_ADI = "x403_kapat_onay"
KARNE = "x403_kapat_onay_karnesi.txt"
SF = "CryptoHighway/View/Main/Terminal/SKKapatOnaySayfasi.swift"
PRO = "CryptoHighway/View/Main/Terminal/CryptoView.swift"
PI = "CryptoHighway/View/Main/Market/Market.swift"
PVM = "CryptoHighway/ViewModel/PositionsViewModel.swift"
DOSYALAR = [SF, PRO, PI, PVM]

MUTANTLAR = [
    # P1
    ("M1 Pro başlığı kendi çizer", PRO, "    private var realizeSheet: some View {\n",
     "    private var realizeSheet: some View {\n        _ = Text(AppLocale.t(\"pro.closeAll.heldTitle\"))\n", "P1"),
    ("M2 Pro başka başlık", PRO, 'baslik: AppLocale.t("terminal.realizeAll"),', 'baslik: AppLocale.t("market.close.all"),', "P1"),
    ("M3 Pro uPnL bilinen sabit", PRO, "pnlBilinen: realTimeVM.unrealizedPnlBilinen,", "pnlBilinen: true,", "P1"),
    ("M4 Pro sayısı süzülür", PRO, "        let count = positionsVM.openPositions.count\n\n        return SKKapatOnaySayfasi(",
     "        let count = positionsVM.openPositions.filter { $0.signalLocked != true }.count\n\n        return SKKapatOnaySayfasi(", "P1"),
    ("M5 Pro sunumu large", PRO, "                    realizeSheet\n                        .presentationDetents([.medium])",
     "                    realizeSheet\n                        .presentationDetents([.large])", "P1"),
    ("M6 hata bandı düşer", SF, 'Text(AppLocale.t("pro.closeAll.heldTitle"))', 'Text(AppLocale.t("pro.closeAll.heldBody"))', "P1"),
    ("M7 yaş kapısı düşer", SF, ".skPnlYasi(an: pnlAn, hiza: .trailing)", ".skPnlYasi(an: nil, hiza: .trailing)", "P1"),
    # P2
    ("M8 Tümünü doğrudan kapatır", PI, "                if direction == nil {\n                    kapatOnayi = .tumu\n                } else {",
     "                if direction == nil {\n                    kapat(direction: nil)\n                } else {", "P2"),
    ("M9 tuşta kapatma çağrısı", PI, "                    kapatOnayi = .tumu\n",
     "                    kapatOnayi = .tumu\n                    positionsVM.closeAllPositions { }\n", "P2"),
    ("M10 sayfa başarıda kapanmaz", PI, "                    positionsVM.closeAllPositions {\n                        kapatOnayi = nil\n",
     "                    positionsVM.closeAllPositions {\n", "P2"),
    ("M11 onay eylemi boş", PI, "            ) {\n                kapat(direction: nil)\n            }", "            ) {\n            }", "P2"),
    # P3
    ("M12 Piyasa başka uPnL", PI, "                pnl: realTimeVM.unrealizedPnl,\n                pnlBilinen: realTimeVM.unrealizedPnlBilinen,",
     "                pnl: 0,\n                pnlBilinen: realTimeVM.unrealizedPnlBilinen,", "P3"),
    ("M13 Piyasa onay sözü", PI, 'onayMetni: AppLocale.t("etiket.realizeAllConfirm"),\n                suruyorMetni: AppLocale.t("etiket.realizing"),\n                kapaniyor: positionsVM.isClosingAllPositions,\n                hataVar: positionsVM.closeAllPositionsError != nil\n            ) {\n                kapat(direction: nil)',
     'onayMetni: AppLocale.t("common.ok"),\n                suruyorMetni: AppLocale.t("etiket.realizing"),\n                kapaniyor: positionsVM.isClosingAllPositions,\n                hataVar: positionsVM.closeAllPositionsError != nil\n            ) {\n                kapat(direction: nil)', "P3"),
    ("M14 Piyasa hata temizlenmez", PI, "                    // emsal `CryptoView` realize sayfası: hüküm bandı sayfa kapanınca temizlenir.\n                    positionsVM.closeAllPositionsError = nil\n",
     "                    // emsal\n", "P3"),
    ("M15 Piyasa sunumu large", PI, "                kapatOnaySayfasi(onay)\n                    .presentationDetents([.medium])",
     "                kapatOnaySayfasi(onay)\n                    .presentationDetents([.large])", "P3"),
    # P4
    ("M16 kilitli satır sayılır", PI, "            p.signalLocked != true\n                && ", "            true\n                && ", "P4"),
    ("M17 eksik liste sayılır", PI, "        guard !positionsVM.canLoadMoreOpen else { return nil }\n", "", "P4"),
    ("M18 sayı ham liste", PI, "                sayi: kume?.count,", "                sayi: positionsVM.openPositions.count,", "P4"),
    ("M19 bilinmeyen sayıda onay açık", SF, ".disabled(kapaniyor || sayi == nil)", ".disabled(kapaniyor)", "P4"),
    ("M20 yayın yok", PVM, "@Published private(set) var canLoadMoreOpen = true", "private var canLoadMoreOpen = true", "P4"),
    ("M21 kalan sayfa yüklenmez", PI, "                    .onAppear { tumListeyiYukle() }\n", "", "P4"),
    ("M22 yeni sayfada devam etmez", PI, "                    .onChange(of: positionsVM.openPositions.count) { tumListeyiYukle() }\n", "", "P4"),
    ("M23 bilinmeyen sayı 0", SF, '?? "—")', '?? "0")', "P4"),
    # P5
    ("M24 Short tuşu onaya", PI, 'closeButton(direction: .short, text: AppLocale.t("market.close.short"))',
     'closeButton(direction: nil, text: AppLocale.t("market.close.short"))', "P5"),
    ("M25 kapalı hâl değişir", PI, ".opacity(positionsVM.openPositions.isEmpty ? 0.2 : 1.0)", ".opacity(1.0)", "P5"),
    # V1
    ("M26 paylaşılan sayfa yok", SF, None, None, "V1"),
    ("M27 kapanacaklar adı değişir", PI, "private func kapanacaklar(_ direction: TradeDirection?) -> [Position]? {",
     "private func kume(_ direction: TradeDirection?) -> [Position]? {", "V1"),
]

KONTROLLER = [
    ("K1 yorumda doğrudan kapatma", PI, "    // KAPAT-ONAY:SON\n", "    // eski: positionsVM.closeAllPositions { handleCloseAllButton() }\n    // KAPAT-ONAY:SON\n"),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X403K_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=300)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    for d in DOSYALAR:
        q = hedef / d
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / d, q)


def bozul(kok: Path, dosya: str, eski, yeni) -> bool:
    p = kok / dosya
    if eski is None:
        p.unlink()
        return True
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    ok, toplam = 0, len(MUTANTLAR) + len(KONTROLLER) + 1
    satirlar = []

    def yaz(s: str) -> None:
        print(s, flush=True)
        satirlar.append(s)

    with tempfile.TemporaryDirectory(prefix="x403k-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc, _ = kos(temiz)
        yaz(f"  {'✓' if rc == 0 else '✕'} K0 temiz kopya yeşil (rc={rc})")
        ok += rc == 0
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                yaz(f"  ✕ {ad}: çapa bulunamadı")
                shutil.rmtree(d, ignore_errors=True)
                continue
            rc, out = kos(d)
            istenen = 2 if beklenen == "V1" else 1
            isaret = ("⚪ " if beklenen == "V1" else "🔴 ") + beklenen
            tuttu = rc == istenen and isaret in out
            yaz(f"  {'✓' if tuttu else '✕'} {ad} → {beklenen} (rc={rc}, beklenen {istenen})")
            ok += tuttu
            shutil.rmtree(d, ignore_errors=True)
        for ad, dosya, eski, yeni in KONTROLLER:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                yaz(f"  ✕ {ad}: çapa bulunamadı")
                shutil.rmtree(d, ignore_errors=True)
                continue
            rc, _ = kos(d)
            yaz(f"  {'✓' if rc == 0 else '✕'} {ad} yeşil kalır (rc={rc})")
            ok += rc == 0
            shutil.rmtree(d, ignore_errors=True)
    yaz(f"{NOBET_ADI} mutasyon: {ok}/{toplam}")
    (KOK / "tools/numbers" / KARNE).write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
