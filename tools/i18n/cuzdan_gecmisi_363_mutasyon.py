#!/usr/bin/env python3
"""cuzdan_gecmisi_363_guard MUTASYON SINAVI (iOS Blok 363, DERSLER KARAR 115 S3).

Her bilinçli bozma 🔴, kontroller ✅. iOS dosyaları bayt bayt geri yazılır;
Server dosyaları ASLA yazılmaz: dört Server kaynağı geçici bir kopyaya alınır
ve nöbet o kopyaya `CHW_SERVER` ile bakar (kaynak kök `SK_SUNUCU_WORKTREE`).
Kullanım: SK_SUNUCU_WORKTREE=Server-kunye-ucu-313 python3 tools/i18n/cuzdan_gecmisi_363_mutasyon.py
"""
from __future__ import annotations

import os
import pathlib
import shutil
import subprocess
import sys
import tempfile

KOK = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

NOBET = KOK / "tools" / "i18n" / "cuzdan_gecmisi_363_guard.py"
DEFTER = KOK / "tools" / "i18n" / "karar110_onaysiz_tr.txt"
UYG = KOK / "CryptoHighway"
SERVIS = UYG / "SK" / "Uyanis" / "SKUyanisCuzdanServisi.swift"
GORUNUM = UYG / "SK" / "Uyanis" / "SKUyanisCuzdanHareketleri.swift"
SAHNE = UYG / "SK" / "Uyanis" / "SKUyanisBaglantiSahnesi.swift"
METIN = UYG / "SK" / "Uyanis" / "SKUyanisMetin.swift"
EN = UYG / "Localization" / "en.lproj" / "SKUyanis.strings"
TR = UYG / "Localization" / "tr.lproj" / "SKUyanis.strings"
BILGI_EN = UYG / "SK" / "Bilgi" / "icerik" / "wallet.icerik.json"
SRV_DOSYALAR = ("src/features/sk-cuzdan/cuzdan.service.ts", "src/features/memoryCore/economy.service.ts",
                "src/content/sk/info/wallet.icerik.json", "src/content/sk/info-tr/wallet.icerik.tr.json")
SRV_CUZDAN, SRV_EKONOMI, SRV_BILGI_EN, SRV_BILGI_TR = SRV_DOSYALAR

