#!/usr/bin/env python3
"""X309 iOS dilimi (Ajan T2) — mutasyon koşusu (2026-11-16) · tools/numbers/x309_zil_dili_guard.py

Nöbetin okuduğu dosyaların GEÇİCİ kopyası bozulur; nöbet `SK_X309_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI olmalı. KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x309_zil_dili_guard.py"
A = "CryptoHighway/"
SD, API, LOC, UD = A + "SceneDelegate.swift", A + "Service/Core/APIClient.swift", A + "Utils/AppLocale.swift", A + "Utils/BuyukHarf.swift"
NT, NI = A + "View/Main/Profile/ProfileSubViews/Notifications.swift", A + "Components/Profile/NotificationsItem.swift"
GR = A + "Service/Repository/GamesRepository.swift"
KOPYA = [SD, API, LOC, UD, NT, NI]
KOK_KUR = "            self.startAppCoordinator(window: window)\n"

MUTANTLAR = [
    ("R1a zil önbelleği düşmez (eski hâl)", SD, "            UserRepository.shared.invalidateAll()\n", "", "R1"),
    ("R1b Games önbelleği düşmez", SD, "            GamesRepository.shared.invalidate()\n", "", "R1"),
    ("R1c Signal önbelleği düşmez", SD, "            SignalRepository.shared.invalidateAll()\n", "", "R1"),
    ("R1d StoreItems önbelleği düşmez", SD, "            StoreItemsRepository.shared.invalidateAllItems()\n", "", "R1"),
    ("R1e zil düşüşü kökten sonra", SD, "            UserRepository.shared.invalidateAll()\n", "", "R1",
     (KOK_KUR, KOK_KUR + "            UserRepository.shared.invalidateAll()\n")),
    ("R1f düşüş ertelenmiş blokta", SD, "            UserRepository.shared.invalidateAll()\n",
     "            DispatchQueue.main.async { UserRepository.shared.invalidateAll() }\n", "R1"),
    ("R1g dil bildirimi reloadApp'a bağlı değil", SD, "            name: .languageChanged,", "            name: .init(\"x\"),", "R1"),
    ("R1h sınıflanmamış yeni depo", A + "Service/Repository/YeniRepository.swift", None,
     "final class YeniRepository { static let shared = YeniRepository() }\n", "R1"),
    ("R1i Games kuyruğu eşzamanlı", GR, "        qos: .userInitiated\n    )", "        qos: .userInitiated, attributes: .concurrent\n    )", "R1"),
    ("R2a başlık cihaz dilinden", API, 'req.setValue(AppLocale.pushLocale(), forHTTPHeaderField: "Accept-Language")',
     'req.setValue(Locale.current.identifier, forHTTPHeaderField: "Accept-Language")', "R2"),
    ("R2b başlık ikinci kez ezilir", API, "        additionalHeaders.forEach { req.setValue($1, forHTTPHeaderField: $0) }\n",
     "        additionalHeaders.forEach { req.setValue($1, forHTTPHeaderField: $0) }\n"
     '        req.setValue("en-US", forHTTPHeaderField: "Accept-Language")\n', "R2"),
    ("R2c pushLocale cihaz dilini okur", LOC, "switch code.lowercased().prefix(2) {",
     "switch Locale.current.identifier.lowercased().prefix(2) {", "R2"),
    ("R2d uygulama dili başka anahtardan", UD, 'forKey: "app_language"', 'forKey: "AppleLanguages"', "R2"),
    ("R3a zil başlığı çevrilir", NT, "title: item.title,\n", "title: AppLocale.t(item.title),\n", "R3"),
    ("R3b zil gövdesi çevrilir", NT, "description: item.body,\n", "description: AppLocale.t(item.body),\n", "R3"),
    ("R3c satır başlığı LocalizedStringKey", NI, "Text(title)", "Text(LocalizedStringKey(title))", "R3"),
    ("KONTROL yorum satırı", SD, KOK_KUR, "            // kontrol\n" + KOK_KUR, None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X309_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=120)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x309-mut-") as d:
        kopya = Path(d)
        for f in KOPYA:
            (kopya / f).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / f, kopya / f)
        shutil.copytree(KOK / A / "Service/Repository", kopya / A / "Service/Repository")
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for m in MUTANTLAR:
            ad, dosya, eski, yeni, beklenen = m[:5]
            ek = m[5] if len(m) > 5 else None
            p = kopya / dosya
            yeni_dosya = eski is None
            t = "" if yeni_dosya else p.read_text(encoding="utf-8")
            if yeni_dosya:
                p.write_text(yeni, encoding="utf-8")
            else:
                if eski not in t or (ek and ek[0] not in t):
                    print(f"🔴 {ad}: çapa yok ({dosya})")
                    continue
                b = t.replace(eski, yeni, 1)
                if ek:
                    b = b.replace(ek[0], ek[1], 1)
                p.write_text(b, encoding="utf-8")
            k, c = kos(kopya)
            if yeni_dosya:
                p.unlink()
            else:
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
