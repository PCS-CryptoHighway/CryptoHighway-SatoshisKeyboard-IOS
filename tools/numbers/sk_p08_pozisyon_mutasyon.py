#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `sk_p08_pozisyon_guard` gerçekten görüyor mu (P08-PLAN §3 I-P08a)

Her mutant bir kuralı bozar (seçenek · hesap · gövde · OPEN kapısı · ara hâl · ritim · perp grafik · sözlük · rozet ·
saf çekirdek · DTO) ve YALNIZ bu nöbetle ölmek zorundadır. Kaynak ağacın GEÇİCİ kopyası (`sk_train_mutasyon.kopya`
+ probe + fikstür + istek envanteri) bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ. (Nöbet
değildir: kuyruğu `raise SystemExit`.)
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
NOBET = KOK / "tools/numbers/sk_p08_pozisyon_guard.py"
EKLER = ("tools/numbers/sk_p08_pozisyon_probe.swift", "tools/numbers/sk_p08_pozisyon_fikstur.json",
         "tools/numbers/istek_seli_envanter.tsv")
T = "CryptoHighway/SK/Train/"
KAL, PAR, MOD = T + "Kalip/SKKalipTasfiye.swift", T + "SKP08Parcalari.swift", T + "SKTrainModelleri.swift"
SRV, GRF = T + "SKTrainServisi.swift", T + "SKTrainGrafigi.swift"
PYS = "CryptoHighway/SK/Servis/SKPiyasaServisi.swift"
EN, TR = "CryptoHighway/Localization/en.lproj/Localizable.strings", "CryptoHighway/Localization/tr.lproj/Localizable.strings"
ENV = "tools/numbers/istek_seli_envanter.tsv"

