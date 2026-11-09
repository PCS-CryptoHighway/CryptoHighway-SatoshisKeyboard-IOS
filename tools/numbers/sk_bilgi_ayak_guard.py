#!/usr/bin/env python3
"""
SK BİLGİ AYAĞI NÖBETİ — ⓘ'nin yerleşim ayağı kataloğa bağlı olamaz
(2026-10-08, dal `sk-info-yukleme`)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`SKBilgiDugmesi` katalog çözülene dek HİÇ çizilmiyordu; çizilince 44'lük
dokunma ÇERÇEVESİ (`.frame(width: normalize(44), height: normalize(44))`)
satırın yerleşimine giriyordu. Katalog `.utility` öncelikli bir görevde
çözülüyordu ve yüklü makinede (sim turu, yük ~90) 10–25 sn sıra bekledi:
TR karesinde ray satırı ~22 pt büyüyüp altındaki içerik kaydı (hareket
kanonu ihlali). Beş ekran bunu kendi başına `.frame(height: bilgiCapi)`
kelepçesiyle örtmüştü — aynı rol beş yerde beş kez, tek yerde sıfır kez.

═══ DÖRT YASA ═══════════════════════════════════════════════════════════════
  Y1 · AYAK SABİT      — `SKBilgiDugmesi.body`nin KABI (`if katalog.hazir`in
                         DIŞI) `.frame(width: bilgiCapi, height: bilgiCapi)`
                         taşır: katalog gelmeden de, sayfa yokken de aynı ayak.
  Y2 · HEDEF ŞEKİLDİR  — 44'lük hedef bir yerleşim çerçevesi DEĞİL, taşan bir
                         `contentShape`tir (`inset(by: -hedefTasmasi)`);
                         gövdede `.frame(width: normalize(44)` yok.
  Y3 · ERKEN + ÖNCELİK — katalog `.userInitiated` ile çözülür (`.utility` /
                         `.background` değil) ve kabuk SK ise `SKKabukSecimi.
                         init` başlatır; `SKKokKabuk.onAppear` çağrısı kalır
                         (Classic'ten SK'ye dönüş).
  Y4 · KELEPÇE YOK     — hiçbir çağıran `SKBilgiDugmesi(...)`ye `.frame(…
                         bilgiCapi)` kelepçesi vurmaz; rol tek yerde yaşar.

═══ VAKUM ÇAPASI ════════════════════════════════════════════════════════════
Gövde (`var body: some View {`) bulunamazsa ya da SK'de `SKBilgiDugmesi(`
çağrısı `ASGARI_CAGRI`nın altındaysa nöbet KIRMIZI: "ihlal yok" ile
"bakamadım" aynı şekle giremez.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402

SK = KOK / "CryptoHighway" / "SK"
DUGME = SK / "Bilgi" / "SKBilgiDugmesi.swift"
KATALOG = SK / "Bilgi" / "SKBilgiKatalog.swift"
SECIM = SK / "Kabuk" / "SKKabukSecimi.swift"
KOKKABUK = SK / "Kabuk" / "SKKokKabuk.swift"

AYAK = ".frame(width: RDLOlcu.bilgiCapi, height: RDLOlcu.bilgiCapi)"
# 2026-10-08 ölçümü: 99 çağrı. Yarıya düşerse tarama kör olmuştur.
ASGARI_CAGRI = 50


def oku(p: Path) -> str:
    return yorumsuz(p.read_text(encoding="utf-8"))


def govde(d: str) -> str | None:
    m = re.search(r"var body: some View \{", d)
    if not m:
        return None
    # Gövde: `body`den struct'ın kapanışına (satır başı `}`) kadar.
    kuyruk = d[m.end():]
    son = re.search(r"\n\}", kuyruk)
    return kuyruk[: son.start()] if son else kuyruk


def girinti(satir: str) -> int:
    return len(satir) - len(satir.lstrip(" "))


def main() -> int:
    hata: list[str] = []
    for f in (DUGME, KATALOG, SECIM, KOKKABUK):
        if not f.exists():
            print(f"🔴 KAYNAK YOK: {f.relative_to(KOK)}")
            return 1

    d = oku(DUGME)
    g = govde(d)
    if g is None:
        print("🔴 VAKUM — `SKBilgiDugmesi.body` bulunamadı; nöbet ölçemiyor.")
        return 1
    satirlar = g.split("\n")

    # Y1 — ayak kabın üstünde: `if katalog.hazir`den DAHA AZ girintili bir satırda.
    kosul = [girinti(s) for s in satirlar if "if katalog.hazir" in s]
    ayaklar = [girinti(s) for s in satirlar if AYAK in s]
    if not kosul:
        hata.append("Y1 gövdede `if katalog.hazir` kapısı yok (katalog kapısı kalktı mı?)")
    elif not ayaklar:
        hata.append(f"Y1 gövdede `{AYAK}` yok — ayak kataloğa bağlı")
    elif min(ayaklar) >= min(kosul):
        hata.append("Y1 ayak `if katalog.hazir` İÇİNDE — katalog gelmeden ayak yok, satır zıplar")

    # Y2 — hedef şekil, çerçeve değil.
    if re.search(r"\.frame\(\s*width:\s*(normalize\()?44", g):
        hata.append("Y2 44'lük hedef bir `.frame` — yerleşime giriyor, satırı büyütür")
    if not re.search(r"\.contentShape\([^\n]*inset\(by:\s*-hedefTasmasi\)", g):
        hata.append("Y2 hedef `contentShape(… inset(by: -hedefTasmasi))` ile taşmıyor")
    if not re.search(r"hedefTasmasi:\s*CGFloat\s*\{\s*\(RDLOlcu\.dokunmaTabani\s*-\s*RDLOlcu\.bilgiCapi\)\s*/\s*2", d):
        hata.append("Y2 `hedefTasmasi` = (dokunmaTabani − bilgiCapi) / 2 değil (X97 #2: hedef ölçeksiz)")

    # Y3 — erken + öncelikli.
    k = oku(KATALOG)
    m = re.search(r"static func onyukle\(\)\s*\{(.*?)\n    \}", k, flags=re.S)
    if not m:
        hata.append("Y3 `SKBilgiKatalog.onyukle()` bulunamadı")
    else:
        if not re.search(r"Task\.detached\(priority:\s*\.userInitiated\)", m.group(1)):
            hata.append("Y3 katalog görevi `.userInitiated` değil (`.utility` yüklü makinede saniyeler bekler)")
    s = oku(SECIM)
    mi = re.search(r"private init\(\)\s*\{(.*?)\n    \}", s, flags=re.S)
    if not mi or not re.search(r"if mod == \.sk \{\s*SKBilgiKatalog\.onyukle\(\)", mi.group(1)):
        hata.append("Y3 `SKKabukSecimi.init` kabuk SK iken kataloğu başlatmıyor")
    if "SKBilgiKatalog.onyukle()" not in oku(KOKKABUK):
        hata.append("Y3 `SKKokKabuk` kataloğu başlatmıyor (Classic'ten SK'ye dönüş kapısı)")

    # Y4 — kelepçe yok + vakum sayımı.
    cagri = 0
    for f in sorted(SK.rglob("*.swift")):
        t = oku(f)
        if f == DUGME:
            continue
        cagri += len(re.findall(r"\bSKBilgiDugmesi\(", t))
        for mm in re.finditer(r"SKBilgiDugmesi\([^\n]*\)[ \t]*\n?[ \t]*\.frame\([^\n]*bilgiCapi", t):
            satir = t[: mm.start()].count("\n") + 1
            hata.append(f"Y4 {f.relative_to(KOK)}:{satir} çağıran ⓘ'ye `.frame(…bilgiCapi)` kelepçesi vuruyor")
    if cagri < ASGARI_CAGRI:
        print(f"🔴 VAKUM — SK'de yalnız {cagri} `SKBilgiDugmesi(` çağrısı (asgari {ASGARI_CAGRI}); tarama kör.")
        return 1

    if hata:
        print("🔴 SK BİLGİ AYAĞI — ⓘ'nin ayağı kataloğa ya da çağırana bağlı:")
        for h in hata:
            print(f"  ✕ {h}")
        print("\n  Emsal: SKBilgiDugmesi.body — ZStack { if katalog.hazir … } .frame(bilgiCapi) ·"
              " hedef `contentShape(inset(by: -hedefTasmasi))` · onyukle `.userInitiated`.")
        return 1

    print(f"✅ SK BİLGİ AYAĞI SABİT: kap ayağı bilgiCapi · hedef şekil 44 · katalog "
          f".userInitiated + SKKabukSecimi.init · {cagri} çağıranda kelepçe 0")
    return 0


sys.exit(main())
