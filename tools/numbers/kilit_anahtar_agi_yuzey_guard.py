#!/usr/bin/env python3
"""
THE WAY IN — YÜZEY NÖBETİ (indeks:21.10, 2026-09-12)

═══ NİYE VAR ════════════════════════════════════════════════════════════════
İki kapı oyunda KAPALI duruyordu ve oyuncu anahtarını hiçbir yerde
okuyamıyordu: üçüncü rozet yuvası sessizce kilitliydi, Terminal ise 403
duvarına çarpana kadar hiçbir şey söylemiyordu. İçerik yazılmıştı
(`kilit-anahtar-agi-icerik.json`, 25 dize) ve EKRANI YOKTU.

*"Okunamayan bir kapı zorluk değil GÜRÜLTÜDÜR."*

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
  Y1  ÇEKİRDEK SAF — `KeyNetworkKapisi.swift` yalnız `Foundation` ithal eder;
      SwiftUI/UIKit/ViewModel GİRMEZ. Kural sınanamıyorsa kural değildir.
  Y2  EŞİK ÇEKİRDEKTE — görünümde çıplak 3 ya da 1 eşiği YOK; eşik
      `kimlik.esik` üstünden okunur (sunucu sembolünün aynası).
  Y3  İKİ KAPI DA MONTELİ — `.ucuncuYuva` ActivityView'de, `.terminal`
      CryptoView'de. Rota yok, yeni ekran yok: kapı DURDUĞU yerde okunur.
  Y4  KLAVYE FİLTRELİ — terminal kapısı `itemCode == "KEYBOARD"` ile ölçülür;
      filtresiz `first` slotta başka item varken kapıyı AÇIK gösterirdi ve
      sunucu yine 403 derdi.
  Y5  ÇUBUK YALAN SÖYLEMEZ — görünümde düşüş şansı/olasılık/süre/tahmini
      seans sözlüğü GEÇMEZ. Belirli bir master'ın düşme şansı Omegatsu başına
      ≈ %0,002; onu ilerleme diye göstermek SAHTE İLERLEMEDİR.
  Y6  GERİ SAYIM YOK — `Timer` · `TimelineView` · "son şans" dili YOK.
      Hiçbir kilit zamanla kısalmaz.
  Y7  MAĞAZA KAPISI YOK — şerit satın almaya ÇIKMAZ.
  Y8  HAREKET SÖZLEŞMESİ — `RDLMotion.honest` + `reveal`; `repeatForever` yok,
      ham süre/eğri token'ı yok.
  Y9  DİZE TABLOSU CANLI — EN/TR VAR ve anahtar kümeleri EŞİT.
  Y10 ÇÖZÜCÜ KENDİ TABLOSUNU OKUR — `KeyNetworkMetin.tablo == "KeyNetwork"`;
      görünüm `AppLocale.t` çağırmaz.
  VAKUM  Dosyalar okundu, gövdeleri boş değil.
"""
import io
import os
import re
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(
    os.path.abspath(__file__))), "ortak"))
from kaynak import strings_kayitlari  # noqa: E402

KOK = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CEKIRDEK = os.path.join(KOK, "CryptoHighway/Components/KeyNetwork/KeyNetworkKapisi.swift")
GORUNUM = os.path.join(KOK, "CryptoHighway/Components/KeyNetwork/KeyNetworkSerit.swift")
METIN = os.path.join(KOK, "CryptoHighway/Components/KeyNetwork/KeyNetworkMetin.swift")
ACTIVITY = os.path.join(KOK, "CryptoHighway/View/Main/Activity/ActivityView.swift")
CRYPTO = os.path.join(KOK, "CryptoHighway/View/Main/Terminal/CryptoView.swift")
EN = os.path.join(KOK, "CryptoHighway/Localization/en.lproj/KeyNetwork.strings")
TR = os.path.join(KOK, "CryptoHighway/Localization/tr.lproj/KeyNetwork.strings")

SAHTE_ILERLEME = ["dropChance", "dusus sansi", "olasilik", "probability", "chance",
                  "tahmini", "estimated", "sure kaldi", "remaining time"]
GERI_SAYIM = ["Timer", "TimelineView", "countdown", "son sans", "last chance"]
MAGAZA = ["pushPurchase", "pushStore", "pushOffers", "StoreKit"]


