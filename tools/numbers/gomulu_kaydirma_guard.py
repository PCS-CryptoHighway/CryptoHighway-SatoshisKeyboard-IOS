#!/usr/bin/env python3
"""GÖMÜLÜ KAYDIRMA — bir yüzey KAPSAYICININ içindeyken kendi kabını kurmaz.

═══ NEDEN (2026-09-15 · hüküm 21.241 · READER BULDU) ═══════════════════════
Reader'ın cümlesi:
    *"merge ettiğin sinyal sayfası bazen tüm activity sayfasından
      bağımsızmış gibi tek başına kayabiliyor."*

Sebep tam olarak buydu: `Signal` gömülü kipte çağrılıyordu
(`Signal(pageName: "Activity", gomulu: true)`) ve `gomulu` bayrağı ÜÇ şeyi
koruyordu — `GeometryReader`, zemin, `refreshable` — ama KAYDIRMA KABINI
korumuyordu. Ekranda İKİ dikey kaydırma vardı:

    ActivityView:100   ScrollView          ← kapsayıcı
    Signal:118         ScrollView          ← gömülü olduğu hâlde KURULUYORDU

Parmak hangisine düşerse o yakalar. Reader'ın "BAZEN" demesinin sebebi bu:
kusur her dokunuşta değil, dokunuşun NEREYE düştüğüne göre görünüyordu.

YASA G1 — GÖMÜLÜ YÜZEY KENDİ KAYDIRMA KABINI KURMAZ
    Bir görünüm bir yerde `gomulu: true` ile çağrılıyorsa, o görünümün
    dosyasındaki HER `ScrollView(` çağrısı, onu çevreleyen üye gövdesinde
    `gomulu` bayrağıyla KOŞULLU olmalıdır. Koşulsuz bir kap → KIRMIZI.

⚠ KABI KALDIRMAK YETMEZ, DİZİLİMİ KORUMAK GEREKİR (düzeltmenin kendi dersi):
  `ScrollView` çoklu çocuğa örtük bir dikey dizilim verir. Kabı düşürüp
  yerine hiçbir şey koymamak, kusuru düzeltirken YERLEŞİMİ bozar. Doğru
  düzeltme gömülü dalda aynı dizilimi VARSAYILAN boşluklu bir `VStack` ile
  kurar.

🔴 VAKUM KAPISI (G0) — konusu yoksa "temiz" DEMEZ:
   Hiçbir `gomulu: true` çağrısı bulunamazsa yasa konusuz kalmıştır ve
   `all([])` True döner. O yeşil bir ölçüm değil bir körlüktür → KIRMIZI.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2] / "CryptoHighway"
YORUM = ("//", "///", "*")
# `X(... gomulu: true ...)` — çağrı yeri
CAGRI = re.compile(r'\b([A-Z]\w*)\s*\([^)]*\bgomulu:\s*true')
UYE = re.compile(r'^\s*(?:@\w+\s+)*(?:private\s+|fileprivate\s+|internal\s+)?'
                 r'(?:static\s+)?(?:var|func)\s+\w+')


def temiz(metin: str) -> list:
    """Yorumları boşaltır ama SATIR SAYISINI korur (yorum kodu taklit eder)."""
    return ["" if s.strip().startswith(YORUM) else s
            for s in metin.split("\n")]


def main() -> int:
    # ── gömülü çağrılan bileşenleri topla ────────────────────────────────
    gomulu_tipler = set()
    for p in KOK.rglob("*.swift"):
        satirlar = temiz(p.read_text(encoding="utf-8", errors="ignore"))
        for s in satirlar:
            for m in CAGRI.finditer(s):
                gomulu_tipler.add(m.group(1))

    # ── G0 VAKUM ─────────────────────────────────────────────────────────
    if not gomulu_tipler:
        print("🔴 G0 VAKUM: hiçbir `gomulu: true` çağrısı bulunamadı.")
        print("   Yasa konusuz kaldı; bu 'temiz' değil KÖRLÜKTÜR.")
        return 1

    # ── tipin tanımlandığı dosyayı bul ───────────────────────────────────
    ihlal = []
    korunan = 0
    bakilan = []
    for tip in sorted(gomulu_tipler):
        tanim = re.compile(rf'^\s*(?:public\s+)?struct\s+{re.escape(tip)}\s*:')
        for p in KOK.rglob("*.swift"):
            satirlar = temiz(p.read_text(encoding="utf-8", errors="ignore"))
            if not any(tanim.match(s) for s in satirlar):
                continue
            bakilan.append(f"{tip} → {p.relative_to(KOK.parent)}")
            for i, s in enumerate(satirlar):
                if "ScrollView(" not in s:
                    continue
                # çevreleyen üye gövdesinde `gomulu` var mı
                bas = 0
                for j in range(i, -1, -1):
                    if UYE.match(satirlar[j]):
                        bas = j
                        break
                govde = "\n".join(satirlar[bas:i + 1])
                if "gomulu" in govde:
                    korunan += 1
                else:
                    ihlal.append((str(p.relative_to(KOK.parent)), i + 1, tip))

    if ihlal:
        print(f"🔴 G1 GÖMÜLÜ YÜZEY KENDİ KAYDIRMA KABINI KURUYOR ({len(ihlal)})")
        for yol, sat, tip in ihlal:
            print(f"   · {yol}:{sat}   (`{tip}` bir yerde `gomulu: true` ile çağrılıyor)")
        print("   Kapsayıcının içinde ikinci bir dikey kaydırma, parmağı ÇALAR:")
        print("   sayfa 'bazen tek başına kayıyor' gibi görünür.")
        print("   ⚠ Kabı kaldırmak YETMEZ: `ScrollView`in çoklu çocuğa verdiği")
        print("     örtük dizilim de korunmalı (varsayılan boşluklu `VStack`).")
        return 1

    print(f"✅ GÖMÜLÜ KAYDIRMA TEMİZ  ({len(gomulu_tipler)} gömülü tip · "
          f"{len(bakilan)} tanım dosyası · {korunan} kap `gomulu` ile koşullu · "
          f"koşulsuz 0)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
