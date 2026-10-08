#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
HATA YERİNDE — harcama/talep reddi basılan tuşun yanında (elle doğrulama K1,
2026-10-02; rol kuralı: aynı roldeki HER yer)

═══ NEDEN ═════════════════════════════════════════════════════════════════════
Caravan OFFICIAL'da Gold yetmeyince ret satırı rafın DİBİNE çiziliyordu —
sekme çubuğunun arkasında; oyuncu yalnız hata sesini duyuyordu. Aynı rolün
taraması 22 yüzey buldu: listenin başında/sonunda pankart, iki kartta birden
çizilen ortak hata, açık sheet'in altında kalan toast, hiç basılmayan hata.

═══ YASALAR ═══════════════════════════════════════════════════════════════════
  H1 YAKINLIK: tablodaki her (dosya, ret çizimi, tuş) için ret çiziminden
     sonra en geç `azami` KOD satırı içinde o tuş gelir (ya da tuştan sonra
     en geç `azami` satır içinde ret — `yon`). Ret çizimi bulunamazsa kırmızı.
  H2 PAYLAŞILAN HATA YOK: Manipulation/Token Launch görünümleri modelin ham
     ortak `model.hata`sını basmaz; her tuş `model.hataMetni(<kaynak>)` okur.
  H3 SHEET ARKASI YOK: Merchant Zone açık sheet'teyken reddi toast'a değil
     `tezgahHatasi`ne yazar; LongShortSheet ön kontrolleri toast atmaz.
  VAKUM: tablo < 24 satır ya da dosya yoksa çıkış 2.

