#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — zamana-yayma kurulumu (P06-PLAN §3 I-P06a) nöbeti gerçekten görüyor mu

Her mutant bir yasayı bozar (sabit · seçim · OFFLINE · hesap · gövde · grafik · ortak ad · sözlük);
`sk_yayma_kurulum_p06a_guard` onunla ölmek zorundadır (çıkış 1). Kaynak ağacın GEÇİCİ kopyası
(`sk_train_mutasyon.kopya`) bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ.
"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sk_train_mutasyon import kopya  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_yayma_kurulum_p06a_guard.py"
KAL = "CryptoHighway/SK/Train/Kalip/SKKalipZamanaYayma.swift"
PAR = "CryptoHighway/SK/Train/SKP06Parcalari.swift"
GRA = "CryptoHighway/SK/Train/SKTrainGrafigi.swift"
TCH = "CryptoHighway/NewComponents/Crypto/TradingChart.swift"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
BAS = "        guard !mesgul, let secim else { return }\n        mesgul = true\n"

MUTANTLAR = [
    ("M1 TUTARLAR okunmuyor", KAL, 'liste("TUTARLAR")', 'liste("TUTARLARX")'),
    ("M2 sembol listesi gömülü", KAL, "k.semboller.map { y in", '["BTCUSDT"].map { y in'),
    ("M3 seçim varsayılanlı", KAL, "@State private var secim: SKIkiPlan?\n", "@State private var secim: SKIkiPlan? = .spread\n"),
    ("M4 seçimsiz kilit yok", KAL, '        if secim == nil { return AppLocale.t("sk.train.yayma.secimYok", value: "Pick the plan you would commit to.") }\n', ""),
    ("M5 OFFLINE kilidi yok", KAL, '        if durum != .canli || onizlemeCevrimdisi(sembol) { return AppLocale.t("sk.train.yayma.cevrimdisi", value: "OFFLINE: no live price, START waits.") }\n', ""),
    ("M6 START kilide bağlı değil", KAL, "acik: kilitSebebi(durum, sembol: s) == nil && !mesgul,", "acik: !mesgul,"),
    ("M7 özet istemcide hesaplar", KAL, "SKSanalDolar.metin($0.parcaUsd, dil: dil)", "SKSanalDolar.metin(Double($0.plan.tutar) / Double($0.plan.parca), dil: dil)"),
    ("M8 gövde alanı eksik", KAL, '            "aralik": .metin(aralik ?? k.varsayilanAralik),\n', ""),
    ("M9 kurulum grafiği 40 mum", KAL, "mumSayisi: k.kurulumMumSayisi)", "mumSayisi: 40)"),
    ("M10 koşu grafiği mum", PAR, "noktalar: parcalar, seri: .cizgi,", "noktalar: parcalar, seri: .mum,"),
    ("M11 TradingChart çizgi alan kurar", TCH, "cizgiSerisi = lightweightCharts.addLineSeries(", "cizgiSerisi = nil; _ = lightweightCharts.addLineSeries("),
    ("M12 Train grafiği varsayılanı çizgi", GRA, "var seri: Seri = .mum\n", "var seri: Seri = .cizgi\n"),
    ("M13 Train grafiği varsayılan sayı", GRA, "var mumSayisi: Int = SKTrainGrafigi.mumSayisi\n", "var mumSayisi: Int = 24\n"),
    ("M14 tip adı P06'ya gömülü", PAR, "struct SKIkiPlanTablosu: View {", "struct SKP06Tablosu: View {"),
    ("M15 rol rengi takas", PAR, "case .now: return Self.karsilastirmaRengi", "case .now: return .rdlVeri"),
    ("M16 TR anahtarı eksik", TR, '"sk.train.yayma.baslat" = ', '"sk.train.yayma.baslatX" = '),
    # ── d1 Z1 · Y4 regex biçimleri ──
    ("M17 Double(tutar ?? 0) * oran", KAL, BAS, BAS + "        let _ = Double(tutar ?? 0) * oran\n"),
    ("M18 (parca ?? 1) * 2", KAL, BAS, BAS + "        let _ = (parca ?? 1) * 2\n"),
    ("M19 k.varsayilanTutar / n", KAL, BAS, BAS + "        let _ = k.varsayilanTutar / n\n"),
    ("M20 tutarlar.map { Double($0) * fee }", KAL, BAS, BAS + "        let _ = k.tutarlar.map { Double($0) * fee }\n"),
    # ── d1 Z2 · kapsam ──
    ("M21 START sebebi düştü", KAL, "sebep: kilitSebebi(durum, sembol: s),", "sebep: nil,"),
    ("M22 kurulum aralığı sabit dışı", KAL, "SKTrainGrafikSunum.aralik(k.kurulumAraligi)", "SKTrainGrafikSunum.aralik(k.varsayilanAralik)"),
    ("M23 seri TradingChart'a geçmiyor", GRA, "seriTuru: seri == .cizgi ? .cizgi(hex: renk.yukselen) : .mum(", "seriTuru: false ? .cizgi(hex: renk.yukselen) : .mum("),
    ("M24 plan anahtarı adı", PAR, "    case now\n    case spread\n", "    case simdi\n    case spread\n"),
    ("M25 EN anahtarı eksik", EN, '"sk.train.yayma.baslat" = ', '"sk.train.yayma.baslatX" = '),
    ("M26 CFG_SYM okunmuyor", KAL, 'metin("CFG_SYM")', 'metin("CFG_SYMX")'),
    ("M27 KUR_MUM_N okunmuyor", KAL, 'tam("KUR_MUM_N")', 'tam("KUR_MUM_NX")'),
    # ── d1 D1 · D2 · N1 ──
    ("M28 çizgi rengi köprüye yazılmıyor", TCH, "            coordinator.applyCizgiRengi()\n", ""),
    ("M29 çizgi rengi uygulanmıyor", TCH, "            opts.color = ChartColor(rawValue: hex)\n", ""),
    ("M30 kilitli segment görünmüyor", PAR, "                .opacity(acik ? 1 : Self.kilitliOpaklik)\n", ""),
    # ── S-P06 önizleme bağı ──
    ("M32 bayat önizleme gösterilir", KAL, "let o = onizleme.flatMap { $0.plan == secilenPlan(k) ? $0 : nil }", "let o = onizleme"),
    ("M33 önizleme OFFLINE'ı yok sayılır", KAL, "if durum != .canli || onizlemeCevrimdisi(sembol) {", "if durum != .canli {"),
    # ── d1 (DENETIM-INIS-P06a-ozet) ──
    ("M36 D1 ücret ham Double eşitliği", KAL, "return simdi == parcali ? simdi :", "return $0.ucret.now == $0.ucret.spread ? simdi :"),
    ("M37 Z1 OFFLINE önizlemenin planına bakar", KAL, "return (o.canli[sembol] ?? nil) == nil", "return (o.canli[o.plan.sembol] ?? nil) == nil"),
    ("M38 Z2 erteleme yok", KAL, "        try? await Task.sleep(for: Self.onizlemeErtelemesi)\n", ""),
    ("M39 Z3 önde kapısı yok", KAL, "baglam.sefer.durum == .acik && !suruyor && gorunur && onde", "baglam.sefer.durum == .acik && !suruyor"),
    ("M40 Z5 döngü kapıyı izlemez", KAL, "while !Task.isCancelled, onizlemeEtkin {", "while !Task.isCancelled {"),
    ("M41 Z5 iptal denetimi yok", KAL, "if Task.isCancelled { return }\n                onizleme = o", "onizleme = o"),
    ("M42 Z5 aralık 1 sn", KAL, "static let onizlemeAraligi: TimeInterval = 15\n", "static let onizlemeAraligi: TimeInterval = 1\n"),
    ("M43 Z5 geri çekilme min", KAL, "max(Self.onizlemeAraligi, IstekGeriCekilme.gecikme(", "min(Self.onizlemeAraligi, IstekGeriCekilme.gecikme("),
    ("M44 Z5 sefer kapalıda sürer", KAL, "case .modulKapali, .hesapGerekli, .bulunamadi, .seferKapali: return", "case .modulKapali, .hesapGerekli, .bulunamadi: return"),
    ("M45 Z4 takvim kısa biçim", KAL, "Self.aralikUzun($0.plan.aralik, dil: dil)", "SKTrainZaman.aralik($0.plan.aralik)"),
    ("M35 hesap interpolasyonda", KAL, "Self.aralikUzun($0.plan.aralik, dil: dil))", "\"\\\\($0.plan.parca * 2)\")"),
    ("M34 sorgu adı n", "CryptoHighway/SK/Train/SKTrainServisi.swift", 'URLQueryItem(name: "parca", value: String(parca))', 'URLQueryItem(name: "n", value: String(parca))'),
    # ── Dalga 2 · kare 3 ──
    ("K1 BIRAK eylem adı", KAL, '["eylem": .metin("birak")]', '["eylem": .metin("cik")]'),
    ("K2 BIRAK tek dokunuş", KAL, "        guard birakOnay else {\n            birakOnay = true\n", "        guard true else {\n            birakOnay = true\n"),
    ("K3 grafik aralığı istemcide", KAL, "aralik: g.grafik.aralik,", "aralik: g.plan.aralik,"),
    ("K4 grafik başlangıcı yok", KAL, "baslangicMs: Int(g.grafik.baslangicMs))", "baslangicMs: nil)"),
    ("K5 klines başlangıç düştü", GRA, "limit: mumSayisi, baslangicMs: baslangicMs)", "limit: mumSayisi)"),
    ("K6 fark istemcide", KAL, "canliVar ? g.fark.map { SKSanalDolar.pnl($0, dil: dil) }", "canliVar ? g.planlar[\"spread\"]?.net.map { SKSanalDolar.pnl($0, dil: dil) }"),
    ("K7 PARÇA n dolumdan", KAL, "String(g.parca), String(g.toplamParca)", "String(g.dolumlar[\"spread\"]?.count ?? 0), String(g.toplamParca)"),
    ("K8 sayaç hedef alanı başlangıç", PAR, "if let s = g.siradakiParcaMs {", "if let s = Optional(g.baslangicMs) {"),
    # ── kare 3 d1 ──
    ("K9 sayaç cihaz saati", KAL, "SKTrainZaman.simdi(an.date).timeIntervalSince1970", "an.date.timeIntervalSince1970"),
    ("K10 okuma hatası yok sayılır", KAL, "let canliVar = g.canli != nil && baglam.okumaHatasi == nil", "let canliVar = g.canli != nil"),
    ("K11 NET istemcide", PAR, "simdi: pnl(canli(a.net)),", "simdi: pnl(canli(a.deger.map { $0 - 1 })),"),
    ("K12 DEĞER nakitten", PAR, "simdi: usd(canli(a.deger)),", "simdi: usd(canli(a.nakit)),"),
    ("K13 adet hanesi sabit 6", PAR, "let q = SKIkiPlanSaf.adetHanesi(g.plan.sembol)", "let q = 6"),
    ("K14 ücret etiketi ayrı anahtar", KAL, 'AppLocale.t("sk.train.etiket.ucret", value: "FEE · %@")', 'AppLocale.t("sk.train.ikiplan.ucret", value: "FEE · %@")'),
    ("K15 saniye 1 sa üstünde", PAR, "guard s >= 3_600 else {", "guard s >= 0 else {"),
    ("K16 CANLI çevrimdışında yanar", KAL, 'Text(verbatim: canliVar ? g.canli.map { SKSanalDolar.fiyat($0.fiyat, dil: dil) } ?? "—" : "—")', 'Text(verbatim: g.canli.map { SKSanalDolar.fiyat($0.fiyat, dil: dil) } ?? "—")'),
    ("K17 BIRAK geniş dolu tuş", KAL, "                    .fixedSize()\n", ""),
    ("K18 BIRAK istek sürerken kilitsiz", KAL, "renk: .rdlZarar, yukleniyor: mesgul) {", "renk: .rdlZarar) {"),
    ("K19 şerit P06'da mum takvimine sayar", "CryptoHighway/SK/Train/SKTurDurumu.swift", "if sefer.durum == .acik, kalip != .zamanaYayma, let bitis", "if sefer.durum == .acik, let bitis"),
    ("K20 sayaç BİTİYOR yok", KAL, ": g.turBitisMs == nil ? AppLocale.t(\"sk.train.ikiplan.kapaniyor\"", ": false ? AppLocale.t(\"sk.train.ikiplan.kapaniyor\""),
    ("K22 parça beklemesinde BİTİYOR", KAL, ": g.siradakiParcaMs != nil ? AppLocale.t(\"sk.train.ikiplan.fiyatBekleniyor\"", ": false ? AppLocale.t(\"sk.train.ikiplan.fiyatBekleniyor\""),
    ("K23 kurulum ücreti işaretsiz", KAL, "let simdi = SKIkiPlanKarneSunum.eksi($0.ucret.now, dil)", "let simdi = SKSanalDolar.metin($0.ucret.now, dil: dil)"),
    ("K24 tur açılınca ritim kurulmaz", "CryptoHighway/SK/Train/SKDersOynatici.swift", "                                  if h == nil { ritim += 1 }\n", ""),
    ("K21 çip a11y etiketi birleşik", PAR, "                .accessibilityLabel(Text(verbatim: o.ad))\n", ""),
    ("M31 karşılaştırma rolü veri", PAR, "static var karsilastirmaRengi: Color { .rdlMenekse }", "static var karsilastirmaRengi: Color { .rdlVeri }"),
]


def kos(td: Path) -> int:
    env = {**os.environ, "SK_TRAIN_KOK": str(td)}
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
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
