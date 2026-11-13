#!/usr/bin/env python3
"""KARNE BASILAN RENK NÖBETİ — X198 (2026-11-13) · Train karnesinin para hücresi rengini BASILAN değerden okur

═══ NEDEN ═════════════════════════════════════════════════════════════════
 X191 gözlemi (7a26b165): P11 karnesinin ücret ortalaması kesirli P1X'te (ör. 0,4 P1X = $0,004) «$0.00» basılırken
 renk ham `fee > 0`dan okunuyordu → «$0.00» KIRMIZI. Aynı sınıf: P12 ücreti · P01 «AVERAGE AT SL» (`al` varsa her
 zaman zarar) · P08 tasfiye dökümü (kalan bakım/ücret «$0.00» zarar) · P05 çıkış noktası (`netP1x < 0` ham) · P05
 GREEN/RED rozeti (`net >= 0` ham) · P15 ücreti (`rol: .zarar` sabit). Rol kuralı (TF 2009 K3 · `sk_pnl_renk_guard`
 · emsal `SKKarne.renk(ortalama:)` / `skParaYonRengi` / `SKDefterSunum.yonRolu`): renk metnin sente yuvarlanmış
 değerinden; sente sıfır soluk.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  B1 HAM İŞARET YOK — `CryptoHighway/SK/Train` içinde para alanı (`P1x` · `p1x` · `net` · `ucret` · `fee` · `al` · `aw`)
     sıfırla karşılaştırılıp üçlü işleçle zarar/veri/kazanç rolü SEÇMEZ (`x > 0 ? .zarar`, `(net ?? 0) < 0 ? .zarar`,
     `net >= 0 ? rozet(…yesil…)`, `k.n("al") == nil ? .rdlSoluk : .rdlZarar`). Rol `yonRolu` / `para` / `pnl` /
     `KB.renk` / `kayipRolu` / `SKSanalDolar.yon` geçidinden.
  B2 ÇAPALAR — düzeltilen yedi yer geçitten geçer:
     P11 + P12 `ucret: oynandi ? para(sayi(…["ucretP1x"]).map { -$0 }, dil)` · P15 `pnl(-$0.ucretP1x, dil)` ·
     P01 `degerRengi: KB.renk(k.n("al"))` · P08 beş döküm satırı `kayipRolu(p1x(s["…"]))` ve `kayipRolu` gövdesi
     `SKSanalDolar.yon(SKTrainPara.dolar(p1x)) != 0` · P05 çağrı yeri `netYon: tur.netP1x.map { SKSanalDolar.yon(
     SKTrainPara.dolar($0)) }` · P05 rozeti `SKSanalDolar.yon(SKTrainPara.dolar(net)) >= 0`.
  B3 GEÇİT — `para` (P11/P12) ve `pnl` (P15) rolü `SKDefterSunum.yonRolu`dan; `yonRolu` `SKSanalDolar.yon` okur.
  DAVRANIŞ (swiftc) bu nöbette değil, karnelerin kendi sınavlarında: `sk_p11_karne_guard` / `sk_p12_karne_guard`
  «X198 kesirli …» (0,4 P1X → «$0.00» soluk · 0,6 P1X → «-$0.01» zarar) · `sk_p08_karne_guard` «X198 sıfır döküm»
  · `sk_p05_sunum_546_guard` çıkış vektörü (yön 0 → soluk) · `sk_p15_karne_guard` kâhini.
  V1 VAKUM — dosya yoksa ya da tarama hiçbir para üçlüsü görmüyorsa (desen körleşti) YEŞİL DEMEZ (2).
Koşum: python3 tools/numbers/sk_karne_basilan_renk_x198_guard.py · Mutasyon: `sk_karne_basilan_renk_x198_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X198_KOK") or Path(__file__).resolve().parents[2])
TRAIN = KOK / "CryptoHighway/SK/Train"
YASALAR = ("B1", "B2", "B3", "V1")

# Para alanı + sıfır karşılaştırması + üçlü işleçle renk rolü (aynı ifadede).
# `netYon` (basılan değerin yönü, `SKSanalDolar.yon` çıktısı) para alanı değildir → hariç.
PARA = r"(?:\w*P1x\w*|\w*p1x\w*|\bnet(?!Yon)\w*|\bucret\w*|\bfee\w*|\$0(?:\.\w+)?|k\.n\(\"(?:al|aw)\"\)|\bal\b|\baw\b)"
HAM = re.compile(
    PARA + r"(?:[^?\n;]|\?\?){0,24}?(?:[<>]=?|==)\s*(?:0|0\.0|nil)\s*\)?\s*\?\s*(?:\.\w+\s*:\s*)?"
    r"(?:\.(?:rdl)?(?:Zarar|Veri|Kazanc|zarar|veri|kazanc)\b|rozet\(.{0,80}?\.(?:veri|zarar)\b)")
# Geçidin kendisi (`SKSanalDolar.yon(…)` = basılan değerin yönü) sıfırla karşılaştırılabilir: taramadan önce silinir.
YON = re.compile(r"SKSanalDolar\.yon\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\)")
# Tarama körleşmesin: desen bu iki eski biçimi kesin yakalar (vakum kontrolü).
VAKUM_ORNEKLERI = ('rol: $0 > 0 ? .zarar : .metin)', 'mode == "enter" && (netP1x ?? 0) < 0 ? .zarar : .veri',
                   'degerRengi: k.n("al") == nil ? .rdlSoluk : .rdlZarar)', 'return (net >= 0 ? rozet(soz.t("x", "GREEN"), .veri)')

CAPALAR = {
    "SKP11Karnesi.swift": ['ucret: oynandi ? para(sayi(k["ucretP1x"]).map { -$0 }, dil) : bos,'],
    "SKP12Karnesi.swift": ['ucret: oynandi ? para(sayi(z["ucretP1x"]).map { -$0 }, dil) : bos)'],
    "SKP15Karnesi.swift": ['let ucret = k.flatMap { $0.ucretP1x > 0 ? pnl(-$0.ucretP1x, dil) : nil } ?? bos'],
    "SKKalipKarnesi.swift": ['deger: KB.pnl(k.n("al")), degerRengi: KB.renk(k.n("al")))'],
    "SKP08Karnesi.swift": [f'rol: kayipRolu(p1x(s["{a}"]))' for a in
                           ("brutP1x", "cikisUcretiP1x", "kalanBakimP1x", "teminatP1x", "acilisUcretiP1x")]
                          + ["guard let p1x, SKSanalDolar.yon(SKTrainPara.dolar(p1x)) != 0 else { return .soluk }"],
    "SKP05Parcalari.swift": ["cikisRolu: SKP05Sunum.cikisRolu(mode: mode, netYon: tur.netP1x.map { SKSanalDolar.yon(SKTrainPara.dolar($0)) }))",
                             "return netYon < 0 ? .zarar : (netYon == 0 ? .soluk : .veri)"],
    "SKDefterSunum.swift": ["return (SKSanalDolar.yon(SKTrainPara.dolar(net)) >= 0 ?"],
}
# Geçitler: (dosya, işlev imzası, gövdede olması gereken)
GECITLER = [
    ("SKP11Karnesi.swift", "static func para(_ p1x: Double?, _ dil: SKParaDili) -> Hucre", "rol(SKDefterSunum.yonRolu(usd))"),
    ("SKP12Karnesi.swift", "static func para(_ p1x: Double?, _ dil: SKParaDili) -> Hucre", "rol(SKDefterSunum.yonRolu(usd))"),
    ("SKP15Karnesi.swift", "static func pnl(_ p1x: Int, _ dil: SKParaDili) -> Hucre", "rol(SKDefterSunum.yonRolu(usd))"),
    ("SKDefterSunum.swift", "static func yonRolu(_ usd: Double) -> SKDefterRol", "switch SKSanalDolar.yon(usd)"),
]


def yorumsuz(s: str) -> str:
    return re.sub(r"//[^\n]*", "", s)


def govde(s: str, imza: str) -> str | None:
    i = s.find(imza)
    if i < 0:
        return None
    j = s.find("{", i)
    d, k = 0, j
    while k < len(s):
        d += {"{": 1, "}": -1}.get(s[k], 0)
        if d == 0:
            return s[j:k + 1]
        k += 1
    return None


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    dosyalar = sorted(TRAIN.glob("*.swift"))
    if len(dosyalar) < 20:
        yasa["V1"].append(f"Train klasörü okunamadı ({TRAIN}, {len(dosyalar)} dosya)")
    for o in VAKUM_ORNEKLERI:
        if not HAM.search(o):
            yasa["V1"].append(f"B1 deseni eski biçimi görmüyor (körleşti): {o}")
    taranan = 0
    for p in dosyalar:
        metin = yorumsuz(p.read_text(encoding="utf-8"))
        for n, satir in enumerate(metin.splitlines(), 1):
            if "?" in satir:
                taranan += 1
            if HAM.search(YON.sub("YON", satir)):
                yasa["B1"].append(f"{p.name}:{n} para rengi ham işaretten: {satir.strip()[:140]}")
    for ad, capalar in CAPALAR.items():
        p = TRAIN / ad
        if not p.is_file():
            yasa["V1"].append(f"{ad} yok")
            continue
        m = yorumsuz(p.read_text(encoding="utf-8"))
        for c in capalar:
            if m.count(c) != 1:
                yasa["B2"].append(f"{ad}: çapa {m.count(c)} (1 olmalı) — {c[:110]}")
    for ad, imza, ic in GECITLER:
        p = TRAIN / ad
        g = govde(yorumsuz(p.read_text(encoding="utf-8")), imza) if p.is_file() else None
        if g is None:
            yasa["B3"].append(f"{ad}: `{imza}` yok")
        elif ic not in g:
            yasa["B3"].append(f"{ad}: `{imza}` rolü `{ic}` okumuyor")
    if taranan == 0:
        yasa["V1"].append("hiç üçlü işleç taranmadı")
    kirmizi = [(y, m) for y in YASALAR for m in yasa[y]]
    if kirmizi:
        vakum = any(y == "V1" for y, _ in kirmizi)
        for y, m in kirmizi:
            print(f"  ✕ {y} · {m}")
        print(f"{'⚪ ÖLÇÜLEMEDİ' if vakum else '🔴'} sk_karne_basilan_renk_x198: {len(kirmizi)} ihlal")
        return 2 if vakum else 1
    print(f"✅ sk_karne_basilan_renk_x198: B1 {len(dosyalar)} Train dosyası · {taranan} üçlü satır ham işaretsiz · "
          f"B2 {sum(len(c) for c in CAPALAR.values())} çapa · B3 {len(GECITLER)} geçit")
    return 0


if __name__ == "__main__":
    sys.exit(main())
