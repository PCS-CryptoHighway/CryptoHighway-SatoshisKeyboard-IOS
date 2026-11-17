#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X401: TF 2017 aday 290c27f2 V3 Parça A'2a gözlemleri (G-A2 · G-A6) + orkestra 1116a9d7 ek kalem 5 (2026-11-17)

Kanıt `TF-2017-kanit/son-dogrulama-290c27f2/RAPOR-AKIS-2A.md`; önce / sonra kareleri `TF-2017-kanit/x401-kare/`.

  G  PİYASA EKSENİ (G-A2, swiftc) — çimdikle yakınlaşınca zaman ekseni aynı saati iki kez yazıyordu («10:13 · 10:13 ·
     10:14 · 10:14 · 10:15»). Kök `CandleStickGraph.swift`: işaretler görünen pencereyi eşit altıya bölüyordu (`fixedTicks`)
     ve söz aralığın VARSAYILAN penceresinden geliyordu (`labelFormat(for:)`); 2 dk pencerede 24 sn arayla dakika sözü.
     `SKGrafikEksenIsaretleri` + `SKGrafikEksenBicimi` KOŞAR: her bilinen aralığın varsayılan penceresi (`defaultWindowSeconds`,
     dosyadan) ve çimdiğin indiği her pencere (`maxWindow / 4.0`'a dek, dosyadan) × beş kayma × TR / EN:
       G1 işaretler ayrı söz basar · G2 en az 2, en çok 5 (gün + ay + saat sözünde 4) işaret · G3 pencere 1 günü aşıyorsa
       söz tarih taşır · G4 işaretler `(bas, son]` içinde ve artan · G5 varsayılan pencerelerde X357'nin biçimi (10 dk ·
       2 sa · 1 gün saat; 7 gün · 30 gün gün + ay; 1 yıl · 5 yıl ay + yıl) · G6 kusurun karesi (2 dk, 10:13–10:15) saniyeli
       ve ayrı · G7 kontrol: eski algoritma (eşit bölme + saat sözü) aynı pencerede yineleyen söz üretir (kusur bu ortamda
       görülebiliyor).
     Bağlantı (sözün ve işaretlerin görünen pencereden okunması) `x354_piyasa_donus_guard` E'de.
  B  EMİR TUŞU GÖRÜNÜMÜ (G-A6, swiftc) — `LongShortSheet` tutar serbest bakiyenin üstündeyken LONG / SHORT tam parlaktı
     (tutar 0 ve klavye yok hâlleri %50 soluk). Davranış doğru (istek gider, sunucu 409 `BARBELL_RISK_EXCEEDED`); yalnız
     görünüm onarıldı. `SKEmirTusuGorunumu` KOŞAR (aşan · eşit · bilinmeyen bakiye · NaN · tutar 0 · klavye yok). Sayfa:
     opaklık `SKEmirTusuGorunumu.soluk(…)` ile, girdiler gönderilen sayı (`P1XSymbol.p1x(dolarGirdisi:)`) ve tavan
     (`userVM.wallet?.marketAvailableBalance`); tuş bu yüzden KAPANMAZ (`.disabled(` yalnız `marketFiyatBekleniyor`).
     İkinci yüzey (33. denetim Ş2): Piyasa Short / Long çubuğu (`MarketBottomControls` → `ActionButton(yonSoluk:)`) aynı
     kural, gönderilen sayıyla (`coinValue.rounded(.down)`); yan üçte birler soluk, Aksiyon (Harvest) açık, tuş kapanmaz.
     Kaydırıcının tavanı serbest market bakiyesi (`kaydiriciTavani`, emsal emir sayfası MAX'ı; eskiden toplam bakiye
     $127 ↔ serbest $12,76), `LinearDotsSlider` tavan ≤ taban hâlinde NaN konum üretmez. Aynı rol: başka teminat
     kaydırıcısı yok (Train kaldıraç · sinyal yüzdesi ayrı rol; SK Terminal MAX'ı kendi sunucu sınırı = bakiye).
  T  TEMİNAT GİRDİSİ (ek 5 + 33. denetim Ş1, swiftc) — Piyasa teminat kutusu `Double(newValue)` ile okuyordu: «5,5»
     okunmuyor, kaydırıcı ve giden tutar eski değerde kalıyordu. Kutu sistem decimalPad'idir; ayracı CİHAZ BÖLGESİNDEN
     gelir (EN uygulama + TR bölge «5,5» yazar) → okuma iki ayracı da ondalık sayar. `SKTutarGirdisi` KOŞAR (virgül ·
     nokta · EN uygulamada virgül · boş · harf · boşluk); `LeverageLimitMarket` onu çağırır, çıplak `Double(newValue)` yok.
  S  EMİR TÜRÜ SEÇİCİSİ (ek 6, A'2b, swiftc) — emir sayfasının Market / Limit seçicisi yalnız ok bölgesinde açılıyordu
     («Market» yazısına iki dokunuş açmadı); çizilen çip ≈ 30 pt, hücre yok. Aynı rol Piyasa `LimitMarketPicker`: seçili
     olmayan çipin zemini `Color.clear` (saydam şekil dokunulmaz, X305 kökü), çip ≈ 13 pt. K163: hücre ≥ 44 × 44 ölçeksiz,
     çip aynı, taşma yalnız çağıranın yazdığı komşu payına, kalan satırı alta büyütür. `SKDokunmaHucresi.tasma` KOŞAR
     (30 pt · 13 pt · ölçü yok · 44 üstü · NaN; her durumda çip + taşmalar = 44); `taban` = `RDLOlcu.dokunmaTabani`. İki
     seçici zinciri: ölçü → üst / alt (+ büyüme) dolgu → `minWidth` taban → `contentShape(Rectangle())` etiketin İÇİNDE,
     yerleşimi geri alan eksi dolgu seçicinin DIŞINDA; Piyasa çağrısı payları yazar. Rol taraması: `OrderType.allCases`
     ile ya da `LimitMarketPicker(` ile seçici çizen başka dosya yok. Aralık seçicileri X305 nöbetinde (R1–R6).
  N  FİYAT TUŞ TAKIMI (KARAR 4 = B, 33. denetim, swiftc) — Item Terminal `PriceSheet` Sanal $ kipinde metin cent'li
     ama tuş takımı tam sayı okuyordu: +% sonrası (ve açılışta) ilk rakam / silme fiyatı «0»a düşürüyordu. Sanal $
     FİYATINDA cent yazımı açılır (1.3'ün 1 P1X adımı; $1 altı eşya fiyatı kaybolmaz), TUTAR kutuları tam sayı kalır.
     `SKTusTakimiGirdisi` KOŞAR: tam sayı kipi eski yolun aynısı · cent kipi: 3. hane reddi, ikinci ayraç yok, silme
     ayracı da siler, +% sonrası rakam / silme «0»a düşmez, «0.37» → 37 P1X, TR virgüllü eski metin okunur. Bağlantı:
     `TerminalNumpad` düzenlemeyi saf kurala verir (`Int(next) ?? 0` yok), PriceSheet `ondalikHane: kotaDolar ? 2 : 0`,
     öteki tuş takımı çağıranları (tutar) ondalık kipini açmaz.
  33-delta: ŞD1 dolgu YALNIZ kurulan metinde (PriceSheet açılış · +%), oyuncunun kesir sıfırı korunur (N10 «0,05» · «12,05» ·
     «0,50» · «10,00» · «1,0») · ŞD2 + ŞD3 teminat ve Manipulation limit emri tek kuralla (`SKAjanKomut.miktarOkuma`):
     belirsiz «1,500» → istek yok, söz Onay 296 `sk.terminal.hata.sayi` (T8 · T9) · ŞD5 kesin sınır 2^53 birim: tuş
     takımı 17 haneyi yazmaz, `Int64(p1x(…))` hiçbir gönderimde yok (`SKTusTakimiGirdisi.kesinP1x`, N11).
  E  ÇIPLAK `Int(Double)` (33-delta ŞE1, swiftc + tarama) — Piyasa teminat kutusu `LeverageLimitMarket` yer tutucusu
     `Int(coinValue)` ve kaydırıcı → metin `Int(newValue)` 9,22e18 üstünde / NaN'da tuzaktı: kutuya 20 hane → çökme.
     Teminat `SKTutarGirdisi.teminat` (kesin sınır 2^53 P1X dışı → nil; kutu `coinValue`yu yazmaz) ve
     `teminatOkunamaz` (aşan metin belirsizle aynı rol: Short / Long kapalı, söz Onay 296). Dönüşüm `kesinTam` (sıfıra
     doğru, kesin sınırda, aşan → nil) · üst sınırlar `tavanliTam` (kırpar, NaN → 0): `LongShortSheet` MAX + limit
     metni, `NewTerminalViewModel` alınabilir adet, `LinearDotsSlider` etiketi. Rol dosyalarında çıplak `Int(Double)` yok.
  V1 VAKUM — dosyalar okunur, swiftc koşar; okunamayan = 🔴.

Koşum: python3 tools/numbers/x401_grafik_emir_guard.py · Mutasyon: `x401_grafik_emir_mutasyon.py` (SK_X401_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X401_KOK") or Path(__file__).resolve().parents[2])
APP = KOK / "CryptoHighway"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

F = {
    "isaret": "NewComponents/Crypto/SKGrafikEksenIsaretleri.swift",
    "bicim": "NewComponents/Crypto/SKGrafikEksenBicimi.swift",
    "grafik": "Components/CryptoMarket/CandleStickGraph.swift",
    "aralik": "Extensions&Enums/MarketIntervals.swift",
    "tus": "NewComponents/Terminal/LongShortSheet/SKEmirTusuGorunumu.swift",
    "emir": "NewComponents/Terminal/LongShortSheet/LongShortSheet.swift",
    "girdi": "Components/CryptoMarket/SKTutarGirdisi.swift",
    "limit": "Components/CryptoMarket/LeverageLimitMarket.swift",
    "hucre": "Components/CryptoMarket/SKDokunmaHucresi.swift",
    "secici": "Components/CryptoMarket/LimitMarketPicker.swift",
    "olcu": "Extensions&Enums/RDLOlcu.swift",
    "cubuk": "Components/Market/MarketBottomControls.swift",
    "aksiyon": "Components/CryptoMarket/ActionButton.swift",
    "tustak": "NewComponents/Terminal/SKTusTakimiGirdisi.swift",
    "numpad": "NewComponents/Terminal/TerminalNumpad.swift",
    "fiyat": "NewComponents/Sheets/PriceSheet.swift",
    "kaydirici": "Components/CryptoMarket/LinearDotsSlider.swift",
    "ajan": "SK/Cekirdek/SKAjanKomut.swift",
    "manipdefter": "SK/Ekranlar/Manipulation/SKManipDefterKarti.swift",
    "manipekran": "SK/Ekranlar/Manipulation/SKManipulationEkrani.swift",
    "terminalgor": "View/Main/Terminal/NewTerminalView.swift",
    "piyasavm": "View/Main/Market/MarketScreenViewModel.swift",
    "p1x": "Extensions&Enums/P1XSymbol.swift",
    "terminalvm": "View/Main/Terminal/NewTerminalViewModel.swift",
}

PROBE = r"""
func vaka(_ h: String, _ n: Int, _ ad: String, _ ok: Bool) { print(ok ? "OK \(h)\(n) \(ad)" : "FAIL \(h)\(n) \(ad)") }

// ── G · eksen ───────────────────────────────────────────────────────────────
var tk = Calendar(identifier: .gregorian); tk.timeZone = TimeZone(identifier: "Europe/Istanbul")!
let son0 = tk.date(from: DateComponents(year: 2026, month: 11, day: 17, hour: 10, minute: 16, second: 20))!
let pencereler: [(String, Double)] = __PENCERELER__
let enKucukOran = __ORAN__
func bicimler(_ k: String) -> [SKGrafikEksenIsaretleri.Cozunurluk: Date.FormatStyle] {
    var b: [SKGrafikEksenIsaretleri.Cozunurluk: Date.FormatStyle] = [
        .saniye: SKGrafikEksenBicimi.saatSaniye(k), .dakika: SKGrafikEksenBicimi.saat(k), .gunSaat: SKGrafikEksenBicimi.gunAySaat(k),
        .gun: SKGrafikEksenBicimi.gunAy(k), .ay: SKGrafikEksenBicimi.ayYil(k)]
    for (c, f) in b { var g = f; g.timeZone = tk.timeZone; b[c] = g }
    return b
}
var g1 = 0, g2 = 0, g3 = 0, g4 = 0, sayilan = 0
var ornek1 = "", ornek2 = "", ornek3 = "", ornek4 = ""
for k in ["tr-TR", "en-US"] {
    let b = bicimler(k)
    for (ad, w) in pencereler {
        var oran = 1.0
        while oran >= enKucukOran - 1e-9 {
            for kayma in [0.0, 13.7, 5.3 * 3_600, 2.1 * 86_400, 40.0 * 86_400] {
                let s = son0.addingTimeInterval(-kayma), bas = s.addingTimeInterval(-w * oran)
                let e = SKGrafikEksenIsaretleri.kur(bas: bas, son: s, takvim: tk)
                let L = e.anlar.map { b[e.cozunurluk]!.format($0) }
                sayilan += 1
                if Set(L).count != L.count { g1 += 1; if ornek1.isEmpty { ornek1 = "\(k) \(ad) ×\(oran): \(L)" } }
                if L.count < 2 || L.count > SKGrafikEksenIsaretleri.sinir(e.cozunurluk) || SKGrafikEksenIsaretleri.sinir(e.cozunurluk) > 5 {
                    g2 += 1; if ornek2.isEmpty { ornek2 = "\(k) \(ad) ×\(oran): \(L.count) işaret \(L)" } }
                if w * oran > 86_400 && (e.cozunurluk == .saniye || e.cozunurluk == .dakika) {
                    g3 += 1; if ornek3.isEmpty { ornek3 = "\(k) \(ad) ×\(oran): \(L)" } }
                if !e.anlar.allSatisfy({ $0 > bas && $0 <= s }) || zip(e.anlar, e.anlar.dropFirst()).contains(where: { $0 >= $1 }) {
                    g4 += 1; if ornek4.isEmpty { ornek4 = "\(k) \(ad) ×\(oran)" } }
            }
            oran -= 0.05
        }
    }
}
vaka("G", 1, "işaretler ayrı söz (\(sayilan) pencere) \(ornek1)", g1 == 0 && sayilan > 0)
vaka("G", 2, "2…5 işaret (gün + ay + saat 4) \(ornek2)", g2 == 0)
vaka("G", 3, "1 günden uzun pencerede tarih \(ornek3)", g3 == 0)
vaka("G", 4, "işaretler (bas, son] içinde, artan \(ornek4)", g4 == 0)
let x357: [String: SKGrafikEksenIsaretleri.Cozunurluk] = ["600": .dakika, "7200": .dakika, "86400": .dakika,
                                                         "604800": .gun, "2592000": .gun, "31536000": .ay, "157680000": .ay]
var g5 = ""
for (ad, w) in pencereler {
    let c = SKGrafikEksenIsaretleri.kur(bas: son0.addingTimeInterval(-w), son: son0, takvim: tk).cozunurluk
    if let bek = x357[String(Int(w))], bek != c { g5 += " \(ad):\(c)≠\(bek)" }
}
vaka("G", 5, "varsayılan pencerelerde X357 biçimi\(g5)", g5.isEmpty)
let kBas = tk.date(from: DateComponents(year: 2026, month: 11, day: 17, hour: 10, minute: 13, second: 4))!
let kSon = kBas.addingTimeInterval(126)
let ke = SKGrafikEksenIsaretleri.kur(bas: kBas, son: kSon, takvim: tk)
let kl = ke.anlar.map { bicimler("tr-TR")[ke.cozunurluk]!.format($0) }
vaka("G", 6, "kusurun penceresi (10:13:04–10:15:10) saniyeli ve ayrı: \(kl.joined(separator: " · "))",
     ke.cozunurluk == .saniye && Set(kl).count == kl.count && kl.count >= 2 && kl.allSatisfy { $0.count == 8 })
let eski = (0..<5).map { i in kBas.addingTimeInterval(Double(i) * 126 / 5) }.map { bicimler("tr-TR")[.dakika]!.format($0) }
vaka("G", 7, "kontrol: eski eşit bölme + saat sözü aynı pencerede yineler (\(eski.joined(separator: " · ")))", Set(eski).count < eski.count)

// ── B · emir tuşu görünümü ──────────────────────────────────────────────────
vaka("B", 1, "tutar serbestin üstünde → soluk", SKEmirTusuGorunumu.soluk(tutarSifir: false, klavyeYok: false, tutarP1x: 200_000, serbestP1x: 1_277))
vaka("B", 2, "tutar serbeste eşit → parlak", !SKEmirTusuGorunumu.soluk(tutarSifir: false, klavyeYok: false, tutarP1x: 1_277, serbestP1x: 1_277))
vaka("B", 3, "bakiye bilinmiyor → parlak (bilinmeyen «aştı» sayılmaz)", !SKEmirTusuGorunumu.soluk(tutarSifir: false, klavyeYok: false, tutarP1x: 200_000, serbestP1x: nil))
vaka("B", 4, "NaN bakiye → parlak", !SKEmirTusuGorunumu.soluk(tutarSifir: false, klavyeYok: false, tutarP1x: 200_000, serbestP1x: .nan))
vaka("B", 5, "tutar 0 → soluk (eski kural aynen)", SKEmirTusuGorunumu.soluk(tutarSifir: true, klavyeYok: false, tutarP1x: 0, serbestP1x: 1_277))
vaka("B", 6, "klavye yok → soluk (eski kural aynen)", SKEmirTusuGorunumu.soluk(tutarSifir: false, klavyeYok: true, tutarP1x: 100, serbestP1x: 1_277))
vaka("B", 7, "bir cent üstü → soluk", SKEmirTusuGorunumu.bakiyeyiAsiyor(tutarP1x: 1_278, serbestP1x: 1_277))
vaka("B", 8, "kaydırıcı tavanı serbest bakiye, tam dolara aşağı ($12,77 → 12)", SKEmirTusuGorunumu.kaydiriciTavani(serbestP1x: 1_277) == 12)
vaka("B", 9, "bilinmeyen / NaN / eksi bakiye → tavan 0", SKEmirTusuGorunumu.kaydiriciTavani(serbestP1x: nil) == 0 && SKEmirTusuGorunumu.kaydiriciTavani(serbestP1x: .nan) == 0 && SKEmirTusuGorunumu.kaydiriciTavani(serbestP1x: -5) == 0)
vaka("B", 10, "tavanın verdiği tutar soluk kuralını tetiklemez (tavan ≤ serbest)", !SKEmirTusuGorunumu.bakiyeyiAsiyor(tutarP1x: SKEmirTusuGorunumu.kaydiriciTavani(serbestP1x: 1_277) * 100, serbestP1x: 1_277))

// ── T · teminat girdisi ─────────────────────────────────────────────────────
vaka("T", 1, "virgül «5,5» → 5,5 (TR)", SKTutarGirdisi.sayi("5,5") == 5.5)
vaka("T", 2, "nokta «5.5» → 5.5 (EN)", SKTutarGirdisi.sayi("5.5") == 5.5)
vaka("T", 3, "EN uygulama + TR bölge decimalPad «12,75» → 12,75 (Ş1)", SKTutarGirdisi.sayi("12,75") == 12.75)
vaka("T", 4, "boş → nil (kaydırıcı yerinde)", SKTutarGirdisi.sayi("") == nil)
vaka("T", 5, "harf → nil", SKTutarGirdisi.sayi("abc") == nil)
vaka("T", 6, "boşluk kırpılır", SKTutarGirdisi.sayi(" 7 ") == 7)
vaka("T", 7, "kontrol: çıplak `Double` TR virgülünü okumaz (kusur)", Double("5,5") == nil)
vaka("T", 8, "33-delta ŞD3: belirsiz «1,500» · «1.500» → nil, okunamaz (istek yok); «0,500» · «1.250,5» okunur", SKTutarGirdisi.sayi("1,500") == nil && SKTutarGirdisi.sayi("1.500") == nil && SKTutarGirdisi.okunamaz("1,500") && SKTutarGirdisi.sayi("0,500") == 0.5 && SKTutarGirdisi.sayi("1.250,5") == 1250.5)
vaka("T", 9, "boş alan okunamaz sayılmaz (eksik ayrı söz); «5,» yazılı ama okunamaz", !SKTutarGirdisi.okunamaz("") && !SKTutarGirdisi.okunamaz("  ") && SKTutarGirdisi.okunamaz("5,"))

// ── S · dokunma hücresi (K163) ──────────────────────────────────────────────
func toplam(_ c: CGFloat, _ t: SKDokunmaHucresi.Tasma) -> CGFloat { c + t.ust + t.alt + t.buyume }
let s1 = SKDokunmaHucresi.tasma(cizilen: 30, ustPay: 12, altPay: 12)
vaka("S", 1, "emir sayfası çipi 30 pt → hücre 44, taşma 7 / 7, satır büyümez", toplam(30, s1) == 44 && s1.ust == 7 && s1.alt == 7 && s1.buyume == 0)
let s2 = SKDokunmaHucresi.tasma(cizilen: 13, ustPay: 6, altPay: 16)
vaka("S", 2, "Piyasa çipi 13 pt, pay 6 / 16 → hücre 44, kalan 9 satırı büyütür", toplam(13, s2) == 44 && s2.ust == 6 && s2.alt == 16 && s2.buyume == 9)
let s3 = SKDokunmaHucresi.tasma(cizilen: 0, ustPay: 12, altPay: 12)
vaka("S", 3, "ölçü yokken taşma yok (ilk kare zıplamaz)", s3 == SKDokunmaHucresi.Tasma(ust: 0, alt: 0, buyume: 0))
let s4 = SKDokunmaHucresi.tasma(cizilen: 50, ustPay: 12, altPay: 12)
vaka("S", 4, "44'ten büyük çip taşmaz", s4.ust == 0 && s4.alt == 0 && s4.buyume == 0)
let s5 = SKDokunmaHucresi.tasma(cizilen: .nan, ustPay: 12, altPay: 12)
vaka("S", 5, "NaN ölçü taşma üretmez", s5.ust == 0 && s5.alt == 0 && s5.buyume == 0)
let s6 = SKDokunmaHucresi.tasma(cizilen: 20, ustPay: 0, altPay: 0)
vaka("S", 6, "komşu payı yoksa taşma yok, satır 44'e büyür", s6.ust == 0 && s6.alt == 0 && toplam(20, s6) == 44)
vaka("S", 7, "taban 44", SKDokunmaHucresi.taban == 44)

// ── N · fiyat tuş takımı (KARAR 4 = B) ─────────────────────────────────────
typealias TT = SKTusTakimiGirdisi
func dizi(_ bas: String, _ tuslar: String, _ h: Int) -> String {
    var m = bas
    for t in tuslar {
        if t == "<" { m = TT.sil(m, ondalikHane: h) }
        else if t == "." { m = TT.ayracEkle(m, ondalikHane: h) ?? m }
        else { m = TT.rakamEkle(m, t, ondalikHane: h) }
    }
    return m
}
func p1x(_ m: String) -> Int { Int((TT.sayi(m) * 100).rounded(.toNearestOrAwayFromZero)) }
vaka("N", 1, "tam sayı kipi eski yolun aynısı (0→5, 12→123, sil 12→1, sil 5→0, ayraç → nil)",
     dizi("0", "5", 0) == "5" && dizi("12", "3", 0) == "123" && dizi("12", "<", 0) == "1" && dizi("5", "<", 0) == "0"
     && TT.ayracEkle("12", ondalikHane: 0) == nil)
vaka("N", 2, "+% sonrası («12.53») rakam «0»a düşmez, 3. hane reddedilir", dizi("12.53", "7", 2) == "12.53")
vaka("N", 3, "+% sonrası silme son haneyi siler («12.53» → «12.5» → «12.» → «12»)", dizi("12.53", "<", 2) == "12.5" && dizi("12.53", "<<", 2) == "12." && dizi("12.53", "<<<", 2) == "12")
vaka("N", 4, "$0,37 yazılır → 37 P1X (1 cent adım, eksiltme yok)", dizi("0", ".37", 2) == "0.37" && p1x(dizi("0", ".37", 2)) == 37)
vaka("N", 5, "ikinci ayraç yok sayılır, silme ayracı da siler", dizi("12", "..5", 2) == "12.5" && dizi("12.", "<", 2) == "12")
vaka("N", 6, "TR virgüllü eski metin okunur ve sürer («64416,5» + 0 → 64416.50)", dizi("64416,5", "0", 2) == "64416.50" && TT.sayi("64416,5") == 64416.5)
vaka("N", 7, "P1X gidiş-dönüş tam sayı (12,34 → 1234 → «12.34»)", p1x("12.34") == 1234 && String(format: "%.2f", Double(1234) / 100) == "12.34")
vaka("N", 8, "kontrol: eski tam sayı okuması cent'li metni 0 yapar (kusur)", (Int("12.537") ?? 0) == 0)
vaka("N", 9, "dolgu YALNIZ kurulan metinde atılır: dolguSiz «0.00» → «0», «12.60» → «12.6» (+7 → «12.67»), «12.00» → «12»",
     TT.dolguSiz("0.00") == "0" && dizi(TT.dolguSiz("12.60"), "7", 2) == "12.67" && TT.dolguSiz("12.00") == "12" && dizi(TT.dolguSiz("0.00"), "12", 2) == "12")
vaka("N", 10, "33-delta ŞD1: oyuncunun kesir sıfırı korunur — 0,05 → 5 P1X · 12,05 → 1205 · 0,50 → 50 · 10,00 → 1000 · 1,0 → 100",
     dizi("0", ".05", 2) == "0.05" && p1x(dizi("0", ".05", 2)) == 5 && dizi("12", ".05", 2) == "12.05" && p1x("12.05") == 1205
     && dizi("0", ".50", 2) == "0.50" && p1x("0.50") == 50 && dizi("10", ".00", 2) == "10.00" && p1x("10.00") == 1000
     && dizi("1", ".0", 2) == "1.0" && p1x("1.0") == 100)
vaka("N", 11, "33-delta ŞD5: 17 hane yazılamaz (kesin sınır 2^53 birim), dev P1X → nil, olağan P1X aynen",
     TT.kesinMi(TT.sayi(dizi("0", "99999999999999999", 2)), hane: 2) && dizi("0", "99999999999999999", 2).count <= 14
     && TT.kesinP1x(1e20) == nil && TT.kesinP1x(.nan) == nil && TT.kesinP1x(1234) == 1234)

// ── E · çıplak Int(Double) (33-delta ŞE1) ───────────────────────────────────
typealias TG = SKTutarGirdisi
let yirmiHane = String(repeating: "9", count: 20), ikiUzeri53arti1 = "9007199254740993", e308 = "1" + String(repeating: "0", count: 308)
vaka("E", 1, "20 hane · 2^53+1 · 1e308 teminatı → nil ve okunamaz (çökme yok, istek yok, söz); sınır $90071992547409 okunur, bir üstü değil",
     TG.teminat(yirmiHane) == nil && TG.teminatOkunamaz(yirmiHane) && TG.sayi(yirmiHane) == 1e20
     && TG.teminat(ikiUzeri53arti1) == nil && TG.teminatOkunamaz(ikiUzeri53arti1)
     && TG.sayi(e308) == 1e308 && TG.teminat(e308) == nil && TG.teminatOkunamaz(e308)
     && TG.teminat("90071992547409") == 90_071_992_547_409 && TG.teminat("90071992547410") == nil)
vaka("E", 2, "teminat olağan yolu aynen: «5,5» · «12.75» → okunur · boş okunamaz değil · «1,500» belirsiz okunamaz",
     TG.teminat("5,5") == 5.5 && TG.teminat("12.75") == 12.75 && !TG.teminatOkunamaz("") && !TG.teminatOkunamaz("  ")
     && TG.teminat("") == nil && TG.teminatOkunamaz("1,500") && TG.teminatOkunamaz("abc"))
var kutu = 12.0
if let n = TG.teminat(yirmiHane), n != kutu { kutu = n }
vaka("E", 3, "kutu 20 hane sonrası coinValue'yu yazmaz; yer tutucu / kaydırıcı → metin kesinTam: dev · NaN · ∞ · 1e308 → nil",
     kutu == 12 && TT.kesinTam(kutu) == 12 && TT.kesinTam(1e20) == nil && TT.kesinTam(.nan) == nil
     && TT.kesinTam(.infinity) == nil && TT.kesinTam(-.infinity) == nil && TT.kesinTam(1e308) == nil && TT.kesinTam(-1e20) == nil)
vaka("E", 4, "kesinTam eski Int(x) anlamı (sıfıra doğru) kesin sınırda: 12,9 → 12 · −12,9 → −12 · 2^53 → 9007199254740992 · 2^53+2 → nil · en küçük pozitif → 0",
     TT.kesinTam(12.9) == 12 && TT.kesinTam(-12.9) == -12 && TT.kesinTam(9_007_199_254_740_992) == 9_007_199_254_740_992
     && TT.kesinTam(9_007_199_254_740_994) == nil && TT.kesinTam(.leastNonzeroMagnitude) == 0 && TT.kesinTam(0) == 0)
vaka("E", 5, "tavanliTam üst sınırı kırpar, çökmez: 1e20 · ∞ · en büyük sonlu → 2^53 · −1e20 → −2^53 · NaN → 0 · 1234,7 → 1234",
     TT.tavanliTam(1e20) == 9_007_199_254_740_992 && TT.tavanliTam(.infinity) == 9_007_199_254_740_992
     && TT.tavanliTam(.greatestFiniteMagnitude) == 9_007_199_254_740_992 && TT.tavanliTam(-1e20) == -9_007_199_254_740_992
     && TT.tavanliTam(.nan) == 0 && TT.tavanliTam(1234.7) == 1234 && TT.tavanliTam(0) == 0)
"""


def oku(rel: str, yasa: dict[str, list[str]]) -> str:
    try:
        return (APP / rel).read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {rel} ({e})")
        return ""


def kod(metin: str) -> str:
    metin = re.sub(r"/\*.*?\*/", "", metin, flags=re.S)
    out = []
    for l in metin.splitlines():
        if l.strip().startswith("//"):
            continue
        i = l.find(" //")
        if i >= 0 and l[:i].count('"') % 2 == 0:
            l = l[:i]
        out.append(l)
    return "\n".join(out)


def govde(t: str, imza: str) -> str:
    i = t.find(imza)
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


def saniye(ifade: str) -> int:
    n = 1
    for p in ifade.split("*"):
        n *= int(p.strip())
    return n


def pencereler(g: str, aralik: str, yasa: dict[str, list[str]]) -> tuple[list[tuple[str, int]], float]:
    pg = govde(g, "private func defaultWindowSeconds(for interval: String) -> TimeInterval")
    pencere = {m.group(1): saniye(m.group(2)) for m in re.finditer(r'case "(\w+)": return ([\d\s*]+?)\s*(?:\n|$)', pg)}
    dm = re.search(r"default: return ([\d\s*]+?)\s*\n", pg)
    tick = re.search(r"static let tick: \[String\] = \[([^\]]*)\]", aralik)
    uzun = re.search(r"static let uzun: \[String\] = \[([^\]]*)\]", aralik)
    om = re.search(r"let minWindow = maxWindow / ([\d.]+)", g)
    if not pencere or not dm or not tick or not uzun or not om:
        yasa["V1"].append("pencere / aralık listesi / en küçük yakınlık okunamadı")
        return [], 1.0
    bilinen = re.findall(r'"(\w+)"', tick.group(1) + "," + uzun.group(1))
    return [(a, pencere.get(a, saniye(dm.group(1)))) for a in bilinen], 1.0 / float(om.group(1))


def yurut(kaynaklar: str, liste: list[tuple[str, int]], oran: float, yasa: dict[str, list[str]]) -> int:
    pl = "[" + ", ".join(f'("{a}", {w}.0)' for a, w in liste) + "]"
    with tempfile.TemporaryDirectory(prefix="x401-") as t:
        src = Path(t) / "main.swift"
        src.write_text(kaynaklar + "\n" + PROBE.replace("__PENCERELER__", pl).replace("__ORAN__", repr(oran)), encoding="utf-8")
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        try:
            d = subprocess.run(["xcrun", "swiftc", "-swift-version", "5", str(src), "-o", str(Path(t) / "p")], env=env,
                               capture_output=True, text=True, timeout=300)
            if d.returncode != 0:
                hata = [x for x in d.stderr.splitlines() if "error:" in x][:1] or d.stderr.strip().splitlines()[-1:]
                yasa["V1"].append(f"saf kaynaklar + probe derlenmedi: {hata[0][-220:] if hata else ''}")
                return 0
            k = subprocess.run([str(Path(t) / "p")], capture_output=True, text=True, timeout=120)
        except (FileNotFoundError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşulamadı: {e}")
            return 0
    if k.returncode != 0:
        yasa["V1"].append(f"probe çöktü ({k.returncode}): {k.stderr.strip()[-200:]}")
        return 0
    n = 0
    for s in k.stdout.splitlines():
        m = re.match(r"(OK|FAIL) ([GBTSNE])(\d+) (.*)", s)
        if not m:
            continue
        n += 1
        if m.group(1) == "FAIL":
            yasa[m.group(2)].append(f"{m.group(2)}{m.group(3)} {m.group(4)[:300]}")
    beklenen = 7 + 10 + 9 + 7 + 11 + 5
    if n != beklenen:
        yasa["V1"].append(f"probe {n} vaka bildirdi ({beklenen} olmalı)")
    return n


ZINCIR = ("{olcu}\n"
          "                .padding(.top, {t}.ust)\n"
          "                .padding(.bottom, {t}.alt + {t}.buyume)\n"
          "                .frame(minWidth: SKDokunmaHucresi.taban)\n"
          "                .contentShape(Rectangle())\n")


def secici(t: dict[str, str], yasa: dict[str, list[str]]) -> None:
    olcu = kod(t["olcu"])
    if olcu and "static let dokunmaTabani: CGFloat = 44" not in olcu:
        yasa["S"].append("`RDLOlcu.dokunmaTabani` 44 değil (SKDokunmaHucresi.taban aynası)")
    emir = kod(t["emir"])
    if emir:
        g = govde(emir, "private var orderTypeCoinRow: some View")
        ic = ZINCIR.format(olcu="                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { turSeciciBoyu = $0 }",
                           t="turSeciciTasmasi")
        if ic not in g:
            yasa["S"].append("emir sayfası Market / Limit seçicisinin etiketi 44 pt hücreyi kurmuyor (ölçü → dolgu → minWidth → contentShape)")
        dis = "            }\n            .padding(.top, -turSeciciTasmasi.ust)\n            .padding(.bottom, -turSeciciTasmasi.alt)\n"
        if dis not in g:
            yasa["S"].append("emir sayfası seçicisi yerleşimi geri almıyor (eksi dolgu `Menu`nün dışında değil)")
        if "SKDokunmaHucresi.tasma(cizilen: turSeciciBoyu, ustPay: 12, altPay: 12)" not in emir:
            yasa["S"].append("emir sayfası seçicisinin komşu payı yazılı değil (K163 b)")
    sec = kod(t["secici"])
    if sec:
        ic = ZINCIR.format(olcu="                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { cipBoyu = $0 }",
                           t="tasma").replace("\n                .", "\n                        .")
        if ic not in sec:
            yasa["S"].append("`LimitMarketPicker` çipi 44 pt hücreyi kurmuyor (saydam zemin dokunulmaz, çip ≈ 13 pt)")
        if ".padding(.top, -tasma.ust)\n        .padding(.bottom, -tasma.alt)" not in sec:
            yasa["S"].append("`LimitMarketPicker` yerleşimi geri almıyor")
    lim = kod(t["limit"])
    if lim and not re.search(r"LimitMarketPicker\([^)]*ustPay: \d+,\s*altPay: \d+\s*\)", lim, re.S):
        yasa["S"].append("Piyasa `LimitMarketPicker(` komşu paylarını yazmıyor (K163 b)")
    # rol taraması
    for p in sorted(APP.rglob("*.swift")):
        rel = p.relative_to(APP).as_posix()
        if rel in (F["emir"], F["secici"], F["limit"]):
            continue
        try:
            m = kod(p.read_text(encoding="utf-8"))
        except OSError:
            continue
        if "OrderType.allCases" in m or "LimitMarketPicker(" in m:
            yasa["S"].append(f"{rel}: emir türü seçicisi çiziyor, K163 hücresi bu nöbetin dışında")


def cubuk_ve_fiyat(t: dict[str, str], yasa: dict[str, list[str]]) -> None:
    cub = kod(t["cubuk"])
    if cub:
        bek = ("yonSoluk: SKEmirTusuGorunumu.bakiyeyiAsiyor(\n"
               "                    tutarP1x: P1XSymbol.p1x(dolarGirdisi: coinValue.rounded(.down)),\n"
               "                    serbestP1x: userVM.wallet?.marketAvailableBalance\n"
               "                )")
        if bek not in cub:
            yasa["B"].append("Piyasa Short / Long çubuğu bakiye aşımında soluk değil (`yonSoluk` gönderilen P1X > serbest P1X)")
    ak = kod(t["aksiyon"])
    if ak:
        if "var yonSoluk: Bool = false" not in ak or "if yonSoluk {" not in ak or ".allowsHitTesting(false)" not in ak:
            yasa["B"].append("`ActionButton` yön soluk örtüsü yok ya da dokunuşu tutuyor")
        if ak.count(".disabled(") != 4 or ak.count(".disabled(yonKapali)") != 2 or ak.count(".disabled(yonSayiOkunamaz)") != 2:
            yasa["B"].append("`ActionButton` yön tuşları soluklukta kapanıyor (yalnız görünüm; `.disabled` yalnız `yonKapali` + `yonSayiOkunamaz`)")
        if not re.search(r'\} else if yonSayiOkunamaz \{\s*SKYuzeyDurumu\(metin: AppLocale\.t\("sk\.terminal\.hata\.sayi"\)\)', ak):
            yasa["T"].append("`ActionButton` okunamayan teminatta Onay 296 sözünü söylemiyor")
    np = kod(t["numpad"])
    if np:
        for parca, neden in (
            ("var ondalikHane: Int = 0", "`TerminalNumpad` ondalık kipi (varsayılan 0) yok"),
            ("input = SKTusTakimiGirdisi.rakamEkle(input, rakam, ondalikHane: ondalikHane)", "rakam tuşu saf kurala gitmiyor"),
            ("input = SKTusTakimiGirdisi.sil(input, ondalikHane: ondalikHane)", "silme tuşu saf kurala gitmiyor"),
            ("if let sonraki = SKTusTakimiGirdisi.ayracEkle(input, ondalikHane: ondalikHane) {", "ayraç tuşu fiyat kipinde yazmıyor"),
        ):
            if parca not in np:
                yasa["N"].append(neden)
        if "Int(next) ?? 0" in np or "Int(input) ?? 0" in np:
            yasa["N"].append("`TerminalNumpad` cent'li metni tam sayıyla okuyor («0»a düşme)")
    lim = kod(t["limit"])
    if lim:
        if "max: SKEmirTusuGorunumu.kaydiriciTavani(serbestP1x: userVM.wallet?.marketAvailableBalance)" not in lim or "usdBalance" in lim:
            yasa["B"].append("Piyasa teminat kaydırıcısının tavanı serbest market bakiyesi değil (toplam bakiye sunucunun reddedeceği tutarı seçtirir)")
    if cub and "yonSayiOkunamaz: SKTutarGirdisi.teminatOkunamaz(marginUsdInput)" not in cub:
        yasa["T"].append("Piyasa çubuğu belirsiz / okunamayan teminatta istek yolluyor (33-delta ŞD3)")
    md, me = kod(t["manipdefter"]), kod(t["manipekran"])
    if md and ("(SKTutarGirdisi.sayi(model.emirFiyat) ?? 0) > 0 && (SKTutarGirdisi.sayi(model.emirAdet) ?? 0) > 0" not in md
               or "sebep: emirOkunamaz ? AppLocale.t(\"sk.terminal.hata.sayi\")" not in md):
        yasa["T"].append("Manipulation limit emri iki ayracı / belirsiz kuralı okumuyor ya da sözü söylemiyor (ŞD2 · ŞD3)")
    if me and "let fiyat = SKTutarGirdisi.sayi(emirFiyat), let adet = SKTutarGirdisi.sayi(emirAdet)" not in me:
        yasa["T"].append("Manipulation `emirVer` çıplak `Double` ile okuyor (ŞD2)")
    for ad in ("manipdefter", "manipekran"):
        if t[ad] and re.search(r"\bDouble\(\s*(?:model\.)?emir(?:Fiyat|Adet)\s*\)", kod(t[ad])):
            yasa["T"].append(f"{F[ad]}: çıplak `Double(emir…)` (TR virgülü / belirsiz okunmaz)")
    for ad in ("terminalgor", "piyasavm", "emir", "p1x"):
        if t[ad] and re.search(r"Int64\(\s*(?:P1XSymbol\.)?p1x\(", kod(t[ad])):
            yasa["N"].append(f"{F[ad]}: `Int64(p1x(…))` kesin sınırsız (17 hanede çöker, ŞD5)")
    if t["p1x"] and t["tustak"] and ("abs(p1x) <= 9_007_199_254_740_992" not in t["p1x"]
                                     or "static let kesinTavan: Double = 9_007_199_254_740_992" not in t["tustak"]):
        yasa["N"].append("P1X kesin sınırı iki dosyada aynı sayı değil (P1XSymbol.kesinP1x ↔ SKTusTakimiGirdisi.kesinTavan)")
    ps = kod(t["fiyat"])
    if ps and ("_priceText = State(initialValue: kotaDolar ? SKTusTakimiGirdisi.dolguSiz(SKTusTakimiGirdisi.kanonik(initialPrice)) : initialPrice)" not in ps
               or "priceText = SKTusTakimiGirdisi.dolguSiz(String(format: \"%.2f\", sent / 100))" not in ps):
        yasa["N"].append("PriceSheet açılış / +% metnini dolgusuz kurmuyor (dolgu oyuncu metnine taşınırsa «0,05» $5 olur, ŞD1)")
    tt = kod(t["tustak"])
    if tt and "dolguSiz(" in govde(tt, "static func rakamEkle(_ metin: String, _ rakam: Character, ondalikHane: Int) -> String"):
        yasa["N"].append("`rakamEkle` oyuncunun metnine dolgu atma uyguluyor («0,05» → $5, ŞD1)")
    kd = kod(t["kaydirici"])
    if kd and (kd.count("guard maxValue > minValue else {") != 2):
        yasa["B"].append("`LinearDotsSlider` tavan ≤ taban hâlini korumuyor (serbest < $2'de NaN konum)")
    fy = kod(t["fiyat"])
    if fy and "ondalikHane: kotaDolar ? 2 : 0" not in fy:
        yasa["N"].append("PriceSheet Sanal $ fiyatında cent kipini açmıyor (`ondalikHane: kotaDolar ? 2 : 0`)")
    for p in sorted(APP.rglob("*.swift")):
        rel = p.relative_to(APP).as_posix()
        if rel in (F["fiyat"], F["numpad"]):
            continue
        try:
            m = kod(p.read_text(encoding="utf-8"))
        except OSError:
            continue
        if "TerminalNumpad(" in m and "ondalikHane:" in m:
            yasa["N"].append(f"{rel}: tutar tuş takımı ondalık kipini açıyor (tutar tam birim kalır)")


CIPLAK_INT = re.compile(r"\bInt\((?!exactly:)")


def ciplak_int(t: dict[str, str], yasa: dict[str, list[str]]) -> None:
    """ŞE1: teminat / tutar / MAX rol dosyalarında çıplak `Int(Double)` (9,22e18 üstü / NaN tuzak) yok."""
    for ad in ("limit", "emir", "cubuk", "piyasavm", "aksiyon"):
        k = kod(t[ad])
        if k and CIPLAK_INT.search(k):
            satir = k[:CIPLAK_INT.search(k).start()].count("\n") + 1
            yasa["E"].append(f"{F[ad]}: çıplak `Int(` (kod satırı {satir}) — dev / NaN değerde çöker, `kesinTam` / `tavanliTam` (ŞE1)")
    lim = kod(t["limit"])
    if lim:
        for parca, neden in (
            ('placeholder: SKTusTakimiGirdisi.kesinTam(coinValue).map { String($0) } ?? "—",', "teminat yer tutucusu kesinTam değil"),
            ("guard let tam = SKTusTakimiGirdisi.kesinTam(newValue) else { return }", "kaydırıcı → metin kesinTam değil"),
        ):
            if parca not in lim:
                yasa["E"].append(f"LeverageLimitMarket: {neden} (20 hane → çökme, ŞE1)")
    tvm = kod(t["terminalvm"])
    if tvm:
        if "let affordableByWallet = SKTusTakimiGirdisi.tavanliTam(quoteBalance / price)" not in tvm:
            yasa["E"].append("NewTerminalViewModel alınabilir adet `tavanliTam` değil (dev bakiye / küçük fiyat → çökme)")
        for m in CIPLAK_INT.finditer(tvm):
            arg = tvm[m.end():tvm.find(")", m.end())]
            if not re.fullmatch(r"\s*(?:self\.|vm\.)?numpadValue\s*", arg):
                yasa["E"].append(f"NewTerminalViewModel: `Int({arg[:40]}` metin dışı dönüşüm (ŞE1)")
    kd = kod(t["kaydirici"])
    if kd and 'var valueLabel: (Double) -> String = { v in SKTusTakimiGirdisi.kesinTam(v).map { String($0) } ?? "—" }' not in kd:
        yasa["E"].append("LinearDotsSlider varsayılan etiketi kesinTam değil (a11y değeri her karede; dev değerde çöker)")
    em = kod(t["emir"])
    if em and (em.count("SKTusTakimiGirdisi.tavanliTam(") != 4):
        yasa["E"].append("LongShortSheet MAX (fiyat · bakiye) + iki limit metni `tavanliTam` değil (4 olmalı)")


def main() -> int:
    yasa: dict[str, list[str]] = {"G": [], "B": [], "T": [], "S": [], "N": [], "E": [], "V1": []}
    t = {k: oku(v, yasa) for k, v in F.items()}
    g = kod(t["grafik"])
    liste, oran = pencereler(g, kod(t["aralik"]), yasa)
    # B · sayfa bağlantısı
    emir = kod(t["emir"])
    beklenen_opak = (".opacity(SKEmirTusuGorunumu.soluk(\n"
                     "                tutarSifir: usdAmountInput == \"0\",\n"
                     "                klavyeYok: keyboardMissing,\n"
                     "                tutarP1x: P1XSymbol.p1x(dolarGirdisi: Double(usdAmountInput.replacingOccurrences(of: \",\", with: \".\")) ?? 0),\n"
                     "                serbestP1x: userVM.wallet?.marketAvailableBalance\n"
                     "            ) ? 0.5 : 1)")
    if emir and beklenen_opak not in emir:
        yasa["B"].append("LongShortSheet tuş opaklığı `SKEmirTusuGorunumu.soluk` (tutar 0 · klavye yok · gönderilen P1X > serbest P1X) değil")
    if emir and (emir.count(".disabled(") != 1 or ".disabled(marketFiyatBekleniyor)" not in emir):
        yasa["B"].append("LongShortSheet tuşu bakiye aşımında kapanıyor ya da fiyat kapısı değişti (yalnız görünüm onarıldı; `.disabled(` tek: `marketFiyatBekleniyor`)")
    if emir and "guard usdAmountInput != \"0\" else {" not in emir:
        yasa["B"].append("tutar 0 basışı artık konuşmuyor (eski kural)")
    # T · kutu bağlantısı
    lim = kod(t["limit"])
    if lim and "if let num = SKTutarGirdisi.teminat(newValue)," not in lim:
        yasa["T"].append("Piyasa teminat kutusu `SKTutarGirdisi.teminat(newValue)` ile okumuyor (iki ayraç + kesin sınır, ŞE1)")
    ciplak_int(t, yasa)
    if lim and re.search(r"\bDouble\(\s*newValue\s*\)", lim):
        yasa["T"].append("LeverageLimitMarket'te çıplak `Double(newValue)` var (TR virgülü okunmaz)")
    secici(t, yasa)
    cubuk_ve_fiyat(t, yasa)
    n = 0
    if all(t[k] for k in ("isaret", "bicim", "tus", "girdi", "hucre", "tustak", "ajan")) and liste:
        kaynak = "\n".join(t[k].replace("import Foundation", "").replace("import CoreGraphics", "")
                           for k in ("isaret", "bicim", "tus", "girdi", "hucre", "tustak", "ajan"))
        n = yurut("import Foundation\nimport CoreGraphics\n" + kaynak, liste, oran, yasa)
    kirmizi = {k: x for k, x in yasa.items() if x}
    if kirmizi:
        print("🔴 x401_grafik_emir:")
        for k, x in kirmizi.items():
            for s in x:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x401_grafik_emir: G {len(liste)} aralık × ¼'e dek yakınlık × 5 kayma × TR/EN: işaretler ayrı söz, 2–5 işaret, "
          f"1 günden uzunda tarihli · B tutar serbestin üstünde soluk (yalnız görünüm) · T teminat kutusu iki ayracı okur · "
          f"S emir türü seçicileri 44 pt hücre · N Sanal $ fiyatı cent'le yazılır · "
          f"E çıplak Int(Double) yok (20 hane çökmez) · "
          f"swiftc {n} vaka")
    return 0


if __name__ == "__main__":
    sys.exit(main())
