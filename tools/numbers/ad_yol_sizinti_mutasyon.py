#!/usr/bin/env python3
"""AD / YOL SIZINTISI — mutasyon sınavı (`ad_yol_sizinti_guard.py`).

Her mutasyon gerçek izlenen bir dosyaya bilerek satır ekler/siler, nöbeti
koşar, dosyayı BAYT BAYT geri koyar ve nöbeti yeniden koşar: kırmızı → geri
al → yeşil. Mutasyon metni çalışma anında kurulur; bu dosya ve karnesi ad
ya da ev dizini taşımaz (karne nöbet çıktısını maskeli taşır).

Karne: karne/ad-yol-sizinti/ (geçici) + tools/numbers/ad-yol-sizinti-mutasyon-karnesi.txt (kalıcı)
"""
import base64
import subprocess
import sys
from datetime import date
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/ad_yol_sizinti_guard.py"
KARNE = KOK / "karne/ad-yol-sizinti"
RAPOR = KARNE / f"mutasyon-{date.today().isoformat()}.txt"
KALICI = KOK / "tools/numbers/ad-yol-sizinti-mutasyon-karnesi.txt"

EV = base64.b64decode("L1VzZXJzLw==").decode()
AD = [base64.b64decode(s).decode() for s in ("dXpheQ==", "emloaW4=")]

SATIRLAR = []


def yaz(s=""):
    SATIRLAR.append(s)
    print(s)


def kos():
    p = subprocess.run([sys.executable, str(NOBET)], cwd=KOK, capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def ekle(yol, satir):
    def uygula():
        f = KOK / yol
        f.write_text(f.read_text(encoding="utf-8") + satir + "\n", encoding="utf-8")
    return uygula


def sil_ilk_isabet(yol):
    def uygula():
        f = KOK / yol
        satirlar = f.read_text(encoding="utf-8").split("\n")
        i = next(i for i, s in enumerate(satirlar) if EV + "Shared/" not in s and EV in s)
        del satirlar[i]
        f.write_text("\n".join(satirlar), encoding="utf-8")
    return uygula


# (ad, açıklama, dosya, uygulama, beklenen çıkış, beklenen etiket)
MUTASYONLAR = [
    ("MA1", "tabanlı karneye `yedek: <ev dizini>/…` satırı (eski araç kalıbı)",
     "ContentPacks/kul-rafi/mutasyon-karnesi-2026-09-10.txt",
     ekle("ContentPacks/kul-rafi/mutasyon-karnesi-2026-09-10.txt", f"yedek: {EV}ornek/Documents/x/karne/yedek"), 1, "S2"),
    ("MA2", "tabansız Swift dosyasına BÜYÜK harfli ad (yorum)",
     "CryptoHighway/ViewModel/AuthViewModel.swift",
     ekle("CryptoHighway/ViewModel/AuthViewModel.swift", f"// {AD[1].upper()} rapor etti"), 1, "S1"),
    ("MA3", "tabansız karneye ilk ad sözcüğü karışık harfle",
     "tools/numbers/build-borcu-mutasyon-karnesi.txt",
     ekle("tools/numbers/build-borcu-mutasyon-karnesi.txt", f"sahip: {AD[0].capitalize()}"), 1, "S1"),
    ("MA4", "tabanlı defterden bir ev dizini satırı silinir (taban bayat)",
     "STRATEGIC_BRIEF.md", sil_ilk_isabet("STRATEGIC_BRIEF.md"), 1, "S3"),
    ("MK1", "KONTROL: `<ev>/Shared/Masters/…` ders yolu (KARAR 16) — sızıntı değil",
     "DURUM.md", ekle("DURUM.md", f"- kaynak: `{EV}Shared/Masters/x/02-ALTYAZI.md`"), 0, ""),
    ("MK2", "KONTROL: ev dizini kökünün KÜÇÜK harflisi + `me` (API ucu) — sızıntı değil",
     "CryptoHighway/ViewModel/AuthViewModel.swift",
     ekle("CryptoHighway/ViewModel/AuthViewModel.swift", f"// GET {EV.lower()}me"), 0, ""),
]


def main():
    KARNE.mkdir(parents=True, exist_ok=True)
    yaz(f"AD / YOL SIZINTISI — mutasyon sınavı · {date.today().isoformat()}")
    yaz("yedek: bellekte, bayt bayt (her mutasyondan sonra geri konur)")
    yaz("=" * 74)
    kod, cikti = kos()
    yaz(f"M0   taban → exit {kod}  {'🟢' if kod == 0 else '🔴'}")
    yaz(f"      | {cikti.splitlines()[-1] if cikti else '—'}")
    if kod != 0:
        yaz("🔴 TABAN KIRMIZI — mutasyon sınavı ANLAMSIZ, durduruldu.")
        return 1
    kusur = 0
    for ad, aciklama, yol, uygula, beklenen, etiket in MUTASYONLAR:
        f = KOK / yol
        yedek = f.read_bytes()
        try:
            uygula()
            k1, c1 = kos()
        finally:
            f.write_bytes(yedek)
        k2, c2 = kos()
        tuttu = k1 == beklenen and (not etiket or f"🔴 {etiket}" in c1) and k2 == 0
        kusur += 0 if tuttu else 1
        yaz(f"{ad:<4} {aciklama}")
        yaz(f"      mutasyon → exit {k1} (beklenen {beklenen}{' · ' + etiket if etiket else ''}) · geri al → exit {k2}  {'✅' if tuttu else '❌'}")
        for s in [s for s in c1.splitlines() if s.startswith("🔴")][:2]:
            yaz(f"      | {s[:150]}")
    yaz("=" * 74)
    sayi = len(MUTASYONLAR)
    yaz(f"{'✅' if kusur == 0 else '🔴'} {sayi - kusur}/{sayi} mutasyon beklendiği gibi; her geri alımda yeşil")
    metin = "\n".join(SATIRLAR) + "\n"
    RAPOR.write_text(metin, encoding="utf-8")
    KALICI.write_text(metin, encoding="utf-8")
    return 1 if kusur else 0


if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
