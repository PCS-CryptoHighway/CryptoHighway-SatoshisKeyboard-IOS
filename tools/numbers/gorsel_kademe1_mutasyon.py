#!/usr/bin/env python3
"""
GÖRSEL KADEME 1 — mutasyon sınavı (iniş 2026-09-11)
  nöbet: tools/numbers/gorsel_kademe1_guard.py

  MG1 · `paused` ifadesinden ambientOn sökülür            → Y1 kırmızı
  MG2 · `paused` ifadesinden Reduce Motion sökülür        → Y1 kırmızı
  MG3 · Pulse'a bir `repeatForever` eklenir               → Y2 kırmızı
  MG4 · kıvılcım saati `paused: false` sabitlenir         → Y3 kırmızı
  MG5 · değer kartına ham süreli withAnimation eklenir    → Y4 kırmızı
  MG6 · PulseKit'e ham hex literali eklenir               → Y5 kırmızı
  MG7 · glow ataması kapısız bırakılır (KOD, yorum değil)  → Y6 kırmızı
  MG8 · UYANIŞ perdesinin kaçış eylemi sökülür            → Y7 kırmızı
  MG9 · SparkCanvas mount'u sökülür (ekranda yok)         → Y8 kırmızı
  KONTROL · yasak metinleri ANAN bir YORUM eklenir        → yeşil

Yedek DİSKTE (`tools/numbers/.mutasyon-gorsel-kademe1/`) + SHA karşılaştırması:
koşum bitince üç dosya da BİRE BİR geri gelmiş olmalı, yoksa karne geçersizdir.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
CAM = IOS / "CryptoHighway/NewComponents/Pulse/LivingGlassLayer.swift"
KIT = IOS / "CryptoHighway/NewComponents/Pulse/PulseKit.swift"
KART = IOS / "CryptoHighway/NewComponents/Terminal/TerminalValueCard.swift"
NOBET = IOS / "tools/numbers/gorsel_kademe1_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-gorsel-kademe1"
DOSYALAR = [CAM, KIT, KART]


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    ciktı = (p.stdout + p.stderr).strip().splitlines()
    return p.returncode, (ciktı[1].strip() if len(ciktı) > 1 else (ciktı[0] if ciktı else ""))


def degis(p, eski, yeni):
    s = p.read_text(encoding="utf-8")
    assert s.count(eski) >= 1, "çıpa yok: %r" % eski[:70]
    p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


def ekle(p, metin):
    p.write_text(p.read_text(encoding="utf-8") + metin, encoding="utf-8")


def main():
    YEDEK.mkdir(parents=True, exist_ok=True)
    orj = {}
    for p in DOSYALAR:
        o = YEDEK / (p.name + ".orijinal")
        shutil.copyfile(p, o)
        orj[p] = o
    ilk = {p: sha(p) for p in DOSYALAR}

    rc, sat = kos()
    print("M0 (temiz)%sexit=%s  %s" % (" " * 40, rc, sat[:80]))
    if rc != 0:
        for p in DOSYALAR:
            shutil.copyfile(orj[p], p)
        print("🔴 M0 yeşil değil — mutasyon koşulmaz.")
        return 1

    sonuc = []

    def geri():
        for p in DOSYALAR:
            shutil.copyfile(orj[p], p)

    def adim(ad, uygula, kirmizi=True):
        geri()
        uygula()
        rc, sat = kos()
        geri()
        ok = (rc != 0) == kirmizi
        print("%s %-54s exit=%s (beklenen %s)  %s"
              % ("✅" if ok else "🔴", ad, rc, "≠0" if kirmizi else "0", sat[:72]))
        sonuc.append(ok)

    adim("MG1 · paused'dan ambientOn sökülür",
         lambda: degis(CAM, "let paused = !ambientOn || reduceMotion", "let paused = reduceMotion"))
    adim("MG2 · paused'dan Reduce Motion sökülür",
         lambda: degis(CAM, "let paused = !ambientOn || reduceMotion", "let paused = !ambientOn"))
    adim("MG3 · Pulse'a repeatForever eklenir",
         lambda: ekle(KIT, "\nextension SparkField { static let sonsuz = Animation.linear.repeatForever() }\n"))
    adim("MG4 · kıvılcım saati sabitlenir",
         lambda: degis(KIT, "paused: !field.isActive", "paused: false"))
    adim("MG5 · değer kartına ham süre eklenir",
         lambda: degis(KART, "    private func pulse(from old: String, to new: String) {",
                       "    private func pulse(from old: String, to new: String) {\n"
                       "        withAnimation(.easeOut(duration: 0.3)) { pulseScale = 1.0 }"))
    adim("MG6 · PulseKit'e ham hex eklenir",
         lambda: ekle(KIT, '\nextension Color { static let kacakKoz = Color(hex: "FF0000") }\n'))
    adim("MG7 · glow ataması kapısız bırakılır",
         lambda: degis(KART, "pulseGlow = EffectsSettings.glowOn\n", "pulseGlow = true\n"))
    adim("MG8 · perdenin kaçış eylemi sökülür",
         lambda: degis(CAM, "            .accessibilityAction(.escape) { finish(skipped: true) }\n", ""))
    adim("MG9 · SparkCanvas mount'u sökülür",
         lambda: degis(KART, ".overlay(SparkCanvas(field: sparks))", ".overlay(EmptyView())"))
    adim("KONTROL · yasakları ANAN yorum eklenir",
         lambda: ekle(KIT, '\n// repeatForever · Color(hex: "FF0000") · paused: false · withAnimation(.easeOut(duration:\n'
                           "// — bu satır bir YORUMDUR, kod değil (yorum kodu taklit eder; kontrol).\n"),
         kirmizi=False)

    geri()
    rc, _ = kos()
    ayni = all(sha(p) == ilk[p] for p in DOSYALAR)
    print("\nGERİ → M0 exit=%s · üç dosya bire bir: %s" % (rc, ayni))
    return 0 if all(sonuc) and rc == 0 and ayni else 1


# ⚠ KEŞİF DESENİ TAŞIMAZ: `sys.exit(main())` tek parça yazılırsa `tools/nobetler.sh`
# bu betiği NÖBET sanır ve paralel suitte kaynak ağacını oyar (emsal:
# odul_seridi_mutasyon.py · hitch_adresi_mutasyon.py · durus_hafizasi_mutasyon.py).
# Elle koşum:  python3 tools/numbers/gorsel_kademe1_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
