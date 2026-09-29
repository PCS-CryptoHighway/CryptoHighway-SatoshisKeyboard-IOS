#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_cekirdek_guard.py (bulgu #35)

`DURUM.md` bu nöbet için yedi mutasyon anlatıyordu ama betiği depoda yoktu;
anlatılan bir mutasyon, koşturulamıyorsa bir iddiadır. Bu betik o yedisini
BİREBİR koşar:

  M1 Merge Fall komşu sırası (önce ALT, sonra sol) bozuldu   DURUM "Bir mutasyon vektörün KÖR…"
  M2 `SKSeriGold` tavanı 60 → 61 (önbellek YENİDEN DERLEMELİ) DURUM "Mutasyonla kanıtlı: SKSeriGold…"
  M3 dalga katsayısı 55 → 56                                  DURUM "(a) SKKlavyeDuzeni" (165 fark)
  M4 `fire`ın kura/gürültü sırası ters                        DURUM "(b) SKSesSentezi" (270 fark)
  M5 sentez sırasında click ↔ thock                           DURUM "(b) SKSesSentezi" (132 fark)
  M6 bakım oranı 0,002 → 0,0021                               DURUM "(d) Kural vektörleri" (6 fark)
  M7 Primal bandı 1250 → 1249 seviye                          DURUM "(d) Kural vektörleri" (11 fark)
  (M4 · I5-0) M10 LASER pencere adımı 40 → 41 · M11 BTC Fall düşme ağırlığı
  5 → 6 · M12 royale 1. gold 50 → 51 (vektör m9.09) · M13 Swift kaydına bot
  rakip köprüsü (`duelOpponent`) — Swift farkı kapanınca nöbet KIRMIZI.

Her mutasyon: kaynağı geçici değiştir → nöbeti koş → KIRMIZI (çıkış 1,
Y2 EŞLİK) bekle → `finally` içinde BAYT BAYT geri yaz. Sonunda nöbet yeniden
yeşil olmalı ve `git status --porcelain` başlangıçtakiyle aynı olmalı.

DURUM'daki fark sayıları o günün ölçümüdür; alan sayısı o günden beri büyüdü
(810 → 4224). Karne bugünkü sayıyı DURUM'unkinin yanına basar; sayı eşitliği
şart değildir, KIRMIZI şarttır.

⚠ Süre: her mutasyon `swiftc`i yeniden koşturur (~25 sn); toplam birkaç dakika.
⚠ Önbellek: nöbet derleme önbelleğini /tmp'de tutar ve yeni derlemede eskileri
  siler. Kapanış koşusu asıl kaynağın ikilisini yeniden derler.
⚠ Bu dosya nöbet DEĞİLDİR: kaynağı YAZAR, süite paralel giremez; koşucunun
  keşif deseni bilerek tek parça yazılmaz (emsal activity_kart_envanteri).
