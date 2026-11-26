#!/usr/bin/env python3
"""X403 · METİN BOYU SINIRI + EMİR SAYFASI TUŞ TAKIMI (2026-11-17 · Onay 294 Kalem 1 · TF 2017 Y-A1)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
TF 2017 son doğrulama A'2a (`RAPOR-AKIS-2A.md` Y-A1): emir sayfası xxxL / AX1'de alt tuş satırı taşıyor,
sayfa kaydırılınca uyum yazısı «Oyun içi işlem — …» son tuş satırının KUTULARININ üstüne biniyor,
«TEMİZLE» kutusundan taşıyor. Uygulamada metin boyu üst sınırı yoktu: `.inter(` (= `Font.custom(_:size:)`)
gövde stiliyle AX5'e kadar büyüyor, AX2–AX5'te hiçbir yüzeyin karesi yok. Onay 294 (`DENETIM-TR-ONAY-294.md`)
HÜKÜM (c): kökte tek sınır AX1, dört pencereye aynı sabit; mono / sistem / glif ölçeği koşulsuz aynı sınıra;
tuş takımı `LazyVGrid` → `Grid` (tembel ızgara ScrollView'da ekran dışı satırı tahmini boyla yerleştiriyordu);
dört eylem etiketi ORTAK oranla (Onay 292 kalem 5 kalıbı).

═══ YASALAR ══════════════════════════════════════════════════════════════════
  S1 · TEK SABİT          — `SKMetinSozlesmesi.enBuyukMetinBoyu: UIContentSizeCategory = .accessibilityMedium`
                            (AX1), tek tanım, `SKIkiKatman.swift`te işaretli blokta.
  S2 · DÖRT PENCERE       — uygulamadaki her `UIWindow(` sitesi (FPSCounterHUD DEBUG hariç) `SKMetinSozlesmesi.
                            pencereSiniri(<pencere>)` çağırır: UIKit sınırı + pencere trait'i `min(oyuncu, AX1)` (ölçüldü:
                            `.sheet` sunumu yalnız trait'ten okuyor) + tek boy gözcüsü; dosya başına bir site, beklenen
                            4 + 1; sözleşme dışında sınır / trait yazımı yok.
  S3 · ÖLÇEKLİ FONT SINIRI — `monoOlcekli` · `sistemOlcekli` · `glifOlcekli` puntoyu `sinirliOlcek`ten alır;
                            `sinirliOlcek` = `min(UIApplication.shared.preferredContentSizeCategory,
                            SKMetinSozlesmesi.enBuyukMetinBoyu)` ile `scaledValue(for:compatibleWith:)`;
                            Font.swift'te sınırsız `scaledValue(for: size)` yok.
  S4 · SWIFTUI KÖKÜ       — ölçüldü: pencerenin sınırı SwiftUI ortamına inmiyor (AX3'te `.inter(` AX1'den büyük;
                            kare `TF-2017-kanit/x403-metin-boyu/ara/`). Her üretim `UIHostingController(` kökü
                            `.skMetinBoyuSiniri()` taşır (= `dynamicTypeSize(...SKMetinSozlesmesi.enBuyukDinamikTip)`,
                            aynı sabitten); `ortakOrtam` zincirinin sonunda; DEBUG köklerinin listesi adlı ve sayılı.
  N1 · GRID               — `TerminalNumpad` gövdesi tembel değil: `LazyVGrid` / `LazyVStack` / `GridItem` yok;
                            `Grid(horizontalSpacing: normalizeWidth(8), verticalSpacing: normalizeHeight(8))` +
                            `GridRow`; hücre `.frame(maxWidth: .infinity, minHeight: 44)` (eşit sütun + 44 pt).
  N2 · ORTAK ORAN         — tek tipografi sitesi `tusYazisi(str, oran:)` (X60 biçimi; `.inter(normalize(eylem ? 13 : 32) × oran`,
                            aralık `eylem ? 1,2 × oran : 0`); eylem etiketi `oran: eylemOrani` +
                            `.lineLimit(1)`; doğal en ölçek 1'deki gizli `fixedSize` kopyadan, EN BÜYÜĞÜ
                            (`PreferenceKey` max); yuva eylem kutusunun eninden; dosyada `minimumScaleFactor` yok;
                            `eylemOlcegi` basamakları `SKMetinSozlesmesi.seritBasamaklari`, tabanı `asgariOlcek`;
                            rakam etiketi `.inter(normalize(32), weight: .medium)` aynen (ölçeksiz).
  N3 · DAVRANIŞ (swiftc)  — gerçek `eylemOlcegi` + gerçek `SKMetinSozlesmesi` derlenir: sığan İLK basamak,
                            sığmazsa taban, ölçü yoksa 1.
  I1 · ÇİP TEK SATIR      — `SignalStreakBar.levelBadge`in iki yazısı (`Lv.N` · seviye adı) `.skTekSatir()` taşır
                            (Onay 294 · 1.i; SE XL'de «Lv.1 BRONZE» kırılıyordu).
  J1 · YORUM DOĞRU        — `.inter(` gövde stiliyle büyür (Onay 294 · 1.j): `Font.swift`te «`inter()` sabit
                            puntodur» yok; `dinamik_tip_guard` düzeltme notunu taşır; taban 1980 değişmez.
  V1 · ÖLÇÜLEMEDİ        — dosya okunamadı / çapa yok / swiftc yok.

Mutasyon: `python3 tools/numbers/x403_metin_boyu_mutasyon.py`. Kök: `SK_X403_KOK` (mutasyon kopyası).
"""
from __future__ import annotations

