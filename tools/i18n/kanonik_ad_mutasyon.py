#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — kanonik_ad_guard.py ayna istisnası (dalga-9, 2026-10-03)

İstisna gevşetme olmasın: (1) iOS'un kendi yeni ihlali yine kırmızı, (2) istisna
değeri değişirse istisna bayat → kırmızı, (3) istisna başka bir anahtarı örtmez.
Kaynak her mutasyondan sonra baytı baytına geri konur (SHA).
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
TR = KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
TR_UY = KOK / "CryptoHighway/Localization/tr.lproj/SKUyanis.strings"
NOBET = Path(__file__).with_name("kanonik_ad_guard.py")

MUTASYONLAR = [
    # KARAR 59 (n): Leaderboard kanonik listeden çıktı → çıpa Trade (10-08).
    # KARAR 103 (a)(b): Trade de çıktı (TR «İşlem» kural) → çıpa Gold (iOS Blok 266 eki 3).
    ("M1 iOS'un kendi yeni ihlali (Gold → Altın)", "ihlal > taban", TR,
     '"Gold" = "Gold";', '"Gold" = "Altın";'),
    # KARAR 103 a/b (iOS Blok 345): Trade de listeden çıktı → çıpa Core.
    ("M1b iOS'un kendi yeni ihlali (Core → Çekirdek)", "ihlal > taban", TR,
     '"Core" = "Core";', '"Core" = "Çekirdek";'),
    # dalga-10a: Server düzeltti, istisna silindi → eski çeviri geri gelirse artık örtülmez
    ("M2 kapanan istisnanın değeri geri gelir (Günlük Seri)", "ihlal > taban", TR,
     # c86bf2cf0: TR kök etiketi büyük harfe döndü (DAILY STREAK) → çapa yeni değerde (#518)
     '"sk.train.etiket.seri" = "DAILY STREAK";', '"sk.train.etiket.seri" = "Günlük Seri";'),
    # iOS Blok 137: küme 10-08'den beri dolu (set merdiveni) → çapa `{}` kayboldu ve M3
    # sessizce "sınav bayat" oldu; çapa kümenin açılışına taşındı.
    ("M3 tutmayan istisna eklenir → bayat", "AYNA İSTİSNASI BAYAT", NOBET,
     "AYNA_ISTISNASI = {\n",
     "AYNA_ISTISNASI = {\n    (\"sk.train.etiket.seri\", \"Günlük Seri\"),\n"),
    ("M4 aynı değer başka anahtarda istisnadan yararlanamaz", "ihlal > taban", TR,
     '"Core" = "Core";', '"Core" = "Günlük Seri";'),
    # KARAR 60 (d) · dil-rol: kapsam SKUyanis.strings'e genişledi
    ("M5 uyanış Daily Streak yine Günlük Seri", "ihlal > taban", TR_UY,
     '"uyanis.arcade.seri" = "Gün %@ · Daily Streak başladı";', '"uyanis.arcade.seri" = "Gün %@ · Günlük Seri başladı";'),
    # KARAR 57 (d) · iOS Blok 137: Keyboard listeden çıktı, mandal 6. Geri konursa eşya
    # rolündeki doğru "klavye"ler yeniden ihlal sayılır → mandal tutar (kırmızı).
    ("M6 Keyboard yeniden kanonik", "ihlal > taban", NOBET,
     "    'Forge', 'CODEX',\n", "    'Keyboard', 'Forge', 'CODEX',\n"),
    # iOS Blok 224 · GÖÇ EŞİ: yeni nokta anahtar eskiden ayrışırsa ya da eski satır
    # giderse eş bayatlar; eş tutmayan anahtara eklenemez.
    ("M7 göç eşi eski satırdan ayrışır", "GÖÇ EŞİ BAYAT", TR,
     '"terminal.order.placed" = "Emir Verildi!\\nAçık Emirler\'de görebilirsin.";',
     '"terminal.order.placed" = "Emir Verildi!\\nAçık Emirlerde görebilirsin.";'),
    ("M8 göç eşinin eski satırı silinir", "GÖÇ EŞİ BAYAT", TR,
     '"Order Placed!\\n You can view it in Open Orders" = ',
     '"mut.silindi" = '),
    ("M9 tutmayan göç eşi eklenir → bayat", "GÖÇ EŞİ BAYAT", NOBET,
     'GOC_ESI = {\n', 'GOC_ESI = {\n    "Trade": "Orders",\n'),
    # KARAR 103 a/b · iOS Blok 345: Trade listeden çıktı. Geri konursa `page.trade` «İşlem» yeniden
    # ihlal sayılır → mandal tutar (kırmızı).
    ("M10 Trade yeniden kanonik", "ihlal > taban", NOBET,
     "    'Forge', 'CODEX',\n", "    'Trade', 'Forge', 'CODEX',\n"),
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
    for ad, iz, dosya, eski, yeni in MUTASYONLAR:
        once = sha(dosya)
        metin = dosya.read_text(encoding="utf-8")
        if metin.count(eski) != 1:
            print("🔴 %s: bozulacak metin kaynakta tek değil (%d) — sınav bayat." % (ad, metin.count(eski)))
            continue
        try:
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos()
        finally:
            dosya.write_text(metin, encoding="utf-8")
        if sha(dosya) != once:
            print("🔴 %s: kaynak geri konamadı!" % ad)
            return 1
        if rc == 1 and iz in cikti:
            gecen += 1
            print("✅ %s → KIRMIZI (%s)" % (ad, iz))
        else:
            print("🔴 %s → nöbet YAKALAMADI (rc=%d)\n%s" % (ad, rc, cikti))
    rc, _ = kos()
    print("── %d/%d mutasyon kırmızı · geri yüklemede nöbet %s"
          % (gecen, len(MUTASYONLAR), "YEŞİL" if rc == 0 else "KIRMIZI"))
    return 0 if gecen == len(MUTASYONLAR) and rc == 0 else 1


# Keşif deseni bilerek tek parça yazılmaz (kaynağı yazan betik nöbet değildir;
# emsal `tools/numbers/history_para_mutasyon.py`).
_kod = main()
sys.exit(_kod)
