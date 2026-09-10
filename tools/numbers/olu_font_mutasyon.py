#!/usr/bin/env python3
"""
ÖLÜ FONT — mutasyon koşusu (`olu_font_guard` gerçekten ısırıyor mu)

  MF1 · plist'e diskte olmayan `DMSans-Bold.ttf` kaydı geri konur     → Y1
  MF2 · Inter Black'i isteyen tek `.custom("Inter18pt-Black"` sökülür… (ailenin başka ağırlıkları istendiği için Y2 yeşil kalır — ölçüldü; bu mutasyon YAZILMADI)
  MF2 · diske sahte bir `Zz-Regular.ttf` konur, plist'e yazılır          → Y2 (kodda isteyen yok)
  MF3 · diske plist'siz sahte `Zz-Regular.ttf` konur                     → Y3
  MF4 · bir dosyaya `.dmSans(` çağrısı eklenir                           → Y4
  KONTROL · Font.swift'te yorum satırı değişir                          → YEŞİL
Yedek DİSKTE; her adım geri yazar; SHA karşılaştırması. Kaynağı değiştirir — keşif deseni tek parça yazılmaz.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
YEDEK = IOS / 'tools' / 'numbers' / '.mutasyon-olu-font'
PLIST = IOS / 'CryptoHighway/Info.plist'
FONT_SWIFT = IOS / 'CryptoHighway/Extensions&Enums/Font.swift'
SAHTE = IOS / 'CryptoHighway/Fonts/Zz-Regular.ttf'
NOBET = IOS / 'tools/numbers/olu_font_guard.py'
YEDEK.mkdir(parents=True, exist_ok=True)
HEDEF = {PLIST: YEDEK / 'Info.plist', FONT_SWIFT: YEDEK / 'Font.swift'}


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def yedekle():
    for c, y in HEDEF.items():
        shutil.copyfile(c, y)


def geri_yaz():
    for c, y in HEDEF.items():
        if y.exists():
            shutil.copyfile(y, c)
    if SAHTE.exists():
        SAHTE.unlink()


def nobet():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def plist_ekle(ad):
    s = PLIST.read_text(encoding='utf-8')
    capa = "<key>UIAppFonts</key>\n\t<array>\n"
    assert s.count(capa) == 1, "plist çapası"
    PLIST.write_text(s.replace(capa, capa + "\t\t<string>%s</string>\n" % ad, 1), encoding='utf-8')


def main():
    yedekle()
    ilk = {c: sha(c) for c in HEDEF}
    kod, cikti = nobet()
    print(f"M0 (temiz)                                   exit={kod}  {cikti.splitlines()[-1] if cikti else ''}")
    if kod != 0:
        print("🔴 M0 yeşil değil"); return 1
    sonuc = []

    def adim(ad, yasa, uygula):
        geri_yaz()
        uygula()
        kod, cikti = nobet()
        geri_yaz()
        bekle = 0 if yasa == "YEŞİL" else 1
        ok = kod == bekle and (yasa == "YEŞİL" or any(l.strip().startswith("✕ " + yasa) for l in cikti.splitlines()))
        print(f"{'✅' if ok else '🔴'} {ad:<45} exit={kod} (beklenen {bekle})")
        for l in cikti.splitlines():
            if l.strip().startswith("✕"):
                print(f"    {l.strip()}")
        sonuc.append(ok)

    adim("MF1 · plist'e diskte olmayan DMSans kaydı", "Y1", lambda: plist_ekle("DMSans-Bold.ttf"))

    def mf2():
        SAHTE.write_bytes(b"\x00")
        plist_ekle("Zz-Regular.ttf")
    adim("MF2 · kayıtlı ama kodda istenmeyen font", "Y2", mf2)
    adim("MF3 · diskte plist'siz font", "Y3", lambda: SAHTE.write_bytes(b"\x00"))

    def mf4():
        s = FONT_SWIFT.read_text(encoding='utf-8')
        FONT_SWIFT.write_text(s + "\nextension Font { static var zz: Font { .dmSans(10) } }\n", encoding='utf-8')
    adim("MF4 · `.dmSans(` aliası geri gelir", "Y4", mf4)

    def kontrol():
        s = FONT_SWIFT.read_text(encoding='utf-8')
        FONT_SWIFT.write_text(s.replace("// The Reader tipografisi", "// The Reader yazı dili", 1), encoding='utf-8')
    adim("KONTROL · yorum değişir", "YEŞİL", kontrol)

    geri_yaz()
    kod, cikti = nobet()
    ayni = all(sha(c) == ilk[c] for c in HEDEF) and not SAHTE.exists()
    print(f"\nGERİ YAZILDI → M0 exit={kod} · dosyalar yedekle bire bir: {ayni}")
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ KEŞİF DESENİ BİLEREK TEK PARÇA YAZILMADI: bu betik KAYNAĞI DEĞİŞTİRİR (nobetler.sh yasası).
# Elle koşum:  python3 tools/numbers/olu_font_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
