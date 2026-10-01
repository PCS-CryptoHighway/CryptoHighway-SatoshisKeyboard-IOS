#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — PUSH VARIŞI (sunucunun yolladığı her yolun iOS'ta bir kapısı olmalı)

═══ NEDEN VAR — AYNI KUSUR ÜÇ KEZ YAŞANDI, ÜÇÜ DE KAZARA BULUNDU ═══════════
`PushDeepLinkHost`ın kendi yorumları üç olayı kaydediyor ve üçü de AYNI
kusur:

  · `/friends`   (2026-08-27) — "ARKADAŞLIK BİLDİRİMLERİ BUGÜNE DEK HİÇBİR
                  YERE AÇIYORDU ... hiçbir hata da çıkmıyordu"
  · `/inventory` (19.4 · 2026-09-10) — "ÖDÜL BİLDİRİMİ ÇIKMAZDI ... oyuncu
                  ödülünü aramak zorunda kalıyordu"
  · `/lfa`       (N-05 · 2026-08-11) — "ÖLÜ ROTAYDI: sunucu gönderiyor,
                  uygulama açılıyor, hiçbir yere gitmiyordu"

Mekanizma her seferinde aynı: rota tablosunun sonundaki
`default: break` — *"Bilinmeyen yol: no-op — eski build yeni şablon
linkinde kırılmaz."* O satır DOĞRU ve KALMALI (eski sürümler kırılmamalı),
ama onun gölgesinde bir şablon karşılıksız kalırsa **oyuncu bildirime
basar ve hiçbir şey olmaz** — hata yok, log yok, iz yok. Ağırlık
merdiveninde 1. sıra: SESSİZ KAYIP.

⚠ VE BUGÜN AYNA TAM (2026-09-15 ölçümü): sunucunun 8 ayrı yolunun 8'i de
  iOS'ta karşılık buluyor. Ama bu bir GÜVENCE değil bir RASTLANTI — üç kez
  bozuldu, üç kez elle onarıldı, hiçbir kapı bakmadı. Bu nöbet o boşluğu
  kapatır.

