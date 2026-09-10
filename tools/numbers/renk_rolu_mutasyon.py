#!/usr/bin/env python3
"""
RENK ROLÜ — mutasyon koşusu

  MR1 · sistem `.red` geri gelir (`.foregroundStyle(.red)`)                → Y1
  MR2 · PnL zararı hata rengine döner (`isLoss ? .colorError`)            → Y2
  MR3 · ham kırmızı hex eklenir (`Color(hex: "FF0000")`)                  → Y3 (mandal 15 → 16)
  KONTROL · `case .red:` enum eşleşmesi ve yorumda `.red`                 → YEŞİL
Sahte dosya + taban yedeği; sonda SHA. Kaynağı değiştirir — keşif deseni tek parça yazılmaz.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
SAHTE = IOS / 'CryptoHighway/ZzRenkRoluMutasyon.swift'
TABAN = IOS / 'tools/numbers/renk_rolu_taban.txt'
YEDEK = IOS / 'tools/numbers/.mutasyon-renk-rolu'
NOBET = IOS / 'tools/numbers/renk_rolu_guard.py'
YEDEK.mkdir(parents=True, exist_ok=True)


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def nobet():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def main():
    yedek = YEDEK / 'renk_rolu_taban.txt'
    shutil.copyfile(TABAN, yedek)
    ilk = sha(TABAN)
    kod, cikti = nobet()
    print(f"M0 (temiz)                                   exit={kod}  {cikti.splitlines()[-1] if cikti else ''}")
    if kod != 0:
        print("🔴 M0 yeşil değil"); return 1
    sonuc = []

    def adim(ad, yasa, icerik):
        shutil.copyfile(yedek, TABAN)
        SAHTE.write_text(icerik, encoding='utf-8')
        kod, cikti = nobet()
        SAHTE.unlink()
        shutil.copyfile(yedek, TABAN)
        bekle = 0 if yasa == "YEŞİL" else 1
        ok = kod == bekle and (yasa == "YEŞİL" or any(l.strip().startswith("✕ " + yasa) for l in cikti.splitlines()))
        print(f"{'✅' if ok else '🔴'} {ad:<45} exit={kod} (beklenen {bekle})")
        for l in cikti.splitlines():
            if l.strip().startswith("✕"):
                print(f"    {l.strip()[:110]}")
        sonuc.append(ok)

    adim("MR1 · sistem .red geri gelir", "Y1",
         'import SwiftUI\nstruct Zz: View { var body: some View { Text("x").foregroundStyle(.red) } }\n')
    adim("MR2 · zarar hata rengine döner", "Y2",
         'import SwiftUI\nlet isLoss = true\nlet zz: Color = isLoss ? .colorError : .colorPrimary1\n')
    adim("MR3 · ham kırmızı hex eklenir", "Y3",
         'import SwiftUI\nlet zz = Color(hex: "FF0000")\n')
    adim("KONTROL · enum case .red + yorum", "YEŞİL",
         'import SwiftUI\nenum Renk { case red, green }\nfunc f(_ r: Renk) -> Int { switch r { case .red: return 1; case .green: return 2 } }\n// .foregroundStyle(.red) yorumda\n')

    kod, cikti = nobet()
    ayni = sha(TABAN) == ilk and not SAHTE.exists()
    print(f"\nGERİ → M0 exit={kod} · taban bire bir: {ayni}")
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ KEŞİF DESENİ BİLEREK TEK PARÇA YAZILMADI: bu betik KAYNAĞI DEĞİŞTİRİR (nobetler.sh yasası).
# Elle koşum:  python3 tools/numbers/renk_rolu_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