MUTANTLAR = [
    # ── T1 seçenek ──
    ("T1a gömülü teminat listesi", PAR, "SKSegmentSecici(ogeler: teminatlar.map", "SKSegmentSecici(ogeler: [50, 100, 250].map"),
    ("T1b varsayılan gömülü", KAL, "l = kaldirac ?? k.kaldiracVarsayilan", "l = kaldirac ?? 25"),
    ("T1c yön listesi gömülü", PAR, "SKSegmentSecici(ogeler: SKTrainTasfiyeYonu.allCases.map",
     "SKSegmentSecici(ogeler: [SKTrainTasfiyeYonu.long].map"),
    ("T1d teminat sabiti okunmaz", KAL, 'let tl = metin("TEMINATLAR").flatMap(SKP08Saf.teminatlar)', 'let tl = Optional([50, 100, 250])'),
    # ── T2 hesap ──
    ("T2a K/Z istemcide", PAR, "let kz = canliVar ? g.kzNetP1x.map(SKTrainPara.dolar) : nil",
     "let kz = canliVar ? g.markFiyat.map { ($0 - g.giris) * g.adet } : nil"),
    ("T2b tasfiye formülü", KAL, "c.append(SKFiyatCizgisi(id: \"train.liq\", fiyat: g.tasfiyeFiyati,",
     "c.append(SKFiyatCizgisi(id: \"train.liq\", fiyat: g.giris * (1 - 1 / Double(g.kaldirac)),"),
    ("T2c bant istemcide", PAR, "Capsule().fill(SKP08Sunum.renk(bant))",
     "Capsule().fill((mesafeAtr ?? 0) < 1 ? Color.rdlZarar : Color.rdlVeri)"),
    ("T2d ücret toplanır", PAR, "SKSanalDolar.metin(-SKTrainPara.dolar(p1x), dil: dil), yuzde(teminatYuzde, dil: dil))",
     "SKSanalDolar.metin(-SKTrainPara.dolar(p1x), dil: dil), yuzde(teminatYuzde + 0, dil: dil))"),
    ("T2e yüzde elle", PAR, "SKSayi.bps(p * 100, dil: dil, hane: 2...2)", "SKSayi.sayi(p, hane: 2, dil: dil) + \"%\""),
    # ── T3 gövde ──
    ("T3a açılış gövdesi anahtarı", PAR, '"teminat": .sayi(Double(teminat))]', '"margin": .sayi(Double(teminat))]'),
    ("T3b kapat gövdesi", PAR, '{ ["islem": .metin("kapat")] }', '{ ["islem": .metin("close")] }'),
    ("T3c kaldıraç gövdesi", PAR, '["islem": .metin("kaldirac"), "kaldirac": .sayi(Double(l))]', '["kaldirac": .sayi(Double(l))]'),
    ("T3d OPEN gövdesiz", KAL, "let h = await baglam.turAc(SKP08Saf.acilisGovdesi(yon: y, kaldirac: l, teminat: m))",
     "let h = await baglam.turAc([:])"),
    # ── T4 kapı ──
    ("T4a OPEN kapısız", PAR, "acik: bekleme == nil && !mesgul,", "acik: !mesgul,"),
    ("T4b sebepsiz", PAR, "sebep: Self.sebep(bekleme),", "sebep: nil,"),
    ("T4c bayat önizleme", KAL, "let o = onizleme.flatMap { SKP08Saf.eslesir($0, yon: y, kaldirac: l, teminat: m) ? $0 : nil }",
     "let o = onizleme"),
    ("T4d RED gönderilir", KAL, "guard !mesgul, SKP08Saf.kaldiracGonderilir(kaldiracOnizleme, hedef: l, simdiki: g.kaldirac) else {",
     "guard !mesgul, l != g.kaldirac else {"),
    # ── T5 ara hâl ──
    ("T5a tasfiyede kilit yok", PAR, "let kilitli = mesgul || ara == .tasfiyeEdiliyor", "let kilitli = mesgul"),
    ("T5b LIQUIDATING yok", PAR, '? AppLocale.t("sk.train.p08.tasfiyeEdiliyor", value: "LIQUIDATING…")',
     '? AppLocale.t("sk.train.p08.kapat", value: "CLOSE POSITION")'),
    ("T5c funding beklemesi yok", PAR, "if ara == .fundingBekliyor {\n                Text(verbatim: AppLocale.t(\"sk.train.p08.fundingKaydi\"",
     "if ara == nil, false {\n                Text(verbatim: AppLocale.t(\"sk.train.p08.fundingKaydi\""),
    ("T5d cihaz saati", PAR, "let simdiMs = SKTrainZaman.simdi(an.date).timeIntervalSince1970 * 1_000",
     "let simdiMs = an.date.timeIntervalSince1970 * 1_000"),
    ("T5e saat başı OFFLINE der", SRV, '        case (409, "MARKET_OFFLINE") where ayrinti(mesaj, "neden") == "SAAT_OTURUYOR": return .saatOturuyor\n', ""),
    ("T5f genel OFFLINE önce", SRV,
     '        case (409, "MARKET_OFFLINE") where ayrinti(mesaj, "neden") == "SAAT_OTURUYOR": return .saatOturuyor\n'
     '        case (409, "MARKET_OFFLINE") where ayrinti(mesaj, "neden") == "FUNDING_BEKLIYOR": return .fundingBekliyor\n'
     '        case (409, "MARKET_OFFLINE"): return .fiyatYok\n',
     '        case (409, "MARKET_OFFLINE"): return .fiyatYok\n'
     '        case (409, "MARKET_OFFLINE") where ayrinti(mesaj, "neden") == "SAAT_OTURUYOR": return .saatOturuyor\n'
     '        case (409, "MARKET_OFFLINE") where ayrinti(mesaj, "neden") == "FUNDING_BEKLIYOR": return .fundingBekliyor\n'),
    ("T5g saat beklemesi süresiz", KAL, "try? await Task.sleep(for: .seconds(SKP08Saf.saatOturmaSn))\n            saatOturuyor = false",
     "try? await Task.sleep(for: .seconds(SKP08Saf.saatOturmaSn))"),
    ("T5h CLOSE meşgul değil", PAR, "renk: .rdlMetin, acik: !kilitli, yukleniyor: mesgul, bas: kapat)", "renk: .rdlMetin, acik: !kilitli, bas: kapat)"),
    ("T5i kaydırıcı OFFLINE açık", PAR, "adim: kaldiracAraligi.adim, acik: !kilitli && canliVar,", "adim: kaldiracAraligi.adim, acik: true,"),
    # ── T6 ritim ──
    ("T6a tazeleme arka planda", KAL, "TazelemeAnahtari(tur: tur.id, etkin: gorunur && onde && baglam.okumaHatasi == nil)",
     "TazelemeAnahtari(tur: tur.id, etkin: true)"),
    ("T6b kaydırıcı sınırsız", KAL, "let bekle = deneme == 0 ? SKP08Saf.kaydiriciOnizlemeSn : max(",
     "let bekle = deneme == 0 ? 0.01 : max("),
    ("T6c ertelemesiz", KAL, "        try? await Task.sleep(for: Self.onizlemeErtelemesi)\n", ""),
    ("T6d öne dönüşte okunmaz", KAL, "            // §3 ders 5: arka plandan dönünce yeniden okunur (K/Z · mesafe · funding).\n            baglam.yenidenSor()\n",
     "            // §3 ders 5: arka plandan dönünce yeniden okunur (K/Z · mesafe · funding).\n"),
    ("T6e envanter satırı yok", ENV, "SK/Train/Kalip/SKKalipTasfiye.swift\t2\t", "SK/Train/Kalip/SKKalipTasfiye.swift\t1\t"),
    ("T6f aynı değer yeniden", KAL, "if let l = kaldiracTaslak, l != sorulan {", "if let l = kaldiracTaslak {"),
    # ── T7 grafik ──
    ("T7a P08 spot grafik", KAL, "kaynak: .perpMark(canli: g?.markFiyat))", "kaynak: .spot)"),
    ("T7b varsayılan perp", GRF, "    var kaynak: Kaynak = .spot\n", "    var kaynak: Kaynak = .perpMark(canli: nil)\n"),
    ("T7c perp spot tiki alır", GRF, "guard !kaynak.perp, gorunur, yukluAnahtar == anahtar,", "guard gorunur, yukluAnahtar == anahtar,"),
    ("T7d perp spot uçtan", GRF, "? try await SKPiyasaServisi.ortak.markKlines(sembol: sembol, aralik: aralik, limit: mumSayisi)",
     "? try await SKPiyasaServisi.ortak.klines(sembol: sembol, aralik: aralik, limit: mumSayisi)"),
    ("T7e perp spot son noktaya", GRF, "if !kaynak.perp { SKGrafikSonNokta.ortak.yaz(sembol, fiyat: fiyat, an: simdi) }",
     "SKGrafikSonNokta.ortak.yaz(sembol, fiyat: fiyat, an: simdi)"),
    ("T7f mark ucu yolu", PYS, 'Endpoint(path: "/market/mark-klines", method: .GET', 'Endpoint(path: "/market/klines", method: .GET'),
    ("T7g LIQ düz", KAL, 'stil: .kesik, baslik: liq))', 'stil: .duz, baslik: liq))'),
    # ── T8 sözlük ──
    ("T8a EN farklı", EN, '"sk.train.p08.kapat" = "CLOSE POSITION";', '"sk.train.p08.kapat" = "CLOSE";'),
    ("T8b TR eksik", TR, '"sk.train.p08.uyari" = "Tasfiyeye bir saatlik aralıktan az kaldı.";\n', ""),
    ("T8c Onay notu yok", TR, "TR Onay 208 BEKLİYOR", "TR onay bekliyor"),
    # ── T9 rozet ──
    ("T9a rozet bildirilmez", KAL, ".preference(key: SKKalipCanliDurumu.self,\n                    value: SKP08Saf.canli(pozisyon: pozisyon, onizleme: onizleme)",
     ".preference(key: SKKalipCanliDurumu.self,\n                    value: Optional<Bool>.none"),
    # ── D saf + DTO ──
    ("D1 gösterge kırpmaz", PAR, "return Swift.max(0.02, Swift.min(1, mesafe / olcek))", "return mesafe / olcek"),
    ("D2 kapı sırası", PAR, "        if saatOturuyor { return .saatOturuyor }\n        if !o.bakiyeYeter { return .yetersiz }\n",
     "        if !o.bakiyeYeter { return .yetersiz }\n        if saatOturuyor { return .saatOturuyor }\n"),
    ("D3 funding anı eşitlikte", PAR, "simdiMs.isFinite, simdiMs >= s { return .fundingBekliyor }", "simdiMs.isFinite, simdiMs > s { return .fundingBekliyor }"),
    ("D4 tasfiye önceliği", PAR, "        if g.tasfiyeBekliyor { return .tasfiyeEdiliyor }\n", ""),
    ("D5 bayat not", PAR, "guard let o, let taslak, o.istenen == taslak else { return nil }", "guard let o, taslak != nil else { return nil }"),
    ("D6 kaldıraç kırpmaz", PAR, "return min + Swift.min(n, (max - min) / adim) * adim", "return Swift.min(max, min + n * adim)"),
    ("D7 yarım canlı", MOD, "markFiyat != nil && sonIslem != nil && mesafe != nil && bant != nil", "markFiyat != nil"),
    ("D8 bozuk satır yutulur", MOD, "            guard let s = SKTrainTasfiyeFundingSatiri(x) else { return nil }\n            satirlar.append(s)",
     "            if let s = SKTrainTasfiyeFundingSatiri(x) { satirlar.append(s) }"),
    ("D9 kesirli kaldıraç", MOD, "func tam(_ a: String) -> Int? { h[a].sayi.flatMap { Int(exactly: $0) } }\n        func mantik(_ a: String) -> Bool? {\n            if case .mantik(let b) = h[a] { return b }\n            return nil\n        }\n        guard case .metin(let y) = h[\"yon\"]",
     "func tam(_ a: String) -> Int? { h[a].sayi.map { Int($0) } }\n        func mantik(_ a: String) -> Bool? {\n            if case .mantik(let b) = h[a] { return b }\n            return nil\n        }\n        guard case .metin(let y) = h[\"yon\"]"),
    ("D10 kalıp denetlenmez", MOD, 'guard case .metin("tasfiye") = h["kalip"], case .metin(let dal) = h["dal"] else { return nil }',
     'guard case .metin(let dal) = h["dal"] else { return nil }'),
    ("D11 RED kısıldıyı ezmez", PAR, "        if o.red { return .reddedildi }\n        if o.kisildi { return .kisildi(o.kaldirac) }\n",
     "        if o.kisildi { return .kisildi(o.kaldirac) }\n        if o.red { return .reddedildi }\n"),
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
