#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `yazi_rolu_guard.py` (G7/G10)

⚠ GÖZLENEBİLİRLİK KAPISI: her mutasyon dosyayı GERÇEKTEN değiştirmeli
  (hüküm 21.131). Bu oturumda dört çürümüş çıpa tam bu kapıyla yakalandı.

⚠ İki hedefli sınav: bazı mutasyonlar NÖBETİ, bazıları BİLEŞENİ bozar.
  Bileşen mutasyonları R1/R2/R3'ün gerçekten kaynağı okuduğunu kanıtlar —
  yoksa o yasalar yalnız kendi sabitlerine bakan süsler olurdu.

⚠ Bu bir KOŞUCUdur, nöbet değil — `sys.exit(main())` bilerek yok.
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parents[1]
NOBET = BURASI / "yazi_rolu_guard.py"
BILESEN = KOK / "CryptoHighway/Extensions&Enums/RDLYazi.swift"
KARNE = KOK / "karne/yazi-rolu"


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True,
                       text=True, cwd=str(KOK))
    return r.returncode, r.stdout + r.stderr


def yaz(hedef: Path):
    def _(yeni: str, eski: str) -> None:
        t = hedef.read_text(encoding="utf-8")
        assert eski in t, f"çıpa yok: {eski[:60]}"
        hedef.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
    return _


yazN = yaz(NOBET)


def yazB(yeni: str, eski: str) -> None:
    t = BILESEN.read_text(encoding="utf-8")
    assert eski in t, f"bileşende çıpa yok: {eski[:60]}"
    BILESEN.write_text(t.replace(eski, yeni, 1), encoding="utf-8")


# (ad, hedef, uygula, yasa, beklenen iz)
MUTASYONLAR = [
    (
        "vakum-bilesen-yok",
        "NOBET",
        lambda: yazN('"Extensions&Enums/RDLYazi_YOK.swift"',
                     '"Extensions&Enums/RDLYazi.swift"'),
        "V1 — bileşen kaybolursa ölçülecek dil yoktur",
        "VAKUM V1",
    ),
    (
        "vakum-cagri-gormedi",
        "NOBET",
        lambda: yazN(r'r"\.rdlYazi_ASLA\("', r'r"\.rdlYazi\("'),
        "V2 — hiç çağrı görülmezse süpürge yapılmamıştır; 0 iyi haber DEĞİL",
        "VAKUM V2",
    ),
    (
        "vakum-cipa-yok",
        "NOBET",
        lambda: yazN('"fikstur/YaziRoluFiksturu_YOK.swift.ornek"',
                     '"fikstur/YaziRoluFiksturu.swift.ornek"'),
        "V3 — çıpa kaybolursa R4 taramasının körlüğünü SÖYLEMELİ",
        "VAKUM V3",
    ),
    (
        "mono-taban-eksi",
        "NOBET",
        lambda: yazN("MONO_TABAN = -1", "MONO_TABAN = 0"),
        # R4'ün nüfusu artık SIFIR (466 saha role geçti). Sıfır nüfuslu bir
        #   yasa "hiç bakmıyorum" ile aynı şekle sahiptir (vakum yasası);
        #   tabanı -1'e çekmek kapının canlı olduğunu kanıtlar.
        "R4 — sıfır nüfuslu mandalın kapısı gerçekten çalışıyor mu",
        "R4 ELLE KURULAN MONO EYEBROW MANDALI KIRILDI",
    ),
    (
        "kapsam-ham-mono-kapali",
        "NOBET",
        lambda: yazN("|system_ASLA\\(size:", "|system\\(size:"),
        # 🔴 BU DARALTMA GERÇEKTEN OLDU: nöbetin ilk hâli yalnız
        #   `monoOlcekli` arıyordu ve ham `.system(design:.monospaced)`
        #   yazılışındaki 363 sahayı HİÇ görmüyordu — "elle kurulan 6"
        #   bir ölçüm değil ARACIN KAPSAMININ yansımasıydı. Çıpa bilerek
        #   HAM yazılıştadır; dal kapanınca çıpa görünmez olur.
        "V3 — ham mono yazılışı taranmazsa çıpa görünmez",
        "VAKUM V3",
    ),
    (
        "kapsam-arada-modifier-kapali",
        "NOBET",
        lambda: yazN("){0,0}?", "){0,3}?"),
        # 🔴 İKİNCİ DARALTMA: `.font` ile `.tracking` BİTİŞİK olmalı denince
        #   arasına `.foregroundStyle` giren 263 saha görünmez oldu. Çıpa
        #   tam bu şekildedir.
        "V3 — arada modifier varken tarama kör kalırsa çıpa görünmez",
        "VAKUM V3",
    ),
    (
        "buyutme-taban-eksi",
        "NOBET",
        lambda: yazN("UPPERCASED_TABAN = -1", "UPPERCASED_TABAN = 0"),
        # 🔴 TÜRKÇE I: `String.uppercased()` yerele duyarsızdır ve
        #   "Bildirimler" → "BILDIRIMLER" üretir (doğrusu "BİLDİRİMLER").
        #   Kalan 14 saha ASCII kod ya da sunucudan gelen İngilizce ürün
        #   adıdır; mandal onların ÇOĞALMASINI engeller.
        "R5 — Swift'te büyütme mandalı gerçekten sayıyor mu",
        "R5 SWIFT'TE BÜYÜTME MANDALI KIRILDI",
    ),
    (
        "bilesen-rol-silindi",
        "BİLEŞEN",
        lambda: yazB("case mantra_SILINDI", "case mantra"),
        # 🔴 R1'in TAŞIYICI iddiası: rolleri tek reçeteye ezmek kopukluğu
        #   geri getirir ve derleyici bunu GÖRMEZ (çağıranlar da silinirse).
        "R1 — bir rol sessizce silinirse nöbet ADIYLA söylemeli",
        "R1 ROL SİLİNMİŞ",
    ),
    (
        "bilesen-ad-buyutuldu",
        "BİLEŞEN",
        # ⚠ Çıpa 2026-09-30 (sk-dil-2) onarıldı: kasa tablosu iki `uppercase`
        #   satırına ve `.ad, .mantra, .kartBasligi, …` nil satırına bölünmüştü;
        #   eski iki satırlık çıpa `origin/sk`te de yoktu ve koşucu AssertionError
        #   ile düşüyordu — hiçbir mutasyon kırmızı yakamıyordu.
        lambda: yazB("case .ad: return .uppercase\n"
                     "        case .mantra, .kartBasligi,",
                     "case .ad, .mantra, .kartBasligi,"),
        # 🔴 Bir sigilin ADI büyütülürse bağırır ve anlamı bozulur —
        #   bu, kasa role bağlıyken YASADIR, tercih değil.
        "R2 — `.ad` büyük harfe kayarsa kasa-rol bağı kırılmıştır",
        "R2 DOKUNULMAZ ROLLER KAYDI",
    ),
    (
        "bilesen-yerel-duyarsiz",
        "BİLEŞEN",
        lambda: yazB(".textCase(rol.kasa)\n            .uppercased(",
                     ".textCase(rol.kasa)"),
        # 🔴 HÜKÜM 21.179: `.uppercased()` Türkçe'de `i → I` (noktasız)
        #   üretir. `İSTATİSTİK` yerine `ISTATISTIK` bir çeviri hatası
        #   değil bir MİMARİ hatadır.
        "R3 — `.uppercased()` yerele duyarlı değildir",
        "R3 `.uppercased()` KULLANILMIŞ",
    ),
]

