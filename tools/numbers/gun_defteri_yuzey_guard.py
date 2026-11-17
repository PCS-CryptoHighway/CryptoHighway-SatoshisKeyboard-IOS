#!/usr/bin/env python3
"""
GÜN DEFTERİ — YÜZEY NÖBETİ (indeks:21.7, 2026-09-11)
  kardeş nöbet: tools/numbers/gun_defteri_icerik_guard.py (İÇERİK, 20 yasa)

═══ NİYE AYRI NÖBET ═════════════════════════════════════════════════════════
İçerik nöbeti 20 yasayla YEŞİLDİ ve oyuncu bu defteri HİÇ GÖREMİYORDU. İçerik
paketinin kendi `kalan` satırı bunu yazıyordu:

    "PARK-YUZEY: Profile › Day Ledger ekranı (SwiftUI) çizilmedi —
     çekirdek + içerik hazır, yüzey sonraki turda."

Ölçüldü: `Components/DayLedger/` klasöründe View sayısı **0**. Yani kural koda
indi, oyuncuya inmedi. Reader'ın cümlesi tam buydu: *"ürettiğin hiçbirisi yok
oyunda ... oyunda deneyimleyemiyorum"*.

⇒ Bir içeriğin DOĞRU olması, ULAŞILABİLİR olduğu anlamına gelmez. İçerik
  nöbeti birinciyi ölçer; bu nöbet ikinciyi.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
  Y1  YÜZEY VAR — `DayLedgerView` bir SwiftUI View'idir.
  Y2  KAPI VAR — `MainFlowRouter` bu yüzeyi hem ROTA olarak tanır
      (`case dayLedger`) hem de ÇİZER (`case .dayLedger: DayLedgerView()`).
  Y3  İKİ DOKUNUŞ — kapı `Profile` içinden çağrılır (`router.pushDayLedger()`).
      Rota var ama çağıran yoksa yüzey yine ulaşılmazdır.
  Y4  SAYI UYDURULMAZ — ekrandaki sayı `DayLedgerReading.sayiMetni`den gelir;
      görünümde elle yazılmış bir tavan/sayı literali YOKTUR.
  Y5  GİZLEME ÇEKİRDEKTE — satır seçimi `DayLedgerKaynak.cizilecekler`
      üstünden yapılır; görünüm kendi bayrak/kota süzgecini KURMAZ.
  Y6  YASAK AFORDANS YOK — kota yenileme · hemen bitirme · seri dondurma ·
      telafi · gün atlama ve mağaza kapısı bu yüzeyde geçmez.
  Y7  HAREKET SÖZLEŞMESİ — varış gecikmesi çekirdekten okunur
      (`DayLedgerReading.varisGecikmesi`); elle süre yazılmaz, `repeatForever`
      yoktur, `withAnimation(.easeInOut(duration:` yoktur.
  Y8  DİZE TABLOSU CANLI — `en.lproj/DayLedger.strings` ve `tr.lproj/…` VAR,
      anahtar kümeleri EŞİT.
  Y8b APPLE DA OKUYOR (X405, 2026-11-17) — `plutil -convert json` her iki
      tabloda, satır başı ayrıştırıcının (`strings_kayitlari`) okuduğu anahtar
      kümesinin AYNISINI okur. `730861266` blok yorumun içine `/* [K] */` yazdı:
      satır ayrıştırıcısı 42 saydı, Apple 2 okudu, Y8 yeşil kaldı. plutil
      koşamazsa ÖLÇÜLEMEDİ = ihlal.
  Y9  [K] MÜHRÜ — `dayLedger.mantra` iki tabloda da BİREBİR AYNI (doktrin
      damgası çevrilmez).
  Y10 ÇÖZÜCÜ KENDİ TABLOSUNU OKUR — `DayLedgerMetin.tablo == "DayLedger"`;
      `AppLocale.t` bu tabloyu görmez ve ham anahtar basardı.
  VAKUM  Dört dosya da okundu ve gövdeleri boş değil; "bakamadım" ile "temiz"
      aynı çıktıyı vermez.
"""
import io
import json
import os
import re
import subprocess
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(
    os.path.abspath(__file__))), "ortak"))
