#!/usr/bin/env python3
"""X417 AX1 PRO — mutasyon koşusu (2026-11-17) · tools/numbers/x417_ax1_pro_guard.py

Nöbetin okuduğu dosyaların GEÇİCİ kopyası bozulur; nöbet `SK_X417_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI
(V1 için ÖLÇÜLEMEDİ) olmalı — çıktıda o yasa 🔴/⚪ basılmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ.
Karne: `x417_ax1_pro_karnesi.txt`. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x417_ax1_pro_guard.py"
UYG = KOK / "CryptoHighway"
FI = "NewComponents/Crypto/CoinValue.swift"
AR = "NewComponents/Crypto/TimeSelect.swift"
CI = "Components/CryptoMarket/TimeButtons.swift"
KA = "Components/KeyNetwork/KeyNetworkSerit.swift"
DI = "NewComponents/Common/DoctrineSegmentedControl.swift"
TR = "SK/Train/SKTrainKoku.swift"
MO = "SK/Kabuk/SKKabukAnahtari.swift"
SO = "SK/Bilgi/SKIkiKatman.swift"
DOSYALAR = [FI, AR, CI, KA, DI, TR, MO, SO]

MUTANTLAR = [
    # F1 · fiyat kartı
    ("M1 alt alta dizilim yok (kusur geri)", FI, "            if altAltaDizilim {", "            if false {", "F1"),
    ("M2 fiyat iki satıra bölünebilir", FI,
     "                    .font(Self.fiyatYazisi)\n                    .foregroundStyle(Color.rdlMetin)\n                    .skTekSatir()\n",
     "                    .font(Self.fiyatYazisi)\n                    .foregroundStyle(Color.rdlMetin)\n", "F1"),
    ("M3 tablo ölçülmez", FI, "action: { tabloDogal = $0 }", "action: { _ in }", "F1"),
    ("M4 kart eni ölçülmez", FI, "action: { kartEni = $0 }", "action: { _ in }", "F1"),
    ("M5 üst satır merdivensiz (hap koda biner)", FI, "                    SKSigmaMerdiveni {\n", "                    Group {\n", "F1"),
    ("M6 taşınca yan yana", FI,
     "                    } tasarsa: {\n                        VStack(alignment: .leading, spacing: normalizeHeight(4)) {",
     "                    } tasarsa: {\n                        HStack(alignment: .center, spacing: normalizeHeight(4)) {", "F1"),
    ("M7 SANAL $ rozeti düşer (eksiltme)", FI, "                        SKSanalDolarRozeti()\n", "", "F1"),
    ("M8 yan yana dizilim değişir (L kayar)", FI,
     "                    fiyatSutunu(merdivenli: false)\n                    Spacer()\n",
     "                    fiyatSutunu(merdivenli: false)\n                    Spacer(minLength: 16)\n", "F1"),
    ("M9 karar yanlış yönde (G1)", FI, "return fiyat + sutunAraligi + tablo > kart", "return fiyat + sutunAraligi + tablo < kart", "G1"),
    ("M9b ölçü kopyası canlı fiyatı ölçer (40. denetim Ş1)", FI, "Text(Self.olcuDizgesi(priceDigits(price)))",
     "Text(priceDigits(price))", "F1"),
    ("M9c ölçü kopyası orantılı rakam", FI, "                            .monospacedDigit()\n", "", "F1"),
    ("M9d tablo kopyası canlı uçları ölçer", FI, "istatistikTablosu(olcu: true)", "istatistikTablosu(olcu: false)", "F1"),
    ("M9f tablo değeri ölçüde canlı", FI, "olcu ? Self.olcuDizgesi(metin) : metin", "metin", "F1"),
    ("M9e ölçü dizgesi canlı değeri taşır (G1)", FI, "String(s.map { $0.isNumber ? \"0\" : $0 })", "s", "G1"),
    # A1 · aralık satırı
    ("M10 kod hep çiplerin yanında", AR, "            if altAltaDizilim {", "            if false {", "A1"),
    ("M11 çip hücresi koda taşar", AR, "komsuPayi: AralikKomsuPayi(ust: komsuPayi.ust, alt: 0))",
     "komsuPayi: komsuPayi)", "A1"),
    ("M12 kod hücresi çiplere biner", AR,
     "\n                        .environment(\\.skIzKomsuPayi, AralikKomsuPayi(ust: 0, alt: komsuPayi.alt))", "", "A1"),
    ("M13 çipler doğal en yaymaz", CI, "Color.clear.preference(key: AralikSatiriDogalEni.self, value: g.size.width)",
     "Color.clear", "A1"),
    ("M14 karar kodu saymaz (G1)", AR, "return cipler + aralik + kod > satir", "return cipler + aralik > satir", "G1"),
    # K1 · kapı kartı
    ("M15 etiket sabit 52 (ANAHT/AR geri)", KA,
     "                .lineLimit(1)\n                .fixedSize()\n                .frame(minWidth: normalizeWidth(52), alignment: .leading)",
     "                .frame(width: normalizeWidth(52), alignment: .leading)", "K1"),
    ("M16 etiket sarar", KA, "                .lineLimit(1)\n                .fixedSize()\n", "", "K1"),
    ("M17 Grid yok", KA, "        GridRow(alignment: .firstTextBaseline) {", "        HStack(alignment: .firstTextBaseline) {", "K1"),
    # S1 · dilim
    ("M18 tek tek ölçek (rol kuralı)", DI, "                            .lineLimit(1)\n",
     "                            .lineLimit(1)\n                            .minimumScaleFactor(0.5)\n", "S1"),
    ("M19 yazı oransız (kesik geri)", DI, ".font(.inter(normalize(12) * oran,", ".font(.inter(normalize(12),", "S1"),
    ("M20 tabanda alt alta yok", DI, "let yerlesim = d.altAlta ? AnyLayout(VStackLayout(",
     "let yerlesim = false ? AnyLayout(VStackLayout(", "S1"),
    ("M21 ölçü kopyası çizilen oranda", DI, "dilimAdi(item, secili: true, oran: 1)", "dilimAdi(item, secili: true, oran: d.oran)", "S1"),
    ("M22 dilim ladder tabanı delinir (G1)", DI,
     "if dogal * SKMetinSozlesmesi.asgariOlcek <= yanYana {", "if dogal * 0.5 <= yanYana {", "G1"),
    # T1 · Train
    ("M23 sayaçlar yan yana sabit (kesik geri)", TR,
     "        SKSigmaMerdiveni {\n            SKEsitIkiliDuzen(aralik: normalizeWidth(8)) { sayacUclusu(s) }",
     "        Group {\n            SKEsitIkiliDuzen(aralik: normalizeWidth(8)) { sayacUclusu(s) }", "T1"),
    ("M24 taşınca da yan yana", TR, "            VStack(spacing: normalizeWidth(8)) { sayacUclusu(s) }",
     "            HStack(spacing: normalizeWidth(8)) { sayacUclusu(s) }", "T1"),
    ("M25 seri sayacı düşer (eksiltme)", TR,
     "            sayac(\"Daily Streak\", \"sk.train.etiket.seri\", s.dailyStreak > 0 ? TrueScale.exact(s.dailyStreak, dil: AppLocale.paraDili) : ZeroLaw.dayOne)\n    }",
     "    }", "T1"),
    # M1 · mod seçici
    ("M26 mod seçici oransız", MO, "                .environment(\\.skYaziOlcegi, oran)\n", "", "M1"),
    ("M27 mod seçici alt alta yok", MO, "let yerlesim = d.altAlta ? AnyLayout(", "let yerlesim = false ? AnyLayout(", "M1"),
    ("M28 ölçü kopyası çizilmez", MO, "            .background { olcuKopyalari }\n", "", "M1"),
    ("M29 kendi kuralı (dilim kuralı değil)", MO, "DoctrineSegmentedControl.dizilim(dogal: adDogal",
     "Self.dizilim(dogal: adDogal", "M1"),
    # V1
    ("M30 sözleşme dosyası yok", SO, None, None, "V1"),
    ("M31 fiyat kartı bloğu yok", FI, "    // FIYAT-KARTI-DIZILIM:SON\n", "", "V1"),
]

KONTROLLER = [
    ("K1 yorum sayılmaz", FI, "import SwiftUI\n", "import SwiftUI\n// if false { minimumScaleFactor · Spacer(minLength: 16) }\n"),
    ("K2 dilim iç payı (tek kaynak)", DI, "static let dilimIcPayi: CGFloat = 12", "static let dilimIcPayi: CGFloat = 10"),
    ("K3 kapı değer yazısı", KA, ".foregroundStyle(Color.rdlMetin.opacity(0.72))", ".foregroundStyle(Color.rdlMetin.opacity(0.7))"),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X417_KOK=str(kok))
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

    with tempfile.TemporaryDirectory(prefix="x417-mut-") as t:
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
    yaz(f"x417_ax1_pro mutasyon: {ok}/{toplam}")
    (KOK / "tools/numbers/x417_ax1_pro_karnesi.txt").write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
