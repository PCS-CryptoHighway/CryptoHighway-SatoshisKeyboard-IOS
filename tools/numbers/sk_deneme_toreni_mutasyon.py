#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_deneme_toreni_guard.py (Blok 269 · T5; not §9 T5 satırı)

  M1  kapı `quietForAutoPresent` sormuyor (C1 kapısı silindi)              → C1 🔴
  M2  `quietForAutoPresent` deneme törenini saymıyor                      → C1 🔴
  M3  tören kapıyı atlıyor (her zaman açılır)                             → C1 🔴
  M4  bitirişte bayrak inmiyor (sızıntı)                                  → C1 🔴
  M5  yerel kuşanma: istek yerine "oldu" (ağa çıkmıyor)                   → C2 🔴
  M6  istek giderken ikinci basış yeni istek doğuruyor                    → C2 🔴
  M7  başarıdan sonra yenileme yok                                        → C2 🔴
  M8  gövde alanı Server'dan ayrıştı (keyboardId → id)                    → C2 🔴
  M9  404 yok sayıldı (kuşanıldı sayılıyor)                               → C3 🔴
  M10 404'ten sonra düğme yine çiziliyor                                  → C3 🔴
  M11 satırsız 404 boş satır (kapalı satırı yok)                          → C3 🔴
  M12 EN söz web'den ayrıştı (Equip it → Equip)                           → C4 🔴
  M13 onaylı satır (onay 27) deftere geri yazıldı (ters kural)            → C4 🔴
  M14 onaylı `aria` deftere geri yazıldı (onay 28, ters kural)           → C4 🔴
  M15 onaylı TR söz değişti (Kuşan → Tak)                                → C4 🔴
  M17 `aria` TR eskiye döndü («Deneme %@ açıldı»; onay 28 çivisi)        → C4 🔴
  M16 eski ad yasası satırı web'den ayrıştı (Go to the forge; Blok 294:   → C4 🔴
      `AD_YASASI` kalktı, üç satır doğrudan web 293 ile karşılaştırılır)
  M18 kapalı satırı web eski cümleye döndü (#504: istisna yok, web      → C4 🔴
      origin/main baytından farklı EN söz kırmızı)

Dosyalar geçici bozulur, nöbet koşar, bayt bayt geri yazılır.
Koşum: SK_SUNUCU_WORKTREE=Server python3 tools/numbers/sk_deneme_toreni_mutasyon.py
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_deneme_toreni_guard.py")
TOREN = KOK / "CryptoHighway/SK/Rehber/SKDenemeToreni.swift"
KAPI = KOK / "CryptoHighway/SK/Rehber/SKDenemeTorenKapisi.swift"
KUSANMA = KOK / "CryptoHighway/SK/Rehber/SKKlavyeKusanma.swift"
DISLAMA = KOK / "CryptoHighway/Utils/CelebrationExclusion.swift"
EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
DEFTER = KOK / "tools/i18n/deneme269_onaysiz_tr.txt"

