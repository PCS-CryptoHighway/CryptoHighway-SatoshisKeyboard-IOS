#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — kabuk_kimlik_guard.py (Blok 381 · DERSLER KARAR 119 O1;
Blok 384: uygulama geneli + adlı istisnalar + ⓘ nabzı · tören · AmbientBreath O1)

Kum havuzu: `CryptoHighway/` bütünüyle geçici bir kopyaya alınır, nöbet o
kopyada koşar; GERÇEK AĞACA DOKUNULMAZ. Her mutasyon kendi yasasını kırmalı
(çıkış 1 + yasa kodu çıktıda). Kontrol mutasyonları yeşil kalmalı.

⚠ Bu dosya nöbet DEĞİLDİR (kuyruk `_kod = main()`).
"""
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("kabuk_kimlik_guard.py")
DIZIN = "CryptoHighway"
KAB = DIZIN + "/SK/Kabuk/SKKabuk.swift"
BAR = DIZIN + "/SK/Kabuk/SKUstBar.swift"
SUN = DIZIN + "/SK/Sunum/SKSunumPaneli.swift"
TOR = DIZIN + "/Components/Common/TorenVurusu.swift"
NEF = DIZIN + "/Utils/AmbientBreath.swift"
SIG = DIZIN + "/View/Main/Signal/Signal.swift"
KSC = DIZIN + "/Components/MainTab/KuculenSekmeCubugu.swift"
SGP = DIZIN + "/Components/MainTab/StreakGuardPrePrompt.swift"

URUN = ("        content\n"
        "            .overlay(alignment: .top) {\n"
        "                if icerikte { SKSaatSeridi() }\n"
        "            }\n"
        "            .safeAreaInset(edge: .top, spacing: 0) {\n"
        "                if !icerikte { SKUstCam(dunya: dunya, etkinCip: etkinCip) }\n"
        "            }\n")
ESKI = ("        if icerikte {\n"
        "            content.overlay(alignment: .top) { SKSaatSeridi() }\n"
        "        } else {\n"
        "            content.safeAreaInset(edge: .top, spacing: 0) {\n"
        "                SKUstCam(dunya: dunya, etkinCip: etkinCip)\n"
        "            }\n"
        "        }\n")
SON = "// MARK: - Çubuk\n"


def ek(govde: str) -> str:
    """SKUstBar.swift'e eklenecek yeni bir kabuk ViewModifier'ı."""
    return ("private struct SKMutasyonYuvasi: ViewModifier {\n    let a: Bool\n    let b: Bool\n"
            "    func body(content: Content) -> some View {\n" + govde + "    }\n}\n\n" + SON)


# (ad, beklenen yasa ya da None=kontrol yeşil, dosya, eski, yeni)
MUTASYONLAR = [
    ("M1 SKUstCamYuvasi eski if/else'e döner", "Y1", KAB, URUN, ESKI),
    ("M2 SKUstCamYuvasi eski if/else'e döner (Y2 de)", "Y2", KAB, URUN, ESKI),
    ("M3 yeni kabuk yuvası if/else'in iki dalında content", "Y1", BAR, SON,
     ek("        if a { content.opacity(0.5) } else { content.padding(1) }\n")),
    ("M4 yeni kabuk yuvası else-if zincirinin iki dalında content", "Y1", BAR, SON,
     ek("        if a { Color.clear } else if b { content.opacity(0.5) } else { content }\n")),
    ("M5 yeni kabuk yuvası switch'in iki dalında content", "Y1", BAR, SON,
     ek("        switch a {\n        case true:\n            content.opacity(0.5)\n"
        "        case false:\n            content\n        }\n")),
    ("M6 #available istisnası çalışma anı koşuluna döner", "Y1", KAB,
     "        if #available(iOS 18.0, *) {\n", "        if kayma == nil {\n"),
    ("M7 saat şeridi düşer (eksiltme)", "Y2", KAB,
     "                if icerikte { SKSaatSeridi() }\n", "                if icerikte { EmptyView() }\n"),
    ("M8 üst cam inset'ten düşer (eksiltme)", "Y2", KAB,
     "                if !icerikte { SKUstCam(dunya: dunya, etkinCip: etkinCip) }\n", "                EmptyView()\n"),
    ("M9 content bir if bloğuna sarılır (tek dal)", "Y2", KAB,
     URUN, "        if true {\n" + URUN + "        }\n"),
    ("M10 content iki kez (dalsız, üst üste)", "Y2", KAB,
     URUN, URUN.replace("        content\n", "        content.hidden()\n        content\n", 1)),
    # Blok 384 — uygulama geneli.
    ("M11 ⓘ nabzı eski if/else'e döner", "Y1", SUN,
     "        content\n            .background { if acik { SKSunumBilgiNabziArka() } }\n            .overlay { if acik { SKSunumBilgiNabziHalka() } }\n",
     "        if acik { content.background { SKSunumBilgiNabziArka() } } else { content }\n"),
    ("M12 ⓘ nabız halkası düşer (eksiltme)", "Y5", SUN,
     "            .overlay { if acik { SKSunumBilgiNabziHalka() } }\n", ""),
    ("M13 tören Hareket ayarında yeniden dallanır", "Y1", TOR,
     "        let acik = EffectsSettings.motionOn\n        let yolAlsin = !azalt\n        content.keyframeAnimator(",
     "        let acik = EffectsSettings.motionOn\n        let yolAlsin = !azalt\n        if !acik { content } else {\n        content.keyframeAnimator("),
    ("M14 tören halkası Hareket kapalıyken susmaz", "Y5", TOR,
     ".opacity(acik ? kare.halka : 0)", ".opacity(kare.halka)"),
    ("M15 AmbientBreath eski if gatesOpen'a döner", "Y1", NEF,
     "            content(phase)\n        }\n",
     "            content(phase)\n        }\n        if gatesOpen { content(1) } else { content(0.5) }\n"),
    ("M16 AmbientBreath ön plan kapısı düşer", "Y5", NEF,
     "            && onde\n", "\n"),
    ("M17 AmbientBreath kapalıyken zamanlama durmaz", "Y5", NEF,
     "paused: !gatesOpen", "paused: false"),
    ("M17b AmbientBreath görünürlük kapısı düşer (Blok 529-d1)", "Y5", NEF,
     "            && gorunur\n", "\n"),
    ("M17c AmbientBreath görünürlüğü hiç düşmez (Blok 529-d1)", "Y5", NEF,
     "        .onDisappear { gorunur = false }\n", ""),
    ("M18 adlı istisnanın koşulu değişir (çalışma anı)", "Y1", SIG,
     "        if acik {\n            content.refreshable { eylem() }",
     "        if acik && SKSunumDurumu.ortak.bilgiModu {\n            content.refreshable { eylem() }"),
    ("M19 istisna yeri düzelir → istisna bayat", "Y3", SIG,
     "        if acik {\n            content.refreshable { eylem() }\n        } else {\n            content\n        }\n",
     "        content.refreshable { eylem() }\n"),
    ("M20 RDLTus rolü literal olmaktan çıkar", "Y4", SGP,
     ".rdlTus(.ucuncul)", ".rdlTus(rol)"),
    ("M21 Signal `gomulu` @State olur", "Y4", SIG,
     "    var gomulu: Bool = false\n", "    @State var gomulu: Bool = false\n"),
    ("M22 #available'a çalışma anı koşulu eklenir", "Y1", KSC,
     "        if #available(iOS 26.0, *) {\n", "        if #available(iOS 26.0, *), SKSunumDurumu.ortak.bilgiModu {\n"),
    ("M23 yeni içerik saran görünüm iki dalda çizer (Y1b)", "Y1", BAR, SON,
     "struct SKMutasyonSarici<Icerik: View>: View {\n    let a: Bool\n    @ViewBuilder let icerik: () -> Icerik\n"
     "    var body: some View {\n        if a { icerik().opacity(0.5) } else { icerik() }\n    }\n}\n\n" + SON),
    # Kontroller — kural dışı değişiklik, yeşil kalmalı.
    ("C1 ürün yuvası yorumu değişir", None, KAB,
     "/// Nöbet: `tools/perf/kabuk_kimlik_guard.py`.\n", "/// Nöbet: kabuk kimlik.\n"),
    ("C2 #if derleme dalının iki kolunda content", None, BAR, SON,
     ek("        #if DEBUG\n        content.opacity(0.5)\n        #else\n        content\n        #endif\n")),
    ("C3 content yalnız bir dalda (öteki boş görünüm)", None, BAR, SON,
     ek("        if a { content.opacity(0.5) } else { Color.clear }\n")),
    ("C4 yorumda iki dallı content", None, BAR, SON,
     ek("        // if a { content } else { content }\n        content\n")),
    ("C5 içerik saran görünüm tek kez çizer", None, BAR, SON,
     "struct SKMutasyonSarici<Icerik: View>: View {\n    let a: Bool\n    @ViewBuilder let icerik: () -> Icerik\n"
     "    var body: some View {\n        icerik().opacity(a ? 0.5 : 1)\n    }\n}\n\n" + SON),
    ("C6 nabız periyodu değişir", None, SUN,
     "\"sk.sunum.bilgi.halka.\"", "\"sk.sunum.bilgi.ring.\""),
]


def kum_havuzu(kok: Path):
    for p in (KOK / DIZIN).rglob("*.swift"):
        hedef = kok / p.relative_to(KOK)
        hedef.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, hedef)
    nobet = kok / "tools" / "perf" / NOBET.name
    nobet.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(NOBET, nobet)
    return nobet


def kos(nobet: Path, kok: Path):
    r = subprocess.run([sys.executable, str(nobet)], capture_output=True, text=True, cwd=kok)
    return r.returncode, r.stdout + r.stderr


def main():
    izlenen = sorted(str(p.relative_to(KOK)) for p in (KOK / DIZIN).rglob("*.swift"))
    gercek_once = {d: (KOK / d).read_bytes() for d in izlenen}
    beklenen = sum(1 for m in MUTASYONLAR if m[1] is not None)
    with tempfile.TemporaryDirectory(prefix="sk-kabuk-kimlik-mut-") as tmp:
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
        (kok / KAB).unlink()
        rc, cikti = kos(nobet, kok)
        vakum = rc == 1 and "Y0" in cikti
        print("%s V1 SKKabuk.swift yok → %s" % ("✅" if vakum else "🔴", "KIRMIZI (Y0)" if vakum else "yeşil kaldı"))
        shutil.copy2(KOK / KAB, kok / KAB)
        rc, _ = kos(nobet, kok)
    gercek_sonra = {d: (KOK / d).read_bytes() for d in izlenen}
    dokunulmadi = gercek_once == gercek_sonra
    kontrol_n = sum(1 for m in MUTASYONLAR if m[1] is None)
    print("── %d/%d mutasyon kırmızı · kontrol %d/%d yeşil · vakum %s · geri yüklemede nöbet %s · gerçek ağaç %s"
          % (gecen, beklenen, kontrol, kontrol_n, "✅" if vakum else "🔴",
             "YEŞİL" if rc == 0 else "KIRMIZI", "dokunulmadı ✅" if dokunulmadi else "DEĞİŞTİ 🔴"))
    return 0 if gecen == beklenen and kontrol == kontrol_n and vakum and rc == 0 and dokunulmadi else 1


_kod = main()
sys.exit(_kod)
