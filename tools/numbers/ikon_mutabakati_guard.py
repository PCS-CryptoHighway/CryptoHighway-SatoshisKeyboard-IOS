#!/usr/bin/env python3
"""
İKON ↔ ITEM MUTABAKATI — bir eşyanın görseli sessizce jenerik olamaz (21.1)

═══ ALARM NEDEN YANLIŞTI ═══════════════════════════════════════════════════
Plan kalemi *"ikon ↔ item mutabakatı (87 ↔ 41, önce sınıflandır)"* diyordu ve
kendi uyarısı haklı çıktı. ÖLÇÜM (2026-09-09):

    87 imageset = 42 TABAN ikon + 45 TIER TÜREVİ

45 türev elle çizilmiş varlık değil, `ContentPacks/gen-bushido-tiers.py`nin
15 kimlik ikonundan ürettiği paragon/ancient/primal varyantlarıdır. Yani 87
ile 41'i karşılaştırmak, üretilmiş bir kümeyi bir satır sayısıyla
karşılaştırmaktır. Gerçek mutabakat şudur ve TAMDIR:

    41 `case` eşlemesi ↔ 41 taban ikon  (+ `item-default`, bilinçli yedek)

Yani ortada 46'lık bir boşluk yoktu. Sınıflandırmasaydım "46 ikon sahipsiz"
diye bir manşet yazacaktım ([[feedback_ham_sayi_yaniltir]]).

═══ O HÂLDE BU NÖBET NİYE VAR ══════════════════════════════════════════════
Mutabakat bugün tam; onu tam TUTAN hiçbir şey yoktu. `ItemIcon.localAsset`
bilinmeyen kodda `nil` döner ve oyuncuya `item-default` gösterilir — sessizce.
Sunucuya yeni bir eşya girdiğinde ya da bir varlık adı değiştiğinde kimse
kırmızı görmez; oyuncu jenerik bir kutu görür ve o eşyanın KİMLİĞİ kaybolur.
Kayıp para değil ama BAĞ kaybıdır ve söylenmeden olur.

═══ DÖRT YASA ══════════════════════════════════════════════════════════════
  Y1  Eşlemenin gösterdiği her varlık gerçekten bundle'da olmalı.
      (yoksa `Image(asset)` BOŞ çizer — hata da vermez)
  Y2  `item-default` DIŞINDA ölü taban ikon olmamalı: varlık çizilmiş ama
      hiçbir kod onu göstermiyorsa iş yarım kalmıştır.
  Y3  Bir `itemCode` iki kez eşlenemez, bir varlık iki koda verilemez.
  Y4  Kimlik hattı (`BUSHIDO_`/`TEMPEST_`/`TETSU_`) ikonlarının ÜÇ tier
      varyantı da bulunmalı. Eksikse forge merdiveni sessizce taban ikona
      düşer — oyuncu yükseldiğini görmez. Zirve görseli SATIN ALINMAZ,
      yalnız kazanılır; o yüzden görünmesi şart.

⚠ YORUM AYIKLANIR: bu dosyanın aradığı `case "X": return "item-y"` deseni bir
yorum satırında da geçebilir ([[feedback_yorum_kodu_taklit_eder]]).
"""
import os
import re
import sys

KOK = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SWIFT = os.path.join(KOK, "CryptoHighway/Components/Common/ItemIcon.swift")
VARLIK = os.path.join(KOK, "CryptoHighway/Assets.xcassets/Images/items")

YEDEK = "item-default"                     # bilinçli jenerik — eşlenmez
TIER_EKLERI = ("paragon", "ancient", "primal")
KIMLIK_ONEKLERI = ("BUSHIDO_", "TEMPEST_", "TETSU_")

# Vakum eşikleri ÖLÇÜMDEN (2026-09-09): 41 eşleme · 42 taban · 45 türev.
# Budanmış bir ağaçta nöbet "temiz" demesin.
MIN_ESLEME = 30
MIN_TABAN = 30


def yorumsuz(kod: str) -> str:
    kod = re.sub(r"/\*.*?\*/", "", kod, flags=re.S)
    return re.sub(r"//[^\n]*", "", kod)


def main() -> int:
    if not os.path.isfile(SWIFT) or not os.path.isdir(VARLIK):
        print("🔴 VAKUM: ItemIcon.swift ya da items/ bulunamadı — kapsam yok.")
        return 1

    kod = yorumsuz(open(SWIFT, encoding="utf-8").read())
    esler = re.findall(r'case\s+"([A-Z0-9_]+)"\s*:\s*return\s+"(item-[a-z0-9\-]+)"', kod)

    mevcut = {d[: -len(".imageset")] for d in os.listdir(VARLIK) if d.endswith(".imageset")}
    taban = {a for a in mevcut if not re.search(r"-(%s)$" % "|".join(TIER_EKLERI), a)}

    if len(esler) < MIN_ESLEME or len(taban) < MIN_TABAN:
        print("🔴 VAKUM: %d eşleme · %d taban ikon (beklenen ≥%d / ≥%d) — ağaç budanmış."
              % (len(esler), len(taban), MIN_ESLEME, MIN_TABAN))
        return 1

    ihlal = []

    # Y1 — gösterilen varlık gerçekten var mı
    for kodAdi, varlik in esler:
        if varlik not in mevcut:
            ihlal.append("Y1 %s → `%s` varlığı YOK (boş çizer)" % (kodAdi, varlik))

    # Y2 — ölü taban ikon
    kullanilan = {v for _, v in esler}
    for olu in sorted(taban - kullanilan - {YEDEK}):
        ihlal.append("Y2 `%s` çizilmiş ama hiçbir itemCode onu göstermiyor" % olu)

    # Y3 — çift eşleme
    kodlar = [k for k, _ in esler]
    for k in sorted({k for k in kodlar if kodlar.count(k) > 1}):
        ihlal.append("Y3 `%s` iki kez eşlenmiş" % k)
    varliklar = [v for _, v in esler]
    for v in sorted({v for v in varliklar if varliklar.count(v) > 1}):
        ihlal.append("Y3 `%s` iki ayrı koda verilmiş" % v)

    # Y4 — kimlik hattının üç tier'ı
    for kodAdi, varlik in esler:
        if not kodAdi.startswith(KIMLIK_ONEKLERI):
            continue
        eksik = [e for e in TIER_EKLERI if "%s-%s" % (varlik, e) not in mevcut]
        if eksik:
            ihlal.append("Y4 %s → `%s` tier varyantı eksik: %s"
                         % (kodAdi, varlik, ", ".join(eksik)))

    if ihlal:
        print("🔴 İKON MUTABAKATI BOZUK — %d ihlal" % len(ihlal))
        for s in ihlal:
            print("   ✕", s)
        print("   Bir eşyanın görseli sessizce jenerikleşirse oyuncu o eşyanın")
        print("   KİMLİĞİNİ kaybeder; hata da alınmaz.")
        return 1

    kimlik = sum(1 for k, _ in esler if k.startswith(KIMLIK_ONEKLERI))
    print("✅ İKON MUTABAKATI TAM — %d eşleme ↔ %d taban ikon (+`%s` yedek) · "
          "%d kimlik ikonu × 3 tier tam · %d türev"
          % (len(esler), len(taban), YEDEK, kimlik, len(mevcut) - len(taban)))
    return 0


sys.exit(main())
