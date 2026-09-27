#!/usr/bin/env python3
"""SK DİL KAPSAMI — kabuğun ürettiği her `sk.*` anahtarı EN ve TR katalogda.

═══ NİYE VAR (DENETIM-M1B #3 #5 · M1-E · E-0) ═════════════════════════════
B2 kabuk metinleri (`sk.cip.*` · `sk.pil.*` · `sk.cekmece.*` · `sk.bolum.*` ·
`sk.sekme.*`) anahtarlarını AD'dan türetir (`SKDilAnahtari.slug`). Literal
aramayan bir nöbet bu anahtarları göremez: katalogda yoksa `AppLocale.t`
`value:` İngilizcesine düşer ve TR oyuncu sessizce İngilizce görür.
Ölçüldü 2026-09-28: 2 eksik (`sk.cip.forge`, `sk.cekmece.onboarding`) → eklendi.
Kapanış koşulu (denetim #3): üretilen her anahtar iki dilde de var.

D1 · Literal `AppLocale.t("sk.…", value:)` çağrılarının anahtarı EN+TR'de.
D2 · Türetilen çip · pil · çekmece · bölüm · sekme anahtarları EN+TR'de.
D3 · VAKUM: türetilen anahtar sayısı < 100 ise tarama kör.

AÇIK İSTİSNA (dar, gerekçeli, kendiliğinden kapanır):
  · `sk.cip.forge` — Keyboard rayındaki FORGE çipi `henuzYok("M2")` (kapalı,
    dokunulamaz). Katalogda "FORGE" yazmak `quantum_reforge_adi_guard`ı
    kırıyor (Reader T18: "Onun ismi Quantum Reforge") — ad h.29 "tek Forge
    ekranı" ile çelişiyor; karar orkestrada. M2 çipi açarken adıyla birlikte
    kataloğa girer ve bu satır silinir.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SK = KOK / "CryptoHighway/SK"
KABUK = SK / "Kabuk"
KAT = {d: KOK / f"CryptoHighway/Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}


ISTISNA = {"sk.cip.forge"}   # docstring › AÇIK İSTİSNA


def slug(ad: str) -> str:
    """`SKDilAnahtari.slug`in birebir ikizi (SKDunya.swift)."""
    ad = ad.lower().replace("·", " ")
    parca = ["".join(c for c in w if c.isascii() and (c.isalnum() or c == "_")) for w in ad.split(" ")]
    return ".".join(p for p in parca if p)


def yorumsuz(t: str) -> str:
    return re.sub(r"^[^\S\n]*//.*$", "", t, flags=re.M)


def main() -> int:
    if not all(p.exists() for p in KAT.values()) or not KABUK.is_dir():
        print("🔴 D3 · VAKUM — katalog ya da SK/Kabuk bulunamadı")
        return 1
    dunya = yorumsuz((KABUK / "SKDunya.swift").read_text(encoding="utf-8"))
    cekmece = yorumsuz((KABUK / "SKCekmeceIcerigi.swift").read_text(encoding="utf-8"))
    beklenen: dict[str, str] = {}
    for ad in re.findall(r'\.init\(ad:\s*"([^"]+)"', dunya):
        beklenen[f"sk.cip.{slug(ad)}"] = "SKDunya çip"
    for ad in re.findall(r'anahtar:\s*"([^"]+)"', dunya):
        beklenen[f"sk.pil.{slug(ad)}"] = "SKDunya pil"
    for ad in re.findall(r'\.init\(ad:\s*"([^"]+)"', cekmece):
        beklenen[f"sk.cekmece.{slug(ad)}"] = "çekmece satırı"
    for ad in re.findall(r'baslik:\s*"([^"]+)"', cekmece):
        beklenen[f"sk.bolum.{slug(ad)}"] = "çekmece bölümü"
    for ad in ("fun", "ranked", "train", "keyboard", "signal", "pro"):
        beklenen[f"sk.sekme.{ad}"] = "sekme"
    turetilen = len(beklenen)
    for p in SK.rglob("*.swift"):
        for k in re.findall(r'AppLocale\.t\(\s*"(sk\.[^"]+)"\s*,\s*value:', yorumsuz(p.read_text(encoding="utf-8"))):
            beklenen.setdefault(k, str(p.relative_to(KOK)))
    for k in ISTISNA:
        beklenen.pop(k, None)
    if turetilen < 100:
        print(f"🔴 D3 · VAKUM — yalnız {turetilen} türetilmiş anahtar (en az 100): desen kör")
        return 1
    eksik = []
    for d, p in KAT.items():
        var = set(re.findall(r'^"(sk\.[^"]+)"\s*=', p.read_text(encoding="utf-8"), re.M))
        eksik += [f"{d}: {k}  ← {kaynak}" for k, kaynak in sorted(beklenen.items()) if k not in var]
    if eksik:
        for e in eksik:
            print(f"  · {e}")
        print(f"🔴 SK DİL KAPSAMI — {len(eksik)} anahtar katalogda yok: oyuncu `value:` İngilizcesini görür.")
        return 1
    print(f"✅ SK DİL KAPSAMI TAM — {len(beklenen)} anahtar ({turetilen} türetilmiş) EN + TR katalogda")
    return 0


sys.exit(main())
