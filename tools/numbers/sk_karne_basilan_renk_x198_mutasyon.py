#!/usr/bin/env python3
"""KARNE BASILAN RENK — mutasyon koşusu (X198, 2026-11-13) · tools/numbers/sk_karne_basilan_renk_x198_guard.py

Her mutant `CryptoHighway/SK/Train`in GEÇİCİ kopyasında tek bir yeri eski (ham işaretli) hâline ya da yeni bir ham
yere çevirir; nöbet `SK_X198_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI (1) olmalı. KONTROL mutantı yeşil
kalmalı. Depoya YAZILMAZ (kaynak koşu boyunca değişmez). Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_karne_basilan_renk_x198_guard.py"
TRAIN = "CryptoHighway/SK/Train"
K11, K12, K15, KK, K8, P05, DS, K06 = (f"{TRAIN}/{a}.swift" for a in (
    "SKP11Karnesi", "SKP12Karnesi", "SKP15Karnesi", "SKKalipKarnesi", "SKP08Karnesi", "SKP05Parcalari", "SKDefterSunum", "SKP06Karnesi"))
ESKI_UCRET = ('ucret: oynandi ? (sayi({k}["ucretP1x"]).map {{ Hucre(metin: SKSanalDolar.pnl(-SKTrainPara.dolar(ortalama: $0), '
              'dil: dil), rol: $0 > 0 ? .zarar : .metin) }} ?? bos) : bos')

# (ad, dosya, eski, yeni, beklenen yasa — None = KONTROL, yeşil kalır)
MUTANTLAR = [
    ("M1 P11 ücret ham `fee > 0`", K11, 'ucret: oynandi ? para(sayi(k["ucretP1x"]).map { -$0 }, dil) : bos', ESKI_UCRET.format(k="k"), "B1"),
    ("M2 P12 ücret ham `fee > 0`", K12, 'ucret: oynandi ? para(sayi(z["ucretP1x"]).map { -$0 }, dil) : bos', ESKI_UCRET.format(k="z"), "B1"),
    ("M3 P15 ücret sabit zarar", K15, "$0.ucretP1x > 0 ? pnl(-$0.ucretP1x, dil) : nil",
     "$0.ucretP1x > 0 ? Hucre(metin: SKSanalDolar.pnl(-SKTrainPara.dolar($0.ucretP1x), dil: dil), rol: .zarar) : nil", "B2"),
    ("M4 P01 AVERAGE AT SL varken hep zarar", KK, 'degerRengi: KB.renk(k.n("al")))', 'degerRengi: k.n("al") == nil ? .rdlSoluk : .rdlZarar)', "B1"),
    ("M5 P08 kalan bakım sabit zarar", K8, 'rol: kayipRolu(p1x(s["kalanBakimP1x"]))', "rol: .zarar", "B2"),
    ("M6 P08 açılış ücreti sabit zarar", K8, 'rol: kayipRolu(p1x(s["acilisUcretiP1x"]))', "rol: .zarar", "B2"),
    ("M7 P08 kayipRolu ham varlıktan", K8, "guard let p1x, SKSanalDolar.yon(SKTrainPara.dolar(p1x)) != 0 else { return .soluk }",
     "guard let p1x, p1x != 0 else { return .soluk }", "B2"),
    ("M8 P05 çıkış eski kural (sıfır veri)", P05, "return netYon < 0 ? .zarar : (netYon == 0 ? .soluk : .veri)",
     "return netYon < 0 ? .zarar : .veri", "B2"),
    ("M9 P05 çağrı yeri ham net (yön geçidi yok)", P05, "netYon: tur.netP1x.map { SKSanalDolar.yon(SKTrainPara.dolar($0)) }",
     "netYon: tur.netP1x", "B2"),
    ("M10 P05 GREEN/RED ham `net >= 0`", DS, "return (SKSanalDolar.yon(SKTrainPara.dolar(net)) >= 0 ?", "return (net >= 0 ?", "B1"),
    ("M11 P11 `para` yön geçidini atlar", K11, "rol: rol(SKDefterSunum.yonRolu(usd)))", "rol: usd < 0 ? .zarar : .veri)", "B3"),
    ("M12 P15 `pnl` yön geçidini atlar", K15, "rol: rol(SKDefterSunum.yonRolu(usd)))", "rol: usd < 0 ? .zarar : .veri)", "B3"),
    ("M13 `yonRolu` yön geçidini atlar", DS, "        switch SKSanalDolar.yon(usd) {\n        case 1: return .veri",
     "        switch usd < 0 ? -1 : 1 {\n        case 1: return .veri", "B3"),
    ("M14 yeni ham yer (P06 yön rolü `net < 0`)", K06, "    static func yonRolu(_ usd: Double) -> Rol {\n",
     "    static func yonRolu(_ usd: Double) -> Rol {\n        let netP1x = usd; let _: Rol = netP1x < 0 ? .zarar : .veri\n", "B1"),
    ("KONTROL yorum satırı eklenir", K11, "    static let azamiSatir = 100\n", "    // kontrol\n    static let azamiSatir = 100\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env={"SK_X198_KOK": str(kok), "PATH": "/usr/bin:/bin"})
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    kod, cikti = kos(KOK)
    print(f"M0 temiz ağaç exit={kod}  {cikti.splitlines()[-1][:110] if cikti else ''}")
    if kod != 0:
        print(cikti)
        return 1
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x198-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / TRAIN, kopya / TRAIN)
        temiz = {p: p.read_bytes() for p in (kopya / TRAIN).glob("*.swift")}
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            for p, b in temiz.items():
                p.write_bytes(b)
            hedef = kopya / dosya
            s = hedef.read_text(encoding="utf-8")
            if s.count(eski) != 1:
                print(f"🔴 {ad}: çapa {s.count(eski)} (1 olmalı)")
                continue
            hedef.write_text(s.replace(eski, yeni, 1), encoding="utf-8")
            k, c = kos(kopya)
            ok = (k == 0) if beklenen is None else (k == 1 and f"✕ {beklenen} ·" in c)
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad:<48} exit={k} (beklenen {0 if beklenen is None else 1}{'' if beklenen is None else ' · ' + beklenen})")
            if not ok:
                print("      " + c.replace("\n", "\n      ")[:600])
    print(f"\n{'✅' if tamam == len(MUTANTLAR) else '🔴'} sk_karne_basilan_renk_x198 mutasyon {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
