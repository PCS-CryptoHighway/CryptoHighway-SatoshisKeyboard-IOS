#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — itemterm_perf_guard.py

Kum havuzu: repo ağacının ilgili dosyaları geçici bir kopyaya alınır, nöbet
o kopyada koşturulur; GERÇEK AĞACA DOKUNULMAZ. Her mutasyon kendi yasasını
kırmalı (çıkış 1 + yasa kodu çıktıda).

⚠ Bu dosya nöbet DEĞİLDİR (kuyruk `_kod = main()`).
"""
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("itemterm_perf_guard.py")
DOSYALAR = [
    "CryptoHighway/Components/LFAGame/FocusChamberEnvironment.swift",
    "CryptoHighway/NewComponents/Pulse/LivingGlassLayer.swift",
    "CryptoHighway/NewComponents/Pulse/LivingGlassMetalView.swift",
    "CryptoHighway/NewComponents/Pulse/LivingGlass.metal",
    "CryptoHighway/NewComponents/Terminal/TimerProgressView.swift",
]
CH, GL, MV, MT, TP = DOSYALAR

MUTASYONLAR = [
    ("M1 amblem SwiftUI saatine döner (TimelineView)", "Y1", CH,
     "        ChwWarpEmblemKoprusu(\n",
     "        TimelineView(.animation) { _ in EmptyView() }\n        ChwWarpEmblemKoprusu(\n"),
    ("M2 halka dönüşü CA'dan sökülür", "Y1", CH,
     'CABasicAnimation(keyPath: "transform.rotation.z")',
     'CABasicAnimation(keyPath: "opacity")'),
    ("M3 zemin RenderBox yoluna döner", "Y2", GL,
     "        LivingGlassMetalBridge(\n",
     "        Rectangle().fill(ShaderLibrary.livingGlass(.boundingRect))\n        LivingGlassMetalBridge(\n"),
    ("M4 köprü gövdeden düşer", "Y2", GL,
     "LivingGlassMetalBridge(", "LivingGlassEskiKopru("),
    ("M5 shader imzası değişir", "Y3", MT,
     "float time, float energy, float breath,", "float time, float energy,"),
    ("M6 fragment kendi shader'ını yazar", "Y3", MT,
     "    return livingGlass(in.position.xy, u.bounds, u.time, u.energy, u.breath,\n                       half4(u.tint), half4(u.tint2));",
     "    return half4(0.0);"),
    ("M7 zemin tavanı 60'a çıkar", "Y4", MV,
     "maxFPS > 0 ? min(30, maxFPS) : 30", "maxFPS > 0 ? min(60, maxFPS) : 60"),
    ("M8 duraklama tek kare mekanizması düşer (HEPSİ)", "Y4", MV,
     "staticFrameDrawn", "staticFrameCikti"),
    ("M9 ana thread GPU'yu bekler", "Y4", MV,
     "        cb.commit()\n", "        cb.commit()\n        cb.waitUntilCompleted()\n"),
    ("M10 arka planda saat durmaz", "Y4", MV,
     "UIApplication.didEnterBackgroundNotification", "UIApplication.willResignActiveNotification"),
    ("M11 dönüş hızı değişir", "Y5", CH,
     "spinSpeed: Double = 82", "spinSpeed: Double = 60"),
    ("M12 momentum kick'i değişir", "Y5", CH,
     "cur + 0.42", "cur + 0.5"),
    ("M13 global tap sinyali kopar", "Y6", CH,
     "forName: .chwRingFlip,", "forName: .chwRingFlipEski,"),
    ("M14 zemin Frame Rate Limit'i yok sayar", "Y6", MV,
     "preferredFrameRateRange", "preferredFrameRateAraligi"),
    ("M15 geri sayım halkası SwiftUI saatine döner", "Y7", TP,
     "        TimerProgressKoprusu(\n",
     "        TimelineView(.animation) { _ in EmptyView() }\n        TimerProgressKoprusu(\n"),
    ("M16 halka eğrisi doğrusal olmaktan çıkar", "Y7", TP,
     "CAMediaTimingFunction(name: .linear)", "CAMediaTimingFunction(name: .easeOut)"),
    ("M17 iz opaklığı değişir", "Y7", TP,
     "withAlphaComponent(0.2 *", "withAlphaComponent(0.3 *"),
]


def kum_havuzu(kok: Path):
    """Nöbetin beklediği göreli yerleşimi geçici kökte kurar."""
    for d in DOSYALAR:
        hedef = kok / d
        hedef.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / d, hedef)
    nobet = kok / "tools" / "perf" / NOBET.name
    nobet.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(NOBET, nobet)
    return nobet


def kos(nobet: Path, kok: Path):
    r = subprocess.run([sys.executable, str(nobet)], capture_output=True, text=True, cwd=kok)
    return r.returncode, r.stdout + r.stderr


def main():
    gercek_once = {d: (KOK / d).read_bytes() for d in DOSYALAR}
    with tempfile.TemporaryDirectory(prefix="itemterm-perf-mut-") as tmp:
        kok = Path(tmp)
        nobet = kum_havuzu(kok)
        rc, cikti = kos(nobet, kok)
        if rc != 0:
            print("🔴 KONTROL: nöbet mutasyonsuz kopyada yeşil değil —\n" + cikti)
            return 1
        gecen = 0
        for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
            p = kok / dosya
            metin = p.read_text(encoding="utf-8")
            if eski not in metin:
                print("🔴 %s: bozulacak metin kaynakta YOK — sınav bayat." % ad)
                continue
            adet = 0 if "(HEPSİ)" in ad else 1   # 0 = bütün geçişler
            p.write_text(metin.replace(eski, yeni) if adet == 0 else metin.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos(nobet, kok)
            p.write_text(metin, encoding="utf-8")
            if rc == 1 and (yasa + " ") in cikti:
                gecen += 1
                print("✅ %s → KIRMIZI (%s)" % (ad, yasa))
            else:
                print("🔴 %s → nöbet %s yasasını YAKALAMADI (rc=%d)\n%s" % (ad, yasa, rc, cikti))
        # Vakum: dosya yoksa kırmızı.
        (kok / MV).unlink()
        rc, cikti = kos(nobet, kok)
        vakum = rc == 1 and "Y0" in cikti
        print("%s V1 dosya yok → %s" % ("✅" if vakum else "🔴", "KIRMIZI (Y0)" if vakum else "yeşil kaldı"))
        shutil.copy2(KOK / MV, kok / MV)
        rc, _ = kos(nobet, kok)
    gercek_sonra = {d: (KOK / d).read_bytes() for d in DOSYALAR}
    dokunulmadi = gercek_once == gercek_sonra
    print("── %d/%d mutasyon kırmızı · vakum %s · geri yüklemede nöbet %s · gerçek ağaç %s"
          % (gecen, len(MUTASYONLAR), "✅" if vakum else "🔴",
             "YEŞİL" if rc == 0 else "KIRMIZI", "dokunulmadı ✅" if dokunulmadi else "DEĞİŞTİ 🔴"))
    return 0 if gecen == len(MUTASYONLAR) and vakum and rc == 0 and dokunulmadi else 1


_kod = main()
sys.exit(_kod)
