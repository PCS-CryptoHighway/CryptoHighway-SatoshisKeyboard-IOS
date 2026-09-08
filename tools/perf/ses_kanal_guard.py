#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""SES KANALI — telefonda çalınamayan kanal düzeni pakete giremez (indeks:20.45).

🔴 ÖLÇÜM (2026-09-08): üç ambiyans dosyası **6 KANALLI (5.1)** paketleniyordu:
`amb_pro` 2,2 MB · `amb_menu` 516 KB · `amb_lfa` 404 KB. iPhone 5.1 ÇALAMAZ —
iOS her çalışta downmix eder. Yani oyuncu 5.1'i hiç duymuyordu; yalnız
bedelini ödüyordu: paket boyutu + her çalışta CPU.

DÜZELTİLDİ: üçü de stereo'ya indirildi (iki adım — 6ch AAC → stereo LPCM →
stereo AAC; tek adım `afconvert` kanal düzeni yüzünden -66564 veriyor).
Süreler BİREBİR korundu (15.433958 · 21.665208 · 92.043354 sn) ve paket
**~1,64 MB** hafifledi.

⚠ SES KALİTESİ İDDİASI YAPILMIYOR: bu bir "daha iyi ses" değil, "aynı sesi
daha ucuza" kalemidir — downmix zaten oluyordu, artık build zamanında BİR KEZ
oluyor. Kulakla doğrulama yapılmadı ve yapıldı denmiyor.

İki yasa:
  Y1  Hiçbir ses dosyası 2 kanaldan FAZLA olamaz (telefon çalamaz).
  Y2  VAKUM: hiç ses dosyası bulunamazsa ya da `afinfo` yoksa KIRMIZI —
      "ölçemedim" ile "temiz" aynı şekle sahip olamaz.
"""
import re
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SES = KOK / "CryptoHighway/Audio"
TAVAN = 2
KANAL = re.compile(r"Data format:\s*(\d+)\s*ch")


def main() -> int:
    if not SES.is_dir():
        print(f"🔴 VAKUM: ses dizini yok — {SES}")
        return 2
    dosyalar = sorted(SES.rglob("*.caf")) + sorted(SES.rglob("*.m4a")) \
        + sorted(SES.rglob("*.wav"))
    if len(dosyalar) < 10:
        print(f"🔴 VAKUM: {len(dosyalar)} ses dosyası bulundu — çok az, tarama kör.")
        return 2

    ihlal, okunamayan, toplam_kanal = [], [], 0
    for f in dosyalar:
        try:
            r = subprocess.run(["afinfo", str(f)], capture_output=True,
                               text=True, timeout=30)
        except (OSError, subprocess.TimeoutExpired):
            print("🔴 VAKUM: `afinfo` çalıştırılamadı — kapı ÖLÇEMEZ.")
            return 2
        m = KANAL.search(r.stdout or "")
        if not m:
            okunamayan.append(f.name)
            continue
        ch = int(m.group(1))
        toplam_kanal += 1
        if ch > TAVAN:
            ihlal.append(
                "%s **%d KANAL** — telefon çalamaz, iOS her çalışta downmix "
                "eder: oyuncu duymadığı bir şeyin bedelini öder (paket + CPU)."
                % (f.name, ch))

    if toplam_kanal == 0:
        print("🔴 VAKUM: hiçbir dosyanın kanal sayısı okunamadı — "
              "0 ölçüm bir 'temiz' değil bir KÖRLÜKTÜR.")
        return 2

    if okunamayan:
        # Okunamayan dosya SESSİZCE geçmez; ama tek başına kırmızı da değildir —
        # adıyla basılır ki bir sonraki tur onu ölçsün.
        print("⚠ kanal sayısı okunamayan %d dosya: %s"
              % (len(okunamayan), ", ".join(okunamayan[:5])))

    if ihlal:
        print("🔴 SES KANALI — %d dosya tavanı aştı" % len(ihlal))
        for i in ihlal:
            print("  ✕ " + i)
        print("  ⇒ afconvert -f caff -d LEI16@48000 -c 2 in.caf tmp.caf && "
              "afconvert -f caff -d aac@48000 tmp.caf out.caf")
        return 1

    print("✅ SES KANALI TEMİZ — %d dosyanın hepsi ≤ %d kanal "
          "(telefonun çalabildiği düzen)" % (toplam_kanal, TAVAN))
    return 0


sys.exit(main())
