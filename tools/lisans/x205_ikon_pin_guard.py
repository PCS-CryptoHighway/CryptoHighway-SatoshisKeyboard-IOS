#!/usr/bin/env python3
"""X205 UZAK İKON SABİT COMMIT'TE (2026-11-13) · mutasyon: x205_ikon_pin_mutasyon.py

Kök: `CoinIconService` coin ikonlarını jsDelivr'den `spothq/cryptocurrency-icons@master` ile çekiyordu;
dal adı içerik habersiz değişebilir (aynı adres, başka bayt). Artık sabit commit'e bağlı ve lisans
kaydında (`tools/lisans/kayit.json › uzak`, üreteç `sabit.json › uzak`'tan) kaynak satırı var.

P1 DAL ADI YOK. Uygulama Swift kaynağında (yorumlar hariç) her CDN/ham GitHub adresi
   (`cdn.jsdelivr.net/gh/…`, `raw.githubusercontent.com/…`, `unpkg.com/…`) 40 haneli commit'e bağlı:
   `@master` · `@main` · `@latest` · etiketsiz `gh/<o>/<r>/` · `/<o>/<r>/master/` 🔴.
P2 KOD = KAYIT. `CoinIconService.base` adresi kayıttaki `uzak` satırının `adres`i ile birebir aynı,
   adresteki commit = satırın `commit`i; satır `CC0-1.0`, `nerede` = CoinIconService.
V1 ÖLÇÜLEBİLİRLİK. CoinIconService ve kayıt okunur, taranan CDN adresi ≥ 1; değilse ⚪ (çıkış 2).

Kök: `SK_X205_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import json
import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X205_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
SERVIS_REL = "CryptoHighway/Service/CoinIcon/CoinIconService.swift"
KAYIT = KOK / "tools" / "lisans" / "kayit.json"
YASALAR = ("P1", "P2", "V1")
ADRES = re.compile(r"https?://(?:cdn\.jsdelivr\.net/gh|raw\.githubusercontent\.com|unpkg\.com)/[^\s\"')\\]+")
SHA = re.compile(r"^[0-9a-f]{40}$")


def yorumsuz(s: str) -> str:
    """`//` satır ve `/* */` blok yorumlarını boşlukla örter (dize içindeki `//` korunur)."""
    out, i, n, dize = [], 0, len(s), False
    while i < n:
        c = s[i]
        if dize:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(s[i + 1]); i += 2; continue
            if c == '"' or c == "\n":
                dize = False
            i += 1
        elif c == '"':
            dize = True; out.append(c); i += 1
        elif s.startswith("//", i):
            j = s.find("\n", i); j = n if j < 0 else j
            out.append(" " * (j - i)); i = j
        elif s.startswith("/*", i):
            j = s.find("*/", i + 2); j = n if j < 0 else j + 2
            out.append(re.sub(r"[^\n]", " ", s[i:j])); i = j
        else:
            out.append(c); i += 1
    return "".join(out)


def ref_bul(adres: str) -> str | None:
    """Adresin commit/dal parçası; bulunamazsa None."""
    m = re.match(r"https?://cdn\.jsdelivr\.net/gh/[^/@]+/[^/@]+@([^/]+)", adres)
    if m:
        return m.group(1)
    m = re.match(r"https?://unpkg\.com/(?:@[^/]+/)?[^/@]+@([^/]+)", adres)
    if m:
        return m.group(1)
    m = re.match(r"https?://raw\.githubusercontent\.com/[^/]+/[^/]+/([^/]+)/", adres)
    if m:
        return m.group(1)
    return None


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    taranan = 0
    for dosya in sorted(UYG.rglob("*.swift")):
        s = yorumsuz(dosya.read_text(encoding="utf-8", errors="replace"))
        for m in ADRES.finditer(s):
            taranan += 1
            yer = f"{dosya.relative_to(KOK)}:{s.count(chr(10), 0, m.start()) + 1}"
            ref = ref_bul(m.group(0))
            if ref is None:
                yasa["P1"].append(f"{yer}: `{m.group(0)}` sürüm/commit taşımıyor (varsayılan dal)")
            elif not SHA.match(ref):
                yasa["P1"].append(f"{yer}: `{m.group(0)}` `{ref}`e bağlı — içerik habersiz değişir (40 haneli commit)")
    if taranan < 1:
        yasa["V1"].append("CDN adresi taranmadı (kaynak okunmadı mı?)")

    servis = KOK / SERVIS_REL
    base = None
    try:
        m = re.search(r'private static let base = "([^"]+)"', yorumsuz(servis.read_text(encoding="utf-8")))
        base = m.group(1) if m else None
        if not base:
            yasa["V1"].append("`CoinIconService.base` okunamadı")
    except OSError as e:
        yasa["V1"].append(f"CoinIconService okunamadı: {e}")
    try:
        kayit = json.loads(KAYIT.read_text(encoding="utf-8"))
    except (OSError, ValueError) as e:
        kayit = None
        yasa["V1"].append(f"kayıt okunamadı: {e}")
    if base and kayit is not None:
        satirlar = [u for u in kayit.get("uzak", []) if u.get("nerede") == SERVIS_REL]
        if len(satirlar) != 1:
            yasa["P2"].append(f"kayıtta CoinIconService için tam 1 `uzak` satırı yok ({len(satirlar)}) — python3 tools/lisans/uret.py")
        else:
            u = satirlar[0]
            if u.get("adres") != base:
                yasa["P2"].append(f"kod adresi kayıttakinden farklı: kod `{base}` · kayıt `{u.get('adres')}`")
            if ref_bul(base) != u.get("commit"):
                yasa["P2"].append(f"adresteki commit `{ref_bul(base)}` ≠ kayıt commit `{u.get('commit')}`")
            if u.get("lisans") != "CC0-1.0":
                yasa["P2"].append(f"kayıt lisansı `{u.get('lisans')}` (upstream CC0-1.0)")
            if u.get("commit") and u["commit"] not in (u.get("kaynak") or ""):
                yasa["P2"].append("kayıt `kaynak` adresi aynı commit'i göstermiyor")

    kirmizi = [(y, m) for y in YASALAR for m in yasa[y]]
    if kirmizi:
        for y, m in kirmizi:
            print(f"  ✕ {y} · {m}")
        vakum = any(y == "V1" for y, _ in kirmizi)
        print(f"{'⚪ ÖLÇÜLEMEDİ' if vakum else '🔴'} x205_ikon_pin: {len(kirmizi)} ihlal")
        return 2 if vakum else 1
    print(f"✅ x205_ikon_pin: P1 {taranan} CDN adresi commit'e bağlı · P2 CoinIconService = kayıt `uzak` (CC0-1.0, {ref_bul(base)[:8]})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
