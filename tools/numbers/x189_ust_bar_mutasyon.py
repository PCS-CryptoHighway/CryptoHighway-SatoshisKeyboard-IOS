#!/usr/bin/env python3
"""X189 ÜST BAR TEK KAYNAK — mutasyon koşusu (2026-11-13) · tools/numbers/x189_ust_bar_guard.py

`CryptoHighway`nin GEÇİCİ kopyası (görsel/dize varlıkları hariç) bozulur; nöbet `SK_X189_KOK=<kopya>` ile koşar ve
beklenen yasayla KIRMIZI olmalı. KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

SRV_WSS = "src/sockets/wssOnline.ts"   # K: Server'dan okunan tek dosya; geçici kopyada bozulur, Server'a YAZILMAZ
NOBET = KOK / "tools/numbers/x189_ust_bar_guard.py"
RTVM = "CryptoHighway/ViewModel/RealTimeViewModel.swift"
POZ = "CryptoHighway/ViewModel/PositionsViewModel.swift"
YAS = "CryptoHighway/ViewModel/PnlYas.swift"
BAS = "CryptoHighway/NewComponents/Activity/HeaderView.swift"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
PRO = "CryptoHighway/View/Main/Terminal/CryptoView.swift"
CUZ = "CryptoHighway/View/Main/Profile/ProfileSubViews/Wallet.swift"

MUTANTLAR = [
    ("M1 REST yenilemesi satır toplamını yeniden yayar", POZ, "                // X189 (KARAR 153 K2): REST yenilemesi üst bara satır toplamı yaymaz — başlığın tek kaynağı Server\n",
     "                // X189 (KARAR 153 K2): REST yenilemesi üst bara satır toplamı yaymaz — başlığın tek kaynağı Server\n"
     "                let totalPnl = self.openPositions.reduce(0.0) { $0 + (Double($1.pnlUsd) ?? 0) }\n"
     "                NotificationCenter.default.post(name: .uPnlUpdated, object: nil, userInfo: [\"totalPnl\": totalPnl])\n", "Y"),
    ("M2 başlık değeri uPnL'den (anlam kayar)", RTVM, "PnlYas.baslikDegeri(projected: sonEquity?.projected)",
     "PnlYas.baslikDegeri(projected: sonEquity?.unrealizedPnl)", "T"),
    ("M3 equity yayını başlığa doğrudan yazar (ikinci yazıcı)", RTVM, "                self.sonEquity = update\n",
     "                self.sonEquity = update\n                self.projectedUsd = NSDecimalNumber(decimal: update.projected).stringValue\n", "T"),
    ("M4 sıfıra düşüşte Server toplamı silinmez", RTVM,
     "                if PnlYas.equitySilinir(onceki: self.acikPozisyonSayisi, simdi: n) { self.sonEquity = nil }\n", "", "S"),
    ("M5 sıfırda her zaman siler (Activity'de başlık hep «-»)", YAS, "        onceki > 0 && simdi == 0", "        simdi == 0", "D"),
    ("M6 yokluk «0.00» sayı olur", YAS, 'projected.map { NSDecimalNumber(decimal: $0).stringValue } ?? "0"',
     'projected.map { NSDecimalNumber(decimal: $0).stringValue } ?? "0.00"', "D"),
    ("M7 başlık «\"0\" → \"-\"» kuralı kalkar", BAS, 'value: realTimeVM.projectedUsd == "0"\n                ? "-" : formatToShortNumber',
     'value: false\n                ? "-" : formatToShortNumber', "S"),
    ("M8 rulesVersion'a göre seçer", RTVM, "        let pnl = sonEquity?.unrealizedPnl ?? 0\n",
     "        let rulesVersion = sonEquity?.asOf == nil ? \"CH_13\" : \"SK_1\"\n        let pnl = rulesVersion == \"SK_1\" ? (sonEquity?.unrealizedPnl ?? 0) : 0\n", "Y"),
    ("M9 başka ekran başlığı yazar", BAS, "struct HeaderUPNL: View {\n    @EnvironmentObject var realTimeVM: RealTimeViewModel\n",
     "struct HeaderUPNL: View {\n    @EnvironmentObject var realTimeVM: RealTimeViewModel\n    func sifirla() { realTimeVM.projectedUsd = \"0\" }\n", "T"),
    ("M10 sayı sink'i başlığı yeniden yazmaz", RTVM, "                self.acikPozisyonSayisi = n\n                self.basligiYaz()\n",
     "                self.acikPozisyonSayisi = n\n", "S"),
    ("M11 uPnL satır toplamından", RTVM, "        let pnl = sonEquity?.unrealizedPnl ?? 0\n", "        let pnl = Decimal(0)\n", "T"),
    # E · X213 / KARAR 157 b — başlık toplam hücresi «EQUITY», nötr; «uPNL» yalnız PnL'de
    ("M12 başlık etiketi «uPNL»e döner (toplam ≠ PnL)", BAS, 'label: AppLocale.t("header.coin.equity"),',
     'label: AppLocale.t("header.coin.upnl"),', "E"),
    ("M13 başlık rengi kâr/zarar rengine döner", BAS,
     '                ? "-" : formatToShortNumber(realTimeVM.projectedUsd, dil: AppLocale.paraDili)\n        )\n',
     '                ? "-" : formatToShortNumber(realTimeVM.projectedUsd, dil: AppLocale.paraDili),\n'
     '            valueColor: realTimeVM.unrealizedPnl < 0 ? Color.brandRed : Color.rdlKazancCH\n        )\n', "E"),
    ("M14 TR sözü Onay dışı çevrilir", TR, '"header.coin.equity" = "EQUITY";', '"header.coin.equity" = "VARLIK";', "E"),
    ("M15 EN anahtarı kalkar", EN, '"header.coin.equity" = "EQUITY";\n', "", "E"),
    ("M16 Pro uPNL şeridi toplamı gösterir", PRO, "    private var uPnlBar: some View {\n        let pnl = realTimeVM.unrealizedPnl\n",
     "    private var uPnlBar: some View {\n        let pnl = Decimal(string: realTimeVM.projectedUsd) ?? 0\n", "E"),
    ("M17 PnL göstermeyen ekranda «uPNL» etiketi doğar", "CryptoHighway/Components/Settings/GraphicsSettingsView.swift",
     "    var body: some View {\n        ZStack {\n            DoctrineAtmosphere(worn: worn)\n",
     '    var body: some View {\n        let _ = Text("uPNL")\n        ZStack {\n            DoctrineAtmosphere(worn: worn)\n', "E"),
    # K · X214 — açık pozisyon sayısının kaynağı ekrandan bağımsız
    ("M18 positionsReady OPEN listesini yenilemez", POZ,
     "        service.positionsReadyUpdates\n            .throttle(for: .seconds(5), scheduler: DispatchQueue.main, latest: true)\n"
     "            .sink { [weak self] in\n                self?.refreshPositions(targetStatus: \"OPEN\", forceRefresh: true)\n",
     "        service.positionsReadyUpdates\n            .throttle(for: .seconds(5), scheduler: DispatchQueue.main, latest: true)\n"
     "            .sink { [weak self] in\n", "K"),
    ("M19 positionsDirty OPEN listesini yenilemez", POZ,
     "        service.positionsDirtyUpdates\n            .throttle(for: .seconds(5), scheduler: DispatchQueue.main, latest: true)\n"
     "            .sink { [weak self] in\n                self?.refreshPositions(targetStatus: \"OPEN\", forceRefresh: true)\n",
     "        service.positionsDirtyUpdates\n            .throttle(for: .seconds(5), scheduler: DispatchQueue.main, latest: true)\n"
     "            .sink { [weak self] in\n", "K"),
    ("M20 iOS positionsReady karesini yutar", "CryptoHighway/Service/RealTime/RealTimeService.swift",
     '            case "positionsReady":\n                positionsReadyUpdates.send()\n', '            case "positionsReady":\n                break\n', "K"),
    ("M21 Server bağlantıyı activeMissions'sız başlatır", "srv:" + SRV_WSS,
     "new Set(['pcs', 'activeMissions', 'presence'])", "new Set(['pcs', 'presence'])", "K"),
    ("M22 Server abonelikte positionsReady yollamaz", "srv:" + SRV_WSS,
     "sendToClient(userId, { type: 'positionsReady' });", "/* positionsReady yok */", "K"),
    # X403 · Onay 294 3.a: paylaşılan «hepsini kapat» sayfası uPNL'i çağırandan alır
    ("M23 Pro paylaşılan sayfaya toplamı geçirir", "CryptoHighway/View/Main/Terminal/CryptoView.swift",
     "            pnl: realTimeVM.unrealizedPnl,\n", "            pnl: realTimeVM.projectedUsd,\n", "E"),
    ("M24 Piyasa paylaşılan sayfaya sabit geçirir", "CryptoHighway/View/Main/Market/PiyasaKapatTuslari.swift",
     "                pnl: ozet.pnl,\n                pnlBilinen: ozet.bilinen,\n                pnlAn: ozet.an,\n                onayMetni: AppLocale.t(\"etiket.realizeAllConfirm\"),",
     "                pnl: 0,\n                pnlBilinen: ozet.bilinen,\n                pnlAn: ozet.an,\n                onayMetni: AppLocale.t(\"etiket.realizeAllConfirm\"),", "E"),
    ("M25 Piyasa yön uPNL'i satırdan okumaz", "CryptoHighway/View/Main/Market/PiyasaKapatTuslari.swift",
     "            guard let d = Double(p.pnlUsd) else { return (0, false, nil) }\n", "            let d = 0.0\n", "E"),
    ("KONTROL yorum satırı", RTVM, "    private func basligiYaz() {\n", "    private func basligiYaz() {\n        // kontrol\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = {k: v for k, v in os.environ.items() if k != "SK_SUNUCU_WORKTREE"}
    env.update(SK_X189_KOK=str(kok), CHW_SERVER=str(kok / "Server"))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=900)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x189-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf"))   # X213: E `Localizable.strings` okur
        (kopya / "Server" / SRV_WSS).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(ortak_kok("ev") / SRV_WSS, kopya / "Server" / SRV_WSS)
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / "Server" / dosya[4:] if dosya.startswith("srv:") else kopya / dosya
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                print(f"🔴 {ad}: çapa {asil.count(eski)} (1 olmalı)")
                continue
            p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
            try:
                k, c = kos(kopya)
            finally:
                p.write_text(asil, encoding="utf-8")
            ok = (k == 0) if beklenen is None else (k == 1 and f"✕ {beklenen} ·" in c)
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad:<52} exit={k} (beklenen {'0' if beklenen is None else '1 · ' + beklenen})")
            if not ok:
                print("      " + c.replace("\n", "\n      ")[:600])
    print(f"\n{'✅' if tamam == len(MUTANTLAR) else '🔴'} x189_ust_bar mutasyon {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
