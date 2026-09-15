"""METİN KADEMESİ NÖBETİNİN MUTASYON SINAVI (hüküm 21.255).

⚠ Bu bir NÖBET DEĞİL bir SINAVDIR: keşif deseni kasten taşınmaz
  (bkz. `nobetler.sh` — nöbet olmayan dosya ayrı hanede sayılır).

Sınadığı iddia: `metin_kademesi_guard` ADSIZ α'yı sayar ve MANDAL yalnız
düşer. Her mutasyon kendi yasasını kırmalı; kontroller yeşil kalmalı.

YÖNTEM: ağaca dokunulur, nöbet koşulur, ağaç DAİMA geri alınır
(`try/finally`). Taban dosyası da yedeklenir — mutasyon mandalı tazeleyip
tabanı kalıcı olarak bozabilir.
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("metin_kademesi_guard.py")
TABAN = Path(__file__).with_name("metin_kademesi_taban.txt")
DENEK = KOK / "CryptoHighway/Components/Common/TradingDisclaimerFooter.swift"


def kos() -> int:
    return subprocess.run([sys.executable, str(NOBET)],
                          capture_output=True, text=True).returncode


def main() -> int:
    if not DENEK.exists():
        print(f"🔴 DENEK YOK: {DENEK}")
        return 1

    ozgun = DENEK.read_text(encoding="utf-8")
    taban_ozgun = TABAN.read_text(encoding="utf-8") if TABAN.exists() else None
    sonuc: list[tuple[str, bool, str]] = []

    try:
        # ── M0: dokunulmamış ağaç YEŞİL olmalı
        m0 = kos()
        sonuc.append(("M0 · dokunulmamış ağaç", m0 == 0, "yeşil bekleniyor"))

        # ── M1: YENİ adsız α ekle → MANDAL kırılmalı
        DENEK.write_text(
            ozgun + '\n// MUTASYON\nprivate let _m1 = Text("x")'
                    '.font(.system(size: 12)).foregroundStyle(.colorTextDark.opacity(0.4))\n',
            encoding="utf-8")
        m1 = kos()
        sonuc.append(("M1 · yeni adsız α=0.4", m1 != 0, "KIRMIZI bekleniyor"))
        DENEK.write_text(ozgun, encoding="utf-8")
        if taban_ozgun:
            TABAN.write_text(taban_ozgun, encoding="utf-8")

        # ── M2: ADLANDIRILMIŞ kademe ekle → mandal TUTMALI (sayılmamalı)
        DENEK.write_text(
            ozgun + '\n// MUTASYON\nprivate let _m2 = Text("x")'
                    '.font(.system(size: 12)).foregroundStyle(.metinIkincil)\n',
            encoding="utf-8")
        m2 = kos()
        sonuc.append(("M2 · adlandırılmış kademe", m2 == 0,
                      "YEŞİL bekleniyor (ad sayılmaz)"))
        DENEK.write_text(ozgun, encoding="utf-8")
        if taban_ozgun:
            TABAN.write_text(taban_ozgun, encoding="utf-8")

        # ── M3: ŞEKİL dolgusu ekle → sayılmamalı (metin değil)
        DENEK.write_text(
            ozgun + '\n// MUTASYON\nprivate let _m3 = RoundedRectangle(cornerRadius: 8)'
                    '.foregroundStyle(.colorTextDark.opacity(0.3))\n',
            encoding="utf-8")
        m3 = kos()
        sonuc.append(("M3 · şekil dolgusu α=0.3", m3 == 0,
                      "YEŞİL bekleniyor (şekil metin değil)"))
        DENEK.write_text(ozgun, encoding="utf-8")
        if taban_ozgun:
            TABAN.write_text(taban_ozgun, encoding="utf-8")

        # ── KONTROL: ağaç geri alındı, nöbet yine yeşil
        k = kos()
        sonuc.append(("KONTROL · ağaç geri alındı", k == 0, "yeşil bekleniyor"))

    finally:
        DENEK.write_text(ozgun, encoding="utf-8")
        if taban_ozgun:
            TABAN.write_text(taban_ozgun, encoding="utf-8")

    print("── METİN KADEMESİ MUTASYON SINAVI")
    hata = 0
    for ad, ok, bek in sonuc:
        if not ok:
            hata += 1
        print(f"   {'✓' if ok else '🔴'} {ad:<32} {bek}")
    if hata:
        print(f"\n🔴 {hata} sapma — nöbet iddia ettiği şeyi ölçmüyor")
        return 1
    print(f"\n✅ {len(sonuc)}/{len(sonuc)} — mandal kırılıyor, ad sayılmıyor, "
          f"şekil sayılmıyor")
    return 0


_kod = main()
sys.exit(_kod)
