#!/usr/bin/env python3
"""
PARA YÜZEYİ TAM RAKAM — mutasyon koşusu (2026-09-10) · tools/numbers/para_yuzeyi_tam_rakam_guard.py

  MP1 · LiveEventDetailView ödülü `formatToShortNumber("\\(gold)")`e döner   → Y1 (+Y3)
  MP2 · VIPStatusView'a yerel `/ 1_000 … "K"` kısaltıcı girer                 → Y2
  MP3 · HighwayPassView basamak ödülü `formatToShortNumber(String(tier.deltaGold))` → Y1 (+Y3)
  MP4 · LFAStore uyarısı `onegetsuP1XShort`a döner                             → Y3
  KONTROL · LiveEventDetailView'da yorum değişir                               → YEŞİL
Yedek DİSKTE (`.orijinal`); SHA karşılaştırması. Kaynağı DEĞİŞTİRİR — nobetler.sh ile eşzamanlı koşulmaz.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
LE = IOS / "CryptoHighway/View/Main/LiveEventDetailView.swift"
VIP = IOS / "CryptoHighway/View/Main/VIP/VIPStatusView.swift"
HP = IOS / "CryptoHighway/View/Main/HighwayPassView.swift"
LS = IOS / "CryptoHighway/Model/LFAStore.swift"
NOBET = IOS / "tools/numbers/para_yuzeyi_tam_rakam_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-para-yuzeyi"
YEDEK.mkdir(parents=True, exist_ok=True)
HEDEF = {LE: YEDEK / "LiveEventDetailView.swift.orijinal", VIP: YEDEK / "VIPStatusView.swift.orijinal",
         HP: YEDEK / "HighwayPassView.swift.orijinal", LS: YEDEK / "LFAStore.swift.orijinal"}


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

    adim("MP1 · etkinlik ödülü kısaltmaya döner", "Y1", lambda: degis(
        LE, 'Text("+\\(TrueScale.exact(gold, dil: AppLocale.paraDili)) Gold")', 'Text("+\\(formatToShortNumber("\\(gold)")) Gold")'))
    adim("MP2 · VIP'e yerel K kısaltıcı girer", "Y2", lambda: ekle(
        VIP, 'private func mutasyonKisa(_ v: Int) -> String { v >= 1_000 ? "\\(v / 1_000)" + "K" : "\\(v)" }'))
    adim("MP3 · pass basamağı kısaltmaya döner", "Y1", lambda: degis(
        HP, 'Text("+\\(TrueScale.exact(tier.deltaGold, dil: AppLocale.paraDili))g")', 'Text("+\\(formatToShortNumber(String(tier.deltaGold)))g")'))
    adim("MP4 · uyarı Short'a döner", "Y3", lambda: degis(LS, "LFACost.onegetsuP1XExact", "LFACost.onegetsuP1XShort"))
    adim("KONTROL · yorum değişir", None, lambda: ekle(LE, "// mutasyon kontrol: yorum kapı değildir"))

    geri()
    kod, _ = nobet()
    ayni = all(sha(c) == ilk[c] for c in HEDEF)
    print("\nGERİ → M0 exit=%d · dört dosya bire bir: %s" % (kod, ayni))
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ Nöbet keşif deseni (exit çağrısı doğrudan main üstünde) TEK PARÇA yazılmaz —
#   yorumda bile: nobetler.sh metne bakar (odul_seridi emsali — yorum kodu taklit eder).
# Elle koşum:  python3 tools/numbers/para_yuzeyi_tam_rakam_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
