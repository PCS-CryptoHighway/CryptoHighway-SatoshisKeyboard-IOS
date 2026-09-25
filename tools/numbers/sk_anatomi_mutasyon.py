#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_anatomi_guard.py
(2026-09-22, orkestra denetimi #35: DURUM "mutasyonla kanıtlı" diyordu ama
depoda betik YOKTU — kanıt olmayan bir iddia, kanıtın kendisi değildir.)

Her mutasyon KENDİ yasasını kırmalıdır. Yeşil kalan bir mutasyon üç şeyden
birini söyler: kural iki yerde yaşıyor · iddia yanlış bloğu eşleştiriyor ·
ya da nöbet o yasayı hiç aramıyor.

Nöbet iki tarafı karşılaştırır: prototip (`sk-prototype`, KİLİTLİ — yazılmaz)
ve Swift (`CryptoHighway/SK/Cekirdek/SKUyanisVuruslari.swift`). Mutasyonlar
bu yüzden YALNIZ Swift tarafına yazılır. M4 ise nöbetin kendi tarih sabitini
geçmişe çeker: nöbet "bugünü" dışarıdan almaz (alsaydı o kapı pencereyi
uzatmanın da kapısı olurdu), o yüzden sabit, kopyası alınarak değiştirilir.

⚠ Mutasyon YORUMA yazılmaz — nöbet yorumları ayıklar.
⚠ Her hedef try/finally ile BİREBİR geri yazılır (`.orijinal` yedek; `.py`
  soneki taşımadığı için koşucu yedeği nöbet sanmaz).
⚠ Bu dosya nöbet DEĞİLDİR: koşucunun keşif deseni (`sys.exit(main( ))`)
  bilerek taşınmaz, çünkü kaynağı YAZAN bir betik süite paralel giremez.
