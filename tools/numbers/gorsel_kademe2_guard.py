#!/usr/bin/env python3
"""
GÖRSEL KADEME 2 NÖBETİ — THE READER katmanının yasaları (iniş 2026-09-11).

Usta artık seans odalarında YAŞIYOR: DŌJŌ evinde ve LFA koşusunda, faz
yükseldikçe yaklaşarak, telefonun eğimiyle bakarak. Bir KARAKTER sahneye
girdiğinde üç şey ispat edilmelidir: **davetsiz girmez · boşta iş yapmaz ·
oyunun mekaniğine dokunmaz.**

  Y1  DAVETSİZ GİRMEZ: `readerPresence` varsayılanı `false` ve onu yalnız
      SEANS yüzeyleri açar (DŌJŌ evi + LFA koşusu). Terminal/Activity/Crypto
      birebir eski görünümde kalır — "her yere serpiştirme" yasağı.
  Y2  BAKIŞ MOTORU SAYAÇLIDIR: `edin()`/`birak()` çifti var ve sayaç sıfıra
      düşünce `stop()` koşar. Geçişte (LFA→Terminal) onAppear/onDisappear
      sırası belirsizdir; sayaç olmadan motor ya hiç durmaz ya erken ölür.
  Y3  REDUCE MOTION'DA HİÇ BAŞLAMAZ: bakış motoru `isReduceMotionEnabled`
      okur ve açıksa donanımı HİÇ AÇMAZ (durdurmak yetmez — hiç başlamamalı).
  Y4  MEKANİĞE TEMASSIZ: usta katmanı `allowsHitTesting(false)` ve
      `accessibilityHidden(true)` taşır. LFA tap zone DOKUNULMAZDIR.
  Y5  SAAT İKİ KAPIDAN DURUR: `paused` hem `ambientOn` hem Reduce Motion okur.
  Y6  SONSUZ ANİMASYON YOK: `repeatForever` 0 (yorumlar sökülerek ölçülür).
  Y7  HAM HEX YOK: ustanın mürekkebi RDL renk defterinden (`readerInk`).
  Y8  HAREKET SÖZLÜKTEN VE KAPIDAN: `RDLMotion.` taşıyan her animasyon
      çağrısı `honest(` ya da `akici(` üzerinden geçer.
  Y9  VAKUM: Reader dizini üç Swift taşımalı ve üç tip tanımlı olmalı —
      yoksa tarayıcı yola çıkmamıştır ve bu nöbetin yeşili BOŞLUĞUN yeşilidir.
"""
import os
import re
import sys

IOS = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KAYNAK = os.path.join(IOS, "CryptoHighway")
READER = os.path.join(KAYNAK, "NewComponents/Reader")
ODA = os.path.join(KAYNAK, "Components/LFAGame/FocusChamberEnvironment.swift")

# Ustayı açması BEKLENEN yüzeyler — seans odaları, başka hiçbiri.
SEANS = {
    "View/Main/Identity/DojoHomeView.swift",
    "View/Main/Game/LFAPlayView.swift",
}


def kodu(yol):
    """Yorumları söker — `//` ve `/* */`; dize içindeki `//` korunur."""
    ham = open(yol, encoding="utf-8", errors="replace").read()
    ham = re.sub(r"/\*.*?\*/", "", ham, flags=re.S)
    out = []
    for satir in ham.splitlines():
        temiz, i, dizede = [], 0, False
        while i < len(satir):
            c = satir[i]
            if c == '"' and (i == 0 or satir[i - 1] != "\\"):
                dizede = not dizede
            if not dizede and satir.startswith("//", i):
                break
            temiz.append(c)
            i += 1
        out.append("".join(temiz))
    return "\n".join(out)


