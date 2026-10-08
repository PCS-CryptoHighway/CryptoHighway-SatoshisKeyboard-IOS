#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""WHAT REMAINS — MUTASYON SINAVI (nobet DEGIL, kosucu).

Bu betik `sifirlanmayan_defter_icerik_guard.py` nobetinin GERCEKTEN isirip
isirmadigini olcer. Yesil bir nobet, hicbir sey olcmeyen bir nobetle AYNI
sekle sahiptir; aradaki farki yalnizca mutasyon gosterir.

KURALLAR
========
· Her mutasyon KENDI yasasini kirar; nobet o yasanin adiyla KIRMIZI yanmali.
· KONTROL ornekleri (zararsiz duzenlemeler) YESIL kalmali — bir nobet her
  degisiklige kirmizi yaniyorsa olctugu sey icerik degil, dosyanin kendisidir.
· YEDEK ONCE DISKE yazilir. `finally` oldurulen surecte KOSMAZ; bu yuzden
  kosucu her acilista once "yarim kalmis mutasyon" arar ve geri sarar.

⚠ Bu dosya kesif desenini (nobet imzasi) TASIMAZ: `tools/nobetler.sh` onu
  nobet sanip PARALEL kosturursa okudugu dosyayi oyar. Cikis `raise
  SystemExit(...)` ile yapilir.
