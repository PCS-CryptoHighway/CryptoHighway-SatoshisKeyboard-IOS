#!/usr/bin/env python3
"""X416 AX1 — mutasyon koşusu (2026-11-17) · tools/numbers/x416_ax1_guard.py

Nöbetin okuduğu dosyaların GEÇİCİ kopyası bozulur; nöbet `SK_X416_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI
(V1 için ÖLÇÜLEMEDİ) olmalı — çıktıda o yasa 🔴/⚪ basılmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ.
Karne: `x416_ax1_karnesi.txt`. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x416_ax1_guard.py"
UYG = KOK / "CryptoHighway"
SA = "View/Main/Terminal/SKKapatOnaySayfasi.swift"
CU = "View/Main/Profile/ProfileSubViews/Wallet.swift"
SE = "NewComponents/Terminal/MarketProvenanceLine.swift"
DE = "NewComponents/Terminal/ReforgeTrialBridge.swift"
SC = "Components/Common/UnderlineSegmentedPicker.swift"
PI = "View/Main/Market/Market.swift"
KU = ["View/Main/Profile/ProfileSubViews/Trade.swift", "View/Main/Profile/ProfileSubViews/Friends.swift",
      "View/Main/CryptoHighway/CryptoHighwayHome.swift", "Components/MineRift/BodiesAndChips.swift"]
DOSYALAR = [SA, CU, SE, DE, SC, PI] + KU

MUTANTLAR = [
    # O1 · onay sayfası
    ("M1 ViewThatFits yok (eski sıkışma)", SA,
     "        return ViewThatFits(in: .vertical) {\n            yigin\n            ScrollView(showsIndicators: false) { yigin }\n        }\n",
     "        return yigin\n", "O1"),
    ("M2 kaydırma dalı yok", SA,
     "            yigin\n            ScrollView(showsIndicators: false) { yigin }\n", "            yigin\n", "O1"),
    ("M3 dallar ters (L'de de kayar)", SA,
     "            yigin\n            ScrollView(showsIndicators: false) { yigin }\n",
     "            ScrollView(showsIndicators: false) { yigin }\n            yigin\n", "O1"),
    ("M4 açıklama tek satıra zorlanır", SA,
     "                Text(govde)\n", "                Text(govde)\n                    .lineLimit(1)\n", "O1"),
    ("M5 açıklama küçülür", SA,
     "                Text(govde)\n", "                Text(govde)\n                    .minimumScaleFactor(0.5)\n", "O1"),
    ("M6 üst boşluk yığın dışında", SA,
     "        .padding(.top, normalizeHeight(24))\n\n        return",
     "\n        return", "O1"),
    ("M7 yığın her zaman kayar (içinde ScrollView)", SA,
     "        let yigin = VStack(spacing: normalizeHeight(20)) {\n",
     "        let yigin = VStack(spacing: normalizeHeight(20)) {\n            ScrollView { EmptyView() }\n", "O1"),
    ("M8 açıklama satırı düşer (eksiltme)", SA,
     "            if let govde {\n                Text(govde)\n", "            if let govde {\n                Text(verbatim: govde)\n", "O1"),
    # C1 · cüzdan
    ("M9 kart sabit 240'a döner", CU, "        .frame(height: heroKartBoyu)\n", "        .frame(height: normalizeHeight(240))\n", "C1"),
    ("M10 kart asgarisiz (minHeight)", CU, "        .frame(height: heroKartBoyu)\n", "        .frame(minHeight: normalizeHeight(240))\n", "C1"),
    ("M11 bakiye gövde çapasına döner", CU,
     ".font(.interOlcekli(normalize(32), relativeTo: .largeTitle, weight: .black))",
     ".font(.inter(normalize(32), weight: .black))", "C1"),
    ("M12 bakiye yanlış çapa (.body)", CU,
     ".font(.interOlcekli(normalize(32), relativeTo: .largeTitle, weight: .black))",
     ".font(.interOlcekli(normalize(32), relativeTo: .body, weight: .black))", "C1"),
    ("M13 sabit 240 ek olarak", CU, "        .frame(height: heroKartBoyu)\n",
     "        .frame(height: heroKartBoyu)\n        .frame(height: normalizeHeight(240))\n", "C1"),
    ("M14 kutu büyümez", CU, "{ Font.sinirliOlcek(normalizeHeight(240), .largeTitle) }", "{ normalizeHeight(240) }", "C2"),
    ("M15 kutu yanlış çapa (.caption2)", CU, "{ Font.sinirliOlcek(normalizeHeight(240), .largeTitle) }",
     "{ Font.sinirliOlcek(normalizeHeight(240), .caption2) }", "C2"),
    ("M15b bakiye dikeyde sıkışır", CU, "                .fixedSize(horizontal: false, vertical: true)\n                // Görsel tur 2026-08",
     "                // Görsel tur 2026-08", "C1"),
    ("M16 yıldız alanı sabit 240", CU, "                height: heroKartBoyu,", "                height: normalizeHeight(240),", "C2"),
    ("M17 metin boyu okunmaz", CU, "    @Environment(\\.dynamicTypeSize) private var dinamikTip\n", "", "C2"),
    # P1 · kaynak şeridi
    ("M21 merdiven yok (eski kesik)", SE, "                    SKSigmaMerdiveni {\n", "                    Group {\n", "P1"),
    ("M22 taşınca da tek satır", SE,
     "                            whisper(edgeLine, tekSatir: false)\n", "                            whisper(edgeLine, tekSatir: true)\n", "P1"),
    ("M23 taşınca kaynak satırı düşer (eksiltme)", SE,
     "                            whisper(provenanceLine, tekSatir: false)\n", "", "P1"),
    ("M24 satır kendi oranıyla küçülür", SE, "            .rdlYazi(.satir)\n    }",
     "            .rdlYazi(.satir)\n            .minimumScaleFactor(0.6)\n    }", "P1"),
    ("M25 taşma dalı sarmaz", SE,
     "TallySeridi.basamakAyraci))\n                .fixedSize(horizontal: false, vertical: true)\n",
     "TallySeridi.basamakAyraci))\n                .lineLimit(1)\n", "P1"),
    ("M26 taşma yan yana", SE,
     "                    } tasarsa: {\n                        VStack(alignment: .leading, spacing: normalizeHeight(2)) {",
     "                    } tasarsa: {\n                        HStack(alignment: .top, spacing: normalizeHeight(2)) {", "P1"),
    ("M27 satır merdiven dışında ikinci kez", SE,
     "                    .frame(maxWidth: .infinity)\n                    .allowsHitTesting(false)",
     "                    .frame(maxWidth: .infinity)\n                    .overlay { whisper(edgeLine, tekSatir: true) }\n                    .allowsHitTesting(false)", "P1"),
    # P2 · deneme köprüsü
    ("M28 köprü merdivensiz", DE, "            SKSigmaMerdiveni {\n", "            Group {\n", "P2"),
    ("M29 köprü taşınca kesilir", DE, "fisilti(bolunmez: true).fixedSize(horizontal: false, vertical: true)",
     "fisilti(bolunmez: true).lineLimit(1)", "P2"),
    ("M30 köprü kendi oranıyla", DE, "            .rdlYazi(.mantra)\n",
     "            .rdlYazi(.mantra)\n            .minimumScaleFactor(0.7)\n", "P2"),
    # N1 · ayraç
    ("M32 şerit taşmada ayraç bölünür", SE,
     'whisperGovde(text.replacingOccurrences(of: " · ", with: TallySeridi.basamakAyraci))', "whisperGovde(text)", "N1"),
    ("M33 köprü taşmada ayraç bölünür", DE, "fisilti(bolunmez: true).fixedSize", "fisilti(bolunmez: false).fixedSize", "N1"),
    # S1 · seçici
    ("M34 seçici merdivensiz (eski kırılma)", SC, "        SKSigmaMerdiveni {\n            SKEsitIkiliDuzen",
     "        Group {\n            SKEsitIkiliDuzen", "S1"),
    ("M35 eşit hücre yerine HStack", SC, "SKEsitIkiliDuzen(aralik: 0) { sekmeler }", "HStack(spacing: 0) { sekmeler }", "S1"),
    ("M36 tabanda yan yana kalır", SC, "VStack(spacing: 0) { sekmeler }", "HStack(spacing: 0) { sekmeler }", "S1"),
    ("M37 etiket sarar", SC, "            .foregroundStyle(Color.rdlMetin)\n            .lineLimit(1)\n",
     "            .foregroundStyle(Color.rdlMetin)\n", "S1"),
    ("M38 etiket ölçeği okumaz", SC, ".font(.inter(normalize(12) * olcek, weight: .medium))",
     ".font(.inter(normalize(12), weight: .medium))", "S1"),
    ("M39 etiket kendi oranıyla", SC, "            .lineLimit(1)\n    }\n}",
     "            .lineLimit(1)\n            .minimumScaleFactor(0.5)\n    }\n}", "S1"),
    ("M40 Trade kendi kopyasına döner", KU[0], "UnderlineSegmentedPicker(", "UnderlineSegmentedPickerWithoutFrame(", "S1"),
    # S2 · başlık
    ("M41 başlık tek aday (eski yan yana)", PI, "        ViewThatFits(in: .horizontal) {\n            HStack {",
     "        Group {\n            HStack {", "S2"),
    ("M42 yan yana aday tam oranla ölçülür", PI,
     "SKOlcekliIdeal(oran: SKMetinSozlesmesi.asgariOlcek) { sekmeSecici }", "sekmeSecici", "S2"),
    ("M43 alt alta aralıksız (hücre seçiciye biner)", PI,
     "VStack(alignment: .trailing, spacing: PiyasaKapatTuslari.basUstBoslugu) {",
     "VStack(alignment: .trailing, spacing: 0) {", "S2"),
    ("M44 alt alta tuşlar üstte", PI, "                sekmeSecici\n                kapatTuslari\n            }",
     "                kapatTuslari\n                sekmeSecici\n            }", "S2"),
    ("M45 başlık zemini düşer", PI, "        .background(Color.rdlDerinlik)\n    }\n\n    private var sekmeSecici",
     "    }\n\n    private var sekmeSecici", "S2"),
    # V1
    ("M18 sayfa dosyası yok", SA, None, None, "V1"),
    ("M19 köprü dosyası yok", DE, None, None, "V1"),
    ("M31 şerit dosyası yok", SE, None, None, "V1"),
    ("M20 cüzdan kartı adı değişir", CU, "private var heroBalanceCard: some View {", "private var heroKart: some View {", "V1"),
]

KONTROLLER = [
    ("K1 açıklama yatay payı", SA, "                    .padding(.horizontal, normalizeWidth(32))\n            }\n",
     "                    .padding(.horizontal, normalizeWidth(30))\n            }\n"),
    ("K2 yorum satırında lineLimit", SA, "import SwiftUI\n", "import SwiftUI\n// Text(govde).lineLimit(1) yorumu sayılmaz\n"),
    ("K4 şerit satır aralığı", SE, "                        VStack(alignment: .leading, spacing: normalizeHeight(2)) {\n                            whisper(edgeLine, tekSatir: true)",
     "                        VStack(alignment: .leading, spacing: normalizeHeight(3)) {\n                            whisper(edgeLine, tekSatir: true)"),
    ("K5 seçici çizgi rengi", SC, "    var color: Color = Color.rdlAmberCH\n\n    // X416",
     "    var color: Color = Color.rdlKazancCH\n\n    // X416"),
    ("K3 bakiye yatay nefesi", CU,
     "                .minimumScaleFactor(0.5)\n                // X416: dikeyde",
     "                .minimumScaleFactor(0.55)\n                // X416: dikeyde"),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X416_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=600)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    for d in DOSYALAR:
        q = hedef / "CryptoHighway" / d
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(UYG / d, q)


def bozul(kok: Path, dosya: str, eski, yeni) -> bool:
    p = kok / "CryptoHighway" / dosya
    if eski is None:
        p.unlink()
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

    with tempfile.TemporaryDirectory(prefix="x416-mut-") as t:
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
    yaz(f"x416_ax1 mutasyon: {ok}/{toplam}")
    (KOK / "tools/numbers/x416_ax1_karnesi.txt").write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