from kaynak import strings_kayitlari  # noqa: E402  — tek ayrıştırma kaynağı

KOK = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
GORUNUM = os.path.join(KOK, "CryptoHighway/Components/DayLedger/DayLedgerView.swift")
KAYNAK = os.path.join(KOK, "CryptoHighway/Components/DayLedger/DayLedgerKaynak.swift")
METIN = os.path.join(KOK, "CryptoHighway/Components/DayLedger/DayLedgerMetin.swift")
ROUTER = os.path.join(KOK, "CryptoHighway/Routing/MainFlowRouter.swift")
PROFILE = os.path.join(KOK, "CryptoHighway/View/Main/Profile/Profile.swift")
EN = os.path.join(KOK, "CryptoHighway/Localization/en.lproj/DayLedger.strings")
TR = os.path.join(KOK, "CryptoHighway/Localization/tr.lproj/DayLedger.strings")

# Yasak afordanslar — çekirdeğin `yasakAfordanslar` kümesinin metin karşılığı.
YASAK_METIN = [
    "kota yenile", "refill", "skip day", "gün atla", "streak freeze",
    "seri dondur", "hemen bitir", "finish now", "catch up", "telafi",
]
# Mağaza kapıları — defterde satın alınabilir öge SIFIR olmalı.
YASAK_KAPI = ["pushPurchase", "pushStore", "pushOffers", "StoreKit"]


def yorumsuz(s):
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def anahtarlar(yol):
    """CANLI kayıtlar — YORUMLANMIŞ satır sayılmaz.

    ⚠ İlk yazım kendi deseniyle ayrıştırıyordu ve `// "key" = "val";`
      biçimindeki ölü kayıtları CANLI sayıyordu (bu depoda EN ve TR'de
      8'er tane var). `nobet_strings_capasi_guard` onu yakaladı: ayrıştırma
      tek kaynaktan gelir, her nöbet kendi desenini yazmaz.
    """
    return strings_kayitlari(io.open(yol, encoding="utf-8").read())


