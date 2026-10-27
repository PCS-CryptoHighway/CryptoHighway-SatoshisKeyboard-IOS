#!/usr/bin/env python3
"""
KANON HEX — mutasyon koşusu

  MK1 · kaynağa ham `Color(hex: "F59E0B")` (brandAmber) eklenir     → 🔴 (mandal artar)
  MK2 · kaynağa ham veri dizesi `"FFD700"` (brandGold) eklenir     → 🔴
  KONTROL · yorumda palet hex'i anılır                             → 🟢 (yorum sayılmaz)
  MK3 · küçük harf + `#` (`"#f59e0b"`)                              → 🔴 1 kopya
  MK4 · bitişik iki dize (`"F59E0B"FFD700"`, tırnak paylaşılır)     → 🔴 2 kopya
  MK5 · aynı satırda iki dize                                       → 🔴 2 kopya
  KONTROL2 · 7 haneli / tırnaksız hex                               → 🟢
  (MK3–MK5 Blok 505: satır × palet `re.search` döngüsü tek regex + küme
   kesişimine çevrildi; eski davranışla sayı sayı aynı olduğunu bunlar kilitler.)
Sahte dosya sonda silinir; taban dosyası yedeklenir ve geri konur (mutasyon tabanı DÜŞÜRMEZ ama koruma).
Kaynağı değiştirir — keşif deseni tek parça yazılmaz.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
SAHTE = IOS / 'CryptoHighway/ZzKanonHexMutasyon.swift'
TABAN = IOS / 'tools/numbers/kanon_hex_taban.txt'
YEDEK = IOS / 'tools/numbers/.mutasyon-kanon-hex'
NOBET = IOS / 'tools/numbers/kanon_hex_guard.py'
YEDEK.mkdir(parents=True, exist_ok=True)


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def nobet():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def main():
    yedek = YEDEK / 'kanon_hex_taban.txt'
    shutil.copyfile(TABAN, yedek)
    ilk = sha(TABAN)
    kod, cikti = nobet()
    print(f"M0 (temiz)                                   exit={kod}  {cikti.splitlines()[-1] if cikti else ''}")
    if kod != 0:
        print("🔴 M0 yeşil değil"); return 1
    sonuc = []

    def adim(ad, bekle, icerik, adet=None):
        shutil.copyfile(yedek, TABAN)
        SAHTE.write_text(icerik, encoding='utf-8')
        kod, cikti = nobet()
        SAHTE.unlink()
        shutil.copyfile(yedek, TABAN)
        ok = kod == bekle
        if adet is not None:
            ok = ok and f"ARTTI {adet} > taban" in cikti
        print(f"{'✅' if ok else '🔴'} {ad:<45} exit={kod} (beklenen {bekle})")
        for l in cikti.splitlines():
            if l.strip().startswith("✕") or "ARTTI" in l:
                print(f"    {l.strip()[:110]}")
        sonuc.append(ok)

    adim("MK1 · ham Color(hex: brandAmber) eklenir", 1, 'import SwiftUI\nlet zz = Color(hex: "F59E0B")\n')
    adim("MK2 · ham veri dizesi brandGold eklenir", 1, 'let zz = ["color": "FFD700"]\n')
    adim("KONTROL · yorumda palet hex'i", 0, '// F59E0B yorumda — sayılmaz\nlet zz = 1\n')
    adim("MK3 · küçük harf + # (1 kopya)", 1, 'let zz = "#f59e0b"\n', adet=1)
    adim("MK4 · bitişik iki dize (2 kopya)", 1, 'let zz = "F59E0B"FFD700"\n', adet=2)
    adim("MK5 · aynı satırda iki dize (2 kopya)", 1, 'let zz = ["F59E0B", "#FFD700"]\n', adet=2)
    adim("KONTROL2 · 7 haneli / tırnaksız hex", 0, 'let zz = ["F59E0B0", F59E0B]\n')

    kod, cikti = nobet()
    ayni = sha(TABAN) == ilk and not SAHTE.exists()
    print(f"\nGERİ → M0 exit={kod} · taban bire bir: {ayni}")
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ KEŞİF DESENİ BİLEREK TEK PARÇA YAZILMADI: bu betik KAYNAĞI DEĞİŞTİRİR (nobetler.sh yasası).
# Elle koşum:  python3 tools/numbers/kanon_hex_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
