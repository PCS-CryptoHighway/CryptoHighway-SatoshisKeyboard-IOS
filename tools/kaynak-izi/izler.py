#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
KAYNAK İZİ — ortak okuyucu + ⓘ tablosu üreticisi (DERSLER KARAR 13, 2026-09-25)

═══ NE ═══════════════════════════════════════════════════════════════════════
Kaynak izi kaydının TEK evi Server'dır (`src/content/sk/kaynak-izi/kayit.json`,
orkestra kararı 4). Bu modül:
  · kaydı sunucu köprüsünün gösterdiği kökten okur
    (`bash tools/ortak/sunucu_koprusu.sh --yol`; paralel sunucu dalı için
    `SK_SUNUCU_WORKTREE=<kardeş klasör>`),
  · kaydın `kullanim` satırlarından OYUNCUNUN GÖRDÜĞÜ iOS yerlerini ayırır,
  · ⓘ sayfası satırlarını (`SK/Bilgi/icerik/*.icerik.json:satır`) sayfa
    kimliğine çevirir ve sayfa → kod tablosunu Swift'e YAZAR:
        CryptoHighway/SK/KaynakIzi/SKKaynakIziSayfalari.swift
  · Swift yüzeyine elle bağlanan kayıtların defterini (`baglar.tsv`) okur.

Üretim:  python3 tools/kaynak-izi/izler.py --yaz
Nöbet :  tools/numbers/kaynak_izi_guard.py (tablo ↔ kayıt eşitliği dahil)

⚠ Bu dosya nöbet DEĞİLDİR (dosya yazar); koşucunun keşif deseni bilerek
  tek parça yazılmaz.
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KOPRU = KOK / "tools" / "ortak" / "sunucu_koprusu.sh"
KAYIT_REL = Path("src/content/sk/kaynak-izi/kayit.json")
TABLO = KOK / "CryptoHighway" / "SK" / "KaynakIzi" / "SKKaynakIziSayfalari.swift"
BAGLAR = Path(__file__).with_name("baglar.tsv")
BAGSIZ = Path(__file__).with_name("bagsiz.tsv")
BILGI_ONEK = "IOS/CryptoHighway/SK/Bilgi/icerik/"
SAYFA_BASI = re.compile(r'^  "([^"]+)": \{\s*$')
GORUNMEZ = "görünmez"


def sunucu_koku() -> tuple[Path | None, str]:
    """Köprünün `--yol` kipi. (kök, hata) — kök yoksa hata metni dolu."""
    if not KOPRU.is_file():
        return None, f"köprü yok: {KOPRU.relative_to(KOK)}"
    r = subprocess.run(["bash", str(KOPRU), "--yol"], capture_output=True, text=True,
                       env=os.environ.copy())
    if r.returncode != 0:
        return None, (r.stderr or r.stdout).strip() or f"köprü çıkış {r.returncode}"
    return Path(r.stdout.strip()), ""


def kayit_oku() -> tuple[dict | None, str]:
    kok, hata = sunucu_koku()
    if kok is None:
        return None, hata
    yol = kok / KAYIT_REL
    if not yol.is_file():
        return None, f"kayıt yok: {kok.name}/{KAYIT_REL}"
    try:
        return json.loads(yol.read_text(encoding="utf-8")), ""
    except (OSError, json.JSONDecodeError) as e:
        return None, f"kayıt okunamadı: {e}"


def gorunen_ios(kayit: dict) -> list[dict]:
    """Oyuncunun gördüğü iOS kullanımları: `IOS/` altında, yeri 'görünmez' değil.
    Her öğe: {kod, dosya, satir, yer}."""
    out = []
    for r in kayit.get("kayitlar", []):
        for u in r.get("kullanim") or []:
            dosya = u.get("dosya") or ""
            yer = (u.get("oyuncu_gordugu_yer") or "").strip()
            if not dosya.startswith("IOS/") or yer.lower().startswith(GORUNMEZ):
                continue
            out.append({"kod": r["kod"], "dosya": dosya, "satir": u.get("satir"), "yer": yer})
    return out


def sayfa_bul(dosya: str, satir) -> str | None:
    """`IOS/…/icerik/x.icerik.json` + satır → o satırı kapsayan sayfa kimliği."""
    if not dosya.startswith(BILGI_ONEK) or not isinstance(satir, int):
        return None
    yol = KOK / dosya[len("IOS/"):]
    try:
        satirlar = yol.read_text(encoding="utf-8").splitlines()
    except OSError:
        return None
    if satir < 1 or satir > len(satirlar):
        return None
    for i in range(satir - 1, -1, -1):
        m = SAYFA_BASI.match(satirlar[i])
        if m:
            return m.group(1)
    return None


