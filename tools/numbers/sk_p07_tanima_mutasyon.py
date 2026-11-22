#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `sk_p07_tanima_guard` gerçekten görüyor mu (P07-PLAN §3 I-P07a)

Her mutant bir kuralı bozar (sıra · hesap · basamak · gövde · LOCK kapısı · sayaç · ritim · derinlik · sözlük ·
saf çekirdek · DTO) ve YALNIZ bu nöbetle ölmek zorundadır. Kaynak ağacın GEÇİCİ kopyası (`sk_train_mutasyon.kopya`
+ probe + fikstür) bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ. (Nöbet değildir: kuyruğu
`raise SystemExit`.)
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
NOBET = KOK / "tools/numbers/sk_p07_tanima_guard.py"
EKLER = ("tools/numbers/sk_p07_tanima_probe.swift", "tools/numbers/sk_p07_tanima_fikstur.json")
T = "CryptoHighway/SK/Train/"
KAL, PAR, MOD = T + "Kalip/SKKalipLikidite.swift", T + "SKP07Parcalari.swift", T + "SKTrainModelleri.swift"
EN, TR = "CryptoHighway/Localization/en.lproj/Localizable.strings", "CryptoHighway/Localization/tr.lproj/Localizable.strings"

MUTANTLAR = [
    # ── P1 sıra ──
    ("P1a sütunlar sıralanır", KAL, "SKTahminSutunlari(semboller: g.sira) { s in", "SKTahminSutunlari(semboller: g.sira.sorted()) { s in"),
    ("P1b önizleme dizi sırasıyla eşlenir", KAL, "parite: onizleme?.pariteler.first { $0.sembol == s }", "parite: onizleme?.pariteler.first"),
    ("P1c grup sırası okunur", KAL, "        let tahminAsamasi = tur.durum == .bekliyor && g.asama == .tahmin\n",
     "        let tahminAsamasi = tur.durum == .bekliyor && g.asama == .tahmin\n        let _ = tur.sembol\n"),
    ("P1d gövde sırası değişir", KAL, "SKP07Saf.kilitGovdesi(sira: g.sira, tahminler: tahminler, merdiven: g.merdiven)",
     "SKP07Saf.kilitGovdesi(sira: Array(tahminler.keys), tahminler: tahminler, merdiven: g.merdiven)"),
    # ── P2 hesap ──
    # ── P3 basamak + gövde ──
    ("P3b ▲ basamaksız", PAR, "if let b = SKP07Saf.adim(tahmin, yon: yon, merdiven) { sec(b) }", "if let t = tahmin { sec(t) }"),
    ("P3c gövde anahtarı", KAL, '["tahminler": .nesne(govde.mapValues { .sayi($0) })]', '["tahmin": .nesne(govde.mapValues { .sayi($0) })]'),
    ("P3d tur açılışı gövdeli", KAL, "kararHatasi = await baglam.turAc([:])", 'kararHatasi = await baglam.turAc(["sembol": .metin("BTCUSDT")])'),
    # ── P4 kapı ──
    ("P4a LOCK kapısız", KAL, "acik: bekleme == nil && !mesgul,", "acik: !mesgul,"),
    ("P4b OFFLINE sebepsiz", KAL, "sebep: bekleme == .cevrimdisi\n", "sebep: bekleme == .eksikTahmin\n"),
    ("P4c ▲▼ kilitte açık", PAR, ".allowsHitTesting(degisebilir)", ".allowsHitTesting(true)"),
    ("P4d OFFLINE eksikten sonra", PAR,
     "        if sira.isEmpty || sira.contains(where: { !defterVar.contains($0) }) { return .cevrimdisi }\n"
     "        if sira.contains(where: { s in tahminler[s].map { !merdiven.contains($0) } ?? true }) { return .eksikTahmin }\n",
     "        if sira.contains(where: { s in tahminler[s].map { !merdiven.contains($0) } ?? true }) { return .eksikTahmin }\n"
     "        if sira.isEmpty || sira.contains(where: { !defterVar.contains($0) }) { return .cevrimdisi }\n"),
    ("P4e defter yokken dokunuş", PAR, "    private var degisebilir: Bool { acik && defterVar }", "    private var degisebilir: Bool { acik }"),
    # ── P5 sayaç ──
    ("P5a cihaz saati", PAR, "hedefMs - SKTrainZaman.simdi(an.date).timeIntervalSince1970 * 1_000", "hedefMs - an.date.timeIntervalSince1970 * 1_000"),
    ("P5b 0'da donar", PAR, "        guard kalanMs.isFinite, kalanMs > 0 else { return .okunuyor }\n        return .sayiyor(Int((kalanMs / 1_000).rounded(.up)))",
     "        guard kalanMs.isFinite else { return .okunuyor }\n        return .sayiyor(max(0, Int((kalanMs / 1_000).rounded(.up))))"),
    ("P5c ara hâl metni yok", PAR, 'Text(verbatim: AppLocale.t("sk.train.p07.okunuyor", value: "READING THE BOOK…"))',
     'Text(verbatim: "0")'),
    ("P5d takvim sunucu anı (d1 D1)", PAR, "SKSayacTakvimi(CountdownSchedule(deadline: nil, saniyelik: true)) { an in",
     "SKSayacTakvimi(CountdownSchedule(deadline: Date(timeIntervalSince1970: hedefMs / 1_000))) { an in"),
    # ── P6 ritim ──
    ("P6a önizleme kilitte sürer", KAL, "OnizlemeAnahtari(tur: tur.id, etkin: tahminAsamasi && gorunur && onde && kilitAniMs == nil)",
     "OnizlemeAnahtari(tur: tur.id, etkin: gorunur && onde && kilitAniMs == nil)"),
    ("P6b dolum yoklaması sınırsız", KAL, "while !Task.isCancelled, n < SKP07Saf.dolumYoklamaSiniri {", "while !Task.isCancelled {"),
    ("P6c yoklama sınırı 60", PAR, "    static let dolumYoklamaSiniri = 15", "    static let dolumYoklamaSiniri = 60"),
    ("P6d okuma hatasında sürer", KAL, ", hata: baglam.okumaHatasi != nil)", ", hata: false)"),
    ("P6e seyrelme yok", KAL, "let bekle = deneme == 0 ? k.yenilemeSn : max(k.yenilemeSn, IstekGeriCekilme.gecikme(",
     "let bekle = deneme == 0 ? k.yenilemeSn : max(k.yenilemeSn, 0 * IstekGeriCekilme.gecikme("),
    ("P6g eski önizleme kalır (d1 Z1)", KAL, "            tahminler = SKP07TahminHafizasi.oku(tur: tur.id)\n            onizleme = nil\n",
     "            tahminler = SKP07TahminHafizasi.oku(tur: tur.id)\n"),
    # ── P7 derinlik ──
    ("P7a LWC", KAL, "    private func turBasi(", "    private func lwc() -> some View { SKTrainGrafigi(sembol: \"BTC\", aralik: .m5) }\n\n    private func turBasi("),
    # ── P8 sözlük ──
    ("P8a TR ara hâl yok", TR, '"sk.train.p07.okunuyor" = "EMİR DEFTERİ OKUNUYOR…";\n', ""),
    ("P8b EN ≠ kod", EN, '"sk.train.p07.kilitle" = "LOCK & SELL";', '"sk.train.p07.kilitle" = "LOCK";'),
    ("P8c sayı çoğulsuz", KAL, 'AppLocale.plural("sk.train.p07.tahminGir", String(g.sira.count), g.sira.count)',
     'String(format: AppLocale.t("sk.train.p07.kilitle", value: "LOCK & SELL"), String(g.sira.count))'),
    # ── D saf + DTO ──
    ("D3 ilk basma uçta", PAR, "        let orta = merdiven.count / 2\n", "        let orta = 0\n"),
    ("D4 hane eşiği", PAR, "g < 0.01 ? 3 : g < 0.1 ? 2 : g < 1 ? 1 : 0", "g < 0.01 ? 3 : g < 0.1 ? 2 : 1"),
    ("D5 gövdeye fazla parite", PAR, "        for s in sira {\n            guard let t = tahminler[s], merdiven.contains(t) else { return nil }",
     "        for (s, _) in tahminler {\n            guard let t = tahminler[s], merdiven.contains(t) else { return nil }"),
    ("D6 çift sembol kabul", MOD, "guard !sira.isEmpty, Set(sira).count == sira.count, !basamaklar.isEmpty", "guard !sira.isEmpty, !basamaklar.isEmpty"),
    ("D7 sıra sözlük sırası", MOD, "            sira.append(y)\n", "            sira.append(y)\n            sira.sort()\n"),
    # ── d3 (pencere 2 bulguları) ──
    ("W1a dar merdivende hepsi", PAR, "ForEach(secili.map { o.etiketler[$0] }, id: \\.yuzde) { e in", "ForEach(o.etiketler, id: \\.yuzde) { e in"),
    ("W1b eşik ters", PAR, "        guard genislik < esik, adet > 2 else { return Array(0..<adet) }", "        guard genislik > esik, adet > 2 else { return Array(0..<adet) }"),
    ("W1c uçlar yerine ilk iki", PAR, "        return [0, adet - 1]\n", "        return [0, 1]\n"),
    ("W1d iz hep üç etiket", "CryptoHighway/SK/Train/SKP07Karnesi.swift",
     "let secili = SKP07Saf.eksenEtiketSecimi(adet: olcek.count, genislik: w, esik: SKDefterMerdiveni.uclarEsigi)",
     "let secili = Array(olcek.indices)"),
    ("W1e iz rolü etiket", "CryptoHighway/SK/Train/SKP07Karnesi.swift", "Text(verbatim: o.metin).rdlYazi(.satir)", "Text(verbatim: o.metin).rdlYazi(.etiket)"),
    ("N1a başlık ara hâlde de", PAR, "            VStack(spacing: normalizeHeight(6)) {\n                switch evre {\n",
     "            VStack(spacing: normalizeHeight(6)) {\n                Text(verbatim: AppLocale.t(\"sk.train.p07.sayac\", value: \"SELLING INTO THE BOOK IN\"))\n                switch evre {\n"),
    ("W2a kart saydam", PAR, "            .background(Color.rdlZemin, in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))\n        }\n",
     "        }\n"),
    # ── d2 (pencere 1 bulguları) ──
    ("B1a kilit sayacı yok", KAL, "            if let a = kilitAniMs {\n                SKP07SayacOrtusu(hedefMs: SKP07Saf.yerelHedefMs(kilitAniMs: a, kilitSn: k.kilitSn))\n            } else if",
     "            if false {\n                EmptyView()\n            } else if"),
    ("B1b 409 defteri siler", KAL, "                if hata == .pencereKapali { return }\n", ""),
    ("B1c önizleme kilitte sürer", KAL, "etkin: tahminAsamasi && gorunur && onde && kilitAniMs == nil)) {", "etkin: tahminAsamasi && gorunur && onde)) {"),
    ("B1d kilit anı cihaz saati", KAL, "kilitAniMs = SKTrainZaman.simdi(Date()).timeIntervalSince1970 * 1_000", "kilitAniMs = Date().timeIntervalSince1970 * 1_000"),
    ("B1e yerel hedef saniye", PAR, "        kilitAniMs + kilitSn * 1_000\n", "        kilitAniMs + kilitSn\n"),
    ("B2a eksen işaretli", PAR, "Text(verbatim: SKP07Sunum.eksenEtiketi(e.yuzde, son: e.yuzde == o.etiketler.last?.yuzde, dil: AppLocale.paraDili))",
     "Text(verbatim: SKSayi.yuzde(e.yuzde, dil: AppLocale.paraDili, hane: SKP07Saf.tahminHanesi(e.yuzde)))"),
    ("B2b EN % her etikette", PAR, "        return son ? kisa : String(kisa.dropLast())", "        return kisa"),
    ("B2c TR EN biçimi", PAR, "        guard dil == .en else { return tam }\n", ""),
    ("B4a rozet kalıbı okumaz", "CryptoHighway/SK/Train/SKDersOynatici.swift", "SKCanliRozeti(durum: kalipCanli ?? d,", "SKCanliRozeti(durum: d,"),
    ("B4b defter yokken canlı", PAR, "        !sira.isEmpty && sira.allSatisfy { defterVar.contains($0) }", "        !sira.isEmpty"),
    ("B4c kalıp bildirmez", KAL, "        .preference(key: SKKalipCanliDurumu.self, value: rozetDurumu)\n", ""),
    # KARAR 97 Ek 1 · X252
    ("X252g donmuş defter CANLI", KAL, "defterDurumu == .canli && onizleme != nil ? .sonIslem : defterDurumu", "defterDurumu"),
    ("X252h defter yokken eski hâl", KAL, "              let g = SKTrainLikiditeGorunurDurumu(t.gorunurDurum) else { return nil }\n",
     "              let g = SKTrainLikiditeGorunurDurumu(t.gorunurDurum) else { return defterDurumu }\n"),
    ("X252i yeni turda eski hâl", KAL, "            onizleme = nil\n            defterDurumu = nil  // X252", "            onizleme = nil\n            // X252"),
    # ── bağlama (S-P07 · D2: sunucu yerleşimi) ──
    ("P2a çizgi istemcide yerleşir (log)", PAR, "let b = SKP07Saf.yer(x: n.x, y: n.y, genislik: w, yukseklik: h)",
     "let b = SKP07Saf.yer(x: log10(n.x + 1), y: n.y, genislik: w, yukseklik: h)"),
    ("P2b hacim çarpılır", PAR, "SKSanalDolar.kisa($0.hacimUsd, dil: dil)", "SKSanalDolar.kisa($0.hacimUsd * 1_000, dil: dil)"),
    ("P2c kesik çizgi istemcide", PAR, "let yT = SKP07Saf.yer(x: 0, y: o.tutarY, genislik: w, yukseklik: h).y",
     "let yT = SKP07Saf.yer(x: 0, y: 10_000 / o.yMaxUsd, genislik: w, yukseklik: h).y"),
    ("P2d tahmin çizgisi istemci ölçeği", PAR, "if let t = tahmin, let tx = SKP07Saf.basamakX(t, basamaklar) {",
     "if let t = tahmin, let tx = Optional(t / 10) {"),
    ("P3a dokunuş merdiven dışı", PAR, "if merdiven.contains(b) { sec(b) }", "sec(b)"),
    ("P6h önizleme ucu yok", KAL, "        try await SKTrainServisi.ortak.likiditeOnizleme(seferId: seferId)\n",
     "        throw URLError(.notConnectedToInternet)\n"),
    ("D1 y ekseni ters", PAR, "return (k(x) * w, h - k(y) * max(0, h - 4))", "return (k(x) * w, k(y) * max(0, h - 4))"),
    ("D2 en yakın son eşit", PAR, "where abs(b.x - oran) < abs(enIyi.x - oran)", "where abs(b.x - oran) <= abs(enIyi.x - oran)"),
    ("D8 basamak x en yakın", PAR, "basamaklar.first { $0.yuzde == yuzde }?.x", "basamaklar.first { $0.yuzde >= yuzde }?.x"),
    ("D9 yapışma yok", PAR, "func k(_ v: Double) -> Double { v.isFinite ? min(1, max(0, v)) : 0 }", "func k(_ v: Double) -> Double { v.isFinite ? v : 0 }"),
    ("D10 tutarY uydurulur", MOD, "        let tutarY: Double\n", "        let tutarY: Double = 0.5\n"),
    ("D11 defter yokken hacim zorunlu", MOD, "        let hacim: Hacim?\n    }\n    let kalip: String", "        let hacim: Hacim\n    }\n    let kalip: String"),
]


def kos(td: Path) -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True,
                          env={**os.environ, "SK_TRAIN_KOK": str(td)}).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        for rel in EKLER:
            (td / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / rel, td / rel)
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
