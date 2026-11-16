#!/usr/bin/env python3
"""X289 KABUK KÜÇÜK ONARIMLARI — mutasyon koşusu (2026-11-15) · tools/numbers/x289_kabuk_guard.py

`CryptoHighway` Swift dosyalarının GEÇİCİ kopyası bozulur; nöbet `SK_X289_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı — çıktıda o yasa 🔴/⚪ basılmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ.
Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x289_kabuk_guard.py"
UST = "CryptoHighway/SK/Kabuk/SKUstBar.swift"
KAB = "CryptoHighway/SK/Kabuk/SKKabuk.swift"
DUN = "CryptoHighway/SK/Kabuk/SKDunya.swift"
RAYS = "CryptoHighway/SK/Kabuk/SKRaySatiri.swift"
NAV = "CryptoHighway/SK/Kabuk/SKAltNavigator.swift"
TKOK = "CryptoHighway/SK/Train/SKTrainKoku.swift"
YOL = "CryptoHighway/SK/Train/SKYollar.swift"
STRK = "CryptoHighway/SK/Ekranlar/SKStreakKoku.swift"
PROB = "CryptoHighway/Components/Signal/Probabilities.swift"
SHEET = "CryptoHighway/NewComponents/Sheets/ApplySignalSheet.swift"
ENS = "CryptoHighway/Localization/en.lproj/Localizable.strings"
TRS = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
MTAB = "CryptoHighway/View/MainTabView.swift"
KKAT = "CryptoHighway/SK/Kabuk/SKKokKatmani.swift"
ONY = "tools/i18n/x289_onayli.txt"
AVM = "CryptoHighway/ViewModel/AchievementsViewModel.swift"
CAM = ("        Capsule()\n            .fill(.ultraThinMaterial)\n            .overlay(Capsule().fill(Color.rdlCam))\n"
       "            .overlay(Capsule().strokeBorder(Color.rdlCizgi, lineWidth: 1))\n")

MUTANTLAR = [
    # Z — zil rozeti
    ("M1 rozet glif kutusunda değil", UST,
     "                .padding(normalize(4))   // M0 glif kutusu 24 (B63 · `zilRozeti`)\n", "", "Z"),
    ("M2 rozet yine 44 kutuda (eski sıra)", UST,
     "                .overlay(alignment: .topTrailing) { zilRozeti }\n                .frame(width: RDLOlcu.dokunmaTabani, height: RDLOlcu.dokunmaTabani)\n",
     "                .frame(width: RDLOlcu.dokunmaTabani, height: RDLOlcu.dokunmaTabani)\n                .overlay(alignment: .topTrailing) { zilRozeti }\n", "Z"),
    ("M3 rozet −5 kaydırılır", UST, ".offset(x: normalizeWidth(2), y: -normalize(2))",
     ".offset(x: normalizeWidth(6), y: -normalize(5))", "Z"),
    ("M4 44 hedef düşer", UST,
     "                .frame(width: RDLOlcu.dokunmaTabani, height: RDLOlcu.dokunmaTabani)\n                .contentShape(Rectangle())\n                .skAyakIzi(24)   // M0 zil",
     "                .contentShape(Rectangle())\n                .skAyakIzi(24)   // M0 zil", "Z"),
    ("M5 zil sayısı tavansız", UST, "Text(verbatim: RozetSayisi.metin(depo.ozet.okunmamis, tavan: RozetSayisi.bildirimTavani))",
     'Text(verbatim: "\\(depo.ozet.okunmamis)")', "Z"),
    ("M6 sohbet tuşuna 44 kutuda rozet", UST,
     "                .skAyakIzi(24)   // M0 sohbet: h-4 w-4 px-1\n",
     "                .skAyakIzi(24)   // M0 sohbet: h-4 w-4 px-1\n                .overlay(alignment: .topTrailing) { Circle().frame(width: 4, height: 4) }\n", "Z"),
    ("M7 okunmamış yokken rozet", UST, "if depo.ozet.okunmamis > 0 {", "if depo.ozet.okunmamis >= 0 {", "Z"),
    ("M8 rozet zile takılmaz", UST, "                .overlay(alignment: .topTrailing) { zilRozeti }\n", "", "Z"),
    # C — çipten itilen ekran çipini taşır (KARAR 161 g)
    ("M10 ders çipsiz (bugünkü hâl)", KAB, '        case .skTrainDers: return "LESSONS"\n', "", "C"),
    ("M11 yollar hep PATHS (ustalık çıpası unutulur)", KAB,
     '        case .skTrainYollar(let cipa) where cipa == SKYollar.ustalikCipasi: return "MASTERCLASS"\n', "", "C"),
    ("M12 Arena çipsiz", KAB, '        case .skArenaDuelKoku, .skArenaRoyaleKoku: return "PVP"\n', "", "C"),
    ("M13 çekmeceden itilen de çip alır", KAB, "        default: return nil\n", '        default: return "TRAIN"\n', "C"),
    ("M14 ders listesine (çekmece) çip", KAB, '        case .skTrainDers: return "LESSONS"\n',
     '        case .skTrainDers: return "LESSONS"\n        case .skDersListesi: return "LESSONS"\n', "C"),
    ("M15 inset çubuk çipsiz sabit", KAB, "        SKCamCubuk(dunya: dunya, etkinCip: etkinCip)\n            .modifier(SKUstKaymaEfekti(kayma: kayma))",
     "        SKCamCubuk(dunya: dunya, etkinCip: nil)\n            .modifier(SKUstKaymaEfekti(kayma: kayma))", "C"),
    ("M16 kabuk çipi inset'e geçirmez", KAB, "SKItilenUstCam(dunya: dunya, kayma: kayma, etkinCip: etkinCip)",
     "SKItilenUstCam(dunya: dunya, kayma: kayma, etkinCip: nil)", "C"),
    ("M17 rota çipi geçirmez", KAB, ",\n                                        etkinCip: ekran.skItilenCipi))", "))", "C"),
    ("M18 rayda çip adı değişir", DUN, '.init(ad: "PATHS",       hedef: .yol(.trainYollar)),',
     '.init(ad: "YOLLAR",      hedef: .yol(.trainYollar)),', "C"),
    ("M19 çipe basış köke dönmez", RAYS, "                SKRayKoku.secildi(yol, router: router)\n                router.popToRoot()\n",
     "                SKRayKoku.secildi(yol, router: router)\n", "C"),
    ("M20 varsayılan çip kökün çipi", KAB, "    var etkinCip: String? = nil\n    @StateObject private var kayma = SKUstKayma()",
     "    var etkinCip: String? = \"TRAIN\"\n    @StateObject private var kayma = SKUstKayma()", "C"),
    # K — kapsül camı (KARAR 161 h)
    ("M22 Liquid Glass geri gelir (eski hâl)", NAV, CAM,
     "        if #available(iOS 26.0, *) {\n            Capsule().fill(.clear).glassEffect(.regular, in: Capsule())\n        } else {\n"
     + CAM + "        }\n", "K"),
    ("M23 cam örtüsüz", NAV, "            .overlay(Capsule().fill(Color.rdlCam))\n", "", "K"),
    ("M24 cam çerçevesiz", NAV, "            .overlay(Capsule().strokeBorder(Color.rdlCizgi, lineWidth: 1))\n", "", "K"),
    ("M25 camda yeni renk", NAV, ".overlay(Capsule().fill(Color.rdlCam))", ".overlay(Capsule().fill(Color.rdlPanel))", "K"),
    ("M26 küçülme değişir", NAV, "static let kucukOran: CGFloat = 0.84", "static let kucukOran: CGFloat = 0.9", "K"),
    ("M27 kapsül camsız", NAV, "        .background { cam }\n", "", "K"),
    ("M28 malzeme kalın", NAV, "            .fill(.ultraThinMaterial)\n            .overlay(Capsule().fill(Color.rdlCam))",
     "            .fill(.regularMaterial)\n            .overlay(Capsule().fill(Color.rdlCam))", "K"),
    # I — Train ilerleme izi (B29)
    ("M30 Train kökü izi çizgi (eski hâl)", TKOK, "            Rectangle()\n                .fill(Color.rdlGirdi)",
     "            Rectangle()\n                .fill(Color.rdlCizgi)", "I"),
    ("M31 yollar izi çizgi (eski hâl)", YOL, "        Capsule()\n            .fill(Color.rdlGirdi)",
     "        Capsule()\n            .fill(Color.rdlCizgi)", "I"),
    ("M32 iz kalınlaşır", YOL, "            .frame(height: normalize(3))\n            .clipShape(Capsule())",
     "            .frame(height: normalize(4))\n            .clipShape(Capsule())", "I"),
    ("M33 dolgu amber değil", TKOK, "                        .fill(y.kilitli ? Color.rdlSoluk : Color.rdlAmber)\n                        .scaleEffect(x: y.yayindaki",
     "                        .fill(y.kilitli ? Color.rdlSoluk : Color.rdlVurgu)\n                        .scaleEffect(x: y.yayindaki", "I"),
    ("M34 başka ekranda çizgi renkli iz (aynı rol)", STRK, "                    Capsule().fill(Color.rdlGirdi)\n",
     "                    Capsule().fill(Color.rdlCizgi)\n", "I"),
    # E — MTPI / LTPI endeks biçimi (B43)
    ("M36 endeks yine fiyat biçimi (eski hâl)", PROB, "return SKSayi.sayi(deger, hane: 2, dil: AppLocale.paraDili)",
     "return formattedPrice(deger, dil: AppLocale.paraDili)", "E"),
    ("M37 endeks 4 hane", PROB, "return SKSayi.sayi(deger, hane: 2, dil: AppLocale.paraDili)",
     "return SKSayi.sayi(deger, hane: 4, dil: AppLocale.paraDili)", "E"),
    ("M38 veri yokken 0 uydurulur", PROB, "guard let deger else { return veriYok }",
     "let deger = deger ?? 0", "E"),
    ("M39 sayfa yine yerelsiz %.2f (eski hâl)", SHEET, "Text(verbatim: SKSayi.sayi(value, hane: 2, dil: AppLocale.paraDili))",
     'Text(String(format: "%.2f", value))', "E"),
    # B — Barbell bildirimi (X284 · Onay 286)
    # X294 · Onay 289 (2): metin `BarbellBildirimi.cozumle`de (WalletService.swift); çağrı yerleri onu okur.
    ("M41 SK yine İngilizce sabit (eski hâl)", KKAT,
     "        guard let sonuc = BarbellBildirimi.cozumle(n.userInfo) else { return }\n        let metin = sonuc.metin, acik = sonuc.acik",
     '        guard let acik = n.userInfo?["activated"] as? Bool else { return }\n        let metin = acik ? "Barbell Activated" : "Barbell Deactivated\\nAll Positions Closed"', "B"),
    ("M42 Classic çözümleyiciyi atlar", MTAB, "        if let sonuc = BarbellBildirimi.cozumle(notification.userInfo) {\n            let text = sonuc.metin, activated = sonuc.acik",
     '        if let activated = notification.userInfo?["activated"] as? Bool {\n            let text = activated ? "Barbell Activated" : "Barbell Deactivated\\nAll Positions Closed"', "B"),
    ("M42b çözümleyici KAPALI'yı sabit yazar", "CryptoHighway/Service/BackendService/WalletService.swift",
     '        return (AppLocale.t("signal.barbell.toast.off"), false)', '        return ("Barbell Deactivated", false)', "B"),
    ("M43 TR baytı onaydan sapar", TRS, '"signal.barbell.toast.on" = "Barbell AÇIK";', '"signal.barbell.toast.on" = "Barbell Açık";', "B"),
    ("M44 TR ikinci satır düşer", TRS, '"Barbell KAPALI\\nTüm Pozisyonlar Kapandı"', '"Barbell KAPALI"', "B"),
    ("M45 EN anahtarı yok", ENS, '"signal.barbell.toast.on" = "Barbell Activated";\n', "", "B"),
    ("M46 onay satırı düşer", ONY, "signal.barbell.toast.off\tonay 286\t3008a526a7c8\n", "", "B"),
    # A — Master başarım sözü (Onay 286 3a 3b)
    ("M48 EN yine «core Masters» (eski hâl)", ENS, '"ach.collector_master_3.desc" = "Hold 3 different Master items.";',
     '"ach.collector_master_3.desc" = "Hold all 3 core Masters (APS / Omegatsu / Fire).";', "A"),
    ("M49 TR yine «kuşan» (eski hâl)", TRS, '"ach.collector_master_1.desc" = "1 Master eşya tut.";',
     '"ach.collector_master_1.desc" = "1 Master eşya kuşan.";', "A"),
    ("M50 TR yazanın düzeltilmemiş baytı", TRS, '"3 farklı Master eşya tut."', '"3 Master eşya tut."', "A"),
    ("M51 TR onay satırı düşer", ONY, "ach.collector_master_3.desc\tonay 286\tbc4a61d47f75\n", "", "A"),
    ("M52 koşul değişir (söz yalan olur)", AVM, "                unlocked: masterCount >= 3\n", "                unlocked: masterCount >= 4\n", "A"),
    # V1
    ("M53 koşul ölçülemez", AVM, 'let masterCount = userVM.userItems.filter { $0.itemCode.hasSuffix("_MASTER") }.count',
     'let masterCount = userVM.userItems.filter { $0.itemCode.contains("MASTER") }.count', "V1"),
    ("M47 Barbell işlevi yok", KKAT, "private func barbellGeldi(", "private func barbellGeldiEski(", "V1"),
    ("M40 endeks işlevi yok", PROB, "static func endeksMetni(_ deger: Double?) -> String {",
     "static func endeksYazisi(_ deger: Double?) -> String {", "V1"),
    ("M35 yol çubuğu yok", YOL, "private struct SKYolCubugu: View {", "private struct SKYolSeridi: View {", "V1"),
    ("M29 cam görünümü yok", NAV, "private var cam: some View {", "private var camEski: some View {", "V1"),
    ("M21 çip tablosu yok", KAB, "var skItilenCipi: String? {", "var skItilenCipiEski: String? {", "V1"),
    ("M9 rozet görünümü yok", UST, "private var zilRozeti: some View {", "private var zilSayaci: some View {", "V1"),
]

KONTROLLER = [
    ("K1 yorumda eski kaydırma", UST, "                .contentShape(Rectangle())\n                .skAyakIzi(24)   // M0 zil",
     "                .contentShape(Rectangle())\n                // eski: .offset(x: normalizeWidth(6), y: -normalize(5))\n                .skAyakIzi(24)   // M0 zil"),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X289_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=300)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    ekler = [KOK / "CryptoHighway/Localization" / f"{d}.lproj/Localizable.strings" for d in ("en", "tr")]
    ekler.append(KOK / "tools/i18n/x289_onayli.txt")
    for p in list((KOK / "CryptoHighway").rglob("*.swift")) + ekler:
        q = hedef / p.relative_to(KOK)
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, q)


def bozul(kok: Path, dosya: str, eski, yeni) -> bool:
    p = kok / dosya
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    ok, toplam = 0, len(MUTANTLAR) + len(KONTROLLER) + 1
    with tempfile.TemporaryDirectory(prefix="x289-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc, _ = kos(temiz)
        print(f"  {'✓' if rc == 0 else '✕'} K0 temiz kopya yeşil (rc={rc})", flush=True)
        ok += rc == 0
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc, out = kos(d)
            istenen = 2 if beklenen == "V1" else 1
            isaret = ("⚪ " if beklenen == "V1" else "🔴 ") + beklenen
            tuttu = rc == istenen and isaret in out
            print(f"  {'✓' if tuttu else '✕'} {ad} → {beklenen} (rc={rc}, beklenen {istenen})", flush=True)
            ok += tuttu
            shutil.rmtree(d, ignore_errors=True)
        for ad, dosya, eski, yeni in KONTROLLER:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc, _ = kos(d)
            print(f"  {'✓' if rc == 0 else '✕'} {ad} yeşil kalır (rc={rc})", flush=True)
            ok += rc == 0
            shutil.rmtree(d, ignore_errors=True)
    print(f"X289 mutasyon: {ok}/{toplam}")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
