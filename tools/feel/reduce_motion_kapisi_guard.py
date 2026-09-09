#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""REDUCE MOTION KAPISI ATLANMAZ — hareket sözlüğü kapıdan geçer (indeks:26.1).

Kalem: *"`RDLMotion` 8 token + Reduce Motion kapısı."* Sekiz token yerinde
(`tapIn` 0,08 · `tapOut` spring(0,22/0,70) · `state` 0,14 · `reveal` 0,22 ·
`panel` spring(0,34/0,86) · `arrive` 0,45 · `ceremony` 0,90 · `stagger`
0,035/cap 6 · `breathPeriod` 4,0) ve kapı da yerinde:

    static func honest(_ animation: Animation?, travel: Bool = true) -> Animation? {
        guard travel, UIAccessibility.isReduceMotionEnabled else { return animation }
        return .easeInOut(duration: 0.12)
    }

🔴 AMA KAPI KULLANILMIYORDU (ölçüm 2026-09-09): sözlüğün 12 kullanımından
yalnız **5'i** `honest()`ten geçiyordu. Yani Reduce Motion açan oyuncu altı
yerde yine tam animasyon görüyordu — ve ikisi düpedüz OTOMATİK KAYDIRMAydı
(`proxy.scrollTo`, sohbet ekranlarında), ki Reduce Motion tam olarak bunun
için vardır. Bu, bu deponun kayıtlı bir kusur sınıfının aynısı: kullanıcının
AYARI okunuyor ama çağrı yolunda YOK SAYILIYOR.

Altısı da sınıflandırıldı ve hepsi "yol alan" (travel) çıktı:
  · sıralama geçilme kartı doğar / söner        (LeaderBoard ×2)
  · izin ön-kartı açılır / kapanır              (NotificationsSettings ×2)
  · sohbet otomatik kaydırması                  (DirectMessage · WorldChat)

⚠ SABİT OKUMASI ANİMASYON DEĞİLDİR: `AmbientBreath.swift` `RDLMotion.breathPeriod`
değerini bir `Double` olarak okur — orada kapı ARANMAZ. Ham isabeti
sınıflandırmadan saymak, bu kapıyı gürültüye boğardı
([[feedback_ham_sayi_yaniltir]]).

Üç yasa:
  Y1  KAPI: `withAnimation(` ve `.animation(` çağrılarında `RDLMotion.` geçen
      her argüman `honest(` ya da `akici(` üzerinden gider.
  Y2  KAPI YAŞAR: `RDLMotion.swift` `honest` tanımını ve `isReduceMotionEnabled`
      okumasını TAŞIR — kapı gövdesi boşalırsa 11 çağrı sessizce açılır.
  Y3  VAKUM: sözlük dosyası yoksa ya da token kümesi çökmüşse KIRMIZI.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
SOZLUK = KAYNAK / "Extensions&Enums/RDLMotion.swift"
# ⚠ EŞİK ÖLÇÜMDEN GELİR: indeks "8 token" diyor ama o sayı `stagger` /
# `staggerCap` / `breathPeriod` üçlüsünü de kapsıyor — onlar `Double`/`Int`,
# `Animation` DEĞİL. `: Animation` tipli token ölçüldü: 7 (tapIn · tapOut ·
# state · reveal · panel · arrive · ceremony). İlk yazımda indeksin sayısını
# kopyaladım ve kapı ilk koşuda haksız vakuma düştü
# ([[feedback_ham_sayi_yaniltir]]).
MIN_TOKEN = 7
MIN_DOSYA = 400

# `withAnimation(...)` ve `.animation(...)` çağrısının AÇILIŞINDAN itibaren
# aynı satırdaki argüman metni. Çok satırlı çağrılarda ilk satır yeterli:
# kapı çağrısı (`honest(`) daima animasyon argümanını SARAR.
CAGRI = re.compile(r"(?:withAnimation|\.animation)\s*\(([^\n]*)")


