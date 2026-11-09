#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — I-P06b (iki planlı karne) nöbeti gerçekten görüyor mu

Her mutant bir kuralı bozar (satır kaynağı · hane · rol · takas · fark · kablo · sözlük · biçim);
`sk_ikiplan_karne_p06b_guard` onunla ölmek zorundadır (çıkış 1). Kaynak ağacın GEÇİCİ kopyası
(`sk_train_mutasyon.kopya`) bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ.
(Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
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
NOBET = KOK / "tools/numbers/sk_ikiplan_karne_p06b_guard.py"
K6 = "CryptoHighway/SK/Train/SKP06Karnesi.swift"
P6 = "CryptoHighway/SK/Train/SKP06Parcalari.swift"
KK = "CryptoHighway/SK/Train/SKKalipKarnesi.swift"
KA = "CryptoHighway/SK/Train/SKKarne.swift"
SAYI = "CryptoHighway/SK/Cekirdek/SKSayi.swift"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"

MUTANTLAR = [
    # ── satır kaynağı / takas ──
    ("M1 iki sütun takas (now ↔ spread)", K6, "simdi: f(a), parcali: f(b)", "simdi: f(b), parcali: f(a)"),
    ("M2 brüt yerine net okunur", K6, 'pnl(p1x($0["brutP1x"]))', 'pnl(p1x($0["netP1x"]))'),
    ("M3 en kötü ↔ en iyi", K6, 'pnl(sayi($0["enKotu"]))', 'pnl(sayi($0["enIyi"]))'),
    ("M4 RANGE dip–tepe genişliği (planınki değil)", K6, 'duz(sayi($0["genislik"])', 'duz(sayi(s["dipTepeYuzde"])'),
    ("M5 başa baş $ ↔ %", K6, 'sayi(nesne($0["basabas"])["fark"])', 'sayi(nesne($0["basabas"])["yuzde"])'),
    # ── hane ──
    ("M6 ortalama fiyatBasamagi (SOL 3 hane)", K6, '{ duz(sayi($0["ort"]).map { SKSayi.fiyat($0, dil: dil, hane: 2) }) }',
     '{ duz(sayi($0["ort"]).map { SKSayi.fiyat($0, dil: dil) }) }'),
    ("M7 adet hanesi tablosu ETH 6 (ortak SKIkiPlanSaf)", P6, 'case "ETH": return 5', 'case "ETH": return 6'),
    ("M36 karnede yerel adet hanesi kopyası", K6, "    static func yonRolu(", "    static func adetHanesi(_ s: String) -> Int { 6 }\n\n    static func yonRolu("),
    ("M8 kaba eşik yok (hep 2 hane)", K6, "hane: f > 1000 ? 0 : 2", "hane: 2"),
    ("M9 tutar 2 hane", K6, 'sayi(karar["tutar"]).map { SKSayi.fiyat($0, dil: dil, hane: 0) }', 'sayi(karar["tutar"]).map { SKSayi.fiyat($0, dil: dil, hane: 2) }'),
    ("M10 dip–tepe yüzdesi işaretli kalır", K6, '.replacingOccurrences(of: "+", with: "")', ""),
    # ── rol ──
    ("M11 sıfır PnL soluk değil", K6, "        default: return .soluk\n        }\n    }\n\n    /// Pilot `eksi`", "        default: return .veri\n        }\n    }\n\n    /// Pilot `eksi`"),
    ("M12 önde plan rolü hep parçalı", K6, 'static func planRolu(_ p: String?) -> Rol { p == "now" ? .simdi : .parcali }',
     "static func planRolu(_ p: String?) -> Rol { .parcali }"),
    ("M13 eksik PnL metin rolü", K6, 'guard let usd else { return Hucre(metin: "—", rol: .soluk) }', 'guard let usd else { return Hucre(metin: "—", rol: .metin) }'),
    # ── fark / önde ──
    ("M14 fark işaretsiz", K6, "? gapUsd.map { SKSanalDolar.pnl($0, dil: dil) }", "? gapUsd.map { SKSanalDolar.metin($0, dil: dil) }"),
    ("M15 berabere etiketi önde der", K6, 'soz.t("sk.train.ikiplan.ondeBitis", "AHEAD AT THE FINISH") : soz.t("sk.train.ikiplan.bitis", "AT THE FINISH")',
     'soz.t("sk.train.ikiplan.ondeBitis", "AHEAD AT THE FINISH") : soz.t("sk.train.ikiplan.ondeBitis", "AHEAD AT THE FINISH")'),
    ("M16 fark istemcide abs(fark)", K6, "        let gap = farkP1x(k[\"cumle\"])\n",
     "        let gap = sayi(s[\"fark\"]).map { Int(abs($0) * 100) }\n"),
    ("M17 ücret işaretsiz", K6, 'return SKSanalDolar.yon(usd) == 0 ? m : "-" + m', "return m"),
    ("M18 ücret oranı yüzde (×100)", K6, "SKSayi.bps($0 * 10_000, dil: dil)", "SKSayi.bps($0 * 100, dil: dil)"),
    ("M19 seçim yok sayılır", K6, 'let secim = metin(karar["secim"])', "let secim: String? = nil"),
    ("M20 plan yokken boş karne", K6, 'guard case .nesne(let s)? = k["plan"], case .nesne(let planlar)? = s["planlar"] else { return nil }',
     'let s: [String: SKHamJSON] = { if case .nesne(let o)? = k["plan"] { return o }; return [:] }()\n        let planlar: [String: SKHamJSON] = { if case .nesne(let o)? = s["planlar"] { return o }; return [:] }()'),
    ("M35 başlık pilot kaydından (defter değil, S-P06 d1)", K6,
     'if case .nesne(let df)? = k["defterFarki"] { onde = metin(df["onde"]) } else { onde = metin(s["onde"]) }',
     'onde = metin(s["onde"])'),
    # ── kablo ──
    ("M21 P06 karnesi bağlı değil", KK, '        case "P06": SKIkiPlanKarnesi(karne: karne, ucretOrani: ucretOrani, sablonlar: sablonlar)\n', ""),
    # Çapa listenin yalnız P06 çevresi (I-P08b/I-P09b listeyi uzattı; tam liste çapası sessizce kopuyordu).
    ("M22 varMi P06 yok", KK, '"P05", "P06", "P07"', '"P05", "P07"'),
    ("M23 SKKarne FEE geçirmez", KA, 'ucretOrani: ders?.sabitler["FEE"]?.deger.sayi,', "ucretOrani: nil,"),
    ("M24 bicim plan anahtarı ham basar", KA, '            case "now": return AppLocale.t("sk.train.ikiplan.simdi")\n',
     '            case "now": return "now"\n'),
    ("M25 bicim fiyat ondalik okumaz", KA, 'case "fiyat": return SKSayi.fiyat(n, dil: dil, hane: h)', 'case "fiyat": return SKSayi.fiyat(n, dil: dil)'),
    ("M26 not satırı çizilmez", K6, '(karne["not"]?.dizi ?? []).compactMap(SKCumleSatiri.init).compactMap { $0.metin(sablonlar) }', "[String]()"),
    ("M27 alt bölüm ayrı tablo (d3 B1)", K6, "SKIkiPlanTablosu(satirlar: k.ust.map(Self.tabloSatiri), ek: k.alt2.map(Self.tabloSatiri),",
     "SKIkiPlanTablosu(satirlar: k.ust.map(Self.tabloSatiri), ek: []); SKIkiPlanTablosu(satirlar: k.alt2.map(Self.tabloSatiri),"),
    ("M37 LOW–HIGH kotasyon satırı (d3 B2)", K6, "                    .padding(.top, normalizeHeight(4))\n",
     "                    .padding(.top, normalizeHeight(4))\n                SKKotasyonSatiri(etiket: k.dipTepeEtiketi, deger: k.dipTepe, degerRengi: .rdlVeri)\n"),
    ("M38 kare 4 tablosunda PICK (d3 B3)", K6, "ek: k.alt2.map(Self.tabloSatiri),\n", "ek: k.alt2.map(Self.tabloSatiri), secim: .spread,\n"),
    ("M39 tam satır etiketi satır metni (d3 B2)", P6, "if let t = tamSatir {\n                GridRow {\n                    Text(verbatim: t.etiket).rdlYazi(.etiket)",
     "if let t = tamSatir {\n                GridRow {\n                    Text(verbatim: t.etiket).rdlYazi(.satirMetni)"),  # X101: P14 ek tam satırları aynı satırı taşır
    ("M40 çizgi ek boşken de (kare 3 değişir)", P6, "            if !ek.isEmpty {\n                Rectangle()", "            if true {\n                Rectangle()"),
    ("M28 rozet satırı uydurulur (S5)", K6, "                ForEach(Array(notlar.enumerated()), id: \\.offset) { _, m in\n",
     "                Text(verbatim: \"Two Roads\")\n                ForEach(Array(notlar.enumerated()), id: \\.offset) { _, m in\n"),
    ("M29 saf blok AppLocale okur", K6, '        case "now": return soz.t("sk.train.ikiplan.simdi", "ALL NOW")',
     '        case "now": return AppLocale.t("sk.train.ikiplan.simdi", value: "ALL NOW")'),
    # ── çekirdek biçim ──
    ("M30 fiyat(hane:) haneyi yok sayar", SAYI, "        let s = sayi(f, hane: hane, dil: dil)\n        return s.hasPrefix",
     "        let s = fiyatSayisi(f, dil: dil)\n        return s.hasPrefix"),
    # ── sözlük ──
    ("M31 RANGE TR «ARALIK» (KARAR 57)", TR, '"sk.train.ikiplan.genislik" = "GENİŞLİK";', '"sk.train.ikiplan.genislik" = "ARALIK";'),
    ("M32 TR anahtar yok", TR, '"sk.train.ikiplan.diptenUzak" = "DİPTEN UZAK";\n', ""),
    ("M33 TR = EN", TR, '"sk.train.ikiplan.ondeBitis" = "BİTİŞTE ÖNDE";', '"sk.train.ikiplan.ondeBitis" = "AHEAD AT THE FINISH";'),
    ("M34 EN bayt bozuk", EN, '"sk.train.ikiplan.sonDeger" = "FINAL VALUE";', '"sk.train.ikiplan.sonDeger" = "END VALUE";'),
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
