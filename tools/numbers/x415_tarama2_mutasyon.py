#!/usr/bin/env python3
"""X415 TARAMA 2 B — mutasyon koşusu (2026-11-17) · tools/numbers/x415_tarama2_guard.py

İlgili dosyaların GEÇİCİ kopyası bozulur; nöbet `SK_X415_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI
(V1 için ÖLÇÜLEMEDİ) olmalı — çıktıda o yasa 🔴/⚪ basılmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ.
Karne: `x415_tarama2_karnesi.txt`. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x415_tarama2_guard.py"
BA = "CryptoHighway/NewComponents/Common/ToastMessageView.swift"
ME = "CryptoHighway/Components/Tally/TallyMetin.swift"
SE = "CryptoHighway/Components/Tally/TallySeridi.swift"
SA = "CryptoHighway/Components/Tally/TallySayi.swift"
EK = "CryptoHighway/Utils/TurkceSayiEki.swift"
EN = "CryptoHighway/Localization/en.lproj/Tally.strings"
TR = "CryptoHighway/Localization/tr.lproj/Tally.strings"
PR = "tools/numbers/x415_tarama2_probe.swift"
DR = "CryptoHighway/Components/LFAGame/DropMultiplierLockedOverlayHost.swift"
OH = "CryptoHighway/View/Main/OrderHubView.swift"
TM = "CryptoHighway/Components/TrueMind/TrueMindCard.swift"
WA = "CryptoHighway/View/Main/Profile/ProfileSubViews/Wallet.swift"
IR = "CryptoHighway/Components/Identity/IdentityRevealHost.swift"
OB = "CryptoHighway/View/Onboarding/Onboarding.swift"
DL = "CryptoHighway/Components/DayLedger/DayLedgerView.swift"
RD = "CryptoHighway/Extensions&Enums/RDLYazi.swift"
US = "CryptoHighway/View/Main/Profile/ProfileSubViews/UserStats.swift"
DOSYALAR = (BA, ME, SE, SA, EK, EN, TR, PR)

MESAJ = ".font(.monoOlcekli(normalize(11), relativeTo: .body, weight: .medium))"
BASLIK = ".font(.interOlcekli(normalize(13), relativeTo: .body, weight: .semibold))"
GLIF = ".font(.glifOlcekli(normalize(16), relativeTo: .body, weight: .regular))"
ORTAM = "    @Environment(\\.dynamicTypeSize) private var dinamikTip\n"

MUTANTLAR = [
    # B · balon
    ("M1 mesaj sabit punto (kusur geri)", BA, MESAJ,
     ".font(.system(size: normalize(11), weight: .medium, design: .monospaced))", "B1"),
    ("M2 başlık Inter sabit", BA, BASLIK, ".font(.inter(normalize(13), weight: .semibold))", "B1"),
    ("M3 glif sabit", BA, GLIF, ".font(.system(size: normalize(16), weight: .regular))", "B1"),
    ("M4 metin boyu okunmaz", BA, ORTAM, "", "B1"),
    ("M5 mesaj başka çapa (caption2)", BA, MESAJ, ".font(.monoOlcekli(normalize(11), relativeTo: .caption2, weight: .medium))", "B2"),
    ("M6 başlık başka çapa", BA, BASLIK, ".font(.interOlcekli(normalize(13), relativeTo: .headline, weight: .semibold))", "B2"),
    ("M7 glif kutusu sabit", BA,
     ".frame(width: Font.sinirliOlcek(normalize(20), .body), height: Font.sinirliOlcek(normalize(20), .body))",
     ".frame(width: normalize(20), height: normalize(20))", "B1"),
    ("M8 glif kutusu başka çapa", BA,
     ".frame(width: Font.sinirliOlcek(normalize(20), .body), height: Font.sinirliOlcek(normalize(20), .body))",
     ".frame(width: Font.sinirliOlcek(normalize(20), .body), height: Font.sinirliOlcek(normalize(20), .caption2))", "B1"),
    # S · sayı
    ("M9 tf gruplamaz", ME,
     "        let g = TallySayi.gruplu(t(key), args, bicim: { formattedQuantity(Int($0), dil: AppLocale.paraDili) })\n"
     "        return TurkceSayiEki.bicimle(g.sablon, g.args, dil: AppLocale.code)",
     "        TurkceSayiEki.bicimle(t(key), args, dil: AppLocale.code)", "S1"),
    ("M10 tf sabit EN ayracı", ME, "formattedQuantity(Int($0), dil: AppLocale.paraDili)", "formattedQuantity(Int($0), dil: .en)", "S1"),
    ("M11 zincir eşiği ayraçsız", SE, "formattedQuantity($0.esik, dil: dil)", "String($0.esik)", "S1"),
    ("M12 vuruş ayraçsız", SE, '"+\\(formattedQuantity($0.vurus, dil: dil))"', '"+\\($0.vurus)"', "S1"),
    ("M13 satır dili cihazdan", SE, "        let dil = AppLocale.paraDili\n", "        let dil = SKParaDili.en\n", "S1"),
    ("M14 gruplu yardımcı belirteci çevirmez", SA, '            yeni += "%" + konum + "@"\n',
     '            yeni += ns.substring(with: m.range)\n', "S2"),
    ("M15 %% kaçışı da çevrilir", SA, '            guard ns.substring(with: m.range) != "%%" else { continue }\n', "", "S2"),
    ("M16 argüman gruplanmaz", SA, "            if let n = tamSayi(a) { return bicim(n) as NSString }\n",
     "            if let n = tamSayi(a) { return String(n) as NSString }\n", "S2"),
    # TR eki «1.000»ı bin değil son grubu («000» → sıfır) okursa ek kayar (S2 yakalar).
    ("M17 TR eki noktayı binlik saymaz (1.000 → sıfır)", EK,
     'basamak = govde.filter { $0 != "." && $0 != "," }', 'basamak = Array(govde.split(separator: ".").last ?? [])', "S2"),
    # Ş1 · satır
    ("M18 satır yine tek HStack", SE, "        ViewThatFits(in: .horizontal) {\n            HStack(alignment: .top, spacing: normalizeWidth(8)) {\n                kaynakAdi(ad)",
     "        Group {\n            HStack(alignment: .top, spacing: normalizeWidth(8)) {\n                kaynakAdi(ad)", "Ş1"),
    ("M19 yan yana değer sarar", SE, "                kaynakDegeri(deger)\n                    .lineLimit(1)\n",
     "                kaynakDegeri(deger)\n", "Ş1"),
    ("M20 değer küçülür", SE, "            .foregroundStyle(Color.rdlSolukIkincil)\n    }\n\n    // MARK: - Dolap",
     "            .foregroundStyle(Color.rdlSolukIkincil)\n            .minimumScaleFactor(0.7)\n    }\n\n    // MARK: - Dolap", "Ş1"),
    ("M21 ayraç bölünür", SE, 'static let basamakAyraci = "\\u{00A0}·\\u{00A0}"', 'static let basamakAyraci = " · "', "Ş1"),
    ("M22 eşikler düz ayraçla", SE, "        let esikler = TallyTablosu.zincirBasamaklari.map { formattedQuantity($0.esik, dil: dil) }\n            .joined(separator: Self.basamakAyraci)",
     "        let esikler = TallyTablosu.zincirBasamaklari.map { formattedQuantity($0.esik, dil: dil) }\n            .joined(separator: \" · \")", "Ş1"),
    ("M23 alt alta adayda değer üstte", SE, "                kaynakAdi(ad)\n                kaynakDegeri(deger)\n                    .multilineTextAlignment(.leading)",
     "                kaynakDegeri(deger)\n                    .multilineTextAlignment(.leading)\n                kaynakAdi(ad)", "Ş1"),
    # Ş2 · düğüm
    ("M24 düğümler sabit HStack", SE, "            TallyDugumIzgarasi(aralik: normalizeWidth(4), satirAraligi: normalizeHeight(8)) {\n",
     "            HStack(alignment: .top, spacing: normalizeWidth(4)) {\n", "Ş2"),
    ("M25 sütun sayısı dengelenmez (5 + 3)", SA, "        return (adet + satir - 1) / satir\n", "        return sutun\n", "Ş2"),
    ("M26 sütun hep sekiz", SA, "        let sutun = min(adet, max(1, sigan))\n", "        let sutun = adet\n", "Ş2"),
    ("M27 ızgara ideali ölçmez", SE, "$0.sizeThatFits(.unspecified).width }.max() ?? 0\n        let sutun",
     "$0.sizeThatFits(ProposedViewSize(width: 10, height: nil)).width }.max() ?? 0\n        let sutun", "Ş2"),
    # V1
    ("M28 probe yok", PR, None, None, "V1"),
    ("M29 TallySayi yok", SA, None, None, "V1"),
    ("M30 TR şablonu yok", TR, '"tally.locked" = "%1$d\'DE";\n', "", "V1"),
    # K · kardeş ölçek (orkestra: gezerken görülen kusur)
    ("M31 COMBO sabit punto (kusur geri)", DR, ".font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .medium))",
     ".font(.system(size: normalize(10), weight: .medium, design: .monospaced))", "K"),
    ("M32 sayaç sabit punto", DR, "font: .monoOlcekli(normalize(20), relativeTo: .title2, weight: .black),",
     "font: .system(size: normalize(20), weight: .black, design: .monospaced),", "K"),
    ("M33 Order Hub kardeşi sabit", OH, ".font(.monoOlcekli(normalize(11), relativeTo: .caption2, weight: .black))",
     ".font(.system(size: normalize(11), weight: .black, design: .monospaced))", "K"),
    ("M34 TrueMind «1» sabit (rounded)", TM, ".font(.sistemOlcekli(34, relativeTo: .largeTitle, weight: .black, design: .rounded))",
     ".font(.system(size: 34, weight: .black, design: .rounded))", "K"),
    ("M35 Font.system biçimi", DR, ".font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .medium))",
     ".font(Font.system(size: normalize(10), weight: .medium, design: .monospaced))", "K"),
    ("M36 tarayıcı çürür (View/ yok)", "CryptoHighway/View", None, None, "V1"),
    # Ş-B3 kör noktalar (39. denetim): `if` gövdesindeki kardeş · saklanan sabit font
    ("M37 if gövdesinde sabit kardeş", DR, "                Text(AppLocale.t(\"etiket.combo\"))\n",
     "                if comboDisplay > 0 { Text(verbatim: \"x\").font(.system(size: 9)) }\n                Text(AppLocale.t(\"etiket.combo\"))\n", "K"),
    ("M38 saklanan sabit font kardeşi", DR, "                Text(AppLocale.t(\"etiket.combo\"))\n",
     "                let x415Sabit = Font.system(size: 9)\n                Text(verbatim: \"x\").font(x415Sabit)\n                Text(AppLocale.t(\"etiket.combo\"))\n", "K"),
    # Ş-B2 rol çapası
    ("M39 kahraman sayı kardeş çapasında", WA, ".font(.monoOlcekli(normalize(32), relativeTo: .largeTitle, weight: .black))",
     ".font(.monoOlcekli(normalize(32), relativeTo: .caption2, weight: .black))", "KR"),
    ("M40 koşullu çapa ters", US, "relativeTo: ZeroLaw.isWord(scoreText) ? .footnote : .title2",
     "relativeTo: ZeroLaw.isWord(scoreText) ? .title2 : .footnote", "KR"),
    ("M42 başlık yine sabit (KARAR (a) geri)", IR, ".font(.monoOlcekli(normalize(24), relativeTo: .title2, weight: .black))",
     ".font(.system(size: normalize(24), weight: .black, design: .monospaced))", "K"),
    ("M43 14 pt kart başlığı .footnote", OB, "normalize(14), relativeTo: .headline", "normalize(14), relativeTo: .footnote", "KR"),
    ("M44 tek başına yazı rol dışı çapa", DL, "relativeTo: .footnote", "relativeTo: .caption", "KR"),
    ("M45 değişken punto", WA, ".font(.monoOlcekli(normalize(32), relativeTo: .largeTitle, weight: .black))",
     ".font(.monoOlcekli(normalize(boyut), relativeTo: .largeTitle, weight: .black))", "KR"),
    ("M46 rol tablosu kayar (kart başlığı .footnote)", RD, "        case .kartBasligi: return .headline\n",
     "        case .kartBasligi: return .footnote\n", "KR"),
    ("M41 koşullu punto tek çapa", US, "relativeTo: ZeroLaw.isWord(scoreText) ? .footnote : .title2", "relativeTo: .caption2", "KR"),
]

KONTROLLER = [
    ("K3 yığında yorumdaki sabit kardeş", DR, "                Text(AppLocale.t(\"etiket.combo\"))\n",
     "                // Text(\"x\").font(.system(size: 9))\n                Text(AppLocale.t(\"etiket.combo\"))\n"),
    ("K1 balonda yorumda sabit punto", BA, "    var body: some View {\n",
     "    // eski: .font(.system(size: normalize(11)))\n    var body: some View {\n"),
    ("K2 tally dışı satır", SE, "import SwiftUI\n", "import SwiftUI\n// String($0.esik) yorumu sayılmaz\n"),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X415_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=600)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    # K bütün `CryptoHighway/**/*.swift`i tarar (vakum çapası): kopya tam ağaç + şablonlar + probe.
    for p in (KOK / "CryptoHighway").rglob("*.swift"):
        q = hedef / p.relative_to(KOK)
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, q)
    for d in DOSYALAR:
        q = hedef / d
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / d, q)


def bozul(kok: Path, dosya: str, eski, yeni) -> bool:
    p = kok / dosya
    if eski is None:
        shutil.rmtree(p) if p.is_dir() else p.unlink()
        return True
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    ok, toplam = 0, len(MUTANTLAR) + len(KONTROLLER) + 1
    satirlar = []

    def yaz(s: str) -> None:
        print(s, flush=True)
        satirlar.append(s)

    with tempfile.TemporaryDirectory(prefix="x415-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc, _ = kos(temiz)
        yaz(f"  {'✓' if rc == 0 else '✕'} K0 temiz kopya yeşil (rc={rc})")
        ok += rc == 0
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                yaz(f"  ✕ {ad}: çapa bulunamadı")
                shutil.rmtree(d, ignore_errors=True)
                continue
            rc, out = kos(d)
            istenen = 2 if beklenen == "V1" else 1
            isaret = ("⚪ " if beklenen == "V1" else "🔴 ") + beklenen
            tuttu = rc == istenen and isaret in out
            yaz(f"  {'✓' if tuttu else '✕'} {ad} → {beklenen} (rc={rc}, beklenen {istenen})")
            ok += tuttu
            shutil.rmtree(d, ignore_errors=True)
        for ad, dosya, eski, yeni in KONTROLLER:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                yaz(f"  ✕ {ad}: çapa bulunamadı")
                shutil.rmtree(d, ignore_errors=True)
                continue
            rc, _ = kos(d)
            yaz(f"  {'✓' if rc == 0 else '✕'} {ad} yeşil kalır (rc={rc})")
            ok += rc == 0
            shutil.rmtree(d, ignore_errors=True)
    yaz(f"x415_tarama2 mutasyon: {ok}/{toplam}")
    (KOK / "tools/numbers/x415_tarama2_karnesi.txt").write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
