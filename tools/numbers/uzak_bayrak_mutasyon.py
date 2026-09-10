#!/usr/bin/env python3
"""
UZAK BAYRAK — mutasyon koşusu (19.7)

  MU1 · `riftSurfaceEnabled` yeniden sabit olur (`static let … = true`)        → Y1
  MU2 · `riftRemoteFlag` anahtarı yazım hatası ("PHOTON_ENABLD")                → Y2 (sunucu defterinde yok)
  MU3 · GamesHubView `RemoteConfigManager.shared`ı gözlemeyi bırakır            → Y3
  MU4 · `--sunucu` sahte kök: bayrak defteri yok                                → VAKUM
  KONTROL · FeatureGate'te yorum değişir                                        → YEŞİL
Yedek DİSKTE (`.orijinal`); SHA karşılaştırması. Kaynağı DEĞİŞTİRİR — nobetler.sh ile eşzamanlı koşulmaz.
"""
import hashlib
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
FG = IOS / 'CryptoHighway/Utils/FeatureGate.swift'
GH = IOS / 'CryptoHighway/View/Main/Games/GamesHubView.swift'
NOBET = IOS / 'tools/numbers/uzak_bayrak_guard.py'
YEDEK = IOS / 'tools/numbers/.mutasyon-uzak-bayrak'
YEDEK.mkdir(parents=True, exist_ok=True)
HEDEF = {FG: YEDEK / 'FeatureGate.swift.orijinal', GH: YEDEK / 'GamesHubView.swift.orijinal'}


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def geri():
    for c, y in HEDEF.items():
        shutil.copyfile(y, c)


def nobet(*ek):
    p = subprocess.run([sys.executable, str(NOBET), *ek], capture_output=True, text=True)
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

    def adim(ad, imza, uygula, ek=()):
        geri(); uygula()
        kod, cikti = nobet(*ek); geri()
        bekle = 0 if imza is None else 1
        ok = kod == bekle and (imza is None or imza in cikti)
        print(f"{'✅' if ok else '🔴'} {ad:<50} exit={kod} (beklenen {bekle})")
        for l in cikti.splitlines():
            if l.strip().startswith("✕") or l.startswith("🔴"):
                print(f"    {l.strip()[:110]}")
        sonuc.append(ok)

    def mu1():
        s = FG.read_text(encoding='utf-8')
        eski = "static var riftSurfaceEnabled: Bool { RemoteConfigManager.shared.isEnabled(riftRemoteFlag) }"
        assert eski in s, "MU1 çıpa"; FG.write_text(s.replace(eski, "static let riftSurfaceEnabled = true", 1), encoding='utf-8')
    adim("MU1 · rift kapısı yeniden sabit olur", "Y1 `riftSurfaceEnabled`", mu1)

    def mu2():
        s = FG.read_text(encoding='utf-8')
        eski = 'static let riftRemoteFlag = "PHOTON_ENABLED"'
        assert eski in s, "MU2 çıpa"; FG.write_text(s.replace(eski, 'static let riftRemoteFlag = "PHOTON_ENABLD"', 1), encoding='utf-8')
    adim("MU2 · anahtar yazım hatası", "Y2", mu2)

    def mu3():
        s = GH.read_text(encoding='utf-8')
        s2 = re.sub(r"\n\s*@ObservedObject private var remoteFlags = RemoteConfigManager\.shared", "", s, count=1)
        assert s2 != s, "MU3 çıpa"; GH.write_text(s2, encoding='utf-8')
    adim("MU3 · GamesHub bayrağı gözlemeyi bırakır", "Y3", mu3)

    sahte = tempfile.mkdtemp(prefix="sahte-sunucu-")
    adim("MU4 · sahte sunucu: defter yok", "VAKUM", lambda: None, ("--sunucu", sahte))
    shutil.rmtree(sahte)

    def kontrol():
        s = FG.read_text(encoding='utf-8')
        FG.write_text(s.replace("/// 🔴 SABİT DEĞİL, UZAK BAYRAK", "/// 🔴 SABIT DEGIL, UZAK BAYRAK (kontrol)", 1), encoding='utf-8')
    adim("KONTROL · yorum değişir", None, kontrol)

    geri()
    kod, _ = nobet()
    ayni = all(sha(c) == ilk[c] for c in HEDEF)
    print(f"\nGERİ → M0 exit={kod} · dosyalar bire bir: {ayni}")
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ KEŞİF DESENİ BİLEREK TEK PARÇA YAZILMADI: bu betik KAYNAĞI DEĞİŞTİRİR (nobetler.sh yasası).
# Elle koşum:  python3 tools/numbers/uzak_bayrak_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
