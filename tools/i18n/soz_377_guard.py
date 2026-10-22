#!/usr/bin/env python3
"""
SÖZ 377 NÖBETİ — hukuki metin (feragat) TR sözü · DERSLER KARAR 118 (a) + ek (m) · KARAR 96 · 104 (a)
(iOS Blok 377 `sk-ios-soz-377`; Server eşi `sk-server-soz-377` `tests/sk/soz-377.test.ts`; KARAR 81 c)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Reader 10-22 15:2x hukuki metni orkestraya verdi; orkestra kararı KARAR 118 (a) + ek (m): EN
 "equipment/gear" rolü her yüzeyde «teçhizat». Aynı turda feragatin «eşit seviye kurban»ı KARAR 96 +
 104 (a) sözüne çekildi («aynı seviye feda»). `DisclaimerViewModel.fallbackTR` Server
 `disclaimer.config.ts` aynasıdır (`disclaimer_ayna_guard`); bu nöbet sözün geri dönmesini yakalar.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  H1 ÇAPA — `fallbackTR` Quantum Reforge maddesi «(aynı seviye feda + 5 Boost Scroll)» ve abonelik
     maddesi «— Gold, teçhizat ve eşyalar;» bayt bayt, birer kez; EN eşleri (`fallback`) değişmedi.
  H2 SÖZ — `fallbackTR` bloğunda «ekipman» 0 · «kurban» 0 · «eşit/eş seviye» 0.
  H3 DEFTER — `soz377_onaysiz_tr.txt` boş: onay 78 2/2 ONAY (KARAR 81 c); ters kural — onaylı satır
     deftere dönerse 🔴.
  V1 VAKUM — `fallbackTR` bloğu bulundu ve ≥ 10 madde («• ») taşır.
"""
from __future__ import annotations
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
DOSYA = KOK / "CryptoHighway" / "ViewModel" / "DisclaimerViewModel.swift"
DEFTER = KOK / "tools" / "i18n" / "soz377_onaysiz_tr.txt"

TR_CAPA = {
    "feda": "Maksimum kaynak (aynı seviye feda + 5 Boost Scroll) deterministik %100 garantili yükseltme verir",
    "teçhizat": "• Abonelikler oyun içi içeriğin kilidini açar — Gold, teçhizat ve eşyalar; bir kısmı süregelen oyun içi etkiler taşır.",
}
EN_CAPA = (
    "Committing maximum resources (equal-level sacrifice + 5 Boost Scrolls)",
    "• Subscriptions unlock in-game content — Gold, equipment and items — some of which carry ongoing in-game effects.",
)
# Onay 78 (DENETIM-TR-ONAY-78-HUKUKI-2026-10-22.md §L): 2/2 ONAY → defter boş; ters kural: satır deftere DÖNMEZ.
DEFTER_BEKLENEN: set[str] = set()
ONAYLI = {"DisclaimerViewModel.swift fallbackTR reforge.feda", "DisclaimerViewModel.swift fallbackTR abonelik.techizat"}
YASAK = {
    "ekipman": re.compile(r"(?<![\wçğıöşü])ekipman"),
    "kurban": re.compile(r"(?<![\wçğıöşü])kurban"),
    "eşit/eş seviye": re.compile(r"(?<![\wçğıöşü])eş(it)?[\s\-‐]+seviye"),
}


def tr_kucuk(s: str) -> str:
    return s.replace("İ", "i").replace("I", "ı").lower()


def bloklar(metin: str) -> tuple[str, str]:
    """(`fallback` bloğu, `fallbackTR` bloğu) — her biri `DisclaimerData(` açılışından eşleşen kapanışa."""
    def blok(ad: str) -> str:
        i = metin.find(f"private static let {ad} = DisclaimerData(")
        if i < 0:
            return ""
        j, derinlik = metin.index("(", i), 0
        for k in range(j, len(metin)):
            derinlik += {"(": 1, ")": -1}.get(metin[k], 0)
            if derinlik == 0:
                return metin[i:k + 1]
        return ""
    return blok("fallback"), blok("fallbackTR")


def main() -> int:
    bulgu: list[str] = []
    if not DOSYA.exists():
        print(f"⚠ soz_377_guard ÖLÇÜLEMEDİ: {DOSYA.name} yok — temiz DEĞİL")
        return 2
    en, tr = bloklar(DOSYA.read_text(encoding="utf-8"))
    madde = tr.count('"• ')
    if not en or not tr or madde < 10:
        bulgu.append(f"V1 VAKUM fallback/fallbackTR bloğu okunamadı ya da madde {madde} < 10")

    for ad, capa in TR_CAPA.items():
        if tr.count(capa) != 1:
            bulgu.append(f"H1 TR {ad} çapası {tr.count(capa)} kez (1 olmalı): «{capa[:60]}…»")
    for capa in EN_CAPA:
        if en.count(capa) != 1:
            bulgu.append(f"H1 EN çapası {en.count(capa)} kez (EN değişmez): «{capa[:60]}…»")

    kucuk = tr_kucuk(tr)
    for ad, desen in YASAK.items():
        for m in desen.finditer(kucuk):
            bulgu.append(f"H2 fallbackTR «{ad}» → «{tr[max(0, m.start() - 20):m.end() + 20]}»")

    defter: set[str] = set()
    if DEFTER.exists():
        for s in DEFTER.read_text(encoding="utf-8").splitlines():
            s = s.split("#", 1)[0].strip()
            if s:
                defter.add(s)
    for a in sorted(DEFTER_BEKLENEN - defter):
        bulgu.append(f"H3 {a} {DEFTER.name}'de yok (yazan çıkaramaz — KARAR 81 c)")
    for a in sorted(defter & ONAYLI):
        bulgu.append(f"H3 onaylı satır deftere döndü {a} (onay 78 ONAY — ters kural)")
    for a in sorted(defter - DEFTER_BEKLENEN - ONAYLI):
        bulgu.append(f"H3 defterde beklenmeyen satır {a}")

    ozet = f"madde {madde} · TR çapa {len(TR_CAPA)} · EN çapa {len(EN_CAPA)} · defter {len(defter)}"
    if bulgu:
        print(f"🔴 soz_377_guard: {len(bulgu)} bulgu [{ozet}]")
        for b in bulgu:
            print("   ·", b)
        return 1
    print(f"✅ soz_377_guard: feragat TR «teçhizat» + «aynı seviye feda» bayt bayt · ekipman/kurban/eşit seviye 0 · EN aynı [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
