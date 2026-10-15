#!/usr/bin/env python3
"""
EŞYA ADI KAYNAĞI NÖBETİ — KARAR 105 (DERSLER) · Denetim Blok 287
(`DENETIM-ESYA-AD-2026-10-15.md` §B · §E · §L L3) · iOS Blok 296.

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Paket satırları adı eşya KODUNDAN üretiyordu (`split("_").capitalized`):
 Starter Pack teslim satırı "Itm 001 + 3x Refinement Boost Scroll", Genesis
 kartı "Fire Master" (katalog başka yazıyordu). Activity rozet çipi beş
 Master adını sabit yazıyordu ("OmegatsuMaster", "AtackMaster") — aynı
 kartta pasif satırı sunucu adını ("Omegatsu Master") okurken. İki yazım,
 bir rol. KARAR 105: eşya adının tek kaynağı Server kataloğudur (DB
 `Item.name`); istemci ad ÜRETMEZ — `name ?? itemCode` (ad yoksa kod
 olduğu gibi; uydurma ad icat edilmez).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  U1 ÜRETİM YOK — uygulama Swift'inde (yorumlar sökülü) `itemCode` üstünde
     harf oyunu (`.split` · `.replacingOccurrences` · `.components` ·
     `.capitalized` · `.lowercased`) 0; `capitalized }.joined` kalıbı 0.
  U2 SABİT AD YOK — Swift dize literallerinde bitişik Master adı
     (Fire/APS/Aps/Omegatsu/Atack/Attack/Ultimate + "Master") 0; oyuncu
     metninde (Swift literal + `.strings` değeri) "Atack" 0, "Aps Master" 0.
     ⓘ "RefineMaster" (iOS ~35 satır) KARAR 105 (e)'nin açık kalemi —
     L3'e verilmedi, ayrı dilim; bu nöbet onu SAYMAZ (sessiz geçiş değil:
     docstring'de adıyla).
  U3 KOD OYUNCUDA YOK — `.strings` canlı değerleri + `.stringsdict`
     `<string>` değerlerinde `ITM_\\d+` 0 (yorum satırı sayılmaz).
  D1 DTO — `PackCatalogItemDTO` ve `FounderPackItemDTO` `name: String?`
     taşır (Server 290 add-only alanı); `RevealableGrantItem` `name`i ister;
     tek kural `EsyaAdi.goster` ad yoksa kodu olduğu gibi döndürür
     (harf oyunu yok).
  D2 ÇAĞRI — paket satırı yazan iki dosya (`PurchaseScreen.swift`,
     `FounderOfferViewModel.swift`) adı `esyaAdi` ile okur (≥ 3 · ≥ 1);
     özel Starter kartının teslim satırı `starterPaketi` (katalog
     `starter_499`) okur — sabit "Chaos Blade + 3x Boost + 3x Copy" yok.
  U4 KISA AD YOK — Swift literalinde "<n>x Boost" / "<n>x Copy" (Scroll'suz
     kısaltma; KARAR 105 d: Boost Scroll · Copy Scroll) 0.
  R1 ROZET — `LFABadgeSection` çipi adı `displayName(katalog:)` +
     `lfaVM.katalogAdi` ile okur ve dar alanda küçülür (`minimumScaleFactor`).
  V1 VAKUM — taranan Swift ≥ 500 · `.strings` değeri ≥ 3000 · beş çapa
     dosyası var.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from ortak.kaynak import strings_kayitlari, yorumsuz  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
LOC = UYG / "Localization"

PAKET_DTO = UYG / "Service" / "BackendService" / "PackCatalogService.swift"
KURUCU_DTO = UYG / "Service" / "BackendService" / "StoreOffersService.swift"
TESLIM = UYG / "Components" / "Animations" / "PackRevealHost.swift"
ESYA_ADI = UYG / "Model" / "EsyaAdi.swift"
SATIN = UYG / "View" / "Main" / "Purchase" / "PurchaseScreen.swift"
KURUCU_VM = UYG / "ViewModel" / "FounderOfferViewModel.swift"
ROZET = UYG / "Model" / "LFABadge.swift"
ROZET_KESIT = UYG / "NewComponents" / "Activity" / "LFABadgeSection.swift"
LFA_VM = UYG / "ViewModel" / "LFAViewModel.swift"

U1_KOD_OYUNU = re.compile(
    r"itemCode\s*\.\s*(split|replacingOccurrences|components|capitalized|lowercased)\b")
U1_JOINED = re.compile(r"capitalized\s*\}\s*\.joined")
U2_BITISIK = re.compile(r'"[^"\n]*\b(Fire|APS|Aps|Omegatsu|Atack|Attack|Ultimate)Master\b[^"\n]*"')
U2_LITERAL = re.compile(r'"[^"\n]*(Atack|Aps Master)[^"\n]*"')
U2_DEGER = re.compile(r"Atack|Aps Master")
U3_ITM = re.compile(r"ITM_\d+")
SDICT_DEGER = re.compile(r"<string>([^<]*)</string>")
U4_KISA = re.compile(r'"[^"\n]*\b\d+x (Boost|Copy)\b(?! Scroll)[^"\n]*"')


def satir(metin: str, konum: int) -> int:
    return metin.count("\n", 0, konum) + 1


def govde(metin: str, bas: str) -> str | None:
    """`bas` ile başlayan bildirimin `{ … }` gövdesi (iç içe süslü sayılır)."""
    i = metin.find(bas)
    if i < 0:
        return None
    j = metin.find("{", i)
    if j < 0:
        return None
    derinlik = 0
    for k in range(j, len(metin)):
        if metin[k] == "{":
            derinlik += 1
        elif metin[k] == "}":
            derinlik -= 1
            if derinlik == 0:
                return metin[j:k + 1]
    return None


def main() -> int:
    ihlal: list[str] = []
    olculemedi: list[str] = []

    # ── U1 + U2 (Swift) ────────────────────────────────────────────────
    swiftler = sorted(UYG.rglob("*.swift"))
    for yol in swiftler:
        ham = yol.read_text(encoding="utf-8", errors="replace")
        temiz = yorumsuz(ham)
        goreli = yol.relative_to(KOK)
        for m in U1_KOD_OYUNU.finditer(temiz):
            ihlal.append(f"U1 {goreli}:{satir(temiz, m.start())} — eşya kodundan ad üretiliyor "
                         f"(`itemCode.{m.group(1)}`); KARAR 105: `name ?? itemCode`")
        for m in U1_JOINED.finditer(temiz):
            ihlal.append(f"U1 {goreli}:{satir(temiz, m.start())} — `capitalized }}.joined` ad üretimi")
        for m in U2_BITISIK.finditer(temiz):
            ihlal.append(f"U2 {goreli}:{satir(temiz, m.start())} — sabit bitişik Master adı {m.group(0)} "
                         f"(ad sunucudan; KARAR 105 e)")
        for m in U4_KISA.finditer(temiz):
            ihlal.append(f"U4 {goreli}:{satir(temiz, m.start())} — kısaltılmış eşya adı {m.group(0)} "
                         f"(KARAR 105 d; ad sunucudan)")
        for m in U2_LITERAL.finditer(temiz):
            ihlal.append(f"U2 {goreli}:{satir(temiz, m.start())} — oyuncu literalinde {m.group(1)!r}")

    # ── U2 + U3 (.strings / .stringsdict değerleri) ────────────────────
    deger_sayisi = 0
    for yol in sorted(LOC.rglob("*.strings")):
        kayit = strings_kayitlari(yol.read_text(encoding="utf-8", errors="replace"))
        deger_sayisi += len(kayit)
        for anahtar, deger in kayit.items():
            if U3_ITM.search(deger):
                ihlal.append(f"U3 {yol.relative_to(KOK)} «{anahtar}» — oyuncu metninde eşya kodu "
                             f"{U3_ITM.search(deger).group(0)} (KARAR 105 b)")
            if U2_DEGER.search(deger):
                ihlal.append(f"U2 {yol.relative_to(KOK)} «{anahtar}» — {U2_DEGER.search(deger).group(0)!r}")
    for yol in sorted(LOC.rglob("*.stringsdict")):
        metin = re.sub(r"<!--.*?-->", "", yol.read_text(encoding="utf-8", errors="replace"), flags=re.S)
        for m in SDICT_DEGER.finditer(metin):
            if U3_ITM.search(m.group(1)):
                ihlal.append(f"U3 {yol.relative_to(KOK)}:{satir(metin, m.start())} — eşya kodu stringsdict değerinde")

    # ── D1 DTO ─────────────────────────────────────────────────────────
    for yol, tip in ((PAKET_DTO, "struct PackCatalogItemDTO"), (KURUCU_DTO, "struct FounderPackItemDTO")):
        if not yol.exists():
            olculemedi.append(f"D1 {yol.relative_to(KOK)} yok")
            continue
        g = govde(yorumsuz(yol.read_text(encoding="utf-8")), tip)
        if g is None:
            olculemedi.append(f"D1 {tip} bulunamadı")
        elif not re.search(r"\blet\s+name\s*:\s*String\?", g):
            ihlal.append(f"D1 {tip} `name: String?` taşımıyor (Server 290 add-only alanı okunmuyor)")
    if TESLIM.exists():
        g = govde(yorumsuz(TESLIM.read_text(encoding="utf-8")), "protocol RevealableGrantItem")
        if g is None or not re.search(r"\bvar\s+name\s*:\s*String\?\s*\{\s*get\s*\}", g):
            ihlal.append("D1 `RevealableGrantItem` `name` istemiyor — teslim sözleşmesi adı taşımıyor")
    else:
        olculemedi.append("D1 PackRevealHost.swift yok")
    if ESYA_ADI.exists():
        g = govde(yorumsuz(ESYA_ADI.read_text(encoding="utf-8")), "static func goster")
        if g is None or not re.search(r"(\?\?\s*kod\b|return\s+kod\b)", g) \
                or re.search(r"split|capitalized|replacingOccurrences|components", g):
            ihlal.append("D1 `EsyaAdi.goster` ad yoksa kodu olduğu gibi döndürmüyor (`ad ?? kod`)")
    else:
        ihlal.append("D1 `CryptoHighway/Model/EsyaAdi.swift` yok — tek kural yeri yok")

    # ── D2 çağrı ───────────────────────────────────────────────────────
    for yol, alt in ((SATIN, 3), (KURUCU_VM, 1)):
        if not yol.exists():
            olculemedi.append(f"D2 {yol.relative_to(KOK)} yok")
            continue
        n = len(re.findall(r"\.esyaAdi\b", yorumsuz(yol.read_text(encoding="utf-8"))))
        if n < alt:
            ihlal.append(f"D2 {yol.relative_to(KOK)} `.esyaAdi` {n} (≥ {alt}) — paket satırı adı sunucudan okumuyor")

    if SATIN.exists() and not re.search(r"lines:\s*packCatalogVM\.starterPaketi",
                                        yorumsuz(SATIN.read_text(encoding="utf-8"))):
        ihlal.append("D2 Starter teslim satırı katalogdan (`packCatalogVM.starterPaketi`) okumuyor")

    # ── R1 rozet çipi ──────────────────────────────────────────────────
    if ROZET_KESIT.exists() and LFA_VM.exists():
        g = govde(yorumsuz(ROZET_KESIT.read_text(encoding="utf-8")), "private func setItemChip")
        if g is None:
            olculemedi.append("R1 setItemChip bulunamadı")
        else:
            if not re.search(r"displayName\(\s*katalog:\s*lfaVM\.katalogAdi\s*\)", g):
                ihlal.append("R1 rozet çipi adı `displayName(katalog: lfaVM.katalogAdi)` ile okumuyor")
            if "minimumScaleFactor" not in g:
                ihlal.append("R1 rozet çipi dar alanda küçülmüyor (`minimumScaleFactor` yok)")
        if "func katalogAdi(" not in yorumsuz(LFA_VM.read_text(encoding="utf-8")):
            ihlal.append("R1 `LFAViewModel.katalogAdi` yok")
    else:
        olculemedi.append("R1 rozet dosyaları yok")
    if ROZET.exists():
        g = govde(yorumsuz(ROZET.read_text(encoding="utf-8")), "struct SetItem")
        if g is None:
            olculemedi.append("R1 SetItem bulunamadı")
        elif re.search(r"switch\s+itemCode", g):
            ihlal.append("R1 `SetItem` adı koddan sabit tabloyla seçiyor (`switch itemCode`)")

    # ── V1 vakum ───────────────────────────────────────────────────────
    if len(swiftler) < 500:
        olculemedi.append(f"V1 taranan Swift {len(swiftler)} (< 500)")
    if deger_sayisi < 3000:
        olculemedi.append(f"V1 `.strings` değeri {deger_sayisi} (< 3000)")

    if ihlal or olculemedi:
        print(f"🔴 esya_adi_kaynagi — {len(ihlal)} ihlal · {len(olculemedi)} ölçülemedi")
        for s in ihlal + [f"ÖLÇÜLEMEDİ {o}" for o in olculemedi]:
            print("   ·", s)
        return 1
    print(f"✅ esya_adi_kaynagi — Swift {len(swiftler)} · .strings değeri {deger_sayisi}: "
          f"koddan ad 0 · sabit Master adı 0 · ITM 0 · DTO `name` · rozet çipi sunucu adı")
    return 0


if __name__ == "__main__":
    sys.exit(main())
