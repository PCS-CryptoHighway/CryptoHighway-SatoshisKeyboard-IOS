#!/usr/bin/env python3
"""kesme_tr_317_guard MUTASYON SINAVI (iOS Blok 317, KARAR 91).

Her bilinçli bozma 🔴, kontroller ✅. iOS dosyaları bayt bayt geri yazılır;
Server dosyaları ASLA yazılmaz: iki Server içerik dosyası geçici bir kopyaya
alınır ve nöbet o kopyaya `CHW_SERVER` ile bakar (kaynak kök `SK_SUNUCU_WORKTREE`).
Kullanım: SK_SUNUCU_WORKTREE=Server-kunye-ucu-313 python3 tools/i18n/kesme_tr_317_mutasyon.py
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

NOBET = KOK / "tools" / "i18n" / "kesme_tr_317_guard.py"
LOC = KOK / "CryptoHighway" / "Localization"
TR_LOC = LOC / "tr.lproj" / "Localizable.strings"
TR_GUN = LOC / "tr.lproj" / "DayLedger.strings"
EN_GUN = LOC / "en.lproj" / "DayLedger.strings"
TR_SEFER_DICT = LOC / "tr.lproj" / "Sefer.stringsdict"
PAKET = KOK / "ContentPacks"
HAT_TR = PAKET / "hat-ocagi-strings.tr.strings"
GUN_BEKLEYEN = PAKET / "gun-defteri" / "DayLedger.tr.strings.pending"
GUN_JSON = PAKET / "gun-defteri" / "gun-defteri-icerik.json"
AV_JSON = PAKET / "av-defteri" / "av-defteri-icerik.json"
SRV_DOSYALAR = ("src/content/gun-defteri/gun-defteri.icerik.ts", "src/features/sefer/sefer.icerik.ts")
GUN_TS, SEFER_TS = SRV_DOSYALAR

# (ad, hedef, eski, yeni, beklenen kırmızı). hedef: Path (iOS) ya da "srv:<göreli>".
MUTASYON = [
    ("M1 tr.lproj değerinde ’ (K1)", TR_LOC,
     '= "Artık bu oyuncuyu', '= "Artık bu oyuncu’yu', True),
    ("M2 tr stringsdict değerinde ’ (K1)", TR_SEFER_DICT,
     "<key>one</key>\n\t\t\t<string>%1$d / %2$d zincir</string>\n\t\t\t<key>other</key>\n\t\t\t<string>%1$d / %2$d zincir</string>\n\t\t</dict>\n\t</dict>\n\t<key>",
     "<key>one</key>\n\t\t\t<string>%1$d / %2$d zincir’de</string>\n\t\t\t<key>other</key>\n\t\t\t<string>%1$d / %2$d zincir</string>\n\t\t</dict>\n\t</dict>\n\t<key>", True),
    ("M3 ContentPacks TR tablo değerinde ’ (K2)", HAT_TR,
     '"identity.depth.subtitle" = "Derinlik hattın,', '"identity.depth.subtitle" = "Derinlik hat’ın,', True),
    ("M4 bekleyen DayLedger istisnasız anahtarda ’ (K2)", GUN_BEKLEYEN,
     '"dayLedger.clock.season" = "Sezonun', '"dayLedger.clock.season" = "Sezon’un', True),
    ("M5 JSON TR alanında ’ (K3)", AV_JSON,
     '"TR": "AV DEFTERİ",', '"TR": "AV DEFTERİ’NDE",', True),
    # birleşim 1022: 253 DayLedger'ı düz ' yaptı, istisna kapandı → mutasyon ters yönde: kıvrık döner → K1 🔴
    ("M6 Gün Defteri değeri yine kıvrık ’", TR_GUN,
     '"dayLedger.clock.day" = "00:00 UTC\'de döner.";', '"dayLedger.clock.day" = "00:00 UTC’de döner.";', True),
    # Blok 391: hukuki cümle düz ' ile indi (KARAR 91), İ1 istisnası silindi → M7 ters yönü sınar.
    ("M7 hukuki cümle kıvrık ’'ye döner → K1 (istisna yok)", TR_LOC,
     "CryptoHighway'in **Kullanım Koşulları** ve **Gizlilik Sözleşmesi**'ni",
     "CryptoHighway’in **Kullanım Koşulları** ve **Gizlilik Sözleşmesi**’ni", True),
    # Blok 390 (bakım): Server Gün Defteri düz ' ile indi (Blok 336), (b) Server-aynası istisnası
    # boş → İ2 sınanacak istisna yok. Çapalar ters yöne: iOS aynası kıvrık ’'e geri dönerse 🔴.
    ("M8 bekleyen DayLedger saat aynası yine kıvrık ’ (K2)", GUN_BEKLEYEN,
     '"dayLedger.clock.week" = "Pazartesi 00:00 UTC\'de döner.";', '"dayLedger.clock.week" = "Pazartesi 00:00 UTC’de döner.";', True),
    ("M9 Gün Defteri JSON trSaat aynası yine kıvrık ’ (K3)", GUN_JSON,
     '"trSaat": "00:00 UTC\'de döner.",', '"trSaat": "00:00 UTC’de döner.",', True),
    ("C1 TR anahtar metninde ’ serbest", TR_LOC,
     '"accept_terms_and_privacy" =', '"Bu anahtar’ın metni" = "Düz değer";\n"accept_terms_and_privacy" =', False),
    ("C2 ‘…’ tırnak çifti kesme değil", HAT_TR,
     '"identity.depth.subtitle" = "Derinlik hattın,', '"identity.depth.subtitle" = "‘Derinlik’ hattın,', False),
    ("C3 EN değerinde ’ bu nöbetin dışında", EN_GUN,
     '"dayLedger.clock.season" = "Turns at the season\'s', '"dayLedger.clock.season" = "Turns at the season’s', False),  # birleşim 1022: EN düz ' (253)
    ("C4 JSON tasarım notu alanı taranmaz", GUN_JSON,
     '"parkSebebi": "\\"38/50\\" sayısını 0\'dan', '"parkSebebi": "\\"38/50\\" sayısını 0’dan', False),  # birleşim 1022: düz ' (253)
    # Blok 390: Server metni çift tırnağa geçti; kontrol aynen — Server kaynağındaki ’ iOS nöbetini yakmaz.
    ("C5 Server yorum satırı serbest", "srv:" + SEFER_TS,
     '"Sefere yollayacak', '// not’\n"Sefere yollayacak', False),
]


def kos(srv_kopya: pathlib.Path) -> bool:
    env = {k: v for k, v in os.environ.items() if k not in ("SK_SUNUCU_WORKTREE", "CHW_SERVER")}
    env["CHW_SERVER"] = str(srv_kopya)
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode != 0


def main() -> int:
    kaynak = ortak_kok("ev")
    with tempfile.TemporaryDirectory(prefix="chw-kesme-317-mut-") as d:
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
            bozuk = metin.replace(eski, yeni)
            try:
                dosya.write_text(bozuk, encoding="utf-8")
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
        print(f"🔴 kesme_tr_317 mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ kesme_tr_317 mutasyon {gecen}/{len(MUTASYON)} "
          f"({kirmizi_n} kırmızı + {len(MUTASYON) - kirmizi_n} kontrol yeşil; geri alma sonrası ✅)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
