#!/usr/bin/env python3
"""
UYUM BAĞIMLILIK — mutasyon koşusu (2026-09-10) · tools/numbers/uyum_bagimlilik_guard.py

  MB1 · pbxproj'de Kingfisher ürünü `GoogleMobileAds` olur              → Y1
  MB2 · AnalyticsManager.swift'e `import FirebaseAnalytics` girer      → Y2
  MB3 · PrivacyInfo.xcprivacy NSPrivacyTracking true olur              → Y3
  MB4 · AnalyticsManager.swift'e `UIDevice.current.model` okuması girer → Y4
  MB5 · AnalyticsManager.swift'e `IOPlatformSerialNumber` girer         → Y5
  KONTROL · AnalyticsManager.swift'te yorum değişir                     → YEŞİL
Yedek DİSKTE (`.orijinal`); SHA karşılaştırması. Kaynağı DEĞİŞTİRİR — nobetler.sh ile eşzamanlı koşulmaz.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
PBX = IOS / "CryptoHighway.xcodeproj/project.pbxproj"
AM = IOS / "CryptoHighway/Service/AnalyticsManager.swift"
MF = IOS / "CryptoHighway/PrivacyInfo.xcprivacy"
NOBET = IOS / "tools/numbers/uyum_bagimlilik_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-uyum-bagimlilik"
YEDEK.mkdir(parents=True, exist_ok=True)
HEDEF = {PBX: YEDEK / "project.pbxproj.orijinal", AM: YEDEK / "AnalyticsManager.swift.orijinal", MF: YEDEK / "PrivacyInfo.xcprivacy.orijinal"}


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def geri():
    for c, y in HEDEF.items():
        shutil.copyfile(y, c)


def nobet():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def degis(p, eski, yeni):
    s = p.read_text(encoding="utf-8")
    assert s.count(eski) >= 1, "çıpa %s: %r" % (p.name, eski[:60])
    p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


def ekle(p, satir):
    p.write_text(p.read_text(encoding="utf-8") + "\n" + satir + "\n", encoding="utf-8")


def main():
    for c, y in HEDEF.items():
        shutil.copyfile(c, y)
    ilk = {c: sha(c) for c in HEDEF}
    kod, cikti = nobet()
    print("M0 (temiz)                                         exit=%d  %s" % (kod, cikti.splitlines()[0][:100]))
    if kod != 0:
        print("🔴 M0 yeşil değil"); print(cikti); return 1
    sonuc = []

    def adim(ad, imza, uygula):
        geri(); uygula()
        kod, cikti = nobet(); geri()
        bekle = 0 if imza is None else 1
        ok = kod == bekle and (imza is None or imza in cikti)
        print("%s %-50s exit=%d (beklenen %d)" % ("✅" if ok else "🔴", ad, kod, bekle))
        for l in cikti.splitlines():
            if l.strip().startswith("✕") or l.startswith("🔴"):
                print("      " + l.strip()[:150])
        sonuc.append(ok)

    adim("MB1 · Kingfisher → GoogleMobileAds", "Y1", lambda: degis(PBX, "productName = Kingfisher;", "productName = GoogleMobileAds;"))
    adim("MB2 · import FirebaseAnalytics", "Y2", lambda: ekle(AM, "import FirebaseAnalytics"))
    adim("MB3 · NSPrivacyTracking true", "Y3", lambda: degis(MF, "<key>NSPrivacyTracking</key>\n\t<false/>", "<key>NSPrivacyTracking</key>\n\t<true/>"))
    adim("MB4 · UIDevice.current.model okunur", "Y4", lambda: ekle(AM, "private let mutasyonModel = UIDevice.current.model"))
    adim("MB5 · IOPlatformSerialNumber", "Y5", lambda: ekle(AM, 'private let mutasyonSeri = "IOPlatformSerialNumber"'))
    adim("KONTROL · yorum değişir", None, lambda: ekle(AM, "// mutasyon kontrol: yorum kapı değildir"))

    geri()
    kod, _ = nobet()
    ayni = all(sha(c) == ilk[c] for c in HEDEF)
    print("\nGERİ → M0 exit=%d · üç dosya bire bir: %s" % (kod, ayni))
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ Nöbet keşif deseni (exit çağrısı doğrudan main üstünde) TEK PARÇA yazılmaz —
#   yorumda bile: nobetler.sh metne bakar (odul_seridi emsali — yorum kodu taklit eder).
# Elle koşum:  python3 tools/numbers/uyum_bagimlilik_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
