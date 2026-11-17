#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — X165 nöbeti gerçekten görüyor mu

Her mutant bir kuralı bozar ya da ESKİ hâli (1731cd52: çözücü `pnl` ister, yaş yok) ya da yasaklı hâli (`applyPnL` toplam yayar) geri
getirir; `x165_pnl_yas_guard` onunla ölmek zorundadır (çıkış 1). Davranış mutantı DERLENMELİ. Dosyaların GEÇİCİ kopyası
bozulur, nöbet `SK_X165_KOK=<kopya>` ile koşar. Depoya YAZILMAZ. (Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x165_pnl_yas_guard.py"
YAS = "CryptoHighway/ViewModel/PnlYas.swift"
TAZ = "CryptoHighway/SK/Cekirdek/SKTerminalTazelik.swift"
RTS = "CryptoHighway/Service/RealTime/RealTimeService.swift"
POZ = "CryptoHighway/ViewModel/PositionsViewModel.swift"
MOD = "CryptoHighway/Model/Position.swift"
RTVM = "CryptoHighway/ViewModel/RealTimeViewModel.swift"
KAT = "CryptoHighway/Components/Common/SKPnlYasi.swift"
KART = "CryptoHighway/Components/CryptoMarket/Positions/PositionsCard.swift"
CEK = "CryptoHighway/Components/Common/PositionsListCore.swift"
PRO = "CryptoHighway/View/Main/Terminal/CryptoView.swift"
WAL = "CryptoHighway/View/Main/Profile/ProfileSubViews/Wallet.swift"
BAS = "CryptoHighway/NewComponents/Activity/HeaderView.swift"
KOO = "CryptoHighway/Coordinators/AppCoordinator.swift"
SAYFA = "CryptoHighway/View/Main/Terminal/SKKapatOnaySayfasi.swift"   # X403 · Onay 294 3.a
PIY = "CryptoHighway/View/Main/Market/PiyasaKapatTuslari.swift"
DOSYALAR = (YAS, TAZ, RTS, POZ, MOD, RTVM, KAT, KART, CEK, PRO, WAL, BAS, KOO, SAYFA, PIY)

MUTANTLAR = [
    # ── D (derlenir) ──
    ("M1 eşik ters", YAS, "guard SKTerminalTazelik.bayat(yasMs: yasMs) else { return .taze }",
     "guard !SKTerminalTazelik.bayat(yasMs: yasMs) else { return .taze }"),
    ("M2 hiç soluk değil", YAS, "        return .soluk(saniye: yasMs / 1000)\n", "        return .taze\n"),
    ("M3 an yok → taze", YAS, "guard let an, an.isFinite else { return .yasYok }", "guard let an, an.isFinite else { return .taze }"),
    ("M4 kesirsiz ISO okunmaz", YAS, "kesirli.date(from: iso) ?? tam.date(from: iso)", "kesirli.date(from: iso)"),
    ("M6 yaş yukarı yuvarlanır", YAS, "return .soluk(saniye: yasMs / 1000)", "return .soluk(saniye: (yasMs + 999) / 1000)"),
    ("M7 eşik 6 sn", YAS, "let yasMs = Int(((simdi - an) * 1000).rounded())", "let yasMs = Int(((simdi - an) * 1000).rounded()) - 1000"),
    ("M7b taze iken saniyelik uyanış", YAS, "if simdi < esik { return esik }", "if simdi < esik { return simdi + 1 }"),
    ("M7c an yokken uyanış", YAS, "        guard let an, an.isFinite else { return nil }\n        let esik",
     "        guard let an, an.isFinite else { return simdi + 1 }\n        let esik"),
    # ── R ──
    ("M8 eski hâl: çözücü `pnl` ister", RTS, "    let pcs: String\n    let asOf: String?\n    let rulesVersion: String?\n",
     "    let pnl: String\n    let asOf: String?\n    let rulesVersion: String?\n"),
    ("M9 pnlUpdate asOf düşer", RTS, ",\n                        asOf: env.payload.asOf\n", "\n"),
    ("M10b kapı yok: etiketsiz CH_13 karesi de satıra", RTS, '), env.payload.rulesVersion == "SK_1" {', ') {'),
    ("M10c kapı ters: yalnız CH_13", RTS, 'env.payload.rulesVersion == "SK_1" {', 'env.payload.rulesVersion != "SK_1" {'),
    ("M10 equity asOf düşer", RTS, ",\n            asOf: asOf\n        )", "\n        )"),
    # ── P ──
    ("M11 applyPnL yaş yazmaz", POZ, "            p.pnlAsOf = update.asOf\n", ""),
    ("M12 setPositions yaşı seçmez", POZ,
     "p.pnlAsOf = CanliOncelik.secim(yanit: pos.pnlAsOf, canli: c.map { $0.asOf }, canliAn: c?.an, simdi: simdi)",
     "p.pnlAsOf = pos.pnlAsOf"),
    ("M13 applyPnL yeniden toplam yayar", POZ,
     "            canliPnl[update.positionId] = (pnlString, Date().timeIntervalSince1970, update.asOf)\n",
     "            canliPnl[update.positionId] = (pnlString, Date().timeIntervalSince1970, update.asOf)\n"
     "            let totalPnl = openPositions.reduce(0.0) { $0 + (Double($1.pnlUsd) ?? 0) }\n"
     "            NotificationCenter.default.post(name: .uPnlUpdated, object: nil, userInfo: [\"totalPnl\": totalPnl])\n"),
    # X189: REST yolu istemci toplamı yaymaz (yayın kalktı) — mutant geri getirir.
    ("M14 REST yolu yeniden toplam yayar", POZ, "                // X189 (KARAR 153 K2): REST yenilemesi üst bara satır toplamı yaymaz — başlığın tek kaynağı Server\n",
     "                // X189 (KARAR 153 K2): REST yenilemesi üst bara satır toplamı yaymaz — başlığın tek kaynağı Server\n"
     "                NotificationCenter.default.post(name: .uPnlUpdated, object: nil, userInfo: [\"totalPnl\": 0.0])\n"),
    # ── U ── («equity yazar, REST siler», KARAR 153 Ek 2 ii · B1)
    # X189: başlığın tek yazıcısı `basligiYaz()` (equity + sayı ona gider; REST sink'i yok).
    ("M16 equity yaşı yazmaz", RTVM, 'let an = PnlYas.baslikAni(equityAn: PnlYas.an(sonEquity?.asOf), acikPozisyon: n)', "let an: TimeInterval? = nil"),
    ("M17 rulesVersion'a göre seçer", RTVM, 'let an = PnlYas.baslikAni(equityAn: PnlYas.an(sonEquity?.asOf), acikPozisyon: n)',
     'let rulesVersion = sonEquity?.asOf == nil ? "CH_13" : "SK_1"; let an = rulesVersion == "SK_1" ? PnlYas.an(sonEquity?.asOf) : nil'),
    ("M18 ikinci yazıcı yaş yazar", RTVM, "                self.acikPozisyonSayisi = n\n",
     "                self.acikPozisyonSayisi = n\n                self.unrealizedPnlAn = Date().timeIntervalSince1970\n"),
    ("M18b equity yayını başlığa gitmez", RTVM, "                self.sonEquity = update\n                self.basligiYaz()\n", "                self.sonEquity = update\n"),
    ("M18c açık pozisyonu yok sayar", RTVM, "PnlYas.an(sonEquity?.asOf), acikPozisyon: n)", "PnlYas.an(sonEquity?.asOf), acikPozisyon: 1)"),
    ("M18d sayı değişince başlık yazılmaz (0'da an kalır)", RTVM, "                self.acikPozisyonSayisi = n\n                self.basligiYaz()\n",
     "                self.acikPozisyonSayisi = n\n"),
    ("M18e pozisyon sayısı bağlanmaz", KOO, '        realTimeVM.baglaAcikPozisyonlar(positionsVM.$openPositions.map(\\.count).eraseToAnyPublisher())\n', ""),
    ("M18f 0 pozisyonda da yaş (D)", YAS, "acikPozisyon > 0 ? equityAn : nil", "acikPozisyon >= 0 ? equityAn : nil"),
    ("M18g başlık anı sayıyı yok sayar (D)", YAS, "acikPozisyon > 0 ? equityAn : nil", "equityAn"),
    # ── G ──
    ("M19 kanon dışı soluk oran", KAT, ".opacity(hal.solukMu ? PnlYas.solukGorunurluk : 1)", ".opacity(hal.solukMu ? 0.3 : 1)"),
    ("M20 yaş satırı başka söz", KAT, '"sk.terminal.sonGorulenKisa", saniye', '"sk.terminal.sonGorulen", saniye'),
    ("M21 kanon dışı geçiş", KAT, ".animation(RDLMotion.honest(RDLMotion.state), value: hal.solukMu)",
     ".animation(.default, value: hal.solukMu)"),
    ("M21b sabit 1 sn kadans geri", KAT, "TimelineView(PnlYasTakvimi(an: an))", "TimelineView(.periodic(from: .now, by: 1))"),
    ("M21c düşük frekans seyrekleşmez", KAT, "sonraki = max(s, simdi.timeIntervalSince1970 + CountdownCadence.coarse)", "sonraki = s"),
    ("M22 kart katmansız", KART, "                    .skPnlYasi(an: PnlYas.an(pnlAsOf))\n", ""),
    ("M23 çekirdek anı vermez", CEK, "                    pnlAsOf: position.pnlAsOf,\n", ""),
    ("M24 Pro realize sayfası katmansız", "CryptoHighway/View/Main/Terminal/SKKapatOnaySayfasi.swift", "                        .skPnlYasi(an: pnlAn, hiza: .trailing)\n", ""),
    ("M24c Piyasa Tümünü sayfasına ansız uPnL", PIY, "                pnlAn: ozet.an,\n                onayMetni: AppLocale.t(\"etiket.realizeAllConfirm\"),", "                pnlAn: nil,\n                onayMetni: AppLocale.t(\"etiket.realizeAllConfirm\"),"),
    ("M24d Piyasa yön anı en yeni", PIY, "return (Decimal(toplam), true, anlar.min())", "return (Decimal(toplam), true, anlar.max())"),
    ("M24b Pro sayfaya ansız uPnL", PRO, "            pnlAn: realTimeVM.unrealizedPnlAn,\n", "            pnlAn: nil,\n"),
    ("M25 Wallet kartı katmansız", WAL, "                        .skPnlYasi(an: realTimeVM.unrealizedPnlAn)\n", ""),
    ("M26 başlık katmansız", BAS, "        .skPnlYasi(an: realTimeVM.unrealizedPnlAn, hiza: .center)\n", ""),
    ("M27 model alanı yok", MOD, "    var pnlAsOf: String? = nil\n", ""),
]


def kos(td: Path) -> tuple[int, str]:
    env = {**os.environ, "SK_X165_KOK": str(td)}
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env)
    return r.returncode, r.stdout


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        for rel in DOSYALAR:
            (td / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / rel, td / rel)
        r, _ = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, dosya, eski, yeni in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                print(f"🔴 {ad}: ÇAPA {asil.count(eski)} (1 olmalı)")
                kotu += 1
                continue
            try:
                p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
                r, cikti = kos(td)
            finally:
                p.write_text(asil, encoding="utf-8")
            if "probe derlenmedi" in cikti:
                print(f"🔴 {ad}: mutant DERLENMEDİ (ölü sayılmaz)")
                kotu += 1
                continue
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
