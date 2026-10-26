#!/usr/bin/env python3
"""
KOŞULLAR EŞİTLİK NÖBETİ — uygulama-içi Şartlar = servis edilen Şartlar
(2026-10-26, Blok 480 · orkestra 8eeff0df · KUYRUK 1)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Paywall'dan açılan `TermsOfUseSheet` ile ASC formundaki /terms aynı oyuncuya
İKİ FARKLI sözleşme söylüyordu (ölçüldü 2026-10-26, sk 00105e1f ↔ Server sk
6b5e1840): iOS 12 bölüm, Server 15 bölüm · iOS TR §5 B «gerçek bir trade
işlemi» · §6 «alım-satım mekanikleri» (Server «işlem mekanikleri») · §6
«item'lar», §4 «(Itemler)» (KARAR 121 b) · Server §3 pazar yeri maddesi iOS'ta
yok · tarih 07.10.2026 ↔ 2026-10-26. `hukuk_unvan_paritesi_guard` yalnız
unvanın BİÇİMİNE bakar; gövdeyi hiçbir kapı karşılaştırmıyordu (sheet
başlığındaki «KALICI RİSK» notu).

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. GÖVDE EŞİTLİĞİ (sert kapı): iOS `enSections`/`trSections` = Server
   `TERMS_EN`/`TERMS_TR`, bölüm bölüm; numara, başlık ve içerik BAYT BAYT
   (`${SABİT}`ler sunucudaki değerleriyle çözülür). iOS Apple-only'dir: Android
   eşleri Server'ın `termsPlatformaGore` kuralıyla düşülür (platform yoksa
   Apple-only · Blok 474; Blok 482/485: §4/§5/§6/§7 eşleri «On Android,» /
   «Android'de» ile başlar, `androidTitle` iOS'ta okunmaz).
2. ETİKET: başlık ve «Son Güncelleme» satırı Server `/terms` render'ının
   aynısı (`headerTitle`, `lastUpdatedLabel` + `LAST_UPDATED`).
3. Yön tek yönlüdür: uygulama-içi kopya servis edilen metne uyar. Söz
   değişecekse önce Server'da onaylanır, sonra bu kopya izler.
4. ÖLÇÜLEMEDİ ≠ TEMİZ: bir kaynak okunamaz ya da ayrıştırılamazsa çıkış 1.

Sunucu kökü tek kapıdan (`tools/ortak/sunucu_kok.py`): paralel dalga için
`SK_SUNUCU_WORKTREE=<kardeş klasör>`.

Çıkış kodu: ihlal ya da ölçülemedi → 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ARAC_KOK = Path(__file__).resolve().parents[1]
IOS_KOK = ARAC_KOK.parent
sys.path.insert(0, str(ARAC_KOK / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan

LEGAL_REL = Path("src/features/app/legal.route.ts")
TERMS_SWIFT = IOS_KOK / "CryptoHighway" / "NewComponents" / "Sheets" / "TermsOfUseSheet.swift"
ANDROID_ONEK = {"en": ("On Android,", "• On Android,"), "tr": ("Android'de", "• Android'de")}


def legal_yolu() -> Path | None:
    for kok in ortak_adaylar("kardes", "kok"):
        p = Path(kok) / LEGAL_REL
        if p.is_file():
            return p
    return None


def sunucu_sabitleri(ts: str) -> dict[str, str]:
    return dict(re.findall(r"^const ([A-Z_]+) = '([^']*)';", ts, re.M))


def sunucu_terms(ts: str, dil: str) -> list[tuple[str, str, str]]:
    """Server TERMS_<DİL> → [(numara, başlık, içerik)], Apple-only (Android maddesi düşük)."""
    m = re.search(rf"export const TERMS_{dil.upper()}: Section\[\] = \[(.*?)\n\];", ts, re.S)
    if not m:
        raise ValueError(f"TERMS_{dil.upper()} bulunamadı")
    sabit = sunucu_sabitleri(ts)
    bolumler = []
    for num, baslik, govde in re.findall(
        r"number: '([^']*)',\s*title: '([^']*)',(?:\s*androidTitle: '[^']*',)?\s*content: `(.*?)`,\s*\}",
        m.group(1), re.S,
    ):
        def coz(x: re.Match) -> str:
            if x.group(1) not in sabit:
                raise ValueError(f"çözülemeyen sabit ${{{x.group(1)}}}")
            return sabit[x.group(1)]
        govde = re.sub(r"\$\{([A-Z_]+)\}", coz, govde)
        govde = "\n".join(l for l in govde.split("\n") if not l.startswith(ANDROID_ONEK[dil]))
        bolumler.append((num, baslik, govde))
    if not bolumler:
        raise ValueError(f"TERMS_{dil.upper()} bölümleri ayrıştırılamadı")
    return bolumler


def sunucu_etiketleri(ts: str) -> dict[str, tuple[str, str]]:
    sabit = sunucu_sabitleri(ts)
    m = re.search(r"router\.get\('/terms'.*?\n\}\);", ts, re.S)
    if not m:
        raise ValueError("/terms rotası bulunamadı")
    blok = m.group(0)
    basliklar = re.findall(r"headerTitle: '([^']*)'", blok)
    tarihler = [t.replace("${LAST_UPDATED}", sabit["LAST_UPDATED"])
                for t in re.findall(r"lastUpdatedLabel: `([^`]*)`", blok)]
    if len(basliklar) != 2 or len(tarihler) != 2:
        raise ValueError("/terms etiketleri ayrıştırılamadı")
    return {"tr": (basliklar[0], tarihler[0]), "en": (basliklar[1], tarihler[1])}


SWIFT_KACIS = {"n": "\n", "t": "\t", '"': '"', "\\": "\\", "'": "'", "0": "\0"}


def swift_dize(s: str) -> str:
    return re.sub(r"\\(.)", lambda x: SWIFT_KACIS.get(x.group(1), "\\" + x.group(1)), s)


def swift_coklu(govde: str) -> str:
    """`\"\"\"` dizesi: kapanış girintisi kadar soldan kırp."""
    satirlar = govde.split("\n")
    girinti = len(satirlar[-1]) - len(satirlar[-1].lstrip(" "))
    ic = satirlar[1:-1]
    return swift_dize("\n".join(l[girinti:] for l in ic))


DIZE = r'"((?:[^"\\]|\\.)*)"'


def ios_terms(swift: str, dil: str) -> list[tuple[str, str, str]]:
    ad = "trSections" if dil == "tr" else "enSections"
    m = re.search(rf"private var {ad}: \[TermSection\] \{{(.*?)\n    \}}\n", swift, re.S)
    if not m:
        raise ValueError(f"{ad} bulunamadı")
    bolumler = []
    for x in re.finditer(
        rf'TermSection\(\s*number: {DIZE},\s*title: {DIZE},(?:\s*//[^\n]*)*\s*content: '
        rf'(?:"""(.*?)"""|{DIZE})\s*\)',
        m.group(1), re.S,
    ):
        icerik = swift_coklu(x.group(3)) if x.group(3) is not None else swift_dize(x.group(4))
        bolumler.append((swift_dize(x.group(1)), swift_dize(x.group(2)), icerik))
    if not bolumler:
        raise ValueError(f"{ad} bölümleri ayrıştırılamadı")
    return bolumler


def ios_etiketleri(swift: str) -> dict[str, tuple[str, str]]:
    b = re.search(rf"headerTitle: String \{{\s*isTurkish \? {DIZE} : {DIZE}", swift)
    t = re.search(rf"lastUpdatedLabel: String \{{\s*isTurkish \? {DIZE} : {DIZE}", swift)
    if not b or not t:
        raise ValueError("iOS başlık/tarih etiketi ayrıştırılamadı")
    return {"tr": (swift_dize(b.group(1)), swift_dize(t.group(1))),
            "en": (swift_dize(b.group(2)), swift_dize(t.group(2)))}


def main() -> int:
    yol = legal_yolu()
    if yol is None:
        print("🔴 ÖLÇÜLEMEDİ: Server legal.route.ts bulunamadı — temiz DEĞİL")
        return 1
    try:
        ts = yol.read_text(encoding="utf-8")
        swift = TERMS_SWIFT.read_text(encoding="utf-8")
        s_etiket, i_etiket = sunucu_etiketleri(ts), ios_etiketleri(swift)
        cift = {d: (sunucu_terms(ts, d), ios_terms(swift, d)) for d in ("en", "tr")}
    except (OSError, ValueError, KeyError) as e:
        print(f"🔴 ÖLÇÜLEMEDİ: {e} — temiz DEĞİL")
        return 1

    ihlal: list[str] = []
    for dil, (srv, ios) in cift.items():
        if s_etiket[dil] != i_etiket[dil]:
            ihlal.append(f"{dil} etiket: iOS {i_etiket[dil]} ≠ Server {s_etiket[dil]}")
        if len(srv) != len(ios):
            ihlal.append(f"{dil} bölüm sayısı: iOS {len(ios)} ≠ Server {len(srv)}")
        for i, (s, o) in enumerate(zip(srv, ios)):
            for alan, sv, ov in zip(("numara", "başlık", "içerik"), s, o):
                if sv != ov:
                    k = next((j for j, (a, b) in enumerate(zip(sv, ov)) if a != b), min(len(sv), len(ov)))
                    ihlal.append(f"{dil} §{s[0]} {alan} ayrışıyor @{k}: iOS «{ov[k:k+40]}» ≠ Server «{sv[k:k+40]}»")

    if ihlal:
        print(f"🔴 KOŞULLAR EŞİTLİĞİ: {len(ihlal)} ihlal (iOS TermsOfUseSheet ≠ Server /terms)")
        for x in ihlal:
            print("   · " + x)
        return 1
    n = {d: len(v[0]) for d, v in cift.items()}
    print(f"✅ KOŞULLAR EŞİTLİĞİ: iOS = Server /terms (EN {n['en']} · TR {n['tr']} bölüm, Apple-only, etiketler aynı) · kök {yol.parents[3].name}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
