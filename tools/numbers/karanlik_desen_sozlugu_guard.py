#!/usr/bin/env python3
"""
KARANLIK DESEN SÖZLÜĞÜ NÖBETİ — çapa fiyat · sahte kıtlık · kayıp-korkusu tutma · dış satış (anayasa paywall kuralları, 2026-09-10)

═══ NİYE VAR ════════════════════════════════════════════════════════════════
Üç anayasa kuralı bugün TUTUYOR ama hiçbir kapı ölçmüyordu (08-25 denetimi:
KAPISIZ/KISMEN): (1) üstü çizili çapa fiyat ve "Save $X vs monthly" kalıbı
yok — EN/TR'de 0, Swift'te `.strikethrough(` 0; (2) "SOLD OUT" benzeri sahte
kıtlık etiketi ve uygulama-dışı satış yönlendirmesi yok; (3) "Rate Locked While
Subscribed" gibi kayıp korkusuyla tutma cümlesi yok. Ölçülmeyen yasa temennidir:
bir copy turu bunlardan birini bir günde geri getirir.

⚠ DÜRÜST SINIR — BU BİR SÖZLÜKTÜR, ANLAM ÇÖZÜCÜ DEĞİL (hiz_skor_satilmaz emsali):
yakaladığı şey listelediği KALIPLARDIR; yeni bir dille yazılmış aynı desen
buradan geçer. Yeni kalıp görülünce LİSTEYE EKLENİR.

═══ YASALAR ═════════════════════════════════════════════════════════════════
  Y1  ÇAPA FİYAT: Swift'te `.strikethrough(` (yorumsuz) → 0; EN/TR değerlerinde
      `Save $` · `SAVE $` · `% OFF` · `vs monthly` · `aylığa göre tasarruf` → 0.
  Y2  SAHTE KITLIK: EN/TR değerlerinde `SOLD OUT` · `TÜKENDİ` · `only N left` ·
      `son N adet/koltuk` · `last chance` · `son şans` · `<sayı> dolmadan` ·
      `before the first <sayı> fill up` · `dolmak üzere` · `filling up fast` → 0.
      ⚠ Kıtlığın KENDİSİ yasak değil (kurucu kontenjanı gerçek ve sunucu
      sayaçlı); yasak olan DOLUYORMUŞ imasıyla aciliyet üretmektir.
  Y3  KAYIP-KORKUSU TUTMA: `rate locked` · `locked while subscribed` ·
      `while you('re| are) subscribed` · `abone kaldığın sürece` · `iptal edersen
      kaybedersin` → 0.
  Y4  DIŞ SATIŞ: Swift'te `http(s)://` literali `checkout|/buy|/purchase|shop.` taşırsa
      → 0 (apple.com destek/abonelik yönetim adresleri muaf).
  Y5  VAKUM: EN/TR < 1000 anahtar ya da Swift < 300 dosya → ölçüm yok.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
TABLOLAR = {
    "en": KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
STRINGS = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
KALIPLAR = {
    # `% OFF` yalnız FİYAT bağlamında: "shaving 0.9% off the odds" (tier öğretisi,
    # drop olasılığı) bir indirim değildir — ilk yazım onu yakaladı (yanlış pozitif).
    "Y1 çapa fiyat": re.compile(r"Save \$|SAVE \$|\bSAVE \d+%|\d+% off\s+(?:the\s+)?(?:price|monthly|annual|yearly|plan|first)\b|vs\.? monthly|aylığa göre tasarruf", re.I),
    # 🔴 2026-09-17 — "SAYI + DOLMAK" KALIBI EKLENDİ (hüküm 21.287).
    #   Yakalanmayan gerçek örnek: "İlk 10.000 dolmadan koltuğunu say." /
    #   "Count your seat before the first 10,000 fill up." Kıtlık GERÇEKTİ
    #   (sunucu sayaçlı, EARLY_USER_TOTAL_SLOTS = 10_000) ama cümle DOLUYOR
    #   imasıyla aciliyet üretiyordu; ölçümde kontenjanın ~%0,2'si doluydu.
    #   Kalıp SAYIYA çapalı: çıplak "dolmadan" yakalanmaz, çünkü "süre
    #   dolmadan iptal et" MEŞRU bir abonelik cümlesidir ve onu yakalamak
    #   kalıcı yanlış alarm olurdu.
    "Y2 sahte kıtlık": re.compile(r"\bSOLD OUT\b|\bTÜKENDİ\b|\bonly \d+ left\b|\bson \d+ (adet|koltuk)\b|\blast chance\b|\bson şans\b|\b\d[\d.,]* dolmadan\b|\bbefore the first \d[\d.,]* fill up\b|\bdolmak üzere\b|\bfilling up fast\b", re.I),
    "Y3 kayıp-korkusu tutma": re.compile(r"rate locked|locked while subscribed|while you(?:'re| are) subscribed|abone kaldığın sürece|iptal edersen kaybedersin", re.I),
}
DIS_SATIS = re.compile(r"https?://[^\"\s]*(?:checkout|/buy\b|/purchase\b|shop\.)", re.I)
MUAF_URL = re.compile(r"apple\.com|support\.apple|itunes\.apple", re.I)


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def tablo(p: Path) -> dict:
    t = {}
    for satir in p.read_text(encoding="utf-8").splitlines():
        m = STRINGS.match(satir)
        if m:
            t[m.group(1)] = m.group(2)
    return t


# Y2 dar muafiyet — anahtar başına, gerekçeli. Kalıp «TÜKENDİ» SATIŞ kıtlığı içindir; aşağıdakiler oyuncunun kendi SANAL
# planının nakdinin bittiğini söyleyen veri satırıdır (aciliyet yok, satın alma yok). Server sözü, Onay 233 mühürlü.
Y2_MUAF = {
    "sk.train.p14.defter.not.dry": "P14 dolum defteri notu: hızlı planın sanal nakdi bitti (pilot P14-Y032 :617)",
    "sk.train.p14.karne.nakitTukendi": "P14 karne UCUZ ADIM satırı: hızlı planın sanal nakdinin bittiği adım (pilot :679)",
}


def main() -> int:
    for p in TABLOLAR.values():
        if not p.exists():
            print("🔴 VAKUM: sözlük yok — %s" % p.name); return 2
    t = {dil: tablo(p) for dil, p in TABLOLAR.items()}
    if any(len(v) < 1000 for v in t.values()):
        print("🔴 VAKUM: tablo çözülemedi"); return 2
    ihlal = []
    for dil, tt in t.items():
        for k, v in tt.items():
            for ad, rx in KALIPLAR.items():
                if ad.startswith("Y2") and k in Y2_MUAF:
                    continue
                if rx.search(v):
                    ihlal.append("%s · %s `%s`: %s" % (ad, dil, k, v[:60]))
    tarama = 0
    for f in KAYNAK.rglob("*.swift"):
        if any(part.startswith(".") for part in f.parts):
            continue
        tarama += 1
        s = yorumsuz(f.read_text(encoding="utf-8", errors="replace"))
        if ".strikethrough(" in s:
            ihlal.append("Y1 çapa fiyat · %s `.strikethrough(` — üstü çizili çapa fiyat" % f.name)
        for m in DIS_SATIS.finditer(s):
            if not MUAF_URL.search(m.group(0)):
                ihlal.append("Y4 dış satış · %s `%s`" % (f.name, m.group(0)[:70]))
        for ad, rx in KALIPLAR.items():
            for lit in re.findall(r'"((?:[^"\\]|\\.)*)"', s):
                if rx.search(lit):
                    ihlal.append("%s · %s literal `%s`" % (ad, f.name, lit[:60]))
    if tarama < 300:
        print("🔴 VAKUM: %d Swift dosyası (< 300)" % tarama); return 2
    if ihlal:
        print("🔴 KARANLIK DESEN: %d ihlal" % len(ihlal))
        for s in ihlal[:20]:
            print("   ✕ %s" % s)
        return 1
    print("✅ KARANLIK DESEN YOK — çapa fiyat 0 · sahte kıtlık 0 · kayıp-korkusu tutma 0 · dış satış 0 (%d dosya · %d+%d anahtar)"
          % (tarama, len(t["en"]), len(t["tr"])))
    return 0


sys.exit(main())