# (ad, hedef, eski, yeni, beklenen kırmızı). hedef: Path (iOS) ya da "srv:<göreli>" (kopya).
MUTASYON = [
    ("M1 DTO `activity` alanı düşer (D1)", SERVIS,
     "    let activity: [SKCuzdanHareketDTO]?\n", "    let activity: [SKCuzdanHareketDTO]\n", True),
    ("M2 DTO alan adı Server'dan sapar usdCents → usd (D1)", SERVIS,
     "    let usdCents: Int\n    let gold: Int\n    let items: [SKCuzdanKalemDTO]",
     "    let usd: Int\n    let gold: Int\n    let items: [SKCuzdanKalemDTO]", True),
    ("M3 kalem DTO alanı quantity → qty (D1)", SERVIS,
     "    let itemCode: String\n    let quantity: Int", "    let itemCode: String\n    let qty: Int", True),
    ("M4 EN etiket LFA_HARVEST düşer (E1 + W1)", EN,
     '"uyanis.cuzdan.hareket.LFA_HARVEST" = "Laser Yield";', '"uyanis.cuzdan.hareket.LFA_HARVESTX" = "Laser Yield";', True),
    ("M5 TR etiket web sözünden sapar (W1 + K1)", TR,
     '"uyanis.cuzdan.hareket.SK_STARTER_PACK" = "Başlangıç paketi";',
     '"uyanis.cuzdan.hareket.SK_STARTER_PACK" = "Starter paketi";', True),
    ("M6 enYedek EN tablodan sapar (Y1)", METIN,
     '        "uyanis.cuzdan.hareket.LFA_HARVEST": "Laser Yield",', '        "uyanis.cuzdan.hareket.LFA_HARVEST": "Laser yield",', True),
    ("M7 iz türüne etiket yazılır (E1)", EN,
     '"uyanis.cuzdan.hareket.diger" = "Game activity";',
     '"uyanis.cuzdan.hareket.diger" = "Game activity";\n"uyanis.cuzdan.hareket.TRIAL_GRANT" = "Trial";', True),
    ("M8 görünümde oyuncu literali (L1)", GORUNUM,
     "                Text(SKUyanisMetin.t(\"uyanis.cuzdan.hareket.bos\"))",
     "                Text(verbatim: \"No activity yet.\")", True),
    ("M18 boş hâl sembolsüz, dalın içine çizilir (S1 + tek_bos_durum)", GORUNUM,
     "                    emptyState\n", "                    Text(SKUyanisMetin.t(\"uyanis.cuzdan.hareket.bos\"))\n", True),
    ("M9 görünüm bilinmeyen türe yedek vermez (L1)", GORUNUM,
     'return SKUyanisMetin.enYedek[a] != nil ? a : "uyanis.cuzdan.hareket.diger"', "return a", True),
    ("M10 sheet bölümü çizmez (S1)", SAHNE,
     "                SKUyanisCuzdanHareketleri()\n", "                EmptyView()\n", True),
    ("M11 görünüm OFFLINE hâlini kaybeder (S1)", GORUNUM,
     "SKM3KokDurumu.offline.metin)))", "SKM3KokDurumu.kapali.metin)))", True),
    # Blok 390 (bakım): Server 361 indi, ayna yazıldı (Birleşim 1022) → SERVER_ONCE istisnası
    # kapandı. Çapalar yeni gerçeğe taşındı: iOS ve Server aynı KARAR 115 cümlesini taşır;
    # iki taraftan hangisi tek başına değişirse I1 (iOS ≠ Server kökü) yanar.
    ("M12 iOS ⓘ wallet.activity elle değişir (I1)", BILGI_EN,
     '"nedir": "Every change the game ledger records to your balances, newest first."',
     '"nedir": "Every change to your balances, newest first."', True),
    ("M13 Server kökü ⓘ cümlesini değiştirir, iOS aynası yazılmamış (I1)", "srv:" + SRV_BILGI_EN,
     '"nedir": "Every change the game ledger records to your balances, newest first."',
     '"nedir": "Every change to your game balances, newest first."', True),
    ("M14 Server enum'una yeni tür gelir, iOS etiketi yok (E1)", "srv:" + SRV_EKONOMI,
     "  | 'SK_COIN_KASA_SELL';", "  | 'SK_COIN_KASA_SELL'\n  | 'SK_YENI_TUR';", True),
    ("M15 Server activity sözleşmesi alan ekler (D1)", "srv:" + SRV_CUZDAN,
     "    createdAt: string;\n  }>;", "    createdAt: string;\n    source: string;\n  }>;", True),
    ("M16 onay 64 satırı deftere döner (K1 ONAY64 ters kural)", DEFTER,
     "# Onay 64 ters kural ONAY64 (cuzdan_gecmisi_363_guard K1). Defter 0 satır.\n",
     "# Onay 64 ters kural ONAY64 (cuzdan_gecmisi_363_guard K1). Defter 0 satır.\n"
     "CryptoHighway/Localization/tr.lproj/SKUyanis.strings\tuyanis.cuzdan.hareket.EVENT_REWARD\tCanlı Etkinlikler ödülü\n", True),
    ("M19 onay 63 satırı deftere döner (K1 ONAY63 ters kural)", DEFTER,
     "# Onay 64 ters kural ONAY64 (cuzdan_gecmisi_363_guard K1). Defter 0 satır.\n",
     "# Onay 64 ters kural ONAY64 (cuzdan_gecmisi_363_guard K1). Defter 0 satır.\n"
     "CryptoHighway/Localization/tr.lproj/SKUyanis.strings\tuyanis.cuzdan.hareket.LFA_HARVEST\tLaser Verimi\n", True),
    ("M23 onay 64 değeri çividen sapar (K1 ONAY64 + W1 web 642364c)", TR,
     '"uyanis.cuzdan.hareket.SK_M4_COSMETIC" = "Kozmetik ödülü";', '"uyanis.cuzdan.hareket.SK_M4_COSMETIC" = "Kozmetik ödülleri";', True),
    ("M20 onaylı TR değer çividen sapar, web ölçmez (K1 ONAY63)", TR,
     '"uyanis.cuzdan.hareketler" = "HAREKETLER";', '"uyanis.cuzdan.hareketler" = "HAREKETLERİN";', True),
    ("M17 web 5e97147'de adlanan eski IOS_EK türü sapar (W1 web 642364c)", EN,
     '"uyanis.cuzdan.hareket.SK_TRAIN_REWARD" = "Train reward";', '"uyanis.cuzdan.hareket.SK_TRAIN_REWARD" = "Train payout";', True),
    ("M21 EN onay 63 §B-3 satırı eski web baytına döner (W1 web 642364c + Y1)", EN,
     '"uyanis.cuzdan.hareket.EVENT_REWARD" = "Live Events reward";', '"uyanis.cuzdan.hareket.EVENT_REWARD" = "Live Event reward";', True),
    ("M22 TR onaylı §B satırı eski söze döner (W1 web 642364c + K1 ONAY64)", TR,
     '"uyanis.cuzdan.hareket.SK_LEGEND_SHIELD" = "Günlük kalkan";',
     '"uyanis.cuzdan.hareket.SK_LEGEND_SHIELD" = "Satoshi\'s Keyboard kalkanı";', True),
    # Ayna tazeleme (10-16, web 642364c): nöbetin kendi web aynası eski baytına döner → 🔴 (eski ayna yeni baytla ölçülemez).
    ("M24 ayna TRADE_SETTLEMENT eski web TR baytına döner (W1)", NOBET,
     "    'TRADE_SETTLEMENT': ('Trade settlement', 'İşlem kapanışı'),",
     "    'TRADE_SETTLEMENT': ('Trade settlement', 'Trade kapanışı'),", True),
    ("M25 ayna EVENT_REWARD 900e486 baytına döner (W1 EN + TR)", NOBET,
     "    'EVENT_REWARD': ('Live Events reward', 'Canlı Etkinlikler ödülü'),",
     "    'EVENT_REWARD': ('Live Event reward', 'Canlı Etkinlik ödülü'),", True),
    ("M26 web'in adladığı tür IOS_EK'e geri yazılır (W1 IOS_EK artık web'de)", NOBET,
     "    'SEFER_KALIBRASYON': ('Outbound calibration', 'Gidiş kalibrasyonu'),\n}",
     "    'SEFER_KALIBRASYON': ('Outbound calibration', 'Gidiş kalibrasyonu'),\n"
     "    'SK_TRAIN_REWARD': ('Train reward', 'Train ödülü'),\n}", True),
    # Blok 433-I: SEFER_KALIBRASYON (web'de yok, IOS_EK) etiketi TR tabloda sapar → IOS_EK + K1 bayat.
    ("M26b SEFER_KALIBRASYON TR etiketi sapar (W1 IOS_EK + K1)", TR,
     '"uyanis.cuzdan.hareket.SEFER_KALIBRASYON" = "Gidiş kalibrasyonu";',
     '"uyanis.cuzdan.hareket.SEFER_KALIBRASYON" = "Sefer ayarı";', True),
    # Onay 69 D-2 (orkestra KARARI): bölümün 404 hâli bayrak-kapalı sözü; bağlama kartı kendi sözünü korur.
    ("M27 bölümün 404 hâli bağlama sözüne döner (S1 onay 69 D-2)", GORUNUM,
     "(servis.kapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin)",
     "(servis.kapali ? SKUyanisMetin.t(\"uyanis.cuzdan.kapali\") : SKM3KokDurumu.offline.metin)", True),
    ("M28 sınır: bağlama kartı da bayrak-kapalı sözüne geçer (S1 onay 69 D-2)", SAHNE,
     "(servis.kapali ? SKUyanisMetin.t(\"uyanis.cuzdan.kapali\") : SKM3KokDurumu.offline.metin)",
     "(servis.kapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin)", True),
    ("C1 görünümde yorum değişir (kontrol)", GORUNUM,
     "//  M0 `frag.wallet` › ACTIVITY kartı", "//  M0 `frag.wallet` › ACTIVITY kartı (kontrol)", False),
    ("C2 TR etiket web baytıyla aynı kalır, defter aynı (kontrol)", TR,
     '"uyanis.cuzdan.hareket.SK_GIFT_SEND" = "Hediye gönderildi";', '"uyanis.cuzdan.hareket.SK_GIFT_SEND" = "Hediye gönderildi";\n', False),
]


