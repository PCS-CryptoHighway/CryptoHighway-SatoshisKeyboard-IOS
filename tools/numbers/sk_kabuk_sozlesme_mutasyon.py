#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_kabuk_sozlesme_guard.py

Her mutasyon KENDİ yasasını kırmalıdır. Yeşil kalan bir mutasyon üç şeyden
birini söyler: kural iki yerde yaşıyor · iddia yanlış bloğu eşleştiriyor ·
ya da nöbet o yasayı hiç aramıyor.

⚠ Mutasyon YORUMA yazılmaz — nöbet yorumları ayıklar, yoruma yazılan sahte
ihlal görünmez ve sınav nöbeti haksız yere suçlar.
⚠ Bu dosya nöbet DEĞİLDİR: koşucunun keşif deseni (`sys.exit(main( ))`)
  bilerek taşınmaz, çünkü kaynağı YAZAN bir betik süite paralel giremez.
"""
import shutil
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway" / "SK" / "Kabuk" / "SKDunya.swift"
NOBET = Path(__file__).with_name("sk_kabuk_sozlesme_guard.py")

MUTASYONLAR = [
    ("M1 bir çip düştü (EVENTS)", "Y1",
     '        .init(ad: "EVENTS",       hedef: .henuzYok("M3")),\n',
     ''),
    ("M2 ray sırası bozuldu (Pro: ACTIVITY ↔ ITEM TERMINAL)", "Y1",
     '        .init(ad: "ACTIVITY",        hedef: .yol(.activity)),\n'
     '        .init(ad: "ITEM TERMINAL",   hedef: .yol(.itemTerminal)),\n',
     '        .init(ad: "ITEM TERMINAL",   hedef: .yol(.itemTerminal)),\n'
     '        .init(ad: "ACTIVITY",        hedef: .yol(.activity)),\n'),
    ("M3 pil etiketi değişti (DŌJŌ → DOJO)", "Y2",
     '.init(anahtar: "dojo", etiket: "DŌJŌ")',
     '.init(anahtar: "dojo", etiket: "DOJO")'),
    ("M4 kendi tuşu her yerde çekmece oldu", "Y3",
     "        self == .pro ? .coinDongusu : .cekmece",
     "        .cekmece"),
    # 🔴 BEŞİNCİ MUTASYON SÖKÜCÜYÜ ÖLÇER, LİSTEYİ DEĞİL: gerçek çipi silip
    #    aynı satırı YORUM olarak geri koyar. Nöbet yorumu kod sayarsa yeşil
    #    kalır ve o gün sahte bir yeşil üretiyor demektir.
    ("M5 çip yoruma taşındı (SEFER)", "Y1",
     '        .init(ad: "SEFER",           hedef: .yol(.sefer)),\n',
     '        // .init(ad: "SEFER",           hedef: .yol(.sefer)),\n'),
]


def koş():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    yedek = KAYNAK.with_suffix(".swift.orijinal")
    shutil.copy2(KAYNAK, yedek)
    satirlar, geçen = [], 0
    try:
        kod, _ = koş()
        if kod != 0:
            print("🔴 ÖN KOŞUL — nöbet mutasyondan ÖNCE zaten kırmızı; sınav anlamsız.")
            return 1
        for ad, yasa, eski, yeni in MUTASYONLAR:
            metin = yedek.read_text(encoding="utf-8")
            if metin.count(eski) != 1:
                satirlar.append(f"🔴 {ad:52s} → İDDİA TUTMADI "
                                f"({metin.count(eski)} eşleşme)")
                continue
            KAYNAK.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            if KAYNAK.read_text(encoding="utf-8") == metin:
                satirlar.append(f"🔴 {ad:52s} → DOSYA DEĞİŞMEDİ (koşucu hatası)")
                continue
            kod, çıktı = koş()
            if kod != 0:
                geçen += 1
                ilk = next((s for s in çıktı.splitlines() if "✕" in s), "")
                satirlar.append(f"🟢 {ad:52s} → {yasa} kırıldı  {ilk.strip()[:44]}")
            else:
                satirlar.append(f"🔴 {ad:52s} → {yasa} KIRILMADI (nöbet kör)")
            shutil.copy2(yedek, KAYNAK)
        shutil.copy2(yedek, KAYNAK)
        kod, son = koş()
        satirlar.append(f"ⓘ  kapanış ölçümü{' ' * 36}→ "
                        f"{'🟢' if kod == 0 else '🔴'} {son.splitlines()[0] if son else ''}")
    finally:
        shutil.copy2(yedek, KAYNAK)
        yedek.unlink(missing_ok=True)

    print("═══ MUTASYON KARNESİ — sk_kabuk_sozlesme_guard ═══\n")
    print("\n".join(satirlar))
    print(f"\n{geçen}/{len(MUTASYONLAR)} mutasyon kendi yasasını kırdı.")
    return 0 if geçen == len(MUTASYONLAR) else 1


_kod = main()
sys.exit(_kod)
