#!/usr/bin/env python3
"""
MEKANİĞİN ADI: QUANTUM REFORGE — eski varyantlar geri dönemez (T18, 2026-09-07)

═══ HÜKÜM ═══════════════════════════════════════════════════════════════════
The Reader (2026-09-07): **"Onun ismi Quantum Reforge"**

Ölçüm ona getirilmişti (3.14/3.15): aynı mekanik ÜÇ adla anılıyordu —
  · sunucu   : `refinement/` · `POST /refine`
  · oyuncu   : "Forge" (133 anahtar) · "Quantum Forge" (10) · "Refine" (49)
ve İKİ MÜHÜRLÜ KAYNAK ÇELİŞİYORDU (`glossary_naming` "Quantum" ↔ anayasa
"Forge"). Reader üçünü de reddetti ve DÖRDÜNCÜSÜNÜ koydu.

═══ KAPSAM — ÜÇ ŞEY AYRILIR, İKİSİNE DOKUNULMAZ ════════════════════════════
 1. MEKANİĞİN ADI (oyuncunun OKUDUĞU cümle) → **Quantum Reforge** / "reforge"
 2. EŞYA ADLARI (`RefineMaster`, `REFINE FIRE`) → [K] mühürlü, DEĞİŞMEZ:
    bunlar eşyadır, mekanik değil.
 3. ANAHTAR ADLARI (`forge.*`, `errors.refinement.*`) ve cümle-anahtarlar
    (`"Quantum Forge" = "Quantum Reforge"`) → **İÇ KİMLİK**, DEĞİŞMEZ.
    T18/4: oyuncu görmez; toplu yeniden adlandırma oynanan bir şey
    değiştirmez, yalnız risk üretir.

⇒ Bu nöbet YALNIZ DEĞER tarafını denetler. Anahtarın "Forge" demesi serbest;
oyuncuya "Forge" DEMEK yasak.

⚠ DÜRÜST SINIR: sözlük tabanlıdır. Yeni bir varyant ("forging" dışında bir
çekim, ya da başka bir dilde) görülürse listeye EKLENİR.

MUTASYON KANITI:
  MQ1 değere "Forge" geri konur       → 🔴
  MQ2 değere "Quantum Forge" konur    → 🔴
  MQ3 değere "refine" konur           → 🔴
  MQ4 dedektör körleştirilir          → 🔴 (vakum)
  MQ5 eşya adı korumasını sınar       → 🟢 KALMALI (RefineMaster ihlal DEĞİL)
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
DIZELER = [
    KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
]

# EŞYA ADLARI — [K] mühürlü, mekaniğin adı DEĞİL.
# ⚠ BÜYÜK HARFLİ HÂLLER DE KORUNUR: nöbet ilk koşuda
# "THE REFORGE PATH: REFINE MASTER → KEYBOARD" satırını ihlal saydı —
# oysa "REFINE MASTER" o EŞYANIN adının büyük harflisi. Koruma listesi
# BİÇİMLERİ de kapsamalı; yoksa nöbet yanlış alarm verir ve yanlış alarm
# veren nöbet bir hafta içinde kapatılır.
KORUNAN = [
    "RefineMaster", "Refine Master", "refineMaster",
    "REFINE MASTER", "REFINEMASTER",
    "REFINE FIRE", "RefineFire", "Refine Fire",
]

# Mekaniğin ESKİ adları — oyuncunun okuduğu cümlede geçemez.
ESKI_ADLAR = [
    (r"\bquantum forge\b", "eski ad 'Quantum Forge'"),
    (r"\bforge\w*", "eski ad 'Forge' (mekanik)"),
    (r"\brefine\w*", "sunucunun iç fiili 'refine' oyuncu metnine sızmış"),
    (r"\brefinement\b", "sunucunun iç adı 'refinement' oyuncu metnine sızmış"),
]

YENI_AD = "Quantum Reforge"
KANIT_ORNEGI = '"x" = "Select Item to Forge";'


def deger_of(satir: str):
    """Satırın DEĞER tarafı (anahtar İÇ KİMLİKTİR, denetlenmez)."""
    s = satir.strip()
    if not s or s.startswith(("//", "/*", "*")) or "=" not in s:
        return None
    if '" = "' in s:
        return s.rsplit('" = "', 1)[1]
    return s.split("=", 1)[1]


def ihlal(deger: str):
    temiz = deger
    for k in KORUNAN:
        temiz = temiz.replace(k, "")
    for desen, aciklama in ESKI_ADLAR:
        if re.search(desen, temiz, re.IGNORECASE):
            return aciklama
    return None


def main() -> int:
    # VAKUM 1 — dedektör bilinen-kötü örneği yakalıyor mu?
    if ihlal(deger_of(KANIT_ORNEGI) or "") is None:
        print("🔴 VAKUM: dedektör bilinen-kötü örneği YAKALAYAMADI — tarama kör")
        return 1
    # VAKUM 2 — eşya adı koruması ÇALIŞIYOR mu? (yanlış alarm üretmemeli)
    if ihlal('"Your RefineMaster level is too low."') is not None:
        print("🔴 VAKUM: eşya adı koruması ÇALIŞMIYOR — RefineMaster ihlal sayıldı")
        return 1

    bulgular = []
    okunan = 0
    yeni_ad_gecti = 0
    for yol in DIZELER:
        if not yol.exists():
            print(f"🔴 DİZE DOSYASI YOK: {yol.name}")
            return 1
        for no, l in enumerate(yol.read_text(encoding="utf-8").split("\n"), 1):
            d = deger_of(l)
            if d is None:
                continue
            okunan += 1
            if YENI_AD.lower() in d.lower():
                yeni_ad_gecti += 1
            a = ihlal(d)
            if a:
                bulgular.append(f"{yol.parent.name}:{no} — {a}\n      {l.strip()[:100]}")

    # VAKUM 3 — gerçekten bir sözlük okuduk mu, ve YENİ AD gerçekten var mı?
    if okunan < 1000:
        print(f"🔴 VAKUM: yalnız {okunan} değer okundu — tarama şüpheli")
        return 1
    if yeni_ad_gecti < 2:
        print(f"🔴 VAKUM: '{YENI_AD}' yalnız {yeni_ad_gecti} kez geçiyor — ad hiç kurulmamış olabilir")
        return 1

    if bulgular:
        print("🔴 MEKANİĞİN ESKİ ADI OYUNCU METNİNDE — %d BULGU" % len(bulgular))
        for b in bulgular[:20]:
            print(f"   · {b}")
        if len(bulgular) > 20:
            print(f"   … ve {len(bulgular) - 20} tane daha")
        print(f"\n   T18 (Reader): \"Onun ismi {YENI_AD}\".")
        print("   Anahtar adları ve EŞYA adları (RefineMaster) bu kuralın DIŞINDADIR.")
        return 1

    print(f"✅ mekaniğin adı tek: {YENI_AD} — {okunan} değer tarandı, ad {yeni_ad_gecti} kez geçiyor")
    return 0


if __name__ == "__main__":
    sys.exit(main())