MUTASYONLAR = [
    ("M1 kapı sessizliği sormuyor", "C1", KAPI,
     "        guard CelebrationExclusion.quietForAutoPresent else { return false }\n", ""),
    ("M2 sessizlik töreni saymıyor", "C1", DISLAMA, "            && !trialCeremonyActive\n", ""),
    ("M3 tören kapıyı atlıyor", "C1", TOREN,
     "        guard SKDenemeTorenKapisi.ac() else {\n", "        guard true else {\n"),
    ("M4 bitirişte bayrak inmiyor", "C1", TOREN,
     "        SKDenemeTorenKapisi.kapat()\n        // Arada", "        // Arada"),
    ("M5 yerel kuşanma", "C2", KUSANMA,
     "        switch await gonder(yol, SKKusanmaGovdesi(keyboardId: id)) {\n",
     "        switch SKKusanmaCevabi.tamam {\n"),
    ("M6 çift basış", "C2", KUSANMA,
     "    static func basilabilir(_ h: SKKusanmaHali) -> Bool { h == .hazir }\n",
     "    static func basilabilir(_ h: SKKusanmaHali) -> Bool { h != .sonuc(.kusandi) }\n"),
    ("M7 başarıda yenileme yok", "C2", TOREN,
     "                Task { await SKIlerlemeServisi.ortak.yenile() }\n", ""),
    ("M8 gövde alanı ayrıştı", "C2", KUSANMA,
     "    let keyboardId: String\n}", "    let id: String\n}"),
    ("M9 404 yok sayıldı", "C3", KUSANMA,
     "        case .ret(let durum, _, let satir) where durum == 404: return .kapali(satir: satir)\n",
     "        case .ret(let durum, _, _) where durum == 404: return .kusandi\n"),
    ("M10 404'te düğme", "C3", KUSANMA,
     "    static func dugmeVar(_ h: SKKusanmaHali) -> Bool { h == .hazir || h == .gidiyor }\n",
     "    static func dugmeVar(_ h: SKKusanmaHali) -> Bool { true }\n"),
    ("M11 kapalı satırı yok", "C3", KUSANMA,
     "        case .kapali(let x): return x.map { .sunucu($0) } ?? .kapali\n",
     "        case .kapali(let x): return x.map { .sunucu($0) }\n"),
    ("M12 EN söz ayrıştı", "C4", EN,
     '"sk.deneme.acilim.kusan" = "Equip it";', '"sk.deneme.acilim.kusan" = "Equip";'),
    ("M13 onaylı satır deftere döndü", "C4", DEFTER,
     "burada görünen 🔴.\n", "burada görünen 🔴.\nsk.deneme.acilim.sonra\n"),
    ("M14 aria deftere döndü", "C4", DEFTER,
     "burada görünen 🔴.\n", "burada görünen 🔴.\nsk.deneme.acilim.aria\n"),
    ("M15 onaylı TR söz değişti", "C4", TR,
     '"sk.deneme.acilim.kusan" = "Kuşan";', '"sk.deneme.acilim.kusan" = "Tak";'),
    ("M17 aria TR eskiye döndü", "C4", TR,
     '"sk.deneme.acilim.aria" = "%@ deneme klavyesi açıldı";', '"sk.deneme.acilim.aria" = "Deneme %@ açıldı";'),
    ("M16 eski ad satırı ayrıştı", "C4", EN,
     '"sk.deneme.bitis.orsagit" = "Go to Quantum Reforge";', '"sk.deneme.bitis.orsagit" = "Go to the forge";'),
    ("M18 kapalı satırı web'den ayrıştı", "C4", EN,
     '"sk.deneme.kusan.kapali" = "The terminal is closed right now.";',
     '"sk.deneme.kusan.kapali" = "The game server has the terminal closed right now.";'),
]


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, timeout=600)
    return r.returncode, r.stdout + r.stderr


def main() -> int:
    asil = {p: p.read_bytes() for p in {m[2] for m in MUTASYONLAR}}
    kod, cikti = kos()
    if kod != 0:
        print("🔴 temiz ağaçta nöbet zaten kırmızı — sınav anlamsız\n" + cikti)
        return 1
    gecen = 0
    try:
        for ad, yasa, hedef, eski, yeni in MUTASYONLAR:
            metin = asil[hedef].decode("utf-8")
            if metin.count(eski) != 1:
                print(f"🔴 {ad:30s} → ÇAPA TUTMADI ({metin.count(eski)})")
                continue
            hedef.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            try:
                kod, cikti = kos()
            finally:
                hedef.write_bytes(asil[hedef])
            if kod == 1 and f"✕ {yasa} " in cikti:
                gecen += 1
                print(f"🟢 {ad:30s} → {yasa} kırıldı")
            else:
                print(f"🔴 {ad:30s} → {yasa} KIRILMADI (çıkış {kod})")
    finally:
        for p, b in asil.items():
            p.write_bytes(b)
    geri = all(p.read_bytes() == b for p, b in asil.items())
    print(f"\n{gecen}/{len(MUTASYONLAR)} mutasyon kendi yasasını kırdı · geri yazım "
          f"{'✅' if geri else '🔴'}")
    return 0 if gecen == len(MUTASYONLAR) and geri else 1


# Keşif deseni tek parça YAZILMAZ (nobetler.sh onu nöbet sayar).
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
