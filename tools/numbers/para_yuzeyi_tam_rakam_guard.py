#!/usr/bin/env python3
"""
PARA YÜZEYİ TAM RAKAM NÖBETİ — "para yüzeyinde rakam DAİMA tam; yalnız efor
sayaçları ölçeklenebilir" (2026-09-10)

═══ NİYE VAR ════════════════════════════════════════════════════════════════
SAYI POLİTİKASI §7b.2 (TrueScale.swift başlığı): bakiye · fiyat · PnL ·
maliyet/fiyat etiketi · bakiyeye yazılan ödül · uyarı → FACT, ASLA kısaltılmaz.
`fact_balance.py` yalnız BAKİYE ADLARINI tarıyordu (p1xBalance · goldBalance ·
pnl…); bugünkü sayımda (60 `formatToShortNumber` çağrısı, hepsi sınıflandırıldı)
altı yerde PARA kısaltılıyordu ve hiçbir nöbet görmüyordu:
  · etkinlik ödülü "+1.5K Gold" ve "+%@ GOLD SETTLED"   (LiveEventDetailView)
  · Highway Pass basamak ödülü "+1.5Kg"                 (HighwayPassView ×2)
  · VIP aylık Gold maaşı                                (VIPStatusView)
  · cüzdan eşiği "1M P1X" (Wallet milestone)            (Wallet)
  · "yetersiz P1X" uyarısı "1M"                         (LFAStore → LFACost)
Ölçülen ve MEŞRU kalanlar (efor/sayaç/hacim ya da R1 performans penceresi):
combo · streak · score · points · members · volume24h · quoteVolume ·
projectedUsd (canlı projeksiyon, performans sürerken) · formatVol (24s hacim).

═══ YASALAR (yorumlar sökülerek) ═══════════════════════════════════════════
  Y1  PARA KISALTILMAZ: `formatToShortNumber(` çağrısının argümanı PARA
      kalıbı taşımaz (gold · usd · stipend · price · cost · fee · pnl ·
      balance · entry · liq · realized · profit · milestone). İstisna listesi
      ADIYLA ve GEREKÇESİYLE burada (`IZINLI_PARA`).
  Y2  YEREL KISALTICI DOĞMAZ: aynı satırda 1_000/1e3/1_000_000 çarpanı ve
      "K"/"M"/"B" son-eki üreten yardımcı yalnız BEYAZ LİSTEDE (formatCombo ·
      formatOnlineCount · compactNumber · SymbolFormatting). Yeni biri doğarsa
      önce sınıflandırılır: para mı efor mu.
  Y3  ALTI YÜZEY EXACT: yukarıdaki altı yerin her biri `TrueScale.exact(` ya da
      `onegetsuP1XExact` okur — kısaltmaya geri dönüş kırmızı.
  VAKUM: Swift < 300 · `formatToShortNumber(` çağrısı < 30 · pin dosyası yoksa → exit 2.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
# `entry`/`liq` ÇIPLAK yazılmaz: `entry.score` (sıralama satırı) para değildir —
# ilk koşumda yanlış pozitif verdi. Para anlamı taşıyan tam adlarla aranır.
PARA = re.compile(r"gold|usd|stipend|price|cost|fee|pnl|balance|entryPrice|liquidation|realized|profit|milestone", re.I)
# (dosya adı, argüman parçası) → gerekçe. Buraya girmek bir HÜKÜM ister.
IZINLI_PARA = {
    ("HeaderView.swift", "projectedUsd"): "R1 · canlı projeksiyon, performans sürerken; ledger değil (§7b.3)",
}
KISALTICI = re.compile(r"(1_000_000_000|1_000_000|1_000|1e9|1e6|1e3)[^\n]{0,90}\"[KMBTQ]\"")
KISALTICI_BEYAZ = {"LFAStore.swift", "HeaderView.swift", "FullPathCostView.swift", "SymbolFormatting.swift"}
PINLER = [
    ("View/Main/LiveEventDetailView.swift", "TrueScale.exact(gold, dil: AppLocale.paraDili)", 2),
    ("View/Main/HighwayPassView.swift", "TrueScale.exact(tier.deltaGold, dil: AppLocale.paraDili)", 1),
    ("View/Main/HighwayPassView.swift", "TrueScale.exact(next.deltaGold, dil: AppLocale.paraDili)", 1),
    ("View/Main/VIP/VIPStatusView.swift", "TrueScale.exact(stipend, dil: AppLocale.paraDili)", 1),
    # dalga-8 (2026-10-03, h.34 + KARAR 52): P1X yüzeyleri tam SANAL $'a geçti —
    # `P1XSymbol.dolar` (÷100, `SKSanalDolar.metin`, iki hane, kısaltmasız).
    ("View/Main/Profile/ProfileSubViews/Wallet.swift", "P1XSymbol.dolar(Double(v), dil: AppLocale.paraDili)", 1),
    ("Model/LFAStore.swift", "LFACost.onegetsuP1XExact", 1),
    ("Utils/LFACost.swift", "static var onegetsuP1XExact", 1),
    # kahraman kartı P1X pili — bakiye, yerel `n` adıyla geçtiği için fact_balance kördü
    ("NewComponents/Activity/CharacterHeroCard.swift", "P1XSymbol.dolar(userVM.wallet?.p1xBalance", 1),
]
CAGRI = re.compile(r"formatToShortNumber\(([^()]*(?:\([^()]*\))?[^()]*)\)")


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def main() -> int:
    swift = [p for p in KAYNAK.rglob("*.swift") if not any(b.startswith(".") for b in p.parts)]
    if len(swift) < 300:
        print("🔴 VAKUM: %d Swift dosyası" % len(swift)); return 2
    ihlal, toplam = [], 0
    for f in swift:
        k = yorumsuz(f.read_text(encoding="utf-8", errors="replace"))
        for m in CAGRI.finditer(k):
            toplam += 1
            arg = m.group(1)
            if PARA.search(arg):
                izin = next((g for (d, a), g in IZINLI_PARA.items() if d == f.name and a in arg), None)
                if izin is None:
                    ihlal.append("Y1 %s `formatToShortNumber(%s)` — para yüzeyi kısaltılıyor" % (f.name, arg.strip()[:50]))
        if f.name not in KISALTICI_BEYAZ and KISALTICI.search(k):
            ihlal.append("Y2 %s yerel K/M kısaltıcı doğmuş — önce sınıflandır (para mı efor mu)" % f.name)
    if toplam < 30:
        print("🔴 VAKUM: yalnız %d `formatToShortNumber(` çağrısı çözüldü — tarama bozuk" % toplam); return 2
    for rel, pin, en_az in PINLER:
        p = KAYNAK / rel
        if not p.exists():
            print("🔴 VAKUM: pin dosyası yok — %s" % rel); return 2
        n = yorumsuz(p.read_text(encoding="utf-8", errors="replace")).count(pin)
        if n < en_az:
            ihlal.append("Y3 %s `%s` %d/%d — para yüzeyi tam rakamdan düşmüş" % (rel.split("/")[-1], pin, n, en_az))
    if ihlal:
        print("🔴 PARA YÜZEYİ TAM RAKAM: %d ihlal" % len(ihlal))
        for s in ihlal[:20]:
            print("   ✕ %s" % s)
        return 1
    print("✅ PARA YÜZEYİ TAM RAKAM TEMİZ — %d kısaltma çağrısı sınıflandı (para 0, izinli %d) · yerel kısaltıcı yalnız beyaz listede · %d pin yerinde"
          % (toplam, len(IZINLI_PARA), len(PINLER)))
    return 0


if __name__ == "__main__":
    # ⚠ BU SATIR BİR BİÇİM TERCİHİ DEĞİL, KEŞİF ŞARTIDIR: `tools/nobetler.sh`
    #   nöbetleri `sys.exit(main())` desenine bakarak bulur. Burada eskiden
    #   ara değişkenli bir kuyruk vardı (`_kod = main(); sys.exit(_kod)`) ve
    #   desene takılmadığı için bu nöbet süitin "nöbet DEĞİL" listesindeydi:
    #   yazılmış bir yasa hiç sorulmuyordu. (Keşfe girdiği ilk turda Y2
    #   kırmızı yandı ve gerçek bir ihlal buldu — av defterindeki yerel K/M
    #   kısaltıcısı.)
    sys.exit(main())
