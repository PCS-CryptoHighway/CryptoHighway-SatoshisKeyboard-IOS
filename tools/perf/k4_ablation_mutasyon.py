#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — k4_ablation_guard.py (Blok 365 · K4 Ö3 + Ö7-K8 ablation ölçüm anahtarları;
Blok 371 · Ö7-e teşhis anahtarları `kimlik` · `yayin_ad` · `SK_K4_USTCAM_DUZ` · R3 senaryosu;
Blok 381 · `SK_K4_USTCAM_DUZ` ikizi emekli, ürün O1)

Kum havuzu: `CryptoHighway/` ve `CryptoHighwayUITests/` altındaki bütün Swift
dosyaları + okuyucu + pbxproj geçici bir kopyaya alınır, nöbet o kopyada koşar;
GERÇEK AĞACA DOKUNULMAZ. Her mutasyon kendi yasasını kırmalı (çıkış 1 + yasa
kodu çıktıda). Kontrol mutasyonları yeşil kalmalı.

⚠ Bu dosya nöbet DEĞİLDİR (kuyruk `_kod = main()`).
"""
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("k4_ablation_guard.py")
K = "CryptoHighway/"
Y = K + "SK/Kabuk/SKK4Ablation.swift"
FC = K + "Components/LFAGame/FocusChamberEnvironment.swift"
CV = K + "View/Main/Terminal/CryptoView.swift"
AV = K + "View/Main/Activity/ActivityView.swift"
LFA = K + "ViewModel/LFAViewModel.swift"
TM = K + "Components/TrueMind/TrueMindCard.swift"
TEST = "CryptoHighwayUITests/Kaydirma219Olcum.swift"
OKU = "scripts/kaydirma-trace-oku.py"
PBX = "CryptoHighway.xcodeproj/project.pbxproj"
KAB = K + "SK/Kabuk/SKKabuk.swift"
RK = K + "SK/Ekranlar/SKRayKoku.swift"
LB = K + "Components/Signal/LFAButton.swift"
OLC = "scripts/kaydirma-olc.sh"
KOSUL = "#if DEBUG || SK_K4_ABLATION\n"
SLOT = "await SKK4Ablation.taskGecik()   // Blok 365 K4 (v) ölçüm anahtarı; varsayılan kapalı\n"

# (ad, beklenen yasa ya da None=kontrol yeşil, dosya, eski, yeni)
MUTASYONLAR = [
    ("M1 yardımcı dosya koşulsuz derlenir (Release'e sızar)", "Y1", Y,
     KOSUL + "import Combine\n", "import Combine\n"),
    ("M2 Activity sayaç işareti DEBUG'a özel olmayan koşulda", "Y2", AV,
     "        " + KOSUL + "        .k4ActivityIsaret()", "        #if DEBUG\n        .k4ActivityIsaret()"),
    ("M3 eşya sayaç yuvası koşulsuz", "Y2", LFA,
     "        " + KOSUL + "        // Blok 365 · Ö7-e ÖLÇÜM", "        // Blok 365 · Ö7-e ÖLÇÜM"),
    ("M4 Ö7 bayrağı pbxproj'a yazılır", "Y3", PBX,
     "SWIFT_ACTIVE_COMPILATION_CONDITIONS = \"DEBUG $(inherited)\";",
     "SWIFT_ACTIVE_COMPILATION_CONDITIONS = \"DEBUG SK_K4_O7_YAYINSIZ $(inherited)\";"),
    ("M5 anahtar varsayılanı açık", "Y4", Y,
     "a.indices.contains(i + 1) else { return [] }", "a.indices.contains(i + 1) else { return [\"task_gecik\"] }"),
    ("M6 .task gecikmesi anahtarsız koşar", "Y4", Y,
     "        guard anahtarlar.contains(\"task_gecik\") else { return }\n", ""),
    ("M7 FC_DUZ #else dalı ürün metninden sapar", "Y5", CV,
     "            FocusChamberEnvironment(phase: heaterPhase)\n", "            FocusChamberEnvironment(phase: .idle)\n"),
    ("M9b dünya metni struct'a kopyalanır (ikinci `world` tanımı)", "Y6", FC,
     "    fileprivate func k4Notr(", "    private func world(_ c: Int) -> some View { EmptyView() }\n    fileprivate func k4Notr("),
    ("M8 DUNYA_STRUCT #else dalı ürün metninden sapar", "Y5", FC,
     "                if let cfg { world(cfg, w: w, h: h) }\n", "                if let cfg { world(cfg, w: w * 0.9, h: h) }\n"),
    ("M9 dünya struct'ı özgün yerine başka gövde çizer", "Y6", FC,
     "var body: some View { fc.k4Dunya(cfg, w: w, h: h) }", "var body: some View { Color.clear }"),
    ("M10 sekme kopyası özgünden sapar", "Y6", CV,
     "        // K4-KOPYA-SEKME-BAS\n", "        // K4-KOPYA-SEKME-BAS\n                // sapma\n"),
    ("M11 bir .task gecikme yuvası sökülür", "Y7", TM,
     "            " + KOSUL + "            " + SLOT + "            #endif\n", ""),
    ("M12 kart yuvası kümede olmayan ad taşır", "Y8", AV,
     ".k4Kart(\"truemind\")", ".k4Kart(\"bilinmeyen_kart\")"),
    ("M13 UITest anahtarı sabit yazar", "Y9", TEST,
     "            app.launchArguments += [\"-sk_k4\", k4]\n",
     "            app.launchArguments += [\"-sk_k4\", k4]\n        }\n        if true {\n            app.launchArguments += [\"-sk_k4\", \"task_gecik\"]\n"),
    ("M14 okuyucu eşiği 100'e iner", "Y9", OKU,
     "os.environ.get(\"SK_PAY_ESIK\", \"250\")", "os.environ.get(\"SK_PAY_ESIK\", \"100\")"),
    ("M15 yayınsız dal özgün varsayılandan sapar", "Y10", LFA,
     "    var isBadgeSlotsLoading: Bool = false\n", "    var isBadgeSlotsLoading: Bool = true\n"),
    ("M16 bir görünüm okuyucusuz bayrağı okumaya başlar", "Y10", AV,
     "        " + KOSUL + "        .k4ActivityIsaret()",
     "        .opacity(lfaVM.isBadgeSlotsLoading ? 1 : 1)\n        " + KOSUL + "        .k4ActivityIsaret()"),
    ("M17 LFAViewModel init yuvası sökülür", "Y11", LFA,
     "        SKK4Ablation.lfaGozle(self)\n", ""),
    ("M18 eşya atlaması esya_tek'siz", "Y11", Y,
     "if SKK4Ablation.anahtarlar.contains(\"esya_tek\") && esyaCagrilari.count > 1",
     "if esyaCagrilari.count > 1"),
    ("M19 sayaç varsayılan açık", "Y11", Y,
     "var acik: Bool { SKK4Ablation.anahtarlar.contains(\"sayac\") || SKK4Ablation.anahtarlar.contains(\"esya_tek\") }",
     "var acik: Bool { true }"),
    # Blok 371 · Ö7-e teşhis anahtarları.
    ("M20 Activity kimlik örneği DEBUG'a özel olmayan koşulda", "Y2", AV,
     "    " + KOSUL + "    // Blok 371 · Ö7-e ÖLÇÜM (`-sk_k4 kimlik`)", "    #if DEBUG\n    // Blok 371 · Ö7-e ÖLÇÜM (`-sk_k4 kimlik`)"),
    ("M21 USTCAM_DUZ bayrağı pbxproj'a yazılır", "Y3", PBX,
     "SWIFT_ACTIVE_COMPILATION_CONDITIONS = \"DEBUG $(inherited)\";",
     "SWIFT_ACTIVE_COMPILATION_CONDITIONS = \"DEBUG SK_K4_USTCAM_DUZ $(inherited)\";"),
    ("M22 LFAButton kimlik örneği sökülür", "Y12", LB,
     "    @StateObject private var k4Ornek = SKK4Ornek(\"lfabutton\")\n", ""),
    ("M23 CryptoView görev etiketi başka ad", "Y12", CV,
     "taskGecik(\"cryptoview\")", "taskGecik(\"crypto\")"),
    ("M24 bilinmeyen görünüme etiketli yuva", "Y12", TM,
     "            " + SLOT, "            " + SLOT.replace("taskGecik()", "taskGecik(\"truemind\")")),
    ("M25 kimlik kaydı varsayılan açık", "Y12", Y,
     "var acik: Bool { SKK4Ablation.anahtarlar.contains(\"kimlik\") }", "var acik: Bool { true }"),
    ("M26 kimlik kaydı anahtar kapısız", "Y12", Y,
     "    func kaydet(_ tur: String, _ ad: String, _ deger: String = \"\") {\n        guard acik else { return }\n",
     "    func kaydet(_ tur: String, _ ad: String, _ deger: String = \"\") {\n"),
    ("M27 üst cam dal kaydı sökülür", "Y12", KAB,
     "        let _ = SKK4Kimlik.ortak.ustcam(dunya, icerikte)\n", ""),
    ("M28 ray kökü `kok` dal kaydı sökülür", "Y12", RK,
     "            let _ = SKK4Kimlik.ortak.icerik(dunya, \"kok\")", "            let _ = 0"),
    ("M29 bir @Published ad sayacından düşer", "Y13", Y,
     "        adla(\"kusanmaSlotu\", vm.$kusanmaSlotu)\n", ""),
    ("M30 ad etiketi alandan sapar", "Y13", Y,
     "adla(\"badgeSlots\", vm.$badgeSlots)", "adla(\"badgeSlot\", vm.$badgeSlots)"),
    ("M31 ad aboneliği anahtarsız", "Y13", Y,
     "        guard adAcik else { return }\n", ""),
    ("M32 LFAViewModel'e sayılmayan yeni @Published", "Y13", LFA,
     "    @Published var isBadgeLoading: Bool = false\n",
     "    @Published var isBadgeLoading: Bool = false\n    @Published var yeniAlan: Bool = false\n"),
    # Blok 381 · ikiz emekli (Y14): bayrak koda geri dönemez, ürün O1'den sapamaz.
    ("M33 emekli USTCAM_DUZ ikizi koda geri döner", "Y14", KAB,
     "        content\n            .overlay(alignment: .top) {\n",
     "        #if SK_K4_USTCAM_DUZ\n        content\n        #endif\n        content\n            .overlay(alignment: .top) {\n"),
    ("M34 ürün yuvası yeniden dallanır (content iki kez)", "Y14", KAB,
     "        content\n            .overlay(alignment: .top) {\n",
     "        if icerikte { content.overlay(alignment: .top) { SKSaatSeridi() } }\n        content\n            .overlay(alignment: .top) {\n"),
    ("M34b ürün yuvası content'i bir bloğa sarar", "Y14", KAB,
     "        content\n            .overlay(alignment: .top) {\n",
     "        Group { content }\n            .overlay(alignment: .top) {\n"),
    ("M35 R3 senaryosu koşulsuz çağrılır", "Y15", TEST,
     "        kaydet(\"fun-terminal\")\n", "        trainTrueMind(app)\n        kaydet(\"fun-terminal\")\n"),
    ("M36 ölçüm betiğinin varsayılan iz penceresi değişir", "Y15", OLC,
     "  IZ_TETIK=\"${SK_IZ_TETIK:-dunya-fun-dokun-son}\"", "  IZ_TETIK=\"${SK_IZ_TETIK:-train-lessons-dokun-son}\""),
    ("M37 okuma tablosundan R3 düşer", "Y15", OLC,
     "#   | R3 Train", "#   R3 Train"),
    # Kontroller — kural dışı değişiklik, yeşil kalmalı.
    ("C1 gecikme 3.0 → 2.0 s", None, Y,
     "    static let taskGecikme: TimeInterval = 3.0\n", "    static let taskGecikme: TimeInterval = 2.0\n"),
    ("C2 günlük kategorisi değişir", None, Y,
     "Logger(subsystem: \"sk.k4\", category: \"ablation\")", "Logger(subsystem: \"sk.k4\", category: \"anahtar\")"),
    ("C3 kimlik satırı ayıracı değişir", None, Y,
     "\"K4 kimlik · dil ", "\"K4 kimlik — dil "),
    ("C4 ürün yuvası yorumu değişir", None, KAB,
     "/// Nöbet: `tools/perf/kabuk_kimlik_guard.py`.\n", "/// Nöbet: kabuk kimlik.\n"),
]


def kum_havuzu(kok: Path):
    for alt in ("CryptoHighway", "CryptoHighwayUITests"):
        for p in (KOK / alt).rglob("*.swift"):
            hedef = kok / p.relative_to(KOK)
            hedef.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(p, hedef)
    for d in (OKU, PBX, OLC):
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
    izlenen = [Y, FC, CV, AV, LFA, TM, TEST, OKU, PBX, KAB, RK, LB, OLC]
    gercek_once = {d: (KOK / d).read_bytes() for d in izlenen}
    beklenen = sum(1 for m in MUTASYONLAR if m[1] is not None)
    with tempfile.TemporaryDirectory(prefix="sk-k4-mut-") as tmp:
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
        (kok / Y).unlink()
        rc, cikti = kos(nobet, kok)
        vakum = rc == 1 and "Y0" in cikti
        print("%s V1 yardımcı dosya yok → %s" % ("✅" if vakum else "🔴", "KIRMIZI (Y0)" if vakum else "yeşil kaldı"))
        shutil.copy2(KOK / Y, kok / Y)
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
