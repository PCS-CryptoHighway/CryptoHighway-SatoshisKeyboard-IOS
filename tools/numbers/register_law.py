#!/usr/bin/env python3
"""
REGISTER YASASI NÖBETİ — hangi sayı nerede, hangi biçimde (2026-08-21)

═══ YASA (`Doctrine/TME_STREAK_DESIGN_V5.md` §7b.3) ════════════════════════
| R0 MUTE   | rakam YOK                       | performans sürerken, efor sayacı |
| R1 SHORT  | `formatToShortNumber` (floor)   | performans sürerken, yön gerekince |
| R2 LEDGER | tam, gruplu, tam hassasiyet     | performans SONRASI + her FACT      |

"Bir yüzey aynı anda TEK register'dadır ve register, tasarımcının zevkinin
değil, PERFORMANS PENCERESİNİN fonksiyonudur."
"HİÇBİR ŞEY GİZLENMİYOR — rakam BASILMIYOR: R0/R1'e alınan her yüzey
`.accessibilityValue(TrueScale.exact(...))` ile TAM değeri taşır."

═══ NEDEN AYRI BİR NÖBET ══════════════════════════════════════════════════
`fact_balance.py` R2'yi korur (bakiye asla kısaltılmaz). Bu nöbet R0/R1
kararlarını korur — ve ikisi birbirinin TERSİ göründüğü için karıştırılmaya
en açık yer burasıdır: bakiye bir KARAR sayısıdır, combo bir EFOR sayacıdır.

═══ ÇİVİLENEN ÜÇ KARAR ════════════════════════════════════════════════════
1. Hero combo R1'dedir (`formatToShortNumber`) ve TAM değeri
   `.accessibilityValue` ile taşır.
   ⚠ Bugün görsel fark üretmez — prod `bestScore` max 187, medyan 23.
   Kazanç: dört haneyi geçince 72pt hero TAŞMAZ + ekran okuyucu tam okur.
2. LFA performans yüzeyi online sayısını R0'da tutar (`showsCounts: false`).
   `TopNavigatorBar`a DOKUNULMAZ.
3. 🔴 `apsReadout` RAKAMI SİLİNMEZ — kendi REJECTED mührünü taşır:
   "canlı bir göstergedir; sayıyı silmek göstergeyi bozuk gibi gösterirdi."
   Envanter [418] burada R0 MUTE istiyordu; MÜHÜR KAZANIR
   ([[feedback-protected-lfacard-pop]]). Bu nöbet mührü KORUR — yani bir
   sonraki denetim "eksik" diye yeniden silmeye kalkarsa kırılır.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2] / "CryptoHighway"
LFA = KOK / "View" / "Main" / "Game" / "LFAPlayView.swift"
HEADER = KOK / "NewComponents" / "Activity" / "HeaderView.swift"


def kodu_ayikla(src: str) -> str:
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


def main() -> int:
    ihlaller: list[str] = []

    for yol in (LFA, HEADER):
        if not yol.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {yol.name} yok — 'bakamadım' ile 'temiz' aynı değildir.")
            return 1

    lfa_ham = LFA.read_text(encoding="utf-8")
    lfa = kodu_ayikla(lfa_ham)
    hdr = kodu_ayikla(HEADER.read_text(encoding="utf-8"))

    # 🔴 VAKUM: sökücü kör mü, dosyalar gerçekten okundu mu?
    if len(lfa) < 5000 or "comboDisplay" not in lfa:
        print("🔴 VAKUM: LFAPlayView okunamadı ya da ayrıştırılamadı.")
        return 1
    if kodu_ayikla('// let x = formatToShortNumber(1)').strip():
        print("🔴 DEDEKTÖR KÖR: yorum sökücü bozuk.")
        return 1

    # ── 1. Hero combo R1'de ve tam değeri taşıyor
    if not re.search(r"numeralText\s*=\s*comboValue == 0 \? \"\" : formatToShortNumber\(comboValue(?:, dil: AppLocale\.paraDili)?\)", lfa):
        ihlaller.append(
            "Hero combo R1'de DEĞİL: `numeralText` `formatToShortNumber(comboValue)` "
            "kullanmalı (§7b.3 R1). Ham `rawCombo` dört haneyi geçince 72pt hero taşar."
        )
    if "accessibilityValue" not in lfa or "TrueScale.exact(comboValue, dil: AppLocale.paraDili)" not in lfa:
        ihlaller.append(
            "R1'in ŞARTI eksik: kısaltılan hero `.accessibilityValue(TrueScale.exact(...))` "
            "ile TAM değeri taşımalı — 'hiçbir şey gizlenmiyor, rakam basılmıyor'."
        )

    # ── 2. LFA performans yüzeyi R0'da
    if not re.search(r"HeaderView\(\s*showsCounts:\s*false", lfa):
        ihlaller.append(
            "LFAPlayView `HeaderView(showsCounts: false)` geçmiyor — performans "
            "penceresinde (P1) online RAKAMI basılmamalı (§7b.3 R0)."
        )
    if not re.search(r"var showsCounts:\s*Bool\s*=\s*true", hdr):
        ihlaller.append(
            "`showsCounts` varsayılanı `true` DEĞİL — varsayılan değişirse "
            "TopNavigatorBar dahil her yüzey sessizce susar (belgenin sınırı ihlal)."
        )

    # ── 3. 🔴 MÜHÜR KORUMASI: apsReadout rakamı SİLİNMEMELİ
    if "REJECTED" not in lfa_ham or "apsReadout" not in lfa:
        ihlaller.append(
            "`apsReadout` REJECTED mührü kayboldu — o mühür, envanterin R0 MUTE "
            "isteğine karşı verilmiş KALICI karardır."
        )
    if not re.search(r'Text\("\\\(liveAPS\)"\)', lfa):
        ihlaller.append(
            "🔴 `apsReadout` RAKAMI SİLİNMİŞ. Mühür: 'canlı bir göstergedir; sayıyı "
            "silmek göstergeyi bozuk gibi gösterirdi.' Envanter [418] bunu R0 MUTE "
            "diye istiyordu ve REJECTED edildi — mühür kazanır."
        )

    if ihlaller:
        print(f"🔴 REGISTER YASASI İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ REGISTER YASASI TEMİZ")
    print("   · hero combo R1 + tam değer erişilebilirlikte")
    print("   · LFA performans yüzeyi R0 (online rakamı susuyor)")
    print("   · apsReadout mührü korunuyor (rakam SİLİNMEDİ)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
