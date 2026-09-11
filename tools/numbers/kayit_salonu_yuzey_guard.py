#!/usr/bin/env python3
"""
KAYIT SALONU — YÜZEY NÖBETİ (indeks:21.8, 2026-09-11)
  kardeş nöbet: tools/numbers/kayit_salonu_icerik_guard.py (İÇERİK, 12 yasa)

═══ NİYE AYRI NÖBET ═════════════════════════════════════════════════════════
İçerik nöbeti 12 yasayla YEŞİLDİ, 162 anahtar kanona birebir uyuyordu — ve
oyuncu tek satırını göremiyordu. Çekirdeğin kendi başlığı bunu yazıyordu:
*"ÇAĞIRANI YOK (bilerek yazılı)"*. Dış çağrı sayımı ölçüldü: **0**.

Reader: *"icerik derinligi yok icerikler nerede uretmedin mi yoksa?"*

⇒ Bir içeriğin DOĞRU olması ULAŞILABİLİR olduğu anlamına gelmez. İçerik
  nöbeti birinciyi ölçer; bu nöbet ikinciyi ([[feedback_var_olmak_anlamli_degil]]).

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
  Y1  YÜZEY VAR — `RecordHallView` bir SwiftUI View'idir.
  Y2  KAPI VAR — `MainFlowRouter` rotayı TANIR (`case recordHall`), ÇİZER
      (`case .recordHall: RecordHallView()`) ve AÇAR (`pushRecordHall`).
  Y3  İKİ DOKUNUŞ — kapı `Profile` içinden çağrılır.
  Y4  HÜKÜM ÇEKİRDEKTEN — desen kapısı `RecordHallReading.readPattern`,
      seans `RecordHallReading.lesson` ile okunur; görünüm KENDİ eşiğini
      kurmaz (7 sayısı görünümde geçmez).
  Y5  ÇEVİRİ TEK KAPIDAN — ham `Position` satırları `RecordHallKaynak.dosyalar`
      üstünden geçer; görünüm içinde elle `RecordHallPosition(` kurулmaz.
      O kapı çözülemeyen satırı DÜŞÜRÜR ve SAYAR; atlanırsa sessiz kayıp doğar.
  Y6  ÖDÜL/MAĞAZA YOK — bu yüzeyde satın alma kapısı ya da ödül dili geçmez.
  Y7  HAREKET SÖZLEŞMESİ — `RDLMotion.honest` + `RDLMotion.reveal`;
      `repeatForever` yok, ham `withAnimation(.easeInOut(duration:` yok.
  Y8  DİZE TABLOSU CANLI — `en.lproj/RecordHall.strings` ve `tr.lproj/…` VAR,
      anahtar kümeleri EŞİT.
  Y9  [K] MÜHRÜ — `recordhall.mantra` iki tabloda da BİREBİR AYNI.
  Y10 ÇÖZÜCÜ KENDİ TABLOSUNU OKUR — `RecordHallMetin.tablo == "RecordHall"`;
      görünüm `AppLocale.t` çağırmaz (o bu tabloyu görmez, ham anahtar basar).
  VAKUM  Dosyalar okundu ve gövdeleri boş değil.
"""
import io
import os
import re
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(
    os.path.abspath(__file__))), "ortak"))
from kaynak import strings_kayitlari  # noqa: E402  — tek ayrıştırma kaynağı

KOK = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
GORUNUM = os.path.join(KOK, "CryptoHighway/Components/RecordHall/RecordHallView.swift")
KAYNAK = os.path.join(KOK, "CryptoHighway/Components/RecordHall/RecordHallKaynak.swift")
METIN = os.path.join(KOK, "CryptoHighway/Components/RecordHall/RecordHallMetin.swift")
ROUTER = os.path.join(KOK, "CryptoHighway/Routing/MainFlowRouter.swift")
PROFILE = os.path.join(KOK, "CryptoHighway/View/Main/Profile/Profile.swift")
EN = os.path.join(KOK, "CryptoHighway/Localization/en.lproj/RecordHall.strings")
TR = os.path.join(KOK, "CryptoHighway/Localization/tr.lproj/RecordHall.strings")