"""
import shutil
import subprocess
import sys
from datetime import date, timedelta
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SWIFT = KOK / "CryptoHighway" / "SK" / "Cekirdek" / "SKUyanisVuruslari.swift"
NOBET = Path(__file__).with_name("sk_anatomi_guard.py")
KARE_DIZINI = KOK / "karne" / "skbeat"

DUN = (date.today() - timedelta(days=1)).isoformat()

# (ad, yasa, hedef dosya, eski, yeni)
MUTASYONLAR = [
    ("M1 `waking` vuruşu silindi", "A1", SWIFT,
     "    case waking\n",
     ""),
    ("M2 WAKE_MS 900 → 1000", "A3", SWIFT,
     "uyanmaMs: Int = 900 ",
     "uyanmaMs: Int = 1000"),
    ("M3 strikeResult 27 → 26", "A2", SWIFT,
     "case .strikeResult: return 27",
     "case .strikeResult: return 26"),
    (f"M4 A4 son tarihi geçti ({DUN})", "A4", NOBET,
     'KARE_SON_TARIH = "2026-10-05"',
     f'KARE_SON_TARIH = "{DUN}"'),
]


def koş():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    hedefler = {SWIFT, NOBET}
    yedekler = {h: h.with_name(h.name + ".orijinal") for h in hedefler}
    for h, y in yedekler.items():
        shutil.copy2(h, y)
    satirlar, geçen, sayilan = [], 0, 0
    try:
        kod, _ = koş()
        if kod != 0:
            print("🔴 ÖN KOŞUL — nöbet mutasyondan ÖNCE zaten kırmızı; sınav anlamsız.")
            return 1
        for ad, yasa, hedef, eski, yeni in MUTASYONLAR:
            # M4 yalnız A4 muafken anlamlı: 13 kare tamsa tarih okunmaz.
            # (M1-C3: kısmi kareler varken tarih HÂLÂ okunur — A4 KISMİ.)
            if yasa == "A4" and KARE_DIZINI.is_dir() and len(list(KARE_DIZINI.glob("*.png"))) >= 13:
                satirlar.append(f"ⓘ  {ad:44s} → UYGULANAMAZ: kareler var, A4 tarihe "
                                "değil kareye bakıyor")
                continue
            sayilan += 1
            metin = yedekler[hedef].read_text(encoding="utf-8")
            if metin.count(eski) != 1:
                satirlar.append(f"🔴 {ad:44s} → İDDİA TUTMADI "
                                f"({metin.count(eski)} eşleşme)")
                continue
            hedef.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            if hedef.read_text(encoding="utf-8") == metin:
                satirlar.append(f"🔴 {ad:44s} → DOSYA DEĞİŞMEDİ (koşucu hatası)")
                continue
            try:
                kod, çıktı = koş()
            finally:
                shutil.copy2(yedekler[hedef], hedef)
            # Kırmızı yetmez: kırılan yasa MUTASYONUN yasası olmalı. Başka bir
            # yasanın kırmızısı "iddia yanlış bloğu eşleştiriyor" demektir.
            ilk = next((s for s in çıktı.splitlines()
                        if "✕" in s and f"{yasa} " in s), "")
            if kod == 1 and ilk:
                geçen += 1
                satirlar.append(f"🟢 {ad:44s} → {yasa} kırıldı  {ilk.strip()[:60]}")
            elif kod == 1:
                satirlar.append(f"🔴 {ad:44s} → kırmızı ama {yasa} DEĞİL (yanlış yasa)")
            elif kod == 2:
                satirlar.append(f"🔴 {ad:44s} → ÖLÇÜLEMEDİ (çıkış 2) — kırmızı ama "
                                "yasa yüzünden değil")
            else:
                satirlar.append(f"🔴 {ad:44s} → {yasa} KIRILMADI (nöbet kör)")
        # M5 (M1-C3): bozuk kare "var" sayılmaz — adı vuruş olmayan, PNG
        # olmayan bir dosya A4'ü kırmalı.
        sayilan += 1
        KARE_DIZINI.mkdir(parents=True, exist_ok=True)
        sahte = KARE_DIZINI / "vurus-degil.png"
        try:
            sahte.write_bytes(b"not a png")
            kod, çıktı = koş()
        finally:
            sahte.unlink(missing_ok=True)
        ad5 = "M5 bozuk/yabancı kare dosyası"
        if kod == 1 and "A4 KARE BOZUK" in çıktı:
            geçen += 1
            satirlar.append(f"🟢 {ad5:44s} → A4 kırıldı  (A4 KARE BOZUK)")
        else:
            satirlar.append(f"🔴 {ad5:44s} → A4 KIRILMADI (nöbet bozuk kareyi saydı)")
        # M6 (denetim D, 2026-09-25): var olan bir kare eksik bir vuruşun
        # adına KOPYALANIR → aynı md5 → A4 kırmızı ("13 kare" kopyayla dolmaz).
        sayilan += 1
        varolan = sorted(KARE_DIZINI.glob("*.png"))
        eksik_ad = next((a for a in ("arcade-result", "identity", "connect")
                         if not (KARE_DIZINI / f"{a}.png").exists()), None)
        ad6 = "M6 aynı kare iki vuruş adında"
        if not varolan or eksik_ad is None:
            satirlar.append(f"🔴 {ad6:44s} → ÖLÇÜLEMEDİ (kopyalanacak kare/boş ad yok)")
        else:
            kopya = KARE_DIZINI / f"{eksik_ad}.png"
            try:
                shutil.copy2(varolan[0], kopya)
                kod, çıktı = koş()
            finally:
                kopya.unlink(missing_ok=True)
            if kod == 1 and "aynı kare" in çıktı:
                geçen += 1
                satirlar.append(f"🟢 {ad6:44s} → A4 kırıldı  (aynı kare)")
            else:
                satirlar.append(f"🔴 {ad6:44s} → A4 KIRILMADI (kopya kare sayıldı)")
        for h, y in yedekler.items():
            shutil.copy2(y, h)
        kod, son = koş()
        satirlar.append(f"ⓘ  kapanış ölçümü{' ' * 29}→ "
                        f"{'🟢' if kod == 0 else '🔴'} {son.splitlines()[-1] if son else ''}")
    finally:
        for h, y in yedekler.items():
            shutil.copy2(y, h)
            y.unlink(missing_ok=True)

    print("═══ MUTASYON KARNESİ — sk_anatomi_guard ═══\n")
    print("\n".join(satirlar))
    print(f"\n{geçen}/{sayilan} mutasyon kendi yasasını kırdı.")
    return 0 if geçen == sayilan else 1


_kod = main()
sys.exit(_kod)