import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X403_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
IKI = UYG / "SK/Bilgi/SKIkiKatman.swift"
FONT = UYG / "Extensions&Enums/Font.swift"
NUMPAD = UYG / "NewComponents/Terminal/TerminalNumpad.swift"
SINIR = "SKMetinSozlesmesi.enBuyukMetinBoyu"
# Beklenen pencere siteleri (Onay 294 1.a + 1.b). FPSCounterHUD yalnız DEBUG, dokunulmaz.
PENCERELER = {
    "SceneDelegate.swift",
    "Coordinators/AppCoordinator.swift",
    "NewComponents/Pulse/LivingGlassLayer.swift",
    "SK/Sunum/SKSunumPenceresi.swift",
}
MUAF = {"Components/Settings/FPSCounterHUD.swift"}

# Sınırlı üretim kökleri: splash · güncelleme kapısı · bakım · RootView · ortakOrtam × 2 · uyanış × 2 · sunum paneli.
SINIRLI_KOK = 9


def DEBUG_KOKLER_ACIK(rel: str, t: str, konum: int) -> list[tuple[str, int]]:
    """`#if DEBUG` bloğu içindeki kök (ölçüm / vitrin / prob) üretimde yok → sınır istenmez. Ayrıca yalnız
    DEBUG'da derlenen dosyalar (FPS HUD · prob dosyaları) adla."""
    satir = t.count("\n", 0, konum) + 1
    if rel in {"Components/Settings/FPSCounterHUD.swift", "Utils/ProbeGestures.swift",
               "SK/Ors/SKOrsPaneli.swift", "SK/Kabuk/SKIsitmaPrototipi.swift"}:
        return [(rel, satir)]
    once = t[:konum]
    if once.count("#if DEBUG") > once.count("#endif") - once.count("#if !DEBUG") and once.rfind("#if DEBUG") > once.rfind("#endif"):
        return [(rel, satir)]
    return []


YASALAR = {
    "S1": "metin boyu sınırı tek sabit (AX1)",
    "S2": "her pencere aynı sınırı alır",
    "S3": "mono / sistem / glif ölçeği aynı sınırda",
    "S4": "SwiftUI kökleri aynı sınırda",
    "I1": "seviye çipi tek satır",
    "J1": "`.inter(` yorumu doğru, taban aynı",
    "N1": "tuş takımı tembel olmayan Grid",
    "N2": "eylem etiketleri ortak oranla",
    "N3": "eylemOlcegi davranışı (swiftc)",
}

