#!/usr/bin/env python3
"""
SK I18N AYNA NÖBETİ — `sk.*` arayüz metni iOS'ta ayna dışında değişemez
(I-A1, 2026-10-01)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
SK arayüz metinlerinin evi Server'dır (ANDROID-MIMARI-NOTU §3.2; tohum S-A2:
`Server/src/content/sk/i18n/{en,tr}/<grup>.json`). iOS `Localizable.strings`
bu evin AYNASIDIR ve `tools/sk-bilgi/ayna.py --i18n` ile yazılır. Kopya iki
yönde de çürür:
  · Server'da metin düzelir, iOS'a aynalanmaz → oyuncu BAYAT metin görür,
  · iOS'ta aynalı satır elle düzeltilir → iki gerçek doğar; Android ve web
    Server'ın metnini, iPhone başkasını gösterir.
Bu nöbet ikisini de kırmızı yakar. Ölçümün kendisi `ayna.py --i18n --dogrula`
içindedir (tek kural, tek yer); nöbet onu koşar ve sonucunu süite taşır.

═══ NE ÖLÇÜLÜR ═══════════════════════════════════════════════════════════════
  F · FARK 0        — Server'daki her anahtarın iOS satırı, A4 geri çevirimiyle
                      bayt bayt aynı (EN + TR); eksik satır yok.
  T · TERS YÖN      — iOS ham değeri tohumun kuralıyla çözülünce Server JSON'u
                      verir (`%%` ↔ `%` iki yönde; konumlu `%N$@` dahil).
  E · ELLE DEĞİŞME  — manifest `hedefOzet`: kaynağı değişmemiş grubun aynalı
                      satırı değişmişse "iOS'ta ELLE DEĞİŞMİŞ".
  B · BAYAT AYNA    — manifest `kaynakOzet`: Server ilerlemiş, ayna koşulmamış.
  S · SATIR BİÇİMİ  — ayrıştırılamayan / yinelenen / yorum içindeki `sk.*`.
  Ö · ÖZ-SINAV      — çevirici her koşuda bilinen örneklerle iki yönde sınanır;
                      düşerse ÖLÇÜLEMEDİ (bozuk çevirici "fark 0" diyemez).
  V · VAKUM         — Server katalogu ≥ 700 anahtar; strings ya da Server
                      yoksa ÖLÇÜLEMEDİ = KIRMIZI.

═══ ÖLÇÜLMEYEN (bilerek) ═════════════════════════════════════════════════════
  FAZLA: iOS'ta olup Server'da olmayan `sk.*` (paralel dalların yeni anahtarı)
  silinmez ve KIRMIZI DEĞİLDİR — sayısı ve ilk adları ⓘ satırında basılır.
  Server'a taşınınca aynalı olur. Classic (`sk.` önekli olmayan) anahtarlar
  bu nöbetin konusu değildir.

Mutasyon sınavı: `python3 tools/i18n/sk_i18n_ayna_mutasyon.py` (kum havuzu).
"""
from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
AYNA = KOK / "tools" / "sk-bilgi" / "ayna.py"


def main() -> int:
    if not AYNA.is_file():
        print(f"🔴 ÖLÇÜLEMEDİ: ayna betiği yok: {AYNA.relative_to(KOK)}")
        return 2
    r = subprocess.run([sys.executable, str(AYNA), "--i18n", "--dogrula"],
                       capture_output=True, text=True)
    satirlar = (r.stdout + r.stderr).strip().split("\n")
    ozet = next((json.loads(s[5:]) for s in reversed(satirlar) if s.startswith("ÖZET ")), None)
    if r.returncode == 2 or (r.returncode == 0 and ozet is None):
        print("🔴 ÖLÇÜLEMEDİ (sk_i18n_ayna) — temiz DEĞİL")
        for s in satirlar[:20]:
            print(f"   {s}")
        return 2
    if r.returncode != 0:
        print(f"🔴 SK I18N AYNASI — fark {ozet['fark'] if ozet else '?'} · hata {ozet['hata'] if ozet else '?'}")
        for s in satirlar:
            if not s.startswith("ÖZET "):
                print(f"   {s}")
        return 1
    for s in satirlar:
        if s.startswith("ⓘ"):
            print(s)
    print(f"✅ sk_i18n_ayna: EN {ozet['en']} · TR {ozet['tr']} anahtar · {ozet['grup']} grup · "
          f"fark {ozet['fark']} · yüzde kaçışlı {ozet['yuzdeKacisli']} · öz-sınav {ozet['ozSinav']} · "
          f"fazla EN {ozet['fazla']['en']} / TR {ozet['fazla']['tr']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
