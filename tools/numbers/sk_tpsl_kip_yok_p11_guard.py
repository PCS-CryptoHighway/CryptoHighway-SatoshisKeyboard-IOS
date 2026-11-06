#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — eski build tuzağı: P11 sabitleri App Store build'ini P01/P05 kipine sokmaz (P11-PLAN §3 ders 9 · §4 S7 · KARAR 149)

P11 `tp-sl-tur` kalıbının üçüncü dersidir. iOS kipi SABİTLERDEN tanır: `TP_SL_MIN/MAX/ADIM` → P01 kipi (iki kaydırıcı,
`{tpAtr, slAtr}` gövdesi), `FLAG_MS` → P05 kipi. P11 bu adları taşırsa ESKİ build onu P01 kipiyle çizer ve Server'ın
reddedeceği gövdeyi yollar (kırık ekran). P11 bu yüzden `STOP_*` · `TP_KAT` · `IVLER` adlarını taşır; eski build `nil`
kipine düşer → `SKTpSlKipYok` (dürüst boş hâl, START yok).

  K1  KAYNAK    — eski build'in (`ESKI_BUILD`, TestFlight/App Store tabanı) `kip` gövdesi git'ten okunur; tetikleyen sabit
                  adları (`s["…"]`) oradan çıkarılır (elle liste yok).
  K2  ADLAR     — P11 sabit adları (planın sözleşme listesi `sk_p11_sabit_adlari.txt` + Server `dersler/p11.json` VARSA) eski
                  tetikleyicilerle kesişmez; `SERIES` + `SYMS` birlikte yok (Server `sunucuAcar`, d1 K3).
  K3  DAVRANIŞ  — eski `kip` gövdesi swiftc'de AYNEN derlenir (yalnız `baglam.ders.sabitler` girdisi parametre olur):
                  P11 sabitleri → `nil`; Server'ın gerçek P01 sabitleri → `.p01`, P05 → `.p05` (sınav kör değil).
  K4  BOŞ HÂL   — bugünkü `SKKalipTpSlTur` `kip == nil` iken `SKTpSlKipYok` çizer (bağ kopmasın).
  V   VAKUM     — git/Server/swiftc yoksa ÖLÇÜLEMEDİ (2).
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = Path(os.environ.get("SK_TRAIN_KOK") or BURASI.parents[1])
GIT_KOK = BURASI.parents[1]
sys.path.insert(0, str(BURASI.parent / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

ESKI_BUILD = "94131ba0"   # TF 2014 tabanı (P11-PLAN S-P11-3 «eski build karesi»)
KALIP = "CryptoHighway/SK/Train/Kalip/SKKalipTpSlTur.swift"
# Mutasyon kopyasında (`SK_TRAIN_KOK/tools/numbers/…`) varsa o, yoksa buradaki.
ADLAR = next((p for p in (KOK / "tools/numbers/sk_p11_sabit_adlari.txt", BURASI / "sk_p11_sabit_adlari.txt") if p.is_file()),
             BURASI / "sk_p11_sabit_adlari.txt")
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
KIP_BAS = "    private var kip: Kip? {\n"


def kip_govdesi(kaynak: str) -> str | None:
    i = kaynak.find(KIP_BAS)
    if i < 0:
        return None
    j = kaynak.find("\n    }\n", i)
    return None if j < 0 else kaynak[i + len(KIP_BAS):j + 1]


def sabitler(yol: Path) -> dict | None:
    try:
        return json.loads(yol.read_text(encoding="utf-8"))["sabitler"]
    except (OSError, KeyError, ValueError):
        return None


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("K1", "K2", "K3", "K4", "V")}
    eski = subprocess.run(["git", "-C", str(GIT_KOK), "show", f"{ESKI_BUILD}:{KALIP}"], capture_output=True, text=True)
    govde = kip_govdesi(eski.stdout) if eski.returncode == 0 else None
    if govde is None:
        yasa["V"].append(f"eski build `kip` gövdesi okunamadı ({ESKI_BUILD}:{KALIP})")
    tetik = sorted(set(re.findall(r's\["([A-Z0-9_]+)"\]', govde or "")))
    if govde is not None and not {"TP_SL_MIN", "FLAG_MS"} <= set(tetik):
        yasa["K1"].append(f"eski build tetikleyicileri beklenen P01/P05 adlarını taşımıyor: {tetik}")

    if not ADLAR.is_file():
        yasa["V"].append(f"yok: {ADLAR}")
    plan_adlari = [a.strip() for a in ADLAR.read_text(encoding="utf-8").split("\n")
                   if a.strip() and not a.startswith("#")] if ADLAR.is_file() else []
    srv = ortak_kok()
    p01, p05 = sabitler(srv / "src/content/sk/train/dersler/p01.json"), sabitler(srv / "src/content/sk/train/dersler/p05.json")
    if p01 is None or p05 is None:
        yasa["V"].append(f"Server p01/p05 sabitleri okunamadı ({srv})")
    p11 = sabitler(srv / "src/content/sk/train/dersler/p11.json")   # C-P11 inene dek yok → yalnız plan listesi
    kumeler = {"plan": set(plan_adlari)}
    if p11 is not None:
        kumeler["Server p11.json"] = set(p11)
    for ad, k in kumeler.items():
        if k & set(tetik):
            yasa["K2"].append(f"{ad}: eski build'i P01/P05 kipine sokan ad var: {sorted(k & set(tetik))}")
        if {"SERIES", "SYMS"} <= k:
            yasa["K2"].append(f"{ad}: `SERIES` + `SYMS` birlikte (Server P11'i sunucu-açar sayar)")
    if p11 is not None and set(p11) - set(plan_adlari):
        print(f"ⓘ Server p11.json planda olmayan sabit taşıyor: {sorted(set(p11) - set(plan_adlari))} (K2 yine sınandı)")

    simdi = (KOK / KALIP).read_text(encoding="utf-8") if (KOK / KALIP).is_file() else ""
    if not re.search(r"case\s+nil\s*:\s*SKTpSlKipYok\(\)|if\s+kip\s*==\s*nil[^\n]*\n[^\n]*SKTpSlKipYok\(\)|"
                     r"\?\?\s*AnyView\(SKTpSlKipYok\(\)\)|else\s*\{\s*SKTpSlKipYok\(\)", simdi) \
            or "private struct SKTpSlKipYok: View" not in simdi:
        yasa["K4"].append(f"{KALIP}: `kip == nil` → `SKTpSlKipYok()` bağı bulunamadı")

    if not yasa["V"]:
        def swift_sozluk(d: dict) -> str:
            satir = []
            for a, v in sorted(d.items()):
                x = v.get("deger") if isinstance(v, dict) else v
                satir.append(f'"{a}": D(deger: V(sayi: {float(x)!r}))' if isinstance(x, (int, float)) and not isinstance(x, bool)
                             else f'"{a}": D(deger: V(sayi: nil))')
            return "[" + ", ".join(satir) + "]" if satir else "[:]"
        p11_sozluk = p11 if p11 is not None else {a: {"deger": 1} for a in plan_adlari}
        kod = f"""import Foundation
struct V {{ let sayi: Double? }}
struct D {{ let deger: V }}
struct Izgara: Equatable {{ let degerler: [Double]; let varsayilan: Int; let adim: Double }}
enum Kip {{ case p01(Izgara); case p05 }}
func kip(_ s: [String: D]) -> Kip? {{
{govde.replace("let s = baglam.ders.sabitler", "_ = 0")}}}
func ad(_ k: Kip?) -> String {{ switch k {{ case .p01?: return "p01"; case .p05?: return "p05"; case nil: return "nil" }} }}
print(ad(kip({swift_sozluk(p11_sozluk)})), ad(kip({swift_sozluk(p01)})), ad(kip({swift_sozluk(p05)})))
"""
        with tempfile.TemporaryDirectory() as t:
            (Path(t) / "main.swift").write_text(kod, encoding="utf-8")
            try:
                r = subprocess.run(["xcrun", "swiftc", str(Path(t) / "main.swift"), "-o", str(Path(t) / "k")],
                                   capture_output=True, text=True, env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR}, timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V"].append(f"swiftc koşmadı: {e}")
                r = None
            if r is not None and r.returncode != 0:
                yasa["K3"].append("eski kip derlenmedi: " + " ".join(l for l in r.stderr.split("\n") if "error" in l)[:400])
            elif r is not None:
                cikti = subprocess.run([str(Path(t) / "k")], capture_output=True, text=True, timeout=60).stdout.split()
                if cikti != ["nil", "p01", "p05"]:
                    yasa["K3"].append(f"eski build kipi (P11 · P01 · P05) = {cikti}, beklenen ['nil', 'p01', 'p05']")

    if yasa["V"]:
        print("⚠️ sk_tpsl_kip_yok_p11 ÖLÇÜLEMEDİ:\n  " + "\n  ".join(yasa["V"]))
        return 2
    kirmizi = [f"{k}: {m}" for k in ("K1", "K2", "K3", "K4") for m in yasa[k]]
    if kirmizi:
        print("🔴 sk_tpsl_kip_yok_p11:\n  " + "\n  ".join(kirmizi))
        return 1
    print(f"✅ sk_tpsl_kip_yok_p11: eski build {ESKI_BUILD} tetikleyicileri {tetik} · P11 adları ({', '.join(kumeler)}) kesişmez"
          f" · swiftc eski kip P11 → nil · P01 → p01 · P05 → p05 · boş hâl SKTpSlKipYok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
