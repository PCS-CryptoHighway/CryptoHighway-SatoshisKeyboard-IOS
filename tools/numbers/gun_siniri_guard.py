#!/usr/bin/env python3
"""
GÜN SINIRI NÖBETİ — sunucunun puanladığı gün UTC'de biter; telefon başka saat uydurmaz (19.2 · D.7, 2026-09-10)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
D.7 (2026-08-27): sunucu günü YALNIZ UTC 00:00'da keser (tz-shopping kapalı —
doğru ve savunmacı); iOS hatırlatıcısı yerel gece yarısına kurulu sanılıyordu →
"dün claim ettim, seri kırıldı" penceresi. 2026-09-10 ölçümü: BAYAT — hatırlatıcı
sunucunun `nextClaimAt`ını (gerçek UTC reset) kullanıyor, `DayClock` (2026-08-11)
kesim anını oyuncunun saatinde gösteriyor (6 yüzey), K1 (2026-08-12)
`isDateInToday` sınıfını streak'te kapatmış. Kural DayClock'ta YAZILI:
  · sunucu PUANLIYORSA (chain · streak · quest · daily) → UTC
  · oyuncunun YAŞADIĞI SÜREYSE (kaç gün uzaktaydın, geçmiş listesi) → yerel MEŞRU
Bu nöbet o kuralı ÇİVİLER — yorumda durmasın.

═══ YASALAR ═════════════════════════════════════════════════════════════════
  Y1  `DayClock.nextResetUTC` UTC'ye çapalı: `TimeZone(identifier: "UTC")` ya da
      `secondsFromGMT: 0` — cihaz saatiyle kesim = oyuncunun ALEYHİNE yanlış gün.
  Y2  Sunucu-puanlı sembol (`lastChainTs` · `streak` · `chain` · `quest` · `dailyReturn`)
      taşıyan bir dosyada YEREL takvim günü API'si (`Calendar.current.isDateInToday`
      · `Calendar.current.startOfDay` · `isDate(_:inSameDayAs:)`) yalnız
      `gun_siniri_allow.txt`teki gerekçeli istisnalarda geçebilir (istisna: dosya |
      çapa | gerekçe ≥40 karakter — SÜRE cümlesi olduğu yazılı).
  Y3  VAKUM: `DayClock.` en az 3 dosyada okunuyor (kesim anı GÖSTERİLİYOR) —
      yoksa "görünmeyen kural" geri dönmüştür.
Yorumlar sökülerek ölçülür.
"""
import os
import re
import sys

IOS = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KAYNAK = os.path.join(IOS, "CryptoHighway")
DAYCLOCK = os.path.join(KAYNAK, "Utils", "DayClock.swift")
ALLOW = os.path.join(os.path.dirname(os.path.abspath(__file__)), "gun_siniri_allow.txt")
PUANLI = re.compile(r"lastChainTs|[sS]treak|[cC]hain\b|[qQ]uest|dailyReturn|DailyReturn")
YEREL = re.compile(r"Calendar\.current\.(isDateInToday|startOfDay)|isDate\([^)]*inSameDayAs")


def yorumsuz(s):
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def allow_oku():
    izin = {}
    if not os.path.isfile(ALLOW):
        return izin, ["allow dosyası yok: %s" % ALLOW]
    hatalar = []
    for l in open(ALLOW, encoding="utf-8"):
        if not l.strip() or l.startswith("#"):
            continue
        p = [x.strip() for x in l.split("|")]
        if len(p) != 3 or len(p[2]) < 40:
            hatalar.append("allow satırı bozuk ya da gerekçe < 40 karakter: %s" % l.strip()[:80]); continue
        izin[(p[0], p[1])] = p[2]
    return izin, hatalar


def main() -> int:
    ihlal = []
    if not os.path.isfile(DAYCLOCK):
        print("🔴 VAKUM: DayClock.swift yok"); return 1
    dc = yorumsuz(open(DAYCLOCK, encoding="utf-8").read())
    m = re.search(r"func nextResetUTC\(.*?\n    \}", dc, flags=re.S)
    if not m or not re.search(r'TimeZone\(identifier:\s*"UTC"\)|secondsFromGMT:\s*0', m.group(0)):
        ihlal.append("Y1 `DayClock.nextResetUTC` UTC'ye çapalı DEĞİL — kesim anı cihaz saatine kayar")
    izin, hatalar = allow_oku()
    ihlal += ["Y2 " + h for h in hatalar]
    okuyan = 0
    for kok, _, fs in os.walk(KAYNAK):
        for f in fs:
            if not f.endswith(".swift"):
                continue
            yol = os.path.join(kok, f)
            rel = os.path.relpath(yol, KAYNAK)
            s = yorumsuz(open(yol, encoding="utf-8", errors="replace").read())
            if "DayClock." in s and f != "DayClock.swift":
                okuyan += 1
            if f == "DayClock.swift" or not PUANLI.search(s):
                continue
            for mm in YEREL.finditer(s):
                capa = mm.group(0)
                if (rel, capa) in izin:
                    continue
                satir = s.count("\n", 0, mm.start()) + 1
                ihlal.append("Y2 `%s:%d` sunucu-puanlı dosyada YEREL gün API'si `%s` — allow'da gerekçesi yok" % (rel, satir, capa))
    if okuyan < 3:
        ihlal.append("Y3 VAKUM: `DayClock.` yalnız %d dosyada okunuyor (≥3) — kesim anı görünmez oldu" % okuyan)
    if ihlal:
        print("🔴 GÜN SINIRI: %d ihlal" % len(ihlal))
        for s in ihlal[:20]:
            print("   ✕ %s" % s)
        return 1
    print("✅ GÜN SINIRI — DayClock UTC'ye çapalı · %d yüzey kesim anını okuyor · yerel gün API'si sunucu-puanlı dosyalarda 0 (gerekçeli istisna %d)"
          % (okuyan, len(izin)))
    return 0


sys.exit(main())
