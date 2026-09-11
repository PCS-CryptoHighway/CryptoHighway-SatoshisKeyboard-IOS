#!/usr/bin/env python3
"""
GİRİŞ SONUCU — mutasyon sınavı (2026-09-11)
  nöbet: tools/numbers/auth_sonuc_guard.py

  MA1 · `case cancel` sonuç kümesinden sökülür        → Y1 kırmızı
  MA2 · `case fail` sökülür                           → Y1 kırmızı
  MA3 · iptal dalındaki `.cancel` yazımı sökülür      → Y2 kırmızı
  MA4 · boğaz noktasındaki `.fail` yazımı sökülür     → Y3 kırmızı
  MA5 · kapanışsız YENİ bir giriş adımı eklenir       → Y4 kırmızı
  MA6 · tarayıcı kökü bozulur (vakum)                 → Y5 kırmızı
  KONTROL · yasak adları ANAN bir YORUM eklenir       → yeşil

MA5 en önemlisi: yarın biri yeni bir giriş yolu açarsa ve sonucu yazmayı
unutursa nöbet BAĞIRMALI. Sessiz kayıp bu depoda birinci sırada ve bugünkü
kusur tam olarak böyle doğmuştu.

Yedek DİSKTE (`tools/numbers/.mutasyon-auth-sonuc/`) + SHA karşılaştırması.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
HUNI = IOS / "CryptoHighway/Service/FunnelTelemetry.swift"
TEL = IOS / "CryptoHighway/Service/AuthTelemetry.swift"
NOBET = IOS / "tools/numbers/auth_sonuc_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-auth-sonuc"
SAHTE = IOS / "CryptoHighway/Service/_MutasyonSessizAdim.swift"
DOSYALAR = [HUNI, TEL, NOBET]


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    satirlar = (p.stdout + p.stderr).strip().splitlines()
    return p.returncode, (satirlar[1].strip() if len(satirlar) > 1 else (satirlar[0] if satirlar else ""))


def degis(p, eski, yeni):
    s = p.read_text(encoding="utf-8")
    assert s.count(eski) >= 1, "çıpa yok: %r" % eski[:70]
    p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


def main():
    YEDEK.mkdir(parents=True, exist_ok=True)
    orj = {}
    for p in DOSYALAR:
        o = YEDEK / (p.name + ".orijinal")
        shutil.copyfile(p, o)
        orj[p] = o
    ilk = {p: sha(p) for p in DOSYALAR}

    rc, sat = kos()
    print("M0 (temiz)%sexit=%s  %s" % (" " * 42, rc, sat[:76]))
    if rc != 0:
        for p in DOSYALAR:
            shutil.copyfile(orj[p], p)
        print("🔴 M0 yeşil değil — mutasyon koşulmaz.")
        return 1

    sonuc = []

    def geri():
        for p in DOSYALAR:
            shutil.copyfile(orj[p], p)
        if SAHTE.exists():
            SAHTE.unlink()

    def adim(ad, uygula, kirmizi=True):
        geri()
        uygula()
        rc, sat = kos()
        geri()
        ok = (rc != 0) == kirmizi
        print("%s %-52s exit=%s (beklenen %s)  %s"
              % ("✅" if ok else "🔴", ad, rc, "≠0" if kirmizi else "0", sat[:68]))
        sonuc.append(ok)

    adim("MA1 · `case cancel` sökülür",
         lambda: degis(HUNI, "    case cancel\n", ""))
    adim("MA2 · `case fail` sökülür",
         lambda: degis(HUNI, "    case fail\n", ""))
    adim("MA3 · iptal dalındaki .cancel sökülür",
         lambda: degis(TEL, "            FunnelTelemetry.shared.authStep(step, .cancel, provider: provider)\n", ""))
    adim("MA4 · boğazdaki .fail sökülür",
         lambda: degis(TEL, "        FunnelTelemetry.shared.authStep(step, .fail, provider: provider)\n", ""))
    adim("MA5 · kapanışsız YENİ giriş adımı eklenir",
         lambda: SAHTE.write_text(
             "import Foundation\n\n"
             "enum MutasyonSessizAdim {\n"
             "    static func dene() {\n"
             "        FunnelTelemetry.shared.authStep(.oauth, .enter)\n"
             "    }\n"
             "}\n", encoding="utf-8"))
    adim("MA6 · tarayıcı kökü bozulur (vakum)",
         lambda: degis(NOBET, 'KAYNAK = os.path.join(IOS, "CryptoHighway")',
                       'KAYNAK = os.path.join(IOS, "CryptoHighway_YOK")'))
    adim("KONTROL · yasakları ANAN yorum eklenir",
         lambda: degis(NOBET, "def main():",
                       "# case cancel · case fail · authStep(step, .fail — bu satır bir YORUMDUR,\n"
                       "# kod değil (yorum kodu taklit eder; kontrol).\ndef main():"),
         kirmizi=False)

    geri()
    rc, _ = kos()
    ayni = all(sha(p) == ilk[p] for p in DOSYALAR) and not SAHTE.exists()
    print("\nGERİ → M0 exit=%s · üç dosya bire bir + sahte dosya silindi: %s" % (rc, ayni))
    return 0 if all(sonuc) and rc == 0 and ayni else 1


# ⚠ KEŞİF DESENİ TAŞIMAZ: `sys.exit(main())` tek parça yazılırsa `tools/nobetler.sh`
# bu betiği NÖBET sanır ve paralel suitte kaynak ağacını oyar.
# Elle koşum:  python3 tools/numbers/auth_sonuc_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
