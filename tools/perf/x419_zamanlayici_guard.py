#!/usr/bin/env python3
"""X419 ZAMANLAYICI ÖMRÜ — görünümdeki tik yayıncısı görünüm ömrünce SABİT (2026-11-19).

═══ NEDEN ═════════════════════════════════════════════════════════════════════
SwiftUI görünümü bir DEĞERDİR: üst görünüm her yeniden çizildiğinde struct
yeniden kurulur. Yayıncı struct'ın düz özelliğinde (`private let t = …`) ya da
`body` içinde satır içi kurulursa her kurulumda YENİ yayıncı doğar,
`.onReceive` ona yeniden abone olur ve sayaç baştan başlar. Üst görünüm
aralıktan sık çiziliyorsa (canlı fiyat tiki) tik HİÇ ateşlemez:
  · Blok 529 — TerminalCaravan 8 sn tiki, 80 sn'de 0 tik (`@State` ile kapandı).
  · X419 — TopNavigatorBar ÖLÇÜLDÜ (Classic Activity, 100 sn: struct 42 kez kuruldu,
    30 sn «x dk önce» tiki 0 kez ateşledi). DailyReturnSceneHost (60 sn gün devri,
    `body` içi) · LFAPlayView (1 sn koç · 0,2 sn APS) · VerifyEmail / ForgotPasswordVerify
    (1 sn sayaç) · SKSunucuKesfiProbu (DEBUG) aynı desen; tik sayıları ÖLÇÜLMEDİ, rol
    kuralıyla hepsi birden kapandı (`DURUM.md` X419 / sk-orkestra #183).

═══ YASA ══════════════════════════════════════════════════════════════════════
Z1  `View` / `ViewModifier` struct'ında (ve onların `extension`ında) her
    zamanlayıcı yayıncısı ya `@State` bildiriminin ilk değeridir ya da `static`
    bir üyede kurulur (paylaşılan sabit ya da `@State`i besleyen fabrika —
    emsal `AuthOptions.makeRotationTimer`). Düz `let`/`var`, hesaplanan özellik,
    `body` içi, örnek yöntemi → KIRMIZI. İzin listesi YOK.
    `ObservableObject` sınıfları ve görünüm olmayan türler kapsam dışıdır
    (sınıf örneği yeniden kurulmaz) — ama SAYILIR ve basılır.
Z0  VAKUM — görünüm türü ya da görünümdeki yayıncı sayısı tabanın altındaysa
    "temiz" DEMEZ (tarama körleşmiştir).

Yorumlar ve dize değişmezleri maskelenir (yorum kodu taklit eder).
`SK_X419_KOK=<kök>` ile `CryptoHighway` başka kökten okunur (mutasyon koşusu:
`x419_zamanlayici_mutasyon.py`).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
CH = Path(os.environ.get("SK_X419_KOK", str(KOK))) / "CryptoHighway"

YAYINCI = re.compile(r"\bTimer\s*\.\s*publish\s*\(")
GORUNUM_TABANI = 300     # ölçüldü 2026-11-19: ~1000+ görünüm türü; altı = tarama kör
YAYINCI_TABANI = 5       # ölçüldü 2026-11-19: görünümlerde 8 yayıncı

TUR_BASI = re.compile(
    r"\b(struct|class|enum|actor|extension)\s+([A-Za-z_][\w.]*)\s*(<[^{}]*?>)?\s*([^{};]*)\{")
BILDIRIM = re.compile(
    r"^\s*(?:@[\w.]+(?:\([^)]*\))?\s+)*(?:(?:private|fileprivate|internal|public|open|static|class|"
    r"lazy|override|final|nonisolated|mutating|weak|unowned)(?:\([^)]*\))?\s+)*(let|var|func|init|subscript)\b")
OZNITELIK = re.compile(r"^\s*@[\w.]+(?:\([^)]*\))?\s*$")


def maskele(t: str) -> str:
    """Yorum + dize içeriğini boşlukla değiştirir (konumlar ve satırlar korunur)."""
    o = list(t)
    i, n = 0, len(t)

    def bosalt(a: int, b: int) -> None:
        for k in range(a, min(b, n)):
            if o[k] != "\n":
                o[k] = " "

    while i < n:
        if t.startswith("//", i):
            j = t.find("\n", i)
            j = n if j < 0 else j
            bosalt(i, j)
            i = j
        elif t.startswith("/*", i):
            d, j = 1, i + 2
            while j < n and d:
                if t.startswith("/*", j):
                    d, j = d + 1, j + 2
                elif t.startswith("*/", j):
                    d, j = d - 1, j + 2
                else:
                    j += 1
            bosalt(i, j)
            i = j
        elif t.startswith('"""', i):
            j = t.find('"""', i + 3)
            j = n if j < 0 else j + 3
            bosalt(i + 3, j - 3)
            i = j
        elif t[i] == '"':
            j = i + 1
            while j < n and t[j] not in '"\n':
                j += 2 if t[j] == "\\" else 1
            bosalt(i + 1, j)
            i = j + 1
        else:
            i += 1
    return "".join(o)


