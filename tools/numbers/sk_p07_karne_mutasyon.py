#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — I-P07b (P07 tur defteri · cümle biçimi `carpan`/`sinir` · karne) nöbeti gerçekten görüyor mu

Her mutant bir kuralı bozar (satır kaynağı · hane · işaret · sıra · rol · sınır · tür · kablo · sözlük); `sk_p07_karne_guard`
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
NOBET = KOK / "tools/numbers/sk_p07_karne_guard.py"
K7 = "CryptoHighway/SK/Train/SKP07Karnesi.swift"
KK = "CryptoHighway/SK/Train/SKKalipKarnesi.swift"
KA = "CryptoHighway/SK/Train/SKKarne.swift"
MD = "CryptoHighway/SK/Train/SKTrainModelleri.swift"
DS = "CryptoHighway/SK/Train/SKDefterSunum.swift"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"

MUTANTLAR = [
    # ── satır kaynağı / takas ──
    ("M1 SLIP · FEE · TOTAL kayma ↔ ücret", K7, '[x["kaymaP1x"], x["ucretP1x"], x["toplamP1x"]]', '[x["ucretP1x"], x["kaymaP1x"], x["toplamP1x"]]'),
    ("M2 GROSS yerine net", K7, 'sayi(x["got"]).map { SKSanalDolar.metin($0, dil: dil) + " → " }', 'sayi(x["net"]).map { SKSanalDolar.metin($0, dil: dil) + " → " }'),
    ("M3 başa baş $ ↔ %", K7, 'if let bp = sayi(be["p"]), let bd = sayi(be["d"])', 'if let bp = sayi(be["d"]), let bd = sayi(be["p"])'),
    ("M4 gerçek yerine tahmin", K7, 'slip.map { kaymaMetni($0, out: out, taban: taban, dil) }', 'g.map { kaymaMetni($0, out: out, taban: taban, dil) }'),
    ("M5 parite sırası grup sırası (sunucunun dizisi)", K7, "let sirali = Set(gosterim) == Set(sunucuSirasi) ? gosterim : sunucuSirasi",
     "let sirali = sunucuSirasi"),
    ("M6 ORDER ters", K7, "siraDogru.map { $0 ? Parca", "siraDogru.map { !$0 ? Parca"),
    ("M7 ROUND SCORE tavan yerine puan", K7, '(tavan.map { SKSayi.sayi($0, hane: 0, dil: dil) } ?? "—"), rol: .metin)',
     '(puan.map { SKSayi.sayi($0, hane: 0, dil: dil) } ?? "—"), rol: .metin)'),
    # ── hane / işaret / sınır ──
    ("M8 kayma hanesi sabit 2", K7, "hane: slip < 0.01 ? 4 : slip < 0.1 ? 3 : 2)", "hane: 2)"),
    ("M9 tahmin hanesi sabit 2", K7, "hane: g < 0.01 ? 3 : g < 0.1 ? 2 : g < 1 ? 1 : 0)", "hane: 2)"),
    ("M10 defter bitti «≥» düşer", K7, 'return (out ? "≥" : "") + SKSayi.yuzde', 'return ("") + SKSayi.yuzde'),
    ("M11 taban altı «<» düşer", K7, 'if slip < taban { return "<" + yuzde(taban, 3, dil) }', 'if slip < taban { return yuzde(taban, 3, dil) }'),
    ("M12 OFF BY az yönü ters çevrilmez", K7, "let k = fazla ? kat : 1 / kat", "let k = kat"),
    ("M13 OFF BY alt sınır «>» düşer", K7, 'let alt = !fazla && (slip ?? 0) < taban ? ">" : ""', 'let alt = ""'),
    ("M14 u3 kuruş kuralı (≥ $100 kuruşsuz) kalkar", K7, "usd.magnitude >= 100 ? SKSayi.fiyat(usd, dil: dil, hane: 0) : ", ""),
    ("M15 başa baş fiyat hanesi sabit 2", K7, "hane: fiyatHanesi(bd))", "hane: 2)"),
    ("M16 makas taban altı «<» düşer", K7, '($0 < taban ? "<" + yuzde(taban, 3, dil) : yuzde($0, 3, dil))', 'yuzde($0, 3, dil)'),
    ("M17 BOOK OUT düşer", K7, 'out ? lv + " · " + soz.t("sk.train.p07.karne.defterBitti", "BOOK OUT") : lv', 'lv'),
    ("M18 puan rozeti eşiği 85 → 95", K7, "(p ?? 0) >= 85 ? .veri", "(p ?? 0) >= 95 ? .veri"),
    ("M19 iz ölçeği log değil doğrusal", K7, "return min(1, max(0, (log10(max(d, olcekUc.min()!)) - a) / (b - a)))",
     "return min(1, max(0, d / olcekUc.max()!))"),
    # ── cümle biçimi (S-P07 carpan + sinir) ──
    ("M20 carpan sayı olarak (x yok)", KA, 'case "carpan": return SKSayi.carpan(n, dil: dil, hane: h...h)', 'case "carpan": return SKSayi.sayi(n, hane: h, dil: dil)'),
    ("M21 sinir öneki düşer", KA, 'return (sinir ?? "") + govde', "return govde"),
    ("M22 bilinmeyen tür sayı basar", KA, "default:      return nil", "default:      return SKSayi.sayi(n, hane: h, dil: dil)"),
    ("M23 Deger sinir çözülmez", MD, 'if case .metin(let s)? = n["sinir"] { sinir = s }', ""),
    ("M24 bicim SKCumleBicimi'ye sinirsiz gider", KA, "ondalik: d.ondalik, sinir: d.sinir, onEtiket:", "ondalik: d.ondalik, sinir: nil, onEtiket:"),
    # ── kablo ──
    ("M25 SKKalipKarnesi P07 vakası yok", KK, 'case "P07": SKP07Karnesi(karne: karne)\n', ""),
    ("M26 varMi P07 yok", KK, '"P06", "P07", "P08"', '"P06", "P08"'),
    ("M27 SKKarne tur defteri bağı yok", KA, "if tur.kalip == .likidite {", "if tur.kalip == .tasfiye {"),
    ("M28 defter başlığı likidite dalı kalkar", DS, "if kalip == .likidite { return adlar.isEmpty", "if kalip == .tasfiye { return adlar.isEmpty"),
    ("M29 kilit süresi literal (ders sabiti değil)", K7, 'kilitSn: sabitler["KILIT_SN"]?.deger.sayi', "kilitSn: 3"),
    ("M30 karne toplam ↔ tavan", K7, "Parca(metin: SKSayi.sayi(t, hane: 0, dil: dil) + \"/\" + SKSayi.sayi(v, hane: 0, dil: dil)",
     "Parca(metin: SKSayi.sayi(v, hane: 0, dil: dil) + \"/\" + SKSayi.sayi(t, hane: 0, dil: dil)"),
    ("M31 saf blok AppLocale okur", K7, "        let dil = soz.dil\n        guard case .dizi(let ham)? = s[\"semboller\"]",
     "        let dil = AppLocale.paraDili\n        guard case .dizi(let ham)? = s[\"semboller\"]"),
    # ── sözlük ──
    ("M32 TR anahtar yok", TR, '"sk.train.p07.karne.sapma" = "SAPMA";\n', ""),
    ("M33 TR = EN", TR, '"sk.train.p07.karne.kademe" = "YENEN KADEME";', '"sk.train.p07.karne.kademe" = "LEVELS EATEN";'),
    ("M34 EN «Locked» (T5)", EN, '"sk.train.p07.karne.kilit" = "Guesses %1$@', '"sk.train.p07.karne.kilit" = "Locked %1$@'),
    ("M35 EN bayt bozuk (pilot ekranından sapar)", EN, '"sk.train.p07.karne.sapma" = "OFF BY";', '"sk.train.p07.karne.sapma" = "OFF";'),
    ("M36 TR bayt bozuk (elle tablo)", TR, '"sk.train.p07.karne.fazla" = "fazla";', '"sk.train.p07.karne.fazla" = "çok";'),
    ("M38 iz ekseni kendi biçimi (W4 öncesi «0.01%»)", K7, "Olcek(metin: SKP07Sunum.eksenEtiketi(d, son: d == izBasamaklari.last, dil: dil), konum: $0)",
     "Olcek(metin: yuzde(d, d < 0.1 ? 2 : d < 1 ? 1 : 0, dil), konum: $0)"),
    ("M39 iz ekseni EN'de her etikette %", "CryptoHighway/SK/Train/SKP07Parcalari.swift", "return son ? kisa : String(kisa.dropLast())", "return kisa"),
    ("M37 puan rozeti tekil/çoğul ayırmaz (1 PTS)", "CryptoHighway/Localization/en.lproj/Localizable.stringsdict",
     "<string>%1$@ PT</string>", "<string>%1$@ PTS</string>"),
    # ── X63 · etiket / onEtiket ──
    ("M40 etiket ham anahtar basar", KA, "            default: return etiketAdi(m)", "            default: return m"),
    ("M41 onEtiket yok sayılır", KA, "        guard let onEtiket else { return (sinir ?? \"\") + govde }", "        guard let onEtiket = Optional<String>.none else { return (sinir ?? \"\") + govde }"),
    ("M42 çözülmeyen ön ad ham anahtar", KA, "        guard let ad = etiketAdi(onEtiket) else { return \"—\" }", "        let ad = etiketAdi(onEtiket) ?? onEtiket"),
    ("M43 ön ad sınırdan sonra", KA, "        return ad + \" \" + (sinir ?? \"\") + govde", "        return (sinir ?? \"\") + ad + \" \" + govde"),
    ("M44 bicim onEtiket geçirmez", KA, "sinir: d.sinir, onEtiket: d.onEtiket, dil: dil,", "sinir: d.sinir, onEtiket: nil, dil: dil,"),
    ("M45 katalogda yok = anahtar basılır", KA, "        return m == k || m.isEmpty ? nil : m", "        return m"),
    ("M46 model onEtiket okumaz", MD, '                if case .metin(let e)? = n["onEtiket"] { onEtiket = e }\n', ""),
    # X133-b: tur etiketi kısa ad · yer tutucu aralık · P17 aralıksız · şerit tek kaynak · P18 coin sözü
    ("M47 X133-b ham sembol", DS, "        sembol.hasSuffix(\"USDT\") && sembol.count > 4 ? String(sembol.dropLast(4)) : sembol\n", "        sembol\n"),
    ("M48 X133-b yer tutucu aralık basılır", DS, "        guard let b = a.last, \"smhd\".contains(b), Int(a.dropLast()) != nil else { return nil }\n", "        guard !a.isEmpty else { return nil }\n"),
    ("M49 X133-b P17 aralık yazar", DS, "kalip == .kabulRet ? nil : okunurAralik(aralik, dil: dil)", "okunurAralik(aralik, dil: dil)"),
    ("M50 X133-b şerit ham sembole döner", "CryptoHighway/SK/Train/SKTurDurumu.swift",
     "        return SKDefterSunum.etiket(kalip: kalip, sembol: tur.sembol, aralik: grafikAraligi ?? tur.aralik, dil: AppLocale.paraDili)",
     "        return tur.sembol + \" · \" + SKTrainZaman.aralik(grafikAraligi ?? tur.aralik)"),
    ("M51 X133-b P18 coin sözü yok", "CryptoHighway/SK/Train/SKTurDurumu.swift",
     '            return coinSayisi == 3 ? AppLocale.t("sk.train.p16.ucCoin", value: "3 COINS") : nil\n', "            return nil\n"),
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
