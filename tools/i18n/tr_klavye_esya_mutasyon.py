#!/usr/bin/env python3
"""
MUTASYON SINAVI — tr_klavye_esya_guard.py (iOS Blok 150, 2026-10-09)

Her mutasyon KENDİ yasasını kırmalıdır; kontrol mutasyonu (yasa None) nöbeti
yeşil bırakmalıdır. Kaynak her mutasyondan sonra baytı baytına geri konur (SHA).
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
TR = UYG / "Localization" / "tr.lproj" / "Localizable.strings"
EN = UYG / "Localization" / "en.lproj" / "Localizable.strings"
PAKET = KOK / "ContentPacks" / "kilit-anahtar-agi" / "KeyNetwork.tr.strings.pending"
CH = UYG / "SK" / "Bilgi" / "icerik-tr" / "ch.icerik.tr.json"
KABUK = UYG / "SK" / "Bilgi" / "icerik-tr" / "kabuk.icerik.tr.json"
KOC = UYG / "Components" / "Tutorial" / "CoachmarkEngine.swift"
LSS = UYG / "NewComponents" / "Terminal" / "LongShortSheet" / "LongShortSheet.swift"
DEFTER = Path(__file__).with_name("klavye_onaysiz_tr.txt")
NOBET = Path(__file__).with_name("tr_klavye_esya_guard.py")

LSS_YENI = (
    '                    Text(s.tierLabel.map { AppLocale.plural("trial.feel.body", "\\(lev)", $0, "\\(uses)", uses) }\n'
    '                         ?? AppLocale.plural("trial.feel.body.genel", "\\(lev)", AppLocale.t("trial.feel.topTier"), "\\(uses)", uses))\n'
)
LSS_ESKI = (
    '                    Text(String(format: AppLocale.t("trial.feel.body"), "\\(lev)", s.tierLabel ?? AppLocale.t("trial.feel.topTier"), "\\(uses)"))\n'
)

MUTASYONLAR = [
    ("M1 TR kuşan düğmesi geri: Keyboard'u Kuşan", "K1", TR,
     '"trade.keyboard.equip" = "Klavyeyi Kuşan";', '"trade.keyboard.equip" = "Keyboard\'u Kuşan";'),
    ("M2 TR başlık İngilizce kelimeye ek: KEYBOARD'UN YOLU", "K2", TR,
     '"trade.keyboard.roadTitle" = "KLAVYENİN YOLU";', '"trade.keyboard.roadTitle" = "KEYBOARD\'UN YOLU";'),
    ("M3 kaldıraç etiketi KEYBOARD (aynı rol iki söz)", "K5", TR,
     '"market.leverage.keyboard" = "KLAVYE";', '"market.leverage.keyboard" = "KEYBOARD";'),
    ("M4 içerik paketi TR geri: bir Keyboard", "K1", PAKET,
     "kuşanılı bir klavye.", "kuşanılı bir Keyboard."),
    ("M5 ⓘ TR aynasında eşya Keyboard'una", "K2", CH,
     "kaldıraç kendi klavyene döner", "kaldıraç kendi Keyboard'una döner"),
    ("M6 Swift TR koç dizesi: bir Keyboard kuşanılı", "K4", KOC,
     "bir klavye kuşanılı olmalı.", "bir Keyboard kuşanılı olmalı."),
    ("M7 TR cümle ortasında büyük Klavye", "K3", TR,
     '"trade.leverage.equipToOpen" = "Pozisyon açmak için Crypto yuvasına bir klavye kuşan.";',
     '"trade.leverage.equipToOpen" = "Pozisyon açmak için Crypto yuvasına bir Klavye kuşan.";'),
    ("M8 TR fiil giy (equip = kuşan)", "K3", TR,
     '"errors.backend.keyboardRequired" = "Bu özellik için klavye kuşanmalısın";',
     '"errors.backend.keyboardRequired" = "Bu özellik için klavye giymelisin";'),
    ("M9 Swift deneme hissi yedeği eski tek satıra döner", "K5", LSS, LSS_YENI, LSS_ESKI),
    ("M10 EN değişti (TR düzeltmesi EN'e sızdı)", "K6", EN,
     '"trade.keyboard.equip" = "Equip Keyboard";', '"trade.keyboard.equip" = "Equip klavye";'),
    ("M11 onaylı satır deftere geri döner (Blok 212)", "K7", DEFTER,
     "\n# Blok 212 (", "\ntrade.keyboard.roadTitle\n# Blok 212 ("),
    ("M11b DÜZELT satırı defterden düşer (yazan onayladı)", "K7", DEFTER,
     "\ntrade.leverage.contract.alert ", "\n#trade.leverage.contract.alert "),
    ("M12 istisna çürüdü (dünya adı satırı değişti)", "K8", KABUK,
     '"baslik": "Keyboard modları"', '"baslik": "Keyboard Modları"'),
    ("M13 Swift koç dizesi: kaldıraç = Klavye seviyesi (büyük, cümle ortası)", "K3", KOC,
     "Kaldıracın = klavye seviyesi + 1", "Kaldıracın = Klavye seviyesi + 1"),
    ("C1 KONTROL ürün adına ek: Satoshi's Keyboard'un (izinli)", None, TR,
     '"trade.keyboard.roadTitle" = "KLAVYENİN YOLU";',
     '"trade.keyboard.roadTitle" = "KLAVYENİN YOLU";\n"kontrol.satoshi" = "Satoshi\'s Keyboard\'un yolu";'),
    ("C2 KONTROL Swift yorumunda TR Keyboard (yorum taranmaz)", None, KOC,
     "        // Crypto Equipment (giyme ekranı)\n",
     "        // Crypto Equipment (giyme ekranı) — bir Keyboard kuşanılır\n"),
]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, r.stdout


def calis() -> int:
    rc, _ = kos()
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız")
        return 1
    kotu = 0
    for ad, yasa, yol, eski, yeni in MUTASYONLAR:
        once = sha(yol)
        ham = yol.read_text(encoding="utf-8")
        if ham.count(eski) != 1:
            print(f"⚪ {ad}: çapa bulunamadı ({ham.count(eski)}) — mutasyon kurulamadı")
            kotu += 1
            continue
        try:
            yol.write_text(ham.replace(eski, yeni), encoding="utf-8")
            rc, cikti = kos()
        finally:
            yol.write_text(ham, encoding="utf-8")
        assert sha(yol) == once, f"geri konmadı: {yol}"
        if yasa is None:
            ok = rc == 0
            print(f"{'✅ yeşil kaldı' if ok else '🔴 YANLIŞ KIRMIZI'} · {ad}")
        else:
            ok = rc != 0 and f"   {yasa} " in cikti
            print(f"{'🔴 yakalandı' if ok else '🟢 KAÇTI'} · {ad} ({yasa})")
        kotu += 0 if ok else 1
    rc, _ = kos()
    print(f"{len(MUTASYONLAR) - kotu}/{len(MUTASYONLAR)} · geri alma sonrası nöbet {'✅' if rc == 0 else '🔴'}")
    return 1 if kotu or rc else 0


if __name__ == "__main__":
    sys.exit(calis())