def kapanis(m: str, ac: int) -> int:
    d = 0
    for k in range(ac, len(m)):
        if m[k] == "{":
            d += 1
        elif m[k] == "}":
            d -= 1
            if d == 0:
                return k
    return len(m)


def turler(m: str) -> list[tuple[int, int, str, bool, str]]:
    """(gövde açılışı, kapanışı, ad, görünüm mü, tür) — iç içe türler dahil."""
    ham = []
    for t in TUR_BASI.finditer(m):
        tur, ad, uyum = t.group(1), t.group(2), t.group(4)
        ac = t.end() - 1
        gorunum = tur in ("struct", "extension") and re.search(r"\b(View|ViewModifier)\b", uyum or "") is not None
        ham.append([ac, kapanis(m, ac), ad.split(".")[-1], gorunum, tur])
    return [tuple(x) for x in ham]


def baslik(m: str, ac: int, konum: int) -> str:
    """`konum`u kapsayan, tür gövdesinin derinlik-0 üyesinin bildirim başlığı."""
    d, satir_bas, son = 0, ac + 1, None
    k = ac + 1
    while k < konum:
        c = m[k]
        if c == "\n":
            satir_bas = k + 1
        elif c == "{":
            d += 1
        elif c == "}":
            d -= 1
        if d == 0 and k == satir_bas:
            j = m.find("\n", k)
            j = len(m) if j < 0 else j
            if BILDIRIM.match(m[k:j]):
                son = k
        k += 1
    if son is None:
        return ""
    # Bildirimin üstündeki yalnız-öznitelik satırları da başlığa girer (`@State` ayrı satırda).
    bas = son
    while bas > ac + 1:
        onceki_son = bas - 1
        onceki_bas = m.rfind("\n", ac + 1, onceki_son) + 1
        if OZNITELIK.match(m[onceki_bas:onceki_son]):
            bas = onceki_bas
        else:
            break
    j = m.find("{", son)
    bitis = konum if j < 0 or j > konum else j
    return m[bas:bitis]


def main() -> int:
    if not CH.is_dir():
        print(f"🔴 ÖLÇÜLEMEDİ: {CH} yok")
        return 1
    ih: list[str] = []
    gorunum_turu = gorunum_yayinci = state = statik = disarida = 0
    for p in sorted(CH.rglob("*.swift")):
        ham = p.read_text(encoding="utf-8", errors="replace")
        m = maskele(ham)
        tl = turler(m)
        gorunum_adlari = {ad for (_, _, ad, g, tur) in tl if g and tur == "struct"}
        tl = [(a, b, ad, g or (tur == "extension" and ad in gorunum_adlari), tur) for (a, b, ad, g, tur) in tl]
        gorunum_turu += sum(1 for x in tl if x[3] and x[4] == "struct")
        for y in YAYINCI.finditer(m):
            kap = [x for x in tl if x[0] < y.start() < x[1]]
            if not kap:
                disarida += 1
                continue
            ic = max(kap, key=lambda x: x[0])     # en içteki tür
            if not ic[3]:
                disarida += 1
                continue
            gorunum_yayinci += 1
            b = baslik(m, ic[0], y.start())
            satir = ham.count("\n", 0, y.start()) + 1
            yer = f"{p.relative_to(CH)}:{satir}"
            if re.search(r"@State\b", b):
                state += 1
            elif re.search(r"\bstatic\b", b):
                statik += 1
            else:
                bas = " ".join(b.split())[:70] or "?"
                ih.append(f"Z1 {yer} · `{ic[2]}` görünümünde yayıncı `@State` değil (`{bas}`) — struct her "
                          "kurulumda yeni yayıncı, `.onReceive` yeniden abone olur, tik dolmayabilir.")
    if gorunum_turu < GORUNUM_TABANI or gorunum_yayinci < YAYINCI_TABANI:
        print(f"Z0 🔴 ÖLÇÜLEMEDİ: {gorunum_turu} görünüm türü (taban {GORUNUM_TABANI}) · "
              f"{gorunum_yayinci} görünüm yayıncısı (taban {YAYINCI_TABANI}) — tarama kör")
        return 1
    if ih:
        for s in ih:
            print(s)
        print(f"🔴 X419 ZAMANLAYICI ÖMRÜ: {len(ih)} ihlal.")
        return 1
    print(f"✅ X419 ZAMANLAYICI ÖMRÜ: {gorunum_turu} görünüm türü · görünümde {gorunum_yayinci} zamanlayıcı yayıncısı "
          f"({state} `@State` · {statik} `static`) · görünüm dışı {disarida} (sınıf/tür, kapsam dışı) · izin listesi 0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