def kos(kopya: pathlib.Path) -> int:
    env = {k: v for k, v in os.environ.items() if k != "SK_SUNUCU_WORKTREE"}
    env["CHW_SERVER"] = str(kopya)
    return subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True).returncode


def main() -> int:
    kaynak = ortak_kok("ev")
    with tempfile.TemporaryDirectory() as d:
        kopya = pathlib.Path(d)
        for g in SRV_DOSYALAR:
            (kopya / g).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(kaynak / g, kopya / g)
        if kos(kopya):
            print("🔴 taban kırmızı — mutasyon koşulmaz")
            return 1
        hata, gecen = [], 0
        for ad, hedef, eski, yeni, kirmizi in MUTASYON:
            dosya = kopya / hedef[4:] if isinstance(hedef, str) else hedef
            asil = dosya.read_bytes()
            metin = asil.decode("utf-8")
            if metin.count(eski) != 1:
                hata.append(f"{ad}: çapa {metin.count(eski)} kez (1 olmalı)")
                continue
            try:
                dosya.write_text(metin.replace(eski, yeni), encoding="utf-8")
                sonuc = kos(kopya)
            finally:
                dosya.write_bytes(asil)
            if sonuc == kirmizi:
                gecen += 1
                print(f"  ✓ {ad} → {'🔴' if sonuc else '✅'}")
            else:
                hata.append(f"{ad}: beklenen {'🔴' if kirmizi else '✅'}, çıkan {'🔴' if sonuc else '✅'}")
        if kos(kopya):
            hata.append("geri alma sonrası nöbet kırmızı")
    kirmizi_n = sum(1 for m in MUTASYON if m[4])
    if hata:
        print(f"🔴 cuzdan_gecmisi_363 mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ cuzdan_gecmisi_363 mutasyon {gecen}/{len(MUTASYON)} "
          f"({kirmizi_n} kırmızı + {len(MUTASYON) - kirmizi_n} kontrol yeşil; geri alma sonrası ✅)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
