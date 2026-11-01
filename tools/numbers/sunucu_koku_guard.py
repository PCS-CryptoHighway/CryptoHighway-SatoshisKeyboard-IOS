#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — SUNUCU KÖKÜ TEK KAPIDAN (iOS-KOPRU-18 · 2026-10-01)

═══ NEDEN VAR ══════════════════════════════════════════════════════════════
Paralel Server dalgasına karşı süit `SK_SUNUCU_WORKTREE=<kardeş klasör>` +
`CHW_SERVER=<tam yol>` ile koşulur. 10-01 dalga4 ölçtü: 18 nöbet bu iki
değişkeni DİNLEMİYOR, sunucuyu sabit `~/Documents/CryptoH1/…` yolundan
(→ ana `Server/`) okuyordu. Bu turda tam tarama 68 dosya buldu (18'in
dışındaki 50'si de aynı hastalık; `kazanim_dolabi_icerik` onlardan biri ve
hedef sunucuda gerçekten KIRMIZIYDI). O nöbetlerin "dalgaya karşı yeşil"i
ana sunucunun yeşiliydi — ölçüm değildi.

Onarım: sunucu kökü TEK yerde çözülür — `tools/ortak/sunucu_kok.py`
(`ortak_kok` · `ortak_adaylar`): değişken varsa o kök (köprünün `--yol`
kipi), yoksa bugünkü varsayılan yolu yoluna. Bu nöbet o tek kapının
DELİNMEDİĞİNİ ölçer.