YASAK_KAPI = ["pushPurchase", "pushStore", "pushOffers", "StoreKit", "pushHighwayPass"]
YASAK_ODUL = ["reward", "ödül", "claim", "bonus", "payout"]


def yorumsuz(s):
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def main():
    for yol, ad in ((GORUNUM, "RecordHallView.swift"), (KAYNAK, "RecordHallKaynak.swift"),
                    (METIN, "RecordHallMetin.swift"), (ROUTER, "MainFlowRouter.swift"),
                    (PROFILE, "Profile.swift"), (EN, "en RecordHall.strings"),
                    (TR, "tr RecordHall.strings")):
        if not os.path.isfile(yol):
            print("🔴 ÖLÇÜLEMEDİ: %s yok — 'bakamadım' ile 'temiz' aynı değildir." % ad)
            return 1

    gorunum = yorumsuz(io.open(GORUNUM, encoding="utf-8").read())
    kaynak = yorumsuz(io.open(KAYNAK, encoding="utf-8").read())
    metin = yorumsuz(io.open(METIN, encoding="utf-8").read())
    router = yorumsuz(io.open(ROUTER, encoding="utf-8").read())
    profile = yorumsuz(io.open(PROFILE, encoding="utf-8").read())

    if len(gorunum.splitlines()) < 100 or len(kaynak.splitlines()) < 40:
        print("🔴 VAKUM: gövdeler beklenenden kısa — nöbet ölçemez.")
        return 1

    ihlal = []

    if not re.search(r"\bstruct\s+RecordHallView\s*:\s*View\b", gorunum):
        ihlal.append("Y1 · `RecordHallView` bir SwiftUI View DEĞİL — 162 anahtarlık içerik kâğıtta kalır.")

    if "case recordHall" not in router:
        ihlal.append("Y2 · `MainFlowRouter.Screen`de `recordHall` YOK — yüzeyin kimliği yok.")
    if "case .recordHall: RecordHallView()" not in router:
        ihlal.append("Y2 · `destinationView` bu rotayı ÇİZMİYOR — ölü rota, ulaşılmaz yüzeyle aynı şeydir.")
    if "func pushRecordHall()" not in router:
        ihlal.append("Y2 · `pushRecordHall()` YOK — kapıyı açacak çağrı yok.")

    if "router.pushRecordHall()" not in profile:
        ihlal.append("Y3 · `Profile` bu kapıyı ÇAĞIRMIYOR — rota tanımlı ama hiçbir yerden girilemiyor.")

    if "RecordHallReading.readPattern" not in gorunum:
        ihlal.append("Y4 · desen kapısı çekirdekten okunmuyor (`readPattern`) — eşik iki yerde yaşar.")
    if "RecordHallReading.lesson" not in gorunum:
        ihlal.append("Y4 · seans çekirdekten türetilmiyor (`lesson`) — mührün geri alınamazlığı YAPI değil söz olur.")
    # ⚠ `\b7\b` YETMEZ: `opacity(0.7)` içindeki 7'yi de yakalar (ilk yazımda
    #   tam bu oldu, yalancı-kırmızı). Aranan şey bir EŞİK SAYISIDIR: ondalık
    #   parçası ya da daha uzun bir sayının içi olmayan, tek başına 7.
    if re.search(r"(?<![.\d])7(?![.\d])", gorunum):
        ihlal.append("Y4 · görünümde ÇIPLAK 7 var — yedi eşiği çekirdeğin sabitidir "
                     "(`filesRequired`), görünümde yeniden yazılmaz.")

    if "RecordHallKaynak.dosyalar" not in gorunum:
        ihlal.append("Y5 · satırlar `RecordHallKaynak.dosyalar` kapısından geçmiyor — "
                     "çözülemeyen satır SESSİZCE kaybolur.")
    if "RecordHallPosition(" in gorunum:
        ihlal.append("Y5 · görünüm `RecordHallPosition` kuruyor — çeviri tek kapıdan geçer.")
    # ⚠ ADIN GEÇMESİ SAYIM DEĞİLDİR: ilk yazım `"atlanan" not in kaynak` diyordu
    #   ve mutasyon adı değiştirdiğinde bile yeşil kalıyordu. Aranan şey
    #   SAYMA EYLEMİDİR ([[feedback_varlik_sorgusu_kordur]]).
    if not re.search(r"\batlanan\s*\+=\s*1", kaynak):
        ihlal.append("Y5 · kaynak düşen satırı SAYMIYOR (`atlanan += 1` yok) — "
                     "sessiz kayıp sayılmazsa kayıptır.")

    for kapi in YASAK_KAPI:
        if kapi in gorunum:
            ihlal.append("Y6 · mağaza/ödül kapısı (%s) bu yüzeyde — salon bir ayna, kasa değil." % kapi)
    dusuk = gorunum.lower()
    for kelime in YASAK_ODUL:
        if re.search(rf"\b{kelime}\b", dusuk):
            ihlal.append("Y6 · ödül dili geçiyor (%r) — mühür ÖDEME YAPMAZ, kayıttır." % kelime)

    if "RDLMotion.honest" not in gorunum or "RDLMotion.reveal" not in gorunum:
        ihlal.append("Y7 · varış RDL token'ından geçmiyor — Reduce Motion kapısı atlanır.")
    if "repeatForever" in gorunum:
        ihlal.append("Y7 · `repeatForever` var — bu yüzeyde sürekli efekt YOKTUR.")
    # ⚠ YALNIZ `withAnimation(` ARAMAK YETMEZ: `.animation(.easeInOut(duration:…))`
    #   biçimi o desenden kaçıyordu ve mutasyon yeşil kalmıştı. Kaçak, çağrı
    #   sarmalayıcısında değil TOKEN'ın kendisinde aranır.
    for kacak in (".easeInOut(duration:", ".easeOut(duration:", ".linear(duration:", ".spring("):
        if kacak in gorunum:
            ihlal.append("Y7 · ham hareket token'ı (%s) — süre/eğri RDLMotion'dan gelir, "
                         "yüzeyde yeniden yazılmaz." % kacak)

    en = strings_kayitlari(io.open(EN, encoding="utf-8").read())
    tr = strings_kayitlari(io.open(TR, encoding="utf-8").read())
    if len(en) < 60 or len(tr) < 60:
        ihlal.append("Y8 · dize tablosu beklenenden küçük (EN %d · TR %d) — tablo var ama okunamıyor."
                     % (len(en), len(tr)))
    elif set(en) != set(tr):
        ihlal.append("Y8 · anahtar kümeleri eşit değil (TR'de yok: %s · EN'de yok: %s)"
                     % (sorted(set(en) - set(tr))[:3], sorted(set(tr) - set(en))[:3]))

    if "recordhall.mantra" not in en or "recordhall.mantra" not in tr:
        ihlal.append("Y9 · `recordhall.mantra` tablolardan birinde CANLI DEĞİL — mühür kayboldu.")
    elif en["recordhall.mantra"] != tr["recordhall.mantra"]:
        ihlal.append("Y9 · `recordhall.mantra` TR'de ÇEVRİLMİŞ — [K] damgası iki tabloda da aynı kalır.")

    if 'static let tablo = "RecordHall"' not in metin:
        ihlal.append('Y10 · `RecordHallMetin.tablo` "RecordHall" değil — çözücü yanlış tabloya bakar.')
    if "AppLocale.t(" in gorunum:
        ihlal.append("Y10 · görünüm `AppLocale.t` çağırıyor — o bu tabloyu GÖRMEZ, ham anahtar basar.")

    if ihlal:
        print("🔴 KAYIT SALONU YÜZEYİ KIRIK: %d ihlal\n" % len(ihlal))
        for x in ihlal:
            print("   ✕ " + x)
        return 1
    print("✅ KAYIT SALONU YÜZEYİ AYAKTA — yüzey var · kapı var · Profile'dan çağrılıyor · "
          "hüküm çekirdekten · çeviri tek kapıdan · ödül yok · %d/%d dize eşleşti" % (len(en), len(tr)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
