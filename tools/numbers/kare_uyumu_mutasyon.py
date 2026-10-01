#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `kare_uyumu_guard.py`

Her mutasyon KENDİ yasasını kırmalı ve nöbet onu GÖRMELİ. Görmeyen mutasyon
"yeşil kaldı" demek değildir — o yasanın ÖLÇMEDİĞİ anlamına gelir
([[feedback_mutasyon_yesil_kalirsa]]).

⚠ YEDEK ÖNCE DİSKE: mutasyonlar gerçek dosyalar üzerinde koşar (nöbet mutlak
yollarla çalışıyor), bu yüzden her koşum başında `.orijinal` yedekleri yazılır
ve `finally` ile geri alınır. Yedek diskte durur; süreç ölürse elle geri
alınabilir.

⚠ Bu dosya bir NÖBET DEĞİL bir KOŞUCUdur — `sys.exit(main())` bilerek yok.

Koşum:
    python3 tools/numbers/kare_uyumu_mutasyon.py
    python3 tools/numbers/kare_uyumu_mutasyon.py --gradyan-cipasi   # V3c çıpasını yeniden üret
"""

from __future__ import annotations

import re
import subprocess
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parents[1]
NOBET = BURASI / "kare_uyumu_guard.py"
CIPA = BURASI / "fikstur/kare-uyumu-cipa.png"
GRADYAN_CIPA = BURASI / "fikstur/kare-uyumu-gradyan.png"
TABAN = BURASI / "kare_uyumu_taban.txt"
KARNE = KOK / "karne/kare-uyumu"
KARE_PROBE = KOK / "karne/probe"


def kos() -> tuple[int, str]:
    r = subprocess.run(
        [sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK)
    )
    return r.returncode, r.stdout + r.stderr


W, H, ZEMIN = 414, 900, (11, 20, 26)


def png_yaz(yol: Path, piksel) -> None:
    """`piksel(x, y) -> (r, g, b)` ile W×H RGBA PNG yazar (bağımlılıksız)."""
    import struct
    import zlib

    satirlar = bytearray()
    for y in range(H):
        satirlar.append(0)
        for x in range(W):
            r, g, b = piksel(x, y)
            satirlar += bytes((r, g, b, 255))

    def parca(t: bytes, g: bytes) -> bytes:
        return (struct.pack(">I", len(g)) + t + g
                + struct.pack(">I", zlib.crc32(t + g) & 0xFFFFFFFF))

    d = b"\x89PNG\r\n\x1a\n"
    d += parca(b"IHDR", struct.pack(">IIBBBBB", W, H, 8, 6, 0, 0, 0))
    d += parca(b"IDAT", zlib.compress(bytes(satirlar), 9))
    d += parca(b"IEND", b"")
    yol.write_bytes(d)


def cipa_yaz(bozuk: tuple[int, int, int], kanon: tuple[int, int, int]) -> None:
    """Çıpayı verilen iki renkle yeniden üretir (mutasyon aracı)."""
    def piksel(x: int, y: int) -> tuple[int, int, int]:
        if 200 <= y < 400 and 60 <= x < 354:
            return bozuk
        if 500 <= y < 620 and 60 <= x < 354:
            return kanon
        return ZEMIN
    png_yaz(CIPA, piksel)


# V3c çıpasının uçları: `HighwayPassView.swift` →
#   `gradientColors: [Color.tierPremium, Color.brandBlue]` (Pro tema hex'leri).
# ⚠ Bu çift SEÇİLDİ, rastgele değil: 40 bildirilmiş çiftin içinde ara tonları
#   ① (zemin → token) yolunun HİÇ açıklayamadığı, yalnız ② (token → token)
#   yolunun açıkladığı tek temiz çift bu (2026-09-30 ölçümü: çiftler doluyken
#   0/63 ton kanon dışı, boşken 31/63). Token hex'i değişirse V3c kırmızı
#   yanar ve çıpa buradan yeniden üretilir.
GRADYAN_UCLARI = ((0, 191, 255), (96, 165, 250))   # tierPremium, brandBlue


def gradyan_cipasi_yaz() -> None:
    (a, b) = GRADYAN_UCLARI

    def piksel(x: int, y: int) -> tuple[int, int, int]:
        if 200 <= y < 400 and 60 <= x < 354:
            t = (x - 60) / (354 - 1 - 60)
            return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))
        return ZEMIN
    png_yaz(GRADYAN_CIPA, piksel)


# (ad, ne yapar, hangi yasayı kırar, çıktıda aranan iz)
MUTASYONLAR = [
    (
        "kanon-korlugu",
        lambda: NOBET.write_text(
            NOBET.read_text(encoding="utf-8").replace(
                "    return kanon\n", "    return {}\n", 1),
            encoding="utf-8"),
        "V1 — kanon boşalırsa araç düşmeli, 'temiz' dememeli",
        "VAKUM V1",
    ),
    (
        "cipa-kanona-cekildi",
        lambda: cipa_yaz(bozuk=(45, 212, 168), kanon=(45, 212, 168)),
        "V3a — çıpadaki kanon dışı renk kaybolursa araç körlüğünü söylemeli",
        "VAKUM V3a",
    ),
    (
        "cipadan-kanon-silindi",
        lambda: cipa_yaz(bozuk=(255, 0, 255), kanon=(255, 0, 255)),
        "V3b — çıpadaki kanon içi turkuaz kaybolursa araç kendi ölçüsünden şüphe etmeli",
        "VAKUM V3b",
    ),
    (
        "esik-sonsuz",
        lambda: NOBET.write_text(
            NOBET.read_text(encoding="utf-8").replace(
                "IZDUSUM_ESIGI = 26", "IZDUSUM_ESIGI = 9999", 1),
            encoding="utf-8"),
        # ⚠ İLK BEKLENTİM 'mandal gevşer'di ve YANLIŞTI; nöbet daha iyisini
        #   yaptı: eşik sonsuz olunca ÇIPANIN macentası da bir token'a oturur,
        #   V3a ateşlenir ve araç KOŞMAYI REDDEDER. Vakum kapısı, gevşetilmiş
        #   bir eşiğin sessizce yeşile dönmesini engelliyor.
        "G2/V3a — eşik sonsuzsa çıpa görünmez olur; araç koşmayı REDDETMELİ",
        "VAKUM V3a",
    ),
    (
        "tavan-bir",
        lambda: NOBET.write_text(
            NOBET.read_text(encoding="utf-8").replace(
                "TAVAN_AKSAN = 4", "TAVAN_AKSAN = 1", 1),
            encoding="utf-8"),
        "G1 — tavan düşünce ihlal sayısı artmalı ve mandal KIRILMALI",
        "MANDAL KIRILDI",
    ),
    (
        "gradyan-ciftleri-bos",
        lambda: NOBET.write_text(
            NOBET.read_text(encoding="utf-8").replace(
                "    return sorted(ciftler)", "    return []", 1),
            encoding="utf-8"),
        # ⚠ Kaynaktan okunan gradyan çiftleri bu yasanın TAŞIYICI parçası:
        #   boşalırsa bildirilmiş `tierPremium→brandBlue` geçişi yeniden
        #   "kanon dışı" olur. Görülmezse, çift listesi hiç okunmuyor demektir
        #   (vakum: varlık ≠ kullanım).
        # 🔴 BEKLENTİ DEĞİŞTİ ÇÜNKÜ DÜNYA DEĞİŞTİ (2026-09-30). Eski iz
        #   "MANDAL KIRILDI"ydı ve 1.3'ün `highwaypass` karesine yaslanıyordu.
        #   2.0'ın 42 karesi bildirilmiş gradyan TAŞIMIYOR ⇒ mutasyon hiçbir
        #   sayıyı değiştirmedi ve KAÇTI. Artık sınav canlı karelere değil
        #   V3c gradyan çıpasına bağlı: kare yoksa da, kareler gradyansızsa da
        #   gözlenir.
        "G2/V3c — kaynak çiftleri boşalırsa bildirilmiş gradyan çıpası kanon dışı olmalı",
        "VAKUM V3c",
    ),
    (
        "muafiyet-kaldirildi",
        lambda: NOBET.write_text(
            NOBET.read_text(encoding="utf-8").replace(
                'u.startswith(("coin", "tier", "set", "status"))',
                'u.startswith(("__ASLA_ESLESMEZ__",))', 1),
            encoding="utf-8"),
        # ⚠ MUAFİYET BİR AF DEĞİL BİR TİP AYRIMIDIR (hüküm 21.115: muafiyet
        #   başka bir maddenin adına genişletilemez). Bu mutasyon muafiyeti
        #   marka tokenlerine de yayar — G3 çöker ve mandal 'sıkılabilir' der.
        #   Görülmezse muafiyet sessizce her şeyi yutabiliyor demektir.
        # 🔴 BEKLENTİM DEĞİŞTİ ÇÜNKÜ DÜNYA DEĞİŞTİ (2026-09-14).
        #   Eski mutasyon muafiyeti GENİŞLETİYORDU ve o gün gözlenirdi.
        #   Birleştirme geldikten sonra G3 SIFIRA indi ⇒ genişletmek artık
        #   hiçbir şeyi değiştirmiyor, yani mutasyon GÖZLENEMEZ hâle geldi
        #   (hüküm 21.131). Gözlenebilir olan ters yön: muafiyeti KALDIR,
        #   anlam-kapsamlı tokenler yeniden "yabancı aksan" sayılsın.
        "G3 — muafiyet KALKARSA anlam-kapsamlı tokenler ihlal sayılmalı",
        "MANDAL KIRILDI",
    ),
    (
        "birlestirme-kapali",
        lambda: NOBET.write_text(
            NOBET.read_text(encoding="utf-8").replace(
                "    kanon = ayirt_edilemezleri_birlestir(kanon)",
                "    pass  # birlestirme KAPALI (mutasyon)", 1),
            encoding="utf-8"),
        # ⚠ Birleştirme TAŞIYICI: kapalıyken araç `brandRed` ile `tierPrimal`i
        #   (AYNI HEX) ayrı sayar, `brandGold` pikselini `kervanAltini` diye
        #   raporlar ve yapamadığı bir ayrımı yapmış gibi konuşur. Sayı
        #   DEĞİŞMELİ; değişmezse birleştirme hiç okunmuyor demektir.
        # ⚠ Mandal SAYISI burada güvenilmez: birleştirme kapanınca bazı
        #   aileler bölünür (G1 artar) ama bazı G3'ler de muafiyete takılır
        #   (azalır) ve toplam tesadüfen aynı kalabilir — nitekim kaldı.
        #   Gözlenecek şey SAYININ kendisi değil, aracın kendi ÇÖZÜNÜRLÜK
        #   beyanıdır: birleşme yoksa N token N aile olur.
        # ⚠ İZ BİR DESENDİR, SAYI DEĞİL (2026-09-30): eski iz "37 kanon token
        #   → 37 …" literaliydi; kanon 121'e büyüyünce iz çürüdü ve mutasyon
        #   KAÇTI. Geri başvuru (\1) iki sayının EŞİT olduğunu sınar; kanon
        #   ne kadar büyürse büyüsün mutasyonsuz koşuda (N → M, M < N) tutmaz.
        "ÇÖZÜNÜRLÜK — birleştirme kapalıyken araç sahte kesinlik üretir",
        re.compile(r"ÇÖZÜNÜRLÜK: (\d+) kanon token → \1 AYIRT EDİLEBİLİR aile"),
    ),
    (
        "taban-sifir",
        lambda: TABAN.write_text("0\n", encoding="utf-8"),
        "MANDAL — ölçülen ihlaller taban 0'ı aşmalı",
        "MANDAL KIRILDI",
    ),
]

KONTROL = (
    "kontrol-yeniden-adlandirma",
    lambda: NOBET.write_text(
        NOBET.read_text(encoding="utf-8").replace(
            "def en_yakin(", "def enYakinKomsu(").replace(
            "en_yakin(", "enYakinKomsu("),
        encoding="utf-8"),
    "davranış değişmemeli — yalnız yerel ad değişti",
)


def main() -> int:
    KARNE.mkdir(parents=True, exist_ok=True)
    yedekler = {p: p.read_bytes() for p in (NOBET, CIPA, TABAN)}

    satirlar: list[str] = []
    basarili = 0
    toplam = len(MUTASYONLAR) + 1   # + kareler-yok
    try:
        kod, cikti = kos()
        m0 = kod == 0
        satirlar.append(f"M0 (mutasyonsuz)                 → exit {kod}  {'🟢' if m0 else '🔴 M0 YEŞİL DEĞİL'}")
        if not m0:
            satirlar.append("   ⚠ M0 yeşil değilse mutasyonların hiçbiri kanıt değildir.")
            satirlar.append(cikti[-600:])

        for ad, uygula, yasa, iz in MUTASYONLAR:
            for p, b in yedekler.items():
                p.write_bytes(b)
            oncesi = {q: q.read_bytes() for q in yedekler}
            uygula()
            degisti = any(q.read_bytes() != oncesi[q] for q in yedekler)
            if not degisti:
                # 🔴 GÖZLENEMEYEN MUTASYON KANIT DEĞİLDİR (hüküm 21.131).
                #    Uygulanmamış bir mutasyon "nöbet kaçırdı" demek değil,
                #    "sınav hiç koşmadı" demektir — ve ikisi aynı şekle sahip
                #    olamaz. Bu bir KOŞUCU hatasıdır, nöbet hatası değil.
                satirlar.append(
                    f"{ad:<28} → 🔴 KOŞUCU HATASI: mutasyon dosyayı HİÇ DEĞİŞTİRMEDİ "
                    f"(çıpa çürümüş) — sonuç kanıt değildir"
                )
                continue
            kod, cikti = kos()
            gordu = bool(iz.search(cikti)) if isinstance(iz, re.Pattern) else iz in cikti
            basarili += 1 if gordu else 0
            satirlar.append(
                f"{ad:<28} → exit {kod}  {'🔴 GÖRDÜ' if gordu else '🟢 KAÇTI'}   [{yasa}]"
            )
            if not gordu:
                satirlar.append(f"   ⚠ beklenen iz bulunamadı: {getattr(iz, 'pattern', iz)!r}")
                satirlar.append("   " + cikti.strip().replace("\n", "\n   ")[:700])

        # kareler-yok (2026-10-02, IOS-1005): M1-B5 pencere dalı söküldü —
        #   kare dizini yoksa nöbet TARİHE BAKMADAN kırmızı olmalı. Dizin
        #   kenara alınır ve geri konur (dosyaların kendisi yazılmaz).
        for p, b in yedekler.items():
            p.write_bytes(b)
        ad_k = "kareler-yok"
        kenara = KARE_PROBE.with_name(KARE_PROBE.name + ".mut-kenara")
        if not KARE_PROBE.is_dir():
            satirlar.append(f"{ad_k:<28} → 🔴 KOŞUCU HATASI: {KARE_PROBE} yok — sınav koşmadı")
        else:
            try:
                KARE_PROBE.rename(kenara)
                kod, cikti = kos()
            finally:
                if kenara.exists():
                    kenara.rename(KARE_PROBE)
            gordu = kod == 1 and "VAKUM —" in cikti
            basarili += 1 if gordu else 0
            satirlar.append(
                f"{ad_k:<28} → exit {kod}  {'🔴 GÖRDÜ' if gordu else '🟢 KAÇTI'}   "
                f"[VAKUM — kare yoksa tarihsiz kırmızı]")
            if not gordu:
                satirlar.append("   " + cikti.strip().replace("\n", "\n   ")[:700])

        ad, uygula, yasa = KONTROL
        uygula()
        kod, _ = kos()
        kontrol_ok = kod == 0
        satirlar.append(f"{ad:<28} → exit {kod}  {'🟢 YEŞİL (doğru)' if kontrol_ok else '🔴 SAHTE ALARM'}   [{yasa}]")
    finally:
        for p, b in yedekler.items():
            p.write_bytes(b)

    ozet = (
        f"\nKARNE: {basarili}/{toplam} mutasyon görüldü · "
        f"kontrol {'yeşil' if kontrol_ok else 'KIRMIZI'}"
    )
    satirlar.append(ozet)
    metin = "\n".join(satirlar)
    print(metin)
    (KARNE / "karne.txt").write_text(metin + "\n", encoding="utf-8")
    print(f"\n→ {KARNE / 'karne.txt'}")
    return 0 if (basarili == toplam and kontrol_ok and m0) else 1


# ⚠ `sys.exit(main())` BİLEREK YAZILMADI — bu bir koşucu, nöbet değil.
if "--gradyan-cipasi" in sys.argv:
    gradyan_cipasi_yaz()
    print(f"→ {GRADYAN_CIPA}")
    sys.exit(0)
_kod = main()
sys.exit(_kod)
