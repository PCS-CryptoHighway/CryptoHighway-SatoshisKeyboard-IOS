#!/usr/bin/env python3
"""
HAPTİK AYARI NÖBETİ — oyuncunun kapattığı titreşim HİÇBİR yerde çalmaz (14.1, 2026-09-10)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Ayarlar'daki titreşim anahtarı `SFXManager.shared.hapticEnabled`de yaşıyor ve
üç yardımcı onu KAPIYOR (`hapticFeedback()` · `SFXManager.haptic(_:)` ·
`HapticManager.fire(_:)`). Ama ölçüldü (2026-09-10): 9 dosya jeneratörü
DOĞRUDAN kuruyordu, 21 çağrı yeri ayarı hiç okumuyordu — 14'ü LFA tap
bölgesinde (`LFAButton` 9 · `OnegetsuOverlay` 3 · `LFAPlayView` 2), 7'si
`TerminalNumpad` · `NewActionButton` · `ForgeAnimationOverlay` · `LinearDotsSlider`.
Oyuncu "titreşim kapalı" der, oyunun kalbi yine titrerdi. Hat-2 ajanı bu kalemi
"3/3 bitti" yazmıştı; ağaçta karşılığı yoktu.

═══ YASALAR (rol, ad değil) ═════════════════════════════════════════════════
  Y1  Yardımcı dosyaların DIŞINDA her `.impactOccurred(` / `.selectionChanged()` /
      `.notificationOccurred(` çağrısı AYNI satırda ya da önceki 3 KOD satırında
      `hapticEnabled` kapısını taşır (`if`, `guard`, `,` koşulu). Kapısız çağrı
      sayısı MANDALDIR: taban `haptik_ayari_taban.txt`, yalnız DÜŞER.
  Y2  DEDEKTÖR SINAVI: üç yardımcı hâlâ `hapticEnabled` ile kapıyor — biri
      kapıyı düşürürse bu nöbet, Y1'in "yardımcı muaf" varsayımıyla kör kalırdı.
  Y3  VAKUM: toplam çağrı yeri < 10 ya da yardımcı dosyalardan biri yoksa ölçüm YOK.
Yorumlar sökülerek ölçülür (yorum kodu taklit eder).

Mutasyon kanıtı: tools/numbers/haptik_ayari_mutasyon.py (elle koşum).
"""
import os
import re
import sys

IOS = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KAYNAK = os.path.join(IOS, "CryptoHighway")
TABAN = os.path.join(os.path.dirname(os.path.abspath(__file__)), "haptik_ayari_taban.txt")
YARDIMCI = {
    "Service/SFXManager.swift": r"func haptic\(_ event: HapticEvent\)[\s\S]{0,80}guard hapticEnabled",
    "Utils/HapticManager.swift": r"static func fire\([\s\S]{0,120}hapticEnabled",
    "Utils/ScaleButtonStyle.swift": r"func hapticFeedback\([\s\S]{0,120}hapticEnabled",
}
CAGRI = re.compile(r"\.(impactOccurred\(|selectionChanged\(\)|notificationOccurred\()")
KAPI = "hapticEnabled"


def yorumsuz(s):
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


# Mandal/taban yazımı yalnız `--yaz` ile; `--ilk-olcum` yalnız olmayan tabanı kurar — süit salt-okur (tools/ortak/yazim_kapisi.py, 2026-11-01).
import os as _os, sys as _sys  # noqa: E401,E402
_sys.path.insert(0, _os.path.join(_os.path.dirname(_os.path.abspath(__file__)), "..", "ortak"))
import yazim_kapisi  # noqa: E402
yazim_kapisi.kur()


