#!/usr/bin/env python3
"""
DEVRE DIŞI CTA — mutasyon koşusu (15.2)

  MD1 · CustomButton zemini `isEnabled` şeklini kaybeder (`bgColor` düz)         → Y1
  MD2 · BarterSheet'te ilk CustomButton zincirine `.opacity(x ? 0.6 : 1)` eklenir → Y2 zincir
  MD3 · LinkAccountSheet `bgColor: .brand,` → `canSendCode ? .brand : .gray,`     → Y2/Y4
  KONTROL · CustomButton'da yorum değişir                                          → YEŞİL
Yedek DİSKTE (`.orijinal`); SHA karşılaştırması.
"""
import hashlib
import re
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
CB = IOS / 'CryptoHighway/Components/Common/CustomButton.swift'
BARTER = IOS / 'CryptoHighway/Components/Friends/BarterSheet.swift'
LINK = IOS / 'CryptoHighway/View/Auth/LinkAccountSheet.swift'
NOBET = IOS / 'tools/numbers/devre_disi_cta_guard.py'
YEDEK = IOS / 'tools/numbers/.mutasyon-devre-disi-cta'
YEDEK.mkdir(parents=True, exist_ok=True)
HEDEF = {CB: YEDEK / 'CustomButton.swift.orijinal', BARTER: YEDEK / 'BarterSheet.swift.orijinal', LINK: YEDEK / 'LinkAccountSheet.swift.orijinal'}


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
    print(f"M0 (temiz)                                   exit={kod}  {cikti.splitlines()[0][:90]}")
    if kod != 0:
        print("🔴 M0 yeşil değil"); return 1
    sonuc = []

    def adim(ad, imza, uygula):
        geri(); uygula()
        kod, cikti = nobet(); geri()
        bekle = 0 if imza is None else 1
        ok = kod == bekle and (imza is None or imza in cikti)
        print(f"{'✅' if ok else '🔴'} {ad:<52} exit={kod} (beklenen {bekle})")
        for l in cikti.splitlines():
            if l.strip().startswith("✕"):
                print(f"    {l.strip()[:110]}")
        sonuc.append(ok)

    def md1():
        s = CB.read_text(encoding='utf-8')
        eski = ".foregroundStyle(isEnabled ? bgColor : Color.colorSurfaceDark)"
        assert eski in s, "MD1 çıpa"; CB.write_text(s.replace(eski, ".foregroundStyle(bgColor)", 1), encoding='utf-8')
    adim("MD1 · CustomButton zemini isEnabled şeklini kaybeder", "Y1", md1)

    def md2():
        L = BARTER.read_text(encoding='utf-8').split('\n')
        i = next(i for i, l in enumerate(L) if '.disabled(vm.secili.isEmpty || vm.isSaving)' in l)
        L.insert(i + 1, "                .opacity(vm.secili.isEmpty || vm.isSaving ? 0.6 : 1)")
        BARTER.write_text('\n'.join(L), encoding='utf-8')
    adim("MD2 · BarterSheet zincirine koşullu opaklık döner", "Y2", md2)

    def md3():
        s = LINK.read_text(encoding='utf-8')
        assert s.count("bgColor: .brand,") >= 1, "MD3 çıpa"
        LINK.write_text(s.replace("bgColor: .brand,", "bgColor: canSendCode ? .brand : .gray,", 1), encoding='utf-8')
    adim("MD3 · LinkAccountSheet sistem grisine döner", "Y4", md3)

    def kontrol():
        s = CB.read_text(encoding='utf-8')
        CB.write_text(s.replace("// DEVRE DIŞI HÂL — TEK KANON", "// DEVRE DISI HAL — TEK KANON (kontrol)", 1), encoding='utf-8')
    adim("KONTROL · yorum değişir", None, kontrol)

    geri()
    kod, cikti = nobet()
    ayni = all(sha(c) == ilk[c] for c in HEDEF)
    print(f"\nGERİ → M0 exit={kod} · dosyalar bire bir: {ayni}")
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ KEŞİF DESENİ BİLEREK TEK PARÇA YAZILMADI: bu betik KAYNAĞI DEĞİŞTİRİR (nobetler.sh yasası).
# Elle koşum:  python3 tools/numbers/devre_disi_cta_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