def main():
    ihlal = []
    if not os.path.isdir(READER):
        print("🔴 GÖRSEL KADEME 2: Reader dizini YOK — %s" % READER)
        return 1
    swiftler = sorted(f for f in os.listdir(READER) if f.endswith(".swift"))
    kod = {f: kodu(os.path.join(READER, f)) for f in swiftler}
    varlik = kod.get("ReaderPresence.swift", "")
    figur = kod.get("ReaderFigure.swift", "")
    oda = kodu(ODA) if os.path.exists(ODA) else ""

    # Y9 VAKUM — önce: tarayıcı gerçekten yola çıktı mı
    if len(swiftler) < 3:
        ihlal.append("Y9 VAKUM: Reader dizininde %d Swift (≥3 beklenir)" % len(swiftler))
    for tip, govde in (("ReaderFigure", figur), ("ReaderPresence", varlik), ("RitualSigil", kod.get("RitualSigil.swift", ""))):
        if ("struct %s" % tip) not in govde:
            ihlal.append("Y9 VAKUM: `%s` tanımı bulunamadı" % tip)

    # Y1 — davetsiz girmez
    if "var readerPresence: Bool = false" not in oda:
        ihlal.append("Y1 DAVET: `readerPresence` varsayılanı `false` DEĞİL — usta davetsiz giriyor")
    acanlar = set()
    for kok, _, dosyalar in os.walk(KAYNAK):
        for ad in dosyalar:
            if not ad.endswith(".swift"):
                continue
            yol = os.path.join(kok, ad)
            if "readerPresence: true" in kodu(yol):
                acanlar.add(os.path.relpath(yol, KAYNAK))
    fazla = acanlar - SEANS
    eksik = SEANS - acanlar
    for y in sorted(fazla):
        ihlal.append("Y1 DAVET: `%s` ustayı açıyor ama SEANS yüzeyi değil (her yere serpiştirme yasağı)" % y)
    for y in sorted(eksik):
        ihlal.append("Y1 DAVET: seans yüzeyi `%s` ustayı AÇMIYOR — kademe ekranda değil (vakum)" % y)

    # Y2 — sayaçlı yaşam döngüsü
    for parca, mesaj in (
        ("func edin()", "`edin()` yok"),
        ("func birak()", "`birak()` yok"),
        ("kullanan == 0 else { return }", "sayaç sıfır kontrolü yok"),
        ("self.stop()", "sayaç sıfırlanınca `stop()` çağrılmıyor"),
    ):
        if parca not in varlik:
            ihlal.append("Y2 SAYAÇ: %s — bakış motoru ya hiç durmaz ya erken ölür" % mesaj)
    if ".onAppear { gazeMotion.edin() }" not in varlik or ".onDisappear { gazeMotion.birak() }" not in varlik:
        ihlal.append("Y2 SAYAÇ: usta sahnesi `edin()`/`birak()` çiftini bağlamıyor")

    # Y3 — Reduce Motion'da hiç başlamaz
    if "!UIAccessibility.isReduceMotionEnabled else { return }" not in varlik:
        ihlal.append("Y3 REDUCE MOTION: bakış motoru donanımı yine de AÇIYOR — açmamalı, durdurmak yetmez")

    # Y4 — mekaniğe temassız
    if ".allowsHitTesting(false)" not in varlik:
        ihlal.append("Y4 TEMAS: usta katmanı dokunuş alıyor — LFA tap zone DOKUNULMAZDIR")
    if ".accessibilityHidden(true)" not in varlik:
        ihlal.append("Y4 TEMAS: usta katmanı a11y ağacında — dekor ekran okuyucuyu kirletmez")

    # Y5 — saat iki kapıdan durur
    m = re.search(r"let\s+paused\s*=\s*([^\n]+)", varlik)
    if not m:
        ihlal.append("Y5 SAAT: `paused` ifadesi yok — usta boşta çiziyor olabilir")
    else:
        ifade = m.group(1)
        if "ambientOn" not in ifade:
            ihlal.append("Y5 SAAT: `paused` ambientOn okumuyor")
        if "reduceMotion" not in ifade and "isReduceMotionEnabled" not in ifade:
            ihlal.append("Y5 SAAT: `paused` Reduce Motion okumuyor")

    # Y6/Y7/Y8 — sonsuz animasyon · ham hex · kapısız hareket
    ham_hex = re.compile(r'Color\(hex:\s*"')
    kapisiz = re.compile(r"(?:withAnimation|\.animation)\(\s*RDLMotion\.(?!honest|akici)")
    for f, k in kod.items():
        if "repeatForever" in k:
            ihlal.append("Y6 SONSUZ: %s `repeatForever` taşıyor — boşta iş yapan animasyon yasak" % f)
        if ham_hex.search(k):
            ihlal.append("Y7 HAM HEX: %s renk literali taşıyor — mürekkep RDL defterinde doğar" % f)
        for _ in kapisiz.findall(k):
            ihlal.append("Y8 KAPI: %s `RDLMotion.` çağrısı honest(/akici( kapısından geçmiyor" % f)

    if ihlal:
        print("🔴 GÖRSEL KADEME 2: %d ihlal" % len(ihlal))
        for s in ihlal[:20]:
            print("   ✕ %s" % s)
        return 1
    print("✅ GÖRSEL KADEME 2 — %d Swift · usta yalnız %d seans yüzeyinde · bakış sayaçlı ve "
          "Reduce Motion'da hiç başlamaz · hit-test kapalı · saat iki kapıdan durur · "
          "repeatForever 0 · ham hex 0 · kapısız hareket 0"
          % (len(swiftler), len(SEANS)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