# (doğal, yuva) → beklenen oran. Basamaklar 1 · 0,92 · 0,84 · 0,76.
N3_VAKALAR = [
    (60.0, 86.0, 1.0),     # varsayılan boy, TEMİZLE sığar
    (86.0, 86.0, 1.0),     # tam sınır
    (93.0, 86.0, 0.92),
    (102.0, 86.0, 0.84),
    (103.0, 86.0, 0.76),
    (113.0, 86.0, 0.76),   # taban sınırı (113 × 0,76 = 85,88)
    (130.0, 86.0, 0.76),   # tabanda da sığmaz → taban
    (0.0, 86.0, 1.0),      # ölçü gelmedi → tam boy
    (90.0, 0.0, 1.0),
    (-1.0, 50.0, 1.0),
]
N3_HARNESS = """
import Foundation
import CoreGraphics
let vakalar: [(CGFloat, CGFloat)] = [%s]
for (d, y) in vakalar { print("VAKA|\\(d)|\\(y)|\\(TerminalNumpad.eylemOlcegi(dogal: d, yuva: y))") }
"""


def kodsuz(t: str) -> str:
    """Satır yorumlarını atar (yorumdaki eski kod yasaya girmez)."""
    return "\n".join(re.sub(r"//.*$", "", s) for s in t.splitlines())


def n3_kos(numpad: str, iki: str) -> list[str]:
    blok = re.search(r"// NUMPAD-EYLEM-OLCEK:BAS\n(.*?)// NUMPAD-EYLEM-OLCEK:SON", numpad, re.S)
    soz = re.search(r"\nenum SKMetinSozlesmesi \{.*?\n\}", iki, re.S)
    if not blok or not soz:
        raise RuntimeError("NUMPAD-EYLEM-OLCEK bloğu ya da SKMetinSozlesmesi bulunamadı")
    swiftc = shutil.which("swiftc")
    if not swiftc:
        raise RuntimeError("swiftc yok")
    kaynak = ("import Foundation\nimport CoreGraphics\n" + soz.group(0) + "\nstruct TerminalNumpad {\n"
              + blok.group(1) + "}\n")
    vakalar = ", ".join(f"({d}, {y})" for d, y, _ in N3_VAKALAR)
    with tempfile.TemporaryDirectory(prefix="sk-x403-") as tmp:
        yol = Path(tmp)
        (yol / "Olcek.swift").write_text(kaynak, encoding="utf-8")
        (yol / "main.swift").write_text(N3_HARNESS % vakalar, encoding="utf-8")
        d = subprocess.run([swiftc, "-o", str(yol / "n"), str(yol / "main.swift"), str(yol / "Olcek.swift")],
                           capture_output=True, text=True, timeout=300)
        if d.returncode != 0:
            raise RuntimeError("derlenmedi: " + (d.stderr or "")[-800:])
        k = subprocess.run([str(yol / "n")], capture_output=True, text=True, timeout=60)
    satir = [s.split("|") for s in k.stdout.splitlines() if s.startswith("VAKA|")]
    if len(satir) != len(N3_VAKALAR):
        raise RuntimeError(f"{len(N3_VAKALAR)} vaka beklendi, {len(satir)} okundu")
    hata = []
    for v, (_, _, _, cikti) in zip(N3_VAKALAR, satir):
        if abs(float(cikti) - v[-1]) > 1e-6:
            hata.append(f"girdi {v[:-1]} → {cikti} (beklenen {v[-1]})")
    return hata


