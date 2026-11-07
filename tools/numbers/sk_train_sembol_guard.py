#!/usr/bin/env python3
"""TRAIN PİYASA SEMBOLÜ NÖBETİ — P09 pencere bulgusu 1 (555 ölçtü, orkestra 938ef051, 2026-11-02)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 P09 grafiği her istekte 400 alıyordu: `SKKalipRejim` ders sabiti `SYM`i («BTCUSDT») ham geçiriyordu; Server
 `/market/klines` yalnız `ILAN_EDILEN_COINLER` (BTC · ETH · SOL · JUP · PAXG) kabul eder (`klines.schema.ts`
 `z.enum`). P04 `SKTerminalBeslemeSaati.temizle` ile geçiriyordu. Bugünün API günlüğü: BTCUSDT 75 istek, 75 × 400.
 Bu nöbet Train'de PİYASA çağrısına (`SKTrainGrafigi(sembol:)` · `SKIkiPlanKosuGrafigi(sembol:)` ·
 `SKPiyasaServisi.ortak.klines/markKlines(sembol:)`) giren her sembol ifadesini sayar: ya `temizle(...)`, ya ilan
 edilen coin literali, ya da temizlenmiş kaynağı çapalı bir ad. Başka her şey kırmızı.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  S1 TEMİZ — her piyasa çağrısının sembol ifadesi: `SKTerminalBeslemeSaati.temizle(` · `"<coin>"` literali ·
     izinli ad (dosya başına; tanım satırı çapalı). Ham `sabitler["SYM"]`/`"...USDT"` literali kırmızı.
  S2 SERVER — Server `ILAN_EDILEN_COINLER` = BTC · ETH · SOL · JUP · PAXG, `klines.schema.ts` `symbol`
     `z.enum(ILAN_EDILEN_COINLER` ile; iOS literalleri bu kümenin içinde.
  S3 TEMİZLE — `SKTerminalBeslemeSaati.temizle` «USDT» ve «USD» ekini düşürür (tek yer).
  V1 VAKUM — kaynaklar okunur, çağrı sayısı ≥ 8, Server kökü çözülür; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_train_sembol_guard.py · Mutasyon: `sk_train_sembol_mutasyon.py` (nöbet değildir).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
sys.path.insert(0, str(BURASI.parent / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
TRAIN = KOK / "CryptoHighway/SK/Train"
BESLEME = KOK / "CryptoHighway/SK/Terminal/SKTerminalBesleme.swift"
COINLER = ("BTC", "ETH", "SOL", "JUP", "PAXG")
YASALAR = ("S1", "S2", "S3", "V1")
CAGRI = re.compile(r"(?:SKTrainGrafigi|SKIkiPlanKosuGrafigi)\(sembol:\s*(?P<a>[^,\n]+?),|"
                   r"SKPiyasaServisi\.ortak\.(?:klines|markKlines)\(sembol:\s*(?P<b>[^,\n]+?),")
# İzinli adlar: (dosya, ifade) → tanım çapaları [(dosya, tam metin)] — hepsi `temizle` ile biter.
IZIN: dict[tuple[str, str], list[tuple[str, str]]] = {
    ("Kalip/SKKalipRejim.swift", "s"): [("Kalip/SKKalipRejim.swift", 'sabitler["SYM"]?.deger ?? .yok { return SKTerminalBeslemeSaati.temizle(s) }')],
    ("Kalip/SKKalipBolge.swift", "s"): [("Kalip/SKKalipBolge.swift", "        return SKTerminalBeslemeSaati.temizle(s)\n")],
    ("Kalip/SKKalipTasfiye.swift", "k.taban"): [("Kalip/SKKalipTasfiye.swift", "taban = SKTerminalBeslemeSaati.temizle(sym)")],
    ("SKP06Parcalari.swift", "sembol"): [("SKP06Parcalari.swift", "let sembol = SKTerminalBeslemeSaati.temizle(g.plan.sembol)")],
    ("Kalip/SKKalipZamanaYayma.swift", "sembol"): [("Kalip/SKKalipZamanaYayma.swift", "let sembol = SKTerminalBeslemeSaati.temizle(g.plan.sembol)")],
    # I-P14b kare 3 (P06 kare 3 emsali): grafik sembolü sunucunun planından, temizlenmiş.
    ("SKP14Kosu.swift", "sembol"): [("SKP14Kosu.swift", "let sembol = SKTerminalBeslemeSaati.temizle(g.plan.sembol)")],
    # P03: grafik sembolü sekme/çağrı/izleme satırlarından türetilir; üçü de temizlenmiş.
    ("Kalip/SKKalipCagri.swift", "s"): [("Kalip/SKKalipCagri.swift", "SKP03Sunum.grafikSembolu(cagri: kararBekleyen.map { SKTerminalBeslemeSaati.temizle($0.sembol) }"),
                                       ("Kalip/SKKalipCagri.swift", 'return s.split(separator: ",").map { SKTerminalBeslemeSaati.temizle(String($0)) }'),
                                       ("SKP03Parcalari.swift", "Satir(sembol: SKTerminalBeslemeSaati.temizle(s.sembol),")],
    # P03 DEBUG önizleme: çağıran temizlenmiş `semboller`i verir.
    ("SKP03Parcalari.swift", "s"): [("SKP03Parcalari.swift", "enum SKP03Onizleme {"),
                                   ("Kalip/SKKalipCagri.swift", 'return s.split(separator: ",").map { SKTerminalBeslemeSaati.temizle(String($0)) }')],
}
# Tüketici: sembolü çağıranlar verir (yukarıda sayılır).
ATLA = {"SKTrainGrafigi.swift"}


def oku(p: Path) -> str:
    return p.read_text(encoding="utf-8") if p.is_file() else ""


def yorumsuz(k: str) -> str:
    return re.sub(r"//[^\n]*", "", k)


def s1(yasa: dict[str, list[str]]) -> int:
    sayi = 0
    for p in sorted(TRAIN.rglob("*.swift")):
        rel = str(p.relative_to(TRAIN))
        if rel in ATLA:
            continue
        kod = yorumsuz(oku(p))
        for m in CAGRI.finditer(kod):
            ifade = (m.group("a") or m.group("b") or "").strip()
            sayi += 1
            satir = kod[:m.start()].count("\n") + 1
            if ifade.startswith("SKTerminalBeslemeSaati.temizle("):
                continue
            lit = re.fullmatch(r'"([A-Z]+)"', ifade)
            if lit:
                if lit.group(1) not in COINLER:
                    yasa["S1"].append(f"{rel}:{satir} piyasa çağrısına ilan dışı literal `{ifade}` (Server 400)")
                continue
            capalar = IZIN.get((rel, ifade))
            if not capalar:
                yasa["S1"].append(f"{rel}:{satir} piyasa çağrısına HAM sembol `{ifade}` (temizle yok, izin listesinde yok)")
                continue
            for dosya, metin in capalar:
                if metin not in oku(TRAIN / dosya):
                    yasa["S1"].append(f"{rel}:{satir} `{ifade}` izinli ama kaynağı temizlenmiyor: `{metin[:60]}` ({dosya})")
    return sayi


def s2(yasa: dict[str, list[str]], sunucu: Path) -> None:
    cfg = oku(sunucu / "src/features/market/coin-kapsami.ts")
    m = re.search(r"export const ILAN_EDILEN_COINLER = \[([^\]]*)\] as const;", cfg)
    liste = tuple(re.findall(r"'([A-Z]+)'", m.group(1))) if m else ()
    if liste != COINLER:
        yasa["S2"].append(f"Server ILAN_EDILEN_COINLER {liste} ≠ nöbetin kümesi {COINLER}")
    sema = oku(sunucu / "src/features/market/klines.schema.ts")
    if "z.enum(ILAN_EDILEN_COINLER" not in sema:
        yasa["S2"].append("Server klines.schema.ts `symbol` ILAN_EDILEN_COINLER enum'uyla sınırlı değil (nöbetin dayanağı düştü)")


def s3(yasa: dict[str, list[str]]) -> None:
    b = oku(BESLEME)
    if '.replacingOccurrences(of: "USDT", with: "")' not in b or '.replacingOccurrences(of: "USD", with: "")' not in b:
        yasa["S3"].append("`SKTerminalBeslemeSaati.temizle` USDT/USD ekini düşürmüyor")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    try:
        sunucu = ortak_kok("ev")
    except SystemExit:
        print("⚪ ÖLÇÜLEMEDİ — Server kökü çözülemedi")
        return 2
    if not TRAIN.is_dir() or not BESLEME.is_file():
        print("⚪ V1 kaynak yok")
        return 2
    n = s1(yasa)
    if n < 8:
        yasa["V1"].append(f"piyasa çağrısı {n} bulundu (≥ 8 beklenir) — desen çürümüş")
    s2(yasa, sunucu)
    s3(yasa)
    if yasa["V1"]:
        for s in yasa["V1"]:
            print(f"⚪ V1 {s}")
        print("⚪ ÖLÇÜLEMEDİ — sk_train_sembol_guard")
        return 2
    kirmizi = [(y, s) for y in YASALAR for s in yasa[y]]
    if kirmizi:
        for y, s in kirmizi:
            print(f"🔴 {y} {s}")
        print(f"🔴 sk_train_sembol_guard — {len(kirmizi)} ihlal")
        return 1
    print(f"✅ sk_train_sembol_guard — {n} piyasa çağrısı temiz (temizle · ilan edilen literal · çapalı ad) · Server {'·'.join(COINLER)} · temizle USDT/USD (S1 S2 S3 V1)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
