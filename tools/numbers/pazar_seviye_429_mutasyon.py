#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — pazar_seviye_429_guard.py (iOS Blok 429 · DERSLER KARAR 130 a)

Kum havuzu: `CryptoHighway/` bütünüyle geçici bir kopyaya alınır, nöbet o
kopyada koşar; GERÇEK AĞACA DOKUNULMAZ. Her mutasyon kendi yasasını kırmalı
(çıkış 1 + yasa kodu çıktıda). Ters kural mutasyonları (seviye koşulunun
gevşemesi ya da tersine dönmesi) P1'de kırmızı yanmalı. Kontroller yeşil kalmalı.

⚠ Bu dosya nöbet DEĞİLDİR (kuyruk `_kod = main()`).
"""
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("pazar_seviye_429_guard.py")
K = "CryptoHighway/"
MODEL = K + "Model/UserItem.swift"
SAHNE = K + "View/Main/Profile/ProfileSubViews/ItemStageView.swift"
SECICI = K + "Components/Silkroad/CreateStoreItem.swift"
KERVAN = K + "View/Main/Terminal/TerminalCaravanView.swift"
SATICI = K + "Components/Silkroad/OpenMerchant.swift"
HATA = K + "Model/AppError.swift"
ESLEME = K + "Utils/ErrorMapper.swift"
KURAL = "availableQuantity > 0 && itemCode != \"GOLD\" && aktarilabilir && level == 0"

# (ad, beklenen yasa ya da None=kontrol yeşil, dosya, eski, yeni)
MUTASYONLAR = [
    ("M1 seviye şartı düşer", "P1", MODEL, KURAL, KURAL.replace(" && level == 0", "")),
    ("M2 ters kural: level != 0", "P1", MODEL, KURAL, KURAL.replace("level == 0", "level != 0")),
    ("M3 ters kural: level >= 0 (her seviye)", "P1", MODEL, KURAL, KURAL.replace("level == 0", "level >= 0")),
    ("M4 ters kural: || level == 0 (gevşer)", "P1", MODEL, KURAL, KURAL.replace("&& level == 0", "|| level == 0")),
    ("M5 sahne kendi kopyasına döner", "P2", SAHNE,
     "        item.pazaraCikabilir\n",
     "        item.availableQuantity > 0 && item.itemCode != \"GOLD\" && item.aktarilabilir\n"),
    ("M6 seçici liste süzgeci kendi kopyasına döner", "P2", SECICI,
     "userVM.userItems.filter{$0.pazaraCikabilir}",
     "userVM.userItems.filter{$0.availableQuantity > 0 && $0.itemCode != \"GOLD\" && $0.aktarilabilir}"),
    ("M7 yeni ilan yolu süzgeçsiz (OpenMerchant'tan createStoreItem)", "P3", SATICI,
     "struct OpenMerchant: View {\n",
     "private func mutIlan(_ vm: StoreItemsViewModel) { vm.createStoreItem(userItemId: \"\", price: \"\", quantity: 1, note: \"\") {} }\nstruct OpenMerchant: View {\n"),
    ("M8 ilan sheet'i isSellable dışında da açılır", "P3", SAHNE,
     "            if isSellable {\n",
     "            Button(\"\") { showListSheet = true }\n            if isSellable {\n"),
    ("M9 Caravan ilan sheet'i seçici dışından açılır", "P3", KERVAN,
     "        case .openMerchant(let item):\n",
     "        case .openMerchant(let item):\n            let _ = { activeSheet = .openMerchant(item: item) }\n"),
    ("M10 iOS katalogu LEVELED baytı üretir", "P4", ESLEME,
     "\"INSUFFICIENT_ITEM\": (",
     "\"LEVELED_ITEM_NOT_TRADABLE\": (code: .validationError, key: \"errors.market.leveled\"),\n            \"INSUFFICIENT_ITEM\": ("),
    ("M11 yerel katalog sunucu sözünün önüne geçer", "P4", HATA,
     "        if let sunucuSozu, !sunucuSozu.isEmpty {\n            return sunucuSozu\n        }\n        let localized = AppLocale.t(key)\n        if localized != key {\n            return localized\n        }\n",
     "        let localized = AppLocale.t(key)\n        if localized != key {\n            return localized\n        }\n        if let sunucuSozu, !sunucuSozu.isEmpty {\n            return sunucuSozu\n        }\n"),
    # Kontroller — kural dışı değişiklik, yeşil kalmalı.
    ("C1 tek evin yorumu değişir", None, MODEL,
     "    /// Nöbet: `tools/numbers/pazar_seviye_429_guard.py`.\n", "    /// Nöbet: pazar seviye.\n"),
    ("C2 koşul satırı boşlukla bölünür", None, MODEL,
     KURAL, KURAL.replace(" && level == 0", "\n            && level == 0")),
    ("C3 seçici boş durum süzgeci süslü yazılır", None, SECICI,
     "userVM.userItems.filter({ $0.pazaraCikabilir }).isEmpty", "userVM.userItems.filter({ $0.pazaraCikabilir }) .isEmpty"),
    ("C4 hediye kuralı (giftable) değişir — pazar dışı", None, MODEL,
     "var giftable: Bool { origin != \"PURCHASE\" && aktarilabilir }", "var giftable: Bool { aktarilabilir && origin != \"PURCHASE\" }"),
]


def kum_havuzu(kok: Path):
    shutil.copytree(KOK / "CryptoHighway", kok / "CryptoHighway",
                    ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.jpg", "*.mp3", "*.wav", "*.json", "*.lottie"))
    nobet = kok / "tools" / "numbers" / NOBET.name
    nobet.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(NOBET, nobet)
    return nobet


def kos(nobet: Path, kok: Path):
    r = subprocess.run([sys.executable, str(nobet)], capture_output=True, text=True, cwd=kok)
    return r.returncode, r.stdout + r.stderr


def main():
    izlenen = [MODEL, SAHNE, SECICI, KERVAN, SATICI, HATA, ESLEME]
    gercek_once = {d: (KOK / d).read_bytes() for d in izlenen}
    beklenen = sum(1 for m in MUTASYONLAR if m[1] is not None)
    with tempfile.TemporaryDirectory(prefix="sk-pazar-429-mut-") as tmp:
        kok = Path(tmp)
        nobet = kum_havuzu(kok)
        rc, cikti = kos(nobet, kok)
        if rc != 0:
            print("🔴 KONTROL: nöbet mutasyonsuz kopyada yeşil değil —\n" + cikti)
            return 1
        gecen = kontrol = 0
        for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
            p = kok / dosya
            metin = p.read_text(encoding="utf-8")
            if metin.count(eski) != 1:
                print("🔴 %s: bozulacak metin kaynakta %d kez — sınav bayat." % (ad, metin.count(eski)))
                continue
            p.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos(nobet, kok)
            p.write_text(metin, encoding="utf-8")
            if yasa is None:
                if rc == 0:
                    kontrol += 1
                    print("✅ %s → YEŞİL kaldı" % ad)
                else:
                    print("🔴 %s → kontrol KIRMIZI oldu (rc=%d)\n%s" % (ad, rc, cikti))
            elif rc == 1 and (yasa + " ") in cikti:
                gecen += 1
                print("✅ %s → KIRMIZI (%s)" % (ad, yasa))
            else:
                print("🔴 %s → nöbet %s yasasını YAKALAMADI (rc=%d)\n%s" % (ad, yasa, rc, cikti))
        (kok / MODEL).unlink()
        rc, cikti = kos(nobet, kok)
        vakum = rc == 1 and "P0" in cikti
        print("%s V1 UserItem.swift yok → %s" % ("✅" if vakum else "🔴", "KIRMIZI (P0)" if vakum else "yeşil kaldı"))
        shutil.copy2(KOK / MODEL, kok / MODEL)
        rc, _ = kos(nobet, kok)
    gercek_sonra = {d: (KOK / d).read_bytes() for d in izlenen}
    dokunulmadi = gercek_once == gercek_sonra
    kontrol_n = sum(1 for m in MUTASYONLAR if m[1] is None)
    print("── %d/%d mutasyon kırmızı · kontrol %d/%d yeşil · vakum %s · geri yüklemede nöbet %s · gerçek ağaç %s"
          % (gecen, beklenen, kontrol, kontrol_n, "✅" if vakum else "🔴",
             "YEŞİL" if rc == 0 else "KIRMIZI", "dokunulmadı ✅" if dokunulmadi else "DEĞİŞTİ 🔴"))
    return 0 if gecen == beklenen and kontrol == kontrol_n and vakum and rc == 0 and dokunulmadi else 1


_kod = main()
sys.exit(_kod)