def main():
    dosyalar = [(GORUNUM, "DayLedgerView.swift"), (KAYNAK, "DayLedgerKaynak.swift"),
                (METIN, "DayLedgerMetin.swift"), (ROUTER, "MainFlowRouter.swift"),
                (PROFILE, "Profile.swift"), (EN, "en DayLedger.strings"),
                (TR, "tr DayLedger.strings")]
    for yol, ad in dosyalar:
        if not os.path.isfile(yol):
            print("🔴 ÖLÇÜLEMEDİ: %s yok — 'bakamadım' ile 'temiz' aynı değildir." % ad)
            return 1

    gorunumHam = io.open(GORUNUM, encoding="utf-8").read()
    gorunum = yorumsuz(gorunumHam)
    kaynak = yorumsuz(io.open(KAYNAK, encoding="utf-8").read())
    metin = yorumsuz(io.open(METIN, encoding="utf-8").read())
    router = yorumsuz(io.open(ROUTER, encoding="utf-8").read())
    profile = yorumsuz(io.open(PROFILE, encoding="utf-8").read())

    # ── VAKUM ────────────────────────────────────────────────────────────
    if len(gorunum.splitlines()) < 80 or len(kaynak.splitlines()) < 60:
        print("🔴 VAKUM: gövdeler beklenenden kısa — nöbet ölçemez.")
        return 1

    ihlal = []

    # ── Y1 · yüzey var ───────────────────────────────────────────────────
    if not re.search(r"\bstruct\s+DayLedgerView\s*:\s*View\b", gorunum):
        ihlal.append("Y1 · `DayLedgerView` bir SwiftUI View DEĞİL — yüzey yok, içerik kâğıtta kalır.")

    # ── Y2 · rota hem tanınır hem çizilir ────────────────────────────────
    if "case dayLedger" not in router:
        ihlal.append("Y2 · `MainFlowRouter.Screen`de `dayLedger` YOK — yüzeyin kimliği yok.")
    if "case .dayLedger: DayLedgerView()" not in router:
        ihlal.append("Y2 · `destinationView` bu rotayı ÇİZMİYOR — rota var, ekran yok "
                     "(ölü rota, ulaşılmaz yüzeyle aynı şeydir).")
    if "func pushDayLedger()" not in router:
        ihlal.append("Y2 · `pushDayLedger()` YOK — kapıyı açacak çağrı yok.")

    # ── Y3 · Profile'dan çağrılır (iki dokunuş) ──────────────────────────
    if "router.pushDayLedger()" not in profile:
        ihlal.append("Y3 · `Profile` bu kapıyı ÇAĞIRMIYOR — rota tanımlı ama hiçbir yerden "
                     "girilemiyor. UX sözleşmesi iki dokunuş diyor: Profile › DAY LEDGER.")

    # ── Y4 · sayı çekirdekten ────────────────────────────────────────────
    if "DayLedgerReading.sayiMetni" not in gorunum:
        ihlal.append("Y4 · sayı `DayLedgerReading.sayiMetni`den okunmuyor — elle yazılan "
                     "bir tavan, sunucu susarken YALAN söyler.")
    # Satır gövdesinde çıplak kota literali ("50", "38/50") aranır.
    if re.search(r'Text\("\s*\d+\s*(/\s*\d+)?\s*"\)', gorunum):
        ihlal.append("Y4 · görünümde ELLE YAZILMIŞ sayı literali var — defterde uydurma sayı yasak.")

    # ── Y5 · gizleme çekirdekte ──────────────────────────────────────────
    if "DayLedgerKaynak.cizilecekler" not in gorunum:
        ihlal.append("Y5 · satırlar `DayLedgerKaynak.cizilecekler` üstünden gelmiyor — "
                     "görünüm kendi süzgecini kurarsa kural iki yerde yaşar.")
    if "satirDurumu(" in gorunum:
        ihlal.append("Y5 · görünüm `satirDurumu` kararını KENDİ veriyor — o karar çekirdeğindir.")

    # ── Y6 · yasak afordans yok ──────────────────────────────────────────
    # ⚠ YORUM KODU TAKLİT EDER: bu dosyanın kendi başlığı yasak afordansları
    # ADIYLA sayıyor ("yasak" demek için). Ham metinde arayan bir nöbet kendi
    # gerekçesini ihlal sanar — ilk yazımda tam bu oldu, 5 yalancı-kırmızı.
    # Aranan yer YORUMSUZ KODDUR; oyuncuya giden metin zaten dize tablosunda.
    dusuk = gorunum.lower()
    for kelime in YASAK_METIN:
        if kelime in dusuk:
            ihlal.append("Y6 · yasak afordans metni geçiyor (%r) — defterde kota yenileme / "
                         "hemen bitirme / telafi YOKTUR." % kelime)
    for kapi in YASAK_KAPI:
        if kapi in gorunum:
            ihlal.append("Y6 · mağaza kapısı (%s) bu yüzeyde — satın alınabilir öge sayısı "
                         "SIFIR olmalı." % kapi)

    # ── Y7 · hareket sözleşmesi ──────────────────────────────────────────
    if "DayLedgerReading.varisGecikmesi" not in gorunum:
        ihlal.append("Y7 · varış gecikmesi çekirdekten okunmuyor — elle yazılan süre, "
                     "Reduce Motion kapısını ve 210 ms tavanını atlar.")
    if "repeatForever" in gorunum:
        ihlal.append("Y7 · `repeatForever` var — bu yüzeyde sürekli efekt sayısı SIFIRDIR.")
    if re.search(r"withAnimation\(\.easeInOut\(duration:", gorunum):
        ihlal.append("Y7 · ham `withAnimation(.easeInOut(duration:` — hareket RDL token'ından geçer.")

    # ── Y8 · iki tablo, eşit anahtar ─────────────────────────────────────
    en = anahtarlar(EN)
    tr = anahtarlar(TR)
    if not en or not tr:
        ihlal.append("Y8 · dize tablolarından biri BOŞ ayrıştı — tablo var ama okunamıyor.")
    elif set(en) != set(tr):
        eksikTr = sorted(set(en) - set(tr))[:4]
        eksikEn = sorted(set(tr) - set(en))[:4]
        ihlal.append("Y8 · anahtar kümeleri eşit değil (TR'de yok: %s · EN'de yok: %s) — "
                     "eksik anahtar ekranda HAM ANAHTAR olarak görünür." % (eksikTr, eksikEn))

    # ── Y8b · Apple'ın okuduğu küme = satır ayrıştırıcısının kümesi ──────
    for ad, yol, satir in (("EN", EN, en), ("TR", TR, tr)):
        try:
            r = subprocess.run(["plutil", "-convert", "json", "-o", "-", yol],
                               capture_output=True, text=True, timeout=60)
            apple = json.loads(r.stdout) if r.returncode == 0 else None
        except (OSError, subprocess.SubprocessError, ValueError):
            apple = None
        if not isinstance(apple, dict):
            ihlal.append("Y8b · %s tablosu plutil ile OKUNAMADI — Apple'ın okuyuşu ÖLÇÜLEMEDİ." % ad)
        elif set(apple) != set(satir):
            ihlal.append("Y8b · %s: Apple %d anahtar okuyor, satır ayrıştırıcısı %d (Apple'da yok: %s) — "
                         "yorum erken kapanmış olabilir; oyuncu HAM ANAHTAR görür."
                         % (ad, len(apple), len(satir), sorted(set(satir) - set(apple))[:3]))

    # ── Y9 · [K] mührü ───────────────────────────────────────────────────
    # ⚠ ÖNCE VARLIK, SONRA EŞİTLİK. İlk yazımda yalnız eşitlik sorulmuştu ve
    #   anahtar HİÇ YOKKEN yasa sessizce geçiyordu: mühür kaybolsa nöbet
    #   "temiz" derdi. Yokluk da bir ihlaldir ([[feedback_vakum_basari]]).
    if "dayLedger.mantra" not in en or "dayLedger.mantra" not in tr:
        ihlal.append("Y9 · `dayLedger.mantra` tablolardan birinde CANLI DEĞİL — mühür "
                     "kayboldu ya da kayıt yorumlanmış (satır başına çıpalı okunur).")
    elif en["dayLedger.mantra"] != tr["dayLedger.mantra"]:
        ihlal.append("Y9 · `dayLedger.mantra` TR'de ÇEVRİLMİŞ — [K] doktrin damgası iki "
                     "tabloda da birebir aynı kalır.")

    # ── Y10 · çözücü kendi tablosunu okur ────────────────────────────────
    if 'static let tablo = "DayLedger"' not in metin:
        ihlal.append('Y10 · `DayLedgerMetin.tablo` "DayLedger" değil — çözücü yanlış tabloya '
                     "bakarsa ekranda ham anahtar görünür.")
    if "AppLocale.t(" in gorunum:
        ihlal.append("Y10 · görünüm `AppLocale.t` çağırıyor — o yalnız `Localizable`a bakar ve "
                     "bu tablodaki anahtarı BULAMAZ, ham anahtarı ekrana basar.")

    if ihlal:
        print("🔴 GÜN DEFTERİ YÜZEYİ KIRIK: %d ihlal\n" % len(ihlal))
        for x in ihlal:
            print("   ✕ " + x)
        return 1
    print("✅ GÜN DEFTERİ YÜZEYİ AYAKTA — yüzey var · kapı var · Profile'dan çağrılıyor · "
          "sayı çekirdekten · yasak afordans yok · %d/%d dize eşleşti" % (len(en), len(tr)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
