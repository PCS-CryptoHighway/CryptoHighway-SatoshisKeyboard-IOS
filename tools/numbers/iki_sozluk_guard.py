#!/usr/bin/env python3
"""İKİ SÖZLÜK — ücretli tier'ın VERDİĞİ bir eşya "yalnız kazanılır" denemez
(PK-doktrin-01).

═══ KALEM NE DİYORDU, ÖLÇÜM NE BULDU ══════════════════════════════════════
PK-doktrin-01: *"Abonelik karşılaştırma şeridi MASTER SATIYOR — aynı oyun
Forge'da 'drop'lardan kazan' diyor. İki sözlük, iki ekran, tek oyun."*

İKİ TARAF DA CANLI ve ölçüldü:
  · SATIŞ  `SubscriptionCompareStrip` → "Masters: — / 1 / 2 / 4"
  · SUNUCU `tier-grant.config.ts` → Tier 2 `APS_MASTER`; Tier 3/4 ayrıca
    `ALL_FUNCTION_EQUIPMENT_CODES` paketiyle **`REFINE_MASTER` +10**
  · METİN  `forge.err.masterNone` / `forge.status.rmRequired.none` →
    *"RefineMaster +%d required — earn one from drops"*

🔴 AMA ORTADA BİR YALAN YOK — VE BU AYRIM ÖNEMLİ:
metinlerin hiçbiri **"YALNIZ"** demiyor. Sıkışmış bir oyuncuya ÜCRETSİZ yolu
söylüyorlar. Oraya *"ya da abonelik verir"* eklemek, bir HATA DURUMUNU satış
konuşmasına çevirirdi — doktrinin ayrıca yasakladığı şey (mağaza dili hata
ekranına sızamaz). ⇒ Metin DEĞİŞTİRİLMEDİ.

Gerçek risk BUGÜN değil YARIN: biri *"sadece drop'tan"* / *"only from drops"*
yazdığı an, ücretli tier'ın verdiği bir eşya hakkında YALAN doğar ve hiçbir
kapı bakmaz. Bu nöbet o günü bugünden yakalar.

═══ NE ÖLÇER ══════════════════════════════════════════════════════════════
K1 · Ücretli tier'ların verdiği eşya KODLARI sunucudan SEMBOLLE okunur
     (`ALL_FUNCTION_EQUIPMENT_CODES` · `masters:` blokları). Sembol
     bulunamazsa VAKUM — "ihlal yok" bir körlük olamaz.
K2 · Katalogda o eşyaların ADI geçen her DEĞER, MÜNHASIRLIK kalıbına karşı
     sınanır (`only from` · `yalnız … kazan` · `sadece drop` · `never sold` …).
     Eşleşme varsa: oyun, sattığı şeye "satılmaz/yalnız kazanılır" diyor.
K3 · Sayı MANDALLI (bugün 0) — yarın doğacak ilk münhasırlık iddiası kırar.

⚠ SINIR: P1X bu nöbetin KONUSU DEĞİL. "P1X asla satılmaz" bir DOKUNULMAZDIR
  ve gerçektir — hiçbir tier P1X vermiyor (`p1x: '0'`, ölçüldü). Bu nöbet
  yalnız EŞYA tarafını, yani sözlüğün çatallandığı yeri tutar.
"""
import json
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS = Path(__file__).resolve().parents[2]
SUNUCU_ADAYLARI = ortak_adaylar("ev")
GRANT = "src/features/subscription/grant/tier-grant.config.ts"
TABLOLAR = {
    "en": IOS / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": IOS / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
TABAN = Path(__file__).with_name("iki_sozluk_taban.json")
SATIR = re.compile(r'^\s*"([^"\\]*(?:\\.[^"\\]*)*)"\s*=\s*"([^"\\]*(?:\\.[^"\\]*)*)"\s*;')
KOD = re.compile(r"'([A-Z][A-Z0-9_]{3,})'")
# Münhasırlık iddiası — "bu YALNIZ kazanılır / asla satılmaz".
MUNHASIR = re.compile(
    r"only from drop|drops only|only by playing|only earned|never sold|cannot be (?:bought|purchased)|"
    r"yalnız drop|sadece drop|yalnızca drop|asla satılmaz|satın alınamaz|yalnız(?:ca)? kazanıl",
    re.I)
# Eşyanın oyuncuya görünen adı ↔ kod eşlemesi (kod adı metinde geçmez).
AD = {
    "REFINE_MASTER": ("refinemaster", "refine master"),
    "APS_MASTER": ("aps master",),
    "OMEGATSU_MASTER": ("omegatsu master",),
    "FIRE_MASTER": ("fire master",),
    "ATACK_MASTER": ("attack master",),
    "KEYBOARD": ("keyboard",),
}


def sunucu_metni():
    for kok in SUNUCU_ADAYLARI:
        p = kok / GRANT
        if p.exists():
            return p.read_text(encoding="utf-8"), str(p)
    return None, "sunucu deposu bulunamadı"


def oku(yol: Path):
    d = {}
    if yol.exists():
        for satir in yol.read_text(encoding="utf-8").splitlines():
            m = SATIR.match(satir)
            if m:
                d.setdefault(m.group(1), m.group(2))
    return d


def main() -> int:
    metin, kaynak = sunucu_metni()
    if metin is None:
        print(f"🔴 VAKUM: {kaynak} — ücretli tier'ın NE VERDİĞİ okunamadı.")
        return 1

    # K1 — verilen eşya kodları (fonksiyon paketi + masters blokları)
    # 🔴 VAKUM KAPISI TOPLAM SAYIYA BAKAMAZ — MI4 MUTASYONU BUNU ÖĞRETTİ.
    # İlk yazımım iki kaynağı birleştirip "≥3 kod bulundu" diyordu. Sembol
    # `ALL_FUNCTION_EQUIPMENT_CODES` yeniden adlandırıldığında `masters:`
    # blokları hâlâ 4 kod veriyordu → eşik aşılıyor, nöbet YEŞİL kalıyor ve
    # `REFINE_MASTER` + `KEYBOARD` kapsamdan SESSİZCE düşüyordu. Kısmi kayıp,
    # tam kapsamla AYNI ŞEKLE sahipti ([[feedback_vakum_basari]]).
    # ⇒ Her KAYNAK ayrı ayrı çözülmeli; biri boşsa ölçüm yapılmamıştır.
    fonksiyon, masters_kodlari = set(), set()
    m = re.search(r"ALL_FUNCTION_EQUIPMENT_CODES\s*=\s*\[([^\]]*)\]", metin, re.S)
    if m:
        fonksiyon = set(KOD.findall(m.group(1)))
    for mm in re.finditer(r"masters:\s*\[([^\]]*)\]", metin, re.S):
        masters_kodlari |= set(KOD.findall(mm.group(1)))

    eksik = []
    if not fonksiyon:
        eksik.append("`ALL_FUNCTION_EQUIPMENT_CODES` (fonksiyon ekipmanı paketi)")
    if not masters_kodlari:
        eksik.append("`masters:` blokları")
    if eksik:
        print("🔴 VAKUM: ücretli tier kaynaklarından biri ÇÖZÜLEMEDİ — "
              + " · ".join(eksik) + ".\n   Sembol taşındıysa nöbet GÜNCELLENİR; "
              "kısmi kapsamla 'ihlal yok' demek KÖRLÜKTÜR.\n   kaynak: " + kaynak)
        return 1

    verilen = fonksiyon | masters_kodlari
    if len(verilen) < 5:
        print(f"🔴 VAKUM: ücretli tier'da yalnız {len(verilen)} eşya kodu bulundu "
              f"({sorted(verilen)}) — kapsam beklenenin altında.")
        return 1

    en, tr = oku(TABLOLAR["en"]), oku(TABLOLAR["tr"])
    if len(en) < 1000 or len(tr) < 1000:
        print(f"🔴 VAKUM: katalog okunamadı (en={len(en)} tr={len(tr)}).")
        return 1

    # K2 — satılan eşyanın adını anan DEĞERLERDE münhasırlık iddiası
    ihlal = []
    izlenen = {k: v for k, v in AD.items() if k in verilen}
    for dil, tablo in (("en", en), ("tr", tr)):
        for anahtar, deger in tablo.items():
            d = deger.lower()
            if not MUNHASIR.search(deger):
                continue
            for kod, adlar in izlenen.items():
                if any(a in d for a in adlar):
                    ihlal.append((dil, anahtar, kod, deger))
                    break

    kirmizi = 0
    n = len(ihlal)
    if ihlal:
        print(f"🔴 İKİ SÖZLÜK: {n} satır, ÜCRETLİ TIER'IN VERDİĞİ bir eşya için "
              "münhasırlık iddia ediyor")
        for dil, anahtar, kod, deger in ihlal[:10]:
            print(f"   · {dil} {anahtar[:44]!r} [{kod}]")
            print(f"       {deger[:110]!r}")

    taban = json.loads(TABAN.read_text(encoding="utf-8")) if TABAN.exists() else None
    if taban is None:
        TABAN.write_text(json.dumps({"ihlal": n}, ensure_ascii=False, indent=1) + "\n",
                         encoding="utf-8")
        print(f"ⓘ TABAN DOĞDU: ihlal {n}")
    else:
        t = taban["ihlal"]
        if n > t:
            kirmizi = 1
            print(f"🔴 MANDAL KIRILDI — taban {t}, şimdi {n}")

    if not kirmizi and not ihlal:
        print(f"✅ İKİ SÖZLÜK TEMİZ — ücretli tier {len(verilen)} eşya veriyor "
              f"({len(izlenen)} tanesinin oyuncu adı izleniyor); hiçbir metin onlar için "
              "'yalnız kazanılır / asla satılmaz' demiyor")
        print("   ⚠ SINIR: P1X bu nöbetin konusu DEĞİL — hiçbir tier P1X vermiyor "
              "(`p1x: '0'`), 'P1X asla satılmaz' GERÇEKTİR.")
    return kirmizi


if __name__ == "__main__":
    sys.exit(main())
