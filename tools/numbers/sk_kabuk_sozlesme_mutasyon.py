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
KABUK = KOK / "CryptoHighway" / "SK" / "Kabuk"
KAYNAK = KABUK / "SKDunya.swift"
KOK_KABUK = KABUK / "SKKokKabuk.swift"
UST_BAR = KABUK / "SKUstBar.swift"
DOSYALAR = (KAYNAK, KOK_KABUK, UST_BAR)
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
    ("M4 kendi tuşu ötekilerde yine çekmece", "Y3",
     "        self == .pro ? .coinDongusu : .tepeYenile",
     "        self == .pro ? .coinDongusu : .cekmece"),
    # 🔴 BEŞİNCİ MUTASYON SÖKÜCÜYÜ ÖLÇER, LİSTEYİ DEĞİL: gerçek çipi silip
    #    aynı satırı YORUM olarak geri koyar. Nöbet yorumu kod sayarsa yeşil
    #    kalır ve o gün sahte bir yeşil üretiyor demektir.
    ("M5 çip yoruma taşındı (SEFER)", "Y1",
     '        .init(ad: "SEFER",           hedef: .yol(.sefer)),\n',
     '        // .init(ad: "SEFER",           hedef: .yol(.sefer)),\n'),
    # ── Reader KARARI 2026-09-23: tekrar basış ÇEKMECE AÇMAZ ──────────────
    ("M6 enum'a `cekmece` vakası geri döndü", "Y3",
     "    case tepeYenile\n    case coinDongusu\n",
     "    case tepeYenile\n    case cekmece\n    case coinDongusu\n"),
    ("M7 tekrar basış çekmece açar (sayaç yerine)", "Y4",
     "            hapticFeedback()\n            tekrarBasis[d, default: 0] += 1\n",
     "            hapticFeedback()\n            cekmeceAcik = true\n", "kok"),
    ("M8 tekrar basış sayaçla BİRLİKTE çekmece açar", "Y4",
     "            tekrarBasis[d, default: 0] += 1\n",
     "            tekrarBasis[d, default: 0] += 1\n            cekmeceAcik = true\n", "kok"),
    ("M9 sayaç yığına inmiyor", "Y4",
     "        .environment(\\.skTekrarBasis, tekrar)\n", "", "kok"),
    ("M10 Pro'nun coin döngüsü düştü", "Y4",
     "            router.proCoinCycleCounter += 1\n        case .tepeYenile:",
     "        case .tepeYenile:", "kok"),
    ("M11 kök çekmece açıcıyı yayınlamıyor", "Y5",
     "            .environment(\\.skCekmeceAc, { cekmeceAcik = true })\n", "", "kok"),
    ("M12 üst çubuğun çekmece düğmesi söküldü", "Y5",
     "                hapticFeedback()\n                cekmeceAc()\n",
     "                hapticFeedback()\n", "bar"),
]
HEDEF = {"dunya": KAYNAK, "kok": KOK_KABUK, "bar": UST_BAR}


def koş():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    yedekler = {f: f.with_suffix(".swift.orijinal") for f in DOSYALAR}
    for f, y in yedekler.items():
        shutil.copy2(f, y)
    satirlar, geçen = [], 0
    try:
        kod, _ = koş()
        if kod != 0:
            print("🔴 ÖN KOŞUL — nöbet mutasyondan ÖNCE zaten kırmızı; sınav anlamsız.")
            return 1
        for m in MUTASYONLAR:
            ad, yasa, eski, yeni = m[:4]
            dosya = HEDEF[m[4]] if len(m) > 4 else KAYNAK
            yedek = yedekler[dosya]
            metin = yedek.read_text(encoding="utf-8")
            if metin.count(eski) != 1:
                satirlar.append(f"🔴 {ad:52s} → İDDİA TUTMADI "
                                f"({metin.count(eski)} eşleşme)")
                continue
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            if dosya.read_text(encoding="utf-8") == metin:
                satirlar.append(f"🔴 {ad:52s} → DOSYA DEĞİŞMEDİ (koşucu hatası)")
                continue
            kod, çıktı = koş()
            if kod != 0:
                geçen += 1
                ilk = next((s for s in çıktı.splitlines() if "✕" in s), "")
                satirlar.append(f"🟢 {ad:52s} → {yasa} kırıldı  {ilk.strip()[:44]}")
            else:
                satirlar.append(f"🔴 {ad:52s} → {yasa} KIRILMADI (nöbet kör)")
            shutil.copy2(yedek, dosya)
        for f, y in yedekler.items():
            shutil.copy2(y, f)
        kod, son = koş()
        satirlar.append(f"ⓘ  kapanış ölçümü{' ' * 36}→ "
                        f"{'🟢' if kod == 0 else '🔴'} {son.splitlines()[0] if son else ''}")
    finally:
        for f, y in yedekler.items():
            shutil.copy2(y, f)
            y.unlink(missing_ok=True)

    print("═══ MUTASYON KARNESİ — sk_kabuk_sozlesme_guard ═══\n")
    print("\n".join(satirlar))
    print(f"\n{geçen}/{len(MUTASYONLAR)} mutasyon kendi yasasını kırdı.")
    return 0 if geçen == len(MUTASYONLAR) else 1


_kod = main()
sys.exit(_kod)
