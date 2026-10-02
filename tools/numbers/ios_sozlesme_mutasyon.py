#!/usr/bin/env python3
"""
`ios_sozlesme_guard` KÖR MÜ? — mutasyon sınavı (bulgu #35 · #36, 2026-09-22).

Nöbetin yeşili, ancak kırmızıyı GÖREBİLDİĞİ kanıtlanmışsa bir şey söyler.
Bu betik hedef dosyaları GEÇİCİ olarak değiştirir, nöbeti koşar ve dosyaları
try/finally ile BİREBİR (bayt bayt) geri yazar. Her mutasyon hem çıkış kodu 1
hem de BEKLENEN SEBEBİN çıktıda görünmesini ister — "başka bir şey yüzünden
kırmızı" bir kanıt değildir.

Mutasyonlar:
  M1  dördüncü bir `SÖZLEŞME: PAKET-İÇİ` mühürlü tip eklenir → MANDAL kırmızı
  M2  `paket_ici_muhur_taban.txt` geçici silinir         → VAKUM kırmızı
  M3  (DURUM.md, "iki yön") `SKBilgiSayfa`nın mührü sökülür → alanları
      sunucuda aranır ve bulunmaz, kırmızı
  M4  (DURUM.md, "iki yön") mühür tipin künyesinden alınıp dosyanın başına
      serpiştirilir → komşu tipi KAPATMAZ, kırmızı

Koşum: python3 tools/numbers/ios_sozlesme_mutasyon.py
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/ios_sozlesme_guard.py"
KATALOG = KOK / "CryptoHighway/SK/Bilgi/SKBilgiKatalog.swift"
TABAN = KOK / "tools/numbers/paket_ici_muhur_taban.txt"

MUHUR = "SÖZLEŞME: PAKET-İÇİ"
SAYFA_BILDIRIMI = "struct SKBilgiSayfa: Decodable {"

SAHTE_TIP = (
    "\n// SÖZLEŞME: PAKET-İÇİ — MUTASYON (ios_sozlesme_mutasyon.py, geçici)\n"
    "struct SKMutasyonSahteTip: Decodable {\n"
    "    let mutasyonAlani: Int\n"
    "}\n"
)


def kos():
    r = subprocess.run([sys.executable, str(NOBET)],
                       cwd=KOK, capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr


def sayfa_muhrunu_sok(metin):
    """`SKBilgiSayfa` bildiriminin üstündeki yorum bloğundan mührü söker."""
    satirlar = metin.split("\n")
    i = next(k for k, l in enumerate(satirlar) if l.strip() == SAYFA_BILDIRIMI)
    j = i - 1
    while j >= 0 and satirlar[j].strip().startswith("//"):
        if MUHUR in satirlar[j]:
            satirlar[j] = satirlar[j].replace(MUHUR, "SÖZLEŞME: (sökuldu)")
            return "\n".join(satirlar)
        j -= 1
    raise ValueError("SKBilgiSayfa künyesinde mühür yok")


def mut_m1():
    KATALOG.write_bytes(KATALOG.read_bytes() + SAHTE_TIP.encode("utf-8"))


def mut_m2():
    TABAN.unlink()


def mut_m3():
    KATALOG.write_text(sayfa_muhrunu_sok(KATALOG.read_text(encoding="utf-8")),
                       encoding="utf-8")


def mut_m4():
    sokulmus = sayfa_muhrunu_sok(KATALOG.read_text(encoding="utf-8"))
    # Mühür dosyada KALIR ama tipin künyesinde değil: dosyanın en başında.
    KATALOG.write_text(f"// {MUHUR} — serpiştirilmiş (mutasyon)\n" + sokulmus,
                       encoding="utf-8")


def taban_sayisi():
    """Tabanın bugünkü sayısı — nöbetin okuduğu satırın aynısı.

    🔴 (2026-10-02 · mutasyon süpürmesi) Beklenen sebep "4 > taban 3" diye
    ELLE yazılmıştı; taban gerekçesiyle 7'ye çıkınca sınav nöbeti "kör"
    sandı. Sayı artık tabandan okunur; mutasyon tabanı TAM BİR aşar.
    """
    for l in TABAN.read_text(encoding="utf-8").splitlines():
        l = l.strip()
        if l and not l.startswith("#"):
            return int(l.split()[0])
    raise ValueError(f"{TABAN.name}: sayı okunamadı")


MUTASYONLAR = [
    ("M1 tabanı aşan mühür", mut_m1, None),
    ("M2 taban silindi", mut_m2, "VAKUM: taban yok"),
    ("M3 SKBilgiSayfa mührü söküldü", mut_m3, "`SKBilgiSayfa."),
    ("M4 mühür serpiştirildi", mut_m4, "`SKBilgiSayfa."),
]


def main():
    asil_katalog = KATALOG.read_bytes()
    if not TABAN.is_file():
        print(f"🔴 SINAV VAKUMU: {TABAN.name} YOK.")
        return 2
    asil_taban = TABAN.read_bytes()
    if MUHUR.encode("utf-8") not in asil_katalog or \
            SAYFA_BILDIRIMI.encode("utf-8") not in asil_katalog:
        print("🔴 SINAV VAKUMU: kurban (mühür / SKBilgiSayfa) katalogda YOK.")
        return 2
    kod, _ = kos()
    if kod != 0:
        print("🔴 SINAV VAKUMU: nöbet MUTASYONDAN ÖNCE zaten kırmızı.")
        return 2

    kor = 0
    n = taban_sayisi()
    for ad, uygula, beklenen in MUTASYONLAR:
        if beklenen is None:
            # kurban katalog taban sayısında mühür taşır (nöbet M0'da yeşil ve
            # "taban sıkılabilir" demiyorsa); bir sahte tip tabanı tam bir aşar.
            beklenen = f"PAKET-İÇİ MÜHRÜ ARTTI: {n + 1} > taban {n}"
        try:
            uygula()
            kod, cikti = kos()
        finally:
            KATALOG.write_bytes(asil_katalog)
            TABAN.write_bytes(asil_taban)
        if kod == 1 and beklenen in cikti:
            print(f"✅ {ad}: KIRMIZI (sebep görüldü: {beklenen!r})")
        else:
            kor += 1
            print(f"🔴 NÖBET KÖR — {ad}: çıkış {kod}, beklenen sebep "
                  f"{'VAR' if beklenen in cikti else 'YOK'} ({beklenen!r})")

    if KATALOG.read_bytes() != asil_katalog or TABAN.read_bytes() != asil_taban:
        print("🔴 GERİ YAZIM BOZUK: hedef dosyalar birebir dönmedi.")
        return 1
    kod, _ = kos()
    if kod != 0:
        print("🔴 SINAV SONRASI nöbet kırmızı — geri yazım eksik.")
        return 1
    if kor:
        print(f"🔴 {kor}/{len(MUTASYONLAR)} mutasyon KAÇTI.")
        return 1
    print(f"✅ NÖBET GÖRÜYOR — {len(MUTASYONLAR)}/{len(MUTASYONLAR)} mutasyon "
          "kırmızı, dosyalar birebir geri yazıldı, nöbet yeniden yeşil.")
    return 0


# ⚠ Birleşik çıkış deseni burada YAZILMAZ: `nobetler.sh` o deseni NÖBET keşfi
# sayıyor ve bir mutasyon koşusu paralel suite girip öteki nöbetlerin okuduğu
# ağacı oyardı. Emsal kuyruk: `activity_kart_envanteri_mutasyon.py`.
# Elle koşum:  python3 tools/numbers/ios_sozlesme_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
