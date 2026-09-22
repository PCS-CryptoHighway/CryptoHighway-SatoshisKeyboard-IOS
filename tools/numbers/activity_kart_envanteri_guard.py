#!/usr/bin/env python3
"""
ACTIVITY KART ENVANTERİ — "eksiltme yasak"ın ölçüsü (M1-B5, 2026-09-22)

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
Plan §0.3: *"Kural: eksiltme yasak. Resmi CH'de ve local SK'da olan her şey
oyunda vardır."* M1-B5'in kabulü de aynı cümleyle açılıyor: *"1.3'te görünen
her kart görünür."*

Ama bu iddia BİR KAREDEN OKUNAMAZ. Activity uzun bir kaydırmadır ve kartların
çoğu self-gating (veri yoksa hiç çizilmez: `DailyReturn`, `QuestStrip`,
`OrderPresence`, `DailyChallenge`, `GameModules`, `TrueMind`, `ActivityPnl`).
Karne karesi verisiz probe'la alınır — yani bir kart karede GÖRÜNMÜYORSA bu
"silinmiş" değil "bugün verisi yok" demektir, ve iki hâl karede AYNI şekle
sahiptir. Bir kareyle ölçülemeyen şey koddan ölçülür.

═══ NASIL ÖLÇER ══════════════════════════════════════════════════════════════
1.3'ün CANLI hattındaki (`eski/inis/gorsel-1`) `ActivityView.swift`in gövdesi
git'ten okunur, bizim `sk` dalındaki gövdeyle aynı yöntemle taranır ve
BİLEŞEN KÜMESİ karşılaştırılır. 1.3'te çağrılan bir görünüm bizde YOKSA
kırmızı yanar.

⚠ NE ÖLÇMEZ: kartın İÇİNİN aynı kaldığını. Bu nöbet "kart hâlâ ekranda
  çağrılıyor mu" sorusunu yanıtlar, "aynı mı görünüyor" sorusunu değil —
  onun hakemi karne karesidir. Ölçemediğini iddia etmez.

⚠ VAKUM KAPISI: `eski` remote'u yoksa ya da dosya o dalda okunamazsa
  "temiz" DEMEZ — ölçülemedi der ve 2 döner.

⚠ EKLEMEK SERBEST, EKSİLTMEK DEĞİL: bizde 1.3'te olmayan bileşen bulunması
  kırmızı değildir (2.0 büyüyor). Tek yön denetlenir.
"""
import re
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
DOSYA = "CryptoHighway/View/Main/Activity/ActivityView.swift"
REF = "eski/inis/gorsel-1"

# 1.3'te çağrılıp 2.0'da BİLEREK başka yere taşınan/adı değişen yüzeyler.
# Boş kalması iyidir; dolarsa her satırın gerekçesi burada yazılı olmalı.
TASINAN: dict[str, str] = {}


def bilesenler(kaynak: str) -> set[str]:
    """Gövdedeki büyük harfle başlayan görünüm çağrıları (yorumlar ayıklanır)."""
    kod = "\n".join(s for s in kaynak.split("\n")
                    if not s.strip().startswith(("//", "///", "*")))
    # `Foo(` — SwiftUI görünüm çağrısı. Tip adları (Color, Text, VStack…) da
    # gelir ve SORUN DEĞİL: iki taraf aynı süzgeçten geçiyor, fark anlamlı.
    return set(re.findall(r"\b([A-Z]\w{2,})\s*\(", kod))


def main() -> int:
    yerel = KOK / DOSYA
    if not yerel.exists():
        print(f"🔴 VAKUM: {DOSYA} YOK.")
        return 2

    try:
        ref = subprocess.run(["git", "show", f"{REF}:{DOSYA}"],
                             cwd=KOK, capture_output=True, text=True, timeout=60)
    except Exception as e:                                   # noqa: BLE001
        print(f"🔴 VAKUM: 1.3 hattı okunamadı ({e}).")
        return 2
    if ref.returncode != 0 or not ref.stdout.strip():
        print(f"🔴 VAKUM: `{REF}` okunamadı — `git fetch eski` koşuldu mu?")
        print(f"   git: {ref.stderr.strip()[:200]}")
        return 2

    eski = bilesenler(ref.stdout)
    yeni = bilesenler(yerel.read_text(encoding="utf-8"))
    if len(eski) < 20:
        print(f"🔴 VAKUM: 1.3 gövdesinden yalnız {len(eski)} bileşen çıktı — "
              "tarama çalışmıyor.")
        return 2

    kayip = sorted(a for a in eski - yeni if a not in TASINAN)
    if kayip:
        print(f"🔴 ACTIVITY'DE EKSİLTME: 1.3'te çağrılan {len(kayip)} çağrı adı "
              "bizde YOK.")
        for a in kayip:
            print(f"   · {a}")
        print("   Plan §0.3: eksiltme yasak. Taşındıysa `TASINAN`a gerekçesiyle yaz.")
        return 1

    print(f"✅ ACTIVITY ENVANTERİ TAM  (1.3: {len(eski)} çağrı adı (bileşen+tip) · 2.0: {len(yeni)} · "
          f"eksilen 0 · eklenen {len(yeni - eski)})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
