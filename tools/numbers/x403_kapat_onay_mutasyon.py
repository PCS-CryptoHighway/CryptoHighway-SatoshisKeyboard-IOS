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
LEN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
LTR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
SEN = "CryptoHighway/Localization/en.lproj/Localizable.stringsdict"
STR = "CryptoHighway/Localization/tr.lproj/Localizable.stringsdict"
EC = "tools/i18n/en_cogul_guard.py"
TUS = "CryptoHighway/View/Main/Market/PiyasaKapatTuslari.swift"
DOSYALAR = [SF, PRO, PI, PVM, TUS, LEN, LTR, SEN, STR, EC]

MUTANTLAR = [
    # P1
    ("M1 Pro başlığı kendi çizer", PRO, "    private var realizeSheet: some View {\n",
     "    private var realizeSheet: some View {\n        _ = Text(AppLocale.t(\"pro.closeAll.heldTitle\"))\n", "P1"),
    ("M2 Pro başka başlık", PRO, 'baslik: AppLocale.t("terminal.realizeAll"),', 'baslik: AppLocale.t("market.close.all"),', "P1"),
    ("M3 Pro uPnL bilinen sabit", PRO, "pnlBilinen: realTimeVM.unrealizedPnlBilinen,", "pnlBilinen: true,", "P1"),
    ("M4 Pro sayısı süzülür", PRO, "        let count = positionsVM.openPositions.count\n\n        return SKKapatOnaySayfasi(",
     "        let count = positionsVM.openPositions.filter { $0.signalLocked != true }.count\n\n        return SKKapatOnaySayfasi(", "P1"),
    ("M5 ortak sunum large", SF, "            .presentationDetents([.medium])", "            .presentationDetents([.large])", "P1"),
    ("M5b Pro ortak sunumsuz", PRO, "                        .skKapatSayfaSunumu()", "                        .presentationDetents([.medium])", "P1"),
    ("M6 hata bandı düşer", SF, 'Text(AppLocale.t("pro.closeAll.heldTitle"))', 'Text(AppLocale.t("pro.closeAll.heldBody"))', "P1"),
    ("M7 yaş kapısı düşer", SF, ".skPnlYasi(an: pnlAn, hiza: .trailing)", ".skPnlYasi(an: nil, hiza: .trailing)", "P1"),
    # P2
    ("M8 Tümünü doğrudan kapatır", TUS, "                } else {\n                    kapatOnayi = .tumu\n                }",
     "                } else {\n                    kapat(nil) { }\n                }", "P2"),
    ("M9 tuşta kapatma çağrısı", TUS, "                    kapatOnayi = .tumu\n",
     "                    kapatOnayi = .tumu\n                    positionsVM.closeAllPositions { }\n", "P2"),
    ("M10 sayfa başarıda kapanmaz", PI, "                    positionsVM.closeAllPositions {\n                        bitti()\n",
     "                    positionsVM.closeAllPositions {\n", "P2"),
    ("M11 onay eylemi boş", TUS, "            ) {\n                kapat(nil) { kapatOnayi = nil }\n            }", "            ) {\n            }", "P2"),
    # #516: d26fdc308 (X416) tuşlar `kapatTuslari` özelliğine çıktı, girinti 8 boşluğa indi — aynı çağrı.
    ("M11b Piyasa eski tuşlara döner", PI, "        PiyasaKapatTuslari { yon, bitti in kapat(direction: yon, bitti: bitti) }\n",
     "        closeButton(direction: nil, text: AppLocale.t(\"market.close.all\"))\n", "P2"),
    # P3
    ("M12 Tümünü uPnL hesap toplamına döner", TUS, "                pnl: ozet.pnl,\n                pnlBilinen: ozet.bilinen,\n                pnlAn: ozet.an,\n                onayMetni: AppLocale.t(\"etiket.realizeAllConfirm\"),",
     "                pnl: realTimeVM.unrealizedPnl,\n                pnlBilinen: ozet.bilinen,\n                pnlAn: ozet.an,\n                onayMetni: AppLocale.t(\"etiket.realizeAllConfirm\"),", "P4"),
    ("M12b Tümünü kümesiz özet", TUS, "            let kume = kapanacaklar(nil)\n            let ozet = Self.yonPnl(kume)\n",
     "            let kume = kapanacaklar(nil)\n            let ozet = Self.yonPnl(positionsVM.openPositions)\n", "P4"),
    ("M13 Piyasa onay sözü", TUS, 'onayMetni: AppLocale.t("etiket.realizeAllConfirm"),', 'onayMetni: AppLocale.t("common.ok"),', "P3"),
    ("M14 Piyasa hata temizlenmez", TUS, "                // emsal `CryptoView` realize sayfası: hüküm bandı sayfa kapanınca temizlenir.\n                positionsVM.closeAllPositionsError = nil\n",
     "                // emsal\n", "P3"),
    ("M15 Piyasa ortak sunumsuz", TUS, "            kapatOnaySayfasi(onay)\n                .skKapatSayfaSunumu()",
     "            kapatOnaySayfasi(onay)\n                .presentationDetents([.large])", "P3"),
    # #516: bd937567f (X414) şerit `HStack(spacing: 0)` oldu — aynı tuş şeridine ikinci yuva.
    ("M15b ikinci yuva", TUS, "        HStack(spacing: 0) {\n            closeButton(direction: .short",
     "        HStack(spacing: 0) {\n            EmptyView().sheet(isPresented: .constant(false)) { EmptyView() }\n            closeButton(direction: .short", "P3"),
    # P4
    ("M16 kilitli satır sayılır", TUS, "            p.signalLocked != true\n                && ", "            true\n                && ", "P4"),
    ("M17 eksik liste sayılır", TUS, "        guard !positionsVM.canLoadMoreOpen else { return nil }\n", "", "P4"),
    ("M18 sayı ham liste", TUS, "                sayi: kume?.count,\n                govde: kume.map { AppLocale.plural(\"positions.closeAll.body\"",
     "                sayi: positionsVM.openPositions.count,\n                govde: kume.map { AppLocale.plural(\"positions.closeAll.body\"", "P4"),
    ("M19 bilinmeyen sayıda onay açık", SF, ".disabled(isClosingAll || !sayimReady)", ".disabled(isClosingAll)", "P4"),
    ("M20 yayın yok", PVM, "@Published private(set) var canLoadMoreOpen = true", "private var canLoadMoreOpen = true", "P4"),
    ("M21 kalan sayfa yüklenmez", TUS, "                .onAppear { tumListeyiYukle() }\n", "", "P4"),
    ("M22 yeni sayfada devam etmez", TUS, "                .onChange(of: positionsVM.openPositions.count) { tumListeyiYukle() }\n", "", "P4"),
    ("M23 bilinmeyen sayı 0", SF, '?? "—")', '?? "0")', "P4"),
    # P5
    ("M24 Short tuşu Tümünü olur", TUS, 'closeButton(direction: .short, text: AppLocale.t("market.close.short"))',
     'closeButton(direction: nil, text: AppLocale.t("market.close.short"))', "P5"),
    ("M25 kapalı hâl değişir", TUS, ".opacity(yondekiler(direction).isEmpty ? 0.2 : 1.0)", ".opacity(1.0)", "P5"),
    ("M25b boş yön açık", TUS, "        return kapanacaklar(direction) ?? []", "        return positionsVM.openPositions", "P5"),
    ("M25c 0 pozisyonla onay", SF, "private var sayimReady: Bool { (sayi ?? 0) > 0 }", "private var sayimReady: Bool { sayi != nil }", "P5"),
    ("M25d Tümünü kapısı değişir", TUS, "        guard let direction else { return positionsVM.openPositions }",
     "        guard let direction else { return kapanacaklar(nil) ?? [] }", "P5"),
    # P6 · yön sayfası (Onay 295 U4)
    ("M28 Short doğrudan kapatır", TUS, "                if let direction {\n                    kapatOnayi = .yon(direction)",
     "                if let direction {\n                    kapat(direction) { }", "P6"),
    ("M29 yön sayfası Pro başlığı", TUS, 'baslik: d.isShort ? AppLocale.t("market.closeSide.title.short") : AppLocale.t("market.closeSide.title.long"),',
     'baslik: AppLocale.t("terminal.realizeAll"),', "P6"),
    ("M30 yön sayısı süzgeçsiz", TUS, "            let kume = kapanacaklar(d)\n", "            let kume = kapanacaklar(nil)\n", "P6"),
    ("M31 yön eylemi Tümünü kapatır", TUS, "                kapat(d) { kapatOnayi = nil }", "                kapat(nil) { kapatOnayi = nil }", "P6"),
    ("M32 yön başarıda sayfa açık kalır", PI, "                    positionsVM.closeAllPositions(side: side) {\n                        bitti()\n",
     "                    positionsVM.closeAllPositions(side: side) {\n", "P6"),
    ("M33 ilerleme sözü Pro'dan", TUS, 'suruyorMetni: AppLocale.t("market.closeSide.closing"),', 'suruyorMetni: AppLocale.t("etiket.realizing"),', "P6"),
    # P7 · yön uPnL kapıları (Ş3)
    ("M34 okunamayan satır atlanır", TUS, "            guard let d = Double(p.pnlUsd) else { return (0, false, nil) }\n            toplam += d",
     "            toplam += Double(p.pnlUsd) ?? 0", "P7"),
    ("M35 bilinmeyen liste 0", TUS, "        guard let kume else { return (0, false, nil) }", "        guard let kume else { return (0, true, nil) }", "P7"),
    ("M36 an en yeni", TUS, "return (Decimal(toplam), true, anlar.min())", "return (Decimal(toplam), true, anlar.max())", "P7"),
    # P8 · baytlar
    ("M37 EN başlık baytı", LEN, '"market.closeSide.title.short" = "Close Short Positions";', '"market.closeSide.title.short" = "Close Shorts";', "P8"),
    ("M38 TR onay baytı", LTR, '"market.closeSide.confirm.long" = "Evet, Long Kapat";', '"market.closeSide.confirm.long" = "Evet, Long kapat";', "P8"),
    ("M39 TR ilerleme üç nokta", LTR, '"market.closeSide.closing" = "Kapatılıyor…";', '"market.closeSide.closing" = "Kapatılıyor...";', "P8"),
    ("M40 TR one tümünü taşır", STR, "<string>%d short pozisyonunu güncel fiyatlardan kapatır. Sanal $ bakiyesi güncellenir.</string>",
     "<string>%d short pozisyonun tümünü güncel fiyatlardan kapatır. Sanal $ bakiyesi güncellenir.</string>", "P8"),
    ("M41 EN other baytı", SEN, "<string>all %d long positions</string>", "<string>all %d long position</string>", "P8"),
    ("M42 Ş4 istisnası yok", EC, '    ("Localizable", "market.closeSide.body.long", "p"): "count=1 «tümünü» taşımaz (KARAR 114 b · Onay 295)",\n', "", "P8"),
    # V1
    ("M26 paylaşılan sayfa yok", SF, None, None, "V1"),
    ("M27 tuş tipi yok", TUS, None, None, "V1"),
]

KONTROLLER = [
    ("K1 yorumda doğrudan kapatma", TUS, "    // KAPAT-ONAY:SON\n", "    // eski: positionsVM.closeAllPositions { handleCloseAllButton() }\n    // KAPAT-ONAY:SON\n"),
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