"""
from __future__ import annotations

import datetime
import shutil
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
PAKET = KOK / "ContentPacks" / "sifirlanmayan-defter"

JSON_YOLU = PAKET / "sifirlanmayan-defter-icerik.json"
EN_YOLU = PAKET / "WhatRemains.en.strings.pending"
TR_YOLU = PAKET / "WhatRemains.tr.strings.pending"
NOBET = KOK / "tools" / "numbers" / "sifirlanmayan_defter_icerik_guard.py"

HEDEFLER = [JSON_YOLU, EN_YOLU, TR_YOLU]
YEDEK_KOK = KOK / "reports" / "sifirlanmayan-defter-yedek"
KARNE_KOK = KOK / "reports"

# (ad, beklenen yasa, dosya, eski metin, yeni metin)
# Beklenen yasa = KIRMIZI ciktida ADIYLA gecmesi gereken yasa.
MUTASYONLAR = [
    ("M01 AYNA — basamak adi sunucudan ayrisir", "Y2 AYNA", JSON_YOLU,
     '"adEn": "THE HAND LEARNS"', '"adEn": "THE HAND LEARNED"'),

    ("M02 KAZANILAN!=SATIN — yuzeye satilabilir oge girer", "Y3 KAZANILAN!=SATIN", JSON_YOLU,
     '"satinAlinabilirOgeSayisi": 0', '"satinAlinabilirOgeSayisi": 1'),

    ("M03 SATILMAZ — JSON'a fiyat ANAHTARI doger", "Y4 SATILMAZ", JSON_YOLU,
     '"omurToplami": 28750', '"fiyat": 99,\n  "omurToplami": 28750'),

    ("M04 P1X ASLA — bir basamak P1X oder", "Y5 P1X ASLA", JSON_YOLU,
     '"odulGold": 500,\n      "odulP1x": 0', '"odulGold": 500,\n      "odulP1x": 100'),

    ("M05 BIRIM ODUL — beyan hesapla tutmaz", "Y6 BIRIM ODUL DUSER", JSON_YOLU,
     '"birimBasinaOdul": 5.0', '"birimBasinaOdul": 7.0'),

    ("M06 MERDIVEN — esikler kesin artmaz", "Y7 MERDIVEN", JSON_YOLU,
     '"kod": "CHAINS_250",\n      "sayac": "CHAINS",\n      "esik": 250',
     '"kod": "CHAINS_250",\n      "sayac": "CHAINS",\n      "esik": 40'),

    # basamak satiri artik JSON'da (`satirEn`, sunucu katalogunun aynasi); .strings'te yok (2026-10-02)
    ("M07 SAHTE ACILIYET — gorunen metne aciliyet dili girer", "Y8 SAHTE ACILIYET", JSON_YOLU,
     'Fifty chains stand. The motion is yours now',
     'Hurry — last chance. Fifty chains stand. The motion is yours now'),

    ("M08 ERTELEME — telafi urunu dili girer", "Y9 ERTELEME YOK", EN_YOLU,
     '"whatRemains.state.locked" = "Not reached yet.";',
     '"whatRemains.state.locked" = "Not reached yet. Use a streak freeze.";'),

    ("M09 SAKINLESTIRME — TME tonu kirilir", "Y10 SAKINLESTIRME YOK", TR_YOLU,
     '"whatRemains.state.locked" = "Henüz ulaşılmadı.";',
     '"whatRemains.state.locked" = "Henüz ulaşılmadı, merak etme.";'),

    ("M10 LFA DONUK — combo'ya dolayli etki beyan edilir", "Y11 LFA DONUK", JSON_YOLU,
     '"combo": "yok"', '"combo": "dolaylı"'),

    ("M11 HAREKET — URETILDI ama kare butcesi bos", "Y12 HAREKET KUNYESI", JSON_YOLU,
     '"kareButcesi": "Yeni maliyet YOK:', '"kareButcesi": "", "_eski": "Yeni maliyet YOK:'),

    ("M12 HAREKET — surekli surucu (repeatForever) acilir", "Y12 HAREKET KUNYESI", JSON_YOLU,
     '"repeatForever": false,\n      "onDisappear": false,\n      "disablesAnimations": true,\n      "parkSebebi": "Ana iş parçacığı',
     '"repeatForever": true,\n      "onDisappear": false,\n      "disablesAnimations": true,\n      "parkSebebi": "Ana iş parçacığı'),

    ("M13 DIL PARITESI — TR'de bir anahtar kaybolur", "Y13 DIL PARITESI", TR_YOLU,
     '"whatRemains.section.rungs" = "NELERİ ÖDÜYOR";', ''),

    ("M14 [K] — doktrin damgasi TR'de cevrilir", "Y13 DIL PARITESI", TR_YOLU,
     '"whatRemains.rung.CHAINS_16000.title" = "STILL HERE";',
     '"whatRemains.rung.CHAINS_16000.title" = "HÂLÂ BURADA";'),

    ("M15 KOMSU — ortak esik beyandan dusurulur", "Y14 KOMSU CAKISMASI", JSON_YOLU,
     '"ortakEsikler": [\n        50,\n        1000\n      ]', '"ortakEsikler": [\n        50\n      ]'),

    ("M16 KOMSU — kutlama tetigi VARIS'a cekilir", "Y14 KOMSU CAKISMASI", JSON_YOLU,
     '"kutlama_tetigi": "TOPLAMA"', '"kutlama_tetigi": "VARIS"'),

    ("M17 UX — hedef alani 44pt altina duser", "Y15 UX", JSON_YOLU,
     '"minHedefPt": 44', '"minHedefPt": 30'),

    ("M18 UX — ana yol 2 dokunusu asar", "Y15 UX", JSON_YOLU,
     '"dokunusSayisi": 2', '"dokunusSayisi": 4'),

    ("M19 KANALSIZ ICERIK — bir sayacin kanali silinir", "Y1 KANALSIZ ICERIK", JSON_YOLU,
     '"kanal": "LFA Omegatsu zinciri",\n      "kaynakAlani": "UserMissionProgress.totalExecutions"',
     '"kanal": "",\n      "kaynakAlani": "UserMissionProgress.totalExecutions"'),

    # 🔴 Bu mutasyon ilk kosumda KACTI ve gercek bir nobet deligi buldu:
    #    yasak sozcugu cop bir sozcukle degistirmek listeyi "dolu" birakiyor,
    #    vakum kapisi (yalniz BOS listeyi arar) gormuyordu. Cozum bir yorum
    #    degil bir YASA oldu: sozlukler sunucu kanonuna civilendi.
    ("M20 SOZLUK — yasak sozcuk sessizce budanir (liste dolu kalir)", "Y8/Y9 SOZLUK AYNASI", JSON_YOLU,
     '"sahte_aciliyet": [\n      "last chance"', '"sahte_aciliyet": [\n      "_cop_"'),

    ("M21 VAKUM — erteleme sozlugu tumden bosaltilir", "Y0 VAKUM", JSON_YOLU,
     '"erteleme_kolayligi": [\n      "streak freeze",\n      "seri dondur",\n      "telafi jetonu",\n      "makeup token"\n    ]',
     '"erteleme_kolayligi": []'),
]

# Zararsiz duzenlemeler — nobet bunlara KIRMIZI yanmamali.
KONTROLLER = [
    ("K1 gerekce prozasi degisir (yuk tasimayan alan)", JSON_YOLU,
     "Ölü içerik yazmaktansa eksik yazıldı.", "Eksik yazmak, ölü yazmaktan iyidir."),

    ("K2 KOPYALANMAYACAKLAR gerekcesi yeniden yazilir", JSON_YOLU,
     "Loot box/gacha YOK.", "Gacha ya da loot box YOK."),

    ("K3 token aynasina zararsiz bir satir eklenir", JSON_YOLU,
     '"brandMuted": "CryptoHighway/Extensions&Enums/Color.swift"',
     '"brandMuted": "CryptoHighway/Extensions&Enums/Color.swift",\n    "textPrimary": "CryptoHighway/Extensions&Enums/Color.swift"'),

    # 🔴 EN ONEMLI KONTROL: icerik yoklugu ADIYLA anar ("no purchase shortened
    #    it"). Nobet o cumleye kirmizi yanarsa duzeltme yolu cumleyi
    #    ZAYIFLATMAK olurdu — yani nobet icerigin kendisine karsi calisirdi.
    #    (2026-10-02) Basamak satirlari artik JSON'da ve sunucu aynasi (Y2):
    #    orada bir harf degisirse AYNA haklı olarak kirmizi. Ayni soru
    #    aynalanmayan gorunen bir dizede sorulur.
    ("K4 gorunen dize yoklugu ADIYLA anar (purchase/streak shield)", EN_YOLU,
     '"whatRemains.state.locked" = "Not reached yet.";',
     '"whatRemains.state.locked" = "Not reached yet. No streak shield protects this and no purchase shortens it.";'),
]


def yedekle() -> None:
    YEDEK_KOK.mkdir(parents=True, exist_ok=True)
    for h in HEDEFLER:
        shutil.copy2(h, YEDEK_KOK / h.name)


def geri_sar() -> None:
    for h in HEDEFLER:
        y = YEDEK_KOK / h.name
        if y.is_file():
            shutil.copy2(y, h)


def nobet_kos() -> tuple[int, str]:
    p = subprocess.run(
        [sys.executable, str(NOBET)],
        capture_output=True, text=True, cwd=str(KOK),
    )
    return p.returncode, (p.stdout + p.stderr)


def uygula(yol: Path, eski: str, yeni: str) -> bool:
    govde = yol.read_text(encoding="utf-8")
    if eski not in govde:
        return False
    yol.write_text(govde.replace(eski, yeni, 1), encoding="utf-8")
    return True


def main() -> int:
    # ── CRASH KURTARMA: yarim kalmis bir kosum varsa once geri sar ─────────
    if YEDEK_KOK.is_dir():
        print("⚠ onceki kosumdan yedek bulundu — dosyalar geri sariliyor")
        geri_sar()

    yedekle()
    satirlar: list[str] = []
    basarisiz = 0

    kod, cikti = nobet_kos()
    m0 = "YESIL" if kod == 0 else "KIRMIZI"
    satirlar.append(f"M0  (mutasyonsuz taban)                              → {m0}")
    satirlar.append(f"    {cikti.strip().splitlines()[0] if cikti.strip() else '(cikti yok)'}")
    if kod != 0:
        satirlar.append("🔴 TABAN KIRMIZI — mutasyon sinavi anlamsiz, durduruldu.")
        basarisiz += 1
        geri_sar()
        shutil.rmtree(YEDEK_KOK, ignore_errors=True)
        return 1

    satirlar.append("")
    satirlar.append("── MUTASYONLAR (her biri KENDI yasasini kirmali) ──────────────────────")
    for ad, yasa, yol, eski, yeni in MUTASYONLAR:
        if not uygula(yol, eski, yeni):
            satirlar.append(f"✕ {ad}")
            satirlar.append(f"    CAPA BULUNAMADI ({yol.name}) — mutasyon UYGULANAMADI, kanit YOK")
            basarisiz += 1
            geri_sar()
            continue
        kod, cikti = nobet_kos()
        geri_sar()
        if kod == 0:
            satirlar.append(f"✕ {ad}")
            satirlar.append(f"    NOBET YESIL KALDI — {yasa} ISIRMIYOR")
            basarisiz += 1
            continue
        if yasa not in cikti:
            satirlar.append(f"✕ {ad}")
            satirlar.append(f"    KIRMIZI ama BEKLENEN YASA YOK ({yasa}) — baska bir yasa yakalamis")
            basarisiz += 1
            continue
        ilgili = [s.strip() for s in cikti.splitlines() if yasa in s]
        satirlar.append(f"✅ {ad}")
        satirlar.append(f"    → {yasa} KIRMIZI · {ilgili[0][:110] if ilgili else ''}")

    satirlar.append("")
    satirlar.append("── KONTROLLER (zararsiz duzenleme → YESIL kalmali) ────────────────────")
    for ad, yol, eski, yeni in KONTROLLER:
        if not uygula(yol, eski, yeni):
            satirlar.append(f"✕ {ad}")
            satirlar.append(f"    CAPA BULUNAMADI ({yol.name})")
            basarisiz += 1
            geri_sar()
            continue
        kod, cikti = nobet_kos()
        geri_sar()
        if kod != 0:
            satirlar.append(f"✕ {ad}")
            ilk = [s.strip() for s in cikti.splitlines() if s.strip().startswith("✕")]
            satirlar.append(f"    NOBET KIRMIZI YANDI — zararsiz degisiklige isiriyor: {ilk[0][:110] if ilk else ''}")
            basarisiz += 1
            continue
        satirlar.append(f"✅ {ad} → YESIL kaldi")

    # ── Son durum: taban yeniden yesil mi (geri sarma gercekten oldu mu) ───
    kod, cikti = nobet_kos()
    satirlar.append("")
    satirlar.append(f"M0' (geri sarma sonrasi taban) → {'YESIL' if kod == 0 else 'KIRMIZI'}")
    if kod != 0:
        satirlar.append("🔴 GERI SARMA BASARISIZ — dosyalar mutasyonlu kalmis olabilir!")
        basarisiz += 1

    basliк = (
        f"WHAT REMAINS (sifirlanmayan defter) — MUTASYON KARNESI\n"
        f"tarih: {datetime.datetime.now().isoformat(timespec='seconds')}\n"
        f"nobet: tools/numbers/sifirlanmayan_defter_icerik_guard.py\n"
        f"mutasyon: {len(MUTASYONLAR)} · kontrol: {len(KONTROLLER)} · basarisiz: {basarisiz}\n"
        + "=" * 72 + "\n"
    )
    metin = basliк + "\n".join(satirlar) + "\n"

    KARNE_KOK.mkdir(parents=True, exist_ok=True)
    gun = datetime.date.today().isoformat()
    for hedef in (KARNE_KOK / f"sifirlanmayan-defter-mutasyon-{gun}.txt",
                  PAKET / "MUTASYON-KARNESI.txt"):
        hedef.write_text(metin, encoding="utf-8")

    print(metin)
    shutil.rmtree(YEDEK_KOK, ignore_errors=True)
    return 1 if basarisiz else 0


if __name__ == "__main__":
    raise SystemExit(main())
