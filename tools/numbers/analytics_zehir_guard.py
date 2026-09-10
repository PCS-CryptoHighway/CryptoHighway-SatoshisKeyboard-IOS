#!/usr/bin/env python3
"""
ANALİTİK ZEHİR NÖBETİ — kalıcı ret kuyruğu zehirleyemez (PK-surec-19 kökü, 2026-09-10)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`AnalyticsManager.flush()` HER başarısızlıkta 50'lik batch'i kuyruğun ÖNÜNE geri
koyup diske yazıyordu — 400 gibi KALICI bir ret de. Sunucu beyaz listesi tek
kaçak adla tüm gövdeyi 400'e düşürür: aynı batch her flush'ta yeniden denenir,
aynı 400 → oyuncunun TÜM telemetrisi (purchase_success · trade_submit ·
paywall_view) uygulama yeniden başlasa da sonsuza dek ölür. 2026-08-22'de
`ayar_satiri_olay_guard` bunu TEŞHİS etmişti (zehirli hap); mekanizma bugün
kapandı: 4xx (408/429 hariç) DÜŞÜRÜLÜR ve sayılır, yalnız geçici hata geri konur.

═══ YASALAR ═════════════════════════════════════════════════════════════════
  Y1  `flush()` başarısızlık dalı `kaliciRet(` ile SINIFLANDIRIR ve `buffer.insert(contentsOf: batch`
      YALNIZ o sınıflandırmanın geçici (else) dalında geçer — koşulsuz geri koyma YOK.
  Y2  `kaliciRet` ŞEKLİ: `(400..<500).contains(status)` VE 408 VE 429 dışlanır
      (zaman aşımı ve oran sınırı geçicidir; onları düşürmek de bir kayıptır).
  Y3  VAKUM: `func flush()` ve `.failure` dalı bulunamazsa ölçüm yok.
Yorumlar sökülerek ölçülür.
"""
import os
import re
import sys

IOS = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
AM = os.path.join(IOS, "CryptoHighway", "Service", "AnalyticsManager.swift")


def yorumsuz(s):
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def main() -> int:
    if not os.path.isfile(AM):
        print("🔴 VAKUM: AnalyticsManager.swift yok"); return 1
    s = yorumsuz(open(AM, encoding="utf-8").read())
    ihlal = []
    m = re.search(r"func flush\(\)\s*\{(.*?)\n    \}", s, flags=re.S)
    if not m:
        print("🔴 VAKUM: `func flush()` bulunamadı (Y3)"); return 1
    govde = m.group(1)
    f = re.search(r"if case \.failure(?:\(let \w+\))? = completion \{", govde)
    if not f:
        print("🔴 VAKUM: flush() içinde `.failure` dalı bulunamadı (Y3)"); return 1
    # Dış blok küme eşleyerek alınır — içteki `} else {` (kalıcı/geçici ayrımı) bloğu bölmesin.
    bas = f.end() - 1
    d = 0; son = None
    for i in range(bas, len(govde)):
        if govde[i] == "{":
            d += 1
        elif govde[i] == "}":
            d -= 1
            if d == 0:
                son = i; break
    if son is None:
        print("🔴 VAKUM: `.failure` bloğunun kapanışı bulunamadı (Y3)"); return 1
    dal = govde[bas:son]
    if "kaliciRet(" not in dal:
        ihlal.append("Y1 başarısızlık dalı `kaliciRet(` ile SINIFLANDIRMIYOR — kalıcı ret de geri konur (zehirli hap)")
    ins = [mm.start() for mm in re.finditer(r"buffer\.insert\(contentsOf: batch", dal)]
    k = dal.find("kaliciRet(")
    if ins and (k < 0 or any(i < k for i in ins)):
        ihlal.append("Y1 `buffer.insert(contentsOf: batch` sınıflandırmadan ÖNCE/koşulsuz geçiyor — kalıcı ret geri konur")
    if len(ins) != 1:
        ihlal.append("Y1 geri koyma %d yerde (tam 1 beklenir: yalnız geçici dal)" % len(ins))
    r = re.search(r"func kaliciRet\(.*?\n    \}", s, flags=re.S)
    if not r:
        ihlal.append("Y2 `kaliciRet` tanımı yok")
    else:
        g = r.group(0)
        if not re.search(r"\(400\.\.<500\)\.contains\(status\)", g):
            ihlal.append("Y2 `kaliciRet` 4xx ŞEKLİ yok — `(400..<500).contains(status)` bekleniyor")
        for kod in ("408", "429"):
            if not re.search(r"status\s*!=\s*" + kod, g):
                ihlal.append("Y2 `kaliciRet` %s'i geçici saymıyor — dışlanmalı" % kod)
    if ihlal:
        print("🔴 ANALİTİK ZEHİR: %d ihlal" % len(ihlal))
        for x in ihlal:
            print("   ✕ %s" % x)
        return 1
    print("✅ ANALİTİK ZEHİR YOK — kalıcı ret (4xx − 408/429) düşürülür ve sayılır · geçici hata geri konur · geri koyma tek dalda")
    return 0


sys.exit(main())