KONTROL = (
    "kontrol-yeniden-adlandirma",
    lambda: (yazN("def elle_kurulan_YENI(", "def elle_kurulan("),
             NOBET.write_text(
                 NOBET.read_text(encoding="utf-8").replace("elle_kurulan([",
                                                           "elle_kurulan_YENI(["),
                 encoding="utf-8")),
    "davranış değişmemeli — yalnız yerel ad değişti",
)


def main() -> int:
    KARNE.mkdir(parents=True, exist_ok=True)
    yedek_n = NOBET.read_bytes()
    yedek_b = BILESEN.read_bytes()
    satirlar: list[str] = []
    gorulen = 0
    kontrol_ok = False
    m0 = False
    try:
        kod, cikti = kos()
        m0 = kod == 0
        satirlar.append(f"M0 (mutasyonsuz)           → exit {kod}  "
                        f"{'🟢' if m0 else '🔴 M0 YEŞİL DEĞİL'}")
        if not m0:
            satirlar.append("   ⚠ M0 yeşil değilse mutasyonların hiçbiri kanıt değildir.")
            satirlar.append("   " + cikti.strip()[-400:])

        for ad, hedef, uygula, yasa, iz in MUTASYONLAR:
            NOBET.write_bytes(yedek_n)
            BILESEN.write_bytes(yedek_b)
            dosya = NOBET if hedef == "NOBET" else BILESEN
            oncesi = dosya.read_bytes()
            uygula()
            if dosya.read_bytes() == oncesi:
                satirlar.append(f"{ad:<26} → 🔴 KOŞUCU HATASI: "
                                f"{hedef} HİÇ DEĞİŞMEDİ — kanıt değil")
                continue
            kod, cikti = kos()
            gordu = iz in cikti
            gorulen += 1 if gordu else 0
            satirlar.append(f"{ad:<26} → exit {kod}  "
                            f"{'🔴 GÖRDÜ' if gordu else '🟢 KAÇTI'}  "
                            f"[{hedef}] [{yasa}]")
            if not gordu:
                satirlar.append(f"   ⚠ beklenen iz yok: {iz!r}")
                satirlar.append("   " + cikti.strip().replace("\n", "\n   ")[:500])

        NOBET.write_bytes(yedek_n)
        BILESEN.write_bytes(yedek_b)
        ad, uygula, yasa = KONTROL
        uygula()
        kod, _ = kos()
        kontrol_ok = kod == 0
        satirlar.append(f"{ad:<26} → exit {kod}  "
                        f"{'🟢 YEŞİL (doğru)' if kontrol_ok else '🔴 SAHTE ALARM'}   [{yasa}]")
    finally:
        NOBET.write_bytes(yedek_n)
        BILESEN.write_bytes(yedek_b)

    satirlar.append(f"\nKARNE: {gorulen}/{len(MUTASYONLAR)} mutasyon görüldü · "
                    f"kontrol {'yeşil' if kontrol_ok else 'KIRMIZI'}")
    metin = "\n".join(satirlar)
    print(metin)
    (KARNE / "karne.txt").write_text(metin + "\n", encoding="utf-8")
    print(f"\n→ {KARNE / 'karne.txt'}")
    return 0 if (gorulen == len(MUTASYONLAR) and kontrol_ok and m0) else 1


# ⚠ `sys.exit(main())` BİLEREK YAZILMADI — bu bir koşucu, nöbet değil.
_kod = main()
sys.exit(_kod)
