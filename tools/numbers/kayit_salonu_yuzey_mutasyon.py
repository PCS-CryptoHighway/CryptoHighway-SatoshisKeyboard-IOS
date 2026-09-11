#!/usr/bin/env python3
"""
KAYIT SALONU YÜZEYİ — mutasyon koşusu (indeks:21.8, 2026-09-11)
  nöbet: tools/numbers/kayit_salonu_yuzey_guard.py

  MK1 · `RecordHallView` View olmaktan çıkar            → Y1 kırmızı
  MK2 · `destinationView` rotayı çizmez                 → Y2 kırmızı
  MK3 ★ `Profile` kapıyı çağırmaz (ulaşılmaz yüzey)     → Y3 kırmızı  ← kök kusur
  MK4 · desen kapısı görünümde yeniden kurulur          → Y4 kırmızı
  MK5 · yedi eşiği görünüme ÇIPLAK yazılır              → Y4 kırmızı
  MK6 · çeviri kapısı atlanır (elle RecordHallPosition) → Y5 kırmızı
  MK7 · kaynak düşen satırı saymaz                      → Y5 kırmızı
  MK8 · yüzeye mağaza kapısı eklenir                    → Y6 kırmızı
  MK9 · varış RDL token'ı yerine ham animasyon          → Y7 kırmızı
  MK10 · TR tablosundan anahtar silinir                 → Y8 kırmızı
  MK11 · [K] mantra TR'de çevrilir                      → Y9 kırmızı
  MK12 · çözücü `AppLocale.t`ye düşer                   → Y10 kırmızı
  KONTROL · `opacity(0.7)` eklenir                      → yeşil (ondalık 7 eşik değildir)

⚠ KONTROL bu nöbetin ilk yazımındaki yalancı-kırmızıyı çiviler: `\\b7\\b`
  deseni `opacity(0.7)` içindeki 7'yi eşik sanıyordu.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
HEDEFLER = {
    "gorunum": IOS / "CryptoHighway/Components/RecordHall/RecordHallView.swift",
    "kaynak": IOS / "CryptoHighway/Components/RecordHall/RecordHallKaynak.swift",
    "metin": IOS / "CryptoHighway/Components/RecordHall/RecordHallMetin.swift",
    "router": IOS / "CryptoHighway/Routing/MainFlowRouter.swift",
    "profile": IOS / "CryptoHighway/View/Main/Profile/Profile.swift",
    "tr": IOS / "CryptoHighway/Localization/tr.lproj/RecordHall.strings",
}
NOBET = IOS / "tools/numbers/kayit_salonu_yuzey_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-kayit-salonu-yuzey"
YEDEK.mkdir(parents=True, exist_ok=True)


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    c = (p.stdout + p.stderr).strip().splitlines()
    return p.returncode, c[0] if c else ""


def degis(ad, eski, yeni):
    h = HEDEFLER[ad]
    s = h.read_text(encoding="utf-8")
    assert s.count(eski) >= 1, "çıpa yok (%s): %r" % (ad, eski[:60])
    h.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


def geri():
    for ad, yol in HEDEFLER.items():
        shutil.copyfile(YEDEK / (yol.name + "." + ad + ".orijinal"), yol)


def main():
    for ad, yol in HEDEFLER.items():
        shutil.copyfile(yol, YEDEK / (yol.name + "." + ad + ".orijinal"))
    ilk = {ad: sha(yol) for ad, yol in HEDEFLER.items()}
    rc, sat = kos()
    print("M0 (temiz)%sexit=%s  %s" % (" " * 36, rc, sat[:86]))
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
        print("%s %-48s exit=%s (beklenen %s)  %s"
              % ("✅" if ok else "🔴", ad, rc, "≠0" if bekle_kirmizi else "0", sat[:62]))
        sonuc.append(ok)

    adim("MK1 · RecordHallView artık View değil", lambda: degis(
        "gorunum", "struct RecordHallView: View {", "struct RecordHallView {"))
    adim("MK2 · destinationView rotayı çizmez", lambda: degis(
        "router", "            case .recordHall: RecordHallView()\n", ""))
    adim("MK3 ★ Profile kapıyı çağırmaz", lambda: degis(
        "profile", "router.pushRecordHall()", "router.pushAchievements()"))
    adim("MK4 · desen kapısı görünümde kurulur", lambda: degis(
        "gorunum", "RecordHallReading.readPattern(", "kendiDesenim("))
    adim("MK5 · yedi eşiği çıplak yazılır", lambda: degis(
        "gorunum", "private var dususler: [RecordHallPosition] {",
        "private var esik: Int { 7 }\n    private var dususler: [RecordHallPosition] {"))
    adim("MK6 · çeviri kapısı atlanır", lambda: degis(
        "gorunum", "RecordHallKaynak.dosyalar(positionsVM.closedPositions)",
        "positionsVM.closedPositions.map { _ in RecordHallPosition("
        "id: \"x\", symbol: \"X\", power: 1, entry: 0, liquidationLine: nil, targetLine: nil, "
        "stopLine: nil, closePrice: nil, closeReason: nil, openedAt: .distantPast, closedAt: nil) }"))
    adim("MK7 · kaynak düşen satırı saymaz", lambda: degis(
        "kaynak", "                atlanan += 1\n", ""))
    adim("MK8 · yüzeye mağaza kapısı eklenir", lambda: degis(
        "gorunum", "                hapticFeedback()",
        "                hapticFeedback()\n                router.pushPurchase()"))
    adim("MK9 · ham hareket token'ı sızar", lambda: degis(
        "gorunum", "RDLMotion.honest(RDLMotion.reveal.delay(RDLMotion.staggerDelay(indeks)))",
        ".easeInOut(duration: 0.3)"))
    adim("MK10 · TR tablosundan anahtar silinir", lambda: degis(
        "tr", '"recordhall.lore"', '"recordhall.loreSILINDI"'))
    adim("MK11 · [K] mantra TR'de çevrilir", lambda: degis(
        "tr", '/* [K] */ "recordhall.mantra" = "Bring the file, not the feeling.";',
        '/* [K] */ "recordhall.mantra" = "Dosyayı getir, hissi değil.";'))
    adim("MK12 · çözücü AppLocale.t'ye düşer", lambda: degis(
        "gorunum", 'RecordHallMetin.t("recordhall.lore")', 'AppLocale.t("recordhall.lore")'))
    adim("KONTROL · `opacity(0.7)` eklenir", lambda: degis(
        "gorunum", "    private var loreBlogu: some View {",
        "    private var kontrolOpaklik: Double { 0.7 }\n    private var loreBlogu: some View {"),
        bekle_kirmizi=False)

    geri()
    rc, _ = kos()
    ayni = all(sha(yol) == ilk[ad] for ad, yol in HEDEFLER.items())
    print("\nGERİ → M0 exit=%s · altı dosya da bire bir: %s" % (rc, ayni))
    return 0 if all(sonuc) and rc == 0 and ayni else 1


# ⚠ KEŞİF DESENİ TAŞIMAZ: `sys.exit(main())` tek parça yazılırsa `tools/nobetler.sh`
# bu betiği NÖBET sanır ve paralel suitte kaynak ağacını oyar.
# Elle koşum:  python3 tools/numbers/kayit_salonu_yuzey_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
