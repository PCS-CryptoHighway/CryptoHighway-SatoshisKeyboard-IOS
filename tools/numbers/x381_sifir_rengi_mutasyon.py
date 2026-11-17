#!/usr/bin/env python3
"""X381 · X390 — mutasyon koşusu (2026-11-17) · tools/numbers/x381_sifir_rengi_guard.py

Nöbetin okuduğu Swift ağacının GEÇİCİ kopyası (yalnız `.swift` + iki söz tablosu) bozulur; nöbet `SK_X381_KOK=<kopya>` ile
koşar ve beklenen yasayla KIRMIZI olmalı. Bir kısmı saf gövdeyi bozar: kırmızı swiftc altında KOŞAN vakadan gelir. Her
yüzeyin eski kusuru (sıfırı yeşil / ham işaret / «+$0,00») geri getirilir. KONTROL yeşil kalır. Depoya YAZILMAZ.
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
NOBET = KOK / "tools/numbers/x381_sifir_rengi_guard.py"
A = "CryptoHighway/"
PARCA = A + "SK/Bilesen/SKPiyasaParcalari.swift"
CIP = A + "Components/CryptoMarket/CoinAction.swift"
FAV = A + "Components/CryptoMarket/FavoritesCoins.swift"
PRO = A + "NewComponents/Crypto/ProCoinCard.swift"
DEGER = A + "NewComponents/Crypto/CoinValue.swift"
TICKER = A + "View/Main/Pro/CryptoTickerRow.swift"
STATS = A + "View/Main/Pro/CoinStatsCard.swift"
POZ = A + "Components/CryptoMarket/Positions/PositionsCard.swift"
SINYAL = A + "Components/Signal/SignalHistorySection.swift"
AKT = A + "NewComponents/Activity/ActivityPnl.swift"
BILGI = A + "NewComponents/Activity/PnLInfoCard.swift"
CUZDAN = A + "View/Main/Profile/ProfileSubViews/Wallet.swift"
HIST = A + "View/Main/History/HistoryView.swift"
HISTD = A + "View/Main/History/HistoryDetailView.swift"
ARAMA = A + "Components/CryptoMarket/SearchAndFavoritesSheet/SearchAndFavoritesSheet.swift"
SECICI = A + "Components/CryptoMarket/SelectableTickerPicker.swift"
TR = A + "Localization/tr.lproj/Localizable.strings"
YENI = A + "Components/CryptoMarket/X381Mutant.swift"
ROZ = ".rdlYazi(.rozet)   // X390:"

MUTANTLAR = [
    # Y — yüzey yüzey (eski kusurlar)
    ("M1 Pro kartı sıfırı camgöbeği (X353 hâli)", PRO, "return skYonRengi(SKSayi.yuzdeYonu(dayChangePct), kar: Color.brandCyan, zarar: Color.brandRed.opacity(0.85))",
     "return dayChangePct < 0 ? Color.brandRed.opacity(0.85) : Color.brandCyan", "Y"),
    ("M2 CoinValue tutarı minik artıda «+$0.00»", DEGER, 'tutarGovdesi.map { (tutarYonu > 0 ? "+" : "") + $0 } ?? "—"',
     'change.map { (($0 > 0) ? "+" : "") + SKSayi.fark($0, referans: price, dil: AppLocale.paraDili) } ?? "—"', "Y"),
    ("M3 CoinValue tutar rengi ham işaret", DEGER, "private var tutarRengi: Color { skYonRengi(tutarYonu, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH) }",
     "private var tutarRengi: Color { change.map { $0 < 0 ? Color.rdlZararCH : Color.rdlKazancCH } ?? Color.rdlSoluk }", "Y"),
    ("M4 CoinValue yüzde tutarın renginden (KARAR 160 c)", DEGER, "                        .foregroundStyle(yuzdeRengi)\n",
     "                        .foregroundStyle(tutarRengi)\n", "Y"),
    ("M5 CoinValue yüzde rengi ham işaret", DEGER, "skYonRengi(SKSayi.yuzdeYonu(changePct ?? .nan), kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)",
     "changePct.map { $0 < 0 ? Color.rdlZararCH : Color.rdlKazancCH } ?? Color.rdlSoluk", "Y"),
    ("M6 liste satırı sistem yeşili (Y1)", TICKER, "skYonRengi(SKSayi.yuzdeYonu(yuzde24, hane: 2), kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)",
     "(yuzde24 < 0 ? Color.red : Color.green)", "Y"),
    ("M7 istatistik kartı yüzdesi sıfır yeşil", STATS, "skYonRengi(value.map { SKSayi.yuzdeYonu($0) } ?? 0, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)",
     "value.map { $0 >= 0 ? Color.rdlKazancCH : Color.rdlZararCH } ?? Color.rdlSoluk", "Y"),
    ("M8 net hacim sıfır yeşil", STATS, "skYonRengi(value.map { skGovdeYonu(formatShort($0)) } ?? 0, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)",
     "value.map { $0 >= 0 ? Color.rdlKazancCH : Color.rdlZararCH } ?? Color.rdlSoluk", "Y"),
    ("M9 pozisyon satırı tutarı ham işaret (X364 kusuru)", POZ, "skYonRengi(P1XSymbol.yon(pnlUsd), kar: Color.brandGreen, zarar: Color.brandRed)",
     "isLoss ? Color.brandRed : Color.brandGreen", "Y"),
    ("M10 sinyal geçmişi sıfır yeşil", SINYAL, "skYonRengi(SKSayi.yuzdeYonu(value, hane: 2), kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)",
     "value >= 0 ? Color.rdlKazancCH : Color.rdlZararCH", "Y"),
    ("M11 Activity çipi ham (+0,004 yeşil «$0.00»)", AKT, "let color: Color = skYonRengi(P1XSymbol.yon(value), kar: Color.brandGreen, zarar: Color.brandRed)",
     "let color: Color = value < 0 ? Color.brandRed : (value > 0 ? Color.brandGreen : Color.rdlSolukIkincil)", "Y"),
    ("M12 PNL kartı ham signal", BILGI, "return skYonRengi(P1XSymbol.yon(signal), kar: Color.brandGreen, zarar: Color.brandRed, notr: .rdlMetin)",
     "return signal < 0 ? Color.brandRed : Color.brandGreen", "Y"),
    ("M13 PNL kartı nötrü soluk (büyük değer rdlMetin)", BILGI, "zarar: Color.brandRed, notr: .rdlMetin)", "zarar: Color.brandRed)", "Y"),
    ("M14 cüzdan nötrü eski ton", CUZDAN, "let pnlColor: Color = !bilinen ? Color.rdlSoluk : skYonRengi(yon, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)",
     "let pnlColor: Color = !bilinen || yon == 0 ? Color.rdlMetin.opacity(0.5) : (yon > 0 ? Color.rdlKazancCH : Color.rdlZararCH)", "Y"),
    ("M17 24 sa çipi ham işaret", CIP, "skYonRengi(skMetinYonu(pnl), kar: Color.brandGreen, zarar: Color.brandRed)",
     '(pnl.hasPrefix("-") ? Color.brandRed : Color.brandGreen)', "Y"),
    ("M18 tek kural sıfırı kâra verir", PARCA, "yon > 0 ? kar : (yon < 0 ? zarar : notr)", "yon >= 0 ? kar : zarar", "Y"),
    # 24. denetim şart 2: renk tanımlı kalır ama çizimde kullanılmaz (denetçinin KM1 · KM2'si) + iç atama gölgesi
    ("KM1 istatistik kartı tanımı bırakıp ham işaretle çizer", STATS, "                .foregroundStyle(color)\n",
     "                .foregroundStyle(value.map { $0.sign == .minus } == true ? Color.rdlZararCH : Color.rdlKazancCH)\n", "Y"),
    ("KM1b istatistik kartı metnine iç yeşil", STATS, "                .foregroundStyle(color)\n",
     "                .foregroundColor(Color.rdlKazancCH)\n                .foregroundStyle(color)\n", "Y"),
    ("KM2 Activity çipi tanımı bırakıp ham işaretle çizer", AKT, "                .foregroundStyle(color)\n",
     "                .foregroundStyle(value.sign == .minus ? Color.brandRed : Color.brandGreen)\n", "Y"),
    ("KM2b Activity çipine ikinci atama", AKT, "                .foregroundStyle(color)\n",
     "                .foregroundStyle(color)\n                .foregroundStyle(Color.brandGreen)\n", "Y"),
    # 24. denetim DELTA şart a: tanım pinli ama çizimdeki `color` başka (gölge / kayan tanım / çok satırlı ham üçlü)
    ("KM7 istatistik kartı HStack içinde gölge `let color`", STATS, '            let metin = value.map { SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "—"\n',
     '            let metin = value.map { SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "—"\n            let color = Color.rdlKazancCH\n', "Y"),
    ("KM8 istatistik kartı tanımı başka ada kayar", STATS,
     "        let color: Color = skYonRengi(value.map { SKSayi.yuzdeYonu($0) } ?? 0, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)\n",
     "        let color: Color = Color.rdlKazancCH\n"
     "        let _yr: Color = skYonRengi(value.map { SKSayi.yuzdeYonu($0) } ?? 0, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)\n", "Y"),
    ("KM9 istatistik kartı HStack içinde çok satırlı ham üçlü gölge", STATS,
     '            let metin = value.map { SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "—"\n',
     '            let metin = value.map { SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "—"\n'
     "            let color: Color = (value ?? 0) < 0\n                ? Color.rdlZararCH : Color.rdlKazancCH\n", "Y"),
    # 26. denetim B (a'): pin satırının SONUNA ek (alt dize eşleşir, renk başka) — tam satır çapası öldürür
    ("E1 istatistik kartı pin sonuna .opacity(0)", STATS,
     "zarar: Color.rdlZararCH)\n        HStack(spacing: normalizeWidth(4)) {",
     "zarar: Color.rdlZararCH).opacity(0)\n        HStack(spacing: normalizeWidth(4)) {", "Y"),
    ("E3 istatistik kartı pin sonuna hep yeşil üçlü", STATS,
     "zarar: Color.rdlZararCH)\n        HStack(spacing: normalizeWidth(4)) {",
     "zarar: Color.rdlZararCH) == .clear ? Color.rdlKazancCH : Color.rdlKazancCH\n        HStack(spacing: normalizeWidth(4)) {", "Y"),
    ("E1b Activity çipi pin sonuna .opacity(0)", AKT,
     "let color: Color = skYonRengi(P1XSymbol.yon(value), kar: Color.brandGreen, zarar: Color.brandRed)\n",
     "let color: Color = skYonRengi(P1XSymbol.yon(value), kar: Color.brandGreen, zarar: Color.brandRed).opacity(0)\n", "Y"),
    ("E1c cüzdan uPnL pin sonuna .opacity(0)", CUZDAN,
     "let pnlColor: Color = !bilinen ? Color.rdlSoluk : skYonRengi(yon, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)\n",
     "let pnlColor: Color = !bilinen ? Color.rdlSoluk : skYonRengi(yon, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH).opacity(0)\n", "Y"),
    ("E1d PNL kartı pin sonuna .opacity(0)", BILGI,
     "return skYonRengi(P1XSymbol.yon(signal), kar: Color.brandGreen, zarar: Color.brandRed, notr: .rdlMetin)\n",
     "return skYonRengi(P1XSymbol.yon(signal), kar: Color.brandGreen, zarar: Color.brandRed, notr: .rdlMetin).opacity(0)\n", "Y"),
    # H — süpürme: yeni yüzey ham işaretle girer
    ("M19 yeni yüzey ham işaretten yeşil", YENI, None,
     "import SwiftUI\nstruct X381Mutant: View { let v: Double\n    var body: some View { Text(\"x\").foregroundStyle(v >= 0 ? Color.rdlKazancCH : Color.rdlZararCH) } }\n", "H"),
    ("M20 yeni yüzey isPositive ile brandGreen", YENI, None,
     "import SwiftUI\nstruct X381Mutant: View { let isPositive: Bool\n    var body: some View { Text(\"x\").foregroundStyle(isPositive ? Color.brandGreen : Color.brandRed) } }\n", "H"),
    ("KM5 yeni yüzey çok satırlı ham üçlü (koşul⏎? renk)", YENI, None,
     "import SwiftUI\nstruct X381Mutant: View { let v: Double\n    var body: some View {\n        Text(\"x\").foregroundStyle(v < 0\n            ? Color.brandRed : Color.brandGreen)\n    }\n}\n", "H"),
    ("KM5b yeni yüzey çok satırlı ham üçlü (koşul ?⏎ renk)", YENI, None,
     "import SwiftUI\nstruct X381Mutant: View { let v: Double\n    var body: some View {\n        Text(\"x\").foregroundStyle(v >= 0 ?\n            Color.rdlKazancCH : Color.rdlZararCH)\n    }\n}\n", "H"),
    # S — saf gövdeler (swiftc)
    ("M21 gövde yönü sıfırı kâr sayar (swiftc: «+$0.00»)", PARCA, '    guard metin.contains(where: { ("1"..."9").contains($0) }) else { return 0 }\n', "", "S"),
    ("M22 gövde yönü eksiyi görmez (swiftc)", PARCA, '    return metin.hasPrefix("-") ? -1 : 1\n}', "    return 1\n}", "S"),
    ("M23 metin yönü işaretsizi kâr sayar (swiftc)", PARCA, 'metin.hasPrefix("-") ? -1 : (metin.hasPrefix("+") ? 1 : 0)', 'metin.hasPrefix("-") ? -1 : 1', "S"),
    ("M24 tek kural nötrü zarara verir (swiftc)", PARCA, "yon > 0 ? kar : (yon < 0 ? zarar : notr)", "yon > 0 ? kar : zarar", "S"),
    # K — kalıcı «—» sesli sözü
    ("M25 5 dk değişimi kalıcı değil (etiketsiz «—»)", STATS, 'value: change5m, kalici: true)', "value: change5m)", "K"),
    ("M26 1 sa eşya bağlamında da «—» okunur", STATS, "value: change1h, kalici: degisimKaynaksiz)", "value: change1h)", "K"),
    ("M27 kalıcı «—» etiketi görünen bayt", STATS, ".sk24SaatSesi(value == nil && kalici ? ZeroLaw.unknown : metin, bekleniyor: bekleyenSes && value == nil)",
     ".sk24SaatSesi(metin, bekleniyor: bekleyenSes && value == nil)", "K"),
    ("M28 net hacim «—» sesli sözsüz", STATS, "                        .accessibilityLabel(netVol.map(formatShort) ?? ZeroLaw.unknown)", "", "K"),
    ("M29 işlem adedi «bekleniyor» der (kalıcıda yanlış bilgi)", STATS, ".accessibilityLabel(travers24h.map(formatCount) ?? ZeroLaw.unknown)",
     '.accessibilityLabel(travers24h.map(formatCount) ?? AppLocale.t("market.change24h.waiting.a11y"))', "K"),
    ("M30 «BİLİNMİYOR» söz tablosuna yazıldı (YASA-12)", TR, '"a11y.noun.change24h" = "24 saatlik değişim";',
     '"a11y.noun.change24h" = "24 saatlik değişim";\n"a11y.x381.mutant" = "BİLİNMİYOR";', "K"),
    # Z — «SANAL $» mührü tek rol (X390)
    ("M31 HistoryView 7 pt geri (X390 kusuru)", HIST, ROZ,
     ".font(.system(size: normalize(7), weight: .black, design: .monospaced))\n                        .skHarfAraligi(2)   // X390:", "Z"),
    ("M32 HistoryDetailView rol yok", HISTD, ROZ, ".font(.system(size: normalize(7), weight: .black, design: .monospaced))   // X390:", "Z"),
    ("M33 CoinValue 8 pt rounded", DEGER, ROZ, ".font(.system(size: normalize(8), weight: .bold, design: .rounded))   // X390:", "Z"),
    ("M34 cüzdan 8 pt rounded", CUZDAN, ROZ, ".font(.system(size: normalize(8), weight: .bold, design: .rounded))   // X390:", "Z"),
    ("M35 arama sayfası caption2", ARAMA, ROZ, ".font(.caption2.weight(.bold).monospaced())   // X390:", "Z"),
    ("M36 Piyasa başlığı rozet + elle aralık", CIP, ROZ, ".rdlYazi(.rozet)\n                    .tracking(0.5)   // X390:", "Z"),
    ("M37 seçici şerit caption2", SECICI, ROZ, ".font(.caption2.weight(.bold).monospaced())   // X390:", "Z"),
    ("M38 mühür sayısı arttı (yeni biçimsiz mühür)", YENI, None,
     "import SwiftUI\nstruct X381Mutant: View {\n    var body: some View {\n        Text(AppLocale.t(\"sim.badge\"))\n            .rdlYazi(.rozet)\n    }\n}\n", "Z"),
]

KONTROL = ("K0 dokunulmamış kopya", None, None, None, None)


def kopya(hedef: Path) -> None:
    kaynak = KOK / "CryptoHighway"
    for f in kaynak.rglob("*"):
        if f.is_file() and (f.suffix == ".swift" or f.name == "Localizable.strings"):
            rel = f.relative_to(KOK)
            if any(p.startswith(".") for p in rel.parts):
                continue
            d = hedef / rel
            d.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, d)


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X381_KOK=str(kok))
    d = subprocess.run([sys.executable, "-I", str(NOBET)], env=env, capture_output=True, text=True, timeout=900)
    return d.returncode, d.stdout + d.stderr


def main() -> int:
    olu = 0
    with tempfile.TemporaryDirectory(prefix="x381-mut-") as t:
        k = Path(t) / "kontrol"
        kopya(k)
        rc, out = kos(k)
        if rc != 0:
            print(f"🔴 KONTROL kırmızı:\n{out}")
            return 1
        print("✅ K0 dokunulmamış kopya yeşil")
        for i, (ad, rel, eski, yeni, harf) in enumerate(MUTANTLAR):
            m = Path(t) / f"m{i}"
            if m.exists():
                shutil.rmtree(m)
            shutil.copytree(k, m)
            yol = m / rel
            if eski is None:
                yol.write_text(yeni, encoding="utf-8")
            else:
                metin = yol.read_text(encoding="utf-8")
                if eski not in metin:
                    print(f"🔴 {ad}: çapa bulunamadı")
                    olu += 1
                    shutil.rmtree(m)
                    continue
                yol.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            rc, out = kos(m)
            if rc != 0 and f"   {harf}  " in out:
                print(f"✅ {ad} → {harf} kırmızı")
            else:
                print(f"🔴 {ad}: beklenen {harf} kırmızısı yok (rc {rc})\n{out[-400:]}")
                olu += 1
            shutil.rmtree(m)
    toplam = len(MUTANTLAR) + 1
    print(f"\nmutasyon x381: {toplam - olu}/{toplam}")
    return 1 if olu else 0


raise SystemExit(main())
