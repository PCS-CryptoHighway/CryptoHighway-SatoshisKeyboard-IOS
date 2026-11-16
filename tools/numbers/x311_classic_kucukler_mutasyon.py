#!/usr/bin/env python3
"""X311 CLASSIC KÜÇÜKLER — mutasyon koşusu (2026-11-15) · tools/numbers/x311_classic_kucukler_guard.py

`CryptoHighway` Swift + `.strings` dosyalarının GEÇİCİ kopyası bozulur; nöbet `SK_X311_KOK=<kopya>` ile koşar ve
beklenen yasayla KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı — çıktıda o yasa 🔴/⚪ basılmalı. KONTROL'ler yeşil kalır.
Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x311_classic_kucukler_guard.py"
KRT = "CryptoHighway/Components/LFAGame/LFAPairSelectCard.swift"
PRO = "CryptoHighway/View/Main/Terminal/CryptoView.swift"
ESY = "CryptoHighway/Components/Inventory/InventoryPageItem.swift"
TCR = "CryptoHighway/Components/Silkroad/OpenMerchant.swift"

MUTANTLAR = [
    # G19
    ("M1 zemin her an (dinlenmede de)", KRT,
     "                        if yapisikMi {\n                            DoctrineBarTint()\n                                .frame(height: max(0, olcu.kartAlt))\n                        }",
     "                        DoctrineBarTint()\n                                .frame(height: max(0, olcu.kartAlt))", "G19"),
    ("M2 zemin yok (eski hâl)", KRT,
     "                    .background(alignment: .bottom) {\n                        if yapisikMi {\n                            DoctrineBarTint()\n                                .frame(height: max(0, olcu.kartAlt))\n                        }\n                    }\n",
     "", "G19"),
    ("M3 yeni renk uydurulur", KRT, "                            DoctrineBarTint()\n", "                            Color.black\n", "G19"),
    ("M4 yapışıklık ters", KRT, "        icerikUst < kartAlt - 1\n", "        icerikUst > kartAlt - 1\n", "G19"),
    ("M5 içerik işareti yok", KRT,
     "                Color.clear.frame(height: 0)\n                    .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { olcu.icerikUst = $0; durumuTazele() }\n",
     "", "G19"),
    ("M6 kart alt kenarı ölçülmez", KRT,
     "                    .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { olcu.kartAlt = $0; durumuTazele() }\n",
     "", "G19"),
    ("M7 işaret içerikten sonra", KRT,
     "                Color.clear.frame(height: 0)\n                    .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { olcu.icerikUst = $0; durumuTazele() }\n                icerik()\n",
     "                icerik()\n                Color.clear.frame(height: 0)\n                    .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { olcu.icerikUst = $0; durumuTazele() }\n",
     "G19"),
    ("M7b her karede @State (b04de9cc hâli)", KRT, "        if y != yapisikMi { yapisikMi = y }\n", "        yapisikMi = y\n", "G19"),
    ("M7c ölçü @State'te", KRT, "action: { olcu.kartAlt = $0; durumuTazele() }", "action: { olcu.kartAlt = $0; yapisikMi = olcu.icerikUst < $0 - 1 }", "G19"),
    ("M7d kutu gözlenen tip", KRT, "final class LFAYapiskanOlcu {", "final class LFAYapiskanOlcu: ObservableObject {", "G19"),
    ("M7e ölçülmeden yapışık", KRT, "    var icerikUst: CGFloat = .infinity\n", "    var icerikUst: CGFloat = 0\n", "G19"),
    ("M7f üçüncü @State ölçü", KRT, "    @State private var yapisikMi = false\n", "    @State private var yapisikMi = false\n    @State private var kartAltDurum: CGFloat = 0\n", "G19"),
    ("M7g yığın aralığı işarete pay açar", KRT, "LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders])", "LazyVStack(spacing: 8, pinnedViews: [.sectionHeaders])", "G19"),
    # G16
    ("M10 envanter yine iki satır", ESY, "                    .foregroundStyle(Color.rdlMetin.opacity(0.6))\n                    .fixedSize(horizontal: false, vertical: true)\n",
     "                    .foregroundStyle(Color.rdlMetin.opacity(0.6))\n                    .lineLimit(2)\n", "G16"),
    ("M11 envanter kısıtsız ama kırpılır", ESY, "                    .foregroundStyle(Color.rdlMetin.opacity(0.6))\n                    .fixedSize(horizontal: false, vertical: true)\n",
     "                    .foregroundStyle(Color.rdlMetin.opacity(0.6))\n", "G16"),
    ("M12 eşya özeti tek satır", TCR, "                    .foregroundStyle(Color.rdlSolukIkincil)\n                    .fixedSize(horizontal: false, vertical: true)\n            }",
     "                    .foregroundStyle(Color.rdlSolukIkincil)\n                    .fixedSize(horizontal: false, vertical: true)\n                    .lineLimit(1)\n            }", "G16"),
    ("M13 açıklama çağrısı yok", ESY, "                Text(description)\n", "                Text(verbatim: description)\n", "V1"),
    # G22
    ("M14 MINERIFT eski 13 pt mono", "CryptoHighway/View/Main/Games/GamesHubView.swift",
     "                Text(verbatim: title)\n                    .rdlYazi(.satir)\n",
     "                Text(verbatim: title)\n                    .font(.system(size: normalize(13), weight: .black, design: .monospaced))\n", "G22"),
    ("M15 alt satır Inter", "CryptoHighway/View/Main/Games/GamesHubView.swift",
     "                Text(verbatim: subtitle)\n                    .rdlYazi(.bilgi)\n",
     "                Text(verbatim: subtitle)\n                    .rdlYazi(.satirMetni)\n", "G22"),
    ("M16 MERGEFALL kartı rol değiştirir", "CryptoHighway/SK/BtcFall/SKBtcFallHubKarti.swift",
     "                Text(verbatim: title)\n                    .rdlYazi(.satir)\n",
     "                Text(verbatim: title)\n                    .rdlYazi(.sonucDegeri)\n", "G22"),
    ("M17 glif sabit punto", "CryptoHighway/View/Main/Games/GamesHubView.swift",
     "                .font(.callout.weight(.medium))\n", "                .font(.system(size: normalize(16), weight: .medium))\n", "G22"),
    ("M18 kilitli kart yok", "CryptoHighway/View/Main/Games/GamesHubView.swift",
     "private func forgingCard(", "private func forgingCardEski(", "V1"),
    # G26
    ("M19 TR PERFORMANS geri", "CryptoHighway/Localization/tr.lproj/Localizable.strings",
     '"settings.graphics.preset.performance" = "Performans";', '"settings.graphics.preset.performance" = "PERFORMANS";', "G26"),
    ("M20 EN PERFORMANCE geri", "CryptoHighway/Localization/en.lproj/Localizable.strings",
     '"settings.graphics.preset.performance" = "Performance";', '"settings.graphics.preset.performance" = "PERFORMANCE";', "G26"),
    ("M21 kardeş büyür (Dengeli)", "CryptoHighway/Localization/tr.lproj/Localizable.strings",
     '"settings.graphics.preset.balanced" = "Dengeli";', '"settings.graphics.preset.balanced" = "DENGELİ";', "G26"),
    ("M22 ön ayar adı kayıp", "CryptoHighway/Localization/en.lproj/Localizable.strings",
     '"settings.graphics.preset.performance" = "Performance";', '', "V1"),
    # G28
    ("M23 hazır bayrağı yazılmaz", "CryptoHighway/ViewModel/AchievementsViewModel.swift", "        veriHazir = envanterOkundu && cuzdanOkundu\n", "", "G28"),
    ("M23b hazır bayrağı ilerlemeyi de bekler (hep «—»)", "CryptoHighway/ViewModel/AchievementsViewModel.swift", "        veriHazir = envanterOkundu && cuzdanOkundu\n", "        veriHazir = hasData\n", "G28"),
    ("M23c hazır bayrağı cüzdanı beklemez", "CryptoHighway/ViewModel/AchievementsViewModel.swift", "        veriHazir = envanterOkundu && cuzdanOkundu\n", "        veriHazir = envanterOkundu\n", "G28"),
    ("M24 imza cüzdanı unutur", "CryptoHighway/ViewModel/AchievementsViewModel.swift", '                userVM.wallet?.p1xBalance ?? "-",\n', "", "G28"),
    ("M25 imza adedi unutur", "CryptoHighway/ViewModel/AchievementsViewModel.swift", "        let adet = userVM.userItems.reduce(0) { $0 + $1.availableQuantity }\n", "        let adet = 0\n", "G28"),
    ("M26 ekran imzayı izlemez", "CryptoHighway/View/Main/Achievements/AchievementsView.swift", ".onChange(of: AchievementsViewModel.girdiImzasi(userVM: userVM, signalVM: signalVM))", ".onChange(of: userVM.userItems.count + 0)", "G28"),
    ("M27 özet kartı imzayı izlemez", "CryptoHighway/Components/Profile/AchievementsTeaserCard.swift", ".onChange(of: AchievementsViewModel.girdiImzasi(userVM: userVM, signalVM: signalVM))", ".onChange(of: userVM.userItems.count + 0)", "G28"),
    ("M28 okunmadan NOT YET (eski)", "CryptoHighway/View/Main/Achievements/AchievementsView.swift", "                        !vm.veriHazir ? ZeroLaw.unknownTight\n                            : vm.totalUnlocked > 0", "                        vm.totalUnlocked > 0", "G28"),
    ("M29 özet okunmadan → N", "CryptoHighway/Components/Profile/AchievementsTeaserCard.swift", '                        Text(!vm.veriHazir\n                             ? "\\(ZeroLaw.unknownTight) / \\(vm.totalCount)"\n                             : vm.totalUnlocked > 0', "                        Text(vm.totalUnlocked > 0", "G28"),
    ("M30 çubuk okunmadan dolar", "CryptoHighway/View/Main/Achievements/AchievementsView.swift", "ProgressView(value: vm.veriHazir && vm.totalCount > 0", "ProgressView(value: vm.totalCount > 0", "G28"),
    ("M31 özet çubuğu okunmadan dolar", "CryptoHighway/Components/Profile/AchievementsTeaserCard.swift", "        guard vm.veriHazir, vm.totalCount > 0 else { return 0 }\n", "        guard vm.totalCount > 0 else { return 0 }\n", "G28"),
    ("M33 ekran envanteri istemez", "CryptoHighway/View/Main/Achievements/AchievementsView.swift", "            if !userVM.envanterTam { userVM.getUserItems() }\n", "", "G28"),
    ("M34 özet cüzdanı istemez", "CryptoHighway/Components/Profile/AchievementsTeaserCard.swift", "            if userVM.wallet == nil { userVM.getUserWallet() }\n", "", "G28"),
    ("M32 imza yok", "CryptoHighway/ViewModel/AchievementsViewModel.swift", "static func girdiImzasi(userVM: UserViewModel, signalVM: SignalViewModel) -> String {", "static func girdiImzasiEski(userVM: UserViewModel, signalVM: SignalViewModel) -> String {", "V1"),
    # V1
    ("M8 sarmalayıcı yok", KRT, "struct LFAYapiskanIcerik<Icerik: View>: View {", "struct LFAYapiskanIcerikEski<Icerik: View>: View {", "V1"),
    ("M9 emsal yok", PRO, ".background { DoctrineBarTint() }", ".background { Color.clear }", "V1"),
]

KONTROLLER = [
    ("K4 alt satırdaki vurgu serbest", "CryptoHighway/Localization/tr.lproj/Localizable.strings",
     '"settings.graphics.preset.sub.performance" = "120 SABİT tutulur', '"settings.graphics.preset.sub.performance" = "120 SABİT TUTULUR'),
    ("K3 canlı modül kartı serbest", "CryptoHighway/View/Main/Games/GamesHubView.swift",
     "                Text(AppLocale.t(\"rift.subtitle\"))\n                    .font(.inter(normalize(12), weight: .medium))\n",
     "                Text(AppLocale.t(\"rift.subtitle\"))\n                    .font(.inter(normalize(13), weight: .medium))\n"),
    ("K2 pazar satırı ayrı rol", "CryptoHighway/Components/Silkroad/ItemView.swift",
     "                        .foregroundStyle(Color.rdlSolukIkincil)\n                        .lineLimit(1)\n",
     "                        .foregroundStyle(Color.rdlSolukIkincil)\n                        .lineLimit(2)\n"),
    ("K1 yorumda zemin", KRT, "    @State private var yapisikMi = false\n",
     "    @State private var yapisikMi = false\n    // eski: @State private var kartAlt: CGFloat = 0 · yapisikMi = y\n"),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X311_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=300)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    for desen in ("*.swift", "*.strings"):
        for p in (KOK / "CryptoHighway").rglob(desen):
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
    with tempfile.TemporaryDirectory(prefix="x311-mut-") as t:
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
    print(f"X311 mutasyon: {ok}/{toplam}")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
