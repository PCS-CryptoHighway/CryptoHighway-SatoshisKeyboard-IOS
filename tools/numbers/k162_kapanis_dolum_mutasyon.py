#!/usr/bin/env python3
"""KARAR 162 KAPANIŞ DOLUMU — mutasyon koşusu (2026-11-16) · tools/numbers/k162_kapanis_dolum_guard.py

Uygulama kaynağının GEÇİCİ kopyası (yalnız nöbetin okuduğu dosyalar) bozulur; nöbet `SK_K162_KOK=<kopya>` ile koşar ve
beklenen yasayla KIRMIZI olmalı. KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/k162_kapanis_dolum_guard.py"
MODEL = "CryptoHighway/Model/Position.swift"
LISTE = "CryptoHighway/Components/CryptoMarket/TradesList.swift"
KART = "CryptoHighway/Components/CryptoMarket/TradesCard.swift"
KOPRU = "CryptoHighway/Components/Proving/ProvingDususKopru.swift"
DEFTER = "CryptoHighway/Components/Proving/ProvingLedgerView.swift"
RH_KAYNAK = "CryptoHighway/Components/RecordHall/RecordHallKaynak.swift"
RH_VIEW = "CryptoHighway/Components/RecordHall/RecordHallView.swift"
RH_EN = "CryptoHighway/Localization/en.lproj/RecordHall.strings"
SRV = "srv/src/features/leverage/activeMission/activeMission.controller.ts"
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — nöbetle aynı kök (SK_SUNUCU_WORKTREE / CHW_SERVER)

MUTANTLAR = [
    ("M1 kapanış yalnız tik (dolum okunmaz)", MODEL,
     "var kapanisFiyati: String? { exitPrice?.metin ?? closePrice }", "var kapanisFiyati: String? { closePrice }", "D"),
    ("M2 alan yoksa closePrice'a düşmez", MODEL,
     "var kapanisFiyati: String? { exitPrice?.metin ?? closePrice }", "var kapanisFiyati: String? { exitPrice?.metin }", "D"),
    ("M3 alan katı metin (sayı satırı düşürür)", MODEL,
     "if let s = try? c.decode(String.self) {", "if let s = Optional(try c.decode(String.self)) {", "D"),
    ("M4 metin doğrulanmaz (bozuk metin dolum sayılır)", MODEL,
     'if let d = Decimal(string: t, locale: Locale(identifier: "en_US_POSIX")), d > 0, Double(t) != nil {',
     "if !t.isEmpty {", "D"),
    ("M5 önek sayılı metin kabul", MODEL, ", d > 0, Double(t) != nil {", ", d > 0 {", "D"),
    ("M6 sıfır / negatif metin kabul", MODEL, ", d > 0, Double(t) != nil {", ", Double(t) != nil {", "D"),
    ("M7 sayı dalı yok", MODEL, "} else if let d = try? c.decode(Decimal.self), d > 0, d.isFinite {",
     "} else if let d = Optional<Decimal>.none, d > 0, d.isFinite {", "D"),
    ("M8 alan zorunlu (alansız satır düşer)", MODEL,
     "var exitPrice: KapanisDolumu? = nil", "var exitPrice: KapanisDolumu", "D"),
    ("M10 Classic kart ham tik (eski hâl)", LISTE, "closePrice: position.kapanisFiyati ?? \"\"",
     "closePrice: position.closePrice ?? \"\"", "K"),
    ("M11 kart dolumu kendi okur (tek kaynak bozulur)", KART,
     "let fillValue = Double(closePrice),", "let fillValue = Double(markPrice ?? closePrice),", "K"),
    ("M12 Entry / Close tik basar", KART,
     ': "$\\(formattedPrice(entryPrice, dil: AppLocale.paraDili)) / $\\(formattedPrice(closePrice, dil: AppLocale.paraDili))"',
     ': "$\\(formattedPrice(entryPrice, dil: AppLocale.paraDili)) / $\\(formattedPrice(tik, dil: AppLocale.paraDili))"', "K"),
    ("M13 Proving köprüsü ham tik (eski hâl)", KOPRU, "let kapanis = p.kapanisFiyati.flatMap",
     "let kapanis = p.closePrice.flatMap", "K"),
    ("M14 köprü tik + dolum karışık (yalnız stop dolum)", KOPRU, "let kapanis = p.kapanisFiyati.flatMap({ Decimal(string: $0) }),",
     "let kapanis = (outcome == .stop ? p.kapanisFiyati : p.closePrice).flatMap({ Decimal(string: $0) }),", "K"),
    ("M15 sınıflandırılmamış yeni okuma", DEFTER, "fiyat(satir.closePrice),",
     "fiyat(satir.closePrice), fiyat(vm.sonPozisyon?.closePrice),", "K"),
    ("M16 tablodaki okuma kaybolur", RH_KAYNAK, "closePrice: fiyat(p.closePrice),", "closePrice: nil,", "K"),
    ("M17 RecordHall tiki dolumla ezilir", RH_KAYNAK, "closePrice: fiyat(p.closePrice),",
     "closePrice: fiyat(p.kapanisFiyati),", "R"),
    ("M18 RecordHall görünümü başka alan basar", RH_VIEW, 'alan("recordhall.file.closingTick", sayi(dosya.closePrice))',
     'alan("recordhall.file.closingTick", sayi(dosya.entry))', "R"),
    ("M19 ikinci satır (dolum) eklenir", RH_VIEW, 'alan("recordhall.file.closingTick", sayi(dosya.closePrice))',
     'alan("recordhall.file.closingTick", sayi(dosya.closePrice))\n            alan("recordhall.file.closingTick", sayi(dosya.entry))', "R"),
    ("M20 tik sözü değişir", RH_EN, '"THE TICK THAT CLOSED IT";', '"CLOSED AT";', "R"),
    ("M21 Server closePrice'ı siler (geri düşüş kırılır)", SRV, "  'filledPrice',\n", "  'filledPrice',\n  'closePrice',\n", "S"),
    ("M22 Server exitPrice'ı siler", SRV, "  'filledPrice',\n", "  'filledPrice',\n  \"exitPrice\",\n", "S"),
    ("KONTROL Server alanı iner → BAĞLI, yeşil", SRV, "  // Strip internal fields\n",
     "  result.exitPrice = result.closeFill ?? null;\n  // Strip internal fields\n", None),
    ("KONTROL yorum satırı", MODEL, "    var exitPrice: KapanisDolumu? = nil\n",
     "    var exitPrice: KapanisDolumu? = nil\n    // kontrol\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_K162_KOK=str(kok), CHW_SERVER=str(kok / "srv"))
    env.pop("SK_SUNUCU_WORKTREE", None)
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=900)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-k162-mut-") as d:
        kopya = Path(d)
        # Nöbet K3 bütün uygulama kaynağını tarar → yalnız `.swift` dosyaları kopyalanır (varlıklar değil).
        for f in [*(KOK / "CryptoHighway").rglob("*.swift"), *(KOK / "CryptoHighway/Localization").rglob("RecordHall.strings")]:
            hedef = kopya / f.relative_to(KOK)
            hedef.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, hedef)
        srv = kopya / SRV
        srv.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(ortak_kok("ev") / SRV.removeprefix("srv/"), srv)
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if eski not in t:
                print(f"🔴 {ad}: çapa yok ({dosya})")
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            if beklenen is None:
                ok = k == 0 and ("BAĞLI" not in ad or "Server alanı BAĞLI" in c)
            else:
                ok = k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines())
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
