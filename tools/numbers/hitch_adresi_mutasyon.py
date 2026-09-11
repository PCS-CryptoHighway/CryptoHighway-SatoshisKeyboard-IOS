#!/usr/bin/env python3
"""
HITCH ADRESİ — mutasyon koşusu (indeks:17.3, 2026-09-11)
  nöbet: tools/numbers/hitch_adresi_guard.py

  MH1 · `"hitchNerede"` alanı gönderimden SÖKÜLÜR            → Y1 kırmızı
  MH2 · adres yazımı takılma dalından çıkarılır              → Y2 kırmızı
  MH3 · takılma dalında `UserDefaults` okunur (sıcak yol)    → Y3 kırmızı
  MH4 · gönderim sonrası `hitchNeredeMs = [:]` silinir       → Y4 kırmızı
  MH5 · boş pencere `""` yazar (`"yok"` yerine)              → Y5 kırmızı
  KONTROL · dosyaya alanı ANAN bir YORUM eklenir             → yeşil (yorum kod değildir)

Yedek DİSKTE (`tools/numbers/.mutasyon-hitch-adresi/`, gitignore'da) + SHA karşılaştırması:
koşum bitince dosya BİRE BİR geri gelmiş olmalı, yoksa karne geçersizdir.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
HUD = IOS / "CryptoHighway/Components/Settings/FPSCounterHUD.swift"
NOBET = IOS / "tools/numbers/hitch_adresi_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-hitch-adresi"
YEDEK.mkdir(parents=True, exist_ok=True)
ORJ = YEDEK / "FPSCounterHUD.swift.orijinal"


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip().splitlines()[0] if (p.stdout + p.stderr).strip() else ""


def degis(eski, yeni):
    s = HUD.read_text(encoding="utf-8")
    assert s.count(eski) >= 1, "çıpa yok: %r" % eski[:60]
    HUD.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


def ekle(metin):
    HUD.write_text(HUD.read_text(encoding="utf-8") + metin, encoding="utf-8")


def main():
    shutil.copyfile(HUD, ORJ)
    ilk = sha(HUD)
    rc, sat = kos()
    print("M0 (temiz)%sexit=%s  %s" % (" " * 38, rc, sat[:90]))
    if rc != 0:
        print("🔴 M0 yeşil değil — mutasyon koşulmaz."); shutil.copyfile(ORJ, HUD); return 1
    sonuc = []

    def adim(ad, uygula, bekle_kirmizi=True):
        shutil.copyfile(ORJ, HUD)
        uygula()
        rc, sat = kos()
        shutil.copyfile(ORJ, HUD)
        ok = (rc != 0) == bekle_kirmizi
        print("%s %-52s exit=%s (beklenen %s)  %s" % ("✅" if ok else "🔴", ad, rc, "≠0" if bekle_kirmizi else "0", sat[:70]))
        sonuc.append(ok)

    adim("MH1 · `hitchNerede` alanı sökülür", lambda: degis('                    "hitchNerede": {', '                    "hitchNereMASKE": {'))
    adim("MH2 · adres takılma dalından çıkar", lambda: degis(
        "                hitchNeredeMs[suAnkiEkran, default: 0] += ms\n                hitchNeredeSay[suAnkiEkran, default: 0] += 1\n", ""))
    adim("MH3 · takılma dalında UserDefaults okunur", lambda: degis(
        "                let ms = lateBy * 1000\n",
        '                let ms = lateBy * 1000\n                _ = UserDefaults.standard.string(forKey: "perf.ekran")\n'))
    adim("MH4 · gönderim sonrası sıfırlama silinir", lambda: degis(
        "            hitchNeredeMs = [:]\n            hitchNeredeSay = [:]\n        }\n    }\n}", "        }\n    }\n}"))
    adim("MH5 · boş pencere boş dize yazar", lambda: degis('return "yok"', 'return ""'))
    adim("KONTROL · alanı anan YORUM eklenir", lambda: ekle(
        "\n// hitchNerede · hitchNeredeMs · suAnkiEkran — bu satır bir YORUMDUR, ölçüm değil (kontrol).\n"), bekle_kirmizi=False)

    shutil.copyfile(ORJ, HUD)
    rc, _ = kos()
    ayni = sha(HUD) == ilk
    print("\nGERİ → M0 exit=%s · dosya bire bir: %s" % (rc, ayni))
    return 0 if all(sonuc) and rc == 0 and ayni else 1


# ⚠ KEŞİF DESENİ TAŞIMAZ: `sys.exit(main())` tek parça yazılırsa `tools/nobetler.sh` bu
# betiği NÖBET sanır ve paralel suitte kaynak ağacını oyar (emsal: odul_seridi_mutasyon.py).
# Elle koşum:  python3 tools/numbers/hitch_adresi_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
