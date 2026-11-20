#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — I-P10b (P10 korelasyon tablosu + tahmin defteri + tur karnesi + NEXT ROUND) nöbeti gerçekten görüyor mu

Her mutant bir kuralı bozar (satır kaynağı · sıra · dal · boş hâl · biçim · rol · aritmetik · kablo · ödül · sözlük);
`sk_p10_karne_guard` onunla ölmek zorundadır (çıkış 1). Kaynak ağacın GEÇİCİ kopyası (`sk_train_mutasyon.kopya`) bozulur,
nöbet `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ. (Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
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
NOBET = KOK / "tools/numbers/sk_p10_karne_guard.py"
K10 = "CryptoHighway/SK/Train/SKP10Karnesi.swift"
KK = "CryptoHighway/SK/Train/SKKalipKarnesi.swift"
KA = "CryptoHighway/SK/Train/SKKarne.swift"
OY = "CryptoHighway/SK/Train/SKDersOynatici.swift"
MK = "CryptoHighway/SK/Train/SKTrainModelleri.swift"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"

MUTANTLAR = [
    # ── tablo ──
    ("M1 tablo sırası ters değil (en eski üstte)", K10, "let tablo = Array(satirlar.suffix(enCokSatir).reversed())", "let tablo = Array(satirlar.suffix(enCokSatir))"),
    ("M2 tablo en eski 6", K10, "let tablo = Array(satirlar.suffix(enCokSatir).reversed())", "let tablo = Array(satirlar.prefix(enCokSatir).reversed())"),
    ("M3 tablo sınırsız", K10, "static let enCokSatir = 6", "static let enCokSatir = 60"),
    ("M4 ORT veri rolünü yitirir", K10, 's == "ort" ? .veri : .metin) { r($0, dil) }', ".metin) { r($0, dil) }"),
    ("M5 sütun sırası 30 ↔ 15", K10, 'static let sutunlar = ["r15", "r30", "r90", "r120", "ort"]', 'static let sutunlar = ["r30", "r15", "r90", "r120", "ort"]'),
    ("M6 r işaretsiz", K10, "SKSayi.sayi($0, hane: 2...2, dil: dil, isaretli: true)", "SKSayi.sayi($0, hane: 2...2, dil: dil)"),
    ("M7 r tek hane", K10, "SKSayi.sayi($0, hane: 2...2, dil: dil, isaretli: true)", "SKSayi.sayi($0, hane: 1...1, dil: dil, isaretli: true)"),
    ("M8 boş tablo satırı yok", K10, 'tabloBos: tablo.isEmpty ? soz.t("sk.train.p10.tablo.bos", "Empty until your first locked guess.") : nil,', "tabloBos: nil,"),
    # ── defter ──
    ("M9 defter en eski üstte", K10, "$0.kilit != $1.kilit ? $0.kilit > $1.kilit : $0.n > $1.n", "$0.kilit != $1.kilit ? $0.kilit < $1.kilit : $0.n < $1.n"),
    ("M10 defter sınırsız", K10, ".prefix(enCokSatir).compactMap { x in", ".prefix(60).compactMap { x in"),
    ("M11 ıska kazanç rengi", K10, 'soz.t("sk.train.p10.iska", "MISS"), rol: .zarar)', 'soz.t("sk.train.p10.iska", "MISS"), rol: .kazanc)'),
    ("M12 HIT ↔ MISS", K10, 'case .mantik(true)?: return Hucre(metin: soz.t("sk.train.p10.isabet", "HIT"), rol: .kazanc)',
     'case .mantik(true)?: return Hucre(metin: soz.t("sk.train.p10.iska", "MISS"), rol: .kazanc)'),
    ("M13 VOID satırı tahmini basar", K10, 'return DefterSatiri(saat: saat, cift: cift(a, b), deger: bos,',
     'return DefterSatiri(saat: saat, cift: cift(a, b), deger: Hucre(metin: r(sayi(x.z["tahmin"]), dil), rol: .soluk),'),
    ("M14 VOID dipnotu yok", K10, "let voidVar = defter.contains { $0.void }", "let voidVar = false"),
    ("M15 tahmin → ölçüm takası", K10, 'let deger = r(sayi(x.z["tahmin"]), dil) + " → " + r(sayi(olcum["ort"]), dil)',
     'let deger = r(sayi(olcum["ort"]), dil) + " → " + r(sayi(x.z["tahmin"]), dil)'),
    ("M16 kilit saati UTC sabit (cihaz saati değil)", K10, "let saat = saatMetni(x.kilit, tz, dil: dil, simdi: simdi)", "let saat = saatMetni(x.kilit + 3_600_000, tz, dil: dil, simdi: simdi)"),
    ("M17 çift ayracı", K10, 'static func cift(_ a: String, _ b: String) -> String { a + " · " + b }', 'static func cift(_ a: String, _ b: String) -> String { a + "/" + b }'),
    ("M18 rozet boyu yerine tahmin sayısı", K10, 'let boyu = sayi(t["boyu"])\n        let turRozeti', 'let boyu = sayi(d["tahminSayisi"])\n        let turRozeti'),
    ("M19 isabet oranı yuvarlanmaz", K10, "SKSayi.yuzdeIsaretsiz(o * 100, dil: dil, hane: 0)", "SKSayi.yuzdeIsaretsiz(o * 100, dil: dil, hane: 2)"),
    ("M20 isabet oranı istemcide sayılır (KARAR 61)", K10, 'let oran = sayi(d["isabetOrani"])', 'let oran = Double(defter.filter { $0.sonuc.rol == .kazanc }.count) / 5'),
    ("M21 ortalama fark ders yerine tur", K10, 'ortFark: hucre(sayi(d["ortFark"]), .metin) { ondalik($0, dil) },',
     'ortFark: hucre(sayi(t["ortFark"]), .metin) { ondalik($0, dil) },'),
    # ── kare 5 ──
    ("M22 bitmeden sayılar görünür", K10, "guard bitti, let x = sayi(t[ad]) else", "guard let x = sayi(t[ad]) else"),
    ("M23 eşitlik kazanır", K10, "case (true, .mantik(false)?): kazandi = Hucre(metin: soz.t(\"sk.train.p10.karne.hayir\", \"NO · not above the lazy pick\"), rol: .zarar)",
     "case (true, .mantik(false)?): kazandi = Hucre(metin: soz.t(\"sk.train.p10.karne.evet\", \"YES · beat the lazy pick\"), rol: .kazanc)"),
    ("M24 HAYIR soluk", K10, '"NO · not above the lazy pick"), rol: .zarar)', '"NO · not above the lazy pick"), rol: .soluk)'),
    ("M25 isabet 0 yeşil", K10, "isabet: say(\"isabet\", (isabet ?? 0) > 0 ? .kazanc : .metin),", "isabet: say(\"isabet\", .kazanc),"),
    ("M26 tembel ↔ isabet", K10, 'tembel: say("tembel", .vurgu),', 'tembel: say("isabet", .vurgu),'),
    ("M27 kısa uzaklık yerine fark", K10, 'kisaUzaklik: bitti ? hucre(sayi(t["kisaUzaklik"]),', 'kisaUzaklik: bitti ? hucre(sayi(t["ortFark"]),'),
    ("M28 boş hâl sayısı boyu yerine ölçülen", K10, 'let n = boyu.map { tam($0, dil) } ?? "—"', 'let n = olculen.map { tam($0, dil) } ?? "—"'),
    ("M29 boş hâl hiç yok", K10, "        } else if bitti {\n            satir = nil", "        } else if true {\n            satir = nil"),
    ("M30 süre rozeti tanınmaz", K10, 'let sure = metin(t["rozet"]) == "SURESI_DOLDU"', 'let sure = metin(t["rozet"]) == "SURESI_DOLDU_X"'),
    ("M31 süre satırında p1 ↔ p2", K10, "return String(format: sablon, p1, p2)", "return String(format: sablon, p2, p1)"),
    ("M32 katalogda yoksa anahtar adı basılır", K10, "return m.isEmpty || m == anahtar ? nil : m", "return m.isEmpty ? nil : m"),
    ("M33 bitiş ölçütü boyu-1", K10, "if let olculen, let boyu, boyu > 0 { bitti = olculen >= boyu } else { bitti = false }",
     "if let olculen, let boyu, boyu > 0 { bitti = olculen >= boyu - 1 } else { bitti = false }"),
    ("M34 tahminVar boş diziyi sayar", K10, "return !a.isEmpty", "return true"),
    # ── kablo ──
    ("M35 P10 karnesi bağlı değil", KK, '        case "P10": SKP10Karnesi(karne: karne, gold: odulGold, seferAcik: seferAcik)\n', ""),
    ("M36 varMi P10'suz", KK, '"P09", "P10", ', '"P09", '),
    ("M37 P10 paralı karne ($0.00)", KA, "private var rejim: Bool { ders?.kart.kalip == .rejim || ders?.kart.kalip == .ikili || ders?.kart.kalip == .itki ||", "private var rejim: Bool { ders?.kart.kalip == .rejim || ders?.kart.kalip == .itki ||"),
    ("M38 P10 sefer sürerken karne yok", OY, "            || (ders.kart.kalip == .ikili && SKP10KarneSunum.tahminVar(sefer.araKarne)) {", "            || false {"),
    ("M39 NEXT ROUND yerine START A NEW CAMPAIGN", OY, '                                    : ders.kart.kalip == .ikili\n                                    ? AppLocale.t("sk.train.p10.sonrakiTur", value: "NEXT ROUND")\n', ""),
    ("M40 P10 paralı sayılır (defter kartı)", MK, "        case .ikili: return false", "        case .ikili: return true"),
    ("M41 ödül kazandi'ye bağlanır (KARAR 148)", K10, "            if let gold {\n                HStack {", "            if let gold, k.kazandi?.rol == .kazanc {\n                HStack {"),
    ("M42 tablo ızgarasız (sabit sütun geri)", K10, "SKDefterIzgarasi(basliklar: [AppLocale.t(\"sk.train.p10.tablo.cift\"", "SKEskiTablo(basliklar: [AppLocale.t(\"sk.train.p10.tablo.cift\""),
    ("M43 saf blokta AppLocale", K10, "static let enCokSatir = 6", "static let enCokSatir = 6\n    static var dilX: String { AppLocale.t(\"x\", value: \"\") }"),
    ("M44 gömülü HIT sözü", K10, 'case .mantik(true)?: return Hucre(metin: soz.t("sk.train.p10.isabet", "HIT"), rol: .kazanc)', 'case .mantik(true)?: return Hucre(metin: "HIT", rol: .kazanc)'),
    # ── kart satırı ──
    ("M48 kart tahmin dalı yok", "CryptoHighway/SK/Train/SKDersKarti.swift",
     '        if let t = kart.tahmin {\n            return AppLocale.plural("sk.train.kart.tahmin", SKSayi.sayi(Double(t.sayi), hane: 0, dil: AppLocale.paraDili), t.sayi)\n        }\n', ""),
    ("M49 kart tahmin sayısı sabit", "CryptoHighway/SK/Train/SKDersKarti.swift",
     'SKSayi.sayi(Double(t.sayi), hane: 0, dil: AppLocale.paraDili), t.sayi)', '"5", t.sayi)'),
    ("M50 TR kart tahmin çoğul", "CryptoHighway/Localization/tr.lproj/Localizable.stringsdict",
     "<string>%1$@ TAHMİN · GÜNLÜK KAPANIŞ</string>\n\t\t</dict>", "<string>%1$@ TAHMİNLER · GÜNLÜK KAPANIŞ</string>\n\t\t</dict>"),
    # ── Z1 tek defter ──
    ("M51 sefer sürerken karne defteri (çift «Your guesses»)", K10, "static func defterGorunur(seferAcik: Bool) -> Bool { !seferAcik }",
     "static func defterGorunur(seferAcik: Bool) -> Bool { true }"),
    ("M52 SKKarne sefer durumunu geçirmez", KA, "\n                                   seferAcik: sefer.durum == .acik,", ""),
    # ── K10 (Server cb093f5e `ders.isabet`): HIT RATE sayısı · boş değer soluk ──
    ("M53 HIT RATE yalnız yüzde (sayı düşer)", K10, 'return tam(isabetSayisi, dil) + "/" + tam(tahminSayisi, dil) + " · " + yuzde', "return yuzde"),
    ("M54 HIT RATE pay ↔ payda", K10, 'return tam(isabetSayisi, dil) + "/" + tam(tahminSayisi, dil) + " · " + yuzde',
     'return tam(tahminSayisi, dil) + "/" + tam(isabetSayisi, dil) + " · " + yuzde'),
    ("M55 isabet sayısı istemcide orandan türer (KARAR 61)", K10, 'let isabetSayisi = sayi(d["isabet"])',
     'let isabetSayisi = sayi(d["tahminSayisi"]).map { $0 * (oran ?? 0) }'),
    ("M56 HIT RATE sayısı tahmin yerine void paydası", K10, 'let tahminSayisi = sayi(d["tahminSayisi"])', 'let tahminSayisi = sayi(d["void"])'),
    ("M57 boş değer metin rengi", K10, 'static let bos = Hucre(metin: "—", rol: .soluk)', 'static let bos = Hucre(metin: "—", rol: .metin)'),
    ("M58 biten turda sayısız AVERAGE GAP metin rengi", K10, 'ortFark: bitti ? hucre(sayi(t["ortFark"]), .metin) { ondalik($0, dil) } : bos,',
     'ortFark: bitti ? Hucre(metin: ondalik(sayi(t["ortFark"]), dil), rol: .metin) : bos,'),
    ("M59 tablonun sayısız hücresi metin rengi", K10, 'hucre(sayi(z[s]), s == "ort" ? .veri : .metin) { r($0, dil) }',
     'Hucre(metin: r(sayi(z[s]), dil), rol: s == "ort" ? .veri : .metin)'),
    ("M60 eksik sayıda HIT RATE uydurur", K10, "guard let isabetSayisi, let tahminSayisi else { return yuzde }",
     "guard let isabetSayisi, let tahminSayisi else { return \"0/0 · \" + yuzde }"),
    # ── K18 (Server `p10.karne.bos_one/_other`, Onay 221): boş hâl çoğulu ──
    ("M61 karne.bos çoğulsuz okunur", K10, 'satir = soz.cogul("sk.train.p10.karne.bos", n, Int(boyu ?? 0))',
     'satir = String(format: soz.t("sk.train.p10.karne.bos", "%@"), n)'),
    ("M62 çoğul sayısı boyu yerine ölçülen", K10, 'satir = soz.cogul("sk.train.p10.karne.bos", n, Int(boyu ?? 0))',
     'satir = soz.cogul("sk.train.p10.karne.bos", n, Int(olculen ?? 0))'),
    ("M63 uygulama çoğulu AppLocale.plural değil", K10, "cogul: { AppLocale.plural($0, $1, $2) })", "cogul: { a, m, _ in AppLocale.t(a, value: m) })"),
    ("M64 EN one çoğul söz", "CryptoHighway/Localization/en.lproj/Localizable.stringsdict",
     "Rewards come after %1$@ measured guess.<", "Rewards come after %1$@ measured guesses.<"),
    ("M65 TR one ≠ other", "CryptoHighway/Localization/tr.lproj/Localizable.stringsdict",
     "<key>one</key>\n\t\t\t<string>Henüz biten tur yok. Ödül %1$@ ölçülen tahminden sonra gelir.", "<key>one</key>\n\t\t\t<string>Henüz biten tur yok. Ödül %1$@ ölçülen tahminlerden sonra gelir."),
    # ── K24: bugün olmayan kilit gün + saatle ──
    ("M66 defter hep yalnız saat", K10, "guard !takvim.isDate(an, inSameDayAs: simdi) else { return saat }", "return saat"),
    ("M67 bugün de gün yazılır", K10, "guard !takvim.isDate(an, inSameDayAs: simdi) else { return saat }", "guard false else { return saat }"),
    ("M68 TR gün EN ayıyla", K10, 'g.locale = Locale(identifier: dil == .tr ? "tr_TR" : "en_US")', 'g.locale = Locale(identifier: "en_US")'),
    ("M69 bugün cihaz saatinden (uygulama saati değil)", K10, "tz: .current, simdi: SKTrainZaman.simdi(Date()))", "tz: .current, simdi: Date())"),
    ("M70 gün ICU «at» şablonuyla", K10, 'g.setLocalizedDateFormatFromTemplate("dMMM")\n        return g.string(from: an) + " " + saat',
     'g.setLocalizedDateFormatFromTemplate("dMMMHHmm")\n        return g.string(from: an)'),
    # ── K23 (Onay 222): TR boş defter alt satırı ──
    ("M71 TR boş defter eski bayt (başlığı tekrarlar)", TR, '"sk.train.p10.defter.bos" = "Henüz bir tahmin kilitlemedin.";',
     '"sk.train.p10.defter.bos" = "Henüz tahmin yok.";'),
    # ── sözlük ──
    ("M45 TR anahtar yok", TR, '"sk.train.p10.karne.tembel" = "TEMBEL İSABET";\n', ""),
    ("M46 EN ayna Server'dan ayrışır", EN, '"sk.train.p10.karne.kazandi" = "ROUND WON";', '"sk.train.p10.karne.kazandi" = "ROUND WIN";'),
    ("M47 iOS'ta doğan anahtar (A4)", K10, 'soz.t("sk.train.p10.defter.bos",', 'soz.t("sk.train.p10.defter.yok",'),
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
