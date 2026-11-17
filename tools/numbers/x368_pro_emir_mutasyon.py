#!/usr/bin/env python3
"""X368 · X369 · X370 · X371 — mutasyon koşusu (2026-11-17) · tools/numbers/x368_pro_emir_guard.py

Nöbetin okuduğu Swift ağacının GEÇİCİ kopyası bozulur; nöbet `SK_X368_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI olmalı. KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x368_pro_emir_guard.py"
DEGER = "CryptoHighway/NewComponents/Crypto/CoinValue.swift"
SAYI = "CryptoHighway/SK/Cekirdek/SKSayi.swift"
EMIR = "CryptoHighway/NewComponents/Terminal/LongShortSheet/LongShortSheet.swift"
PNL = "CryptoHighway/View/Main/Activity/PnlAnalysisView.swift"
CIFT = "CryptoHighway/Model/SKCiftDegisim.swift"
CIFT_SES = "CryptoHighway/Model/SKCiftDegisim+Ses.swift"
SES24 = "CryptoHighway/Components/CryptoMarket/SK24SaatSesEtiketi.swift"
DEGER_CV = "CryptoHighway/NewComponents/Crypto/CoinValue.swift"
KART_PNL = "CryptoHighway/NewComponents/Activity/PnLInfoCard.swift"
SATIR = "CryptoHighway/NewComponents/Sheets/SelectPairSheet.swift"
KART = "CryptoHighway/NewComponents/Terminal/TerminalMerchantsCard.swift"
DUZEN = "CryptoHighway/NewComponents/Terminal/LongShortSheet/SKEmirKutuDuzeni.swift"
DETAY = "CryptoHighway/View/Main/Pro/CoinDetailView.swift"
AJAN = "CryptoHighway/SK/Terminal/SKAjanDurumu.swift"
YENI = "CryptoHighway/Components/CryptoMarket/X368Mutant.swift"

YENI_YUZDE = '''import SwiftUI
struct X368Mutant: View {
    let p: Double?
    var body: some View { Text(p.map { SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "—%") }
}
'''
YENI_RENK = '''import SwiftUI
struct X368Mutant: View {
    let pair: PairData
    var body: some View { Text(pair.priceChange24h).foregroundStyle(pair.priceChange24h.contains("-") ? Color.rdlZararCH : Color.rdlKazancCH) }
}
'''

YENI_AJAN = '''import Foundation
enum X368MutantAjan { static let p = SKAjanPozisyon(sembol: "BTC", yon: .long, kaldirac: 1, pnlNet: 0, pnlPct: 0, likFiyati: 1, fiyat: 0) }
'''

MUTANTLAR = [
    # Y — X368
    ("M1 CoinValue «—%» geri döner (kusur)", DEGER, 'SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "—" }', 'SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "—%" }', "Y"),
    ("M2 CoinValue TR «%—»", DEGER, 'SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "—" }', 'SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "%—" }', "Y"),
    ("M3 rozet ikinci biçim yolu", DEGER, "Text(yuzdeMetni)",
     'Text(changePct.map { SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "—" + "%")', "Y"),
    ("M4 yuzdeYeri «—» dalı düşer", SAYI, '        if govde == "—" { return govde }\n', "", "Y"),
    ("M5 yuzdeYeri «—» dalı yalnız EN", SAYI, 'if govde == "—" { return govde }', 'if govde == "—" && dil == .en { return govde }', "Y"),
    ("M6 yeni okuyucu «—%» basar", None, None, YENI_YUZDE, "Y"),
    # L — X369 · Onay 292 Kalem 5 (HÜKÜM C)
    ("M7 Limit sayısı sabit 32 (tek başına küçülür, kusur)", EMIR,
     ".font(.inter(normalize(punto), weight: .bold))\n                .foregroundStyle(isLimitPriceActive ? Color.rdlMetin",
     ".font(.inter(normalize(32), weight: .bold))\n                .foregroundStyle(isLimitPriceActive ? Color.rdlMetin", "L"),
    ("M8 K2 Limit sayısına .fixedSize()", EMIR,
     "                .minimumScaleFactor(olcekli ? SKMetinSozlesmesi.asgariOlcek : 1)\n                .padding(.top, normalizeHeight(8))\n\n            Spacer()\n\n            HStack(spacing: normalizeWidth(4)) {",
     "                .minimumScaleFactor(olcekli ? SKMetinSozlesmesi.asgariOlcek : 1)\n                .fixedSize()\n                .padding(.top, normalizeHeight(8))\n\n            Spacer()\n\n            HStack(spacing: normalizeWidth(4)) {", "L"),
    ("M44 K2′ basamak kapsayıcısına yatay .fixedSize", EMIR, "            .transition(.scale.combined(with: .opacity))\n        } else {",
     "            .fixedSize(horizontal: true, vertical: false)\n            .transition(.scale.combined(with: .opacity))\n        } else {", "L"),
    ("M9 hap eşiği kararda sayılmaz", EMIR, "            .modifier(SKHapIdeali())\n", "", "L"),
    ("M10 punto basamağı geri (RET B)", EMIR, "let b = SKMetinSozlesmesi.seritBasamaklari", "let b: [CGFloat] = [1, 0.875, 0.75, 0.75]", "L"),
    ("M53 ForEach adayları (çökme)", EMIR, "                yanYana(b[0]); yanYana(b[1]); yanYana(b[2]); yanYana(b[3])\n",
     "                ForEach(b, id: \\.self) { oran in yanYana(oran) }\n", "L"),
    ("M25 yan yana ölçekli (iki boy döner)", EMIR, "            usdAmountCard(punto: Self.tabanPunto * oran, olcekli: false)\n            limitPriceCard",
     "            usdAmountCard(punto: Self.tabanPunto * oran, olcekli: true)\n            limitPriceCard", "L"),
    ("M45 son çare 0,5 (taban altı)", EMIR, "olcekli ? SKMetinSozlesmesi.asgariOlcek : 1", "olcekli ? 0.5 : 1", "L"),
    ("M46 hap eşiği 0,7", EMIR, ".minimumScaleFactor(SKMetinSozlesmesi.asgariOlcek)\n", ".minimumScaleFactor(0.7)\n", "L"),
    ("M47 Market kipi merdivensiz", EMIR, "                usdAmountCard(punto: Self.tabanPunto * b[1], olcekli: false)\n                usdAmountCard(punto: Self.tabanPunto * b[2], olcekli: false)\n                usdAmountCard(punto: Self.tabanPunto * b[3], olcekli: false)\n",
     "", "L"),
    ("M26 eşit yarım ölçüme girmez", DUZEN, "enGenis * n + aralik * (n - 1)", "idealler.map(\\.width).reduce(0, +) + aralik * (n - 1)", "L"),
    ("M27 hap ideali sıfır", DUZEN, "SKOlcekliIdeal(oran: SKMetinSozlesmesi.asgariOlcek) { content }", "SKOlcekliIdeal(oran: 0) { content }", "L"),
    ("M34 alt alta merdiveni düşer", EMIR, "                altAlta(b[0]); altAlta(b[1]); altAlta(b[2]); altAlta(b[3])\n", "", "L"),
    # G — X370
    ("M11 birimsiz «—» (Onay 292 Kalem 3 RET)", PNL, '{ return ZeroLaw.unknownTight + " GOLD" }', "{ return ZeroLaw.unknownTight }", "G"),
    ("M12 bilinmeyen gold 0 GOLD", PNL, "if b.goldValue == 0 && b.value != 0 { return ZeroLaw.unknownTight", "if false { return ZeroLaw.unknownTight", "G"),
    # C — X371
    ("M13 hacim kapısı yok (0 değişim bilinen sayılır)", CIFT, "guard let h = Double(hacim), h.isFinite, h > 0,", "guard let h = Double(hacim), h.isFinite, h >= 0,", "C"),
    ("M14 bilinmeyen değişim 0'a düşer", CIFT, "              let d = Double(degisim), d.isFinite else { return nil }\n        return d",
     "              let d = Double(degisim), d.isFinite else { return 0 }\n        return d", "C"),
    ("M15 yön ham işaretten (−0,004 kırmızı)", CIFT, "degisim.map { SKSayi.yuzdeYonu($0, hane: 2) } ?? 0", "degisim.map { $0 < 0 ? -1 : ($0 > 0 ? 1 : 0) } ?? 0", "C"),
    ("M16 bilinen sıfır yeşil", SATIR, "yon < 0 ? Color.rdlZararCH : (yon > 0 ? Color.rdlKazancCH : Color.rdlSoluk)",
     "yon < 0 ? Color.rdlZararCH : Color.rdlKazancCH", "C"),
    ("M17 liste ham değişimi basar (kusur)", SATIR, "SKSayi.yuzde(degisim ?? .nan, dil: AppLocale.paraDili, hane: 2)",
     "SKSayi.yuzde(Double(pair.priceChange24h) ?? .nan, dil: AppLocale.paraDili, hane: 2)", "C"),
    ("M18 kart çipi kapısız", KART, "            let degisim = SKCiftDegisim.bilinen(hacim: pair.volume24h, degisim: pair.priceChange24h)\n",
     "            let degisim = Double(pair.priceChange24h)\n", "C"),
    ("M19 kart çipi bilinen sıfır yeşil", KART, "yon < 0 ? Color.rdlZararCH : (yon > 0 ? Color.rdlKazancCH : Color.rdlSoluk)",
     "yon < 0 ? Color.rdlZararCH : Color.rdlKazancCH", "C"),
    ("M20 fiyatsız çift boş", CIFT, 'P1XSymbol.sayi(lastPrice) != nil else { return "—" }', 'P1XSymbol.sayi(lastPrice) != nil else { return "" }', "C"),
    ("M21 yeni okuyucu ham eksi rengi", None, None, YENI_RENK, "C"),
    ("M28 K1 kart çipi yazısı yeşil", KART, ".foregroundStyle(cipRengi)", ".foregroundStyle(Color.rdlKazancCH)", "C"),
    ("M35 K1′ çip metnine iç yeşil", KART, "                .font(.inter(normalize(10), weight: .bold))\n                .monospacedDigit()\n                .foregroundStyle(cipRengi)",
     "                .font(.inter(normalize(10), weight: .bold))\n                .foregroundStyle(Color.brandGreen)\n                .monospacedDigit()\n                .foregroundStyle(cipRengi)", "C"),
    ("M36 K1′ liste metnine iç yeşil", SATIR, "                    .font(.inter(normalize(12), weight: .medium))\n                    .foregroundStyle(yon < 0",
     "                    .font(.inter(normalize(12), weight: .medium))\n                    .foregroundColor(Color.brandGreen)\n                    .foregroundStyle(yon < 0", "C"),
    # C — X377 · Onay 292 Kalem 4
    ("M37 vitrin fiyatı formattedPrice (÷100 yok)", SATIR, "Text(SKCiftFiyati.metin(pair.lastPrice, quoteAsset: pair.quoteAsset, quoteItemName: pair.quoteItemName, dil: AppLocale.paraDili))",
     "Text(formattedPrice(pair.lastPrice, dil: AppLocale.paraDili))", "C"),
    ("M38 liste ham sunucu metni (kusur)", SATIR, "                Text(SKCiftFiyati.metin(pair.lastPrice, quoteAsset: pair.quoteAsset, quoteItemName: pair.quoteItemName, dil: AppLocale.paraDili))\n                    .font(.inter(normalize(14)",
     "                Text(pair.lastPrice ?? \"—\")\n                    .font(.inter(normalize(14)", "C"),
    ("M39 kart formattedPrice'a döner", KART, "Text(SKCiftFiyati.metin(lastPrice, quoteAsset: pair.quoteAsset, quoteItemName: pair.quoteItemName, dil: AppLocale.paraDili))",
     "Text(formattedPrice(lastPrice, dil: AppLocale.paraDili))", "C"),
    ("M40 liste mührü düşer", SATIR, "                    Text(AppLocale.t(\"sim.badge\"))\n", "", "C"),
    ("M41 listeye TradingDisclaimerFooter", SATIR, "                                    .buttonStyle(ScaleButtonStyle())\n                                }\n                            }\n",
     "                                    .buttonStyle(ScaleButtonStyle())\n                                }\n                            }\n                            TradingDisclaimerFooter()\n", "C"),
    ("M42 kapı P1X'i ÷100 etmez", CIFT, "return P1XSymbol.tutar(lastPrice, birim: birim, dil: dil)", "return formattedPrice(lastPrice, dil: dil)", "C"),
    ("M43 biçimsiz fiyat ham basılır", CIFT, "guard let lastPrice, P1XSymbol.sayi(lastPrice) != nil else", "guard let lastPrice else", "C"),
    ("M29 kart çipi zemini yeşil", KART, ".background(Capsule().fill(cipRengi.opacity(0.12)))", ".background(Capsule().fill(Color.rdlKazancCH.opacity(0.12)))", "C"),
    # S — Onay 292 Kalem 2
    ("M48 liste «—» sesi düşer", SATIR, "                    .accessibilityLabel(SKCiftDegisim.sesi(", "                    .accessibilityHint(SKCiftDegisim.sesi(", "S"),
    ("M49 çip «—» sesi düşer", KART, "                .accessibilityLabel(SKCiftDegisim.sesi(", "                .accessibilityHint(SKCiftDegisim.sesi(", "S"),
    ("M50 ses «bekleniyor» (kalıcıda yanlış)", CIFT_SES, 'AppLocale.t("a11y.noun.change24h") + " " + ZeroLaw.unknown', 'AppLocale.t("market.change24h.waiting.a11y")', "S"),
    ("M51 PNL gold sesi birimsiz", PNL, '? "GOLD " + ZeroLaw.unknown : nil', "? ZeroLaw.unknown : nil", "S"),
    ("M58 K2‴ .padding(.top…) satırından SONRA .fixedSize()", EMIR, "            .padding(.top, normalizeHeight(24))\n\n            // X60 · artan yükseklik",
     "            .padding(.top, normalizeHeight(24))\n            .fixedSize()\n\n            // X60 · artan yükseklik", "L"),
    ("M59 K2‴ kardeş Spacer'dan önce yatay .fixedSize", EMIR, "            .padding(.top, normalizeHeight(24))\n\n            // X60 · artan yükseklik",
     "            .padding(.top, normalizeHeight(24))\n            .fixedSize(horizontal: true, vertical: false)\n\n            // X60 · artan yükseklik", "L"),
    ("M54 K2″ çağrı yerinde .fixedSize()", EMIR, "            .fixedSize(horizontal: false, vertical: true)\n            // X60 · hareket kapısı", "            .fixedSize()\n            // X60 · hareket kapısı", "L"),
    ("M55 ses yardımcısı üçüncü hâlsiz", SES24, 'let gorunen = kalici && gorunen == ZeroLaw.unknownTight ? AppLocale.t("a11y.noun.change24h") + " " + ZeroLaw.unknown : gorunen', "let gorunen = gorunen", "S"),
    ("M56 CoinDetail kalıcıyı bildirmez", DETAY, "yuzdeKalici: isItemContext", "yuzdeKalici: false", "S"),
    ("M57 tutarın kaynaksız «—»su okunur", DEGER_CV, ".accessibilityHidden(change == nil && (yuzdeKalici || (changePct == nil && yuzdeBekleniyor)))", ".accessibilityHidden(change == nil && changePct == nil && yuzdeBekleniyor)", "S"),
    ("M52 kart açıklama sesi bağlanmaz", KART_PNL, ".accessibilityLabel(descriptionSesi ?? description)", ".accessibilityLabel(description)", "S"),
    # A — tur 16 aynı tür
    ("M30 CoinDetail yüzde dolar yuvasında (X375 kusuru)", DETAY, "change:    isItemContext ? nil         :", "change:    isItemContext ? itemChangePct :", "A"),
    ("M31 CoinDetail kapısız yüzde", DETAY, "marketplaceVM.pairSnapshot.flatMap { SKCiftDegisim.bilinen(hacim: $0.volume24h ?? \"\", degisim: $0.priceChange24h ?? \"\") }",
     "Double(marketplaceVM.pairSnapshot?.priceChange24h ?? \"\")", "A"),
    ("M32 ajan fiyatı 0 geçer", AJAN, "t.price > 0 { f[s] = t.price }", "t.price >= 0 { f[s] = t.price }", "A"),
    ("M33 süzgeçsiz ikinci ajan kurucusu", None, None, YENI_AJAN, "A"),
    ("KONTROL yorum satırı", CIFT, "    /// Gösterilecek 24 sa yüzdesi;", "    /// Gösterilecek (kontrol) 24 sa yüzdesi;", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X368_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=900)
    return p.returncode, (p.stdout + p.stderr).strip()


def yalniz_swift(dizin: str, adlar: list[str]) -> list[str]:
    return [a for a in adlar if not os.path.isdir(os.path.join(dizin, a)) and not a.endswith((".swift", ".strings"))]


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x368-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway", ignore=yalniz_swift)
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            if dosya is None:
                p = kopya / YENI
                p.write_text(yeni, encoding="utf-8")
                k, c = kos(kopya)
                p.unlink()
            else:
                p = kopya / dosya
                t = p.read_text(encoding="utf-8")
                if eski not in t:
                    print(f"🔴 {ad}: çapa yok ({dosya})")
                    continue
                else:
                    m = t.replace(eski, yeni, 1)
                p.write_text(m, encoding="utf-8")
                k, c = kos(kopya)
                p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            ok = (k == 0) if beklenen is None else (k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines()))
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
