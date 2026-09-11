#!/usr/bin/env python3
"""
GÖRSEL KADEME 1 NÖBETİ — PULSE katmanının kendi yasaları (iniş 2026-09-11).

Kademe 1 stüdyodan canlıya indi: LIVING GLASS zemini (LFA nötr odası),
UYANIŞ töreni (Terminal açılışı) ve SAYININ CANLANMASI (Terminal değer
kartı: ısı/buz + kıvılcım + parmak tıkı). Kural kitabı tek cümle:
**hareket bedavaya gelmez ve BOŞTA SIFIR İŞ yapar.**

  Y1  LIVING GLASS saati Reduce Motion'da ve ambient kapalıyken DURUR
      (`paused:` ifadesi hem `ambientOn` hem `isReduceMotionEnabled` okur).
  Y2  Pulse katmanında `repeatForever` YOK — tek atış ya da duran saat.
  Y3  Kıvılcım saati parçacık yokken DURUR (`paused: !field.isActive`).
  Y4  Ham süre YOK: `withAnimation(.easeOut(duration:` gibi çağrılar yerine
      RDLMotion sözlüğü (rdl_benimseme kanonu Pulse'ta da geçerli).
  Y5  Ham hex YOK — renk RDL defterinden (`Color.pulseEmber` vb.).
  Y6  Işıma ve flaş EffectsSettings kapısından geçer (`glowOn`/`flashesOn`);
      oyuncunun kapattığı efekt Pulse'ta da kapalıdır.
  Y7  UYANIŞ perdesi kör oyuncuya sessiz değil: etiket + kaçış eylemi.
  Y8  VAKUM: Pulse dizini ≥2 Swift + 1 .metal taşımalı ve değer kartı
      kıvılcım alanını mount etmeli — yoksa tarayıcı yola çıkmamıştır
      ve bu nöbetin yeşili BOŞLUĞUN yeşilidir.

Yorumlar sökülerek ölçülür (yorum kodu taklit eder — 2026-09-11 dersi).
"""
import os
import re
import sys

IOS = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PULSE = os.path.join(IOS, "CryptoHighway/NewComponents/Pulse")
KART = os.path.join(IOS, "CryptoHighway/NewComponents/Terminal/TerminalValueCard.swift")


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
    if not os.path.isdir(PULSE):
        print("🔴 GÖRSEL KADEME 1: Pulse dizini YOK — %s" % PULSE)
        return 1
    swiftler = sorted(f for f in os.listdir(PULSE) if f.endswith(".swift"))
    metaller = sorted(f for f in os.listdir(PULSE) if f.endswith(".metal"))
    kod = {f: kodu(os.path.join(PULSE, f)) for f in swiftler}
    hepsi = "\n".join(kod.values())
    kart = kodu(KART) if os.path.exists(KART) else ""

    # Y8 VAKUM — önce: tarayıcı gerçekten yola çıktı mı
    if len(swiftler) < 2 or len(metaller) < 1:
        ihlal.append("Y8 VAKUM: Pulse'ta %d Swift + %d metal (≥2 + ≥1 beklenir)"
                     % (len(swiftler), len(metaller)))
    if "SparkCanvas(field:" not in kart:
        ihlal.append("Y8 VAKUM: TerminalValueCard kıvılcım alanını mount ETMİYOR — kademe 1 ekranda değil")

    # Y1 — zemin saati iki kapıdan da duruyor mu
    cam = kod.get("LivingGlassLayer.swift", "")
    m = re.search(r"let\s+paused\s*=\s*([^\n]+)", cam)
    if not m:
        ihlal.append("Y1 LIVING GLASS: `paused` ifadesi bulunamadı — saat koşulsuz akıyor olabilir")
    else:
        ifade = m.group(1)
        if "ambientOn" not in ifade:
            ihlal.append("Y1 LIVING GLASS: `paused` ambientOn okumuyor — kapatılan ambiyans yine de çiziyor")
        if "reduceMotion" not in ifade and "isReduceMotionEnabled" not in ifade:
            ihlal.append("Y1 LIVING GLASS: `paused` Reduce Motion okumuyor — hareket duyarlılığı yok sayılıyor")
    if "paused: paused" not in cam:
        ihlal.append("Y1 LIVING GLASS: TimelineView `paused:` bağlanmamış")

    # Y2 — sonsuz animasyon yasağı
    for f, k in kod.items():
        if "repeatForever" in k:
            ihlal.append("Y2 SONSUZ: %s `repeatForever` taşıyor — boşta iş yapan animasyon yasak" % f)

    # Y3 — kıvılcım saati boşta duruyor mu
    kit = kod.get("PulseKit.swift", "")
    if "paused: !field.isActive" not in kit:
        ihlal.append("Y3 KIVILCIM: TimelineView `paused: !field.isActive` taşımıyor — parçacık yokken saat akıyor")

    # Y4 — ham süre yasağı (RDL sözlüğü dışında)
    ham_sure = re.compile(r"withAnimation\(\s*\.(easeInOut|easeOut|easeIn|linear|spring)\(")
    for f, k in list(kod.items()) + [("TerminalValueCard.swift", kart)]:
        for hit in ham_sure.findall(k):
            ihlal.append("Y4 HAM SÜRE: %s `withAnimation(.%s(` — hareket RDLMotion sözlüğünden gelir" % (f, hit))

    # Y5 — ham hex yasağı
    hexdesen = re.compile(r'Color\(hex:\s*"')
    for f, k in list(kod.items()) + [("TerminalValueCard.swift", kart)]:
        if hexdesen.search(k):
            ihlal.append("Y5 HAM HEX: %s renk literali taşıyor — jeton RDL renk defterinde doğar" % f)

    # Y6 — efekt ayarı kapısı
    # Varlık sorgusu KÖRDÜR: kapı dosyada "geçiyor" olabilir ama ışımayı
    # beslemiyor olabilir. Yasa ATAMANIN KENDİSİNE çapalanır.
    if "pulseGlow = EffectsSettings.glowOn" not in kart:
        ihlal.append("Y6 KAPI: `pulseGlow` ataması glowOn kapısıyla BAŞLAMIYOR — kapatılan ışıma yine de yanar")
    if "guard EffectsSettings.flashesOn else" not in kit:
        ihlal.append("Y6 KAPI: kıvılcım üretimi `guard EffectsSettings.flashesOn else` ile korunmuyor")

    # Y7 — UYANIŞ perdesi kör oyuncuya konuşuyor mu
    if "AwakeningOverlay" in cam:
        if ".accessibilityLabel(" not in cam:
            ihlal.append("Y7 SESSİZ PERDE: UYANIŞ töreninde a11y etiketi yok")
        if ".accessibilityAction(.escape" not in cam:
            ihlal.append("Y7 SESSİZ PERDE: UYANIŞ töreninde VoiceOver kaçışı yok (dokunmanın ikizi)")

    if ihlal:
        print("🔴 GÖRSEL KADEME 1: %d ihlal" % len(ihlal))
        for s in ihlal[:20]:
            print("   ✕ %s" % s)
        return 1
    print("✅ GÖRSEL KADEME 1 — %d Swift + %d metal · zemin RM'de durur · kıvılcım boşta durur "
          "· repeatForever 0 · ham süre 0 · ham hex 0 · efekt kapıları bağlı · perde konuşur"
          % (len(swiftler), len(metaller)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
