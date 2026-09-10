#!/usr/bin/env python3
"""
VOICEOVER KUMANDA — mutasyon koşusu (15.4)

  MV1 · Header.swift'te başlık dokunuşunun `.accessibilityAddTraits(.isButton)` satırı silinir → Y1 SESSİZ
  MV2 · SetCompletionHost'tan `.accessibilityAction(.escape)` satırı silinir                → Y2 ARKA PLAN
  MV3 · Header.swift'te dokunuşun üstüne sahte `a11y:[YOK] — …` yorumu eklenir                → Y4 MANDAL
  KONTROL · Header.swift'te sıradan bir yorum değişir                                         → YEŞİL
Yedek DİSKTE (`.orijinal` sonekli — nöbet DEĞİL); SHA karşılaştırması.
"""
import hashlib
import re
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
HEADER = IOS / 'CryptoHighway/Components/Common/Header.swift'
SETC = IOS / 'CryptoHighway/Components/Identity/SetCompletionHost.swift'
NOBET = IOS / 'tools/numbers/voiceover_kumanda_guard.py'
YEDEK = IOS / 'tools/numbers/.mutasyon-voiceover-kumanda'
YEDEK.mkdir(parents=True, exist_ok=True)
HEDEF = {HEADER: YEDEK / 'Header.swift.orijinal', SETC: YEDEK / 'SetCompletionHost.swift.orijinal'}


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

    def mv1():
        s = HEADER.read_text(encoding='utf-8')
        s2 = re.sub(r"\n\s*\.accessibilityAddTraits\(\.isButton\)[^\n]*", "", s, count=1)
        assert s2 != s, "MV1 çıpa"; HEADER.write_text(s2, encoding='utf-8')
    adim("MV1 · Header başlık dokunuşu trait'ini kaybeder", "Y1 SESSİZ", mv1)

    def mv2():
        s = SETC.read_text(encoding='utf-8')
        s2 = re.sub(r"\n\s*\.accessibilityAction\(\.escape\)[^\n]*", "", s, count=1)
        assert s2 != s, "MV2 çıpa"; SETC.write_text(s2, encoding='utf-8')
    adim("MV2 · SetCompletionHost kaçışını kaybeder", "Y2 ARKA PLAN", mv2)

    def mv3():
        L = HEADER.read_text(encoding='utf-8').split('\n')
        i = next(i for i, l in enumerate(L) if '.onTapGesture {' in l)
        L.insert(i, "                    // a11y:[YOK] — sahte muafiyet (mutasyon)")
        HEADER.write_text('\n'.join(L), encoding='utf-8')
    adim("MV3 · sahte a11y:[YOK] muafiyeti eklenir", "Y4 MANDAL", mv3)

    def kontrol():
        s = HEADER.read_text(encoding='utf-8')
        HEADER.write_text(s.replace("// Çekmece açılışı her ekranda yaşanır", "// Cekmece acilisi her ekranda yasanir (kontrol)", 1), encoding='utf-8')
    adim("KONTROL · sıradan yorum değişir", None, kontrol)

    geri()
    kod, cikti = nobet()
    ayni = all(sha(c) == ilk[c] for c in HEDEF)
    print(f"\nGERİ → M0 exit={kod} · dosyalar bire bir: {ayni}")
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ KEŞİF DESENİ BİLEREK TEK PARÇA YAZILMADI: bu betik KAYNAĞI DEĞİŞTİRİR (nobetler.sh yasası).
# Elle koşum:  python3 tools/numbers/voiceover_kumanda_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
