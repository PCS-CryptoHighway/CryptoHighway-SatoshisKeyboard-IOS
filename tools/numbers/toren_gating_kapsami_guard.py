#!/usr/bin/env python3
"""TÖREN GATING KAPSAMI — bir tören host'u protokolün DIŞINDA doğamaz (PK-gorsel-15).

═══ KAPATILAN KUSUR ═══════════════════════════════════════════════════════
`OrderContributionToastHost` Omegatsu sonucunu dinleyip ekranın altına bir
toast basıyordu ve dosyada `CelebrationExclusion` · `quietForAutoPresent` ·
`omegatsuResult` sembollerinin ÜÇÜ DE SIFIRDI. Yani Omegatsu töreni tam
ekrandayken bu toast üstüne binebiliyordu — TALEP-11'in (*"omegatsu
animasyonu sırasında diğer animasyonlar şeffaflaşacak"*) tam tersi.

⚠ VE DÜZELTMENİN İNCELİĞİ BURAYA YAZILIYOR, çünkü bir sonraki tur aynı
tuzağa düşebilir: bu host'a düz bir `guard quietForAutoPresent` koymak
YANLIŞTIR. Tetikleyicisi Omegatsu sonucunun KENDİSİ, yani o anda
`omegatsuActive == true`; düz guard toast'ı HİÇ göstermezdi — kapıyı
kurarken özelliği öldürmek. Doğru desen `CelebrationExclusion`ın kendi
satırında yazılı: *"tören kaybolmaz … SIRAYA giriyor."* Puan ANINDA
birikir, sunum sessizliği bekler.

═══ 🔴 KARDEŞLER ÖNCE OKUNDU — İKİZ YARATMA YASAĞI ════════════════════════
`toren_` ile başlayan iki nöbet zaten var; eksenleri AYRI:
  · `toren_sabitligi_guard`  — satın alma törenleri ŞANS ÜRETMEZ (compliance).
    Töreni ölçer, GATING'i değil.
  · `toren_yaz_oku_guard`    — exclusion bayrağı YAZAN dosya bir OKUMA da
    yapmalı. Yaz-ama-okuma'yı ölçer.
Kör nokta ikisinin ARASINDA: ne yazan ne okuyan bir host, ikisine de
GÖRÜNMEZ. `OrderContributionToastHost` tam olarak buydu — hiçbir bayrak
yazmadığı için `toren_yaz_oku` ona hiç bakmadı. Bu nöbetin sorusu üçüncü:
**protokolün İÇİNDE mi?**

═══ 🔴 HAM SAYI ÖNCE SINIFLANDIRILDI ══════════════════════════════════════
Ad kalıbıyla (Host/Overlay/Ceremony/Celebration/Toast) 22 aday bulundu;
14'ü protokolün içinde, 8'i dışındaydı. 8'i "8 kusur" saymak
[[feedback_ham_sayi_yaniltir]] tekrarı olurdu. Sınıflandırma:

  · 3'ü TÖREN DEĞİL — kapsam dışı, adıyla ve gerekçesiyle muaf
    (aşağıdaki `MUAF` sözlüğü; hepsi "scoped observer" ya da yönlendirici)
  · 1'i bu turda DÜZELTİLDİ (`OrderContributionToastHost`)
  · 5'i GERÇEK animasyon örtüsü ve SINIFLANDIRILMADI: oto-sunum mu, yoksa
    ebeveyn ekranın durumundan mı doğuyor — ölçülmedi. Sınıflandırmadan
    "ihlal" demek, `PnLCelebrationOverlay` gibi ALTIN STANDART bir yüzeyi
    bug ilan etmek olurdu. BORÇ olarak MANDALLANDI: sayı ARTAMAZ.

Yani bu kapının bugünkü işi, YENİ bir tören host'unun protokolün dışında
DOĞMASINI engellemek. Borç eritmek ayrı bir turun işi ve sayısı burada
görünür duruyor.
"""
import json
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent.parent / "CryptoHighway"
TABAN = Path(__file__).with_name("toren_gating_taban.json")
PROTOKOL = re.compile(r"CelebrationExclusion|quietForAutoPresent")
ADAY = re.compile(r"(Host|Overlay|Ceremony|Celebration|Toast)\.swift$")

MUAF = {
    "SKTrainToast.swift":
        "TÖREN DEĞİL — Brif 545 (KARAR 143): P04 oynatıcısının kendi grafiğinin üstünde, ebeveyn görünümün "
        "(`SKKalipBolge`) durumundan doğan 4,5 sn'lik bilgi satırı; sessiz (ses tek noktada), tam ekran değil, "
        "oto-sunum değil, kutlama/ışık yok.",
    "GlobalLoadingOverlayHost.swift":
        "TÖREN DEĞİL — `router.isLoadingDestination` için scoped observer "
        "(kök re-render'ı önlüyor). Kutlama çizmez, ses/ışık yok.",
    "LFAOnegetsuOverlayHost.swift":
        "TÖREN DEĞİL — `lfaStore.isOverlayVisible` için scoped observer sarmalayıcı "
        "(30 APS'de kök re-render bedelini sıfırlar). Tören `OnegetsuOverlay`ın kendisi.",
    "PushDeepLinkHost.swift":
        "TÖREN DEĞİL — uzak-push deepLink tüketicisi; yönlendirir, kutlama çizmez.",
}


