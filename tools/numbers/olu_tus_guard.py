#!/usr/bin/env python3
"""
ÖLÜ TUŞ — düğme var, eylemi YOK (A8, 2026-09-14).

═══ ALET SÖZLEŞMESİ (AUTHENTICITY-KATMAN-0 §3) ═════════════════════════════

① NE ARIYOR
   Eylem gövdesi BOŞ ya da hiçbir şey yapmayan dokunma hedefleri:
     · `Button { }`  ·  `Button {  // yorum  }`
     · `.onTapGesture { }`
     · varsayılanı boş kapanış olan eylem parametresi:
       `var onX: () -> Void = {}`  ·  `onX: @escaping () -> Void = {}`

② NEREDE ARIYOR
   `CryptoHighway/**.swift` — TAMAMI. Nerede ARAMIYOR: test/araç ağaçları
   (`tools/`, `karne/`) ve `#Preview` blokları (önizleme oyuncu değildir).

③ NASIL YANILIR (adıyla, gizlemeden)
   · `Button(action:)` kapanışsız biçimi — YAKALANIR (aynı kalıp).
   · Eylemi bir değişkene atanmış düğme (`Button(action: eylem)`) —
     **KAÇAR**. Bilinçli sınır: o durumda eylem başka yerde ölçülür.
   · Varsayılanı boş AMA her çağrı yerinde doldurulan parametre —
     **YANLIŞ ALARM olabilir.** Bu yüzden çıktı "ihlal" demez: varsayılan
     boşsa AYRI listede "riskli varsayılan" olarak raporlanır.
     Bugünün kanıtı: `Market.onOpenTerminal` varsayılanı `{}` idi ve
     mühür onu "ZORUNLU parametre" sanıyordu — yani risk gerçek.

④ VAKUM SINAVI
   Bilinen kusuru YAKALAR + masum örnekte SUSAR; ikisi de kodda sınanır.
   Ayrıca ağaç küçükse (kök yanlış) kırmızı yanar.

⑤ SINIFLANDIRMA
   Her isabet ADAYDIR. Boş gövde = 🔴 ölü tuş (oyuncu dokunur, hiçbir şey
   olmaz). Boş varsayılan = 🟡 riskli (çağrı yerine bakılmalı).
   Mandal: taban dosyada, sıkılabilir.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
AGAC = KOK / "CryptoHighway"

BLOK_YORUM = re.compile(r"/\*[\s\S]*?\*/")
SATIR_YORUM = re.compile(r"(^|[^:])//[^\n]*")
ONIZLEME = re.compile(r"#Preview[^{]*\{")

# 🔴 MANDAL — sıkılabilir, gevşetilemez. Sayılar ÖLÇÜLDÜ (2026-09-14).
#
# ⚠ TABAN SIFIR OLAMAZDI ve bunu yazmak dürüstlüktür: 8 ölü tuş GERÇEKTEN
#   var. Ama hepsi ULAŞILAMAZ yüzeylerde — `MineRift` (6) ve
#   `CryptoHighwayHome` (2); ikisi de gezinme grafiğinde YOK.
#   ⇒ AUTHENTICITY-KATMAN-0 §5 sınıfı: 🟡 DİRİLİŞ BORCU, 🔴 canlı ihlal DEĞİL.
#     (GEREK-0065: ulaşılamayan yoldaki kusur canlı ihlal değildir.)
#   O ekranlar diriltilirse bu sayı ÖNCE sıfırlanır — diriliş bedeli.
OLU_TABANI = 8

# ⚠ 21 riskli varsayılanın 4'ü çağrı yerinde BOŞ kalıyor. DÖRDÜ DE ÖLÇÜLDÜ:
#   · FavoritesCoinsAndSearch.onAnyTap · TimeButtons.onAnyTap → YAN KANCA;
#     asıl eylem bileşenin İÇİNDE, boş bırakmak kusur değil.
#   · ProfileItem.onAttach (18/18 boş) → düğme `buttonVisible` ile çiziliyor
#     ve 18 çağrının 18'i `false` geçiyor; ağaçta `true` YOK ⇒ düğme HİÇ
#     çizilmiyor. Canlı ihlal DEĞİL. Varsayılan yine de `false`a çevrildi.
#   · ProfileItem.onTapAction (1 boş) → aynı gerekçe.
RISKLI_TABANI = 21
RISKLI_ADLARI: set[str] = set()


def yorumsuz(kod: str) -> str:
    return SATIR_YORUM.sub(r"\1", BLOK_YORUM.sub("", kod))


def onizlemesiz(kod: str) -> str:
    out, i = [], 0
    while True:
        m = ONIZLEME.search(kod, i)
        if not m:
            out.append(kod[i:])
            break
        out.append(kod[i:m.start()])
        d, j = 1, m.end()
        while j < len(kod) and d > 0:
            if kod[j] == "{":
                d += 1
            elif kod[j] == "}":
                d -= 1
            j += 1
        i = j
    return "".join(out)


# ── ① BOŞ EYLEM GÖVDESİ ──────────────────────────────────────────────────
# `Button {` / `.onTapGesture {` sonrası gövde YALNIZ boşlukla kapanıyorsa.
BOS_GOVDE = re.compile(r"(?:\bButton\s*\{|\.onTapGesture\s*\{)\s*\}")
# `Button(action: { })` biçimi.
BOS_ACTION = re.compile(r"\bButton\s*\(\s*action:\s*\{\s*\}")

# ── ② BOŞ VARSAYILAN EYLEM ───────────────────────────────────────────────
BOS_VARSAYILAN = re.compile(
    r"\b(?:var|let)\s+(on[A-Z]\w*)\s*:\s*\(\s*\)\s*->\s*Void\s*=\s*\{\s*\}"
    r"|(on[A-Z]\w*)\s*:\s*@escaping\s*\(\s*\)\s*->\s*Void\s*=\s*\{\s*\}"
)


def tara() -> tuple[list[str], list[str], int]:
    olu: list[str] = []
    riskli: list[str] = []
    dosyalar = sorted(AGAC.rglob("*.swift"))
    for p in dosyalar:
        ham = p.read_text(encoding="utf-8")
        g = onizlemesiz(yorumsuz(ham))
        rel = str(p.relative_to(KOK))
        for m in BOS_GOVDE.finditer(g):
            satir = g[:m.start()].count("\n") + 1
            olu.append(f"{rel}:{satir}  boş eylem gövdesi")
        for m in BOS_ACTION.finditer(g):
            satir = g[:m.start()].count("\n") + 1
            olu.append(f"{rel}:{satir}  Button(action: {{ }})")
        for m in BOS_VARSAYILAN.finditer(g):
            ad = m.group(1) or m.group(2)
            satir = g[:m.start()].count("\n") + 1
            riskli.append(f"{rel}:{satir}  `{ad}` varsayılanı boş kapanış")
    return olu, riskli, len(dosyalar)


def vakum() -> list[str]:
    h: list[str] = []
    # V1 — bilinen kusuru YAKALAR mı?
    if not BOS_GOVDE.search("Button { }"):
        h.append("VAKUM: boş gövde kalıbı `Button { }`i yakalamıyor.")
    if not BOS_GOVDE.search(".onTapGesture {   }"):
        h.append("VAKUM: boş gövde kalıbı boşluklu `.onTapGesture`ı yakalamıyor.")
    if not BOS_VARSAYILAN.search("var onOpenTerminal: () -> Void = {}"):
        h.append("VAKUM: boş varsayılan kalıbı bilinen biçimi yakalamıyor.")
    if not BOS_VARSAYILAN.search("onOpenSilkroad: @escaping () -> Void = {}"):
        h.append("VAKUM: boş varsayılan kalıbı `@escaping` biçimini yakalamıyor.")
    # V2 — masum örnekte SUSAR mı?
    if BOS_GOVDE.search("Button { router.pushMarket() }"):
        h.append("VAKUM: dolu gövdeli düğmeyi ölü sayıyor (fazla geniş).")
    if BOS_VARSAYILAN.search("var onTap: () -> Void = { hapticFeedback() }"):
        h.append("VAKUM: dolu varsayılanı riskli sayıyor (fazla geniş).")
    return h


def main() -> int:
    vh = vakum()
    olu, riskli, n = tara()

    print("═══ ÖLÜ TUŞ — düğme var, eylemi yok (A8) ═══")
    print()
    print(f"   taranan dosya : {n}")
    print(f"   🔴 ölü tuş     : {len(olu)}   (mandal {OLU_TABANI})")
    print(f"   🟡 riskli vars.: {len(riskli)}   (mandal {RISKLI_TABANI})")
    print()

    if n < 400:
        print(f"🔴 VAKUM: yalnız {n} dosya görüldü — kök yanlış olabilir.")
        return 1
    if vh:
        print("🔴 VAKUM SINAVI DÜŞTÜ — alet kendi kusurunu ölçemiyor:")
        for x in vh:
            print(f"   ✕ {x}")
        return 1

    for x in olu[:20]:
        print(f"   🔴 {x}")
    for x in riskli[:20]:
        print(f"   🟡 {x}")
    if len(olu) > 20 or len(riskli) > 20:
        print("   … (ilk 20 gösterildi)")

    kirmizi = 0
    if len(olu) > OLU_TABANI:
        print(f"\n🔴 ÖLÜ TUŞ MANDALI KIRILDI — {OLU_TABANI} → {len(olu)}.")
        print("   Oyuncu dokunur ve HİÇBİR ŞEY olmaz; bu, olmayan bir özelliği")
        print("   var gibi göstermektir (A8).")
        kirmizi += 1
    if len(riskli) > RISKLI_TABANI:
        print(f"\n🔴 RİSKLİ VARSAYILAN MANDALI KIRILDI — {RISKLI_TABANI} → {len(riskli)}.")
        print("   Boş varsayılan bir eylem, çağıran doldurmayı UNUTTUĞUNDA")
        print("   sessizce ölü tuşa döner. Bugün ölçüldü: `Market.onOpenTerminal`")
        print("   varsayılanı `{}` idi ve mühür onu 'ZORUNLU parametre' sanıyordu.")
        kirmizi += 1

    if kirmizi:
        return 1
    # ⚠ MESAJ MANDALI SÖYLER, "SIFIR" DEMEZ. İlk yazımda burada
    #   "ÖLÜ TUŞ YOK" yazıyordu ve mandal 8 iken bu bir YALANDI — aracın
    #   kendi vakum yasasını çiğnemesi (KATMAN-0 §6).
    if OLU_TABANI == 0 and RISKLI_TABANI == 0:
        print("🟢 ÖLÜ TUŞ YOK — her dokunma hedefinin bir eylemi var.")
    else:
        print(f"🟢 MANDAL TUTUYOR — ölü tuş {len(olu)} ≤ {OLU_TABANI} · "
              f"riskli varsayılan {len(riskli)} ≤ {RISKLI_TABANI}")
        print(f"   ⚠ BU 'SIFIR' DEĞİL: {len(olu)} ölü tuş GERÇEKTEN var, hepsi")
        print("     ULAŞILAMAZ yüzeyde (🟡 diriliş borcu). Canlı ihlal 0.")
    return 0


sys.exit(main())