"""
from __future__ import annotations

import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_cekirdek_guard.py")
C = KOK / "CryptoHighway" / "SK" / "Cekirdek"
ARAC = KOK / "tools" / "sk-cekirdek"

# (ad, dosya, eski, yeni, DURUM'un andığı fark sayısı ya da None)
MUTASYONLAR = [
    ("M1 Merge Fall komşu sırası: ALT ↔ sol", C / "SKMergeFall.swift",
     "komsular: [(Int, Int)] = [(0, 1), (-1, 0), (1, 0), (0, -1)]",
     "komsular: [(Int, Int)] = [(-1, 0), (0, 1), (1, 0), (0, -1)]", None),
    ("M2 SKSeriGold tavanı 60 → 61", C / "SKSeriGold.swift",
     "public static let tavanGold: Int = 60",
     "public static let tavanGold: Int = 61", None),
    ("M3 dalga katsayısı 55 → 56", C / "SKKlavyeDuzeni.swift",
     "public static let dalgaKatsayisi: Double = 55",
     "public static let dalgaKatsayisi: Double = 56", 165),
    ("M4 fire: kura/gürültü sırası ters", C / "SKSesSentezi.swift",
     "            let kura = g.sonraki()\n"
     "            let citirti = kura < 0.0009 ? gurultuOrnegi(&g) * 1.5 : 0\n",
     "            let onceGurultu = gurultuOrnegi(&g)\n"
     "            let kura = g.sonraki()\n"
     "            let citirti = kura < 0.0009 ? onceGurultu * 1.5 : 0\n", 270),
    ("M5 sentez sırası: click ↔ thock", C / "SKSesSentezi.swift",
     "        .click, .thock, .tick, .heartbeat,",
     "        .thock, .click, .tick, .heartbeat,", 132),
    ("M6 bakım oranı 0,002 → 0,0021", C / "SKPerpsKotasyon.swift",
     "public static let bakimOrani: Double = 0.002\n",
     "public static let bakimOrani: Double = 0.0021\n", 6),
    ("M7 Primal bandı 1250 → 1249", C / "SKKlavyeMerdiveni.swift",
     'baslangic: 125, bitis: 250, seviye: 1_250)',
     'baslangic: 125, bitis: 250, seviye: 1_249)', 11),
    # M1-C3: klavye malzemesi — uyanık çanağın rengi bir basamak kayarsa.
    ("M8 uyanık çanak 2A2112 → 2A2113", C / "SKKlavyeMalzemesi.swift",
     'canak: "2A2112", harf: "FFB000",',
     'canak: "2A2113", harf: "FFB000",', 1),
    # M1-C4: parçacık boyası — köz sıcak/soğuk eşiği kayarsa.
    ("M9 köz eşiği 0,5 → 0,51", C / "SKKlavyeMalzemesi.swift",
     "kozEsik: 0.5, kozBulanik: 8,",
     "kozEsik: 0.51, kozBulanik: 8,", 1),
    # M4 · I5-0: LFK · BTC Fall · arena vektörü · Swift farkı tablosu.
    ("M10 LASER pencere adımı 40 → 41", C / "SKLfk.swift",
     "public static let pencereAdimMs: Double = 40",
     "public static let pencereAdimMs: Double = 41", None),
    ("M11 BTC Fall düşme ağırlığı 5 → 6", C / "SKBtcFallKurali.swift",
     "public static let dusmeAgirliklari: [Double] = [5, 3, 2]",
     "public static let dusmeAgirliklari: [Double] = [6, 3, 2]", None),
    ("M12 royale 1. gold 50 → 51", C / "SKLig.swift",
     "sira == 1 ? 50 : sira == 2 ? 30",
     "sira == 1 ? 51 : sira == 2 ? 30", None),
    ("M13 Swift kaydına bot rakip köprüsü", ARAC / "VektorKaydi.swift",
     '        "fmtOrdinal": { a in',
     '        "duelOpponent": { _ in .bos },\n        "fmtOrdinal": { a in', None),
]


def git_durumu() -> str:
    return subprocess.run(["git", "status", "--porcelain"], cwd=KOK,
                          capture_output=True, text=True).stdout


def ikililer() -> set[str]:
    return {p.name for p in Path(tempfile.gettempdir()).glob("sk-sinav-*")}


def koş() -> tuple[int, str]:
    p = subprocess.run([sys.executable, str(NOBET)], cwd=KOK,
                       capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    git_once = git_durumu()
    asil = {m[1]: m[1].read_bytes() for m in MUTASYONLAR}
    satirlar, gecen = [], 0
    try:
        kod, cikti = koş()
        if kod != 0:
            print("🔴 ÖN KOŞUL — nöbet mutasyondan ÖNCE yeşil değil "
                  f"(çıkış {kod}); sınav anlamsız.\n" + cikti[:400])
            return 2
        for ad, dosya, eski, yeni, durum_sayi in MUTASYONLAR:
            metin = asil[dosya].decode("utf-8")
            if metin.count(eski) != 1:
                satirlar.append(f"🔴 {ad:38s} → İDDİA TUTMADI ({metin.count(eski)} eşleşme)")
                continue
            once = ikililer()
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            try:
                kod, cikti = koş()
            finally:
                dosya.write_bytes(asil[dosya])
            derlendi = ikililer() != once
            m = re.search(r"Y2 EŞLİK BOZUK: (\d+) fark", cikti)
            sayi = m.group(1) if m else "?"
            durum = f" · DURUM {durum_sayi}" if durum_sayi is not None else ""
            ek = f"{sayi} fark{durum} · {'derlendi' if derlendi else 'DERLENMEDİ'}"
            if kod == 1 and m and derlendi:
                gecen += 1
                satirlar.append(f"🟢 {ad:38s} → KIRMIZI ({ek})")
            else:
                satirlar.append(f"🔴 {ad:38s} → NÖBET KÖR (çıkış {kod}, {ek})")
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
    print("═══ MUTASYON KARNESİ — sk_cekirdek_guard ═══\n")
    print("\n".join(satirlar))
    print(f"\n{max(gecen, 0)}/{len(MUTASYONLAR)} mutasyon kırmızı yaktı · "
          f"kaynak bayt bayt geri: {'✅' if geri else '🔴'} · "
          f"git status değişmedi: {'✅' if git_temiz else '🔴'}")
    return 0 if (gecen == len(MUTASYONLAR) and geri and git_temiz) else 1


# ⚠ Koşucunun keşif deseni bilerek tek parça yazılmaz: bu betik kaynağı
# YAZAR, paralel süite giremez. Emsal activity_kart_envanteri_mutasyon.py.
# Elle koşum:  python3 tools/numbers/sk_cekirdek_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
