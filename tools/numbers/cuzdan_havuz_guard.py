#!/usr/bin/env python3
"""
CÜZDAN HAVUZ NÖBETİ — havuzun BOYU ile KALANI aynı sayı değildir (2026-08-22)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`UserWallet` iki büyüklük taşır ve ikisi de meşrudur:

  marketPoolAllocation   MARKET havuzunun BÜYÜKLÜĞÜ — Cüzdan'da "%10" şeridi
  marketAvailableBalance ŞU AN harcanabilen tavan   — LongShortSheet numpad'i

Açık bir pozisyonun marjı havuzdadır ama yeni emre verilemez. Yani ikisinin
AYRIŞMASI doğrudur; eşit olmaları yanlıştır.

🔴 BU AYRIM BİR KEZ SİLİNDİ ve aynı gün geri alındı. İkisi "aynı para için
iki farklı sayı" sanılıp İKİSİ DE sunucunun `marketAvailableP1x` alanına
bağlandı. O alan `getAvailableMarketMargin` = `maxRisk − usedMargin`, yani
havuzun boyu DEĞİL kalanı. Sonuç ölçüldü:

    1.000 P1X · 40 P1X açık pozisyonda
    Cüzdan:  %90 şeridi 900  ·  %10 şeridi 60  →  toplam 960
                                                  ↑ 60 P1X BUHARLAŞTI

Ders (kayda geçer): iki sayının farklı olması tek başına kusur değildir —
önce NEYİ ölçtükleri sorulur. "Ayrışıyor" bir teşhis değil, bir gözlemdir.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. 🔴 `marketPoolAllocation` gövdesi `marketAvailableP1x` OKUMAZ.
2. 🔴 O gövde havuz payını gerçekten TÜRETİR (dağıtım yüzdesi ya da %10).
3. 🔴 `marketAvailableBalance` gövdesi sunucu alanını OKUR — yoksa istemci
   sunucunun onurlandırmayacağı bir tavan vaat etmeye geri döner.
4. Gövdeler SABİT PENCEREYLE değil, süslü parantez dengesiyle bulunur.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
MODEL = IOS_KOK / "CryptoHighway" / "Model" / "UserWallet.swift"

SUNUCU_ALANI = "marketAvailableP1x"


def kodu_ayikla(src: str) -> str:
    """Yorumları söker — bu dosya kendi yasağını YORUMDA yazıyor."""
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def govde(kod: str, imza: str) -> str | None:
    """`imza`dan sonraki ilk `{`den dengeli kapanışına kadar."""
    i = kod.find(imza)
    if i < 0:
        return None
    a = kod.find("{", i)
    if a < 0:
        return None
    derinlik = 0
    for j in range(a, len(kod)):
        if kod[j] == "{":
            derinlik += 1
        elif kod[j] == "}":
            derinlik -= 1
            if derinlik == 0:
                return kod[a : j + 1]
    return None


def main() -> int:
    if not MODEL.exists():
        print(f"🔴 ÖLÇÜLEMEDİ: {MODEL} yok.")
        return 1

    ham = MODEL.read_text(encoding="utf-8")
    kod = kodu_ayikla(ham)

    # 🔴 VAKUM: ayıklayıcı ve gövde bulucu gerçekten çalışıyor mu?
    if kodu_ayikla("// var marketPoolAllocation: Double {").strip():
        print("🔴 DEDEKTÖR KÖR: yorum ayıklayıcı bozuk.")
        return 1
    if govde("func x() {\n  if a { b }\n}\n", "func x()") != "{\n  if a { b }\n}":
        print("🔴 DEDEKTÖR KÖR: gövde bulucu iç bloklarda dengeyi kaybediyor.")
        return 1
    if SUNUCU_ALANI not in kod:
        print(f"🔴 VAKUM: `{SUNUCU_ALANI}` dosyada hiç yok — sözleşme konusuz.")
        return 1

    havuz = govde(kod, "var marketPoolAllocation: Double")
    tavan = govde(kod, "var marketAvailableBalance: Double")
    sinyal = govde(kod, "var signalPoolAllocation: Double")
    pay = govde(kod, "private func dagitimPayi(")

    ihlaller: list[str] = []

    # ── 5. ÖLÜ DAĞITIM TABLOSU KAPISI
    # Sunucu her hesabı `percentage: pool === 'MAIN' ? 100 : 0` ile yaratır ve
    # iOS `setDistribution`u HİÇ çağırmaz → MARKET/SIGNAL satırları VAR ama 0.
    # Kapı olmadan `first(where:)` o satırı bulur, `× 0/100` yapar ve Cüzdan
    # oyuncunun TÜM parasını sıfır gösterir ("%90 · 0" · "%10 · 0").
    if pay is None:
        ihlaller.append(
            "`dagitimPayi(_:)` yok. Havuz payları dağıtım tablosunu doğrudan okuyorsa, "
            "sunucunun hiç doldurmadığı 0'lar Cüzdan'da tüm parayı sıfır gösterir."
        )
    elif not re.search(r">\s*0", pay):
        ihlaller.append(
            "`dagitimPayi(_:)` anlamlılık kapısı taşımıyor (`> 0` yok). Bir kaydın VAR "
            "OLMASI anlamlı olduğunu göstermez — doldurulmamış varsayılan 0'lar geçer."
        )
    for ad, g in (("marketPoolAllocation", havuz), ("signalPoolAllocation", sinyal)):
        if g is None:
            ihlaller.append(f"`{ad}` bulunamadı — yeniden adlandırıldıysa nöbet güncellenmeli.")
        elif "dagitimPayi" not in g:
            ihlaller.append(
                f"`{ad}` dağıtım tablosunu KAPISIZ okuyor (`dagitimPayi` çağrısı yok). "
                "Sunucudaki 0'lar doğrudan ekrana düşer."
            )
    if havuz is None:
        ihlaller.append("`marketPoolAllocation` bulunamadı — yeniden adlandırıldıysa nöbet güncellenmeli.")
    if tavan is None:
        ihlaller.append("`marketAvailableBalance` bulunamadı — yeniden adlandırıldıysa nöbet güncellenmeli.")

    if havuz is not None:
        if SUNUCU_ALANI in havuz:
            ihlaller.append(
                f"`marketPoolAllocation` gövdesi `{SUNUCU_ALANI}` OKUYOR. O alan havuzun "
                "BOYU değil KALANI (maxRisk − usedMargin). Açık pozisyon varken Cüzdan "
                "havuzu eksik gösterir ve %90+%10 şeritleri toplamı tutmaz — para "
                "ekranda buharlaşır."
            )
        if not re.search(r"distributions|0\.1\b", havuz):
            ihlaller.append(
                "`marketPoolAllocation` havuz payını TÜRETMİYOR (ne `distributions` ne "
                "%10 tabanı). Havuzun boyu bir yerden hesaplanmalı."
            )

    if tavan is not None and SUNUCU_ALANI not in tavan:
        ihlaller.append(
            f"`marketAvailableBalance` gövdesi `{SUNUCU_ALANI}` OKUMUYOR. İstemci yine "
            "sunucunun onurlandırmayacağı bir tavan vaat eder (açık marj düşülmez)."
        )

    if ihlaller:
        print(f"🔴 CÜZDAN HAVUZ SÖZLEŞMESİ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ CÜZDAN HAVUZ SÖZLEŞMESİ TEMİZ")
    print("   · `marketPoolAllocation` havuzun BOYUNU türetiyor (sunucu marjını okumuyor)")
    print("   · `marketAvailableBalance` sunucunun söylediği KALANI okuyor")
    print("   ⚠ KAPSAM: yalnız bu iki gövdenin kaynağı denetlenir; sayıların")
    print("     doğruluğu sunucu testlerinin işidir.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
