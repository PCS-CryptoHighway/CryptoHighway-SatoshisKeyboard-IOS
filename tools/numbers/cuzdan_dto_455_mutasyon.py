#!/usr/bin/env python3
"""cuzdan_dto_455_guard MUTASYON SINAVI (iOS Blok 455, S2-e' cüzdan DTO).

Her bilinçli bozma beklenen YASA adıyla 🔴, kontroller ✅. iOS dosyaları bayt
bayt geri yazılır; Server dosyaları ASLA yazılmaz: iki Server kaynağı geçici
kopyaya alınır ve nöbet o kopyaya `CHW_SERVER` ile bakar.
Kullanım: python3 tools/numbers/cuzdan_dto_455_mutasyon.py
"""
from __future__ import annotations

import os
import pathlib
import shutil
import subprocess
import sys
import tempfile

KOK = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

NOBET = KOK / "tools" / "numbers" / "cuzdan_dto_455_guard.py"
ORNEK = KOK / "tools" / "numbers" / "cuzdan_dto_455_ornek.json"
SERVIS = KOK / "CryptoHighway" / "SK" / "Uyanis" / "SKUyanisCuzdanServisi.swift"
PAKET = KOK / "CryptoHighway" / "SK" / "Paket" / "SKPaketServisi.swift"
SRV_DOSYALAR = ("src/features/sk-cuzdan/cuzdan.service.ts", "src/features/sk-klavye/klavye.service.ts")
SRV_CUZDAN, SRV_KLAVYE = SRV_DOSYALAR

# (ad, hedef, eski, yeni, beklenen yasa ya da None = yeşil). hedef: Path (iOS) ya da "srv:<göreli>".
MUTASYON = [
    ("M1 DTO `starterPack` alanı düşer", SERVIS,
     "    let starterPack: SKCuzdanBaslangicPaketiDTO?\n", "", "D1"),
    ("M2 DTO alanı zorunlu olur (eski sunucu gövdesi çözülmez)", SERVIS,
     "    let connectPrompt: SKCuzdanSoruHakkiDTO?\n", "    let connectPrompt: SKCuzdanSoruHakkiDTO\n", "C1"),
    ("M3 iç nesne alanı Server'dan sapar asksLeft → asks", SERVIS,
     "    let canAsk: Bool\n    let asksLeft: Int\n", "    let canAsk: Bool\n    let asks: Int\n", "D2"),
    ("M4 klavye kaldıracı Int'e iner (1.5 çözülmez)", SERVIS,
     "    let plus: Int\n    let leverage: Double\n    let name: String\n",
     "    let plus: Int\n    let leverage: Int\n    let name: String\n", "C1"),
    ("M5 klavye alan sırası Server'dan sapar", SERVIS,
     "    let batteryPlay: Int\n    let batteryRanked: Int\n", "    let batteryRanked: Int\n    let batteryPlay: Int\n", "D2"),
    ("M6 kit DTO'su tarihi zorunlu sayar (null çözülmez)", SERVIS,
     "struct SKCuzdanKitDTO: Decodable, Equatable {\n    let grantedAt: String?\n",
     "struct SKCuzdanKitDTO: Decodable, Equatable {\n    let grantedAt: String\n", "C1"),
    ("M7 alan sırası Server'dan sapar (keyboard balances'tan önce)", SERVIS,
     "    let connectPrompt: SKCuzdanSoruHakkiDTO?\n",
     "    let connectPrompt: SKCuzdanSoruHakkiDTO?\n    let keyboard2: SKCuzdanKlavyeYuvasiDTO?\n", "D1"),
    ("M8 paket servisi dar DTO'ya döner (ikinci ayna)", PAKET,
     "        let c: SKCuzdanDurumuDTO? = try? await istek(", "        let c: SKPaketCuzdanDTO? = try? await istek(", "P1"),
    ("M9 fikstür anahtarı Server'dan sapar", ORNEK,
     '"connectPrompt": { "canAsk": true, "asksLeft": 2 }', '"connectPrompt": { "canAsk": true, "left": 2 }', "F1"),
    ("M10 fikstür beklentisi gövdeden sapar (probe gerçekten çözüyor)", ORNEK,
     '"canAsk": true, "asksLeft": 2,\n', '"canAsk": true, "asksLeft": 1,\n', "C3"),
    ("M11 fikstür klavyesine Server dışı alan girer", ORNEK,
     '"tier": "paragon"', '"tier": "paragon", "fazla": 1', "F1"),
    ("M12 Server `starterKit` adını değiştirir", f"srv:{SRV_CUZDAN}",
     "  starterKit: { grantedAt: string | null };", "  starterKitAt: { grantedAt: string | null };", "D1"),
    ("M13 Server SkKeyboardDTO yeni alan ekler", f"srv:{SRV_KLAVYE}",
     "  lostToKeeperNo: number | null;\n}", "  lostToKeeperNo: number | null;\n  forgeCount: number;\n}", "D2"),
    ("M14 Server connectPrompt iç alanı değişir", f"srv:{SRV_CUZDAN}",
     "  connectPrompt: { canAsk: boolean; asksLeft: number };", "  connectPrompt: { canAsk: boolean; left: number };", "D2"),
    ("K1 yorum değişir (kontrol)", SERVIS,
     "/// `starterKit {grantedAt}` — nil = kit henüz verilmedi", "/// `starterKit {grantedAt}` — nil = kit verilmedi", None),
    ("K2 fikstür kaynak notu değişir (kontrol)", ORNEK,
     '"kaynak": "Server sk-cuzdan', '"kaynak": "Server (kontrol) sk-cuzdan', None),
]


def kos(kopya: pathlib.Path) -> tuple[int, str]:
    env = {k: v for k, v in os.environ.items() if k != "SK_SUNUCU_WORKTREE"}
    env["CHW_SERVER"] = str(kopya)
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True)
    return r.returncode, r.stdout


def main() -> int:
    kaynak = ortak_kok("ev")
    with tempfile.TemporaryDirectory() as d:
        kopya = pathlib.Path(d)
        for g in SRV_DOSYALAR:
            (kopya / g).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(kaynak / g, kopya / g)
        if kos(kopya)[0]:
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
                kod, cikti = kos(kopya)
            finally:
                dosya.write_bytes(asil)
            if yasa is None:
                tuttu = kod == 0
            else:
                tuttu = kod == 1 and any(l.strip().startswith(yasa + " ") for l in cikti.splitlines())
            if tuttu:
                gecen += 1
                print(f"  ✓ {ad} → {'✅' if yasa is None else '🔴 ' + yasa}")
            else:
                hata.append(f"{ad}: beklenen {'✅' if yasa is None else '🔴 ' + yasa}, çıkan kod {kod}: "
                            + " | ".join(cikti.strip().splitlines()[:3]))
        if kos(kopya)[0]:
            hata.append("geri alma sonrası nöbet kırmızı")
    kirmizi_n = sum(1 for m in MUTASYON if m[4])
    if hata:
        print(f"🔴 cuzdan_dto_455 mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ cuzdan_dto_455 mutasyon {gecen}/{len(MUTASYON)} "
          f"({kirmizi_n} kırmızı yasasıyla + {len(MUTASYON) - kirmizi_n} kontrol yeşil; geri alma sonrası ✅)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
