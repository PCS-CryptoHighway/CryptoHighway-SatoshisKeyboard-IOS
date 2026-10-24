"""
MUTASYON SINAVI — kok_bilgi_bag_guard.py (iOS Blok 463, Dilim 0)

Her mutasyon kaynağı geçici bozar, nöbeti koşar, geri yükler. Beklenen 0
olanlar kontrol mutasyonudur ve YEŞİL kalmalıdır.
⚠ Nöbet DEĞİLDİR (kaynağı yazar; süite paralel giremez) — keşif deseni
  bilerek taşınmaz.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("kok_bilgi_bag_guard.py")
K = KOK / "CryptoHighway/SK/Kabuk"
KOKF, KATMAN = K / "SKKokKabuk.swift", K / "SKKokKatmani.swift"
DOJO = KOK / "CryptoHighway/Components/DojoReturn/DojoReturnCardHost.swift"

DIS_ACICI = "        .environment(\\.skBilgiAc, { bilgiIstegi = $0 })\n        .overlay {\n"
SAYFA = "                SKBilgiSayfasi(istek: $bilgiIstegi)\n"
CEKMECE = "            SKCekmece(acik: $cekmeceAcik)\n"
CEKMECE_AC = "            .environment(\\.skCekmeceAc, { cekmeceAcik = true })\n"
IZ_SON = "                    .environment(\\.skBilgiAc, { bilgiIstegi = $0 })\n            }\n"

MUTASYONLAR = [
    ("M1 bağ geri alındı: açıcı yalnız TabView'da", KOKF,
     [(DIS_ACICI, "        .overlay {\n"),
      (CEKMECE_AC, CEKMECE_AC + "            .environment(\\.skBilgiAc, { bilgiIstegi = $0 })\n")], 1),
    ("M2 dış açıcı silindi", KOKF, [(DIS_ACICI, "        .overlay {\n")], 1),
    ("M3 dış açıcı no-op", KOKF,
     [(DIS_ACICI, "        .environment(\\.skBilgiAc, { _ in })\n        .overlay {\n")], 1),
    ("M4 sayfa iç ZStack'e döndü (törenin altında)", KOKF,
     [(SAYFA, ""), (CEKMECE, CEKMECE + "            SKBilgiSayfasi(istek: $bilgiIstegi)\n")], 1),
    ("M5 ikinci sayfa", KOKF, [(CEKMECE, CEKMECE + "            SKBilgiSayfasi(istek: $bilgiIstegi)\n")], 1),
    ("M6 iz balonu sayfanın altına", KOKF,
     [(SAYFA, ""), (IZ_SON, IZ_SON.replace("            }\n", SAYFA + "            }\n"))], 1),
    ("M7 katman açıcıyı gölgeliyor", KATMAN,
     [("            .traumaShake()\n", "            .traumaShake()\n            .environment(\\.skBilgiAc, { _ in })\n")], 1),
    ("M8 host sayfasız açıcı yazıyor (DojoReturn)", DOJO,
     [("        .accessibilityAction(.escape) { if isPresented { dismiss(reason: \"escape\") } }\n",
       "        .accessibilityAction(.escape) { if isPresented { dismiss(reason: \"escape\") } }\n"
       "        .environment(\\.skBilgiAc, { _ in })\n")], 1),
    ("C1 yalnız YORUMA iç açıcı yazıldı (yeşil kalmalı)", KOKF,
     [(CEKMECE_AC, CEKMECE_AC + "            // .environment(\\.skBilgiAc, { bilgiIstegi = $0 })\n")], 0),
    ("C2 DEBUG bağ probu söküldü (yeşil kalmalı)", KOKF,
     [("        .overlay { SKBilgiBagProbu() }\n", "")], 0),
]


def kos() -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True).returncode


def main_() -> int:
    if kos() != 0:
        print("🔴 temiz ağaçta nöbet zaten kırmızı — sınav anlamsız"); return 1
    hata = 0
    for ad, dosya, degisimler, beklenen in MUTASYONLAR:
        asil = dosya.read_text(encoding="utf-8")
        yeni = asil
        eksik = [e for e, _ in degisimler if e not in yeni]
        if eksik:
            print(f"   🔴 {ad}: çapa kaynakta yok (sürüklenme)"); hata += 1; continue
        for e, y in degisimler:
            yeni = yeni.replace(e, y, 1)
        if yeni == asil:
            print(f"   🔴 {ad}: mutasyon kaynağı değiştirmedi"); hata += 1; continue
        try:
            dosya.write_text(yeni, encoding="utf-8")
            kod = kos()
        finally:
            dosya.write_text(asil, encoding="utf-8")
        tamam = (kod != 0) == bool(beklenen)
        print(f"   {'✅' if tamam else '🔴'} {ad}: nöbet {'kırmızı' if kod else 'yeşil'}")
        hata += 0 if tamam else 1
    if kos() != 0:
        print("🔴 geri yükleme sonrası nöbet kırmızı — artık kaldı"); return 1
    print(f"{'✅' if not hata else '🔴'} MUTASYON {len(MUTASYONLAR) - hata}/{len(MUTASYONLAR)}")
    return 1 if hata else 0


if __name__ == "__main__":
    sys.exit(main_())