def sayfa_tablosu(kayit: dict) -> tuple[dict[str, list[str]], list[dict]]:
    """(sayfa → kodlar, çözülemeyen ⓘ kullanımları). Kod sırası: sayfadaki ilk
    geçiş satırı, sonra kod — üretim her koşuda aynı baytı verir."""
    ilk: dict[str, dict[str, int]] = {}
    cozulmeyen = []
    for u in gorunen_ios(kayit):
        if not u["dosya"].startswith(BILGI_ONEK):
            continue
        s = sayfa_bul(u["dosya"], u["satir"])
        if s is None:
            cozulmeyen.append(u)
            continue
        onceki = ilk.setdefault(s, {}).get(u["kod"])
        if onceki is None or u["satir"] < onceki:
            ilk[s][u["kod"]] = u["satir"]
    tablo = {s: [k for k, _ in sorted(d.items(), key=lambda kv: (kv[1], kv[0]))]
             for s, d in sorted(ilk.items())}
    return tablo, cozulmeyen


def swift_uret(kayit: dict) -> str:
    tablo, _ = sayfa_tablosu(kayit)
    bag = sum(len(v) for v in tablo.values())
    satirlar = [
        "//",
        "//  SKKaynakIziSayfalari.swift",
        "//  CryptoHighway · Satoshi's Keyboard · KAYNAK İZİ · ⓘ sayfası → iz kodları",
        "//",
        "//  ⚠ ÜRETİLDİ — ELLE DÜZENLENMEZ. Üretici: `python3 tools/kaynak-izi/izler.py --yaz`",
        "//    Kaynak: Server `src/content/sk/kaynak-izi/kayit.json` (sürüm "
        f"{kayit.get('surum')}), kaydın `kullanim` satırlarından",
        "//    oyuncunun gördüğü ⓘ satırları. `kaynak_izi_guard` bu dosyayı kayda karşı",
        "//    yeniden üretir; bir bayt farkı KIRMIZIDIR.",
        f"//  {len(tablo)} sayfa · {bag} kod bağı.",
        "//",
        "",
        "enum SKKaynakIziSayfalari {",
        "    static let tablo: [String: [String]] = [",
    ]
    for s, kodlar in tablo.items():
        liste = ", ".join(f'"{k}"' for k in kodlar)
        satirlar.append(f'        "{s}": [{liste}],')
    satirlar += [
        "    ]",
        "",
        "    /// Sayfanın SOURCE TRACE bölümündeki kodlar; yoksa boş (bölüm çizilmez).",
        "    static func kodlar(_ sayfa: String) -> [String] { tablo[sayfa] ?? [] }",
        "}",
        "",
    ]
    return "\n".join(satirlar)


def baglar_oku() -> tuple[list[dict], list[str]]:
    """`baglar.tsv`: kod · kayıttaki dosya · kayıttaki satır · Swift dosyası · not.
    (satırlar, biçim hataları)."""
    satirlar, hatalar = [], []
    if not BAGLAR.is_file():
        return [], [f"defter yok: {BAGLAR.relative_to(KOK)}"]
    for i, ham in enumerate(BAGLAR.read_text(encoding="utf-8").splitlines(), 1):
        if not ham.strip() or ham.lstrip().startswith("#"):
            continue
        p = ham.split("\t")
        if len(p) < 4 or not p[2].strip().isdigit():
            hatalar.append(f"baglar.tsv:{i} biçim bozuk")
            continue
        satirlar.append({"kod": p[0].strip(), "dosya": p[1].strip(), "satir": int(p[2]),
                         "swift": p[3].strip(), "not": p[4].strip() if len(p) > 4 else "",
                         "no": i})
    return satirlar, hatalar


def bagsiz_oku() -> tuple[dict, list[str]]:
    """`bagsiz.tsv`: kod · kayıttaki dosya · kayıttaki satır · gerekçe.
    ({(kod, dosya, satir): gerekçe}, biçim hataları)."""
    out, hatalar = {}, []
    if not BAGSIZ.is_file():
        return {}, [f"defter yok: {BAGSIZ.relative_to(KOK)}"]
    for i, ham in enumerate(BAGSIZ.read_text(encoding="utf-8").splitlines(), 1):
        if not ham.strip() or ham.lstrip().startswith("#"):
            continue
        p = ham.split("\t")
        if len(p) < 4 or not p[2].strip().isdigit() or not p[3].strip():
            hatalar.append(f"bagsiz.tsv:{i} biçim bozuk (gerekçe boş olamaz)")
            continue
        out[(p[0].strip(), p[1].strip(), int(p[2]))] = p[3].strip()
    return out, hatalar


def _yaz() -> int:
    kayit, hata = kayit_oku()
    if kayit is None:
        print(f"🔴 kayıt okunamadı — {hata}")
        return 1
    tablo, cozulmeyen = sayfa_tablosu(kayit)
    TABLO.parent.mkdir(parents=True, exist_ok=True)
    TABLO.write_text(swift_uret(kayit), encoding="utf-8")
    print(f"✅ yazıldı: {TABLO.relative_to(KOK)} · {len(tablo)} sayfa · "
          f"{sum(len(v) for v in tablo.values())} bağ · çözülemeyen ⓘ satırı {len(cozulmeyen)}")
    for u in cozulmeyen:
        print(f"   · {u['kod']} {u['dosya']}:{u['satir']}")
    return 0


if __name__ == "__main__":
    if "--yaz" in sys.argv[1:]:
        _cikis = _yaz()
    else:
        print(__doc__)
        _cikis = 0
    sys.exit(_cikis)
