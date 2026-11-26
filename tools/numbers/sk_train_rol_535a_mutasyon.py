#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `sk_train_rol_535a_guard` gerçekten görüyor mu (Blok 535-a, R3 §7)

Her mutant bir kuralı bozar ya da ESKİ hâli (b09b17a4) geri getirir; YALNIZ bu nöbetle ölmek zorundadır
(D davranış · G/V/B/A/H/T çağıran). Kaynak ağacın GEÇİCİ kopyası (`sk_train_mutasyon.kopya` + Pro paneli + Inter)
bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ. (Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sk_train_mutasyon import kopya  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_train_rol_535a_guard.py"
T = "CryptoHighway/SK/Train/"
SAF, GOR, OYN = T + "SKTrainRolSunum.swift", T + "SKTrainRolGorunumu.swift", T + "SKDersOynatici.swift"
CAG, TPS, SIN, BOL = T + "Kalip/SKKalipCagri.swift", T + "Kalip/SKKalipTpSlTur.swift", T + "Kalip/SKKalipSinyal.swift", T + "Kalip/SKKalipBolge.swift"
KAR, TUR = T + "SKKalipKarnesi.swift", T + "SKTurDurumu.swift"
TUS = "CryptoHighway/SK/Bilesen/SKAksiyonTusu.swift"

MUTANTLAR = [
    # ── D (saf tablo, swiftc fikstür) ──
    ("D1 TP veri (eski)", SAF, "case .tp: return .amber", "case .tp: return .veri"),
    ("D2 GİRİŞ amber (eski)", SAF, "case .giris: return .veri", "case .giris: return .amber"),
    ("D3 eşik 15 (eski P03)", SAF, "geriSayimEsigi: TimeInterval = 60", "geriSayimEsigi: TimeInterval = 15"),
    ("D4 eşik sınırı <", SAF, "kalan <= geriSayimEsigi", "kalan < geriSayimEsigi"),
    ("D5 bitiş yok → amber", SAF, "guard let kalan, kalan <= geriSayimEsigi else { return .govde }",
     "guard let kalan else { return .amber }\n        guard kalan <= geriSayimEsigi else { return .govde }"),
    ("D6 eksi kalan soluk (eski şerit)", SAF, "guard let kalan, kalan <= geriSayimEsigi else { return .govde }",
     "guard let kalan, kalan <= geriSayimEsigi else { return .govde }\n        if kalan <= 0 { return .soluk }"),
    ("D7 bölge takası", SAF, "tuttu ? .veri : .zarar", "tuttu ? .zarar : .veri"),
    ("D8 tradeOpen her kabulde", SAF, "kabul && (bolgeKilidi || sonrakiDolum > oncekiDolum)", "kabul"),
    ("D9 kabulsüz tradeOpen", SAF, "kabul && (bolgeKilidi || sonrakiDolum > oncekiDolum)", "(bolgeKilidi || sonrakiDolum > oncekiDolum)"),
    ("D10 >= artış", SAF, "sonrakiDolum > oncekiDolum)", "sonrakiDolum >= oncekiDolum)"),
    ("D16 P04 kilidi sessiz (DÜZELT 1)", SAF, "kabul && (bolgeKilidi || sonrakiDolum > oncekiDolum)", "kabul && sonrakiDolum > oncekiDolum"),
    ("D11 karar hatası şeritte de", SAF, "k != .karar", "true"),
    ("D12 P05 BIRAK + GİRİŞ (bulgu 10)", SAF, "        if faz == \"birak\" {\n            guard let birak else { return [] }\n"
     "            return [Cizgi(id: \"train.birak\", fiyat: birak, rol: .soluk, stil: .noktali, baslik: .birak)]\n        }\n", ""),
    ("D13 TP stili düz", SAF, "stil: .kesik, baslik: .tp)", "stil: .duz, baslik: .tp)"),
    ("D14 başlangıç çizgisi amber", SAF, "rol: seviyeRolu(.sl), stil: .noktali, baslik: .sl))\n            }\n        }",
     "rol: .amber, stil: .noktali, baslik: .sl))\n            }\n        }"),
    ("D15 basış sesi işlemAçıldı", SAF, "static let basisSesi: KararSesi = .karar", "static let basisSesi: KararSesi = .islemAcildi"),
    # ── S ──
    ("S1 saf katmana SwiftUI", SAF, "import Foundation\n", "import Foundation\nimport SwiftUI\n"),
    # ── G (geri sayım çağıranı) ──
    # 544-c: 549 kalan süreyi `let kalan = bitis?.timeIntervalSince(simdi)` olarak ayırdı — çapa yeni satır,
    # mutant aynı eski ≤15 eşiğini geri getirir.
    ("G1 P03 ≤15 (eski)", CAG, ".foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: kalan))",
     ".foregroundStyle((bitis.map { $0.timeIntervalSince(simdi) > 15 } ?? true) ? Color.rdlMetin : Color.rdlAmber)"),
    ("G2 şerit hep amber (eski)", TUR, ".foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: kalan))",
     ".foregroundStyle(kalan > 0 ? Color.rdlAmber : Color.rdlSoluk)"),
    ("G3 P04 hep soluk (eski)", BOL, ".foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: bitis?.timeIntervalSince(SKTrainZaman.simdi(an.date))))",
     ".foregroundStyle(Color.rdlSoluk)"),
    ("G4 P02 kalan süre soluk/amber (eski)", SIN, "Text(AppLocale.t(\"sk.train.p04.kalanSure\", SKM3Bicim.kalan(bitis, simdi: an.date)))\n"
     "                            .rdlYazi(.satirMetni)\n                            .monospacedDigit()\n"
     "                            .foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: bitis.timeIntervalSince(an.date)))",
     "Text(AppLocale.t(\"sk.train.p04.kalanSure\", SKM3Bicim.kalan(bitis, simdi: an.date)))\n"
     "                            .rdlYazi(.satirMetni)\n                            .monospacedDigit()\n"
     "                            .foregroundStyle(bitis.timeIntervalSince(an.date) > 60 ? Color.rdlSoluk : Color.rdlAmber)"),
    ("G5 P05 sıradaki soluk (eski)", TPS, ".foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: siradaki.timeIntervalSince(an.date)))",
     ".foregroundStyle(Color.rdlSoluk)"),
    # ── V (seviye çağıranı) ──
    ("V1 P01 GİRİŞ çizgisi amber elle", TPS, "            c.append(R.seviyeCizgisi(.giris, f))\n        }\n        let adim",
     "            return [SKFiyatCizgisi(id: \"train.entry\", fiyat: f, renkHex: SKTemaHex.amber, stil: .duz, baslik: \"ENTRY\")]\n        }\n        let adim"),
    ("V2 P02 TP veri (eski)", SIN, "deger: SKSanalDolar.fiyat(gi.tp, dil: dil), degerRengi: SKTrainRolSunum.renk(.tp))",
     "deger: SKSanalDolar.fiyat(gi.tp, dil: dil), degerRengi: .rdlVeri)"),
    ("V2b P02 KÂR AL önizleme K/Z (eski G3)", SIN, "Self.pnl(s.hedefNetP1x, dil),\n                             degerRengi: SKTrainRolSunum.renk(.tp))",
     "Self.pnl(s.hedefNetP1x, dil),\n                             degerRengi: skParaYonRengi(Double(s.hedefNetP1x) / 100))"),
    ("V3 P03 GİRİŞ değeri renksiz", CAG, "?? d.fiyat,\n                                 degerRengi: SKTrainRolSunum.renk(.giris))", "?? d.fiyat)"),
    ("V4 P01 TP kat satırı veri (eski)", TPS, "renk: SKTrainRolSunum.renk(.tp),", "renk: .rdlVeri,"),
    ("V5 açık tur SL zarar elle", TPS, "deger: Self.katMetni(k),\n                                 degerRengi: SKTrainRolSunum.renk(.sl))",
     "deger: Self.katMetni(k),\n                                 degerRengi: .rdlZarar)"),
    ("V6 P03 GİRİŞ çizgisi amber (eski)", CAG, "c.append(SKTrainRolSunum.fiyatCizgisi(SKTrainRolSunum.seviyeCizgisi(.giris, giris)))",
     "c.append(SKFiyatCizgisi(id: \"train.entry\", fiyat: giris, renkHex: SKTemaHex.amber, stil: .duz, baslik: \"ENTRY\"))"),
    # ── B (bölge çağıranı) ──
    ("B1 P03 sonuç soluk etikette (eski)", CAG, "SKKotasyonSatiri(etiket: ([t.sembol, secim].compactMap { $0 })",
     "SKKotasyonSatiri(etiket: ([t.sembol, secim, sonucMetni].compactMap { $0 })"),
    ("B2 P03 sonuç tek renk", CAG, ".foregroundStyle(SKTrainRolSunum.bolgeSonucRengi(tuttu: tuttu))", ".foregroundStyle(Color.rdlSoluk)"),
    ("B3 P04 held elle", T + "SKBolgeSunum.swift", "case .held: return SKTrainRolSunum.bolgeSonucRolu(tuttu: true)", "case .held: return .veri"),
    ("B3b P04 durumRengi elle", BOL, "        d.rol.renk\n", "        d == .held ? .rdlVeri : d.rol.renk\n"),
    ("B4 karne tuttu kazanç (eski)", KAR, "KB.sayi(r.n(\"tuttu\")) : \"—\", renk: SKTrainRolSunum.bolgeSonucRengi(tuttu: true)),",
     "KB.sayi(r.n(\"tuttu\")) : \"—\", renk: .rdlKazanc),"),
    # ── A (ses çağıranı) ──
    ("A1 P02 çift basış sesi (eski)", SIN, "        // Blok 535-a rol 4:", "        SFXManager.shared.playEnhanced(ActionSound.action, haptic: .medium)\n        // Blok 535-a rol 4:"),
    ("A2 P02 successPop (eski)", SIN, "        if hata == nil { secilenKesme = nil }",
     "        if hata == nil { SFXManager.shared.playEnhanced(ActionSound.tradeOpen, haptic: .successPop); secilenKesme = nil }"),
    ("A3 turAc koşulsuz tradeOpen", OYN, "kabulSesi(oncekiDolum: 0, tur, bolgeKilidi: ders.kart.kalip == .bolge || ders.kart.kalip == .kabulRet || ders.kart.kalip == .akis)",
     "SKTrainRolSunum.cal(.islemAcildi)"),
    ("A4 eşleme successPop", GOR, "ActionSound.tradeOpen, haptic: .medium)", "ActionSound.tradeOpen, haptic: .successPop)"),
    ("A5 kararVer önceki dolum 0", OYN, "let once = s.turlar.first { $0.id == turId }?.dolumlar.count ?? 0", "let once = 0"),
    # 463: X281 `acilanTuruYaz` kabul sesi ile `tazele` arasına girdi — çapa üç satır; mutant aynı kural (ses tazelemeden sonra).
    ("A9 ses tazelemeden sonra (DÜZELT 2)", OYN, "            if !akisKarti { kabulSesi(oncekiDolum: 0, tur, bolgeKilidi: ders.kart.kalip == .bolge || ders.kart.kalip == .kabulRet || ders.kart.kalip == .akis) }\n            // X281: basışın cevabı (açılan tur) şeride HEMEN yazılır; şerit `GET /sefer`i beklemez, okuma arkadan tamamlar.\n            acilanTuruYaz(tur, seferId: s.id)\n            await tazele(s.id)\n",
     "            // X281: basışın cevabı (açılan tur) şeride HEMEN yazılır; şerit `GET /sefer`i beklemez, okuma arkadan tamamlar.\n            acilanTuruYaz(tur, seferId: s.id)\n            await tazele(s.id)\n            if !akisKarti { kabulSesi(oncekiDolum: 0, tur, bolgeKilidi: ders.kart.kalip == .bolge || ders.kart.kalip == .kabulRet || ders.kart.kalip == .akis) }\n"),
    ("A15 tazeleden sonra ek tradeOpen (d2)", OYN, "            if !akisKarti { kabulSesi(oncekiDolum: 0, tur, bolgeKilidi: ders.kart.kalip == .bolge || ders.kart.kalip == .kabulRet || ders.kart.kalip == .akis) }\n            // X281: basışın cevabı (açılan tur) şeride HEMEN yazılır; şerit `GET /sefer`i beklemez, okuma arkadan tamamlar.\n            acilanTuruYaz(tur, seferId: s.id)\n            await tazele(s.id)\n",
     "            if !akisKarti { kabulSesi(oncekiDolum: 0, tur, bolgeKilidi: ders.kart.kalip == .bolge || ders.kart.kalip == .kabulRet || ders.kart.kalip == .akis) }\n            // X281: basışın cevabı (açılan tur) şeride HEMEN yazılır; şerit `GET /sefer`i beklemez, okuma arkadan tamamlar.\n            acilanTuruYaz(tur, seferId: s.id)\n            await tazele(s.id)\n            SKTrainRolSunum.cal(.islemAcildi)\n"),
    ("A16 kararVer ek tradeOpen (d2)", OYN, "            kabulSesi(oncekiDolum: once, tur, bolgeKilidi: ders?.kart.kalip == .itki)\n            await tazele(s.id)\n",
     "            kabulSesi(oncekiDolum: once, tur, bolgeKilidi: ders?.kart.kalip == .itki)\n            await tazele(s.id)\n            SKTrainRolSunum.cal(SKTrainRolSunum.KararSesi.islemAcildi)\n"),
    ("A17 kabulSesi dışı ses fonksiyonu (d2)", OYN, "    private func kabulSesi(oncekiDolum:",
     "    private func ekSes() { SKTrainRolSunum.cal(.islemAcildi) }\n\n    private func kabulSesi(oncekiDolum:"),
    ("A10 P04 kilidi bayraksız", OYN, "bolgeKilidi: ders.kart.kalip == .bolge || ders.kart.kalip == .kabulRet || ders.kart.kalip == .akis)", "bolgeKilidi: false)"),
    ("A11 sonraki dolum yerel durumdan", OYN, "sonrakiDolum: tur.dolumlar.count,", "sonrakiDolum: (sefer?.turlar.first { $0.id == tur.id }?.dolumlar.count ?? 0),"),
    ("A12 P01 kat çift haptik (DÜZELT 3)", TPS, "acik: acik,\n                      basisHaptigi: false) {", "acik: acik) {"),
    ("A13 P02 çip çift haptik", SIN, "secili: secili?.riskYuzde == r, basisHaptigi: false) {", "secili: secili?.riskYuzde == r) {"),
    ("A14 P02 çip seçim haptiği yok", SIN, "                    SFXManager.shared.haptic(.selectionChange)\n                    secilenRisk = r", "                    secilenRisk = r"),
    ("A6 kararVer basış sesi yok", OYN, "        SKTrainRolSunum.cal(SKTrainRolSunum.basisSesi)\n        let once = s.turlar.first",
     "        let once = s.turlar.first"),
    # ── H (hata yeri) ──
    ("H1 kararVer şeride yazar (eski)", OYN, "            let h = SKTrainHatasi.sinifla(error)\n            hataYaz(h, .karar)",
     "            let h = SKTrainHatasi.sinifla(error)\n            hata = h"),
    # 463: X133 `sonBitenSeferiGetir` de `.okuma` yazar — çapa `tazele`nin satırı (`okumaHatasi = h` ile tek).
    ("H2 tazele kaynağı karar", OYN, "hataYaz(h, .okuma)\n            okumaHatasi = h", "hataYaz(h, .karar)\n            okumaHatasi = h"),
    ("H3 P02 satır teklif kartında (eski)", SIN, "                girisTusu(t, secili: secili)\n",
     "                girisTusu(t, secili: secili)\n                if let h = kararHatasi {\n                    SKYuzeyDurumu(metin: h.metin, renk: .rdlZarar)\n                }\n"),
    ("H4 P02 409 kırmızı", SIN, "renk: h.kararReddi ? .rdlZarar : .rdlSoluk)\n                }\n                if !kacanlar",
     "renk: .rdlZarar)\n                }\n                if !kacanlar"),
    ("H5 P03 409 iki kez", CAG, "if let h = kararHatasi, h != .pencereKapali", "if let h = kararHatasi"),
    ("H6 hataYaz koşulsuz", OYN, "if SKTrainRolSunum.seritte(kaynak) { hata = h }", "hata = h"),
    ("H7 P03 okuma kartta da (eski)", CAG, "            if baglam.okumaHatasi == nil {\n",
     "            if let h = baglam.okumaHatasi { SKYuzeyDurumu(metin: h.metin) }\n            if baglam.okumaHatasi == nil {\n"),
    ("H8 şerit okuma dokunulmaz", OYN, "yenidenSor: durum.okumaHatasi != nil ? { ritim += 1 } : nil", "yenidenSor: nil"),
    ("H9 okuma dönünce şerit bayat", OYN, "            if okumaHatasi != nil, hata == okumaHatasi { hata = nil }\n", ""),
    ("A7 P03 GİR bileşen haptiği açık", CAG, "acik: !mesgul, basisHaptigi: false) {\n                        Task { await karar(t, Self.gir) }",
     "acik: !mesgul) {\n                        Task { await karar(t, Self.gir) }"),
    # 544-c: 543-T8 haptiği `SKBasisMandali`nin iki yoluna (basış · eylem) taşıdı — çapa basış yolu.
    ("A8 bileşen haptiği koşulsuz", TUS, "        if haptik { SFXManager.shared.haptic(.medium) }\n        eylem()\n    }\n\n    func birakildi",
     "        SFXManager.shared.haptic(.medium)\n        eylem()\n    }\n\n    func birakildi"),
    # ── T (tuş) ──
    ("T1 P03 yan yana (eski)", CAG, "                VStack(spacing: normalizeHeight(8)) {\n                    SKAksiyonTusu(etiket: AppLocale.t(\"sk.train.p03.gir\"",
     "                HStack(spacing: normalizeWidth(8)) {\n                    SKAksiyonTusu(etiket: AppLocale.t(\"sk.train.p03.gir\""),
    ("T2 P02 çip tek sıra (eski)", SIN, "return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: normalizeWidth(6)), count: Self.cipSutunu),\n"
     "                         spacing: normalizeHeight(8)) {", "return HStack(spacing: normalizeWidth(6)) {"),
    ("T3 P02 çip 6 sütun", SIN, "static let cipSutunu = 3", "static let cipSutunu = 6"),
]


def kos(td: Path) -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True,
                          env={**os.environ, "SK_TRAIN_KOK": str(td)}).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        for rel in ("NewComponents/Crypto/ProActionPanel.swift", "Fonts/inter/Inter_18pt-Bold.ttf"):
            (td / "CryptoHighway" / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / "CryptoHighway" / rel, td / "CryptoHighway" / rel)
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, dosya, eski, yeni in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                print(f"🔴 {ad}: ÇAPA {asil.count(eski)} (1 olmalı)")
                kotu += 1
                continue
            try:
                p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
                r = kos(td)
            finally:
                p.write_text(asil, encoding="utf-8")
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