def kodu_ayikla(src: str) -> str:
    """Yorumları söker — bir yorumda `CelebrationExclusion` geçmesi gating DEĞİLDİR."""
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    out = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            out.append(satir)
            continue
        once = satir[:i]
        out.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(out)


def main() -> int:
    if not KOK.exists():
        print(f"🔴 VAKUM: kaynak kökü YOK ({KOK})")
        return 1

    adaylar, icinde, disinda = [], [], []
    for f in sorted(KOK.rglob("*.swift")):
        if any(p in str(f) for p in ("/build/", "DerivedData")):
            continue
        if not ADAY.search(f.name):
            continue
        adaylar.append(f)
        if f.name in MUAF:
            continue
        kod = kodu_ayikla(f.read_text(encoding="utf-8", errors="replace"))
        (icinde if PROTOKOL.search(kod) else disinda).append(f)

    # VAKUM: aday bulunamazsa "hepsi temiz" ile "hiç bakılmadı" aynı şekle sahip olur.
    if len(adaylar) < 10:
        print(f"🔴 VAKUM: yalnız {len(adaylar)} tören adayı bulundu — ad kalıbı "
              "ya da kaynak ağacı kırık. '0 ihlal' burada ÖLÇÜLMEMEKTİR.")
        return 1

    # MUAFİYET SESSİZ OLAMAZ — ve ÖLÜ de olamaz.
    kirmizi = 0
    mevcut = {f.name for f in adaylar}
    for ad, gerekce in sorted(MUAF.items()):
        if ad in mevcut:
            print(f"⚪ MUAF · {ad} — {gerekce}")
        else:
            kirmizi = 1
            print(f"🔴 ÖLÜ MUAFİYET · {ad} artık yok — muafiyet kaldırılmalı")

    taban = json.loads(TABAN.read_text(encoding="utf-8")) if TABAN.exists() else None
    n = len(disinda)
    if taban is None:
        TABAN.write_text(json.dumps({"protokolDisi": n}, ensure_ascii=False, indent=1) + "\n",
                         encoding="utf-8")
        print(f"ⓘ TABAN DOĞDU: protokol dışı {n}")
        t = n
    else:
        t = taban["protokolDisi"]
        if n > t:
            kirmizi = 1
            print(f"\n🔴 KAPSAM MANDALI KIRILDI — taban {t}, şimdi {n} (+{n - t}). "
                  "Yeni bir tören host'u protokolün DIŞINDA doğdu.")
        elif n < t:
            # 🔴 OTOMATİK KİLİT YOK — VE SEBEBİ BİR MUTASYONLA ÖĞRENİLDİ.
            # İlk yazımım düşüşte tabanı KENDİLİĞİNDEN kilitliyordu. Kontrol
            # numunesi KN10 (borçlu bir host'a gerçek gating ekle → mandal
            # düşmeli) koştuğunda taban 5→4'e kilitlendi, mutasyon GERİ ALINDI
            # ve taban 4'te kaldı: gerçek 5 iken ulaşılamaz bir söz. Nöbet
            # kendi ölçtüğü koda karşı kırmızı yandı.
            # `strings_doctor` bu dersi ULAŞILABİLİR sayacında zaten yaşamış
            # ("SAHTE KİLİT GERİ ALINDI") — [[feedback_ikiz_ekran]]: tek yerde
            # kapatılan kusur İKİZİNDE yaşar.
            # ⇒ Düşüş RAPOR EDİLİR, YAZILMAZ. Kazanç bir KARARLA kilitlenir.
            print(f"✅ TABAN DÜŞÜRÜLEBİLİR: {t} → {n} — kazanç KALICIYSA elle kilitle: "
                  f"{TABAN.name} içine {n} yaz. (Otomatik yazım YOK: geçici bir "
                  "düzelme ulaşılamaz bir taban bırakır.)")

    print(f"\n{'🔴' if kirmizi else '✅'} TÖREN GATING KAPSAMI: {len(adaylar)} aday · "
          f"protokol içinde {len(icinde)} · muaf {len(MUAF)} · "
          f"BORÇ {n} (taban {t})")
    for f in disinda:
        print(f"   ⚠ BORÇ: {f.relative_to(KOK)} — protokol dışı, sınıflandırılmadı "
              "(oto-sunum mu, ebeveyn durumundan mı?)")
    return kirmizi


if __name__ == "__main__":
    sys.exit(main())
