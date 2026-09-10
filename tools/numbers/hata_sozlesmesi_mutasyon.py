#!/usr/bin/env python3
"""
HATA SÖZLEŞMESİ — kural 6 genişlemesi (10.7) mutasyon koşusu

  MH1 · `FRIEND_USER_NOT_FOUND` mapper girdisi silinir          → 🔴 "CANLI YÜZEY kodları CÜMLEYE çevrilmiyor"
  MH2 · nöbetin önek listesi sosyal dörtlüyü kaybeder (kendini körleştirir) → 🔴 "VAKUM: canlı yüzey zorunlu kümesi"
  KONTROL · ErrorMapper'da yorum değişir                           → YEŞİL
Yedek DİSKTE; SHA karşılaştırması. Kaynağı ve nöbeti değiştirir — keşif deseni tek parça yazılmaz.
"""
import hashlib
import re
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
MAPPER = IOS / 'CryptoHighway/Utils/ErrorMapper.swift'
NOBET = IOS / 'tools/numbers/hata_sozlesmesi_guard.py'
YEDEK = IOS / 'tools/numbers/.mutasyon-hata-sozlesmesi'
YEDEK.mkdir(parents=True, exist_ok=True)
# ⚠ Yedek adı `.orijinal` sonekli: nöbetin birebir `.py` kopyası diske düşünce nobetler.sh
#   onu 244. nöbet sanıp koşturdu (2026-09-10, yanlış kökten kırmızı). Yedek nöbet DEĞİLDİR.
HEDEF = {MAPPER: YEDEK / 'ErrorMapper.swift.orijinal', NOBET: YEDEK / 'hata_sozlesmesi_guard.py.orijinal'}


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
        print(f"{'✅' if ok else '🔴'} {ad:<45} exit={kod} (beklenen {bekle})")
        for l in cikti.splitlines():
            if l.strip().startswith("•"):
                print(f"    {l.strip()[:110]}")
        sonuc.append(ok)

    def mh1():
        s = MAPPER.read_text(encoding='utf-8')
        s2 = re.sub(r'^\s*"FRIEND_USER_NOT_FOUND": \(code: \.\w+, key: "[^"]+"\),\n', "", s, count=1, flags=re.M)
        assert s2 != s, "MH1 çıpa"; MAPPER.write_text(s2, encoding='utf-8')
    adim("MH1 · FRIEND_USER_NOT_FOUND eşlemesi silinir", "CANLI YÜZEY kodları CÜMLEYE çevrilmiyor", mh1)

    def mh2():
        s = NOBET.read_text(encoding='utf-8')
        eski = 'CANLI_YUZEY_ONEKLERI = ("CHAT_", "BLOCK_", "REPORT_", "FRIEND_", "GIFT_", "BARTER_", "CLASH_")'
        assert eski in s, "MH2 çıpa"
        NOBET.write_text(s.replace(eski, 'CANLI_YUZEY_ONEKLERI = ("CHAT_", "BLOCK_", "REPORT_")', 1), encoding='utf-8')
    adim("MH2 · önek listesi sosyal dörtlüyü kaybeder", "VAKUM: canlı yüzey zorunlu kümesi", mh2)

    def kontrol():
        s = MAPPER.read_text(encoding='utf-8')
        MAPPER.write_text(s.replace("// ── 10.7 SOSYAL SÖZLEŞME", "// ── 10.7 SOSYAL SOZLESME (kontrol)", 1), encoding='utf-8')
    adim("KONTROL · yorum değişir", None, kontrol)

    geri()
    kod, cikti = nobet()
    ayni = all(sha(c) == ilk[c] for c in HEDEF)
    print(f"\nGERİ → M0 exit={kod} · dosyalar bire bir: {ayni}")
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ KEŞİF DESENİ BİLEREK TEK PARÇA YAZILMADI: bu betik KAYNAĞI ve NÖBETİ DEĞİŞTİRİR (nobetler.sh yasası).
# Elle koşum:  python3 tools/numbers/hata_sozlesmesi_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
