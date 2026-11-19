#!/usr/bin/env python3
"""
MUTASYON SINAVI — `sistem_izni_sirasi_guard.py` (sk-k6-birlesim-6 tur 10, 2026-10-08)

  M1 · Streak `.task` eski sıraya döner (izin await → yenile)     → P1 + P2
  M2 · `async let` kalır ama yenile'den SONRA başlatılır          → P2
  M3 · başka bir `.task` bloğuna sıralı izin + await girer         → P1
  M4 · `.task` deseni körleşir                                    → VAKUM
  M5 · StartView geçişi izin geri çağrısının içine döner (#266)   → P3
  M6 · P3 deseni körleşir                                         → VAKUM
  KONTROL · async let korunur, değer ayrı satırda okunur → yeşil (yanlış alarm yok)
  KONTROL 2 · geçiş önce, cihaz kaydı geri çağrıda (bugünkü sıra) + geri çağrının
              DIŞINDA ikinci bir geçiş satırı → yeşil (P3 yalnız gövdeye bakar)

Her mutasyon dosyayı GERÇEKTEN değiştirmeli; her koşudan sonra bayt bayt geri konur.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/perf/sistem_izni_sirasi_guard.py"
STREAK = KOK / "CryptoHighway/SK/Ekranlar/SKStreakKoku.swift"
MANIP = KOK / "CryptoHighway/SK/Ekranlar/Manipulation/SKManipulationEkrani.swift"
START = KOK / "CryptoHighway/View/Auth/CreateAccount/StartView.swift"
KORUNAN = [NOBET, STREAK, MANIP, START]

YENI = """            async let izin = UNUserNotificationCenter.current().notificationSettings()
            await servis.yenile()
            bildirimIzni = await izin.authorizationStatus"""


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK))
    return r.returncode, (r.stdout + r.stderr)


def degis(p, eski, yeni):
    t = p.read_text(encoding="utf-8")
    assert eski in t, f"çıpa yok ({p.name}): {eski[:60]}"
    p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")


MUT = [
    ("M1 eski sıra", STREAK, YENI,
     """            bildirimIzni = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
            await servis.yenile()""", "P1"),
    ("M2 async let sonra", STREAK, YENI,
     """            await servis.yenile()
            async let izin = UNUserNotificationCenter.current().notificationSettings()
            bildirimIzni = await izin.authorizationStatus""", "P2"),
    ("M3 başka task", MANIP, ".task { await model.yukle() }",
     """.task {
                _ = await UNUserNotificationCenter.current().notificationSettings()
                await model.yukle()
            }""", "P1"),
    ("M4 vakum", NOBET, 'for m in re.finditer(r"\\.task', 'for m in re.finditer(r"\\.ASLA_task', "VAKUM"),
    ("M5 geçiş geri çağrıda", START, "                guard granted else { return }\n",
     "                router.onSignedIn()\n                guard granted else { return }\n", "P3"),
    ("M6 P3 vakum", NOBET, 'GECIS = "router.onSignedIn"', 'GECIS = "router.ASLA_onSignedIn"', "VAKUM"),
]


def main():
    yedek = {p: p.read_bytes() for p in KORUNAN}

    def geri():
        for p, b in yedek.items():
            p.write_bytes(b)

    sonuc = []
    try:
        rc, _ = kos()
        print(f"TABAN rc={rc} {'🟢' if rc == 0 else '🔴 taban kırmızı — mutasyon anlamsız'}")
        if rc != 0:
            return 1
        for ad, p, eski, yeni, iz in MUT:
            once = p.read_bytes()
            degis(p, eski, yeni)
            if p.read_bytes() == once:
                print(f"✕ {ad}: KOŞUCU HATASI — dosya değişmedi")
                sonuc.append(False)
                continue
            rc, cikti = kos()
            geri()
            yakaladi = rc != 0 and iz in cikti
            print(f"{'✓' if yakaladi else '✕'} {ad}: rc={rc} iz={iz} {'yakalandı' if yakaladi else 'KAÇTI'}")
            sonuc.append(yakaladi)
        degis(STREAK, YENI, """            async let izin = UNUserNotificationCenter.current().notificationSettings()
            await servis.yenile()
            let durum = await izin
            bildirimIzni = durum.authorizationStatus""")
        rc, cikti = kos()
        geri()
        print(f"{'✓' if rc == 0 else '✕'} KONTROL ayrı okuma: rc={rc} {'yeşil kaldı' if rc == 0 else 'YANLIŞ ALARM'}")
        sonuc.append(rc == 0)
        degis(START, """                    notificationsDevicesVM.registerCurrentDevice()
                }
            }
    }""", """                    notificationsDevicesVM.registerCurrentDevice()
                }
            }
        DispatchQueue.main.async { router.onSignedIn() }
    }""")
        rc, cikti = kos()
        geri()
        print(f"{'✓' if rc == 0 else '✕'} KONTROL 2 geri çağrı dışı geçiş: rc={rc} {'yeşil kaldı' if rc == 0 else 'YANLIŞ ALARM'}")
        sonuc.append(rc == 0)
    finally:
        geri()
    n = sum(sonuc)
    print(f"{'✅' if all(sonuc) else '🔴'} SİSTEM İZNİ SIRASI MUTASYON {n}/{len(sonuc)}")
    return 0 if all(sonuc) else 1


if __name__ == "__main__":
    raise SystemExit(main())
