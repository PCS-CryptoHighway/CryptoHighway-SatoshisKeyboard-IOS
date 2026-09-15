#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — TERMINAL ROTASI (Terminal bir SEKME DEĞİL, İTİLEN bir ekrandır)

═══ NEDEN VAR — BEŞ YOL SESSİZCE YANLIŞ EKRANA GİDİYORDU ═══════════════════
Sekmeler `LFA · Activity(Signal merge) · Pro` olarak yeniden dizildiğinde
`.main` artık TERMINAL değil ACTIVITY oldu. Ama `.main`e YAZAN satırlar o
turda okunmadı. Sonuç ölçüldü (2026-09-15) — BEŞİ DE TERMINAL İSTİYOR,
BEŞİ DE ACTIVITY'DE KALIYORDU:

  · `MainTabView` prob rota tablosu       → ölçüm aleti YANLIŞ KARE üretiyordu
  · `IdentityLinesRail`                    → "Merchant'a giden kapı", 2026-07-19
                                             kullanıcı direktifi
  · `IdentityRevealHost`                   → aynı direktifin ikiz yolu
  · `TrueMindCard` (`ctaRoute == "terminal"`)
  · `PushDeepLinkHost` (`/terminal`)       → SUNUCUDAN GELEN PUSH DEEP-LINK'İ
  · `MainFlowRouter` Market `onOpenSilkroad`

⚠ HİÇBİRİ HATA VERMEDİ. Hepsi "başarıyla" yanlış ekranı açtı — ve biri
  ÖLÇÜM ALETİYDİ, yani yanlış kareyi KANIT diye sunuyordu
  ([[feedback_vakum_basari]] · [[feedback_nobet_sadakati]]).

⇒ Kusur tek tek kapatıldı; bu nöbet SINIFI kapatır. Çünkü bir kural yalnız
  düzeltmeyle yaşamaz ([[feedback_hatirlamak_mekanizma_degil]]): sekme
  dizilişi bir gün yine değişecek ve o gün bu satırlar yine okunmayacak.

═══ YASALAR ════════════════════════════════════════════════════════════════
  T1  TERMINAL SEKME DEĞİL. Kodda "terminal" adını taşıyan bir bağlamda
      (`case "terminal"`, `/terminal`, `navigateToTerminal`, yorumda
      "Terminal") `selectedBottomTab`/`activeTab` ataması yapılamaz.
      Terminal'e gidiş TEK KAPIDAN olur: `router.navigateToTerminal(_:)`.
  T2  KAPI YAŞAR. `MainFlowRouter` `navigateToTerminal` tanımını ve
      `.newTerminal` ekranını TAŞIMALI — kapı gövdesi boşalırsa T1 bir
      SÜSE dönüşür.

═══ VAKUM — ARACIN BAŞARISIZLIĞI BAŞARISI GİBİ GÖRÜNEMEZ ═══════════════════
  V1  TARAMA BOŞ OLAMAZ. En az `TABAN_ATAMA` adet sekme ataması görülmeli;
      sıfır bir temizlik değil KÖRLÜKTÜR.
  V2  ÇIPA. Terminal bağlamında sekmeye yazan bir metin YAKALANMALI;
      `navigateToTerminal` çağıran metin AKLANMALI. İki ayrı kapı.

═══ KÖR NOKTA — ÖLÇÜLDÜ, YAZILDI, GİZLENMEDİ ═══════════════════════════════
  · "Terminal bağlamı" ±6 satırlık PENCEREYLE saptanır. Terminal'e giden ama
    o pencerede adı hiç geçmeyen bir satır GÖRÜNMEZ. Ad geçmiyorsa niyet de
    okunamaz; bu araç niyeti değil YAZILI ADI okur.
  · Sekme adlarının KENDİSİ doğru mu — ölçmez. `.pro` gerçekten Pro'yu mu
    açıyor sorusu ayrı bir alettir.

Koşum:
    python3 tools/numbers/terminal_rotasi_guard.py
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
ROUTER = KAYNAK / "Routing/MainFlowRouter.swift"

TABAN_ATAMA = 10
PENCERE = 6

ATAMA = re.compile(r'(selectedBottomTab|activeTab)\s*=\s*\.(\w+)')
TERMINAL_ADI = re.compile(r'[Tt]erminal')
KAPI = re.compile(r'navigateToTerminal')