def kodu_ayikla(metin: str) -> str:
    """Yorum ve dizeler BOŞLUKLA değiştirilir — satır sayısı korunur.

    Bu dosyanın kendi başlığı `withAnimation(RDLMotion.reveal)` örneğini
    ALINTILIYOR; yorumu koda saymak kuralı anlatan cümleyi ihlal sanmaktır
    ([[feedback_yorum_kodu_taklit_eder]]).
    """
    metin = re.sub(r"/\*.*?\*/", lambda m: " " * len(m.group(0)), metin, flags=re.S)
    metin = re.sub(r"//[^\n]*", lambda m: " " * len(m.group(0)), metin)
    metin = re.sub(r'"(?:[^"\\\n]|\\.)*"', lambda m: " " * len(m.group(0)), metin)
    return metin


def main() -> int:
    # ═══ Y3 · VAKUM ══════════════════════════════════════════════════════
    if not SOZLUK.exists():
        print("🔴 VAKUM: `RDLMotion.swift` yok — hareket sözlüğü kayıp; bu bir "
              "'ihlal yok' hâli DEĞİLDİR.")
        return 2
    sozluk = kodu_ayikla(SOZLUK.read_text(encoding="utf-8"))
    token = len(re.findall(r"static\s+let\s+\w+\s*:\s*Animation", sozluk))
    if token < MIN_TOKEN:
        print("🔴 VAKUM: sözlükte yalnız %d hareket token'ı var (beklenen ≥%d) "
              "— sözlük budanmış olabilir." % (token, MIN_TOKEN))
        return 2

    # ═══ Y2 · KAPI YAŞAR ═════════════════════════════════════════════════
    if "func honest" not in sozluk or "isReduceMotionEnabled" not in sozluk:
        print("🔴 KAPI GÖVDESİ BOŞALMIŞ — `honest` tanımı ya da "
              "`UIAccessibility.isReduceMotionEnabled` okuması yok.")
        print("   Sonucu: `honest()` çağıran her yer sessizce TAM animasyon "
              "gösterir; kapı adı kalır, işlevi gider.")
        return 1

    dosyalar = sorted(KAYNAK.rglob("*.swift"))
    if len(dosyalar) < MIN_DOSYA:
        print("🔴 VAKUM: yalnız %d .swift tarandı (beklenen ≥%d) — kök yanlış."
              % (len(dosyalar), MIN_DOSYA))
        return 2

    # ═══ Y1 · KAPI ═══════════════════════════════════════════════════════
    kacak = []
    for p in dosyalar:
        if p.name == SOZLUK.name:
            continue
        kod = kodu_ayikla(p.read_text(encoding="utf-8"))
        for m in CAGRI.finditer(kod):
            arg = m.group(1)
            if "RDLMotion." not in arg:
                continue
            if "honest(" in arg or "akici(" in arg:
                continue
            satir = kod[:m.start()].count("\n") + 1
            kacak.append((p.relative_to(KOK), satir, arg.strip()[:60]))

    if kacak:
        print("🔴 REDUCE MOTION KAPISI ATLANIYOR — %d çağrı" % len(kacak))
        for yol, satir, arg in kacak:
            print("  ✕ %s:%d  %s" % (yol, satir, arg))
        print("   Reduce Motion AÇAN oyuncu bu çağrılarda tam animasyon görür.")
        print("   Kullanıcının erişilebilirlik ayarı bir tercih değil bir "
              "TALEPTİR; okunup çağrı yolunda yok sayılması, ayarı hiç "
              "sunmamaktan kötüdür.")
        return 1

    print("✅ REDUCE MOTION KAPISI TAM — `RDLMotion.` taşıyan her animasyon "
          "çağrısı `honest(`/`akici(` üzerinden geçiyor · %d token · %d dosya "
          "tarandı (yorum ve dizeler SOYULDU)" % (token, len(dosyalar)))
    return 0


sys.exit(main())
