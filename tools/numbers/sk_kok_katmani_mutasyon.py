"""
MUTASYON SINAVI — sk_kok_katmani_guard.py (2026-09-22, denetim #21 #42 #43 #44)

Her mutasyon kaynağı geçici bozar, nöbeti koşar, geri yükler. M7 yalnız
yoruma yazar ve YEŞİL kalmalıdır.
⚠ Nöbet DEĞİLDİR (kaynağı yazar; süite paralel giremez) — keşif deseni
  bilerek taşınmaz.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_kok_katmani_guard.py")
K = KOK / "CryptoHighway/SK/Kabuk"
KATMAN, KOKF, KAPI, SECIM = (K / "SKKokKatmani.swift", K / "SKKokKabuk.swift",
                             K / "SKKabukKapisi.swift", K / "SKKabukSecimi.swift")
CLASSIC = KOK / "CryptoHighway/View/MainTabView.swift"

MUTASYONLAR = [
    ("M1 SK'den bir tören düştü (PackRevealHost)", KATMAN,
     "            .overlay(alignment: .bottom) { PackRevealHost() }\n", "", 1),
    ("M2 Classic'e yeni host eklendi, SK'ye eklenmedi", CLASSIC,
     "            GlobalLoadingOverlayHost()\n",
     "            GlobalLoadingOverlayHost()\n            YeniTorenHost()\n", 1),
    ("M3 kart disclaimer'ı beklemiyor", KAPI,
     "if !disclaimerVM.showFirstLaunchModal {", "if true {", 1),
    ("M4 kabuk değişimi router'ı mod'dan SONRA sıfırlıyor", SECIM,
     "        router?.kabukDegisimindeSifirla()\n"
     "        // Tema kapsamı da `mod`dan ÖNCE: yeni kök kendi temasıyla kurulur (1b).\n"
     "        TemaYonetici.ortak.kapsamSec(yeni)\n        mod = yeni\n",
     "        // Tema kapsamı da `mod`dan ÖNCE: yeni kök kendi temasıyla kurulur (1b).\n"
     "        TemaYonetici.ortak.kapsamSec(yeni)\n        mod = yeni\n        router?.kabukDegisimindeSifirla()\n", 1),
    ("M5 SK kökü selectedBottomTab'i dinlemiyor", KOKF,
     "        .onChange(of: router.selectedBottomTab) { _, yeni in disaridanSekme(yeni) }\n", "", 1),
    ("M6 bildirim tostu dinlenmiyor", KATMAN,
     ".onReceive(NotificationCenter.default.publisher(for: .showInAppToast)) { tostGeldi($0) }", "", 1),
    ("M8 SK'den coachmark overlay'i düştü (görünmez tur)", KATMAN,
     "            .overlay { CoachmarkOverlayView() }\n", "", 1),
    ("M9 coachmark overlay'i koşula saklandı", KATMAN,
     "            .overlay { CoachmarkOverlayView() }\n",
     "            .overlay { if false { CoachmarkOverlayView() } }\n", 1),
    ("M10 çapa akışı kesildi", KATMAN,
     "                coachmark.updateAnchorFrames(frames)\n", "                _ = frames\n", 1),
    ("M7 Classic'te yalnız YORUMA host yazıldı (yeşil kalmalı)", CLASSIC,
     "            GlobalLoadingOverlayHost()\n",
     "            GlobalLoadingOverlayHost()\n            // HayaletHost()\n", 0),
]


def kos() -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True).returncode


def main_() -> int:
    if kos() != 0:
        print("🔴 temiz ağaçta nöbet zaten kırmızı — sınav anlamsız"); return 1
    hata = 0
    for ad, dosya, eski, yeni, beklenen in MUTASYONLAR:
        asil = dosya.read_text(encoding="utf-8")
        if eski not in asil:
            print(f"   🔴 {ad}: çapa kaynakta yok (sürüklenme)"); hata += 1; continue
        try:
            dosya.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
            rc = kos()
        finally:
            dosya.write_text(asil, encoding="utf-8")
        ok = (rc != 0) == bool(beklenen)
        print(f"   {'✓' if ok else '🔴'} {ad}: {'KIRMIZI' if rc else 'YEŞİL'}")
        hata += 0 if ok else 1
    print("── MUTASYON YEŞİL" if hata == 0 else f"── 🔴 {hata} mutasyon beklenen sonucu vermedi")
    return hata


if __name__ == "__main__":
    raise SystemExit(main_())
