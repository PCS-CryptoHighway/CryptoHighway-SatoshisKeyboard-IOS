#!/usr/bin/env python3
"""
SOSYAL HATA SÖZLEŞMESİ — mutasyon koşusu

  MS1 · `backendErrorMap`ten `GIFT_SELF` girdisi silinir       → Y1
  MS2 · TR tablosundan `errors.social.barterSelf` satırı silinir → Y2
  KONTROL · ErrorMapper'da yorum değişir                       → YEŞİL
Yedek DİSKTE; SHA karşılaştırması. Kaynağı değiştirir — keşif deseni tek parça yazılmaz.
"""
import hashlib
import re
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
MAPPER = IOS / 'CryptoHighway/Utils/ErrorMapper.swift'
TR = IOS / 'CryptoHighway/Localization/tr.lproj/Localizable.strings'
YEDEK = IOS / 'tools/numbers/.mutasyon-sosyal-hata'
NOBET = IOS / 'tools/numbers/sosyal_hata_sozlesmesi_guard.py'
YEDEK.mkdir(parents=True, exist_ok=True)
HEDEF = {MAPPER: YEDEK / 'ErrorMapper.swift.orijinal', TR: YEDEK / 'tr.strings.orijinal'}  # yedek taranmasın


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def geri():
    for c, y in HEDEF.items():
        shutil.copyfile(y, c)


def nobet():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def main():
    for c, y in HEDEF.items():
        shutil.copyfile(c, y)
    ilk = {c: sha(c) for c in HEDEF}
    kod, cikti = nobet()
    print(f"M0 (temiz)                                   exit={kod}  {cikti}")
    if kod != 0:
        print("🔴 M0 yeşil değil"); return 1
    sonuc = []

    def adim(ad, yasa, uygula):
        geri(); uygula()
        kod, cikti = nobet(); geri()
        bekle = 0 if yasa == "YEŞİL" else 1
        ok = kod == bekle and (yasa == "YEŞİL" or any(l.strip().startswith("✕ " + yasa) for l in cikti.splitlines()))
        print(f"{'✅' if ok else '🔴'} {ad:<45} exit={kod} (beklenen {bekle})")
        for l in cikti.splitlines():
            if l.strip().startswith("✕"):
                print(f"    {l.strip()[:100]}")
        sonuc.append(ok)

    def ms1():
        s = MAPPER.read_text(encoding='utf-8')
        s2 = re.sub(r'^\s*"GIFT_SELF": \(code: \.\w+, key: "[^"]+"\),\n', "", s, count=1, flags=re.M)
        assert s2 != s, "MS1 çıpa"; MAPPER.write_text(s2, encoding='utf-8')
    adim("MS1 · GIFT_SELF eşlemesi silinir", "Y1", ms1)

    def ms2():
        s = TR.read_text(encoding='utf-8')
        s2 = re.sub(r'^"errors\.social\.barterSelf" = "[^"]+";\n', "", s, count=1, flags=re.M)
        assert s2 != s, "MS2 çıpa"; TR.write_text(s2, encoding='utf-8')
    adim("MS2 · TR barterSelf satırı silinir", "Y2", ms2)

    def kontrol():
        s = MAPPER.read_text(encoding='utf-8')
        MAPPER.write_text(s.replace("// ── 10.7 SOSYAL SÖZLEŞME", "// ── 10.7 SOSYAL SOZLESME (kontrol)", 1), encoding='utf-8')
    adim("KONTROL · yorum değişir", "YEŞİL", kontrol)

    geri()
    kod, cikti = nobet()
    ayni = all(sha(c) == ilk[c] for c in HEDEF)
    print(f"\nGERİ → M0 exit={kod} · dosyalar bire bir: {ayni}")
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ KEŞİF DESENİ BİLEREK TEK PARÇA YAZILMADI: bu betik KAYNAĞI DEĞİŞTİRİR (nobetler.sh yasası).
# Elle koşum:  python3 tools/numbers/sosyal_hata_sozlesmesi_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
