#!/usr/bin/env python3
"""X401 — mutasyon koşusu (2026-11-17) · tools/numbers/x401_grafik_emir_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X401_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
KONTROL yeşil kalır. Depoya YAZILMAZ; karne `x401_grafik_emir_karnesi.txt`. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x401_grafik_emir_guard.py"
KARNE = KOK / "tools/numbers/x401_grafik_emir_karnesi.txt"
ISARET = "CryptoHighway/NewComponents/Crypto/SKGrafikEksenIsaretleri.swift"
BICIM = "CryptoHighway/NewComponents/Crypto/SKGrafikEksenBicimi.swift"
TUS = "CryptoHighway/NewComponents/Terminal/LongShortSheet/SKEmirTusuGorunumu.swift"
EMIR = "CryptoHighway/NewComponents/Terminal/LongShortSheet/LongShortSheet.swift"
GIRDI = "CryptoHighway/Components/CryptoMarket/SKTutarGirdisi.swift"
LIMIT = "CryptoHighway/Components/CryptoMarket/LeverageLimitMarket.swift"
HUCRE = "CryptoHighway/Components/CryptoMarket/SKDokunmaHucresi.swift"
SECICI = "CryptoHighway/Components/CryptoMarket/LimitMarketPicker.swift"
CUBUK = "CryptoHighway/Components/Market/MarketBottomControls.swift"
AKSIYON = "CryptoHighway/Components/CryptoMarket/ActionButton.swift"
TUSTAK = "CryptoHighway/NewComponents/Terminal/SKTusTakimiGirdisi.swift"
NUMPAD = "CryptoHighway/NewComponents/Terminal/TerminalNumpad.swift"
FIYAT = "CryptoHighway/NewComponents/Sheets/PriceSheet.swift"
MANIPD = "CryptoHighway/SK/Ekranlar/Manipulation/SKManipDefterKarti.swift"
MANIPE = "CryptoHighway/SK/Ekranlar/Manipulation/SKManipulationEkrani.swift"
PIYASAVM = "CryptoHighway/View/Main/Market/MarketScreenViewModel.swift"
P1XS = "CryptoHighway/Extensions&Enums/P1XSymbol.swift"
KAYDIRICI = "CryptoHighway/Components/CryptoMarket/LinearDotsSlider.swift"
TERMINALVM = "CryptoHighway/View/Main/Terminal/NewTerminalViewModel.swift"
YENI_SECICI = "CryptoHighway/Components/Market/X401YeniSecici.swift"

ESKI_OPAK = '            .opacity((usdAmountInput == "0" || keyboardMissing) ? 0.5 : 1)\n'
YENI_OPAK_BAS = "            .opacity(SKEmirTusuGorunumu.soluk(\n"

MUTANTLAR = [
    # G — eksen
    ("M1 saniye adımları yok (2 dk pencere dakika söz)", ISARET,
     "        .saniye(1), .saniye(2), .saniye(5), .saniye(10), .saniye(15), .saniye(30),\n", "", "G"),
    ("M2 saniye adımı dakika sözüyle basılır", ISARET, "            if n < 60 { return .saniye }", "            if n < 1 { return .saniye }", "G"),
    ("M3 1 günden uzun pencerede saat adımı tarihsiz", ISARET, "            return pencere > 86_400 ? .gunSaat : .dakika",
     "            return .dakika", "G"),
    ("M4 pencerenin dışına işaret (sağ uç açık değil)", ISARET, "            while k * Double(n) <= sonY, sonuc.count < tavan {",
     "            while k * Double(n) <= sonY + Double(n), sonuc.count < tavan {", "G"),
    ("M5 işaret sınırı 8 (sıkışık eksen)", ISARET, "    static let enCok = 5\n", "    static let enCok = 8\n", "G"),
    ("M6 gün adımı hizasız (her gün işaret)", ISARET, "                if sira % n == 0 { sonuc.append(gun) }", "                sonuc.append(gun)", "G"),
    ("M7 saniye sözü saniyesiz", BICIM, ".minute(.twoDigits).second(.twoDigits).locale(yerel(kimlik))",
     ".minute(.twoDigits).locale(yerel(kimlik))", "G"),
    ("M8 gün + saat sözü gün ve ay taşımaz", BICIM, "Date.FormatStyle.dateTime.day().month(.abbreviated).hour(",
     "Date.FormatStyle.dateTime.hour(", "G"),
    ("M9 sol uç da işaret alır (yarı açık değil)", ISARET, "            var k = (basY / Double(n)).rounded(.down) + 1",
     "            var k = (basY / Double(n)).rounded(.down)", "G"),
    # B — emir tuşu görünümü
    ("M10 eşit tutar da soluk", TUS, "        return tutarP1x > serbestP1x", "        return tutarP1x >= serbestP1x", "B"),
    ("M11 bilinmeyen bakiye «aştı» sayılır", TUS,
     "        guard let serbestP1x, serbestP1x.isFinite, tutarP1x.isFinite else { return false }",
     "        guard let serbestP1x, serbestP1x.isFinite, tutarP1x.isFinite else { return true }", "B"),
    ("M12 soluk kural bakiyeyi okumaz", TUS, "        tutarSifir || klavyeYok || bakiyeyiAsiyor(tutarP1x: tutarP1x, serbestP1x: serbestP1x)",
     "        tutarSifir || klavyeYok", "B"),
    # çapa = bugünkü soluk() çağrısının başı; "OPAK" işareti çağrının tamamını eski satıra indirir (opak_eski)
    ("M13 sayfa eski opaklık satırına döner (bakiye aşımında parlak)", EMIR, YENI_OPAK_BAS, "OPAK", "B"),
    ("M14 tuş bakiye aşımında kapanır (görünüm yerine davranış)", EMIR, "            .disabled(marketFiyatBekleniyor)\n",
     "            .disabled(marketFiyatBekleniyor || usdAmountInput == \"0\")\n", "B"),
    ("M15 tavan yerine toplam bakiye", EMIR, "                serbestP1x: userVM.wallet?.marketAvailableBalance\n",
     "                serbestP1x: userVM.wallet.flatMap { Double($0.usdBalance) }\n", "B"),
    # T — teminat girdisi
    ("M16 virgül silinir (5,5 → 55, X404 öncesi kusur)", GIRDI, "SKAjanKomut.miktarOkuma(metin.trimmingCharacters(in: .whitespaces))", "SKAjanKomut.miktarOkuma(metin.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: \",\", with: \"\"))", "T"),
    ("M17 kutu çıplak Double'a döner", LIMIT, "if let num = SKTutarGirdisi.teminat(newValue),",
     "if let num = Double(newValue),", "T"),
    ("M18 tek kural yerine kendi okuması (belirsiz «1,500» 1,5 olur)", GIRDI, "SKAjanKomut.miktarOkuma(metin.trimmingCharacters(in: .whitespaces))", "Double(metin.replacingOccurrences(of: \",\", with: \".\")).map { .deger($0) } ?? .gecersiz", "T"),
    ("M19 boş alan okunamaz sayılır (eksik yerine yanlış söz)", GIRDI, "!metin.trimmingCharacters(in: .whitespaces).isEmpty && sayi(metin) == nil", "sayi(metin) == nil", "T"),
    # S — emir türü seçicisi (K163)
    ("M20 taşma komşu payını aşar (hücre komşuya biner)", HUCRE, "        let ust = min(max(0, ustPay), gerek / 2)", "        let ust = gerek / 2", "S"),
    ("M21 yetmeyen pay satırı büyütmez (hücre 44 altında)", HUCRE, "        return Tasma(ust: ust, alt: alt, buyume: gerek - ust - alt)", "        return Tasma(ust: ust, alt: alt, buyume: 0)", "S"),
    ("M22 ölçü yokken tam taşma (ilk kare zıplar)", HUCRE, "        guard cizilen > 0, cizilen.isFinite else", "        guard cizilen.isFinite else", "S"),
    ("M23 emir sayfası etiketi hücre kurmaz (yalnız çip dokunulur)", EMIR, "                .frame(minWidth: SKDokunmaHucresi.taban)\n                .contentShape(Rectangle())\n            }\n", "            }\n", "S"),
    ("M24 emir sayfası yerleşimi geri almaz (satır 44'e büyür)", EMIR, "            .padding(.top, -turSeciciTasmasi.ust)\n", "", "S"),
    ("M25 Piyasa çipi saydam zeminle kalır (hücre yok)", SECICI, "                        .contentShape(Rectangle())\n", "", "S"),
    ("M26 Piyasa çağrısı komşu payı yazmaz", LIMIT, "                        ustPay: 8,\n                        altPay: 20\n", "", "S"),
    ("M27 taban 40", HUCRE, "    static let taban: CGFloat = 44", "    static let taban: CGFloat = 40", "S"),
    ("M28 yeni dosya emir türü seçicisi çizer (rol dışı)", None, None, "SECICI_YENI", "S"),
    # B2 — Piyasa çubuğu (33. denetim Ş2)
    ("M29 Piyasa çubuğu bakiye aşımında parlak", CUBUK, "                yonSoluk: SKEmirTusuGorunumu.bakiyeyiAsiyor(", "                yonSolukEski: SKEmirTusuGorunumu.bakiyeyiAsiyor(", "B"),
    ("M30 çubuk tavanı toplam bakiye", CUBUK, "                    serbestP1x: userVM.wallet?.marketAvailableBalance\n", "                    serbestP1x: userVM.wallet.flatMap { Double($0.usdBalance) }\n", "B"),
    ("M31 soluk yön tuşu kapanır (davranış değişir)", AKSIYON, ".disabled(yonKapali)\n                .disabled(yonSayiOkunamaz)\n                \n", ".disabled(yonKapali || yonSoluk)\n                .disabled(yonSayiOkunamaz)\n                \n", "B"),
    ("M32 örtü dokunuşu tutar", AKSIYON, "                .allowsHitTesting(false)\n", "\n", "B"),
    # N — fiyat tuş takımı (KARAR 4 = B)
    ("M33 üçüncü hane kabul edilir", TUSTAK, "            guard kesir.count < ondalikHane else { return m }", "            guard kesir.count <= ondalikHane else { return m }", "N"),
    ("M34 cent kipinde silme tam sayıya düşer", TUSTAK, "        var m = kanonik(metin)\n        if m.count <= 1 { return \"0\" }", "        var m = String(Int(Double(kanonik(metin)) ?? 0))\n        if m.count <= 1 { return \"0\" }", "N"),
    ("M35 ayraç tuşu yazmaz", TUSTAK, "        return m.contains(\".\") ? m : m + \".\"", "        return m", "N"),
    ("M36 PriceSheet cent kipini açmaz", FIYAT, "ondalikHane: kotaDolar ? 2 : 0", "ondalikHane: 0", "N"),
    ("M37 tuş takımı eski tam sayı okumasına döner", NUMPAD, "        input = SKTusTakimiGirdisi.rakamEkle(input, rakam, ondalikHane: ondalikHane)", "        input = String(Int(input + String(rakam)) ?? 0)", "N"),
    ("M38 tutar tuş takımı ondalığa açılır", EMIR, "            TerminalNumpad(\n                input: isLimitPriceActive ? $limitPriceInput : $usdAmountInput,", "            TerminalNumpad(\n                input: isLimitPriceActive ? $limitPriceInput : $usdAmountInput,\n                ondalikHane: 2,", "N"),
    # B3 — kaydırıcı tavanı
    ("M40 kaydırıcı tavanı toplam bakiyeye döner", LIMIT, "max: SKEmirTusuGorunumu.kaydiriciTavani(serbestP1x: userVM.wallet?.marketAvailableBalance)", "max: ((Double(userVM.wallet?.usdBalance ?? \"0\") ?? 0) / P1XSymbol.p1xDolar).rounded(.down)", "B"),
    ("M41 tavan yukarı yuvarlanır (serbestin üstü)", TUS, "        return (serbestP1x / 100).rounded(.down)", "        return (serbestP1x / 100).rounded(.up)", "B"),
    ("M42 bilinmeyen bakiye tam tavan", TUS, "        guard let serbestP1x, serbestP1x.isFinite, serbestP1x > 0 else { return 0 }", "        guard let serbestP1x, serbestP1x.isFinite, serbestP1x > 0 else { return 1_000 }", "B"),
    ("M43 kaydırıcı tavan ≤ taban korumasız", KAYDIRICI, "        guard maxValue > minValue else { return 0 }\n", "", "B"),
    # 33-delta ŞD1 · ŞD2 · ŞD3 · ŞD5
    ("M44 dolgu oyuncu metnine uygulanır («0,05» → $5)", TUSTAK, "        let m = kanonik(metin)\n        let sonraki: String", "        let m = dolguSiz(kanonik(metin))\n        let sonraki: String", "N"),
    ("M45 PriceSheet açılışı dolgulu kurar", FIYAT, "_priceText = State(initialValue: kotaDolar ? SKTusTakimiGirdisi.dolguSiz(SKTusTakimiGirdisi.kanonik(initialPrice)) : initialPrice)", "_priceText = State(initialValue: initialPrice)", "N"),
    ("M46 kesin sınır kalkar (17 hane yazılır)", TUSTAK, "        guard kesinMi(sayi(sonraki), hane: ondalikHane) else { return m }\n", "", "N"),
    ("M47 teklif gönderimi Int64 taşmasına döner", P1XS, "        guard let tam = kesinP1x(p1x(dolarGirdisi: v)) else { return \"0\" }\n        return String(tam)", "        return String(Int64(p1x(dolarGirdisi: v)))", "N"),
    ("M48 Piyasa emri Int64 taşmasına döner", PIYASAVM, "        guard let marginP1x = SKTusTakimiGirdisi.kesinP1x(P1XSymbol.p1x(dolarGirdisi: coinValue.rounded(.down))) else { return }", "        let marginP1x = Int64(P1XSymbol.p1x(dolarGirdisi: coinValue.rounded(.down)))", "N"),
    ("M49 Piyasa çubuğu okunamazda istek yollar", CUBUK, "                yonSayiOkunamaz: SKTutarGirdisi.teminatOkunamaz(marginUsdInput)\n", "", "T"),
    ("M50 Manipulation emirVer çıplak Double", MANIPE, "let fiyat = SKTutarGirdisi.sayi(emirFiyat), let adet = SKTutarGirdisi.sayi(emirAdet)", "let fiyat = Double(emirFiyat), let adet = Double(emirAdet)", "T"),
    ("M51 Manipulation okunamazda sözsüz", MANIPD, "sebep: emirOkunamaz ? AppLocale.t(\"sk.terminal.hata.sayi\")", "sebep: false ? AppLocale.t(\"sk.terminal.hata.sayi\")", "T"),
    ("M52 çubuk Onay 296 sözünü söylemez", AKSIYON, "        } else if yonSayiOkunamaz {", "        } else if false {", "T"),
    # 33-delta ŞE1 — çıplak Int(Double)
    ("M53 kutu kesin sınırsız okur (20 hane coinValue'ya yazılır)", LIMIT, "if let num = SKTutarGirdisi.teminat(newValue),", "if let num = SKTutarGirdisi.sayi(newValue),", "T"),
    ("M54 kaydırıcı → metin çıplak Int'e döner (20 hanede çöker)", LIMIT, "                        guard let tam = SKTusTakimiGirdisi.kesinTam(newValue) else { return }\n                        let textValue = String(tam)\n", "                        let textValue = String(Int(newValue))\n", "E"),
    ("M55 yer tutucu çıplak Int'e döner", LIMIT, "placeholder: SKTusTakimiGirdisi.kesinTam(coinValue).map { String($0) } ?? \"—\",", "placeholder: \"\\(Int(coinValue))\",", "E"),
    ("M56 teminatın kesin sınırı kalkar", GIRDI, "        sayi(metin).flatMap { SKTusTakimiGirdisi.kesinMi($0, hane: 2) ? $0 : nil }\n", "        sayi(metin)\n", "E"),
    ("M57 çubuk sınır aşımında istek yollar (eski okunamaz)", CUBUK, "yonSayiOkunamaz: SKTutarGirdisi.teminatOkunamaz(marginUsdInput)", "yonSayiOkunamaz: SKTutarGirdisi.okunamaz(marginUsdInput)", "T"),
    ("M58 kesinTam kesin sınırsız (2^53+2 geçer)", TUSTAK, "        guard x.isFinite, abs(x) <= kesinTavan else { return nil }\n        return Int(exactly: x.rounded(.towardZero))", "        guard x.isFinite else { return nil }\n        return Int(exactly: x.rounded(.towardZero))", "E"),
    ("M59 tavanliTam kırpmaz (dev bakiye MAX 0)", TUSTAK, "        return kesinTam(min(max(x, -kesinTavan), kesinTavan)) ?? 0\n", "        return kesinTam(x) ?? 0\n", "E"),
    ("M60 emir sayfası MAX çıplak Int'e döner", EMIR, "                    ? SKTusTakimiGirdisi.tavanliTam(marketVM.lastPrice)\n", "                    ? Int(marketVM.lastPrice)\n", "E"),
    ("M61 Terminal alınabilir adet çıplak Int'e döner", TERMINALVM, "let affordableByWallet = SKTusTakimiGirdisi.tavanliTam(quoteBalance / price)", "let affordableByWallet = Int(quoteBalance / price)", "E"),
    ("M62 kaydırıcı etiketi çıplak Int'e döner", KAYDIRICI, "{ v in SKTusTakimiGirdisi.kesinTam(v).map { String($0) } ?? \"—\" }", "{ v in \"\\(Int(v))\" }", "E"),
    # KONTROL
    ("KONTROL eksen dosyasına yorum", ISARET, "    static let enCok = 5\n", "    // kontrol\n    static let enCok = 5\n", None),
    ("KONTROL girdi dosyasına yorum", GIRDI, "    static func sayi(_ metin: String) -> Double? { okuma(metin).deger }\n", "    // kontrol\n    static func sayi(_ metin: String) -> Double? { okuma(metin).deger }\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X401_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=600)
    return p.returncode, (p.stdout + p.stderr).strip()


def yalniz_swift(dizin: str, adlar: list[str]) -> list[str]:
    return [a for a in adlar if not os.path.isdir(os.path.join(dizin, a)) and not a.endswith(".swift")]


def opak_eski(t: str) -> str:
    i = t.find(YENI_OPAK_BAS)
    if i < 0:
        return t
    j = t.find(") ? 0.5 : 1)\n", i)
    return t[:i] + ESKI_OPAK + t[j + len(") ? 0.5 : 1)\n"):]


def main() -> int:
    tamam = 0
    satirlar: list[str] = []
    with tempfile.TemporaryDirectory(prefix="sk-x401-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway", ignore=yalniz_swift)
        k, c = kos(kopya)
        satirlar.append(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        print(satirlar[-1])
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            if dosya is None:
                p = kopya / YENI_SECICI
                p.write_text("import SwiftUI\nstruct X401YeniSecici: View {\n    @State var s = 0\n"
                             "    var body: some View { LimitMarketPicker(items: [\"A\", \"B\"], selection: $s) }\n}\n", encoding="utf-8")
                k, c = kos(kopya)
                p.unlink()
                son = c.splitlines()[-1][:110] if c else ""
                ok = k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines())
                tamam += ok
                satirlar.append(f"{'✅' if ok else '🔴'} {ad} → exit={k} ({beklenen}) {son}")
                print(satirlar[-1])
                continue
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if yeni == "OPAK":
                m = opak_eski(t)
                if m == t:
                    satirlar.append(f"🔴 {ad}: çapa yok ({dosya})")
                    print(satirlar[-1])
                    continue
            else:
                if eski not in t:
                    satirlar.append(f"🔴 {ad}: çapa yok ({dosya})")
                    print(satirlar[-1])
                    continue
                m = t.replace(eski, yeni, 1)
            p.write_text(m, encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:110] if c else ""
            ok = (k == 0) if beklenen is None else (k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines()))
            tamam += ok
            satirlar.append(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
            print(satirlar[-1])
    satirlar.append(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    print(satirlar[-1])
    KARNE.write_text("X401 mutasyon karnesi (x401_grafik_emir_mutasyon.py)\n" + "\n".join(satirlar) + "\n", encoding="utf-8")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
