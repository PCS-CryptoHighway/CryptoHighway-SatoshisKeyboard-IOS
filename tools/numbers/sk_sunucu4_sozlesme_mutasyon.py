#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_sunucu4_sozlesme_guard.py (dalga-9, 2026-10-03)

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
TERMINAL = UYG / "SK/Terminal/SKTerminalServisi.swift"
PANEL = UYG / "SK/Terminal/SKPozisyonPaneli.swift"
TR = UYG / "Localization/tr.lproj/Localizable.strings"
EN = UYG / "Localization/en.lproj/Localizable.strings"
DEFTER = KOK / "ContentPacks/deneme-ve-dusus-defteri/deneme-ve-dusus-defteri-icerik.json"
COIN_MODEL = UYG / "SK/Coin/SKCoinModel.swift"
COIN_SERVIS = UYG / "SK/Coin/SKCoinServisi.swift"
COIN_GOVDE = UYG / "SK/Coin/SKCoinsGovdesi.swift"
USER_ITEM = UYG / "Model/UserItem.swift"
SAHNE = UYG / "View/Main/Profile/ProfileSubViews/ItemStageView.swift"
MAGAZA = UYG / "Components/Silkroad/CreateStoreItem.swift"
MAPPER = UYG / "Utils/ErrorMapper.swift"
PAKET = UYG / "SK/Paket/SKPaketServisi.swift"
CUZDAN = UYG / "SK/Uyanis/SKUyanisCuzdanServisi.swift"
NOBET = Path(__file__).with_name("sk_sunucu4_sozlesme_guard.py")

MUTASYONLAR = [
    ("M1 OWN_KEYBOARD_REQUIRED eşlemesi düşer", "S1", TERMINAL,
     '        case (409, "OWN_KEYBOARD_REQUIRED"): return .kendiKlavye\n', ""),
    ("M2 hesapBagla yanlış anahtara gider", "S1", TERMINAL,
     'case .hesapBagla: return "sk.terminal.hata.hesapBagla"', 'case .hesapBagla: return "sk.terminal.hata.hesap"'),
    ("M3 macModu TR satırı silinir", "S1", TR,
     '"sk.terminal.hata.macModu" = ', '"sk.terminal.hata.macModuX" = '),
    ("M4 legend-lost çözücüden düşer", "S2", PANEL,
     '    case legendLost = "legend-lost"   // efsane #8 — Satoshi\'s Keyboard tahtı kaybedildi\n', ""),
    ("M5 trial-ended etiketi EN'de yok", "S2", EN,
     '"sk.terminal.sebep.trialEnded" = ', '"sk.terminal.sebep.trialEndedX" = '),
    ("M6 etiket çözücüyü atlar", "S2", PANEL,
     "guard let s = SKKapanisSebebi(rawValue: sebep) else { return sebep }",
     "guard let s = Optional(SKKapanisSebebi.manual) else { return sebep }"),
    ("M7 defter aynası LEGEND_LOST'u kaybeder", "S3", DEFTER, ',\n    "LEGEND_LOST"\n', "\n"),
    ("M8 elde Int quantity'den okunur", "S4", COIN_MODEL,
     "guard satir.coinSymbol != nil, let e8 = satir.quantityE8 else { return nil }",
     "guard satir.coinSymbol != nil, let e8 = Optional(String(satir.quantity)) else { return nil }"),
    ("M9 elde ucu coin süzgeçsiz", "S4", COIN_SERVIS,
     '"item.itemCode==COIN_\\(sembol)"', '"item.itemCode==\\(sembol)"'),
    ("M10 COINS satırı E8 çözmeden basar", "S4", COIN_GOVDE,
     "let adet = elde.flatMap { SKCoinPara.e8Adedi($0.adetE8) }",
     "let adet = elde.flatMap { SKCoinPara.ondalik($0.adetE8) }"),
    ("M11 kilit transferable'ı okumaz", "S5", USER_ITEM,
     "var aktarilabilir: Bool { sk?.transferable != false }", "var aktarilabilir: Bool { true }"),
    ("M12 hediye/takas kilidi sormaz", "S5", USER_ITEM,
     'var giftable: Bool { origin != "PURCHASE" && aktarilabilir }', 'var giftable: Bool { origin != "PURCHASE" }'),
    # Blok 429: kilit pazarın tek evinden (`UserItem.pazaraCikabilir`) geçer.
    ("M13 eşya sahnesi tek evi atlar (kilitsiz satış)", "S5", SAHNE,
     "        item.pazaraCikabilir\n", "        item.availableQuantity > 0\n"),
    ("M14 mağaza seçicisi tek evi atlar (kilitsiz)", "S5", MAGAZA,
     "userVM.userItems.filter{$0.pazaraCikabilir}", "userVM.userItems.filter{$0.availableQuantity > 0}"),
    ("M14b pazarın tek evi kilidi sormaz", "S5", USER_ITEM,
     " && aktarilabilir && level == 0", " && level == 0"),
    ("M15 hata kodu eşlenmez", "S5", MAPPER,
     '"SK_ITEM_NOT_TRANSFERABLE": (code: .conflict', '"SK_ITEM_NOT_TRANSFERABLE_X": (code: .conflict'),
    ("M16 TR kilit metni uydurulur", "S5", TR,
     "hediye edilemez, takas edilemez, satılamaz.", "aktarılamaz."),
    ("M17 KEYS sütunu sökülür", "S6", PAKET, "    case h2o\n    case keys\n", "    case h2o\n"),
    ("M18 PACK_CURRENCY_CLOSED yalana düşer", "S6", PAKET,
     'case (409, "PACK_CURRENCY_CLOSED"):', 'case (409, "PACK_CURRENCY_CLOSED_X"):'),
    ("M19 INSUFFICIENT_KEYS eşlenmez", "S6", PAKET,
     'case (409, "INSUFFICIENT_KEYS"): return .yetersiz(.keys)', 'case (409, "INSUFFICIENT_KEYS"): return .ulasilamadi'),
    ("M20 keysEarnable çözülmez", "S6", CUZDAN, "    let keysEarnable: Bool?\n", "\n"),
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
        if rc == 1 and (yasa + " ") in cikti:
            gecen += 1
            print("✅ %s → KIRMIZI (%s)" % (ad, yasa))
        else:
            print("🔴 %s → nöbet %s yasasını YAKALAMADI (rc=%d)\n%s" % (ad, yasa, rc, cikti))
    rc, _ = kos()
    print("── %d/%d mutasyon kırmızı · geri yüklemede nöbet %s"
          % (gecen, len(MUTASYONLAR), "YEŞİL" if rc == 0 else "KIRMIZI"))
    return 0 if gecen == len(MUTASYONLAR) and rc == 0 else 1


# Keşif deseni bilerek tek parça yazılmaz (kaynağı yazan betik nöbet değildir;
# emsal `tools/numbers/history_para_mutasyon.py`).
_kod = main()
sys.exit(_kod)
