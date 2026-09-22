#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — metin_sigma_guard.py (bulgu #35)

`DURUM.md` M1-B3 kapanışında "iki yeni nöbet mutasyonla kanıtlı" diyor
(`metin_sigma_guard` ve `sk_bilgi_kapsami_guard`) ama hangi mutasyonların
koştuğunu yazmıyor ve betik depoda yoktu. Bu betik nöbetin ÜÇ YASASINI ve
sökücüsünü birer mutasyonla sınar; M1, DURUM'un "Üç nöbet kırmızı yandı"
tablosundaki GERÇEK olayın (kart başlığı `skTekSatir()`siz) yeniden üretimidir.

  M1 Y3 · `.kartBasligi` tek satır sözleşmesinden çıktı (SKYeniKabukKarti)
  M2 Y1 · sözleşme dışında `minimumScaleFactor` elle yazıldı (SKKabukAnahtari)
  M3 Y2 · `asgariOlcek` 0.76 → 0.7
  M4 SÖKÜCÜ · `skTekSatir()` YORUMA taşındı — nöbet yorumu kod sayarsa yeşil
     kalır ve o gün sahte bir yeşil üretiyor demektir.

Her mutasyon: kaynağı geçici değiştir → nöbeti koş → çıkış 1 + beklenen
yasanın satırı → `finally` içinde BAYT BAYT geri yaz. Sonunda nöbet yeşil,
`git status --porcelain` başlangıçtakiyle aynı.

⚠ Mutasyon YORUMA yazılmaz (M4 hariç — o, yorumun GÖRÜNMEDİĞİNİ sınar).
⚠ Bu dosya nöbet DEĞİLDİR: kaynağı YAZAR, süite paralel giremez; koşucunun
  keşif deseni bilerek tek parça yazılmaz (emsal activity_kart_envanteri).
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("metin_sigma_guard.py")
SK = KOK / "CryptoHighway" / "SK"

KART = SK / "Kabuk" / "SKYeniKabukKarti.swift"
ANAHTAR = SK / "Kabuk" / "SKKabukAnahtari.swift"
SOZLESME = SK / "Bilgi" / "SKIkiKatman.swift"

# (ad, beklenen yasa etiketi, dosya, eski, yeni)
MUTASYONLAR = [
    ("M1 Y3 kart başlığı skTekSatir()siz", "Y3 KAPSAM", KART,
     "                .rdlYazi(.kartBasligi)\n                .skTekSatir()\n",
     "                .rdlYazi(.kartBasligi)\n"),
    ("M2 Y1 minimumScaleFactor elle", "Y1 TEK KAYNAK", ANAHTAR,
     "                    .rdlYazi(.etiket)\n                    .skTekSatir()\n",
     "                    .rdlYazi(.etiket)\n                    .skTekSatir()\n"
     "                    .minimumScaleFactor(0.5)\n"),
    ("M3 Y2 asgariOlcek 0.76 → 0.7", "Y2 SAYI", SOZLESME,
     "static let asgariOlcek: CGFloat = 0.76",
     "static let asgariOlcek: CGFloat = 0.7"),
    ("M4 sökücü: skTekSatir() yoruma", "Y3 KAPSAM", KART,
     "                .rdlYazi(.kartBasligi)\n                .skTekSatir()\n",
     "                .rdlYazi(.kartBasligi)\n                // .skTekSatir()\n"),
]


def git_durumu() -> str:
    return subprocess.run(["git", "status", "--porcelain"], cwd=KOK,
                          capture_output=True, text=True).stdout


def koş() -> tuple[int, str]:
    p = subprocess.run([sys.executable, str(NOBET)], cwd=KOK,
                       capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    git_once = git_durumu()
    asil = {m[2]: m[2].read_bytes() for m in MUTASYONLAR}
    satirlar, gecen = [], 0
    try:
        kod, cikti = koş()
        if kod != 0:
            print(f"🔴 ÖN KOŞUL — nöbet mutasyondan ÖNCE yeşil değil (çıkış {kod}).\n"
                  + cikti[:400])
            return 2
        for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
            metin = asil[dosya].decode("utf-8")
            if metin.count(eski) != 1:
                satirlar.append(f"🔴 {ad:38s} → İDDİA TUTMADI ({metin.count(eski)} eşleşme)")
                continue
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            try:
                kod, cikti = koş()
            finally:
                dosya.write_bytes(asil[dosya])
            ilk = next((s.strip() for s in cikti.splitlines() if yasa in s), "")
            if kod == 1 and ilk:
                gecen += 1
                satirlar.append(f"🟢 {ad:38s} → KIRMIZI  {ilk[:70]}")
            else:
                satirlar.append(f"🔴 {ad:38s} → NÖBET KÖR (çıkış {kod}, `{yasa}` yok)")
        kod, son = koş()
        satirlar.append(f"ⓘ  kapanış ölçümü{' ' * 24}→ {'🟢' if kod == 0 else '🔴'} "
                        f"{son.splitlines()[-1] if son else ''}")
        if kod != 0:
            gecen = -1
    finally:
        for dosya, bayt in asil.items():
            if dosya.read_bytes() != bayt:
                dosya.write_bytes(bayt)

    geri = all(d.read_bytes() == b for d, b in asil.items())
    git_temiz = git_durumu() == git_once
    print("═══ MUTASYON KARNESİ — metin_sigma_guard ═══\n")
    print("\n".join(satirlar))
    print(f"\n{max(gecen, 0)}/{len(MUTASYONLAR)} mutasyon kırmızı yaktı · "
          f"kaynak bayt bayt geri: {'✅' if geri else '🔴'} · "
          f"git status değişmedi: {'✅' if git_temiz else '🔴'}")
    return 0 if (gecen == len(MUTASYONLAR) and geri and git_temiz) else 1


# ⚠ Koşucunun keşif deseni bilerek tek parça yazılmaz: bu betik kaynağı
# YAZAR, paralel süite giremez. Emsal activity_kart_envanteri_mutasyon.py.
# Elle koşum:  python3 tools/numbers/metin_sigma_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