def govde(kaynak: str, imza: str) -> str:
    """`imza`dan başlayan işlevin gövdesi (süslü parantez dengesiyle)."""
    i = kaynak.find(imza)
    if i < 0:
        return ""
    j = kaynak.find("{", i)
    derin = 0
    for k in range(j, len(kaynak)):
        if kaynak[k] == "{":
            derin += 1
        elif kaynak[k] == "}":
            derin -= 1
            if derin == 0:
                return kaynak[j:k + 1]
    return ""


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in [*YASALAR, "V1"]}
    try:
        iki = IKI.read_text(encoding="utf-8")
        font = FONT.read_text(encoding="utf-8")
        numpad = NUMPAD.read_text(encoding="utf-8")
    except OSError as e:
        print(f"⚪ V1 ÖLÇÜLEMEDİ — {e}")
        return 2

    # S1 · tek sabit
    blok = re.search(r"// METIN-BOYU-SINIRI:BAS\n(.*?)// METIN-BOYU-SINIRI:SON", iki, re.S)
    if not blok:
        yasa["V1"].append("METIN-BOYU-SINIRI bloğu yok")
    else:
        b = kodsuz(blok.group(1))
        if "extension SKMetinSozlesmesi" not in b or \
                "static let enBuyukMetinBoyu: UIContentSizeCategory = .accessibilityMedium" not in b:
            yasa["S1"].append("sınır `.accessibilityMedium` (AX1) değil ya da SKMetinSozlesmesi'nde değil")
    tanim = 0
    for p in UYG.rglob("*.swift"):
        tanim += len(re.findall(r"\benBuyukMetinBoyu\s*[:=]", kodsuz(p.read_text(encoding="utf-8", errors="replace"))))
    if tanim != 1:
        yasa["S1"].append(f"`enBuyukMetinBoyu` {tanim} kez tanımlı (tek sabit olmalı)")

    # S2 · pencereler
    bulunan: dict[str, int] = {}
    for p in sorted(UYG.rglob("*.swift")):
        rel = str(p.relative_to(UYG))
        t = kodsuz(p.read_text(encoding="utf-8", errors="replace"))
        for m in re.finditer(r"\blet (\w+) = UIWindow\(", t):
            bulunan[rel] = bulunan.get(rel, 0) + 1
            if rel in MUAF:
                continue
            ad = m.group(1)
            sonra = t[m.end():m.end() + 600]
            if f"SKMetinSozlesmesi.pencereSiniri({ad})" not in sonra:
                yasa["S2"].append(f"{rel}: `{ad}` penceresi sınırsız doğuyor")
        for m in re.finditer(r"maximumContentSizeCategory\s*(?<![=!])=(?!=)\s*(\S+)", t):
            if m.group(1) != SINIR and not (rel == "SK/Bilgi/SKIkiKatman.swift" and m.group(1) == "enBuyukMetinBoyu"):
                yasa["S2"].append(f"{rel}: sözleşme dışı sınır `{m.group(1)}`")
        if "traitOverrides.preferredContentSizeCategory" in t and rel != "SK/Bilgi/SKIkiKatman.swift":
            yasa["S2"].append(f"{rel}: metin boyu trait'i sözleşme dışında yazılıyor")
        if re.search(r"UIWindow\((frame|coder)", t):
            yasa["S2"].append(f"{rel}: `let` dışı / çerçeveli UIWindow sitesi (sınır denetlenemez)")
    eksik = PENCERELER - set(bulunan)
    fazla = set(bulunan) - PENCERELER - MUAF
    for rel, n in sorted(bulunan.items()):
        if n > 1:
            yasa["S2"].append(f"{rel}: {n} pencere sitesi (beklenen 1; yeni site gerekçeyle listeye girer)")
    if eksik:
        yasa["V1"].append(f"beklenen pencere sitesi bulunamadı: {sorted(eksik)}")
    if fazla:
        for f in sorted(fazla):
            # yeni site yukarıda sınırla denetlendi; listede olmaması sessiz büyüme demektir
            yasa["S2"].append(f"yeni pencere sitesi listede yok: {f} (PENCERELER'e gerekçeyle eklenir)")

    ps = govde(kodsuz(iki), "static func pencereSiniri(_ pencere: UIWindow) {")
    ty = govde(kodsuz(iki), "private static func sinirliTraitYaz(_ pencere: UIWindow) {")
    if "pencere.maximumContentSizeCategory = enBuyukMetinBoyu" not in ps or "sinirliTraitYaz(pencere)" not in ps \
            or "_ = boyGozcusu" not in ps:
        yasa["S2"].append("pencereSiniri UIKit sınırı + trait + gözcü üçlüsünü kurmuyor")
    if "pencere.traitOverrides.preferredContentSizeCategory = min(UIApplication.shared.preferredContentSizeCategory, enBuyukMetinBoyu)" not in ty:
        yasa["S2"].append("trait sınırı oyuncunun boyu ile AX1'in küçüğü değil (sunulan sayfalar sınırsız kalır)")
    if not re.search(r"forName: UIContentSizeCategory\.didChangeNotification[\s\S]*?where pencere\.maximumContentSizeCategory == enBuyukMetinBoyu \{\s*sinirliTraitYaz\(pencere\)", kodsuz(iki)):
        yasa["S2"].append("boy değişince sınırlı pencereler yeniden yazılmıyor")

    # S4 · SwiftUI kökleri
    if "static var enBuyukDinamikTip: DynamicTypeSize { DynamicTypeSize(enBuyukMetinBoyu) ?? .accessibility1 }" not in kodsuz(iki) \
            or "func skMetinBoyuSiniri() -> some View { dynamicTypeSize(...SKMetinSozlesmesi.enBuyukDinamikTip) }" not in kodsuz(iki):
        yasa["S4"].append("SwiftUI sınırı tek sabitten türemiyor (`enBuyukDinamikTip` / `skMetinBoyuSiniri`)")
    sinirli = 0
    sinirsiz: list[str] = []
    for p in sorted(UYG.rglob("*.swift")):
        rel = str(p.relative_to(UYG))
        t = kodsuz(p.read_text(encoding="utf-8", errors="replace"))
        for m in re.finditer(r"UIHostingController\(rootView:", t):
            # kök ifadesi: aynı satır + parantez dengesi kapanana dek
            k = m.end(); derin = 1
            while k < len(t) and derin:
                derin += {"(": 1, ")": -1}.get(t[k], 0); k += 1
            ifade = t[m.end():k]
            satir = t.count("\n", 0, m.start()) + 1
            if "skMetinBoyuSiniri()" in ifade or "ortakOrtam(" in ifade:
                sinirli += 1
            elif (rel, satir) not in {(r, s) for r, s in DEBUG_KOKLER_ACIK(rel, t, m.start())}:
                sinirsiz.append(f"{rel}:{satir}")
    for s in sinirsiz:
        yasa["S4"].append(f"{s}: üretim kökü sınırsız (`.skMetinBoyuSiniri()` yok)")
    if sinirli != SINIRLI_KOK:
        yasa["S4"].append(f"sınırlı kök sayısı {sinirli} (beklenen {SINIRLI_KOK}; yeni kök gerekçeyle sayılır)")
    oo = govde(kodsuz((UYG / "Coordinators/AppCoordinator.swift").read_text(encoding="utf-8")), "private func ortakOrtam<")
    if not re.search(r"\.id\(dil\)\s*\.skMetinBoyuSiniri\(\)\s*\}$", oo):
        yasa["S4"].append("ortakOrtam zinciri sınırla bitmiyor")

    # S3 · ölçekli font sınırı
    f = kodsuz(font)
    for ad in ("monoOlcekli", "sistemOlcekli", "glifOlcekli"):
        g = govde(f, f"static func {ad}(")
        if not g:
            yasa["V1"].append(f"Font.{ad} bulunamadı")
        elif "sinirliOlcek(size, style)" not in g:
            yasa["S3"].append(f"Font.{ad} puntoyu sinirliOlcek'ten almıyor")
    sg = govde(f, "static func sinirliOlcek(")
    if not sg:
        yasa["V1"].append("Font.sinirliOlcek bulunamadı")
    else:
        if f"min(UIApplication.shared.preferredContentSizeCategory, {SINIR})" not in sg:
            yasa["S3"].append("sinirliOlcek oyuncunun boyunu AX1 sınırıyla kısmıyor")
        if "compatibleWith: UITraitCollection(preferredContentSizeCategory: kategori)" not in sg:
            yasa["S3"].append("sinirliOlcek sınırlı kategoriyle ölçeklemiyor")
    if re.search(r"scaledValue\(for: size\)", f):
        yasa["S3"].append("Font.swift'te sınırsız `scaledValue(for: size)` var")

    # I1 · seviye çipi
    try:
        cip = (UYG / "Components/Signal/SignalStreakBar.swift").read_text(encoding="utf-8")
        lb = govde(kodsuz(cip), "private var levelBadge: some View")
        if not lb:
            yasa["V1"].append("levelBadge bulunamadı")
        else:
            if not re.search(r'Text\(AppLocale\.t\("lfa\.passive\.level", SKSayi\.sayi\(Double\(progress\.signalLevel\), hane: 0, dil: AppLocale\.paraDili\)\)\)\s*\.rdlYazi\(\.satirMetni\)\.bold\(\)\.skTekSatir\(\)', lb):
                yasa["I1"].append("«Lv.N» tek satır değil")
            if not re.search(r"Text\(levelName\)\s*\.rdlYazi\(\.etiket\)\.skTekSatir\(\)", lb):
                yasa["I1"].append("seviye adı tek satır değil")
    except OSError as e:
        yasa["V1"].append(f"SignalStreakBar okunamadı: {e}")

    # J1 · yorum
    if "sabit puntodur" in font:
        yasa["J1"].append("Font.swift hâlâ «`inter()` sabit puntodur» diyor")
    try:
        dt = (KOK / "tools/numbers/dinamik_tip_guard.py").read_text(encoding="utf-8")
        taban = (KOK / "tools/numbers/dinamik_tip_taban.txt").read_text(encoding="utf-8")
        if "Onay 294 · 1.j" not in dt or "GÖVDE stiliyle büyür" not in dt:
            yasa["J1"].append("dinamik_tip_guard düzeltme notu yok")
        ilk = re.search(r"^(\d+)\b", taban, re.M)
        if not ilk or int(ilk.group(1)) > 1980:
            yasa["J1"].append("dinamik_tip_taban.txt 1980'i aşıyor (Onay 294: bu dilim tabanı yükseltmez; mandal yalnız düşer)")
    except OSError as e:
        yasa["V1"].append(f"dinamik_tip okunamadı: {e}")

    # N1 · Grid
    n = kodsuz(numpad)
    for yasak in ("LazyVGrid", "LazyVStack", "LazyHGrid", "GridItem("):
        if yasak in n:
            yasa["N1"].append(f"tembel ızgara / sütun tanımı kaldı: `{yasak}`")
    if "Grid(horizontalSpacing: normalizeWidth(8), verticalSpacing: normalizeHeight(8))" not in n:
        yasa["N1"].append("Grid aralıkları normalizeWidth(8) / normalizeHeight(8) değil")
    if n.count("GridRow {") != 1 or "ForEach(Array(keypadData.enumerated())" not in n:
        yasa["N1"].append("satırlar keypadData'dan GridRow ile kurulmuyor")
    if not re.search(r"\.fixedSize\(horizontal: false, vertical: true\)\s*\.onPreferenceChange\(EylemEtiketiDogalEni\.self\)", n):
        yasa["N1"].append("Grid dikeyde ideal boyunda değil (PriceSheet'te tuşlar esnedi, 36. denetim şart 1)")
    if ".frame(maxWidth: .infinity, minHeight: 44)" not in n:
        yasa["N1"].append("hücre eşit sütun + 44 pt taban değil")

    # N2 · ortak oran
    if "minimumScaleFactor" in n:
        yasa["N2"].append("TerminalNumpad'de etiket başına `minimumScaleFactor` var")
    # Tek tipografi sitesi `tusYazisi` (X60 biçimi aynen; oran yalnız eylemde): tipografi_alfabesi T5 / T7 alfabesi büyümez.
    ty = govde(n, "private func tusYazisi(_ str: String, oran: CGFloat) -> some View {")
    if not re.search(r"\.inter\(\s*normalize\(isActionBtn\(str\) \? 13 : 32\) \* oran,\s*weight: isActionBtn\(str\) \? \.bold : \.medium\s*\)", ty):
        yasa["N2"].append("eylem fontu rolün puntosu (13 bold) × oran değil / rakam 32 medium değil")
    if ".tracking(isActionBtn(str) ? 1.2 * oran : 0)" not in ty or ".monospacedDigit()" not in ty:
        yasa["N2"].append("aralık ortak oranla küçülmüyor (1,2 × oran)")
    if not re.search(r"case \.text\(let str\) where isActionBtn\(str\):\s*tusYazisi\(str, oran: eylemOrani\)\s*\.lineLimit\(1\)", n):
        yasa["N2"].append("eylem etiketi ortak oranla tek satır çizilmiyor")
    if not re.search(r"tusYazisi\(str, oran: 1\)\s*\.lineLimit\(1\)\s*\.fixedSize\(\)\s*\.hidden\(\)"
                     r"\s*\.background\(GeometryReader \{ g in\s*Color\.clear\.preference\(key: EylemEtiketiDogalEni\.self, value: g\.size\.width\)", n):
        yasa["N2"].append("doğal en ölçek 1'deki gizli fixedSize kopyadan ölçülmüyor")
    if "value = max(value, nextValue())" not in n:
        yasa["N2"].append("doğal en dört etiketin EN BÜYÜĞÜ değil")
    if ".onPreferenceChange(EylemEtiketiDogalEni.self) { eylemDogal = $0 }" not in n:
        yasa["N2"].append("eylemDogal ölçüye bağlı değil")
    if not re.search(r"\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.size\.width \} action: \{ en in\s*"
                     r"if case \.text\(let str\) = item, isActionBtn\(str\) \{ eylemYuva = en \}", n):
        yasa["N2"].append("eylemYuva eylem kutusunun eninden ölçülmüyor")
    if "private var eylemOrani: CGFloat { Self.eylemOlcegi(dogal: eylemDogal, yuva: eylemYuva) }" not in n:
        yasa["N2"].append("eylemOrani iki ölçüden türemiyor")
    rakam = re.search(r"case \.text\(let str\):\s*((?:(?!case ).)*?)case \.icon\(let iconName\)", n, re.S)
    if not rakam or not re.search(r"^\s*tusYazisi\(str, oran: 1\)\s*$", rakam.group(1), re.M) or "eylemOrani" in rakam.group(1):
        yasa["N2"].append("rakam etiketi değişmiş (oran 1 olmalı)")
    eb = re.search(r"// NUMPAD-EYLEM-OLCEK:BAS\n(.*?)// NUMPAD-EYLEM-OLCEK:SON", numpad, re.S)
    if eb:
        g = kodsuz(eb.group(1))
        if "SKMetinSozlesmesi.seritBasamaklari.first" not in g or "?? SKMetinSozlesmesi.asgariOlcek" not in g:
            yasa["N2"].append("basamaklar / taban şerit merdiveninden değil")
        sabit = re.findall(r"\b0\.\d+", g)
        if sabit:
            yasa["N2"].append(f"sabit oran yazılmış: {sabit}")

    # N3 · davranış
    try:
        yasa["N3"].extend(n3_kos(numpad, iki))
    except RuntimeError as e:
        yasa["V1"].append(f"N3: {e}")

    kirmizi = [k for k, v in yasa.items() if v and k != "V1"]
    for k in YASALAR:
        if yasa[k]:
            print(f"🔴 {k} {YASALAR[k]}")
            for s in yasa[k]:
                print(f"     · {s}")
        else:
            print(f"✓ {k} {YASALAR[k]}")
    if yasa["V1"]:
        print("⚪ V1 ÖLÇÜLEMEDİ")
        for s in yasa["V1"]:
            print(f"     · {s}")
        return 2
    print("🟢 x403_metin_boyu temiz (AX1 sınırı 4 pencere + 3 ölçekli font · Grid · eylem ortak oran · swiftc 10 vaka)"
          if not kirmizi else "🔴 x403_metin_boyu KIRMIZI")
    return 1 if kirmizi else 0


if __name__ == "__main__":
    sys.exit(main())