def yorumsuz(s):
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def main():
    for yol, ad in ((CEKIRDEK, "KeyNetworkKapisi.swift"), (GORUNUM, "KeyNetworkSerit.swift"),
                    (METIN, "KeyNetworkMetin.swift"), (ACTIVITY, "ActivityView.swift"),
                    (CRYPTO, "CryptoView.swift"), (EN, "en KeyNetwork.strings"),
                    (TR, "tr KeyNetwork.strings")):
        if not os.path.isfile(yol):
            print("🔴 ÖLÇÜLEMEDİ: %s yok — 'bakamadım' ile 'temiz' aynı değildir." % ad)
            return 1

    cekirdek = yorumsuz(io.open(CEKIRDEK, encoding="utf-8").read())
    gorunum = yorumsuz(io.open(GORUNUM, encoding="utf-8").read())
    metin = yorumsuz(io.open(METIN, encoding="utf-8").read())
    activity = yorumsuz(io.open(ACTIVITY, encoding="utf-8").read())
    crypto = yorumsuz(io.open(CRYPTO, encoding="utf-8").read())

    if len(cekirdek.splitlines()) < 40 or len(gorunum.splitlines()) < 60:
        print("🔴 VAKUM: gövdeler beklenenden kısa — nöbet ölçemez.")
        return 1

    ihlal = []

    # ── Y1 · çekirdek saf ────────────────────────────────────────────────
    for yasak in ("import SwiftUI", "import UIKit", "import Combine"):
        if yasak in cekirdek:
            ihlal.append("Y1 · çekirdek saf DEĞİL (%s) — kural bir View gövdesine taşınırsa "
                         "mutasyonla sınanamaz." % yasak)

    # ── Y2 · eşik çekirdekten ────────────────────────────────────────────
    if "kimlik.esik" not in gorunum:
        ihlal.append("Y2 · görünüm eşiği `kimlik.esik`ten okumuyor — eşik iki yerde yaşar.")
    # ⚠ HER 3 BİR EŞİK DEĞİLDİR: `badgeSlot(forSlot: 3)` crypto yuvasının
    #   ADRESİDİR, üçüncü yuva kapısının eşiği değil. İlk yazım ikisini
    #   karıştırdı ve yalancı-kırmızı verdi. Aranan şey KIYAS bağlamıdır.
    if re.search(r"(?:>=|==|<|>|/)\s*3(?![.\d])", gorunum):
        ihlal.append("Y2 · görünümde ÇIPLAK eşik 3 var (kıyas bağlamında) — üçüncü yuva "
                     "eşiği çekirdeğin sabitidir (`kimlik.esik`).")
    if re.search(r"forSlot:\s*3\b", gorunum):
        ihlal.append("Y2 · crypto yuvasının indeksi ÇIPLAK yazılmış — adlandırılmayan bir "
                     "sayı bir gün eşikle karıştırılır (`cryptoYuvasi`).")

    # ── Y3 · iki kapı da monteli ─────────────────────────────────────────
    if "KeyNetworkSerit(kimlik: .ucuncuYuva)" not in activity:
        ihlal.append("Y3 · üçüncü yuva kapısı `ActivityView`de DEĞİL — kapı durduğu yerde okunur.")
    if "KeyNetworkSerit(kimlik: .terminal)" not in crypto:
        ihlal.append("Y3 · terminal kapısı `CryptoView`de DEĞİL — oyuncu yine 403 duvarına "
                     "koşulu bilmeden çarpar.")

    # ── Y4 · klavye filtreli ─────────────────────────────────────────────
    if 'itemCode == klavyeKodu' not in gorunum:
        ihlal.append("Y4 · terminal kapısı `itemCode` FİLTRESİZ ölçülüyor — slotta başka bir "
                     "item varken kapı AÇIK görünür, sunucu yine 403 der.")

    # ── Y5 · sahte ilerleme yok ──────────────────────────────────────────
    dusuk = gorunum.lower()
    for k in SAHTE_ILERLEME:
        if k.lower() in dusuk:
            ihlal.append("Y5 · sahte ilerleme sözlüğü (%r) — düşüş şansı/olasılık/süre "
                         "ilerleme diye gösterilemez." % k)

    # ── Y6 · geri sayım yok ──────────────────────────────────────────────
    for k in GERI_SAYIM:
        if k.lower() in dusuk:
            ihlal.append("Y6 · geri sayım izi (%r) — hiçbir kilit zamanla kısalmaz." % k)

    # ── Y7 · mağaza kapısı yok ───────────────────────────────────────────
    for k in MAGAZA:
        if k in gorunum:
            ihlal.append("Y7 · mağaza kapısı (%s) — bu şeritte satın alınabilir öge SIFIRDIR." % k)

    # ── Y8 · hareket ─────────────────────────────────────────────────────
    if "RDLMotion.honest" not in gorunum or "RDLMotion.reveal" not in gorunum:
        ihlal.append("Y8 · varış RDL token'ından geçmiyor — Reduce Motion kapısı atlanır.")
    if "repeatForever" in gorunum:
        ihlal.append("Y8 · `repeatForever` var — bu şeritte sürekli efekt YOKTUR.")
    for kacak in (".easeInOut(duration:", ".easeOut(duration:", ".spring("):
        if kacak in gorunum:
            ihlal.append("Y8 · ham hareket token'ı (%s) — süre/eğri RDLMotion'dan gelir." % kacak)

    # ── Y9 · dize tablosu ────────────────────────────────────────────────
    en = strings_kayitlari(io.open(EN, encoding="utf-8").read())
    tr = strings_kayitlari(io.open(TR, encoding="utf-8").read())
    if len(en) < 20 or len(tr) < 20:
        ihlal.append("Y9 · dize tablosu beklenenden küçük (EN %d · TR %d)." % (len(en), len(tr)))
    elif set(en) != set(tr):
        ihlal.append("Y9 · anahtar kümeleri eşit değil (TR'de yok: %s · EN'de yok: %s)"
                     % (sorted(set(en) - set(tr))[:3], sorted(set(tr) - set(en))[:3]))

    # ── Y10 · çözücü ─────────────────────────────────────────────────────
    if 'static let tablo = "KeyNetwork"' not in metin:
        ihlal.append('Y10 · `KeyNetworkMetin.tablo` "KeyNetwork" değil — çözücü yanlış tabloya bakar.')
    if "AppLocale.t(" in gorunum:
        ihlal.append("Y10 · görünüm `AppLocale.t` çağırıyor — o bu tabloyu GÖRMEZ, ham anahtar basar.")

    if ihlal:
        print("🔴 THE WAY IN YÜZEYİ KIRIK: %d ihlal\n" % len(ihlal))
        for x in ihlal:
            print("   ✕ " + x)
        return 1
    print("✅ THE WAY IN AYAKTA — çekirdek saf · iki kapı da monteli · klavye filtreli · "
          "sahte ilerleme yok · geri sayım yok · mağaza yok · %d/%d dize eşleşti" % (len(en), len(tr)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
