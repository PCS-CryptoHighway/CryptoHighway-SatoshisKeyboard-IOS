#!/usr/bin/env python3
"""X277 AYARLAR PERF — mutasyon koşusu (2026-11-15) · tools/numbers/x277_ayarlar_perf_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X277_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x277_ayarlar_perf_guard.py"
AYAR = "CryptoHighway/View/Main/Settings/Settings.swift"
BOSTA = "CryptoHighway/Components/Common/SKBosta.swift"
KOORD = "CryptoHighway/Coordinators/AppCoordinator.swift"

K1_AC = "                if kademe >= 1 {   // X277 kademe 1 — ekranın görünen kartları\n"
K2_AC = "                if kademe >= 2 {   // X277 kademe 2 — kıvrımın altı\n"
BASLA = "        .onAppear { if !kademeBasladi { kademeBasladi = true; kademeIlerlet() } }\n"

MUTANTLAR = [
    ("M1 görünen kartlar ilk turda kurulur", AYAR, K1_AC, "                if true {   // X277 kademe 1 — ekranın görünen kartları\n", "K"),
    ("M2 kıvrımın altı ilk turda kurulur", AYAR, K2_AC, "                if kademe >= 0 {   // X277 kademe 2 — kıvrımın altı\n", "K"),
    ("M3 kıvrımın altı görünen kartlarla aynı turda", AYAR, K2_AC, "                if kademe >= 1 {   // X277 kademe 2 — kıvrımın altı\n", "K"),
    ("M4 kademe atlaması uyku beklemeyen async'e döner", AYAR, "        SKBosta.calistir {\n            kademe += 1",
     "        DispatchQueue.main.async {\n            kademe += 1", "K"),
    ("M5 kuruluş her görünüşte yeniden başlar", AYAR, BASLA, "        .onAppear { kademeIlerlet() }\n", "K"),
    ("M6 son kademe 1'e iner (kıvrımın altı hiç gelmez)", AYAR, "    private static let sonKademe = 2\n", "    private static let sonKademe = 1\n", "K"),
    ("M7 sayaç her görünüşte sıfırlanır", AYAR, BASLA,
     "        .onAppear { kademe = 0; if !kademeBasladi { kademeBasladi = true; kademeIlerlet() } }\n", "K"),
    ("M8 son kademede durma koşulu kalkar", AYAR, "        guard kademe < Self.sonKademe else { return }\n", "", "K"),
    ("M9 zemin kademe 1'e ertelenir", AYAR, "            DoctrineAtmosphere(worn: worn)\n",
     "            if kademe >= 1 { DoctrineAtmosphere(worn: worn) }\n", "K"),
    ("M10 kademe 0'a kart sızar", AYAR, "                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? \"\")\n",
     "                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? \"\")\n                SettingsSectionCard { EmptyView() }\n", "K"),
    ("M11 başlık kademe 1'e iner (Classic üst çubuğu gecikir)", AYAR,
     "                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? \"\")\n\n" + K1_AC,
     K1_AC + "                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? \"\")\n\n", "K"),
    ("M12 ses anahtarı görünen kartlara taşınır", AYAR, "                }   // X277 kademe 1\n",
     "                Toggle(isOn: $sfxEnabled) { EmptyView() }\n                }   // X277 kademe 1\n", "K"),
    ("M13 About bölümü düşer (eksiltme)", AYAR,
     "                SettingsSectionTitle(title: AppLocale.t(\"settings.section.about\"))\n                    .padding(.top, normalizeHeight(16))\n", "", "E"),
    ("M14 hesap silme satırı düşer (eksiltme)", AYAR,
     "                    SettingsSectionRow(title: AppLocale.t(\"account.delete.title\")) {\n                        router.pushAccountInfo()\n                    }\n", "", "E"),
    ("M15 ortam sesi anahtarı düşer (eksiltme)", AYAR, "                        Toggle(isOn: $ambienceEnabled) {", "                        Group {", "E"),
    ("M16 kullanıcı kartı düşer (eksiltme)", AYAR, "                UserCard(imageName:", "                EmptyView().id(", "E"),
    ("M17 SKBosta uykuyu beklemeden koşar", BOSTA, "            } else if kutu.uykuBasi > 0, simdi - kutu.uykuBasi >= enAzUyku {",
     "            } else {", "B"),
    ("M18 SKBosta işi iki kez koşabilir", BOSTA, "            guard !kutu.bitti else { return }\n", "", "B"),
    ("M19 ölçüm iskelesi repoya sızar", KOORD, "        let router = MainFlowRouter()\n",
     "        let router = MainFlowRouter()\n        _ = ProcessInfo.processInfo.arguments.contains(\"-sk_x277_ayarlar\")\n", "İ"),
    ("M20 kademe koşulu sabite döner", AYAR, K2_AC, "                if true {   // X277 kademe 2 — kıvrımın altı\n", "K"),
    ("KONTROL yorum satırı", AYAR, "    private static let sonKademe = 2\n", "    private static let sonKademe = 2\n    // kontrol\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X277_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=600)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x277-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf", "*.strings"))
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if eski not in t:
                print(f"🔴 {ad}: çapa yok ({dosya})")
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            if beklenen is None:
                ok = k == 0
            else:
                ok = k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines())
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
