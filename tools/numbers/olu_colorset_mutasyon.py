#!/usr/bin/env python3
"""
ÖLÜ COLORSET — mutasyon koşusu

  MC1 · pakete kodda anılmayan `Zz.colorset` eklenir            → 🔴 (Y1)
  MC2 · anılan bir colorset'in tek kullanımı başka ada çevrilir (color-surface-dark3, 1 çağrı) → 🔴 (Y1)
  ⚠ Çıpa M1-E E1-8'de değişti: `lfaFirstPurple` yalnız bir YORUMDA kalmıştı (sk'de de), koşu
    'çıpa yok' diye duruyordu; `Color.colorSurfaceDark3` (MainTabView, Classic kökü) tek kullanım.
  KONTROL · Color.swift'te yorum satırı değişir                 → 🟢
Sahte colorset dizini ve dosya yedeği koşu sonunda geri alınır; SHA karşılaştırması basılır.
Kaynağı değiştirir — keşif deseni tek parça yazılmaz.
"""
import hashlib
import re
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
KAYNAK = IOS / 'CryptoHighway'
YEDEK = IOS / 'tools' / 'numbers' / '.mutasyon-olu-colorset'
SAHTE = KAYNAK / 'Assets.xcassets' / 'Colors' / 'Zz.colorset'
NOBET = IOS / 'tools/numbers/olu_colorset_guard.py'
COLOR_SWIFT = KAYNAK / 'Extensions&Enums' / 'Color.swift'
YEDEK.mkdir(parents=True, exist_ok=True)


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def nobet():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def bul_tek_kullanim(sembol):
    """`.lfaFirstPurple` gibi tek çağrılı bir sembolün geçtiği dosyayı bulur."""
    for p in KAYNAK.rglob('*.swift'):
        s = p.read_text(encoding='utf-8', errors='replace')
        if re.search(r'(?<![A-Za-z0-9_])(?:Color)?\.%s\b' % sembol, s):
            return p
    return None


def main():
    kod, cikti = nobet()
    print(f"M0 (temiz)                                   exit={kod}  {cikti}")
    if kod != 0:
        print("🔴 M0 yeşil değil"); return 1
    sonuc = []
    # MC1
    SAHTE.mkdir(parents=True, exist_ok=True)
    (SAHTE / 'Contents.json').write_text('{"info":{"version":1,"author":"xcode"}}', encoding='utf-8')
    kod, cikti = nobet()
    shutil.rmtree(SAHTE)
    ok = kod == 1 and 'Zz' in cikti
    print(f"{'✅' if ok else '🔴'} MC1 · anılmayan Zz.colorset eklenir           exit={kod} (beklenen 1)")
    sonuc.append(ok)
    # MC2
    dosya = bul_tek_kullanim('colorSurfaceDark3')
    if dosya is None:
        print("🔴 MC2 · çıpa yok (colorSurfaceDark3 kullanımı bulunamadı)"); return 1
    yedek = YEDEK / dosya.name
    shutil.copyfile(dosya, yedek)
    ilk = sha(dosya)
    s = dosya.read_text(encoding='utf-8')
    dosya.write_text(re.sub(r'(?<![A-Za-z0-9_])((?:Color)?\.)colorSurfaceDark3\b', r'\1colorSurfaceDark', s), encoding='utf-8')
    kod, cikti = nobet()
    shutil.copyfile(yedek, dosya)
    ok = kod == 1 and 'color-surface-dark3' in cikti
    print(f"{'✅' if ok else '🔴'} MC2 · tek kullanımlı colorset ölür ({dosya.name}) exit={kod} (beklenen 1)")
    sonuc.append(ok)
    # KONTROL
    yedek2 = YEDEK / 'Color.swift'
    shutil.copyfile(COLOR_SWIFT, yedek2)
    ilk2 = sha(COLOR_SWIFT)
    COLOR_SWIFT.write_text(COLOR_SWIFT.read_text(encoding='utf-8') + "\n// KONTROL: new-primary yorumda anılır, sayılmaz\n", encoding='utf-8')
    kod, cikti = nobet()
    shutil.copyfile(yedek2, COLOR_SWIFT)
    ok = kod == 0
    print(f"{'✅' if ok else '🔴'} KONTROL · yorumda colorset adı              exit={kod} (beklenen 0)")
    sonuc.append(ok)
    kod, cikti = nobet()
    ayni = sha(dosya) == ilk and sha(COLOR_SWIFT) == ilk2 and not SAHTE.exists()
    print(f"\nGERİ YAZILDI → M0 exit={kod} · dosyalar bire bir: {ayni}")
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ KEŞİF DESENİ BİLEREK TEK PARÇA YAZILMADI: bu betik KAYNAĞI DEĞİŞTİRİR (nobetler.sh yasası).
# Elle koşum:  python3 tools/numbers/olu_colorset_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