═══ YASALAR ════════════════════════════════════════════════════════════════
  Y0  VAKUM — taranan ağaçta ≥ NOBET_DIBI nöbet ve yardımcının kendisi
      bulunmalı; yoksa ÖLÇÜLEMEDİ (2).
  Y1  SABİT YOL YOK — `tools/**/*.py` KODUNDA (ast: dize sabitleri; yorum ve
      docstring sayılmaz) sunucu deposunun eski adları (CryptoH1 klasörü ·
      CryptoHighwayServer köprü adı) geçemez. `tools/**/*.sh` de taranır
      (`#` yorum satırı hariç). Muaf yalnız iki dosya: yardımcı
      (`tools/ortak/sunucu_kok.py`, varsayılanların TEK evi) ve köprü
      (`tools/ortak/sunucu_koprusu.sh`, adları KURAN betik).
  Y2  KÖK ÇÖZÜLÜR — yardımcının BU ortamda vereceği kök gerçek bir sunucu
      çalışma kopyasıdır (`.git` + `src/`). Değişkensiz: üç varsayılan biçimin
      (ev · kardes · kok) üçü de. Değişkenle: o kök. Çözülmeyen kökle koşan
      nöbetler tek tek "bakamadım" der; bu nöbet bunu tek satırda ÖNCE söyler.
  Y3  KAPI KULLANILIYOR (mandal) — yardımcıyı içe aktaran dosya sayısı
      KAPI_TABANI'nın altına düşemez. Bir nöbet yardımcıyı bırakıp başka bir
      yoldan okumaya dönerse (Y1'in adla yakalayamayacağı bir yol) sayı düşer.
      Sayı yükselirse taban aynı commit'te yükseltilir (bilgi satırı söyler).

⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: tarama kökü yoksa ya da bir dosya ayrıştırılamazsa
  KIRMIZI. Mutasyon sınavı: `tools/numbers/sunucu_koku_mutasyon.py`.
⚠ NE ÖLÇMEZ: bir nöbetin sunucudan NEYİ okuduğunu; yalnız NEREDEN okuduğunu.

Koşum:
    python3 tools/numbers/sunucu_koku_guard.py
    SUNUCU_KOKU_TARAMA=<tools kopyası> python3 …   (mutasyon sınavı için)
"""
from __future__ import annotations

import ast
import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import VARSAYILAN, ortak_adaylar, ortak_kok, ortam_koku  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
TARAMA = Path(os.environ.get("SUNUCU_KOKU_TARAMA") or KOK / "tools")

# Desenler parçalı yazılır: bu dosya da Y1'in taradığı ağaçtadır ve muaf
# DEĞİLDİR — kendi deseni kendi kodunda tam ad olarak geçerse kendini yakar.
YASAK_ADLAR = ("Crypto" + "H1", "CryptoHighway" + "Server")
MUAF = {"ortak/sunucu_kok.py", "ortak/sunucu_koprusu.sh"}
NOBET_DIBI = 200
KAPI_TABANI = 120         # 2026-11-01 · 544-c: ölçüm 120 (ilk ölçüm 68, 2026-10-01 iOS-KOPRU-18;
                          # sayı yükseldikçe taban yükseltilmemişti → M8 kaçıyordu)
KESIF = "sys.exit(" + "main())"


def dosyalar(uzanti: str) -> list[Path]:
    out = []
    for p in sorted(TARAMA.rglob(f"*.{uzanti}")):
        parcalar = p.relative_to(TARAMA).parts
        if "__pycache__" in parcalar or any(s.startswith(".") for s in parcalar[:-1]):
            continue
        out.append(p)
    return out


def docstring_dugumleri(agac: ast.AST) -> set[int]:
    """İfade-cümlesi olarak duran dizeler (modül/sınıf/fonksiyon docstring'i ve
    kod arasındaki üç-tırnak notları) yorumdur: kodun okuduğu bir yol değildir."""
    ids = set()
    for d in ast.walk(agac):
        if isinstance(d, ast.Expr) and isinstance(d.value, ast.Constant) and isinstance(d.value.value, str):
            ids.add(id(d.value))
    return ids


def py_ihlalleri(p: Path) -> tuple[list[str], bool]:
    rel = p.relative_to(TARAMA).as_posix()
    metin = p.read_text(encoding="utf-8", errors="replace")
    try:
        agac = ast.parse(metin)
    except SyntaxError as e:
        return [f"{rel}:{e.lineno} AYRIŞTIRILAMADI — taranamayan dosya temiz sayılmaz"], False
    yorum = docstring_dugumleri(agac)
    ihlal = []
    for d in ast.walk(agac):
        if isinstance(d, ast.Constant) and isinstance(d.value, str) and id(d) not in yorum:
            for ad in YASAK_ADLAR:
                if ad in d.value:
                    ihlal.append(f"{rel}:{d.lineno} sabit sunucu yolu `{d.value[:70]}`")
                    break
    kapi = any(isinstance(d, ast.ImportFrom) and d.module == "sunucu_kok" for d in ast.walk(agac))
    return ihlal, kapi


def sh_ihlalleri(p: Path) -> list[str]:
    rel = p.relative_to(TARAMA).as_posix()
    out = []
    for i, satir in enumerate(p.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
        if satir.lstrip().startswith("#"):
            continue
        if any(ad in satir for ad in YASAK_ADLAR):
            out.append(f"{rel}:{i} sabit sunucu yolu `{satir.strip()[:70]}`")
    return out


def nobet_mi(metin: str) -> bool:
    """`nobetler.sh`in mekanik tanımı: docstring'i atılmış kodda `#` ÖNCESİNDE
    keşif deseni. Süzgeç `tools/ortak/kod-suz.awk`ın satır satır aynısıdır
    (üç-tırnak sayısı tekse blok durumu değişir, çiftse satır atılır)."""
    icerde = False
    for satir in metin.splitlines():
        toplam = satir.count('"' * 3) + satir.count("'" * 3)
        if icerde:
            if toplam % 2 == 1:
                icerde = False
            continue
        if toplam % 2 == 1:
            icerde = True
            continue
        if toplam >= 2:
            continue
        if KESIF in satir.split("#", 1)[0]:
            return True
    return False


def sunucu_mu(p: Path) -> bool:
    return (p / ".git").exists() and (p / "src").is_dir()


def main() -> int:
    if not TARAMA.is_dir():
        print(f"🔴 SUNUCU KÖKÜ ÖLÇÜLEMEDİ: tarama kökü yok ({TARAMA}) — temiz DEĞİL")
        return 2

    # ── Y2 KÖK ÇÖZÜLÜR (yardımcı ortam değişkeni çözülmezse burada 2 ile çıkar)
    ortam = ortam_koku()
    if ortam:
        kok = ortak_kok()
        sinanan = {ortam[1]: kok}
    else:
        ortak_adaylar("ev", "kardes", "kok")
        sinanan = {b: VARSAYILAN[b] for b in ("ev", "kardes", "kok")}
    y2 = [f"Y2 {ad} → {yol} sunucu çalışma kopyası DEĞİL (.git + src/ yok) — "
          f"bu kökle koşan nöbetler ölçemez (önce `bash tools/ortak/sunucu_koprusu.sh`)"
          for ad, yol in sinanan.items() if not sunucu_mu(yol)]

    # ── Y0 VAKUM
    pyler = dosyalar("py")
    nobet = [p for p in pyler if nobet_mi(p.read_text(encoding="utf-8", errors="replace"))]
    yardimci_var = (TARAMA / "ortak/sunucu_kok.py").is_file()
    if len(nobet) < NOBET_DIBI or not yardimci_var:
        print(f"🔴 SUNUCU KÖKÜ ÖLÇÜLEMEDİ (Y0 VAKUM): {len(nobet)} nöbet (dip {NOBET_DIBI}) · "
              f"yardımcı {'var' if yardimci_var else 'YOK'} — tarama daralmış, temiz DEĞİL")
        return 2

    # ── Y1 SABİT YOL YOK · Y3 KAPI KULLANILIYOR
    ihlal, kapi = [], 0
    kendi = Path(__file__).name
    for p in pyler:
        rel = p.relative_to(TARAMA).as_posix()
        if rel in MUAF:
            continue
        i, k = py_ihlalleri(p)
        ihlal += i
        if k and p.name != kendi:
            kapi += 1
    shler = [p for p in dosyalar("sh") if p.relative_to(TARAMA).as_posix() not in MUAF]
    for p in shler:
        ihlal += sh_ihlalleri(p)
    y3 = []
    if kapi < KAPI_TABANI:
        y3.append(f"Y3 yardımcıyı içe aktaran {kapi} dosya, taban {KAPI_TABANI} — "
                  f"bir nöbet tek kapıyı bırakmış (hangi yoldan okuyor?)")

    hatalar = [f"Y1 {x}" for x in ihlal] + y2 + y3
    if hatalar:
        print(f"🔴 SUNUCU KÖKÜ KIRMIZI — {len(hatalar)} ihlal")
        for h in hatalar[:40]:
            print(f"  ✕ {h}")
        if len(hatalar) > 40:
            print(f"  … +{len(hatalar) - 40}")
        return 1
    if kapi > KAPI_TABANI:
        print(f"  ⓘ TABAN YÜKSELTİLEBİLİR: {kapi} dosya tek kapıdan okuyor > KAPI_TABANI {KAPI_TABANI}")
    kok_ad = Path(os.path.realpath(next(iter(sinanan.values())))).name
    print(f"✅ SUNUCU KÖKÜ TEK KAPIDAN — {kapi} dosya yardımcıdan okuyor · "
          f"{len(pyler) + len(shler)} dosya tarandı ({len(nobet)} nöbet) · 0 sabit yol · kök {kok_ad}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
