#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — lg_isitma_guard.py (Blok 355 · Ö2-a)

Kum havuzu: ilgili dosyalar geçici bir kopyaya alınır, nöbet o kopyada
koşturulur; GERÇEK AĞACA DOKUNULMAZ. Her mutasyon kendi yasasını kırmalı
(çıkış 1 + yasa kodu çıktıda). Kontrol mutasyonları yeşil kalmalı.

⚠ Bu dosya nöbet DEĞİLDİR (kuyruk `_kod = main()`).
"""
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("lg_isitma_guard.py")
K = "CryptoHighway/"
DOSYALAR = [
    K + "NewComponents/Pulse/LivingGlassMetalView.swift",
    K + "Coordinators/AppCoordinator.swift",
    "scripts/kaydirma-olc.sh",
    "scripts/sistem-izi-oku.py",
]
MV, AC, OLC, OKU = DOSYALAR

INIT_YENI = (
    "        let paylasilan = LivingGlassPipeline.shared\n"
    "        device = paylasilan.device\n"
    "        queue = device?.makeCommandQueue()\n"
    "        pipeline = paylasilan.pipelineState()\n")

# (ad, beklenen yasa ya da None=kontrol yeşil, dosya, eski, yeni)
MUTASYONLAR = [
    ("M1 çizici init'i kendi pipeline'ını senkron derler (eski kusur)", "Y1", MV,
     INIT_YENI,
     "        let paylasilan = LivingGlassPipeline.shared\n"
     "        device = paylasilan.device\n"
     "        queue = device?.makeCommandQueue()\n"
     "        let d = MTLRenderPipelineDescriptor()\n"
     "        pipeline = try? device?.makeRenderPipelineState(descriptor: d)\n"),
    ("M2 çizici init'i tekili bırakır (pipeline nil, eksiltme)", "Y1", MV,
     INIT_YENI,
     "        device = MTLCreateSystemDefaultDevice()\n"
     "        queue = device?.makeCommandQueue()\n"
     "        pipeline = nil\n"),
    ("M3 çizici library'yi kendisi açar", "Y1", MV,
     INIT_YENI,
     INIT_YENI + "        _ = device?.makeDefaultLibrary()\n"),
    ("M4 hazır pipeline yok sayılır (her çağrıda derleme)", "Y2", MV,
     "        if let s = state {\n            #if DEBUG\n            Self.gunluk.notice(\"pipeline HAZIR · main=\\(Thread.isMainThread) · derleme \\(self.derlemeSayisi)\")\n            #endif\n            return s\n        }\n        state = derle()\n",
     "        state = derle()\n"),
    ("M5 kilit düşer (iki thread iki derleme)", "Y2", MV,
     "        lock.lock(); defer { lock.unlock() }\n        if let s = state {\n",
     "        if let s = state {\n"),
    ("M6 tekil init'i açılır (ikinci örnek)", "Y2", MV,
     "    private init() {}\n", "    init() {}\n"),
    ("M7 ısıtma ana kuyruğa döner", "Y3", MV,
     "        DispatchQueue.global(qos: .utility).async { [self] in\n            _ = pipelineState()\n        }\n",
     "        DispatchQueue.main.async { [self] in\n            _ = pipelineState()\n        }\n"),
    ("M8 ısıtma senkron (çağıranı bekletir)", "Y3", MV,
     "        DispatchQueue.global(qos: .utility).async { [self] in\n            _ = pipelineState()\n        }\n",
     "        _ = pipelineState()\n"),
    ("M9 çağrı noktası silinir (ısıtma hiç koşmaz)", "Y4", AC,
     "        LivingGlassPipeline.shared.isit()\n", ""),
    ("M10 ikinci çağrı noktası (startMainFlow)", "Y4", AC,
     "        isShowingAuthFlow = false\n        SKSunumKapisi.ortak.yokla()",
     "        isShowingAuthFlow = false\n        LivingGlassPipeline.shared.isit()\n        SKSunumKapisi.ortak.yokla()"),
    ("M11 handleDataFinished veri bayrağını bırakır (davranış)", "Y4", AC,
     "        isDataFetchFinished = true\n        // Blok 355", "        // Blok 355"),
    ("M12 piksel biçimi değişir", "Y5", MV,
     "        d.colorAttachments[0].pixelFormat = .bgra8Unorm\n",
     "        d.colorAttachments[0].pixelFormat = .rgba8Unorm\n"),
    ("M13 blending açılır", "Y5", MV,
     "        d.colorAttachments[0].isBlendingEnabled = false\n",
     "        d.colorAttachments[0].isBlendingEnabled = true\n"),
    ("M14 fragment adı değişir", "Y5", MV,
     '              let ff = lib.makeFunction(name: "lg_fragment"),\n',
     '              let ff = lib.makeFunction(name: "lg_fragment2"),\n'),
    ("M20 stitchable bağlaması düşer (10-02 kusuru geri gelir)", "Y5", MV,
     "        d.fragmentLinkedFunctions = bag\n", ""),
    ("M15 ısıtma gösterge çizer", "Y6", MV,
     "        DispatchQueue.global(qos: .utility).async { [self] in\n            _ = pipelineState()\n        }\n",
     "        let gosterge = ProgressView()\n        _ = gosterge\n"
     "        DispatchQueue.global(qos: .utility).async { [self] in\n            _ = pipelineState()\n        }\n"),
    ("M16 köprü görünümü farklı kurar", "Y6", MV,
     "        let v = LivingGlassMetalView(frame: .zero)\n        v.renderScale = CGFloat(renderScale)\n        v.apply(params)\n",
     "        let v = LivingGlassMetalView(frame: CGRect(x: 0, y: 0, width: 1, height: 1))\n        v.renderScale = CGFloat(renderScale)\n        v.apply(params)\n"),
    ("M17 DEBUG sayaç düşer", "Y7", MV,
     "        #if DEBUG\n        derlemeSayisi += 1\n        #endif\n", ""),
    ("M18 ölçüm betiği syscall izini bırakır", "Y8", OLC,
     "--instrument 'System Call Trace'", "--instrument 'Points of Interest'"),
    ("M19 okuyucu thread durumunu bırakır", "Y8", OKU,
     "def thread_durumlari(", "def thread_durumlari_yok("),
    ("C1 yorumda makeRenderPipelineState çizici init'inde anılır (maske)", None, MV,
     INIT_YENI,
     "        // eski: pipeline = try? dev.makeRenderPipelineState(descriptor: d) — artık tekilde\n" + INIT_YENI),
    ("C2 ısıtma kuyruğu QoS değişir (kural dışı)", None, MV,
     "DispatchQueue.global(qos: .utility).async { [self] in",
     "DispatchQueue.global(qos: .userInitiated).async { [self] in"),
]


def kum_havuzu(kok: Path):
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
    beklenen = sum(1 for m in MUTASYONLAR if m[1] is not None)
    with tempfile.TemporaryDirectory(prefix="lg-isitma-mut-") as tmp:
        kok = Path(tmp)
        nobet = kum_havuzu(kok)
        rc, cikti = kos(nobet, kok)
        if rc != 0:
            print("🔴 KONTROL: nöbet mutasyonsuz kopyada yeşil değil —\n" + cikti)
            return 1
        gecen = kontrol = 0
        for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
            p = kok / dosya
            metin = p.read_text(encoding="utf-8")
            if metin.count(eski) != 1:
                print("🔴 %s: bozulacak metin kaynakta %d kez — sınav bayat." % (ad, metin.count(eski)))
                continue
            p.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos(nobet, kok)
            p.write_text(metin, encoding="utf-8")
            if yasa is None:
                if rc == 0:
                    kontrol += 1
                    print("✅ %s → YEŞİL kaldı" % ad)
                else:
                    print("🔴 %s → kontrol KIRMIZI oldu (rc=%d)\n%s" % (ad, rc, cikti))
            elif rc == 1 and (yasa + " ") in cikti:
                gecen += 1
                print("✅ %s → KIRMIZI (%s)" % (ad, yasa))
            else:
                print("🔴 %s → nöbet %s yasasını YAKALAMADI (rc=%d)\n%s" % (ad, yasa, rc, cikti))
        (kok / MV).unlink()
        rc, cikti = kos(nobet, kok)
        vakum = rc == 1 and "Y0" in cikti
        print("%s V1 dosya yok → %s" % ("✅" if vakum else "🔴", "KIRMIZI (Y0)" if vakum else "yeşil kaldı"))
        shutil.copy2(KOK / MV, kok / MV)
        rc, _ = kos(nobet, kok)
    gercek_sonra = {d: (KOK / d).read_bytes() for d in DOSYALAR}
    dokunulmadi = gercek_once == gercek_sonra
    kontrol_n = sum(1 for m in MUTASYONLAR if m[1] is None)
    print("── %d/%d mutasyon kırmızı · kontrol %d/%d yeşil · vakum %s · geri yüklemede nöbet %s · gerçek ağaç %s"
          % (gecen, beklenen, kontrol, kontrol_n, "✅" if vakum else "🔴",
             "YEŞİL" if rc == 0 else "KIRMIZI", "dokunulmadı ✅" if dokunulmadi else "DEĞİŞTİ 🔴"))
    return 0 if gecen == beklenen and kontrol == kontrol_n and vakum and rc == 0 and dokunulmadi else 1


_kod = main()
sys.exit(_kod)
