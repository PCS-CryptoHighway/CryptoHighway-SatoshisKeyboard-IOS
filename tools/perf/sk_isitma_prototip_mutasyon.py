#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_isitma_prototip_guard.py (Blok 356 · K2 · Ö2-b ölçüm prototipi)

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
NOBET = Path(__file__).with_name("sk_isitma_prototip_guard.py")
K = "CryptoHighway/"
DOSYALAR = [
    K + "SK/Kabuk/SKIsitmaPrototipi.swift",
    K + "Coordinators/AppCoordinator.swift",
    K + "Service/Core/APIClient.swift",
    K + "SK/Kabuk/SKKokKatmani.swift",
    K + "Service/FunnelTelemetry.swift",
    K + "ViewModel/Notifications/NotificationsDevicesViewModel.swift",
    "CryptoHighway.xcodeproj/project.pbxproj",
]
PR, AC, API, KK, FT, ND, PBX = DOSYALAR
KOSUL = "#if DEBUG || SK_ISITMA_OLCUM\n"

# (ad, beklenen yasa ya da None=kontrol yeşil, dosya, eski, yeni)
MUTASYONLAR = [
    ("M1 prototip dosyası koşulsuz derlenir (Release'e sızar)", "Y1", PR,
     KOSUL + "import SwiftUI\n", "import SwiftUI\n"),
    ("M2 dosya sonundaki #endif düşer", "Y1", PR,
     "        return kr == KERN_SUCCESS ? Double(info.phys_footprint) / 1_048_576 : -1\n    }\n}\n#endif\n",
     "        return kr == KERN_SUCCESS ? Double(info.phys_footprint) / 1_048_576 : -1\n    }\n}\n"),
    ("M3 AppCoordinator çağrısı koşul dışına çıkar", "Y2", AC,
     "        #if DEBUG || SK_ISITMA_OLCUM\n        // Blok 356 · K2 · Ö2-b ÖLÇÜM PROTOTİPİ",
     "        #if DEBUG\n        // Blok 356 · K2 · Ö2-b ÖLÇÜM PROTOTİPİ"),
    ("M4 ağ yuvası koşulsuz (Release'te sayaç)", "Y2", API,
     "        #if DEBUG || SK_ISITMA_OLCUM\n        // Blok 356 ölçüm yuvası: ısıtma penceresinde ağ isteği sayımı (Release'te yok).\n        SKIsitmaSayaci.ortak.say(.ag, \"\\(endpoint.method.rawValue) \\(endpoint.path)\")\n        #endif\n",
     "        SKIsitmaSayaci.ortak.say(.ag, \"\\(endpoint.method.rawValue) \\(endpoint.path)\")\n"),
    ("M5 bayrak pbxproj'a yazılır (Release varsayılanı açık)", "Y3", PBX,
     "SWIFT_ACTIVE_COMPILATION_CONDITIONS = \"DEBUG $(inherited)\";",
     "SWIFT_ACTIVE_COMPILATION_CONDITIONS = \"DEBUG SK_ISITMA_OLCUM $(inherited)\";"),
    ("M6 DEBUG varsayılanı açık olur", "Y4", PR,
     "        return a.contains(\"-sk_isitma_prototip\") ? .prototip : .kapali\n",
     "        return .prototip\n"),
    ("M7 planla kapısı düşer (kapalı kipte de kurar)", "Y4", PR,
     "        guard kip != .kapali, !planlandi else { return }\n",
     "        guard !planlandi else { return }\n"),
    ("M8 host pencereye eklenir (görünür ısıtma)", "Y5", PR,
     "            hostlar.append(host)\n",
     "            hostlar.append(host)\n            UIApplication.shared.windows.first?.addSubview(host.view)\n"),
    ("M9 ağaç bırakılmaz", "Y5", PR,
     "            hostlar.removeAll()   // ağaç bırakılır; tip/uygunluk önbelleği süreçte kalır\n",
     "            // ağaç tutulur\n"),
    ("M10 sahte ortam (ortakOrtam yerine çıplak kök)", "Y6", AC,
     "            return AnyView(self.ortakOrtam(kok, router: router, locale: currentLocale, dil: currentLangCode))\n",
     "            return kok\n"),
    ("M11 ikinci çağrı noktası (handleDataFinished)", "Y6", AC,
     "        LivingGlassPipeline.shared.isit()\n        checkAndNavigate()\n",
     "        LivingGlassPipeline.shared.isit()\n        #if DEBUG || SK_ISITMA_OLCUM\n        SKIsitmaPrototipi.planla(router: MainFlowRouter()) { $0 }\n        #endif\n        checkAndNavigate()\n"),
    ("M12 Activity ağacı gerçek yolu bırakır", "Y6", PR,
     "                dilim(\"activity\", AnyView(router.destinationView(for: .activity)\n                    .modifier(SKItilenKabuk(dunya: .pro))))\n",
     "                dilim(\"activity\", AnyView(ActivityView()))\n"),
    ("M13 kokGorundu yuvası sökülür", "Y7", KK,
     "        SKIsitmaSayaci.ortak.say(.kokGorundu)\n", ""),
    ("M14 telemetry yuvası sökülür", "Y7", FT,
     "        SKIsitmaSayaci.ortak.say(.telemetry, event.rawValue)\n", ""),
    ("M15 push izni yuvası sökülür", "Y7", ND,
     "        SKIsitmaSayaci.ortak.say(.pushIzni)\n", ""),
    ("M16 prob .task saymaz", "Y7", PR,
     "            .task { SKIsitmaSayaci.ortak.say(.task, ad) }\n", ""),
    ("M17 ürün yolu: LivingGlass ısıtması handleDataFinished'ten düşer", "Y8", AC,
     "        LivingGlassPipeline.shared.isit()\n        checkAndNavigate()\n",
     "        checkAndNavigate()\n"),
    # Kontroller — kural dışı değişiklik, yeşil kalmalı.
    ("C1 gecikme 2.5 → 4.0 s", None, PR,
     "    static let gecikme: TimeInterval = 2.5\n", "    static let gecikme: TimeInterval = 4.0\n"),
    ("C2 günlük kategorisi değişir", None, PR,
     "Logger(subsystem: \"sk.isitma\", category: \"prototip\")", "Logger(subsystem: \"sk.isitma\", category: \"isitici\")"),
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
    with tempfile.TemporaryDirectory(prefix="sk-isitma-mut-") as tmp:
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
        (kok / PR).unlink()
        rc, cikti = kos(nobet, kok)
        vakum = rc == 1 and "Y0" in cikti
        print("%s V1 dosya yok → %s" % ("✅" if vakum else "🔴", "KIRMIZI (Y0)" if vakum else "yeşil kaldı"))
        shutil.copy2(KOK / PR, kok / PR)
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