Kullanım:  python3 tools/numbers/hata_yerinde_guard.py   · Çıkış 0/1/2
"""
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import yorumsuz  # noqa: E402

KOK = pathlib.Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"

# (ad, dosya, ret çizimi deseni, tuş deseni, azami kod satırı, yön)
#   yön "once": ret tuşun ÜSTÜNDE · "sonra": ret tuşun ALTINDA
TABLO = [
    ("Caravan BUY", "SK/Ekranlar/SKCaravanOfficial.swift",
     r"alimHatasiSatiri == satir\.itemCode", r"SKAksiyonTusu\(", 3, "once"),
    ("Kasa REVIEW", "SK/Coin/SKKasaSayfasi.swift",
     r"durumSatiri\(denetim", r"SKAksiyonTusu\(", 2, "once"),
    ("Terminal LONG/SHORT", "SK/Terminal/SKEmirPaneli.swift",
     r"^\s*durumBandi\s*$", r"SKAksiyonTusu\(etiket: AppLocale\.t\(\"sk\.terminal\.long\"", 5, "once"),
    ("Manip MARKET", "SK/Ekranlar/Manipulation/SKManipBileti.swift",
     r"hataMetni\(\.piyasa\)", r"SKPiyasaBirincilTus\(", 2, "once"),
    ("Manip CLOSE", "SK/Ekranlar/Manipulation/SKManipBileti.swift",
     r"SKPiyasaHataSatiri\(metin: hata\)", r"pozisyon\.kapat", 2, "once"),
    ("Manip LIMIT", "SK/Ekranlar/Manipulation/SKManipDefterKarti.swift",
     r"hataMetni\(\.limit\)", r"emir\.ver", 2, "once"),
    ("Manip ✕", "SK/Ekranlar/Manipulation/SKManipDefterKarti.swift",
     r"hataMetni\(\.iptal\(", r"Button \{", 9, "once"),
    ("Launch BUY", "SK/Ekranlar/Launch/SKLaunchDetayi.swift",
     r"hataMetni\(\.al\)", r"SKPiyasaBirincilTus\(", 2, "once"),
    ("Launch SELL", "SK/Ekranlar/Launch/SKLaunchDetayi.swift",
     r"hataMetni\(\.sat\)", r"canta\.sat", 4, "once"),
    ("Launch CLAIM", "SK/Ekranlar/Launch/SKLaunchDetayi.swift",
     r"hataMetni\(\.talep\)", r"lansman\.talep", 4, "once"),
    ("Launch BAG", "SK/Ekranlar/Launch/SKLaunchDetayi.swift",
     r"hataMetni\(\.lansmanCantasi\)", r"lansman\.rug", 3, "once"),
    ("Launch LAUNCH", "SK/Ekranlar/Launch/SKLaunchFormu.swift",
     r"hataMetni\(\.lansman\)", r"SKPiyasaBirincilTus\(", 2, "once"),
    ("Sefer CLAIM", "Components/Sefer/SeferView.swift",
     r"vm\.hataSeferi == s\.id", r"vm\.topla\(s\.id\)", 5, "once"),
    ("Showcase slot", "View/Main/Profile/ProfileSubViews/ShowcaseManagement.swift",
     r"cosmeticVM\.slotHatasi", r"cosmeticVM\.buySlot\(\)", 12, "sonra"),
    ("What Remains CLAIM", "Components/WhatRemains/WhatRemainsSerit.swift",
     r"vm\.hataBasamagi == k\.kod", r"vm\.topla\(k\.kod\)", 16, "sonra"),
    ("Trade delist", "View/Main/Profile/ProfileSubViews/Trade.swift",
     r"hata: storeItemsVM\.deleteStoreItemError", r"deleteStoreItem\(id:", 4, "once"),
    ("Merchant Zone delist", "View/Main/Terminal/TerminalCaravanView.swift",
     r"hata: tezgahHatasi", r"deleteStoreItem\(id:", 6, "once"),
    ("LongShort ön kontrol", "NewComponents/Terminal/LongShortSheet/LongShortSheet.swift",
     r"if let red = onKontrolReddi", r"CustomButton\(", 18, "once"),
    ("Store Gold paketi", "View/Main/Purchase/PurchaseScreen.swift",
     r"caravanTopupsVM\.errorItemID == pack\.id", r"caravanTopupsVM\.buyItem\(pack\)", 30, "sonra"),
    ("Clash JOIN/LEAVE", "View/Main/Clash/ClashLobbyView.swift",
     r"vm\.hataKaynagi == \.kuyruk", r"vm\.kuyrugaGir\(\)", 6, "sonra"),
    ("Rift ENTER", "View/Main/Rift/RiftView.swift",
     r"vm\.hataKaynagi == \.giris", r"vm\.odaKur\(", 4, "sonra"),
    ("Rift MINE/START", "View/Main/Rift/RiftView.swift",
     r"vm\.hataKaynagi == \.kaz \|\| vm\.hataKaynagi == \.basla", r"vm\.basla\(\)", 5, "sonra"),
    ("Daily Return CLAIM", "Components/DailyReturn/DailyReturnSceneHost.swift",
     r"if let error = vm\.errorMessage", r"vm\.claim\(\)", 8, "once"),
    ("Hunt UNMARK", "Components/Hunt/HuntLedgerView.swift",
     r"vm\.hataSlotu == hedef\.slot", r"vm\.birak\(slot: hedef\.slot\)", 4, "once"),
]
ASGARI_TABLO = 24
PAYLASILAN = ["SK/Ekranlar/Manipulation/SKManipBileti.swift",
              "SK/Ekranlar/Manipulation/SKManipDefterKarti.swift",
              "SK/Ekranlar/Launch/SKLaunchDetayi.swift",
              "SK/Ekranlar/Launch/SKLaunchFormu.swift"]


def satirlar(kod):
    return kod.split("\n")


def main():
    if len(TABLO) < ASGARI_TABLO:
        print("🔴 VAKUM: tablo %d < %d" % (len(TABLO), ASGARI_TABLO)); return 2
    ihlal = []
    kodlar = {}
    for _, d, *_ in TABLO:
        p = UYG / d
        if not p.exists():
            print("🔴 VAKUM: dosya yok — %s" % d); return 2
        kodlar[d] = satirlar(yorumsuz(p.read_text(encoding="utf-8")))
    # H1
    for ad, d, hata_d, tus_d, azami, yon in TABLO:
        s = kodlar[d]
        hi = [i for i, l in enumerate(s) if re.search(hata_d, l)]
        if not hi:
            ihlal.append("H1 %s: ret çizimi bulunamadı (%s · %s)" % (ad, d, hata_d)); continue
        tamam = False
        for i in hi:
            if yon == "once":
                pencere = [l for l in s[i + 1:] if l.strip()][:azami]
            else:
                pencere = [l for l in reversed(s[:i]) if l.strip()][:azami]
            if any(re.search(tus_d, l) for l in pencere):
                tamam = True
        if not tamam:
            ihlal.append("H1 %s: ret tuşun %d kod satırı %s değil (%s)"
                         % (ad, azami, "üstünde" if yon == "once" else "altında", d))
    # H2
    for d in PAYLASILAN:
        kod = "\n".join(kodlar.get(d) or satirlar(yorumsuz((UYG / d).read_text(encoding="utf-8"))))
        for m in re.finditer(r"metin: model\.hata\)", kod):
            ihlal.append("H2 %s: ortak `model.hata` basılıyor — her tuş kendi kaynağını okur" % d)
    # H3
    tz = "\n".join(kodlar["View/Main/Terminal/TerminalCaravanView.swift"])
    nl = re.search(r"func notifyLedgerRefusal\(.*?\n    \}", tz, re.S)
    if not nl or not re.search(r"if activeSheet != nil \{\s*tezgahHatasi = ", nl.group(0)):
        ihlal.append("H3 Merchant Zone reddi açık sheet'te toast'a gidiyor (sheet altında görünmez)")
    ls = "\n".join(kodlar["NewComponents/Terminal/LongShortSheet/LongShortSheet.swift"])
    on = re.search(r"guard !keyboardMissing else \{.*?guard !orderVM\.isLoadingCreate", ls, re.S)
    if not on or "showInAppToast" in on.group(0):
        ihlal.append("H3 LongShortSheet ön kontrolü toast atıyor (sheet altında görünmez)")
    if ihlal:
        print("🔴 HATA YERİNDE — %d ihlal" % len(ihlal))
        for i in ihlal:
            print("   · " + i)
        return 1
    print(f"✅ HATA YERİNDE — {len(TABLO)} yüzeyde ret tuşun yanında · ortak hata 0 · sheet arkası toast 0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
