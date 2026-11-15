#!/usr/bin/env python3
"""
SK CHROME NÖBETİ — Reader'ın Instagram kaydı hükümdür (2026-09-25)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
İlk teslim (`39c1b47d`) üst çubuğu soldurup gizliyor, alt çubuğu aşağı kaydırıp
KAYBEDİYORDU. Reader: *"bir şey yok olmuyor; üstte saatin içinden geçiyor
içerikler; alt navigatör küçülüyor, kaybolan bir şey yok."* Kayıt kare kare
ölçüldü (736 kare · 59,98 fps; tablo `IOS/DURUM.md`, eğriler
`karne/chrome/instagram-olcum/`) ve kural KODA yazıldı. Bu nöbet o kuralın
sessizce geri kaymasını önler: iOS 26'nın sola küçülen `.onScrollDown`u SK'ye
dönmesin, kapsül gizlenmesin, iki çubuk ayrı durum okumasın, kök şema
bildirmeyi bırakmasın, hareket kanondan çıkmasın.

═══ YASALAR ════════════════════════════════════════════════════════════════
  Y1 · SOLA KÜÇÜLEN KAPSÜL SK'DE YOK — `SK/Kabuk/**`de `.onScrollDown` ve
       `KuculenSekmeCubugu` geçmez; Classic'te (`MainTabView.swift`) DURUR
       (Classic'e dokunulmadı).
  Y2 · ALT KAPSÜL TEK DURUM, ÜST ÇUBUK DÜNYA BAŞINA — `SKKabuk.swift` ofseti
       `NavigatorKuculmesi.skKabuk` (tek) ve `SKUstKayma.icin(dunya)`ya (dünya
       başına) yazar; `SKAltNavigator` `NavigatorKuculmesi.skKabuk`ı gözler,
       `SKUstKaymaEfekti` kendi dünyasının `SKUstKayma.icin(dunya)`sını gözler.
       Başka bir `NavigatorKuculmesi()` örneği SK'de doğmaz.
  N1 · ÜST KAYMA DÜNYA BAŞINA (sk-gezinme 2026-09-26, Reader TF 2006 kusur 1):
       `SKUstKayma`da tek `static let skKabuk` örneği YOK; `icin(_ dunya:)`
       sözlükten verir; okuyucu ve efekt `dunya` taşır. Tek ortak değer geri
       gelirse beş çubuk yine aynı sayıyı okur → kırmızı.
  N5 · SK'DE `UITabBar.appearance` 0 — sistem çubuğu gizli, kapsül SK'nin;
       proxy'yi boyamak Classic'le paylaşılan global ayarı ezer.
  N7 · SİSTEM GEZİNME ÇUBUĞU SK KÖKÜNDE GİZLİ — `SKKabuk.body`
       `.toolbar(.hidden, for: .navigationBar)` taşır (beş dünya birden).
  N8 · YALNIZ DİKEY KAP YAZAR (orkestra 2026-09-26: kaydırılmışken tek
       dokunuşta coin döndü; kökteki `onScrollGeometryChange` altındaki HER
       ScrollView'dan yayın alır, yatay şerit `ofset`i 0'a ezebilir):
       okuyucu `SKKaydirmaOlcusu` üretir, `dikeyMi(icerikBoyu:kapBoyu:)` saf
       (`icerikBoyu > kapBoyu + 0.5`), eylem `guard olcu.dikey else` ile yutar.
  Y3 · ALT ÇUBUK KÜÇÜLÜR, GİZLENMEZ — `SKAltNavigator` `.scaleEffect(... kucul,
       anchor: .center)` taşır; `kucukOran` 0,84 (ölçülen); `kucul` bir
       `.opacity(`/`.hidden(`/`.toolbar(`/`.offset(`e bağlanmaz. Sistem çubuğu
       her yığında `.toolbar(.hidden, for: .tabBar)`; kapsül `SKAltKapsul`
       hem dünya kökünde (`SKKabuk`) hem itilen ekranlarda (`skRotaHedefleri`).
  Y4 · KÖK ŞEMA BİLDİRİR — `SKKokKabuk` `.preferredColorScheme(...renkSemasi)`;
       `SKTema.renkSemasi` var.
  Y5 · ÜST ÇUBUK SOLMAZ, İÇERİKLE KAYAR — ofsetin tek abonesi
       `SKUstKaymaEfekti` (sk-akici 2026-09-26: gövde kaydırma karesinde
       koşmasın diye `SKUstCam`dan yaprağa indi) `visualEffect`le
       `-min(o, g.size.height + g.safeAreaInsets.top)` kaydırır — çubuk saat
       şeridinin altından geçip ekranı TERK EDER (kendi boyunda park etmez:
       Reader TF 2005 "içeriksiz koyu şerit"); `SKUstCam` ve efekt gövdesinde
       `.opacity(` yok; saat şeridi (`SKSaatSeridi`) malzemesiz gradyandır.
  Y6 · HAREKET KANONDAN — `KayanNavigator.swift`te geçişler
       `RDLMotion.honest(RDLMotion.panel)` (videoya en yakın kanon yay);
       eşik `esik: CGFloat = 8` (ölçülen ≤ 9 pt); yön değişimi yalnız parmakla
       (`guard parmakta`); `SKKabuk` `onScrollPhaseChange` ile fazı yazar.

═══ VAKUM ══════════════════════════════════════════════════════════════════
Dosya yoksa ya da kök gövdesi dilimlenemezse 🔴 (ölçemedim ≠ temiz).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402

KABUK = KOK / "CryptoHighway" / "SK" / "Kabuk"
NAV = KABUK / "SKAltNavigator.swift"
SKKABUK = KABUK / "SKKabuk.swift"
KOKF = KABUK / "SKKokKabuk.swift"
KANAL = KOK / "CryptoHighway" / "Components" / "MainTab" / "KayanNavigator.swift"
TEMA = KOK / "CryptoHighway" / "Extensions&Enums" / "SKTema.swift"
CLASSIC = KOK / "CryptoHighway" / "View" / "MainTabView.swift"


def govde(metin: str, ad: str) -> str:
    m = re.search(rf"struct {ad}\b.*?\n\}}\n", metin, flags=re.S)
    return m.group(0) if m else ""


def main() -> int:
    hata: list[str] = []
    for f in (NAV, SKKABUK, KOKF, KANAL, TEMA, CLASSIC):
        if not f.exists():
            print(f"🔴 VAKUM — kaynak yok: {f.relative_to(KOK)}")
            return 1
    nav, kabuk, kok, kanal, tema, classic = (yorumsuz(f.read_text(encoding="utf-8"))
                                             for f in (NAV, SKKABUK, KOKF, KANAL, TEMA, CLASSIC))
    sk_hepsi = "\n".join(yorumsuz(f.read_text(encoding="utf-8")) for f in sorted(KABUK.glob("*.swift")))

    # Y1
    if ".onScrollDown" in sk_hepsi or "KuculenSekmeCubugu" in sk_hepsi:
        hata.append("Y1 SK kabuğunda sola küçülen sistem kapsülü (`.onScrollDown`/`KuculenSekmeCubugu`) geri geldi")
    if "KuculenSekmeCubugu()" not in classic:
        hata.append("Y1 Classic'in `.onScrollDown` kapsülü (`KuculenSekmeCubugu`) gitmiş — Classic'e dokunulmaz")

    # Y2
    if "NavigatorKuculmesi.skKabuk.kaydirdi(" not in kabuk or "SKUstKayma.icin(dunya).yaz(" not in kabuk:
        hata.append("Y2 `SKKabuk` ofseti iki kanala (`NavigatorKuculmesi.skKabuk` · `SKUstKayma.icin(dunya)`) yazmıyor")
    if "@ObservedObject private var kuculme = NavigatorKuculmesi.skKabuk" not in nav:
        hata.append("Y2 `SKAltNavigator` `NavigatorKuculmesi.skKabuk`ı gözlemiyor")
    if len(re.findall(r"NavigatorKuculmesi\(\)", sk_hepsi)) != 1:
        hata.append("Y2 SK'de `NavigatorKuculmesi()` tam bir kez (skKabuk) kurulmalı")

    # N1 · üst kayma dünya başına
    kayma_sinifi = re.search(r"final class SKUstKayma\b.*?\n\}\n", kabuk, flags=re.S)
    if not kayma_sinifi:
        print("🔴 ÖLÇEMEDİM — `SKUstKayma` sınıfı dilimlenemedi")
        return 1
    ks = kayma_sinifi.group(0)
    if re.search(r"static (let|var) skKabuk\b", ks) or "SKUstKayma.skKabuk" in sk_hepsi:
        hata.append("N1 üst kayma yine TEK ortak örnek (`SKUstKayma.skKabuk`) — beş çubuk aynı sayıyı okur")
    if "private static var dunyalar: [SKDunya: SKUstKayma]" not in ks \
            or "static func icin(_ dunya: SKDunya) -> SKUstKayma" not in ks \
            or "if let k = dunyalar[dunya] { return k }" not in ks \
            or "dunyalar[dunya] = k" not in ks:
        hata.append("N1 `SKUstKayma.icin(_:)` dünya başına sözlükten vermiyor")
    efekt_n1 = govde(kabuk, "SKUstKaymaEfekti")
    if "_kayma = ObservedObject(wrappedValue: SKUstKayma.icin(dunya))" not in efekt_n1:
        hata.append("N1 `SKUstKaymaEfekti` kendi dünyasının kaymasını gözlemiyor")
    okuyucu = govde(kabuk, "SKKaydirmaOkuyucu")
    if "let dunya: SKDunya" not in okuyucu:
        hata.append("N1 `SKKaydirmaOkuyucu` `dunya` taşımıyor")
    if ".modifier(SKKaydirmaOkuyucu(dunya: dunya))" not in kabuk \
            or ".modifier(SKUstKaymaEfekti(dunya: dunya))" not in kabuk:
        hata.append("N1 okuyucu/efekt dünyasız takılmış")

    # N5 · UITabBar.appearance SK'de 0
    n5 = len(re.findall(r"UITabBar\.appearance", sk_hepsi))
    if n5:
        hata.append(f"N5 SK kaynaklarında `UITabBar.appearance` {n5} kez — 0 olmalı (global ayar, çubuk gizli)")

    # N8 · yalnız dikey kap yazar
    okuyucu_n8 = govde(kabuk, "SKKaydirmaOkuyucu")
    if "onScrollGeometryChange(for: SKKaydirmaOlcusu.self)" not in okuyucu_n8 \
            or "guard olcu.dikey else {" not in okuyucu_n8 \
            or "NavigatorKuculmesi.skKabuk.kaydirdi(olcu.ofset)" not in okuyucu_n8 \
            or "SKUstKayma.icin(dunya).yaz(olcu.ofset)" not in okuyucu_n8:
        hata.append("N8 okuyucu yatay kabın yayınını yutmuyor (`guard olcu.dikey`) ya da ölçüyü iki kanala yazmıyor")
    olcu = govde(kabuk, "SKKaydirmaOlcusu")
    if "icerikBoyu > kapBoyu + 0.5" not in olcu:
        hata.append("N8 `SKKaydirmaOlcusu.dikeyMi` saf kararı `icerikBoyu > kapBoyu + 0.5` değil")
    if "dikey: SKKaydirmaOlcusu.dikeyMi(icerikBoyu: g.contentSize.height," not in okuyucu_n8:
        hata.append("N8 `dikey` ölçüsü kabın içerik/kap boyundan üretilmiyor")

    # N7 · gezinme çubuğu SK kökünde gizli
    kabuk_govde = govde(kabuk, "SKKabuk")
    if ".toolbar(.hidden, for: .navigationBar)" not in kabuk_govde:
        hata.append("N7 `SKKabuk.body` sistem gezinme çubuğunu gizlemiyor")

    # Y3
    nav_govde = govde(nav, "SKAltNavigator")
    if not nav_govde:
        print("🔴 ÖLÇEMEDİM — `SKAltNavigator` gövdesi dilimlenemedi")
        return 1
    if not re.search(r"\.scaleEffect\(1 - \(1 - Self\.kucukOran\) \* kuculme\.kucul, anchor: \.center\)", nav_govde):
        hata.append("Y3 kapsül `kucul` ile merkezden ölçeklenmiyor (`scaleEffect(…, anchor: .center)`)")
    if not re.search(r"static let kucukOran: CGFloat = 0\.84\b", nav_govde):
        hata.append("Y3 `kucukOran` 0,84 değil (ölçülen: 373 → 313 pt)")
    for yasak in (".opacity(", ".hidden(", ".toolbar(", ".offset("):
        for satir in nav_govde.split("\n"):
            if yasak in satir and "kucul" in satir:
                hata.append(f"Y3 kapsül `kucul` ile `{yasak}` bağlanmış — küçülür, gizlenmez")
    if ".toolbar(.hidden, for: .tabBar)" not in kok:
        hata.append("Y3 sistem sekme çubuğu SK yığınında gizli değil")
    # Kapsül YIĞININ inset'i (M1-E · E-2, gezinme "push/pop tek kapsül"):
    # `SKDunyaSekmesi` NavigationStack'e bir kez takar; kök ve itilen ekran
    # ayrı kapsül taşımaz (geçişte tek cam).
    if kok.count(".modifier(SKAltKapsul())") != 1 or ".modifier(SKAltKapsul())" in kabuk:
        hata.append("Y3 `SKAltKapsul` yığında tek yerde (NavigationStack) değil")
    # KARAR 161 g · X289: itilen kabuk ekranın çipini de taşır (`etkinCip: ekran.skItilenCipi`).
    if ".modifier(SKItilenKabuk(dunya: dunya, cubukIcerikte: ekran.skCubukIcerikte," not in kabuk \
            or ".environment(\\.skKabukIcinde, true)" not in govde(kabuk, "SKItilenKabuk"):
        hata.append("Y3 itilen ekran SK chrome'unu giymiyor (`SKItilenKabuk` + `skKabukIcinde`)")

    # Y4
    if ".preferredColorScheme(TemaYonetici.ortak.tema.renkSemasi)" not in kok:
        hata.append("Y4 SK kökü `preferredColorScheme`i temadan bildirmiyor")
    if "var renkSemasi: ColorScheme" not in tema:
        hata.append("Y4 `SKTema.renkSemasi` yok")

    # Y5
    ust = govde(kabuk, "SKUstCam")
    if not ust:
        print("🔴 ÖLÇEMEDİM — `SKUstCam` gövdesi dilimlenemedi")
        return 1
    efekt = govde(kabuk, "SKUstKaymaEfekti")
    if not efekt:
        print("🔴 ÖLÇEMEDİM — `SKUstKaymaEfekti` gövdesi dilimlenemedi")
        return 1
    if ".modifier(SKUstKaymaEfekti(dunya: dunya))" not in ust:
        hata.append("Y5 üst çubuk kayma efektini takmıyor")
    if "v.offset(y: -min(o, g.size.height + g.safeAreaInsets.top))" not in efekt:
        hata.append("Y5 üst çubuk içerikle 1:1 kaymıyor ya da saat şeridinin altında park ediyor")
    if ".opacity(" in ust or ".opacity(" in efekt:
        hata.append("Y5 üst çubuk soluyor — Reader: hiçbir şey yok olmaz")
    serit = govde(kabuk, "SKSaatSeridi")
    if not serit or "Material" in serit or "material" in serit:
        hata.append("Y5 saat şeridi malzemesiz gradyan değil (Reader TF 2005: içeriksiz koyu şerit)")

    # Y6
    if kanal.count("RDLMotion.honest(RDLMotion.panel)") < 3 or "RDLMotion.state" in kanal.split("import SwiftUI")[-1]:
        hata.append("Y6 kaydırma geçişleri kanon yaydan (`RDLMotion.panel`) değil")
    if not re.search(r"private let esik: CGFloat = 8\b", kanal):
        hata.append("Y6 eşik 8 pt değil (ölçülen ≤ 9 pt)")
    if "guard parmakta else { return }" not in kanal:
        hata.append("Y6 yön değişimi parmak fazına bağlı değil (bounce çubuğu açar)")
    if ".onScrollPhaseChange" not in kabuk or "faz(parmakta: yeni == .interacting)" not in kabuk:
        hata.append("Y6 `SKKabuk` kaydırma fazını kanala yazmıyor")

    if hata:
        print("🔴 SK CHROME — Reader'ın kaydından sapma:")
        for h in hata:
            print(f"   ✕ {h}")
        return 1
    dosya_sayisi = len(list(KABUK.glob("*.swift"))) + 3
    print(f"✅ SK CHROME: 10 yasa · {dosya_sayisi} dosya · sola küçülen kapsül yok · kapsül tek durum, "
          f"üst kayma dünya başına (N1) · kapsül ×0,84 merkezden, gizlenmez · üst çubuk içerikle kayar · "
          f"kök şema bildirir · hareket `RDLMotion.panel`, eşik 8, faz parmak · "
          f"UITabBar.appearance 0 (N5) · nav bar SK kökünde gizli (N7) · yalnız dikey kap yazar (N8)")
    return 0


sys.exit(main())
