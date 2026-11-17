#!/usr/bin/env python3
"""X364 · X365 · X372 — mutasyon koşusu (2026-11-17) · tools/numbers/x365_piyasa_liste_guard.py

Nöbetin okuduğu Swift ağacının GEÇİCİ kopyası bozulur; nöbet `SK_X365_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI
olmalı. Bir kısmı SAF kaynağı bozar: kırmızı swiftc altında KOŞAN vakadan gelir. KONTROL yeşil kalır. Depoya YAZILMAZ.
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
NOBET = KOK / "tools/numbers/x365_piyasa_liste_guard.py"
A = "CryptoHighway/"
PARCA = A + "SK/Bilesen/SKPiyasaParcalari.swift"
P1X = A + "Extensions&Enums/P1XSymbol.swift"
POZ = A + "Components/CryptoMarket/Positions/PositionsCard.swift"
ISLEM = A + "Components/CryptoMarket/TradesCard.swift"
CIP = A + "Components/CryptoMarket/CoinAction.swift"
FAV = A + "Components/CryptoMarket/FavoritesCoins.swift"
TEKLIK = A + "ViewModel/MarketVM/SKGrafikIstekTekligi.swift"
MVM = A + "ViewModel/MarketViewModel.swift"
PVM = A + "ViewModel/PositionsViewModel.swift"
GRAFIK = A + "Components/CryptoMarket/CandleStickGraph.swift"
YON = A + "Components/CryptoMarket/SKGrafikSuruklemeYonu.swift"
KATMAN = A + "Components/CryptoMarket/SKGrafikDokunmaKatmani.swift"
OVM = A + "ViewModel/OrderViewModel.swift"
TC = A + "NewComponents/Crypto/TradingChart.swift"
MARKET = A + "View/Main/Market/Market.swift"

MUTANTLAR = [
    # R — yuvarlanan sıfır nötr (X364)
    ("M1 satır tutarı ham işaretten (X364 kusuru)", POZ, "skYonRengi(P1XSymbol.yon(pnlUsd), kar: Color.brandGreen, zarar: Color.brandRed)",
     "isLoss ? Color.brandRed : Color.brandGreen", "R"),
    ("M2 satır tutarı yüzde rengini okur", POZ, "                            .foregroundStyle(pnlValueColor)", "                            .foregroundStyle(pnlPercentColor)", "R"),
    ("M3 satır yüzdesi tutarın yönünden (KARAR 160 c)", POZ,
     "skYonRengi(SKSanalDolar.yuzdeYonu(pnlPercent(pnlUsd: pnlUsd, marginUsd: marginUsd)), kar: Color.brandGreen, zarar: Color.brandRed)",
     "skYonRengi(P1XSymbol.yon(pnlUsd), kar: Color.brandGreen, zarar: Color.brandRed)", "R"),
    ("M4 işlem kartı tutarı ham işaretten", ISLEM, "skYonRengi(P1XSymbol.yon(pnlUsd), kar: Color.brandGreen, zarar: Color.brandRed)",
     "isLoss ? Color.brandRed : Color.brandGreen", "R"),
    ("M5 işlem kartı tutarı yüzde rengini okur", ISLEM, "                            .foregroundStyle(pnlValueColor)", "                            .foregroundStyle(pnlPercentColor)", "R"),
    ("M6 sıfır kâr rengine düşer (tek kural)", PARCA, "yon > 0 ? kar : (yon < 0 ? zarar : notr)", "yon >= 0 ? kar : zarar", "R"),
    ("M7 para rengi tek kuraldan kopar", PARCA, "    skYonRengi(SKSanalDolar.yon(usd))\n", "    usd < 0 ? .rdlZarar : .rdlVeri\n", "R"),
    ("M8 P1X yönü ham işaretten (swiftc)", P1X, "        SKSanalDolar.yon(p1x / p1xDolar)\n", "        p1x < 0 ? -1 : (p1x > 0 ? 1 : 0)\n", "R"),
    ("M9 P1X yönü birimi bölmez (swiftc: −0,4 P1X = −$0,004)", P1X, "SKSanalDolar.yon(p1x / p1xDolar)", "SKSanalDolar.yon(p1x)", "R"),
    ("M10 biçimsiz metin zarar sayılır (swiftc)", P1X, "        guard let v = sayi(p1x) else { return 0 }\n        return yon(v)",
     "        guard let v = sayi(p1x) else { return -1 }\n        return yon(v)", "R"),
    ("M11 işaretsiz «%0,00» kâr sayılır (swiftc)", PARCA, 'metin.hasPrefix("-") ? -1 : (metin.hasPrefix("+") ? 1 : 0)', 'metin.hasPrefix("-") ? -1 : 1', "R"),
    ("M12 24 sa çipi ham işaret (Piyasa başlığı)", CIP, "skYonRengi(skMetinYonu(pnl), kar: Color.brandGreen, zarar: Color.brandRed)",
     '(pnl.hasPrefix("-") ? Color.brandRed : Color.brandGreen)', "R"),
    ("M13 24 sa çipi ham işaret (arama satırı)", FAV, "skYonRengi(skMetinYonu(pnl), kar: Color.brandGreen, zarar: Color.brandRed)",
     '(pnl.hasPrefix("-") ? Color.brandRed : Color.brandGreen)', "R"),
    ("M14 yüzde rengi tek kuraldan kopar", PARCA, "    skYonRengi(SKSanalDolar.yuzdeYonu(pct))\n", "    pct < 0 ? .rdlZarar : .rdlVeri\n", "R"),
    # G — tek grafik isteği (X372)
    ("M15 kapı yok (X372 kusuru: iki istek)", MVM,
     "        if SKGrafikIstekTekligi.ikinciMi(ucusta: grafikUcusu, sonNo: grafikIstekNo, anahtar: ucusAnahtari, simdi: simdi) { return }\n", "", "G"),
    ("M16 uçuş yazılmaz", MVM, "        grafikUcusu = SKGrafikUcusu(no: istekNo, anahtar: ucusAnahtari, an: simdi)   // X372\n", "", "G"),
    ("M17 bitiş uçuşu silmez (aynı istek bir daha atılamaz)", MVM,
     "                self.grafikUcusu = nil   // X372: uçuş bitti (yanıt ya da hata) — aynı istek yeniden atılabilir\n", "", "G"),
    ("M18 stop uçuşu silmez", MVM, "        grafikUcusu = nil   // X372: kesilen isteğin bitişi gelmez — uçuş kaydı da düşer\n", "", "G"),
    ("M19 anahtar sahipsiz (Pro isteği Piyasa'nınkini yutar)", MVM,
     "SKGrafikIstekTekligi.anahtar(sembol: cleanSymbol, aralik: interval, sahip: sahip)", "SKGrafikIstekTekligi.anahtar(sembol: cleanSymbol, aralik: interval, sahip: nil)", "G"),
    ("M20 süre sınırı yok (bitmeyen istek grafiği kilitler, swiftc)", TEKLIK, " && simdi - u.an >= 0 && simdi - u.an < enCokSaniye", "", "G"),
    ("M21 numara denetlenmez (devirden sonra yutar, swiftc)", TEKLIK, "u.no == sonNo && ", "", "G"),
    ("M22 anahtar aralığı taşımaz (swiftc)", TEKLIK, '"\\(sembol)|\\(aralik)|\\(sahip ?? "")"', '"\\(sembol)|\\(sahip ?? "")"', "G"),
    ("M23 kapı numara artışından sonra", MVM,
     "        if SKGrafikIstekTekligi.ikinciMi(ucusta: grafikUcusu, sonNo: grafikIstekNo, anahtar: ucusAnahtari, simdi: simdi) { return }\n\n",
     "\n", "G"),
    # S — boş ikinci sayfa (X365 günlüğü)
    ("M24 yenileme imleci «daha fazla» sayar (X365 günlüğü)", PVM,
     "self.setCanLoadMore(Self.sonrakiSayfaVar(cursor: result.cursor, gelen: result.positions.count, sayfa: self.pageSize), for: status)",
     "self.setCanLoadMore(result.cursor != nil, for: status)", "S"),
    ("M25 daha fazla yükleme imleci «daha fazla» sayar", PVM,
     "self.setCanLoadMore(Self.sonrakiSayfaVar(cursor: result.cursor, gelen: newPositions.count, sayfa: self.pageSize), for: status)",
     "self.setCanLoadMore(result.cursor != nil, for: status)", "S"),
    # L — listeye erişim (X365 kökü)
    ("M28 grafik yeniden SwiftUI DragGesture (X365 kusuru)", GRAFIK, "            SKGrafikDokunmaKatmani(\n",
     "            Rectangle().fill(.clear).gesture(DragGesture(minimumDistance: 0).onChanged { _ in })\n            SKGrafikDokunmaKatmani(\n", "L"),
    ("M29 sürükleme her yönde başlar (dikey sayfayı kaydırmaz, swiftc)", YON, "if let yon = SKGrafikSuruklemeYonu.sec(dx: dx, dy: dy) { return yon == .yatay }",
     "if SKGrafikSuruklemeYonu.sec(dx: dx, dy: dy) != nil { return true }", "L"),
    ("M30 sayfa grafiği beklemez", KATMAN, "g === pan && diger.view is UIScrollView && diger is UIPanGestureRecognizer", "false", "L"),
    ("M31 her şey eşzamanlı (incelemede sayfa kayar)", KATMAN, "(g === cimdik && diger === pan) || (g === pan && diger === cimdik)", "true", "L"),
    ("M32 eşitlik dikey (swiftc)", YON, "abs(dx) >= abs(dy) ? .yatay : .dikey", "abs(dx) > abs(dy) ? .yatay : .dikey", "L"),
    ("M33 ölü bölge tek eksende (swiftc)", YON, "abs(dx) < oluBolge && abs(dy) < oluBolge", "abs(dx) < oluBolge || abs(dy) < oluBolge", "L"),
    ("M34 incelemede de kaydırır", GRAFIK, "    private func kaydir(cevirX: CGFloat, plot: CGRect) {\n        guard !isInspecting else { return }\n",
     "    private func kaydir(cevirX: CGFloat, plot: CGRect) {\n", "L"),
    ("M35 uzun basış süresi değişti (0,4 sn kanonu)", KATMAN, "uzun.minimumPressDuration = 0.4", "uzun.minimumPressDuration = 0.1", "L"),
    # D — düzen döngüsü (X365, cihazda bulundu)
    ("M36 tepe her geçişte yazılır (döngü)", MARKET, "                    guard piyasaGrafikTepesi == 0 else { return }\n", "", "D"),
    ("M37 sekme boyu her geçişte yazılır", MARKET, "                        guard piyasaSekmeBoyu == 0 else { return }   // X365: bir kez (yukarıdaki tepe notu)\n", "", "D"),
    ("M38 pencere alt-nokta oynamasında yazılır", MARKET, "            guard abs(h - piyasaPencereBoyu) >= 1 else { return }   // X365: alt-nokta oynaması gövdeyi yeniden koşturmaz\n", "", "D"),
    # T — dokunma kararı (denetim tur 19 § 6: kopyada kaçan üç mutant + kardeşleri)
    # denetim tur 19 delta D3: taban gövdesinden taşınmış iki satırın kaçağı
    ("M60 kaydırma yönü ters (denetim d)", GRAFIK, "bySeconds: -Double(dx) * secPerPoint,", "bySeconds: Double(dx) * secPerPoint,", "L"),
    ("M61 kaydırma yönü dx tanımında ters (d')", GRAFIK, "let dx: CGFloat = (cevirX - lastDragX)", "let dx: CGFloat = (lastDragX - cevirX)", "L"),
    ("M62 shiftDomain ucu ters kayar (d'')", GRAFIK, "var end = domainEnd.addingTimeInterval(delta)", "var end = domainEnd.addingTimeInterval(-delta)", "L"),
    ("M63 incele noktayı seçmez (denetim e)", GRAFIK, "            hoveredIndex = idx\n", "", "L"),
    ("M64 incele seçimi koşula gömer (e')", GRAFIK, "            hoveredIndex = idx\n",
     "            if idx < 0 { hoveredIndex = idx }\n", "L"),
    ("M65 incele seçimi nil yazar (e'')", GRAFIK, "            hoveredIndex = idx\n", "            hoveredIndex = nil\n", "L"),
    ("M44 parmak kalkınca inceleme kapanmaz (denetim a)", KATMAN,
     "            case .suruyor: katman.incele(g.location(in: g.view))\n            case .bitti: katman.bitti()\n",
     "            case .suruyor: katman.incele(g.location(in: g.view))\n            case .bitti: break\n", "T"),
    ("M45 ended evresi bitti değil (swiftc)", YON, "        case 3, 4, 5: return .bitti\n", "        case 4, 5: return .bitti\n", "T"),
    ("M46 yavaş dikey grafiğe gider (denetim b, swiftc)", YON, "        return abs(vx) >= abs(vy)\n", "        return true\n", "T"),
    ("M47 katman hız yedeğini kendisi true döndürür (denetim b)", KATMAN,
     "return SKGrafikDokunmaKarari.panBaslar(dx: t.x, dy: t.y, vx: h.x, vy: h.y)", "return true", "T"),
    ("M48 inceleme bitince kapanmaz (denetim c, swiftc)", YON, "        inceleniyor = false\n", "", "T"),
    ("M49 suruklemeBitti incelemeyi yazmaz (denetim c)", GRAFIK, "        isInspecting = hal.inceleniyor\n", "", "T"),
    ("M50 Emirler imleçten (denetim § 5)", OVM,
     "self.canLoadMore = result.cursor != nil && result.orders.count >= self.pageSize",
     "self.canLoadMore = (result.cursor != nil)", "S"),
    # W — web grafiği (X396 · X397)
    ("M51 izleme kipi seçeneği yok (LWC onNextTap: imleç kalır)", TC,
     "        options.trackingMode = TrackingModeOptions(exitMode: TrackingModeExitMode(rawValue: SKGrafikDokunmaKarari.lwcIzlemeCikisi))\n", "", "W"),
    ("M52 çıkış kipi onNextTap (swiftc)", YON, "    static let lwcIzlemeCikisi = 0\n", "    static let lwcIzlemeCikisi = 1\n", "W"),
    ("M53 dikey sürükleme bölmede (swiftc)", YON, "    static let lwcDikeySurukleme = false\n", "    static let lwcDikeySurukleme = true\n", "W"),
    ("M54 TradingChart dikeyi bölmeye verir (karardan ayrışır)", TC, "HandleScrollOptions.Options(vertTouchDrag: false)",
     "HandleScrollOptions.Options(vertTouchDrag: true)", "W"),
    ("M55 izleme her bırakışta sürer (swiftc)", YON, "evre == .bitti ? cikisKipi != 0 : evre == .suruyor", "evre == .bitti ? true : evre == .suruyor", "W"),
    ("M26 eksik sayfa da «var» (swiftc)", PVM, "cursor != nil && gelen >= sayfa", "cursor != nil", "S"),
    ("M27 imleçsiz dolu sayfa «var» (swiftc)", PVM, "cursor != nil && gelen >= sayfa", "gelen >= sayfa", "S"),
]
# M23: kapıyı başa almak yerine sona taşır (aşağıda özel işlenir).

KONTROL = ("K0 dokunulmamış kopya", None, None, None, None)


def kopya(hedef: Path) -> None:
    for rel in (PARCA, P1X, POZ, ISLEM, CIP, FAV, TEKLIK, MVM, PVM, GRAFIK, YON, KATMAN, MARKET, OVM, TC, "CryptoHighway/SK/Cekirdek/SKSanalDolar.swift",
                "CryptoHighway/SK/Cekirdek/SKSayi.swift", "CryptoHighway/Extensions&Enums/SymbolFormatting.swift",
                "CryptoHighway/Utils/BuyukHarf.swift"):
        d = hedef / rel
        d.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / rel, d)


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X365_KOK=str(kok))
    d = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=900)
    return d.returncode, d.stdout + d.stderr


def main() -> int:
    olu = 0
    with tempfile.TemporaryDirectory(prefix="x365-mut-") as t:
        k = Path(t) / "kontrol"
        kopya(k)
        rc, out = kos(k)
        if rc != 0:
            print(f"🔴 KONTROL kırmızı:\n{out}")
            return 1
        print("✅ K0 dokunulmamış kopya yeşil")
        for i, (ad, rel, eski, yeni, harf) in enumerate(MUTANTLAR):
            m = Path(t) / f"m{i}"
            kopya(m)
            yol = m / rel
            metin = yol.read_text(encoding="utf-8")
            if eski not in metin:
                print(f"🔴 {ad}: çapa bulunamadı")
                olu += 1
                continue
            if ad.startswith("M23"):
                kapi = eski.rstrip("\n")
                metin = metin.replace(eski, yeni, 1)
                metin = metin.replace("        let istekNo = grafikIstekNo\n", "        let istekNo = grafikIstekNo\n" + kapi + "\n", 1)
            else:
                metin = metin.replace(eski, yeni, 1)
            yol.write_text(metin, encoding="utf-8")
            rc, out = kos(m)
            if rc != 0 and f"   {harf}  " in out:
                print(f"✅ {ad} → {harf} kırmızı")
            else:
                print(f"🔴 {ad}: beklenen {harf} kırmızısı yok (rc {rc})\n{out[-400:]}")
                olu += 1
    toplam = len(MUTANTLAR) + 1
    print(f"\nmutasyon x365: {toplam - olu}/{toplam}")
    return 1 if olu else 0


raise SystemExit(main())
