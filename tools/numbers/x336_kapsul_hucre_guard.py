#!/usr/bin/env python3
"""X336 ALT KAPSÜLÜN DOKUNMA HÜCRESİ KAPSÜLÜN DİLİMİDİR — TF 2017 öncesi (2026-11-16) · mutasyon: x336_kapsul_hucre_mutasyon.py

Akış doğrulaması (`TF-2017-kanit/son-dogrulama-79c36e7e/RAPOR-AKIS.md` N4): kapsül küçükken Fun simgesinin ≈ 22 pt solu
(x 61) dokunuş almıyordu, simgenin ortası (x 83) alıyordu. KÖK ölçek değil: `SKAltNavigator.tus` düğmesinin etiketi
`.buttonStyle(.plain)` ile yalnız ÇİZİLEN içerikte (ikon + ad; seçili hücrede hap) dokunuş alıyordu — `.frame(maxWidth:
.infinity)` yerleşimi genişletir, dokunma şeklini genişletmez. Seçili olmayan hücrenin geri kalanı, hücrelerin üstü /
altı ve kapsülün 4 pt'lik iç payı camın (`.background { cam }`) üstündeydi: dokunuş camda yutuluyordu. `scaleEffect`
çizimi ve dokunuşu BİRLİKTE ölçekler (×0,84); küçük hâlde ölü bant görünür oldu çünkü ad / ikon da küçüldü.
Onarım görünümü ve küçülme hareketini DEĞİŞTİRMEZ (KARAR 163 emsali: çizilen şekil aynı, dokunma hücresi büyür).

  H  HÜCRE ŞEKLİ — `tus(_:)` etiketinin zinciri seçili hap `.background`ından SONRA `.frame(maxHeight: .infinity)` +
     `.contentShape(Self.hucreSekli(d))` ile kapanır (hap eski boyunda kalır; hücre kapsülün tam boyunu alır).
     `SKKapsulHucreSekli.path(in:)` kapsülün bandıdır (hücre ortası ± `yari`), uçta `sol` / `sag` kadar dışa genişler.
  U  UÇLAR KAPSÜLÜN İÇ KENARINA DEK — `hucreSekli`: ilk dünya (`SKDunya.allCases.first`) `sol`, son dünya (`.last`)
     `sag` = `normalizeWidth(Self.icPay)`; öteki hücreler 0. HStack'in yan payı AYNI sabit
     (`.padding(.horizontal, normalizeWidth(Self.icPay))`), `icPay` 4; hücreler arası boşluk yok (`HStack(spacing: 0)`).
  K  KÖŞELER KAPSÜLÜN İÇİNDE (DENETIM-TUR6 A-3) — uç hücrenin şekli kapsülün yarım dairesiyle kesilir:
     `solR` / `sagR` = `yari` (yalnız o uçta), `UnevenRoundedRectangle(…, style: .circular).path(in: bant)`;
     `yari` = `normalize(Self.yukseklik) / 2` (çizilen `Capsule()` yarıçapı). Dikdörtgen şekil köşelerin dışındaki
     içeriğin dokunuşunu Fun / Pro'ya çalıyordu (üst kenarda ≈ 30 pt).
  G  GÖRÜNÜM VE HAREKET AYNEN — `kucukOran` 0,84 · `.scaleEffect(1 - (1 - Self.kucukOran) * kuculme.kucul, anchor:
     .center)` · `.frame(height: normalize(Self.yukseklik))` · `.background { cam }` · hücre `.frame(maxWidth: .infinity,
     minHeight: 44)` + `.padding(.vertical, normalize(4))` · hap `Capsule().fill(tint.opacity(0.13))` ·
     `.buttonStyle(.plain)`; dosyada `allowsHitTesting` yok.
  V1 ÖLÇÜLEBİLİRLİK — dosya okunur, çıpalar bulunur; değilse 🔴.

Kök: `SK_X336_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X336_KOK") or Path(__file__).resolve().parents[2])
NAV = KOK / "CryptoHighway" / "SK" / "Kabuk" / "SKAltNavigator.swift"
DUNYA = KOK / "CryptoHighway" / "SK" / "Kabuk" / "SKDunya.swift"


def kodsuz(s: str) -> str:
    return "\n".join(l.split("//")[0] if "//" in l and '"' not in l.split("//")[0] else l for l in s.split("\n")
                     if not l.strip().startswith("//") and not l.strip().startswith("///"))


def govde(t: str, bas: str) -> str:
    i = t.find(bas)
    if i < 0:
        return ""
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j:k + 1]
    return ""


def main() -> int:
    yasa: dict[str, list[str]] = {"H": [], "U": [], "K": [], "G": [], "V1": []}
    try:
        t = kodsuz(NAV.read_text(encoding="utf-8"))
    except OSError as e:
        print(f"🔴 x336_kapsul_hucre:\n   V1  okunamadı: {NAV.name} ({e})")
        return 1

    tus = govde(t, "private func tus(_ d: SKDunya)")
    body = govde(t, "var body: some View")
    sekil = govde(t, "struct SKKapsulHucreSekli: Shape")
    hucre = govde(t, "static func hucreSekli(_ d: SKDunya)")
    for ad, g in (("tus(_:)", tus), ("body", body), ("SKKapsulHucreSekli", sekil), ("hucreSekli(_:)", hucre)):
        if not g:
            yasa["V1"].append(f"`{ad}` gövdesi yok")
    try:
        dunya = govde(kodsuz(DUNYA.read_text(encoding="utf-8")), "enum SKDunya")
    except OSError:
        dunya = ""
    hucre_sayisi = len(re.findall(r"^\s*case\s+\w+\s*$", dunya, re.M))
    if hucre_sayisi != 5:
        yasa["V1"].append(f"`SKDunya` {hucre_sayisi} dünya (5 beklenir: kapsülün beş hücresi)")
    if yasa["V1"]:
        return rapor(yasa)

    # H — etiket zinciri: hap arka planı → tam boy çerçeve → dokunma şekli, sonra etiket kapanır.
    zincir = re.search(r"\.background\s*\{\s*if\s+secili\s*\{\s*Capsule\(\)\.fill\(tint\.opacity\(0\.13\)\)\s*\}\s*\}"
                       r"\s*\.frame\(maxHeight:\s*\.infinity\)\s*\.contentShape\(Self\.hucreSekli\(d\)\)\s*\}"
                       r"\s*\.buttonStyle\(\.plain\)", tus)
    if not zincir:
        yasa["H"].append("etiket hap `.background` → `.frame(maxHeight: .infinity)` → `.contentShape(Self.hucreSekli(d))` "
                         "ile kapanmıyor (dokunuş yalnız çizilen ikon / adda; hücrenin geri kalanı camda yutulur)")
    if tus.count(".frame(maxHeight: .infinity)") != 1:
        yasa["H"].append(f"`tus` içinde {tus.count('.frame(maxHeight: .infinity)')} tam boy çerçeve (1 beklenir: hap "
                         "arka planından SONRA — öncesindeki çerçeve hapı kapsül boyuna şişirir)")
    if tus.count(".contentShape(") != 1:
        yasa["H"].append(f"`tus` içinde {tus.count('.contentShape(')} dokunma şekli (1 beklenir: hücre)")
    if not re.search(r"let\s+bant\s*=\s*CGRect\(x:\s*r\.minX\s*-\s*sol,\s*y:\s*r\.midY\s*-\s*yari,\s*width:\s*r\.width"
                     r"\s*\+\s*sol\s*\+\s*sag,\s*height:\s*2\s*\*\s*yari\)", sekil):
        yasa["H"].append("`SKKapsulHucreSekli.path` kapsülün bandı (hücre ortası ± `yari`) + uç payı değil")

    # K — köşeler: uç hücrenin şekli kapsülün yarım dairesiyle kesilir (DENETIM-TUR6 A-3).
    if not re.search(r"let\s+solR:\s*CGFloat\s*=\s*sol\s*>\s*0\s*\?\s*yari\s*:\s*0", sekil):
        yasa["K"].append("sol uçta köşe yarıçapı `yari` değil (Fun'ın şekli kapsülün sol köşelerinin DIŞINI alır)")
    if not re.search(r"let\s+sagR:\s*CGFloat\s*=\s*sag\s*>\s*0\s*\?\s*yari\s*:\s*0", sekil):
        yasa["K"].append("sağ uçta köşe yarıçapı `yari` değil (Pro'nun şekli kapsülün sağ köşelerinin DIŞINI alır)")
    if not re.search(r"UnevenRoundedRectangle\(topLeadingRadius:\s*solR,\s*bottomLeadingRadius:\s*solR,\s*"
                     r"bottomTrailingRadius:\s*sagR,\s*topTrailingRadius:\s*sagR,\s*style:\s*\.circular\)\.path\(in:\s*bant\)", sekil):
        yasa["K"].append("şekil `UnevenRoundedRectangle(solR · solR · sagR · sagR, .circular).path(in: bant)` değil")
    if not re.search(r"yari:\s*normalize\(Self\.yukseklik\)\s*/\s*2\b", hucre):
        yasa["K"].append("`hucreSekli` `yari`yı kapsülün yarı boyundan (`normalize(Self.yukseklik) / 2`) okumuyor")
    if "Path(CGRect(" in sekil or re.search(r"return\s+Path\(", sekil) or not re.search(r"return\s+UnevenRoundedRectangle\(", sekil):
        yasa["K"].append("şekil köşesiz bir `Path` döndürüyor (dikdörtgen kapsülün köşe dışını alır)")

    # U — uçlar kapsülün iç kenarına dek, tek sabit.
    if not re.search(r"static let icPay:\s*CGFloat\s*=\s*4\b", t):
        yasa["U"].append("`static let icPay: CGFloat = 4` yok (kapsülün iç payı tek kaynak değil)")
    if ".padding(.horizontal, normalizeWidth(Self.icPay))" not in body:
        yasa["U"].append("HStack yan payı `normalizeWidth(Self.icPay)` değil (pay ile uç dokunma şekli ayrıştı)")
    if "HStack(spacing: 0)" not in body:
        yasa["U"].append("hücreler arası boşluk 0 değil (`HStack(spacing: 0)`): araya ölü bant girer")
    if not re.search(r"let\s+pay\s*=\s*normalizeWidth\(Self\.icPay\)", hucre):
        yasa["U"].append("`hucreSekli` payı `normalizeWidth(Self.icPay)`tan okumuyor")
    if not re.search(r"sol:\s*d\s*==\s*SKDunya\.allCases\.first\s*\?\s*pay\s*:\s*0", hucre):
        yasa["U"].append("ilk dünyanın (Fun) solu kapsülün iç kenarına uzanmıyor")
    if not re.search(r"sag:\s*d\s*==\s*SKDunya\.allCases\.last\s*\?\s*pay\s*:\s*0", hucre):
        yasa["U"].append("son dünyanın (Pro) sağı kapsülün iç kenarına uzanmıyor")

    # G — görünüm ve küçülme aynen.
    for s, neden in (
        ("static let kucukOran: CGFloat = 0.84", "küçülme oranı 0,84 değil"),
        (".scaleEffect(1 - (1 - Self.kucukOran) * kuculme.kucul, anchor: .center)", "ölçek / çapa değişti"),
        (".frame(height: normalize(Self.yukseklik))", "kapsül boyu değişti"),
        (".background { cam }", "cam değişti"),
    ):
        if s not in body and s not in t:
            yasa["G"].append(neden)
    for s, neden in (
        (".frame(maxWidth: .infinity, minHeight: 44)", "hücre yerleşimi değişti"),
        (".padding(.vertical, normalize(4))", "hapın dikey payı değişti"),
        (".buttonStyle(.plain)", "düğme stili değişti"),
    ):
        if s not in tus:
            yasa["G"].append(neden)
    if "allowsHitTesting" in t:
        yasa["G"].append("dosyada `allowsHitTesting` (dokunuş kesilir)")
    return rapor(yasa, hucre_sayisi)


GORUNUM_CIPASI = 8


def rapor(yasa: dict[str, list[str]], hucre_sayisi: int = 0) -> int:
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x336_kapsul_hucre:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x336_kapsul_hucre: H {hucre_sayisi} hücre = kapsülün dilimi (tam boy + dokunma şekli, hap aynen) · U uçlar "
          f"iç kenara dek (icPay 4 tek kaynak, aralık 0) · K uç köşeler kapsülün yarım dairesiyle kesik · G görünüm / ×0,84 küçülme {GORUNUM_CIPASI} çıpa aynen")
    return 0


if __name__ == "__main__":
    sys.exit(main())
