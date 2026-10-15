#!/usr/bin/env python3
"""ingilizce_soz_323_guard MUTASYON SINAVI (iOS Blok 323, KARAR 110 (e) eki).

Her bilinçli bozma 🔴 ve DOĞRU yasadan (çıktıda beklenen yasa kodu), kontroller ✅.
iOS dosyaları bayt bayt geri yazılır (SHA karşılaştırması); Server dosyaları
ASLA yazılmaz: dört seed kaynağı geçici bir kopyaya alınır ve nöbet o kopyaya
`CHW_SERVER` ile bakar (kaynak kök `SK_SUNUCU_WORKTREE`).
Kullanım: SK_SUNUCU_WORKTREE=Server-kunye-ucu-313 python3 tools/i18n/ingilizce_soz_323_mutasyon.py
"""
from __future__ import annotations

import hashlib
import os
import pathlib
import shutil
import subprocess
import sys
import tempfile

KOK = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

NOBET = KOK / "tools" / "i18n" / "ingilizce_soz_323_guard.py"
BH = KOK / "CryptoHighway" / "Utils" / "BuyukHarf.swift"
TR = KOK / "CryptoHighway" / "Localization" / "tr.lproj" / "Localizable.strings"
SRV_DOSYALAR = ("src/seed/item.seed.json", "src/seed/start.ts",
                "src/seed/sk-items.seed.ts", "src/seed/coin-esyalari.seed.ts")
ITEM, START, SK, COIN = (f"srv:{g}" for g in SRV_DOSYALAR)

# (ad, hedef, eski, yeni, beklenen yasa kodu — None = kontrol, yeşil kalmalı)
MUTASYON = [
    ("M1 katalog «Fire»ı düşürür", BH, '"Fetcher", "Fire",', '"Fetcher",', "L1"),
    ("M2 katalog Server'da olmayan «Laser» kazanır", BH, '"Lens", "Lifter",', '"Laser", "Lens", "Lifter",', "L1"),
    ("M3 Server yeni eşya adı («Eraser Lily») — liste ardından gelmedi", ITEM,
     '"name": "Eraser",', '"name": "Eraser Lily",', "L1"),
    ("M4 Server «Fire Master» → «Blaze Master»", START, "name: 'Fire Master',", "name: 'Blaze Master',", "L1"),
    ("M5 karar «Ancient»ı düşürür", BH, '"Ancient", "Daily",', '"Daily",', "L2"),
    ("M6 karar sırası bozulur", BH, '"Daily", "Founder",', '"Founder", "Daily",', "L3"),
    ("M7 «Keyboard» iki dizide birden", BH, '"Ancient", "Daily",', '"Ancient", "Daily", "Keyboard",', "L2"),
    ("M8 `.dil` yine tüm-metin yerelle (kelime düzeyi yok)", BH,
     "return kip == .dil ? IngilizceSozler.buyut(String(self), yerel: yerel) : uppercased(with: yerel)",
     "return uppercased(with: yerel)", "P1"),
    ("M9 söz araması büyük/küçük harfe duyarlı", BH,
     "let k = soz.lowercased(with: UygulamaDili.kodYereli)", "let k = soz", "P1"),
    ("M10 İngilizce çoğul (söz + s) tanınmaz", BH,
     'return k.count > 2 && k.hasSuffix("s") && kume.contains(String(k.dropLast()))', "return false", "P1"),
    ("M11 Türkçe söz de yerelsiz büyür (KADİM → KADIM)", BH,
     "let y = sozMu && iceriyor(parca) ? UygulamaDili.kodYereli : yerel", "let y = UygulamaDili.kodYereli", "P1"),
    ("M12 söz öneki eşleşir (Firestorm → FIRESTORM)", BH,
     "if kume.contains(k) { return true }", "if kume.contains(where: { k.hasPrefix($0) }) { return true }", "P1"),
    ("M13 Server COIN_ADI okunamaz (vakum)", COIN, "const COIN_ADI:", "const COIN_ADI_X:", "V1"),
    ("M14 Server kanonik hattı sk-items'ı çağırmaz", START, "await seedSkItems(prisma);", "void 0;", "L4"),
    ("M15 Server'a Türkçe ad girer", ITEM, '"name": "Eraser",', '"name": "Silgi Şahı",', "L4"),
    ("K1 BuyukHarf'ta yorum değişir", BH, "/// Yerelsiz küçük harfli arama kümesi.",
     "/// Yerelsiz küçük harfli arama kümesi (kontrol).", None),
    ("K2 Server adı aynı sözlerle yeniden dizilir", SK, "name: 'Keyboard Cosmetic',",
     "name: 'Cosmetic Keyboard',", None),
    ("K3 TR tablo İngilizce sözü küçük harfle taşır", TR,
     '"forge.refineFire" = "REFINE FIRE (REFINE MASTER)";',
     '"forge.refineFire" = "Refine Fire (Refine Master)";', None),
]


def kos(srv_kopya: pathlib.Path) -> tuple[int, str]:
    env = {k: v for k, v in os.environ.items() if k not in ("SK_SUNUCU_WORKTREE", "CHW_SERVER")}
    env["CHW_SERVER"] = str(srv_kopya)
    env.setdefault("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env)
    return r.returncode, r.stdout


def sha(p: pathlib.Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main() -> int:
    kaynak = ortak_kok("ev")
    ios_ilk = {p: sha(p) for p in (BH, TR)}
    with tempfile.TemporaryDirectory(prefix="chw-ingsoz-323-mut-") as d:
        kopya = pathlib.Path(d)
        for g in SRV_DOSYALAR:
            (kopya / g).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(kaynak / g, kopya / g)
        rc, _ = kos(kopya)
        if rc != 0:
            print("🔴 taban kırmızı — mutasyon koşulmaz")
            return 1
        hata, gecen = [], 0
        for ad, hedef, eski, yeni, yasa in MUTASYON:
            dosya = kopya / hedef[4:] if isinstance(hedef, str) else hedef
            asil = dosya.read_bytes()
            metin = asil.decode("utf-8")
            if metin.count(eski) != 1:
                hata.append(f"{ad}: çapa {metin.count(eski)} kez (1 olmalı)")
                continue
            try:
                dosya.write_text(metin.replace(eski, yeni), encoding="utf-8")
                rc, cikti = kos(kopya)
            finally:
                dosya.write_bytes(asil)
            if yasa is None:
                dogru = rc == 0
            else:
                dogru = rc != 0 and f"· {yasa} " in cikti
            if dogru:
                gecen += 1
                print(f"  ✓ {ad} → {'✅' if yasa is None else '🔴 ' + yasa}")
            else:
                ilk = next((s.strip() for s in cikti.splitlines() if s.strip().startswith("·")), cikti[:120])
                hata.append(f"{ad}: beklenen {'✅' if yasa is None else '🔴 ' + yasa}, çıkan rc={rc} «{ilk[:110]}»")
        rc, _ = kos(kopya)
        if rc != 0:
            hata.append("geri alma sonrası nöbet kırmızı")
    for p, h in ios_ilk.items():
        if sha(p) != h:
            hata.append(f"{p.name} geri yazılmadı (SHA farklı)")
    kirmizi_n = sum(1 for m in MUTASYON if m[4])
    if hata:
        print(f"🔴 ingilizce_soz_323 mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ ingilizce_soz_323 mutasyon {gecen}/{len(MUTASYON)} "
          f"({kirmizi_n} kırmızı doğru yasadan + {len(MUTASYON) - kirmizi_n} kontrol yeşil; geri alma sonrası ✅, SHA birebir)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
