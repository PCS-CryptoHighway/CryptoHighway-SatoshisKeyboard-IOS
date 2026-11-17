#!/usr/bin/env python3
"""
GÜN DEFTERİ YÜZEYİ — mutasyon koşusu (indeks:21.7, 2026-09-11)
  nöbet: tools/numbers/gun_defteri_yuzey_guard.py

  MY1 · `DayLedgerView` View olmaktan çıkar                → Y1 kırmızı
  MY2 · `destinationView` rotayı çizmez                    → Y2 kırmızı
  MY3 · `Profile` kapıyı çağırmaz (ulaşılmaz yüzey)        → Y3 kırmızı  ★ kök kusur
  MY4 · sayı çekirdekten değil ELLE yazılır                → Y4 kırmızı
  MY5 · satırlar çekirdekten değil görünümden süzülür      → Y5 kırmızı
  MY6 · yüzeye mağaza kapısı eklenir (`pushPurchase`)      → Y6 kırmızı
  MY7 · varış gecikmesi elle yazılır                       → Y7 kırmızı
  MY8 · TR tablosundan bir anahtar silinir                 → Y8 kırmızı
  MY8b · TR blok yorumuna `/* [K] */` girer (730861266)    → Y8b kırmızı (Y8 yeşil kalır)
  MY9 · [K] mantra TR'de ÇEVRİLİR                          → Y9 kırmızı
  MY10 · çözücü `AppLocale.t`ye düşer                      → Y10 kırmızı
  KONTROL · yasak afordansları ANAN bir YORUM eklenir      → yeşil (yorum kod değildir)

⚠ KONTROL özellikle bu nöbeti sınar: ilk yazımında ham metinde arıyordu ve
  kendi gerekçe yorumunu ihlal sanıp 5 yalancı-kırmızı verdi.

Yedek DİSKTE (`tools/numbers/.mutasyon-gun-defteri-yuzey/`) + SHA
karşılaştırması: koşum bitince DÖRT dosya da bire bir geri gelmiş olmalı.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
HEDEFLER = {
    "gorunum": IOS / "CryptoHighway/Components/DayLedger/DayLedgerView.swift",
    "metin": IOS / "CryptoHighway/Components/DayLedger/DayLedgerMetin.swift",
    "router": IOS / "CryptoHighway/Routing/MainFlowRouter.swift",
    "profile": IOS / "CryptoHighway/View/Main/Profile/Profile.swift",
    "tr": IOS / "CryptoHighway/Localization/tr.lproj/DayLedger.strings",
}
NOBET = IOS / "tools/numbers/gun_defteri_yuzey_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-gun-defteri-yuzey"
YEDEK.mkdir(parents=True, exist_ok=True)


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    ciktilar = (p.stdout + p.stderr).strip().splitlines()
    return p.returncode, ciktilar[0] if ciktilar else ""


def degis(ad, eski, yeni):
    hedef = HEDEFLER[ad]
    s = hedef.read_text(encoding="utf-8")
    assert s.count(eski) >= 1, "çıpa yok (%s): %r" % (ad, eski[:60])
    hedef.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


def ekle(ad, metin):
    hedef = HEDEFLER[ad]
    hedef.write_text(hedef.read_text(encoding="utf-8") + metin, encoding="utf-8")


def geri():
    for ad, yol in HEDEFLER.items():
        shutil.copyfile(YEDEK / (yol.name + "." + ad + ".orijinal"), yol)


def main():
    for ad, yol in HEDEFLER.items():
        shutil.copyfile(yol, YEDEK / (yol.name + "." + ad + ".orijinal"))
    ilk = {ad: sha(yol) for ad, yol in HEDEFLER.items()}
    rc, sat = kos()
    print("M0 (temiz)%sexit=%s  %s" % (" " * 36, rc, sat[:88]))
    if rc != 0:
        print("🔴 M0 yeşil değil — mutasyon koşulmaz.")
        geri()
        return 1
    sonuc = []

    def adim(ad, uygula, bekle_kirmizi=True):
        geri()
        uygula()
        rc, sat = kos()
        geri()
        ok = (rc != 0) == bekle_kirmizi
        print("%s %-50s exit=%s (beklenen %s)  %s"
              % ("✅" if ok else "🔴", ad, rc, "≠0" if bekle_kirmizi else "0", sat[:66]))
        sonuc.append(ok)

    adim("MY1 · DayLedgerView artık View değil", lambda: degis(
        "gorunum", "struct DayLedgerView: View {", "struct DayLedgerView {"))
    adim("MY2 · destinationView rotayı çizmez", lambda: degis(
        "router", "            case .dayLedger: DayLedgerView()\n", ""))
    adim("MY3 ★ Profile kapıyı çağırmaz (ulaşılmaz)", lambda: degis(
        "profile", "router.pushDayLedger()", "router.pushAchievements()"))
    adim("MY4 · sayı ELLE yazılır", lambda: degis(
        "gorunum", "let sayi = DayLedgerReading.sayiMetni(cizilecek.okuma) ?? \"\"",
        "let sayi = \"38/50\""))
    adim("MY5 · satırlar görünümde süzülür", lambda: degis(
        "gorunum", "DayLedgerKaynak.cizilecekler(girdi)",
        "DayLedgerKaynak.satirlar.map { DayLedgerKaynak.Cizilecek(satir: $0, okuma: .duz(deger: 0)) }"))
    adim("MY6 · yüzeye mağaza kapısı eklenir", lambda: degis(
        "gorunum", "                    hapticFeedback()",
        "                    hapticFeedback()\n                    router.pushPurchase()"))
    adim("MY7 · varış gecikmesi elle yazılır", lambda: degis(
        "gorunum", "DayLedgerReading.varisGecikmesi(indeks, reduceMotion: azHareket)",
        "Double(indeks) * 0.05"))
    adim("MY8 · TR tablosundan anahtar silinir", lambda: degis(
        "tr", '"dayLedger.intro"', '"dayLedger.introSILINDI"'))
    adim("MY8b · TR blok yorumuna /* [K] */ girer", lambda: degis(
        "tr", "satır başındaki blok yorum\n   içindeki `[K]` mührünü",
        "satır başındaki `/* [K] */`'yı\n   içindeki `[K]` mührünü"))
    adim("MY9 · [K] mantra TR'de çevrilir", lambda: degis(
        "tr", '"dayLedger.mantra" = "FOUR CLOCKS TURN. ONE DOES NOT.";',
        '"dayLedger.mantra" = "DÖRT SAAT DÖNER. BİRİ DÖNMEZ.";'))
    adim("MY10 · çözücü AppLocale.t'ye düşer", lambda: degis(
        "gorunum", 'DayLedgerMetin.t("dayLedger.intro")', 'AppLocale.t("dayLedger.intro")'))
    adim("KONTROL · yasakları ANAN yorum eklenir", lambda: ekle(
        "gorunum", "\n// kota yenile · gün atla · streak freeze · telafi · hemen bitir —\n"
                   "// bu satır bir YORUMDUR ve hepsini YASAK ilan eder (kontrol).\n"),
        bekle_kirmizi=False)

    geri()
    rc, _ = kos()
    ayni = all(sha(yol) == ilk[ad] for ad, yol in HEDEFLER.items())
    print("\nGERİ → M0 exit=%s · beş dosya da bire bir: %s" % (rc, ayni))
    return 0 if all(sonuc) and rc == 0 and ayni else 1


# ⚠ KEŞİF DESENİ TAŞIMAZ: `sys.exit(main())` tek parça yazılırsa `tools/nobetler.sh`
# bu betiği NÖBET sanır ve paralel suitte kaynak ağacını oyar.
# Elle koşum:  python3 tools/numbers/gun_defteri_yuzey_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
