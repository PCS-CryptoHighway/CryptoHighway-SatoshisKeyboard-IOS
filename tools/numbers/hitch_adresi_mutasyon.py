#!/usr/bin/env python3
"""
HITCH ADRESİ — mutasyon koşusu (indeks:17.3 → 17.4, 2026-09-11)
  nöbet: tools/numbers/hitch_adresi_guard.py

17.4 dersi: eski koşu 5/5 yeşildi ve alan PROD'A ULAŞMIYORDU. Mutasyonlar
alanın VARLIĞINI sınıyordu, kapıdan GEÇİŞİNİ değil. Yeni koşu kök nedeni de
sınar (MH5) ve kapının kendisini de (MH9).

  MH1 · `hitchYuzeySay` alanı sökülür                        → Y1 kırmızı
  MH2 · adres yazımı takılma dalından çıkarılır              → Y2 kırmızı
  MH3 · takılma dalında `UserDefaults` okunur (sıcak yol)    → Y3 kırmızı
  MH4 · gönderim sonrası `hitchNeredeMs = [:]` silinir       → Y4 kırmızı
  MH5 · PAKETLİ adres geri gelir (`joined(separator: "·")`)  → Y5 kırmızı  ★ kök neden
  MH6 · `hnAms` anahtarı düşürülür                           → Y6 kırmızı
  MH7 · yüzey adı kırpılmadan gönderilir                     → Y7 kırmızı
  MH8 · `guvenliAd` sınırı 24 → 32 yükseltilir               → Y8 kırmızı
  MH9 · KAPI değişir (`acceptToken` 32 → 64)                 → Y9 kırmızı  ★ varsayım aynası
  KONTROL · dosyaya alanları ANAN bir YORUM eklenir          → yeşil (yorum kod değildir)

Yedek DİSKTE (`tools/numbers/.mutasyon-hitch-adresi/`, gitignore'da) + SHA
karşılaştırması: koşum bitince İKİ dosya da bire bir geri gelmiş olmalı,
yoksa karne geçersizdir.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
HUD = IOS / "CryptoHighway/Components/Settings/FPSCounterHUD.swift"
KAPI = IOS / "CryptoHighway/Service/AuthTelemetry.swift"
NOBET = IOS / "tools/numbers/hitch_adresi_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-hitch-adresi"
YEDEK.mkdir(parents=True, exist_ok=True)
ORJ = YEDEK / "FPSCounterHUD.swift.orijinal"
ORJ_KAPI = YEDEK / "AuthTelemetry.swift.orijinal"


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    ciktilar = (p.stdout + p.stderr).strip().splitlines()
    return p.returncode, ciktilar[0] if ciktilar else ""


def degis(hedef, eski, yeni):
    s = hedef.read_text(encoding="utf-8")
    assert s.count(eski) >= 1, "çıpa yok: %r" % eski[:60]
    hedef.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


def ekle(metin):
    HUD.write_text(HUD.read_text(encoding="utf-8") + metin, encoding="utf-8")


def geri():
    shutil.copyfile(ORJ, HUD)
    shutil.copyfile(ORJ_KAPI, KAPI)


def main():
    shutil.copyfile(HUD, ORJ)
    shutil.copyfile(KAPI, ORJ_KAPI)
    ilk, ilkKapi = sha(HUD), sha(KAPI)
    rc, sat = kos()
    print("M0 (temiz)%sexit=%s  %s" % (" " * 38, rc, sat[:90]))
    if rc != 0:
        print("🔴 M0 yeşil değil — mutasyon koşulmaz.")
        geri()
        return 1
    sonuc = []

    def adim(ad, uygula, bekle_kirmizi=True):
        geri()
        uygula()
        rc, sat = kos()
        geri()
        ok = (rc != 0) == bekle_kirmizi
        print("%s %-52s exit=%s (beklenen %s)  %s"
              % ("✅" if ok else "🔴", ad, rc, "≠0" if bekle_kirmizi else "0", sat[:70]))
        sonuc.append(ok)

    adim("MH1 · `hitchYuzeySay` alanı sökülür", lambda: degis(
        HUD, '                    "hitchYuzeySay": String(hitchNeredeMs.count),',
        '                    "hitchYuzeyMASKE": String(hitchNeredeMs.count),'))
    adim("MH2 · adres takılma dalından çıkar", lambda: degis(
        HUD,
        "                hitchNeredeMs[suAnkiEkran, default: 0] += ms\n"
        "                hitchNeredeSay[suAnkiEkran, default: 0] += 1\n", ""))
    adim("MH3 · takılma dalında UserDefaults okunur", lambda: degis(
        HUD, "                let ms = lateBy * 1000\n",
        '                let ms = lateBy * 1000\n'
        '                _ = UserDefaults.standard.string(forKey: "perf.ekran")\n'))
    adim("MH4 · gönderim sonrası sıfırlama silinir", lambda: degis(
        HUD, "            hitchNeredeMs = [:]\n            hitchNeredeSay = [:]\n", ""))
    adim("MH5 ★ PAKETLİ adres geri gelir (kök neden)", lambda: degis(
        HUD, '                    "hitchYuzeySay": String(hitchNeredeMs.count),',
        '                    "hitchYuzeySay": String(hitchNeredeMs.count),\n'
        '                    "hitchNerede": hitchNeredeMs.map { "\\($0.key)=\\(Int($0.value))" }'
        '.joined(separator: "·"),'))
    adim("MH6 · `hnAms` anahtarı düşürülür", lambda: degis(
        HUD, '                props["hn" + harf + "ms"] = String(Int(parca.value.rounded()))\n', ""))
    adim("MH7 · yüzey adı kırpılmadan gönderilir", lambda: degis(
        HUD, 'props["hn" + harf] = Self.guvenliAd(parca.key)',
        'props["hn" + harf] = parca.key'))
    adim("MH8 · `guvenliAd` sınırı 24 → 32", lambda: degis(
        HUD, "String(String(temiz).prefix(24))", "String(String(temiz).prefix(32))"))
    adim("MH9 ★ KAPI değişir (acceptToken 32 → 64)", lambda: degis(
        KAPI, "raw.count <= 32", "raw.count <= 64"))
    adim("KONTROL · alanları anan YORUM eklenir", lambda: ekle(
        "\n// hitchYuzeySay · guvenliAd · hnA — bu satır bir YORUMDUR, ölçüm değil (kontrol).\n"),
        bekle_kirmizi=False)

    geri()
    rc, _ = kos()
    ayni = sha(HUD) == ilk and sha(KAPI) == ilkKapi
    print("\nGERİ → M0 exit=%s · iki dosya da bire bir: %s" % (rc, ayni))
    return 0 if all(sonuc) and rc == 0 and ayni else 1


# ⚠ KEŞİF DESENİ TAŞIMAZ: `sys.exit(main())` tek parça yazılırsa `tools/nobetler.sh` bu
# betiği NÖBET sanır ve paralel suitte kaynak ağacını oyar (emsal: odul_seridi_mutasyon.py).
# Elle koşum:  python3 tools/numbers/hitch_adresi_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
