#!/usr/bin/env python3
"""HAM KOD NÖBETİ — veritabanı kodu oyuncunun ekranına yazılamaz.

═══ NİYE VAR — SINIF BİR GÜNDE İKİ KEZ DOĞDU ══════════════════════════════
2026-09-12, simülatör turu:

  ① KAZANIM DOLABI — ekranda `season_2 · Interchange 1 · 1000 HXP` yazıyordu.
     Çekirdeğin kendi künyesi doğru biçimi ("SEASON 2") tarif ediyordu;
     eksik olan tek şey dönüştürücüydü.
  ② STARTER PACK — ödeme ekranında `Chaos Blade (ITM_001) at +0`; ve abonelik
     anlatımında daha kötüsü: `1× ITM_001 (Standard)` — orada oyuncunun
     okuyacağı BİR AD bile yoktu.

İkincisi bir PARA EKRANIDIR: oyuncu satın alma kararını o cümleyi okuyarak
verir. İlkinde düzeltme bir dönüştürücüydü; ikisi bir arada artık bir YASADIR.

═══ YASA ═══════════════════════════════════════════════════════════════════
Y1 · KOD ŞEKLİ YASAK — oyuncu metninde veritabanı kodu şekilleri geçemez:
     `ITM_###` · `REFINEMENT_*` · `season_#` · `SCREAMING_SNAKE_CASE`.
Y2 · VAKUM — tarama en az `EN_AZ_TABLO` tablo ve `EN_AZ_KAYIT` kayıt
     görmeden yeşil diyemez. Sıfır kayıt bir başarı değil bir körlüktür.

═══ KAPSAM ═════════════════════════════════════════════════════════════════
Oyuncunun OKUDUĞU metin: `en.lproj` ve `tr.lproj` altındaki TÜM `.strings`
tabloları. Kod adları (Swift sembolleri, ikon dosya adları, sunucu
sözleşmeleri) TARANMAZ — onlar oyuncuya görünmez ve taranırlarsa yasa hem
yanlış alarm verir hem asıl kusuru kaçırır (aynı ders `proving_yuzey_guard`
Y5'te ölçüldü: nöbet `closePrice` yüzünden kendi ekranını yakmıştı).

⚠ MEŞRU İSTİSNA YOK — bugün ölçüldü: dört isabetin dördü de gerçek kusurdu
  (iki anahtar × iki dil). Bu yüzden muafiyet listesi BOŞ doğdu. Bir gün
  gerçekten meşru bir kod gerekirse buraya GEREKÇESİYLE yazılır; boş liste
  "istisna yok" demenin ölçülmüş hâlidir.
"""
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from ortak.kaynak import strings_kayitlari  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
DILLER = ["en", "tr"]

EN_AZ_TABLO = 30
EN_AZ_KAYIT = 4000

# Kod ŞEKİLLERİ — bu depoda ölçülmüş gerçek desenler.
DESENLER = [
    (re.compile(r"\bITM_\d+\b"), "öge kodu"),
    (re.compile(r"\bREFINEMENT_[A-Z_]{3,}\b"), "sarf kodu"),
    (re.compile(r"\bseason_\d+\b"), "sezon kodu"),
    (re.compile(r"\b[A-Z]{3,}_[A-Z_]{3,}\b"), "BÜYÜK_HARFLİ_KOD"),
]

# GEREKÇELİ istisnalar — bugün BOŞ, ve boş olması bir ÖLÇÜMDÜR.
ISTISNALAR: dict[str, str] = {}


def main() -> int:
    ihlal: list[str] = []
    tablo = kayit = 0

    for dil in DILLER:
        dizin = KOK / "CryptoHighway/Localization" / f"{dil}.lproj"
        for yol in sorted(dizin.glob("*.strings")):
            kayitlar = strings_kayitlari(yol.read_text(encoding="utf-8"))
            tablo += 1
            kayit += len(kayitlar)
            for anahtar, deger in kayitlar.items():
                if anahtar in ISTISNALAR:
                    continue
                for desen, ad in DESENLER:
                    m = desen.search(deger)
                    if m:
                        ihlal.append(
                            f"Y1 · {dil}/{yol.name}: '{anahtar}' oyuncu metninde {ad} taşıyor "
                            f"« {m.group(0)} » — oyuncu bu kodu okuyup ne aldığını anlayamaz")
                        break

    if tablo < EN_AZ_TABLO or kayit < EN_AZ_KAYIT:
        print(f"🔴 Y2 · VAKUM: {tablo} tablo / {kayit} kayıt görüldü "
              f"(en az {EN_AZ_TABLO} / {EN_AZ_KAYIT}). Tarama KÖR — yeşil sayılmaz.")
        return 1

    if ihlal:
        print(f"🔴 HAM KOD — {len(ihlal)} ihlal:")
        for i in ihlal:
            print("   " + i)
        return 1

    print(f"✅ ham kod yok — {tablo} tablo · {kayit} kayıt · {len(ISTISNALAR)} gerekçeli istisna")
    return 0


sys.exit(main())