def main() -> int:
    ihlal, kapisiz, toplam = [], [], 0
    # Y2/Y3 · yardımcılar
    for rel, desen in YARDIMCI.items():
        p = os.path.join(KAYNAK, rel)
        if not os.path.isfile(p):
            print("🔴 VAKUM: yardımcı yok — %s" % rel)
            return 1
        if not re.search(desen, yorumsuz(open(p, encoding="utf-8").read())):
            ihlal.append("Y2 yardımcı kapıyı DÜŞÜRMÜŞ: %s (`hapticEnabled` kapısı bulunamadı)" % rel)
    # Y1 · doğrudan çağrılar
    for kok, _, dosyalar in os.walk(KAYNAK):
        for f in sorted(dosyalar):
            if not f.endswith(".swift"):
                continue
            p = os.path.join(kok, f)
            rel = os.path.relpath(p, KAYNAK)
            if rel in YARDIMCI:
                continue
            satirlar = yorumsuz(open(p, encoding="utf-8").read()).split("\n")
            for i, l in enumerate(satirlar):
                if not CAGRI.search(l):
                    continue
                toplam += 1
                pencere = [l] + [s for s in satirlar[max(0, i - 3):i] if s.strip()][-3:]
                if not any(KAPI in s for s in pencere):
                    kapisiz.append("%s:%d" % (rel, i + 1))
    if toplam < 10:
        print("🔴 VAKUM: yalnız %d doğrudan çağrı bulundu (≥10 bekleniyor) — ölçüm yok" % toplam)
        return 1
    # mandal
    taban = None
    if os.path.isfile(TABAN):
        for l in open(TABAN, encoding="utf-8"):
            l = l.strip()
            if l and not l.startswith("#"):
                taban = int(l.split()[0]); break
    if taban is None:
        # DENETIM-M1B #41 (M1-E · E-0): taban yoksa YEŞİL DÖNMEZ. Dosya kaybolursa
        # nöbet kendi tabanını yazıp "temiz" diyordu — ölçülemeyen şey geçmiş sayılmaz.
        # İlk ölçüm yalnız açık bayrakla yazılır.
        if "--ilk-olcum" not in sys.argv:
            print("🔴 VAKUM: taban dosyası yok — 'taban yok' yeşil sayılmaz. "
                  "İlk ölçüm yalnız açık bayrakla: python3 tools/numbers/haptik_ayari_guard.py --ilk-olcum")
            return 1
        open(TABAN, "w", encoding="utf-8").write(
            "# HAPTİK AYARI MANDALI — kapısız doğrudan titreşim çağrısı sayısı. İlk ölçüm 2026-09-10.\n"
            "# Yalnız DÜŞER; düşünce aynı commit'te buraya işlenir.\n%d\n" % len(kapisiz))
        print("ⓘ taban yazıldı: %d kapısız çağrı (ilk ölçüm)" % len(kapisiz))
        taban = len(kapisiz)
    if len(kapisiz) > taban:
        ihlal.append("Y1 KAPISIZ TİTREŞİM ÇAĞRISI ARTTI: %d > taban %d" % (len(kapisiz), taban))
        for k in kapisiz[-10:]:
            ihlal.append("   ↳ %s" % k)
    elif len(kapisiz) < taban:
        open(TABAN, "w", encoding="utf-8").write(
            "# HAPTİK AYARI MANDALI — kapısız doğrudan titreşim çağrısı sayısı.\n"
            "# Yalnız DÜŞER; düşünce aynı commit'te buraya işlenir.\n%d\n" % len(kapisiz))
        print("✅ TABAN DÜŞÜRÜLDÜ: %d → %d [haptik_ayari_taban.txt kilitlendi]" % (taban, len(kapisiz)))
    if ihlal:
        print("🔴 HAPTİK AYARI: %d ihlal" % len(ihlal))
        for s in ihlal:
            print("   ✕ %s" % s)
        return 1
    print("✅ HAPTİK AYARI — %d doğrudan çağrı · %d kapısız (taban %d) · 3 yardımcı kapıyor"
          % (toplam, len(kapisiz), taban))
    return 0


sys.exit(main())
