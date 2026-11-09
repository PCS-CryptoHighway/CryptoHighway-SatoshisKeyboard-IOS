#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — I-P09b (P09 tur karnesi + okuma sonuçları + kart satırı) nöbeti gerçekten görüyor mu

Her mutant bir kuralı bozar (satır kaynağı · dal · boş hâl · biçim · rol · aritmetik · kablo · sözlük); `sk_p09_karne_guard`
onunla ölmek zorundadır (çıkış 1). Kaynak ağacın GEÇİCİ kopyası (`sk_train_mutasyon.kopya`) bozulur, nöbet
`SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ. (Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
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
NOBET = KOK / "tools/numbers/sk_p09_karne_guard.py"
K9 = "CryptoHighway/SK/Train/SKP09Karnesi.swift"
KK = "CryptoHighway/SK/Train/SKKalipKarnesi.swift"
KART = "CryptoHighway/SK/Train/SKDersKarti.swift"
KA = "CryptoHighway/SK/Train/SKKarne.swift"
OY = "CryptoHighway/SK/Train/SKDersOynatici.swift"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"

SERI = '            rozet = Hucre(metin: soz.t("sk.train.etiket.seri", "Daily Streak"), rol: .kazanc)\n            aciklama = seriSatiri(gold: gold, soz: soz)'
OKUMA_DALI = (
    "        if let o = kart.okuma {\n"
    '            return AppLocale.plural("sk.train.kart.okuma", SKSayi.sayi(Double(o.sayi), hane: 0, dil: AppLocale.paraDili),\n'
    "                                    SKSayi.sayi(Double(o.pencereSaat), hane: 0, dil: AppLocale.paraDili), o.sayi)\n"
    "        }\n"
)

MUTANTLAR = [
    # ── satır kaynağı / takas ──
    ("M1 okunan ↔ puanlanan", K9, 'deger: n(sayi(t["okunan"])), rol: .metin),', 'deger: n(sayi(t["puanlanan"])), rol: .metin),'),
    ("M2 isabet trend ↔ yatay", K9, 'let tr = nesne(isabet["trend"])', 'let tr = nesne(isabet["yatay"])'),
    ("M3 tur ATR ders ATR'sinden", K9, 'deger: var_ ? sayi(t["atrOrt"])', 'deger: var_ ? sayi(nesne(k["ders"])["atrOrt"])'),
    ("M4 KUTUDA BİTEN trend'den", K9, 'deger: n(sayi(bitis["yatay"])), rol: .metin),', 'deger: n(sayi(bitis["trend"])), rol: .metin),'),
    ("M5 TÜM TURLAR tur karnesinden", K9, 'let tum = nesne(nesne(k["ders"])["tum"])', "let tum = t"),
    ("M6 başlık kapanan ↔ boyu", K9, "SKSayi.sayi(kapanan, hane: 0, dil: dil), SKSayi.sayi(boyu, hane: 0, dil: dil))",
     "SKSayi.sayi(boyu, hane: 0, dil: dil), SKSayi.sayi(kapanan, hane: 0, dil: dil))"),
    ("M7 boş cümle sayısı okunan'dan", K9, "let pMetin = puanlanan.map", 'let pMetin = sayi(d["okunan"]).map'),
    # ── dal / boş hâl ──
    ("M8 okuma yokken sayılar 0", K9, 'func n(_ x: Double?) -> String { var_ ? x.map { SKSayi.sayi($0, hane: 0, dil: dil) } ?? "—" : "—" }',
     'func n(_ x: Double?) -> String { x.map { SKSayi.sayi($0, hane: 0, dil: dil) } ?? "—" }'),
    ("M9 oran paydası 0'da 0 / 0", K9, 'guard var_, let a, let b, b > 0 else { return "—" }', 'guard var_, let a, let b else { return "—" }'),
    ("M10 hazır değilken kare 5 sayıları", K9, "func n(_ x: Double?) -> String { hazir ? x.map", "func n(_ x: Double?) -> String { true ? x.map"),
    ("M11 hazırda boş cümle de", K9, "bos: hazir ? nil : String(format:", "bos: false ? nil : String(format:"),
    ("M12 SERI'de «kapanır» satırı", K9, SERI, SERI.replace("aciklama = seriSatiri(gold: gold, soz: soz)", 'aciklama = soz.t("sk.train.p09.turKapanir", "x")')),
    ("M13 VOID rozeti OPEN", K9, 'rozet = Hucre(metin: soz.t("sk.train.p09.durum.void", "VOID · NO DATA"), rol: .vurgu)',
     'rozet = Hucre(metin: soz.t("sk.train.p09.acik", "OPEN"), rol: .vurgu)'),
    ("M14 okuma yokken rozet ACIK", K9, 'switch var_ ? metin(t["rozet"]) : nil {', 'switch metin(t["rozet"]) {'),
    # (hazır ⇒ ≥ 3 puanlanan: çoğul sayısını sabitlemek eşdeğer mutanttır; başlık dalı bozulur.)
    ("M15 kare 5 hazırken de READ RESULTS", K9, "baslik: hazir && puanlanan != nil", "baslik: false && puanlanan != nil"),
    # ── biçim / rol ──
    ("M16 kutu yüksekliği 2 hane", K9, 'sayi(z["yukseklikAtr"]).map { SKSayi.sayi($0, hane: 1, dil: dil) }',
     'sayi(z["yukseklikAtr"]).map { SKSayi.sayi($0, hane: 2, dil: dil) }'),
    ("M17 süren okuma # soluk", K9, 'rol: st == "run" ? .veri : .soluk)', "rol: .soluk)"),
    # P09 kapanış AÇIK-2: renk doğruluktan; sonucun ADI st'den — ad takası yakalanmalı.
    ("M18 TREND sonucu RANGE adıyla", K9, 'case "trend": metin = soz.t("sk.train.p09.durum.trend", "TREND")', 'case "trend": metin = soz.t("sk.train.p09.durum.range", "RANGE")'),
    ("M19 puansız okuma yanlış sayılır", K9, 'case .mantik(false)?: return Hucre(metin: soz.t("sk.train.p09.yanlis", "WRONG"), rol: .zarar)\n        default: return Hucre(metin: "—", rol: .soluk)',
     'case .mantik(false)?: return Hucre(metin: soz.t("sk.train.p09.yanlis", "WRONG"), rol: .zarar)\n        default: return Hucre(metin: soz.t("sk.train.p09.yanlis", "WRONG"), rol: .zarar)'),
    ("M20 ATR ort. dolarsız", K9, 'deger: var_ ? sayi(t["atrOrt"]).map { SKSayi.fiyat($0, dil: dil, hane: 2) }',
     'deger: var_ ? sayi(t["atrOrt"]).map { SKSayi.sayi($0, hane: 2, dil: dil) }'),
    ("M21 oran ayracı boşluksuz", K9, 'return SKSayi.sayi(a, hane: 0, dil: dil) + " / " + SKSayi.sayi(b, hane: 0, dil: dil)',
     'return SKSayi.sayi(a, hane: 0, dil: dil) + "/" + SKSayi.sayi(b, hane: 0, dil: dil)'),
    ("M22 istemci oranı hesaplar (KARAR 61)", K9, 'dogru = Hucre(metin: SKSayi.sayi(a, hane: 0, dil: dil) + " / "',
     'dogru = Hucre(metin: SKSayi.sayi(a / b, hane: 0, dil: dil) + " / "'),
    ("M23 istemci sayar (KARAR 61)", K9, 'Satir(etiket: soz.t("sk.train.p09.okunan", "READ"), deger: n(sayi(t["okunan"])), rol: .metin),',
     'Satir(etiket: soz.t("sk.train.p09.okunan", "READ"), deger: n(Double(okumalar.count)), rol: .metin),'),
    ("M24 saf blok AppLocale okur", K9, '        let dil = soz.dil\n        let t = nesne(k["tur"])', '        let dil = AppLocale.paraDili\n        let t = nesne(k["tur"])'),
    ("M25 ham ✓ glifi", K9, 'case .mantik(true)?: return Hucre(metin: soz.t("sk.train.p09.dogru", "RIGHT"), rol: .kazanc)',
     'case .mantik(true)?: return Hucre(metin: "✓", rol: .kazanc)'),
    ("M26 rozet büyümez", K9, "SKRozet(metin: t.rozet.metin.buyukHarf(.dil)", "SKRozet(metin: t.rozet.metin"),
    # ── kablo ──
    ("M27 SKKalipKarnesi P09 vakası yok", KK, 'case "P09": SKP09Karnesi(karne: karne, gold: odulGold)\n', ""),
    ("M28 varMi P09 yok", KK, '"P08", "P09"', '"P08"'),
    ("M29 kart okuma dalı yok (mum satırı)", KART, OKUMA_DALI, ""),
    ("M30 kart çoğulu pencere saatinde", KART, "SKSayi.sayi(Double(o.pencereSaat), hane: 0, dil: AppLocale.paraDili), o.sayi)",
     "SKSayi.sayi(Double(o.pencereSaat), hane: 0, dil: AppLocale.paraDili), o.pencereSaat)"),
    ("M31 kart okuma yerine mum anahtarı", KART, 'return AppLocale.plural("sk.train.kart.okuma",', 'return AppLocale.plural("sk.train.kart.sure",'),
    # ── onaylı iki dal (SKKarne · SKDersOynatici) + öteki derslerin yolu donuk ──
    ("M36 rejimde ücret/net çizilir", KA, "if !rejim {\n                        SKTurSonucu", "if true {\n                        SKTurSonucu"),
    ("M37 rejimde CAMPAIGN · NET çizilir", KA, "        if !rejim {\n            SKKarneSatiri(etiket: seferEtiketi",
     "        if true {\n            SKKarneSatiri(etiket: seferEtiketi"),
    ("M38 öteki derste ücret/net gizlenir", KA, "if !rejim {\n                        SKTurSonucu", "if rejim {\n                        SKTurSonucu"),
    ("M39 öteki derste gold çipi düşer", KA, "            if let gold = sefer.odul?.gold {\n                HStack {",
     "            if let gold = sefer.odul?.gold, false {\n                HStack {"),
    # I-P10b: koşulun ardından P10 ikili dalı gelir; mutant yalnız P09 dalını söker.
    ("M40 rejimde sefer sürerken karne yok", OY, " || (ders.kart.kalip == .rejim && SKP09KarneSunum.okumaVar(sefer.araKarne))\n", "\n"),
    ("M41 öteki derste de araKarne ile", OY, "(ders.kart.kalip == .rejim && SKP09KarneSunum.okumaVar(sefer.araKarne))", "(SKP09KarneSunum.okumaVar(sefer.araKarne))"),
    ("M42 rejimde tuş START A NEW CAMPAIGN", OY, 'AppLocale.t("sk.train.p09.yenidenOku", value: "READ THE MARKET AGAIN")',
     'AppLocale.t("sk.train.eylem.yeniSefer", value: "START A NEW CAMPAIGN")'),
    ("M43 öteki derste tuş PİYASAYI YENİDEN OKU", OY, ': AppLocale.t("sk.train.eylem.yeniSefer", value: "START A NEW CAMPAIGN"),',
     ': AppLocale.t("sk.train.p09.yenidenOku", value: "READ THE MARKET AGAIN"),'),
    # ── d1 (DENETIM-INIS-IP09b) ──
    ("M45 Z1 okuma yokken boş karne (araKarne yeter)", K9, "        return n > 0\n", "        return n >= 0\n"),
    ("M46 Z1 okuma kapısı yok sayılır", OY, "SKP09KarneSunum.okumaVar(sefer.araKarne))", "sefer.araKarne != nil)"),
    ("M47 Z2 gold yokken «Gold» satırı", K9, "        guard gold != nil else { return nil }\n", ""),
    ("M48 Z2 katalogda yokken anahtar adı basılır", K9, "        return katalogdan(soz, seriSatiriAnahtari)\n", "        return soz.t(seriSatiriAnahtari, \"\")\n"),
    ("M49 Z2 SERI satırı hiç yok", K9, "aciklama = seriSatiri(gold: gold, soz: soz)", "aciklama = nil"),
    ("M50 Z4 gold çipi Round close'da yok", K9, '                    if t.rozet.rol == .kazanc, let gold {\n                        SKParaCipi(deger: "+\\(gold)", birim: .gold)\n                    }\n', ""),
    ("M51 Z4 kalıp karnesine gold geçmez", KA, "odulGold: sefer.odul?.gold,", "odulGold: nil,"),
    ("M52 Z5 satır VoiceOver'da parça parça", K9, "        .accessibilityElement(children: .combine)\n", ""),
    ("M53 Z5 boş başlık hücresi okunur", K9, "                    .accessibilityHidden(h.metin.isEmpty)\n", ""),
    ("M54 Z9 rejimde VIRTUAL $ rozeti", KA, "rozet: rejim ? nil : SKRozet(", "rozet: false ? nil : SKRozet("),
    # Onay 212 aynasıyla anahtarlar Server'da doğdu (29f958f2): «bekleyen» senaryosu yerine ayna satırının düşmesi.
    ("M55 ayna satırı TR'de düşer (A4)", TR, '"sk.train.p09.seriSatiri" = "Gold · Günlük Görevler ve sezona yazıldı.";\n', ""),
    ("M44 uygulama çoğulu AppLocale.plural'a bağlı değil", K9, "cogul: { AppLocale.plural($0, $1, $2) })", "cogul: { _, m, _ in m })"),
    # ── I-P09c süresi dolan tur ──
    ("M56 SURESI_DOLDU rozeti tanınmaz", K9, '        case "SURESI_DOLDU":', '        case "SURESI_DOLDU_X":'),
    ("M57 tanınmayan rozette «kapanır» yalanı", K9, "aciklama = var_ ? nil : soz.t(", "aciklama = true ? soz.t("),
    ("M58 katalogda yoksa anahtar adı basılır", K9, "return m.isEmpty || m == anahtar ? nil : m", "return m.isEmpty ? nil : m"),
    ("M59 süre satırında p1 ↔ p2", K9, "return String(format: sablon, p1, p2)", "return String(format: sablon, p2, p1)"),
    ("M60 süre satırı sunucu verisi yerine çıplak şablon", K9, 'aciklama = sureSatiri(nesne(t["sureSatiri"]), soz: soz)', "aciklama = katalogdan(soz, sureKapandiAnahtari)"),
    # ── P09 kapanış AÇIK-1 · AÇIK-2 ──
    ("M61 rejimde defter çizilir", OY, "if ders.kart.kalip.paraliMi || ders.kart.kalip == .itki || ders.kart.kalip == .kabulRet {\n            SKDefter(", "if true {\n            SKDefter("),
    ("M62 rejim paralı sayılır", "CryptoHighway/SK/Train/SKTrainModelleri.swift", "case .tpSlTur, .sinyalSeferi, .cagri, .bolge, .zamanaYayma, .likidite, .tasfiye: return true\n        case .rejim, .bilinmeyen: return false",
     "case .tpSlTur, .sinyalSeferi, .cagri, .bolge, .zamanaYayma, .likidite, .tasfiye, .rejim: return true\n        case .bilinmeyen: return false"),
    ("M63 TREND adı hep yeşil (eski kural)", K9, "return Hucre(metin: metin, rol: sonucRolu(st, dogru))", 'return Hucre(metin: metin, rol: st == "trend" ? .kazanc : sonucRolu(st, dogru))'),
    ("M64 yanlış okuma soluk", K9, "case .mantik(false)?: return .zarar\n        default: return st", "case .mantik(false)?: return .soluk\n        default: return st"),
    ("M65 «0 / n» yeşil", K9, "guard let dogru, dogru > 0 else { return .metin }", "guard let dogru else { return .metin }"),
    # K12 Z6: tam yarım aşağı yuvarlanır (asıl fikstürde yarım yok; yalnız yarım kopyası yakalar).
    ("M66 kutu yüksekliği tam yarımı aşağı yuvarlar", "CryptoHighway/SK/Cekirdek/SKSayi.swift",
     "let yukari = (r - 0.5) + artik >= 0", "let yukari = (r - 0.5) + artik > 0"),
    # ── sözlük ──
    ("M32 TR anahtar yok", TR, '"sk.train.p09.kutudaBiten" = "KUTUDA BİTEN";\n', ""),
    ("M33 EN «call» geri döner (KARAR 57)", EN, '"sk.train.p09.okunan" = "READ";', '"sk.train.p09.okunan" = "CALLED";'),
    ("M34 TR «PUANSIZ» rolü (KARAR 57)", TR, '"sk.train.p09.durum.mixed" = "KARARSIZ";', '"sk.train.p09.durum.mixed" = "PUANSIZ";'),
    ("M35 iOS'ta doğan anahtar (A4)", K9, 'soz.t("sk.train.p09.tumTurlarSatir",', 'soz.t("sk.train.p09.tumTurlarOzeti",'),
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
