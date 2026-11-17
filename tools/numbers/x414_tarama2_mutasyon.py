#!/usr/bin/env python3
"""X414 TARAMA 2 — mutasyon koşusu (2026-11-17) · tools/numbers/x414_tarama2_guard.py

Nöbetin okuduğu dosyaların GEÇİCİ kopyası bozulur; nöbet `SK_X414_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI
(V1 için ÖLÇÜLEMEDİ) olmalı — çıktıda o yasa 🔴/⚪ basılmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ.
Karne: `x414_tarama2_karnesi.txt`. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x414_tarama2_guard.py"
UYG = KOK / "CryptoHighway"
TU = "Components/CryptoMarket/CloseBearBullButton.swift"
TL = "View/Main/Market/PiyasaKapatTuslari.swift"
PI = "View/Main/Market/Market.swift"
SE = "Components/Common/TradingDisclaimerFooter.swift"
IZ = "SK/KaynakIzi/SKIzKodu.swift"
HU = "Components/CryptoMarket/SKDokunmaHucresi.swift"
TE = "SK/Terminal/SKTerminalKoku.swift"
DOSYALAR = [TU, TL, PI, SE, IZ, HU, TE]

MUTANTLAR = [
    # A1 · tuş hücresi
    ("M1 satır tabanı yok (hücre = yazı + 16 < 44)", TU, ", minHeight: satirTabani)", ")", "A1"),
    ("M2 contentShape yok (yalnız yazı dokunulur)", TU,
     "                .padding(.top, ustPay)\n                .contentShape(Rectangle())\n",
     "                .padding(.top, ustPay)\n", "A1"),
    ("M3 yatay 44 yok", TU, ".frame(minWidth: SKDokunmaHucresi.taban, minHeight: satirTabani)",
     ".frame(minHeight: satirTabani)", "A1"),
    ("M4 yerleşim geri alınmaz", TU, "        .padding(.top, -ustPay)\n", "", "A1"),
    ("M5 satır ölçüyle büyür (ilk kare eksik, kesilir)", TU, "                .padding(.horizontal, normalizeWidth(4))\n",
     "                .padding(.horizontal, normalizeWidth(4))\n                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { _ in }\n", "A1"),
    ("M6 yazı tek satıra zorlanır", TU, "                .foregroundStyle(Color.rdlSolukIkincil)\n",
     "                .foregroundStyle(Color.rdlSolukIkincil)\n                .lineLimit(1)\n", "A1"),
    ("M7 alta taşar", TU, "                .padding(.top, ustPay)\n                .contentShape",
     "                .padding(.top, ustPay)\n                .padding(.bottom, 8)\n                .contentShape", "A1"),
    ("M7b hiza kılavuzu (geçmiyor, ölçüldü)", TU, "        .padding(.top, -ustPay)\n    }",
     "        .padding(.top, -ustPay)\n        .alignmentGuide(VerticalAlignment.center) { d in d.height / 2 }\n    }", "A1"),
    ("M7c taban yanlış (44 + pay)", TU, "max(0, SKDokunmaHucresi.taban - ustPay)", "max(0, SKDokunmaHucresi.taban)", "A1"),
    # A2 · komşu
    ("M8 kardeşler aralıklı (ölü alan)", TL, "        HStack(spacing: 0) {\n            closeButton",
     "        HStack {\n            closeButton", "A2"),
    ("M9 tuşa alt pay (şeride iner)", TL, "            ustPay: Self.basUstBoslugu\n",
     "            ustPay: Self.basUstBoslugu,\n            altPay: 16\n", "A2"),
    ("M10 tuşa üst pay verilmez", TL, "            text: text,\n            ustPay: Self.basUstBoslugu\n",
     "            text: text\n", "A2"),
    ("M11 başlık boşluğu ayrı literal", PI, ".padding(.top, PiyasaKapatTuslari.basUstBoslugu)",
     ".padding(.top, normalizeHeight(16))", "A2"),
    # A3 · şerit
    ("M12 şerit kodu simetrik taşar (kusur geri)", SE,
     "\n                .environment(\\.skIzKomsuPayi, AralikKomsuPayi(ust: 0, alt: SKDokunmaHucresi.taban))", "", "A3"),
    ("M13 şerit kodu üste 16 taşar", SE, "AralikKomsuPayi(ust: 0, alt: SKDokunmaHucresi.taban)",
     "AralikKomsuPayi(ust: 16, alt: SKDokunmaHucresi.taban)", "A3"),
    ("M14 şerit hücre boyunda değil", SE, "            .frame(minHeight: SKDokunmaHucresi.taban, alignment: .top)\n",
     "", "A3"),
    # A4 · iz kodu
    ("M15 iz kodu simetrik taşmaya döner", IZ,
     "                    .padding(.top, tasma.ust)\n                    .padding(.bottom, tasma.alt + tasma.buyume)\n"
     "                    .contentShape(Rectangle())\n                    .padding(.top, -tasma.ust)\n"
     "                    .padding(.bottom, -tasma.alt)",
     "                    .padding(.vertical, Self.dikeyTasma)\n                    .contentShape(Rectangle())\n"
     "                    .padding(.vertical, -Self.dikeyTasma)", "A4"),
    ("M16 iz kodu ortamı okumaz", IZ, "    @Environment(\\.skIzKomsuPayi) private var komsuPayi\n",
     "    private var komsuPayi: AralikKomsuPayi? { nil }\n", "A4"),
    ("M17 katman varsayılan alanla tanır", IZ,
     "SKIzKodu.dokunmaAlani(cerceve.rect, ust: cerceve.tasma.0, alt: cerceve.tasma.1)",
     "SKIzKodu.dokunmaAlani(cerceve.rect)", "A4"),
    ("M18 dokun taşmayı yazmaz", IZ, "        cerceve.rect = yeni\n        cerceve.tasma = tasma\n",
     "        cerceve.rect = yeni\n", "A4"),
    ("M19 yinele taşmayı geçirmez", IZ,
     "cerceve: cerceve.rect, tasma: cerceve.tasma)", "cerceve: cerceve.rect)", "A4"),
    ("M20 dokunma alanı simetrik", IZ,
     "CGRect(x: r.minX, y: r.minY - ust, width: r.width, height: r.height + ust + alt)",
     "r.insetBy(dx: 0, dy: -dikeyTasma)", "A4"),
    ("M21 pay hesabı kod boyunu almaz", IZ,
     "SKDokunmaHucresi.tasma(cizilen: kodBoyu, ustPay: komsuPayi.ust, altPay: komsuPayi.alt)",
     "SKDokunmaHucresi.tasma(cizilen: 12, ustPay: komsuPayi.ust, altPay: komsuPayi.alt)", "A4"),
    # A5 · geometri (saf hesap)
    ("M22 alt taşma paya sınırsız", HU, "let alt = min(max(0, altPay), gerek - ust)", "let alt = max(0, altPay)", "A5"),
    ("M23 hücre 44 değil", HU, "static let taban: CGFloat = 44", "static let taban: CGFloat = 30", "A5"),
    # D1 · başlık
    ("M24 merdiven yok (kesik geri)", TE, "                SKSigmaMerdiveni {\n", "                Group {\n", "D1"),
    ("M25 taşınca yan yana", TE,
     "                } tasarsa: {\n                    VStack(alignment: .leading, spacing: normalize(6)) {",
     "                } tasarsa: {\n                    HStack(alignment: .center, spacing: normalize(6)) {", "D1"),
    ("M26 SANAL $ rozeti düşer (eksiltme)", TE, "        SKSanalDolarRozeti()\n", "", "D1"),
    ("M27 taşınca başlık yok", TE,
     "                    VStack(alignment: .leading, spacing: normalize(6)) {\n"
     "                        SKYuzeyEtiketi(metin: AppLocale.t(\"sk.terminal.grafik.baslik\", sembol))\n",
     "                    VStack(alignment: .leading, spacing: normalize(6)) {\n", "D1"),
    ("M28 LIVE rozeti iki kez", TE, "                        Spacer(minLength: 0)\n                        grafikRozetleri(durum)\n",
     "                        Spacer(minLength: 0)\n                        SKCanliRozeti(durum: durum)\n"
     "                        grafikRozetleri(durum)\n", "D1"),
    # V1
    ("M29 terminal dosyası yok", TE, None, None, "V1"),
    ("M30 hücre dosyası yok", HU, None, None, "V1"),
]

KONTROLLER = [
    ("K1 tuş yorumu", TU, "import SwiftUI\n", "import SwiftUI\n// lineLimit(1) · onGeometryChange yorumu sayılmaz\n"),
    ("K2 şerit yatay boşluğu", SE, ".padding(.horizontal, normalizeWidth(16))", ".padding(.horizontal, normalizeWidth(14))"),
    ("K3 başlık rozet aralığı", TE, "                    HStack(spacing: normalize(6)) {\n                        SKYuzeyEtiketi",
     "                    HStack(spacing: normalize(8)) {\n                        SKYuzeyEtiketi"),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X414_KOK=str(kok))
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

    with tempfile.TemporaryDirectory(prefix="x414-mut-") as t:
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
    yaz(f"x414_tarama2 mutasyon: {ok}/{toplam}")
    (KOK / "tools/numbers/x414_tarama2_karnesi.txt").write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
