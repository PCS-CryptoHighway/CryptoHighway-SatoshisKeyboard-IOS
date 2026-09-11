#!/usr/bin/env python3
"""
GÖRSEL KADEME 2 — mutasyon sınavı (THE READER, 2026-09-11)
  nöbet: tools/numbers/gorsel_kademe2_guard.py

  MR1 · `readerPresence` varsayılanı `true` yapılır          → Y1 kırmızı
  MR2 · Terminal'in oda ÇAĞRISI ustayı açar (serpiştirme)    → Y1 kırmızı
  MR3 · seans yüzeyi ustayı açmaz (LFA koşusu düşer)         → Y1 kırmızı
  MR4 · sayaç sıfırlanınca `stop()` çağrısı sökülür          → Y2 kırmızı
  MR5 · `birak()` bağı sökülür (motor hiç durmaz)            → Y2 kırmızı
  MR6 · Reduce Motion kontrolü bakış motorundan çıkarılır    → Y3 kırmızı
  MR7 · usta katmanı dokunuş almaya başlar                   → Y4 kırmızı
  MR8 · `paused` ifadesinden ambientOn sökülür               → Y5 kırmızı
  MR9 · Reader'a `repeatForever` eklenir                     → Y6 kırmızı
  MR10 · Reader'a ham hex eklenir                            → Y7 kırmızı
  MR11 · faz animasyonu kapıdan çıkarılır                    → Y8 kırmızı
  KONTROL · yasakları ANAN bir YORUM eklenir                 → yeşil

Yedek DİSKTE (`tools/numbers/.mutasyon-gorsel-kademe2/`) + SHA karşılaştırması:
koşum bitince dört dosya da BİRE BİR geri gelmiş olmalı, yoksa karne geçersizdir.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
VARLIK = IOS / "CryptoHighway/NewComponents/Reader/ReaderPresence.swift"
ODA = IOS / "CryptoHighway/Components/LFAGame/FocusChamberEnvironment.swift"
LFA = IOS / "CryptoHighway/View/Main/Game/LFAPlayView.swift"
TERM = IOS / "CryptoHighway/View/Main/Terminal/NewTerminalView.swift"
NOBET = IOS / "tools/numbers/gorsel_kademe2_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-gorsel-kademe2"
DOSYALAR = [VARLIK, ODA, LFA, TERM]


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    satirlar = (p.stdout + p.stderr).strip().splitlines()
    return p.returncode, (satirlar[1].strip() if len(satirlar) > 1 else (satirlar[0] if satirlar else ""))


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
    print("M0 (temiz)%sexit=%s  %s" % (" " * 42, rc, sat[:78]))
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
        print("%s %-56s exit=%s (beklenen %s)  %s"
              % ("✅" if ok else "🔴", ad, rc, "≠0" if kirmizi else "0", sat[:68]))
        sonuc.append(ok)

    adim("MR1 · usta varsayılan AÇIK olur",
         lambda: degis(ODA, "var readerPresence: Bool = false", "var readerPresence: Bool = true"))
    adim("MR2 · Terminal de ustayı açar (serpiştirme)",
         lambda: degis(TERM, "FocusChamberEnvironment(phase: ChamberPhase(rawValue: heaterFaz) ?? .idle)",
                       "FocusChamberEnvironment(phase: ChamberPhase(rawValue: heaterFaz) ?? .idle, readerPresence: true)"))
    adim("MR3 · LFA koşusu ustayı AÇMAZ",
         lambda: degis(LFA, "                readerPresence: true\n", "                neutralWorld: true\n"))
    adim("MR4 · sayaç sıfırlanınca stop() sökülür",
         lambda: degis(VARLIK, "            self.stop()", "            _ = self"))
    adim("MR5 · birak() bağı sökülür",
         lambda: degis(VARLIK, ".onDisappear { gazeMotion.birak() }", ".onDisappear { }"))
    adim("MR6 · Reduce Motion kontrolü çıkarılır",
         lambda: degis(VARLIK, "        guard manager.isDeviceMotionAvailable,\n"
                               "              !UIAccessibility.isReduceMotionEnabled else { return }",
                       "        guard manager.isDeviceMotionAvailable else { return }"))
    adim("MR7 · usta katmanı dokunuş alır",
         lambda: degis(VARLIK, ".allowsHitTesting(false)", ".allowsHitTesting(true)"))
    adim("MR8 · paused'dan ambientOn sökülür",
         lambda: degis(VARLIK, "!EffectsSettings.ambientOn || reduceMotion", "reduceMotion"))
    adim("MR9 · Reader'a repeatForever eklenir",
         lambda: ekle(VARLIK, "\nextension RitualSigil { static let sonsuz = Animation.linear.repeatForever() }\n"))
    adim("MR10 · Reader'a ham hex eklenir",
         lambda: ekle(VARLIK, '\nextension Color { static let kacakMurekkep = Color(hex: "0F4D3E") }\n'))
    adim("MR11 · faz animasyonu kapıdan çıkarılır",
         lambda: degis(VARLIK, ".animation(RDLMotion.honest(RDLMotion.panel), value: phase)",
                       ".animation(RDLMotion.panel, value: phase)"))
    adim("KONTROL · yasakları ANAN yorum eklenir",
         lambda: ekle(VARLIK, '\n// repeatForever · Color(hex: "0F4D3E") · allowsHitTesting(true) ·\n'
                              "// .animation(RDLMotion.panel — bu satırlar YORUMDUR, kod değil (kontrol).\n"),
         kirmizi=False)

    geri()
    rc, _ = kos()
    ayni = all(sha(p) == ilk[p] for p in DOSYALAR)
    print("\nGERİ → M0 exit=%s · dört dosya bire bir: %s" % (rc, ayni))
    return 0 if all(sonuc) and rc == 0 and ayni else 1


# ⚠ KEŞİF DESENİ TAŞIMAZ: `sys.exit(main())` tek parça yazılırsa `tools/nobetler.sh`
# bu betiği NÖBET sanır ve paralel suitte kaynak ağacını oyar.
# Elle koşum:  python3 tools/numbers/gorsel_kademe2_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