═══ YASALAR ════════════════════════════════════════════════════════════════
  P1  HER ŞABLONUN VARIŞI VAR. Sunucu şablonlarındaki her `deepLink`
      değeri, `PushDeepLinkHost`ta bir `case` bulmalı.
  P2  `default` DALI YAŞAR. Eski build yeni şablonda KIRILMAMALI: rota
      tablosu bir `default:` taşımak ZORUNDA. (P1 onu gereksiz kılmaz —
      sunucu iOS'tan önce dağıtılır.)
  P3  AYNA SESSİZCE BOŞALMAZ. Sunucu bildirimi okunamazsa ya da 0 `deepLink`
      çıkarsa nöbet DÜŞER; "karşılıksız yol yok" demez.

═══ VAKUM — ARACIN BAŞARISIZLIĞI BAŞARISI GİBİ GÖRÜNEMEZ ═══════════════════
  V1  Sunucu deposu bulunamazsa KIRMIZI (yol adayları aşağıda, `gun_defteri`
      aynasının deseniyle aynı).
  V2  `deepLink` sayısı `TABAN_YOL`un altına düşerse tarama DARALMIŞTIR.
  V3  ÇIPA: iOS tablosunda OLMAYAN uydurma bir yol YAKALANMALI; var olan
      bir yol AKLANMALI. İki ayrı kapı.

═══ KÖR NOKTA — ÖLÇÜLDÜ, YAZILDI, GİZLENMEDİ ═══════════════════════════════
  · Şablonun GÖNDERİLİP gönderilmediğini ölçmez — yalnız bildirilmiş
    `deepLink` değerlerini okur. Hiç kullanılmayan bir şablon da sayılır.
  · `case`in doğru EKRANA gittiğini ölçmez; o `terminal_rotasi_guard`ın işi
    (hüküm 21.227: sekmeye yazan yol "başarıyla" yanlış ekrana gider).
  · iOS'ta olup sunucuda olmayan yollar (ör. `/activity`) İHLAL DEĞİLDİR:
    iç gezinme de aynı kapıyı kullanabilir.

Koşum:
    python3 tools/numbers/push_varisi_guard.py
"""

from __future__ import annotations

import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(__file__).resolve().parents[2]
HOST = KOK / "CryptoHighway/Components/MainTab/PushDeepLinkHost.swift"

SUNUCU_ADAYLARI = ortak_adaylar("ev")
SABLON_YOLU = "src/seed/notification-templates.data.ts"

TABAN_YOL = 5

DEEPLINK = re.compile(r"deepLink:\s*'([^']+)'")
CASE = re.compile(r'case\s+"([^"]+)"\s*:')


def sunucu_sablonu() -> Path | None:
    for aday in SUNUCU_ADAYLARI:
        p = aday / SABLON_YOLU
        if p.is_file():
            return p
    return None


def kod_suz(metin: str) -> str:
    metin = re.sub(r"/\*.*?\*/", " ", metin, flags=re.S)
    return re.sub(r"//[^\n]*", " ", metin)


def main() -> int:
    if not HOST.exists():
        print(f"🔴 VAKUM V1 — iOS rota tablosu yok: {HOST.relative_to(KOK)}")
        return 1
    host_kod = kod_suz(HOST.read_text(encoding="utf-8"))
    kapilar = set(CASE.findall(host_kod))

    # V3 — ÇIPA (iOS tablosu üzerinden, sunucudan bağımsız)
    if "/store" not in kapilar:
        print("🔴 VAKUM V3b — BİLİNEN YOL (`/store`) iOS tablosunda GÖRÜLMEDİ. Araç kör.")
        return 1
    if "/uydurma-yol-xyz" in kapilar:
        print("🔴 VAKUM V3a — UYDURMA YOL 'var' sayıldı. Araç ayırt etmiyor.")
        return 1

    # P2 — default dalı yaşıyor mu
    if not re.search(r'\bdefault\s*:', host_kod):
        print("🔴 P2 `default` DALI YOK — eski build yeni şablon linkinde KIRILIR.")
        print("   Sunucu iOS'tan ÖNCE dağıtılır; bilinmeyen yol güvenli no-op olmalı.")
        return 1

    sablon = sunucu_sablonu()
    if sablon is None:
        print("🔴 VAKUM V1 — sunucu şablonu bulunamadı: "
              + " · ".join(str(a / SABLON_YOLU) for a in SUNUCU_ADAYLARI))
        print("   AYNA okunamadan 'karşılıksız yol yok' DENEMEZ.")
        return 1

    yollar = sorted(set(DEEPLINK.findall(kod_suz(sablon.read_text(encoding="utf-8")))))
    if len(yollar) < TABAN_YOL:
        print(f"🔴 VAKUM V2/P3 — yalnız {len(yollar)} `deepLink` okundu "
              f"(zemin {TABAN_YOL}). Ayna daralmış; sessiz yeşil YOK.")
        return 1

    karsiliksiz = [y for y in yollar if y not in kapilar]

    print(f"ⓘ PUSH VARIŞI: sunucu {len(yollar)} yol · iOS {len(kapilar)} kapı")
    print("ⓘ ÇIPA: bilinen yol görüldü ✓ · uydurma yol aklanmadı ✓ · `default` ayakta ✓")

    if karsiliksiz:
        print(f"🔴 P1 KARŞILIKSIZ ŞABLON: {len(karsiliksiz)} yol")
        print("   Oyuncu bildirime basar ve HİÇBİR ŞEY OLMAZ — hata yok, log yok, iz yok.")
        print("   Bu deponun kayıtlı üç olayı (`/friends` · `/inventory` · `/lfa`) aynı kusur.")
        for y in karsiliksiz:
            print(f"   · sunucu '{y}' yolluyor, iOS'ta `case` YOK")
        return 1

    print("🟢 P1/P2/P3 — sunucunun yolladığı her yolun iOS'ta bir kapısı var.")
    print("   ⚠ Bu yeşil, kapının DOĞRU EKRANA gittiğini söylemez: o ölçü")
    print("     `terminal_rotasi_guard`ta (hüküm 21.227).")
    return 0


sys.exit(main())