CIPA_BOZUK = """
func gitTerminal() {
    // Terminal'e dön
    router.selectedBottomTab = .main
}
"""
CIPA_DURUST = """
func gitTerminal() {
    // Terminal'e dön
    router.navigateToTerminal(.item)
}
"""


def tara(metin: str) -> tuple[list[tuple[int, str]], int]:
    satirlar = metin.split("\n")
    bulgu: list[tuple[int, str]] = []
    n = 0
    for i, s in enumerate(satirlar):
        if s.strip().startswith(("//", "///", "*")):
            continue
        m = ATAMA.search(s)
        if not m:
            continue
        n += 1
        pencere = "\n".join(satirlar[max(0, i - PENCERE): i + 3])
        if not TERMINAL_ADI.search(pencere):
            continue
        # Terminal bağlamı VAR — kapı da aynı pencerede mi
        if KAPI.search(pencere):
            continue
        bulgu.append((i + 1, s.strip()[:64]))
    return bulgu, n


def main() -> int:
    # V2 — ÇIPA
    c_bozuk, _ = tara(CIPA_BOZUK)
    if not c_bozuk:
        print("🔴 VAKUM V2a — ÇIPADAKİ BOZUK ROTA GÖRÜLMEDİ. Araç kör.")
        return 1
    c_durust, _ = tara(CIPA_DURUST)
    if c_durust:
        print("🔴 VAKUM V2b — DÜRÜST ROTA İHLAL SAYILDI. Araç ayırt etmiyor.")
        return 1

    # T2 — kapı yaşıyor mu
    if not ROUTER.exists():
        print(f"🔴 T2 KAPI YOK — {ROUTER.name} okunamadı.")
        return 1
    router_metin = ROUTER.read_text(encoding="utf-8")
    # 🔴 ALT DİZE TUZAĞI, BU OTURUMDA DÖRDÜNCÜ KEZ (hüküm 21.190):
    #    `"func navigateToTerminal" not in metin` sınavı,
    #    `func navigateToTerminalSOKULDU` mutasyonunu YEŞİL geçirdi — çünkü
    #    sökülmüş ad, sökülmemiş adı İÇERİYOR. Sınav yakaladı; sınır `\b`
    #    ile çivilendi. Bir "var mı" sorusu HER ZAMAN sınırlı sorulur.
    if (not re.search(r'func\s+navigateToTerminal\s*\(', router_metin)
            or not re.search(r'\bcase\s+newTerminal\b', router_metin)):
        print("🔴 T2 KAPI GÖVDESİ BOŞALMIŞ — `navigateToTerminal` ya da "
              "`.newTerminal` ekranı yok. T1 bir SÜSE dönüşürdü.")
        return 1

    toplam = 0
    ihlaller: list[tuple[str, int, str]] = []
    for yol in sorted(KAYNAK.rglob("*.swift")):
        try:
            metin = yol.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            continue
        if "selectedBottomTab" not in metin and "activeTab" not in metin:
            continue
        bulgu, n = tara(metin)
        toplam += n
        for sat, iz in bulgu:
            ihlaller.append((str(yol.relative_to(KOK)), sat, iz))

    if toplam < TABAN_ATAMA:
        print(f"🔴 VAKUM V1 — yalnız {toplam} sekme ataması tarandı "
              f"(zemin {TABAN_ATAMA}). '0 ihlal' KÖRLÜK olurdu.")
        return 1

    print(f"ⓘ TERMINAL ROTASI: {toplam} sekme ataması tarandı · kapı ayakta")
    print("ⓘ ÇIPA: bozuk rota görüldü ✓ · dürüst rota aklandı ✓")

    if not ihlaller:
        print("🟢 T1/T2 — Terminal adını taşıyan hiçbir yol sekmeye yazmıyor; "
              "gidiş tek kapıdan (`navigateToTerminal`).")
        return 0

    print(f"🔴 T1 TERMINAL SEKMEYE YAZILIYOR: {len(ihlaller)} yer")
    print("   Terminal bir SEKME DEĞİL, İTİLEN bir ekrandır. Sekmeye yazan yol")
    print("   HATA VERMEZ — 'başarıyla' YANLIŞ ekranı açar ve kimse görmez.")
    for yol, sat, iz in ihlaller:
        print(f"   · {yol}:{sat}   {iz}")
    return 1


sys.exit(main())
