#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — odul_sefer_dil_guard.py (K4, 2026-10-02)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Mutasyon YORUMA yazılmaz.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
REWARDS = UYG / "View/Main/Profile/ProfileSubViews/RewardsView.swift"
SERVIS = UYG / "Service/BackendService/RewardService.swift"
SEFER = UYG / "Components/Sefer/SeferView.swift"
TR = UYG / "Localization/tr.lproj/Localizable.strings"
TR_SEFER = UYG / "Localization/tr.lproj/Sefer.strings"
NOBET = Path(__file__).with_name("odul_sefer_dil_guard.py")

MUTASYONLAR = [
    ("M1 başlık sabit İngilizceye döner", "D1", REWARDS,
     'Text(AppLocale.t("rewards.title"))', 'Text("REWARDS")'),
    ("M2 PLAYERS etiketi literal", "D1", REWARDS,
     'infoChip(label: AppLocale.t("rewards.info.players"),', 'infoChip(label: "PLAYERS",'),
    ("M3 TR çevirisi EN'e eşit", "D2", TR,
     '"rewards.info.duration" = "SÜRE";', '"rewards.info.duration" = "DURATION";'),
    ("M4 TR anahtarı düşer", "D2", TR,
     '"rewards.info.reward" = "ÖDÜL";\n', ''),
    ("M5 ödül yeniden P1X basar", "D3", SERVIS,
     "        return dolar\n", '        return dolar + " P1X"\n'),
    ("M6 Sefer saatlik oran P1X literal", "D4", SEFER,
     'Text(verbatim: SeferDolar.saatlik(b.saatlikP1x))',
     'Text(verbatim: TrueScale.exact(b.saatlikP1x) + " P1X/h")'),
    ("M7 Sefer toplam çipi .p1x birimi", "D4", SEFER,
     "SKParaCipi(deger: SeferDolar.metin(toplamP1x), birim: .yok,",
     "SKParaCipi(deger: TrueScale.exact(toplamP1x), birim: .p1x,"),
    ("M8 TR Sefer tablosundan perHour düşer", "D5", TR_SEFER,
     '"sefer.rate.perHour" = "%@/sa";\n', ''),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=KOK)
    return r.returncode, r.stdout


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main():
    rc, cikti = kos()
    if rc != 0:
        print("🔴 KONTROL: nöbet mutasyonsuz ağaçta yeşil değil —\n" + cikti)
        return 1
    gecen = 0
    for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
        once = sha(dosya)
        metin = dosya.read_text(encoding="utf-8")
        if eski not in metin:
            print("🔴 %s: bozulacak metin kaynakta YOK — sınav bayat." % ad)
            continue
        try:
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos()
        finally:
            dosya.write_text(metin, encoding="utf-8")
        if sha(dosya) != once:
            print("🔴 %s: kaynak geri konamadı!" % ad)
            return 1
        if rc == 1 and (yasa + " ") in cikti:
            gecen += 1
            print("✅ %s → KIRMIZI (%s)" % (ad, yasa))
        else:
            print("🔴 %s → nöbet %s yasasını YAKALAMADI (rc=%d)\n%s" % (ad, yasa, rc, cikti))
    rc, _ = kos()
    print("── %d/%d mutasyon kırmızı · geri yüklemede nöbet %s"
          % (gecen, len(MUTASYONLAR), "YEŞİL" if rc == 0 else "KIRMIZI"))
    return 0 if gecen == len(MUTASYONLAR) and rc == 0 else 1


_kod = main()
sys.exit(_kod)
